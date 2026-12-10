# Pequeña APP Biblioteca

Aplicación Flutter para administrar un catálogo personal de libros (CRUD) con persistencia local en SQLite y autocompletado de datos desde la API pública de Open Library.

Proyecto de la materia **Programación de aplicaciones**, 5° A, Facultad de Telemática, Universidad de Colima.
Alumno: Diego Emiliano Martínez Enciso (20215319).

## Funcionalidades

- Inicio de sesión con validación de correo y contraseña (usuario de prueba local).
- Lista de libros con título, autor y clasificación, y buscador por título.
- Agregar, editar y eliminar libros (con diálogo de confirmación).
- Formulario con todos los campos obligatorios, selector de fecha y bloqueo de fechas futuras.
- Botón para autocompletar título, autor y editorial desde Open Library, con respaldo local (`assets/libros_ejemplo.json`) si no hay internet.
- Los datos persisten al cerrar y volver a abrir la app.

## Requisitos

- Flutter 3.47 o superior (Dart 3.13)
- Para Android: Android SDK y un dispositivo o emulador
- Para web: Google Chrome

Dependencias (ya declaradas en `pubspec.yaml`): `sqflite`, `sqflite_common_ffi_web`, `path`, `http`.

## Instalación

```bash
git clone https://github.com/DiegoMtzEnciso/pequena-app-biblioteca.git
cd pequena-app-biblioteca
flutter pub get
```

## Cómo correrla

En Chrome (SQLite en WebAssembly; los datos se guardan en el navegador):

```bash
flutter run -d chrome
```

En un dispositivo o emulador Android:

```bash
flutter run
```

Generar el APK:

```bash
flutter build apk --release
# queda en build/app/outputs/flutter-apk/app-release.apk
```

## Usuario de prueba

| Correo | Contraseña |
|---|---|
| demo@ucol.mx | Demo1234 |

Es un usuario de demostración fijo en el código; la app no usa ni guarda contraseñas reales.

## Estructura de carpetas

```
lib/
  main.dart                      Arranque, tema (AppBar azul oscuro) y fábrica de BD para web
  models/libro.dart              Modelo Libro: toMap, fromMap, fromJson
  services/database_helper.dart  SQLite: insertLibro, getLibros, updateLibro, deleteLibro
  services/api_service.dart      Open Library: buscarLibroPorTitulo (+ respaldo local)
  screens/login_screen.dart      Inicio de sesión
  screens/libros_screen.dart     Lista, buscador y eliminación
  screens/libro_form_screen.dart Formulario para agregar y editar
assets/libros_ejemplo.json       5 libros de respaldo sin internet
web/sqlite3.wasm, sqflite_sw.js  Motor SQLite para la versión web
test/widget_test.dart            Prueba del modelo
Proyecto APP_Ordinario/          Entregables: documentación, bitácora, pruebas y evidencias
```
