import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../models/libro.dart';

class ApiService {
  static const fuenteOpenLibrary = 'Open Library';
  static const fuenteLocal = 'respaldo local';

  /// Devuelve {titulo, autor, editorial, fuente} o null si no se encontró.
  /// Si no hay internet, la API falla o no hay resultados, busca en
  /// assets/libros_ejemplo.json; ese respaldo también trae fechaEdicion.
  static Future<Map<String, String>?> buscarLibroPorTitulo(String titulo) async {
    try {
      // Sin "fields", Open Library ya no incluye publisher en la respuesta.
      final uri = Uri.https('openlibrary.org', '/search.json',
          {'q': titulo, 'fields': 'title,author_name,publisher', 'limit': '1'});
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final docs = (jsonDecode(res.body)['docs'] as List?) ?? const [];
        if (docs.isNotEmpty) {
          final d = docs[0] as Map<String, dynamic>;
          return {
            'titulo': (d['title'] as String?) ?? titulo,
            'autor': _primero(d['author_name']),
            'editorial': _primero(d['publisher']),
            'fuente': fuenteOpenLibrary,
          };
        }
      }
    } catch (_) {
      // Sin conexión, tiempo agotado o JSON inesperado: se usa el respaldo.
    }
    return _buscarEnEjemplos(titulo);
  }

  static String _primero(Object? lista) =>
      lista is List && lista.isNotEmpty ? '${lista.first}' : '';

  /// Los 5 libros de assets/libros_ejemplo.json (respaldo y precarga de la BD).
  static Future<List<Libro>> librosDeEjemplo() async {
    final lista = jsonDecode(
        await rootBundle.loadString('assets/libros_ejemplo.json')) as List;
    return lista.map((j) => Libro.fromJson(j as Map<String, dynamic>)).toList();
  }

  static Future<Map<String, String>?> _buscarEnEjemplos(String titulo) async {
    final q = titulo.toLowerCase();
    for (final l in await librosDeEjemplo()) {
      if (l.titulo.toLowerCase().contains(q)) {
        return {
          'titulo': l.titulo,
          'autor': l.autor,
          'editorial': l.editorial,
          'fechaEdicion': l.fechaEdicion,
          'fuente': fuenteLocal,
        };
      }
    }
    return null;
  }
}
