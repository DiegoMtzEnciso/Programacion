import 'package:flutter_test/flutter_test.dart';
import 'package:pequena_app_biblioteca/models/libro.dart';

void main() {
  test('Libro toMap/fromMap conserva los 6 campos', () {
    final l = Libro(
      id: 1,
      titulo: 'El principito',
      autor: 'Saint-Exupéry',
      editorial: 'Salamandra',
      clasificacion: 'Infantil',
      fechaEdicion: '1943-04-06',
    );
    expect(Libro.fromMap(l.toMap()).toMap(), l.toMap());
    expect(Libro.clasificaciones.length, 6);
  });
}
