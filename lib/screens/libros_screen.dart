import 'package:flutter/material.dart';

import '../models/libro.dart';
import '../services/database_helper.dart';
import '../widgets/glass.dart';
import 'libro_form_screen.dart';
import '../models/usuario.dart';
import 'login_screen.dart';
import 'perfil_screen.dart';

const _todas = 'Todas';

// Color base de cada clasificación; el badge lo aclara u oscurece según el tema.
const _coloresClasificacion = {
  'General': Color(0xFF64748B),
  'Infantil': Color(0xFFF59E0B),
  'Juvenil': Color(0xFFA855F7),
  'Académica': Color(0xFF6366F1),
  'Novela': Color(0xFFEC4899),
  'Ciencia': Color(0xFF06B6D4),
};

const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// "2026-12-02" -> "2 dic 2026"
String _fechaLegible(String iso) {
  final f = DateTime.tryParse(iso);
  return f == null ? iso : '${f.day} ${_meses[f.month - 1]} ${f.year}';
}

String _saludo() {
  final h = DateTime.now().hour;
  if (h >= 6 && h < 12) return 'Buenos días';
  return h >= 12 && h < 19 ? 'Buenas tardes' : 'Buenas noches';
}

class LibrosScreen extends StatefulWidget {
  const LibrosScreen({super.key});

  @override
  State<LibrosScreen> createState() => _LibrosScreenState();
}

class _LibrosScreenState extends State<LibrosScreen> {
  final _db = DatabaseHelper.instance;
  final _buscador = TextEditingController();
  List<Libro> _libros = [];
  int _total = 0;
  String _filtro = _todas;
  bool _cargando = true;
  String? _error;
  int _consulta = 0;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final id = ++_consulta;
    try {
      final (libros, total) = await (
        _db.buscarLibros(
            texto: _buscador.text,
            clasificacion: _filtro == _todas ? null : _filtro),
        _db.contarLibros(),
      ).wait;
      // Al escribir rápido sólo cuenta la última consulta.
      if (!mounted || id != _consulta) return;
      setState(() {
        _libros = libros;
        _total = total;
        _cargando = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted || id != _consulta) return;
      setState(() {
        _cargando = false;
        _error = 'Revisa el almacenamiento del dispositivo e inténtalo de nuevo.';
      });
    }
  }

  void _filtrar(String clasificacion) {
    setState(() => _filtro = clasificacion);
    _cargar();
  }

  void _limpiarFiltros() {
    _buscador.clear();
    _filtrar(_todas);
  }

