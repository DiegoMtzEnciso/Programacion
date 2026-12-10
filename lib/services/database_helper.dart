import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/libro.dart';
import 'api_service.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _db;

  // Se guarda el Future para que consultas simultáneas abran la base una sola vez.
  Future<Database> get database => _db ??= _abrir();

  Future<Database> _abrir() async {
    try {
      return await _abrirBase();
    } catch (_) {
      _db = null; // el siguiente intento vuelve a abrir en lugar de repetir el error
      rethrow;
    }
  }

  Future<Database> _abrirBase() async => openDatabase(
        join(await getDatabasesPath(), 'biblioteca.db'),
        version: 2,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE libros (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              titulo TEXT NOT NULL,
              autor TEXT NOT NULL,
              editorial TEXT NOT NULL,
              clasificacion TEXT NOT NULL CHECK (clasificacion IN ($_listaSql)),
              fechaEdicion TEXT NOT NULL
            )
          ''');
          await _precargar(db);
        },
        // v1 -> v2: las bases creadas antes de la precarga la reciben una vez.
        onUpgrade: (db, _, _) => _precargar(db),
      );

  /// Inserta los libros de assets/libros_ejemplo.json si la tabla está vacía.
  /// Sólo corre al crear o actualizar la base, así que si el usuario borra
  /// todos sus libros no vuelven a aparecer.
  static Future<void> _precargar(Database db) async {
    final total =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM libros'));
    if ((total ?? 0) > 0) return;
    final lote = db.batch();
    for (final l in await ApiService.librosDeEjemplo()) {
      if (esValido(l)) lote.insert('libros', l.toMap());
    }
    await lote.commit(noResult: true);
  }

  static final _listaSql =
      Libro.clasificaciones.map((c) => "'$c'").join(', ');
  static final _formatoFecha = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Regla de negocio: una de las 6 clasificaciones y fecha yyyy-MM-dd real.
  static bool esValido(Libro l) =>
      Libro.clasificaciones.contains(l.clasificacion) &&
      _formatoFecha.hasMatch(l.fechaEdicion) &&
      DateTime.tryParse(l.fechaEdicion) != null;

  static void _validar(Libro l) {
    if (!esValido(l)) {
      throw ArgumentError(
          'Clasificación "${l.clasificacion}" o fecha "${l.fechaEdicion}" no válida');
    }
  }

  Future<int> insertLibro(Libro libro) async {
    _validar(libro);
    return (await database).insert('libros', libro.toMap());
  }

  Future<List<Libro>> getLibros() => buscarLibros();

  /// Búsqueda por título y filtro por clasificación (null = todas).
  // shortcut: LIKE de SQLite ignora mayúsculas sólo en ASCII ("á" ≠ "Á"); normalizar si se necesita.
  Future<List<Libro>> buscarLibros({String texto = '', String? clasificacion}) async {
    final filtros = <String>[];
    final args = <Object>[];
    if (texto.trim().isNotEmpty) {
      filtros.add('titulo LIKE ?');
      args.add('%${texto.trim()}%');
    }
    if (clasificacion != null) {
      filtros.add('clasificacion = ?');
      args.add(clasificacion);
    }
    final rows = await (await database).query(
      'libros',
      where: filtros.isEmpty ? null : filtros.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'titulo COLLATE NOCASE',
    );
    return rows.map(Libro.fromMap).toList();
  }

  Future<int> contarLibros() async =>
      Sqflite.firstIntValue(
          await (await database).rawQuery('SELECT COUNT(*) FROM libros')) ??
      0;

  Future<int> updateLibro(Libro libro) async {
    _validar(libro);
    return (await database).update('libros', libro.toMap(),
        where: 'id = ?', whereArgs: [libro.id]);
  }

  Future<int> deleteLibro(int id) async =>
      (await database).delete('libros', where: 'id = ?', whereArgs: [id]);
}
