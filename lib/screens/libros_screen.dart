import 'package:flutter/material.dart';

import '../models/libro.dart';
import '../services/database_helper.dart';
import 'libro_form_screen.dart';

class LibrosScreen extends StatefulWidget {
  const LibrosScreen({super.key});

  @override
  State<LibrosScreen> createState() => _LibrosScreenState();
}

class _LibrosScreenState extends State<LibrosScreen> {
  List<Libro> _libros = [];
  String _busqueda = '';
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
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
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar este libro?'),
        content: Text(libro.titulo),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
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

  @override
  Widget build(BuildContext context) {
    final filtrados = _libros
        .where((l) => l.titulo.toLowerCase().contains(_busqueda.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mis libros')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar por título',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : filtrados.isEmpty
                    ? Center(
                        child: Text(
                          _libros.isEmpty
                              ? 'No hay libros, agrega el primero'
                              : 'Ningún libro coincide con la búsqueda',
                          style: const TextStyle(fontSize: 18),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: filtrados.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final l = filtrados[i];
                          return ListTile(
                            leading: const Icon(Icons.book),
                            title: Text(l.titulo),
                            subtitle: Text('${l.autor} · ${l.clasificacion}'),
                            onTap: () => _abrirFormulario(l),
                            trailing: IconButton(
                              tooltip: 'Eliminar',
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _eliminar(l),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