  Future<void> _abrirFormulario([Libro? libro]) async {
    final guardado = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => LibroFormScreen(libro: libro)));
    if (guardado != true || !mounted) return;
    mostrarAviso(context, libro == null ? 'Libro agregado' : 'Cambios guardados');
    _cargar();
  }

  Future<void> _eliminar(Libro libro) async {
    final esquema = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.delete_outline, color: esquema.error),
        title: const Text('¿Eliminar este libro?'),
        content: Text('"${libro.titulo}" se borrará de forma permanente.',
            textAlign: TextAlign.center),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: esquema.error,
                  foregroundColor: esquema.onError,
                  minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _db.deleteLibro(libro.id!);
      if (mounted) mostrarAviso(context, 'Libro eliminado');
    } catch (_) {
      if (mounted) {
        mostrarAviso(context, 'No se pudo eliminar el libro. Inténtalo de nuevo.',
            error: true);
      }
    }
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis libros'),
        actions: [
          IconButton(
            tooltip: 'Mi perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PerfilScreen())),
          ),
          const ThemeToggleButton(),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => cerrarSesion(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Agregar libro'),
      ),
      body: GlassBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _encabezado(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _buscador,
                onChanged: (_) => _cargar(),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Buscar por título',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _buscador.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar búsqueda',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _buscador.clear();
                            _cargar();
                          },
                        ),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                        color: Theme.of(context)
                            .colorScheme
                            .outlineVariant
                            .withValues(alpha: 0.6)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final c in [_todas, ...Libro.clasificaciones])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _filtro == c,
                        onSelected: (_) => _filtrar(c),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: _contenido()),
          ],
        ),
      ),
    );
  }

  Widget _encabezado() {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final filtrando = _buscador.text.isNotEmpty || _filtro != _todas;
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient:
                  LinearGradient(colors: [esquema.primary, esquema.secondary]),
            ),
            child: const Icon(Icons.auto_stories_rounded, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<Usuario?>(
                  valueListenable: sesionActual,
                  builder: (context, usuario, _) => Text(
                      usuario == null
                          ? '${_saludo()} 👋'
                          : '${_saludo()}, ${usuario.nombre.split(' ').first} 👋',
                      style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: esquema.onSurface)),
                ),
                Text(
                  _cargando
                      ? 'Cargando tu biblioteca…'
                      : filtrando
                          ? 'Mostrando ${_libros.length} de $_total libros'
                          : 'Tienes $_total ${_total == 1 ? 'libro' : 'libros'} en tu biblioteca',
                  style: TextStyle(color: esquema.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: esquema.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${_libros.length}',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: esquema.brightness == Brightness.dark
                        ? esquema.onSurface
                        : esquema.primary)),
          ),
        ],
      ),
    );
  }

  Widget _contenido() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return _EstadoVacio(
        icono: Icons.error_outline,
        titulo: 'No se pudo cargar la biblioteca',
        detalle: _error!,
        accion: 'Reintentar',
        alPresionar: () {
          setState(() {
            _cargando = true;
            _error = null;
          });
          _cargar();
        },
      );
    }
    if (_total == 0) {
      return _EstadoVacio(
        icono: Icons.library_books_outlined,
        titulo: 'No hay libros, agrega el primero',
        detalle: 'Tus libros aparecerán aquí.',
        accion: 'Agregar libro',
        alPresionar: () => _abrirFormulario(),
      );
    }
    if (_libros.isEmpty) {
      return _EstadoVacio(
        icono: Icons.search_off,
        titulo: 'Ningún libro coincide con la búsqueda',
        detalle: 'Prueba con otro título o clasificación.',
        accion: 'Limpiar filtros',
        alPresionar: _limpiarFiltros,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: _libros.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _TarjetaLibro(
        libro: _libros[i],
        alEditar: () => _abrirFormulario(_libros[i]),
        alEliminar: () => _eliminar(_libros[i]),
      ),
    );
  }
}

class _TarjetaLibro extends StatelessWidget {
  const _TarjetaLibro(
      {required this.libro, required this.alEditar, required this.alEliminar});
  final Libro libro;
  final VoidCallback alEditar;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final oscuro = tema.brightness == Brightness.dark;
    final base = _coloresClasificacion[libro.clasificacion] ?? Colors.blueGrey;
    // Texto del badge legible en ambos temas.
    final textoBadge =
        Color.lerp(base, oscuro ? Colors.white : Colors.black, 0.35)!;

    return GlassCard(
      onTap: alEditar,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(libro.titulo,
                    style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tema.colorScheme.onSurface)),
              ),
              const SizedBox(width: 8),
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: base.withValues(alpha: oscuro ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: base.withValues(alpha: 0.35)),
                ),
                child: Text(libro.clasificacion,
                    style: TextStyle(
                        color: textoBadge,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Dato(icono: Icons.person_outline, texto: libro.autor),
          _Dato(icono: Icons.apartment_outlined, texto: libro.editorial),
          _Dato(
              icono: Icons.event_outlined,
              texto: _fechaLegible(libro.fechaEdicion)),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: alEditar,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar'),
              ),
              TextButton.icon(
                onPressed: alEliminar,
                style: TextButton.styleFrom(
                    foregroundColor: tema.colorScheme.error),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Eliminar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.texto});
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icono, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text(texto, style: TextStyle(color: color))),
        ],
      ),
    );
  }
}

class _EstadoVacio extends StatelessWidget {
  const _EstadoVacio({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.accion,
    required this.alPresionar,
  });
  final IconData icono;
  final String titulo;
  final String detalle;
  final String accion;
  final VoidCallback alPresionar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: tema.colorScheme.primary.withValues(alpha: 0.15),
              child: Icon(icono, size: 44, color: tema.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(titulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: tema.colorScheme.onSurface)),
            const SizedBox(height: 4),
            Text(detalle,
                textAlign: TextAlign.center,
                style: TextStyle(color: tema.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(180, 48)),
              onPressed: alPresionar,
              child: Text(accion),
            ),
          ],
        ),
      ),
    );
  }
}
