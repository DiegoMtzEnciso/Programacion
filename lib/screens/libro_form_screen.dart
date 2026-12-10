import 'package:flutter/material.dart';

import '../models/libro.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';

class LibroFormScreen extends StatefulWidget {
  final Libro? libro;
  const LibroFormScreen({super.key, this.libro});

  @override
  State<LibroFormScreen> createState() => _LibroFormScreenState();
}

class _LibroFormScreenState extends State<LibroFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.libro?.titulo);
  late final _autor = TextEditingController(text: widget.libro?.autor);
  late final _editorial = TextEditingController(text: widget.libro?.editorial);
  late final _fecha = TextEditingController(text: widget.libro?.fechaEdicion);
  late String? _clasificacion = widget.libro?.clasificacion;
  bool _buscando = false;

  static String _hoy() => DateTime.now().toIso8601String().substring(0, 10);

  Future<void> _buscarApi() async {
    final t = _titulo.text.trim();
    if (t.isEmpty) {
      _aviso('Escribe un título para buscar', error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _buscando = true);
    final r = await ApiService.buscarLibroPorTitulo(t);
    if (!mounted) return;
    setState(() => _buscando = false);
    if (r == null) {
      _aviso('No se encontró el libro', error: true);
      return;
    }
    _titulo.text = r['titulo']!;
    _autor.text = r['autor']!;
    _editorial.text = r['editorial']!;
    _aviso('Datos completados desde la API: revisa autor y editorial');
  }

  void _aviso(String msg, {bool error = false}) {
    final esquema = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        backgroundColor: error ? esquema.error : esquema.secondary,
        content: Row(children: [
          Icon(error ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(msg)),
        ]),
      ));
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final inicial = DateTime.tryParse(_fecha.text) ?? hoy;
    final f = await showDatePicker(
      context: context,
      helpText: 'Fecha de edición',
      initialDate: inicial.isAfter(hoy) ? hoy : inicial,
      firstDate: DateTime(1400),
      lastDate: hoy, // no se permiten fechas futuras
    );
    if (f != null) {
      setState(() => _fecha.text = f.toIso8601String().substring(0, 10));
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      _aviso('Revisa los campos marcados en rojo', error: true);
      return;
    }
    final libro = Libro(
      id: widget.libro?.id,
      titulo: _titulo.text.trim(),
      autor: _autor.text.trim(),
      editorial: _editorial.text.trim(),
      clasificacion: _clasificacion!,
      fechaEdicion: _fecha.text,
    );
    final db = DatabaseHelper.instance;
    widget.libro == null
        ? await db.insertLibro(libro)
        : await db.updateLibro(libro);
    if (mounted) Navigator.pop(context, true);
  }

  String? _obligatorio(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Este campo es obligatorio' : null;

  @override
  void dispose() {
    for (final c in [_titulo, _autor, _editorial, _fecha]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    const espacio = SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.libro == null ? 'Agregar libro' : 'Editar libro')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: _buscando ? null : _guardar,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Guardar'),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Bloque destacado: título + búsqueda en Open Library.
                Card(
                  color: esquema.secondaryContainer.withValues(alpha: 0.45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                        color: esquema.secondary.withValues(alpha: 0.4)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Encabezado(
                          icono: Icons.travel_explore,
                          titulo: 'Buscar en Open Library',
                          detalle:
                              'Escribe el título y completa autor y editorial automáticamente.',
                        ),
                        espacio,
                        TextFormField(
                          controller: _titulo,
                          textInputAction: TextInputAction.search,
                          onFieldSubmitted: (_) => _buscarApi(),
                          decoration: const InputDecoration(
                            labelText: 'Título',
                            prefixIcon: Icon(Icons.menu_book_outlined),
                          ),
                          validator: _obligatorio,
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                          onPressed: _buscando ? null : _buscarApi,
                          icon: _buscando
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.cloud_download_outlined),
                          label: Text(_buscando
                              ? 'Buscando…'
                              : 'Buscar en Open Library'),
                        ),
                      ],
                    ),
                  ),
                ),
                espacio,
                _Seccion(
                  icono: Icons.badge_outlined,
                  titulo: 'Datos del libro',
                  children: [
                    TextFormField(
                      controller: _autor,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Autor',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: _obligatorio,
                    ),
                    espacio,
                    TextFormField(
                      controller: _editorial,
                      decoration: const InputDecoration(
                        labelText: 'Editorial',
                        prefixIcon: Icon(Icons.apartment_outlined),
                      ),
                      validator: _obligatorio,
                    ),
                  ],
                ),
                espacio,
                _Seccion(
                  icono: Icons.tune,
                  titulo: 'Clasificación y fecha',
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _clasificacion,
                      decoration: const InputDecoration(
                        labelText: 'Clasificación',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: Libro.clasificaciones
                          .map((c) =>
                              DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _clasificacion = v),
                      validator: (v) =>
                          v == null ? 'Selecciona una clasificación' : null,
                    ),
                    espacio,
                    TextFormField(
                      controller: _fecha,
                      readOnly: true,
                      onTap: _elegirFecha,
                      decoration: InputDecoration(
                        labelText: 'Fecha de edición',
                        hintText: 'yyyy-MM-dd',
                        helperText: 'No puede ser una fecha futura',
                        prefixIcon: const Icon(Icons.event_outlined),
                        suffixIcon: IconButton(
                          tooltip: 'Elegir fecha',
                          icon: const Icon(Icons.calendar_month),
                          onPressed: _elegirFecha,
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Selecciona la fecha de edición';
                        }
                        if (v.compareTo(_hoy()) > 0) {
                          return 'La fecha no puede ser futura';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? detalle;
  const _Encabezado({required this.icono, required this.titulo, this.detalle});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, color: tema.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo,
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              if (detalle != null)
                Text(detalle!,
                    style: TextStyle(
                        color: tema.colorScheme.onSurfaceVariant,
                        fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Seccion extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final List<Widget> children;
  const _Seccion(
      {required this.icono, required this.titulo, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Encabezado(icono: icono, titulo: titulo),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}
