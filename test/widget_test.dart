import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pequena_app_biblioteca/models/libro.dart';
import 'package:pequena_app_biblioteca/screens/libro_form_screen.dart';
import 'package:pequena_app_biblioteca/screens/login_screen.dart';
import 'package:pequena_app_biblioteca/services/database_helper.dart';

Libro _libro({String clasificacion = 'Infantil', String fecha = '1943-04-06'}) =>
    Libro(
      id: 1,
      titulo: 'El principito',
      autor: 'Saint-Exupéry',
      editorial: 'Salamandra',
      clasificacion: clasificacion,
      fechaEdicion: fecha,
    );

/// Pantalla alta para que todo el formulario quede construido y visible.
void _pantallaAlta(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  test('Libro toMap/fromMap conserva los 6 campos', () {
    final l = _libro();
    expect(Libro.fromMap(l.toMap()).toMap(), l.toMap());
    expect(Libro.clasificaciones,
        ['General', 'Infantil', 'Juvenil', 'Académica', 'Novela', 'Ciencia']);
  });

  test('La BD sólo acepta las 6 clasificaciones y fechas yyyy-MM-dd', () {
    expect(DatabaseHelper.esValido(_libro()), isTrue);
    expect(DatabaseHelper.esValido(_libro(clasificacion: 'Terror')), isFalse);
    expect(DatabaseHelper.esValido(_libro(clasificacion: 'novela')), isFalse);
    expect(DatabaseHelper.esValido(_libro(fecha: '06/04/1943')), isFalse);
    expect(DatabaseHelper.esValido(_libro(fecha: '')), isFalse);
  });

  testWidgets('Login valida campos y credenciales', (tester) async {
    _pantallaAlta(tester);
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    final correo = find.byType(TextFormField).at(0);
    final password = find.byType(TextFormField).at(1);

    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('El correo es obligatorio'), findsOneWidget);
    expect(find.text('La contraseña es obligatoria'), findsOneWidget);

    await tester.enterText(correo, 'malo@ucol');
    await tester.enterText(password, '123');
    await tester.pump();
    expect(find.text('Formato de correo no válido'), findsOneWidget);
    expect(find.text('Mínimo 6 caracteres'), findsOneWidget);

    await tester.enterText(correo, 'otro@ucol.mx');
    await tester.enterText(password, 'Incorrecta1');
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Correo o contraseña incorrectos'), findsOneWidget);

    await tester.tap(find.text('Usar'));
    await tester.pump();
    expect(tester.widget<TextFormField>(correo).controller!.text, 'demo@ucol.mx');
    expect(tester.widget<TextFormField>(password).controller!.text, 'Demo1234');
  });

  testWidgets('Formulario exige todos los campos antes de guardar',
      (tester) async {
    _pantallaAlta(tester);
    await tester.pumpWidget(const MaterialApp(home: LibroFormScreen()));

    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(find.text('Este campo es obligatorio'), findsNWidgets(3));
    expect(find.text('Selecciona una clasificación'), findsOneWidget);
    expect(find.text('Selecciona la fecha de edición'), findsOneWidget);
    expect(find.text('Revisa los campos marcados en rojo'), findsOneWidget);

    // Deja que el SnackBar termine para no dejar temporizadores pendientes.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('Editar un libro con clasificación inválida no rompe el formulario',
      (tester) async {
    _pantallaAlta(tester);
    await tester.pumpWidget(MaterialApp(
        home: LibroFormScreen(libro: _libro(clasificacion: 'Terror'))));
    expect(find.text('Editar libro'), findsOneWidget);
    expect(find.text('Terror'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
