import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/libro.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async =>
      _db ??= await openDatabase(
        join(await getDatabasesPath(), 'biblioteca.db'),
        version: 1,
        onCreate: (db, version) => db.execute('''
          CREATE TABLE libros (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            autor TEXT NOT NULL,
            editorial TEXT NOT NULL,
            clasificacion TEXT NOT NULL,
            fechaEdicion TEXT NOT NULL
          )
        '''),
      );

  Future<int> insertLibro(Libro libro) async =>
      (await database).insert('libros', libro.toMap());

  Future<List<Libro>> getLibros() async {
    final rows = await (await database).query('libros', orderBy: 'titulo');
    return rows.map(Libro.fromMap).toList();
  }

  Future<int> updateLibro(Libro libro) async => (await database)
      .update('libros', libro.toMap(), where: 'id = ?', whereArgs: [libro.id]);

  Future<int> deleteLibro(int id) async =>
      (await database).delete('libros', where: 'id = ?', whereArgs: [id]);
}
