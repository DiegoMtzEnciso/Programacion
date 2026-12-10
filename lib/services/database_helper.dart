import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/libro.dart';
import '../models/usuario.dart';
import 'api_service.dart';

/// Error de una regla de usuarios con un mensaje listo para mostrar.
class ErrorUsuario implements Exception {
  const ErrorUsuario(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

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

  /// Cierra la base para que la siguiente consulta la vuelva a abrir.
  @visibleForTesting
  Future<void> cerrar() async {
    final abierta = _db;
    _db = null;
    if (abierta != null) await (await abierta).close();
  }

  Future<Database> _abrirBase() async => openDatabase(
        join(await getDatabasesPath(), 'biblioteca.db'),
        version: 3,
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
          await _crearUsuarios(db);
          await _precargar(db);
        },
        onUpgrade: (db, anterior, _) async {
          // v1 -> v2: las bases creadas antes de la precarga la reciben una vez.
          if (anterior < 2) await _precargar(db);
          // v2 -> v3: tabla de usuarios.
          if (anterior < 3) await _crearUsuarios(db);
        },
        // En cada apertura: el usuario demo siempre existe, sin duplicarse.
        onOpen: (db) => db.insert(
          'usuarios',
          {
            'nombre': 'Usuario Demo',
            'correo': correoDemo,
            'password': _hashPassword(passwordDemo),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        ),
      );

  static Future<void> _crearUsuarios(Database db) => db.execute('''
        CREATE TABLE IF NOT EXISTS usuarios (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nombre TEXT NOT NULL,
          correo TEXT NOT NULL UNIQUE,
          password TEXT NOT NULL
        )
      ''');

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

  // ------------------------------------------------------------------ Libros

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

  // ---------------------------------------------------------------- Usuarios

  static const correoDemo = 'demo@ucol.mx';
  static const passwordDemo = 'Demo1234';

  /// La columna password guarda "sal$sha256(sal:password)", nunca el texto.
  // shortcut: SHA-256 con sal, no un KDF lento (bcrypt/argon2); cambiarlo si la app maneja cuentas reales.
  static String _hashPassword(String password, [String? sal]) {
    sal ??= base64Url.encode(
        List<int>.generate(16, (_) => Random.secure().nextInt(256)));
    final huella = sha256.convert(utf8.encode('$sal:$password'));
    return '$sal\$$huella';
  }

  static bool _passwordCoincide(String password, String guardado) {
    final i = guardado.indexOf(r'$');
    return i > 0 &&
        _hashPassword(password, guardado.substring(0, i)) == guardado;
  }

  static String _normalizarCorreo(String correo) => correo.trim().toLowerCase();

  static void _validarDatos(String nombre, String correo) {
    if (nombre.trim().isEmpty) {
      throw const ErrorUsuario('El nombre es obligatorio');
    }
    if (!Usuario.esCorreoValido(correo)) {
      throw const ErrorUsuario('Formato de correo no válido');
    }
  }

  static void _validarPassword(String password) {
    if (password.length < Usuario.minimoPassword) {
      throw const ErrorUsuario(
          'La contraseña debe tener mínimo ${Usuario.minimoPassword} caracteres');
    }
  }

  Future<bool> _correoOcupado(Database db, String correo,
      {int? exceptoId}) async {
    final filas = await db.query(
      'usuarios',
      columns: ['id'],
      where: exceptoId == null ? 'correo = ?' : 'correo = ? AND id != ?',
      whereArgs: exceptoId == null ? [correo] : [correo, exceptoId],
      limit: 1,
    );
    return filas.isNotEmpty;
  }

  /// Crea una cuenta. Lanza [ErrorUsuario] si los datos no son válidos o el
  /// correo ya está registrado.
  Future<Usuario> registrarUsuario(
      String nombre, String correo, String password) async {
    _validarDatos(nombre, correo);
    _validarPassword(password);
    final db = await database;
    final c = _normalizarCorreo(correo);
    if (await _correoOcupado(db, c)) {
      throw const ErrorUsuario('Ese correo ya está registrado');
    }
    final id = await db.insert('usuarios', {
      'nombre': nombre.trim(),
      'correo': c,
      'password': _hashPassword(password),
    });
    return Usuario(id: id, nombre: nombre.trim(), correo: c);
  }

  /// Devuelve el usuario si el correo y la contraseña coinciden; si no, null.
  Future<Usuario?> autenticarUsuario(String correo, String password) async {
    final filas = await (await database).query('usuarios',
        where: 'correo = ?', whereArgs: [_normalizarCorreo(correo)], limit: 1);
    if (filas.isEmpty) return null;
    final fila = filas.first;
    return _passwordCoincide(password, fila['password'] as String)
        ? Usuario.fromMap(fila)
        : null;
  }

  /// Cambia nombre y correo. Lanza [ErrorUsuario] si el correo es de otro usuario.
  Future<Usuario> actualizarUsuario(int id, String nombre, String correo) async {
    _validarDatos(nombre, correo);
    final db = await database;
    final c = _normalizarCorreo(correo);
    if (await _correoOcupado(db, c, exceptoId: id)) {
      throw const ErrorUsuario('Ese correo ya pertenece a otro usuario');
    }
    final cambios = await db.update(
        'usuarios', {'nombre': nombre.trim(), 'correo': c},
        where: 'id = ?', whereArgs: [id]);
    if (cambios == 0) throw const ErrorUsuario('El usuario ya no existe');
    return Usuario(id: id, nombre: nombre.trim(), correo: c);
  }

  /// Verifica la contraseña actual contra SQLite y guarda la nueva. Lanza
  /// [ErrorUsuario] si la actual no coincide o la nueva no es válida.
  Future<void> cambiarPassword(
      int id, String passwordActual, String nuevaPassword) async {
    _validarPassword(nuevaPassword);
    final db = await database;
    final filas = await db.query('usuarios',
        columns: ['password'], where: 'id = ?', whereArgs: [id]);
    if (filas.isEmpty) throw const ErrorUsuario('El usuario ya no existe');
    if (!_passwordCoincide(passwordActual, filas.first['password'] as String)) {
      throw const ErrorUsuario('La contraseña actual no es correcta');
    }
    await db.update('usuarios', {'password': _hashPassword(nuevaPassword)},
        where: 'id = ?', whereArgs: [id]);
  }
}
