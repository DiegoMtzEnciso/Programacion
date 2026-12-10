import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:pequena_app_biblioteca/services/database_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show sqfliteFfiInit, databaseFactoryFfi;

/// Pruebas con SQLite real (FFI) sobre un archivo biblioteca.db temporal.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // para leer libros_ejemplo.json
  final bd = DatabaseHelper.instance;
  late String ruta;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    ruta = join(await getDatabasesPath(), 'biblioteca.db');
  });

  setUp(() async {
    await bd.cerrar();
    await deleteDatabase(ruta);
  });

  tearDownAll(() async {
    await bd.cerrar();
    await deleteDatabase(ruta);
  });

  Future<int> filasDemo() async => Sqflite.firstIntValue(await (await bd.database)
      .rawQuery("SELECT COUNT(*) FROM usuarios WHERE correo = 'demo@ucol.mx'"))!;

  test('El usuario demo existe una sola vez y la contraseña no se guarda en texto', () async {
    expect((await bd.autenticarUsuario('demo@ucol.mx', 'Demo1234'))?.nombre,
        'Usuario Demo');
    expect(await bd.autenticarUsuario('DEMO@ucol.mx ', 'Demo1234'), isNotNull);
    expect(await bd.autenticarUsuario('demo@ucol.mx', 'demo1234'), isNull);

    await bd.cerrar(); // reabrir no lo duplica
    expect(await filasDemo(), 1);

    final guardada = (await (await bd.database)
            .query('usuarios', where: "correo = 'demo@ucol.mx'"))
        .first['password'] as String;
    expect(guardada, isNot(contains('Demo1234')));
  });

  test('Registrar valida correo repetido y contraseña corta', () async {
    final ana = await bd.registrarUsuario('Ana López', 'Ana@UCol.mx', 'secreta1');
    expect(ana.correo, 'ana@ucol.mx');
    expect((await bd.autenticarUsuario('ana@ucol.mx', 'secreta1'))?.id, ana.id);

    await expectLater(bd.registrarUsuario('Otra', 'ana@ucol.mx', 'abcdef'),
        throwsA(isA<ErrorUsuario>()));
    await expectLater(bd.registrarUsuario('Beto', 'beto@ucol.mx', '123'),
        throwsA(isA<ErrorUsuario>()));
    await expectLater(bd.registrarUsuario('Beto', 'beto@ucol', 'abcdef'),
        throwsA(isA<ErrorUsuario>()));
  });

  test('Actualizar perfil no permite el correo de otro usuario', () async {
    final ana = await bd.registrarUsuario('Ana', 'ana@ucol.mx', 'secreta1');
    await expectLater(bd.actualizarUsuario(ana.id, 'Ana', 'demo@ucol.mx'),
        throwsA(isA<ErrorUsuario>()));

    final editada =
        await bd.actualizarUsuario(ana.id, 'Ana María', 'ana.maria@ucol.mx');
    expect(editada.nombre, 'Ana María');
    expect(await bd.autenticarUsuario('ana@ucol.mx', 'secreta1'), isNull);
    expect((await bd.autenticarUsuario('ana.maria@ucol.mx', 'secreta1'))?.nombre,
        'Ana María');
  });

  test('Cambiar contraseña verifica la actual y persiste al reabrir', () async {
    final demo = (await bd.autenticarUsuario('demo@ucol.mx', 'Demo1234'))!;
    await expectLater(bd.cambiarPassword(demo.id, 'incorrecta', 'Nueva123'),
        throwsA(isA<ErrorUsuario>()));
    await expectLater(bd.cambiarPassword(demo.id, 'Demo1234', '123'),
        throwsA(isA<ErrorUsuario>()));

    await bd.cambiarPassword(demo.id, 'Demo1234', 'Nueva123');
    await bd.cerrar(); // simula cerrar y volver a abrir la app
    expect(await bd.autenticarUsuario('demo@ucol.mx', 'Demo1234'), isNull);
    expect(await bd.autenticarUsuario('demo@ucol.mx', 'Nueva123'), isNotNull);
    expect(await filasDemo(), 1);
  });

  test('Una base v2 (sin usuarios) migra a v3 sin perder libros', () async {
    final v2 = await openDatabase(ruta, version: 2, onCreate: (db, _) async {
      await db.execute('CREATE TABLE libros (id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'titulo TEXT NOT NULL, autor TEXT NOT NULL, editorial TEXT NOT NULL, '
          'clasificacion TEXT NOT NULL, fechaEdicion TEXT NOT NULL)');
      await db.insert('libros', {
        'titulo': 'Mi libro',
        'autor': 'Yo',
        'editorial': 'Casa',
        'clasificacion': 'General',
        'fechaEdicion': '2020-01-01',
      });
    });
    await v2.close();

    expect(await bd.contarLibros(), 1);
    expect(await bd.autenticarUsuario('demo@ucol.mx', 'Demo1234'), isNotNull);
  });
}
