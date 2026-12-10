import 'package:flutter/material.dart';

import '../models/libro.dart';
import '../services/database_helper.dart';
import 'libro_form_screen.dart';
import 'login_screen.dart';

const _todas = 'Todas';

// Color suave (fondo, texto) del badge de cada clasificación.
const _coloresClasificacion = {
  'General': (Color(0xFFECEFF1), Color(0xFF37474F)),
  'Infantil': (Color(0xFFFFF3E0), Color(0xFFB45309)),
  'Juvenil': (Color(0xFFF3E5F5), Color(0xFF6A1B9A)),
  'Académica': (Color(0xFFE8EAF6), Color(0xFF283593)),
  'Novela': (Color(0xFFFCE4EC), Color(0xFFAD1457)),
  'Ciencia': (Color(0xFFE0F2F1), Color(0xFF00695C)),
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

class LibrosScreen extends StatefulWidget {
  const LibrosScreen({super.key});

  @override
  State<LibrosScreen> createState() => _LibrosScreenState();
}

class _LibrosScreenState extends State<LibrosScreen> {
  final _buscador = TextEditingController();
  List<Libro> _libros = [];
  String _filtro = _todas;
  bool _cargando = true;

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
    final libros = await DatabaseHelper.instance.getLibros();
    setState(() {
      _libros = libros;
      _cargando = false;
    });
  }

  Future<void> _abrirFormulario([Libro? libro]) async {
    final guardado = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => LibroFormScreen(libro: libro)));
    if (guardado == true) _cargar();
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
                  minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseHelper.instance.deleteLibro(libro.id!);
      _cargar();
    }
  }

  void _cerrarSesion() => Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (_) => const LoginScreen()));

  void _limpiarFiltros() => setState(() {
        _buscador.clear();
        _filtro = _todas;
      });

  @override
  Widget build(BuildContext context) {
    final busqueda = _buscador.text.toLowerCase();
    final filtrados = _libros
        .where((l) => l.titulo.toLowerCase().contains(busqueda))
        .where((l) => _filtro == _todas || l.clasificacion == _filtro)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis libros'),
        actions: [
          if (!_cargando)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${filtrados.length} ${filtrados.length == 1 ? 'libro' : 'libros'}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo libro'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _buscador,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar por título',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _buscador.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar búsqueda',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_buscador.clear),
                      ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2)),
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
                      onSelected: (_) => setState(() => _filtro = c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _libros.isEmpty
                    ? _EstadoVacio(
                        icono: Icons.library_books_outlined,
                        titulo: 'No hay libros, agrega el primero',
                        detalle: 'Tus libros aparecerán aquí.',
                        accion: 'Agregar libro',
                        alPresionar: () => _abrirFormulario(),
                      )
                    : filtrados.isEmpty
                        ? _EstadoVacio(
                            icono: Icons.search_off,
                            titulo: 'Ningún libro coincide con la búsqueda',
                            detalle: 'Prueba con otro título o clasificación.',
                            accion: 'Limpiar filtros',
                            alPresionar: _limpiarFiltros,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                            itemCount: filtrados.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, i) => _TarjetaLibro(
                              libro: filtrados[i],
                              alEditar: () => _abrirFormulario(filtrados[i]),
                              alEliminar: () => _eliminar(filtrados[i]),
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaLibro extends StatelessWidget {
  final Libro libro;
  final VoidCallback alEditar;
  final VoidCallback alEliminar;

  const _TarjetaLibro(
      {required this.libro, required this.alEditar, required this.alEliminar});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final (fondo, texto) = _coloresClasificacion[libro.clasificacion] ??
        (const Color(0xFFECEFF1), const Color(0xFF37474F));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alEditar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(libro.titulo,
                        style: tema.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: fondo, borderRadius: BorderRadius.circular(20)),
                    child: Text(libro.clasificacion,
                        style: TextStyle(
                            color: texto,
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
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String texto;
  const _Dato({required this.icono, required this.texto});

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
  final IconData icono;
  final String titulo;
  final String detalle;
  final String accion;
  final VoidCallback alPresionar;

  const _EstadoVacio({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.accion,
    required this.alPresionar,
  });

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
              backgroundColor: tema.colorScheme.secondaryContainer,
              child: Icon(icono,
                  size: 44, color: tema.colorScheme.onSecondaryContainer),
            ),
            const SizedBox(height: 16),
            Text(titulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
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
