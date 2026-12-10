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
      _aviso('Escribe un título para buscar');
      return;
    }
    setState(() => _buscando = true);
    final r = await ApiService.buscarLibroPorTitulo(t);
    if (!mounted) return;
    setState(() => _buscando = false);
    if (r == null) {
      _aviso('No se encontró el libro');
      return;
    }
    _titulo.text = r['titulo']!;
    _autor.text = r['autor']!;
    _editorial.text = r['editorial']!;
    _aviso('Datos completados desde la API');
  }

  void _aviso(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final inicial = DateTime.tryParse(_fecha.text) ?? hoy;
    final f = await showDatePicker(
      context: context,
      initialDate: inicial.isAfter(hoy) ? hoy : inicial,
      firstDate: DateTime(1400),
      lastDate: hoy, // no se permiten fechas futuras
    );
    if (f != null) setState(() => _fecha.text = f.toIso8601String().substring(0, 10));
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final libro = Libro(
      id: widget.libro?.id,
      titulo: _titulo.text.trim(),
      autor: _autor.text.trim(),
      editorial: _editorial.text.trim(),
      clasificacion: _clasificacion!,
      fechaEdicion: _fecha.text,
    );
    final db = DatabaseHelper.instance;
    widget.libro == null ? await db.insertLibro(libro) : await db.updateLibro(libro);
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
    const borde = OutlineInputBorder();
    const espacio = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.libro == null ? 'Agregar libro' : 'Editar libro')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(labelText: 'Título', border: borde),
              validator: _obligatorio,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _buscando ? null : _buscarApi,
              icon: _buscando
                  ? const SizedBox(
                      width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.cloud_download),
              label: const Text('Buscar datos por título (API)'),
            ),
            espacio,
            TextFormField(
              controller: _autor,
              decoration: const InputDecoration(labelText: 'Autor', border: borde),
              validator: _obligatorio,
            ),
            espacio,
            TextFormField(
              controller: _editorial,
              decoration: const InputDecoration(labelText: 'Editorial', border: borde),
              validator: _obligatorio,
            ),
            espacio,
            DropdownButtonFormField<String>(
              initialValue: _clasificacion,
              decoration: const InputDecoration(labelText: 'Clasificación', border: borde),
              items: Libro.clasificaciones
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _clasificacion = v),
              validator: (v) => v == null ? 'Selecciona una clasificación' : null,
            ),
            espacio,
            TextFormField(
              controller: _fecha,
              readOnly: true,
              onTap: _elegirFecha,
              decoration: const InputDecoration(
                labelText: 'Fecha de edición (yyyy-MM-dd)',
                border: borde,
                suffixIcon: Icon(Icons.calendar_today),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Selecciona la fecha de edición';
                if (v.compareTo(_hoy()) > 0) return 'La fecha no puede ser futura';
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
