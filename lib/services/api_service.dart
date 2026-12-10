import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../models/libro.dart';

class ApiService {
  /// Devuelve {titulo, autor, editorial} o null si no se encontró.
  /// Si no hay internet, busca en assets/libros_ejemplo.json.
  static Future<Map<String, String>?> buscarLibroPorTitulo(String titulo) async {
    try {
      // Sin "fields", Open Library ya no incluye publisher en la respuesta.
      final uri = Uri.https('openlibrary.org', '/search.json',
          {'q': titulo, 'fields': 'title,author_name,publisher', 'limit': '1'});
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final docs = jsonDecode(res.body)['docs'] as List;
        if (docs.isEmpty) return null;
        final d = docs[0];
        return {
          'titulo': d['title'] ?? '',
          'autor': (d['author_name'] as List?)?.first ?? '',
          'editorial': (d['publisher'] as List?)?.first ?? '',
        };
      }
    } catch (_) {
      // Sin conexión o error: se usa el respaldo local.
    }
    return _buscarEnEjemplos(titulo);
  }

  static Future<Map<String, String>?> _buscarEnEjemplos(String titulo) async {
    final lista = jsonDecode(
            await rootBundle.loadString('assets/libros_ejemplo.json')) as List;
    final q = titulo.toLowerCase();
    for (final j in lista) {
      final l = Libro.fromJson(j);
      if (l.titulo.toLowerCase().contains(q)) {
        return {'titulo': l.titulo, 'autor': l.autor, 'editorial': l.editorial};
      }
    }
    return null;
  }
}
