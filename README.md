# Pequeña APP Biblioteca

Aplicación Flutter para administrar un catálogo personal de libros (CRUD) con persistencia local en SQLite y autocompletado de datos desde la API pública de Open Library.

Proyecto de la materia **Programación de aplicaciones**, 5° A, Facultad de Telemática, Universidad de Colima.
Alumno: Diego Emiliano Martínez Enciso (20215319).

## Funcionalidades

- Inicio de sesión con validación de correo y contraseña (usuario de prueba local).
- Usuarios en SQLite: crear cuenta, iniciar sesión, editar nombre y correo, y cambiar la contraseña desde "Mi perfil". Las contraseñas se guardan como huella SHA-256 con sal.
- Pantalla de inicio con la presentación del proyecto, el contador de libros y accesos a "Mis libros", "Agregar libro" y el cambio de tema.
- Lista de libros en tarjetas (título, autor, editorial, fecha y clasificación), con buscador por título y filtro por clasificación hechos en SQL.
- Al crear la base por primera vez se precargan los 5 libros de `assets/libros_ejemplo.json`.
- Agregar, editar y eliminar libros (con diálogo de confirmación).
- Formulario con todos los campos obligatorios, selector de fecha y bloqueo de fechas futuras.
- Botón para autocompletar título, autor y editorial desde Open Library. Si no hay internet o no hay resultados, usa el respaldo local (`assets/libros_ejemplo.json`) e indica de dónde vinieron los datos.
- Tema claro u oscuro con un clic (botón de luna/sol), con una transición de vidrio esmerilado (*glass crossfade*).
- Los datos persisten al cerrar y volver a abrir la app.

## Requisitos

- Flutter 3.47 o superior (Dart 3.13)
- Para Android: Android SDK y un dispositivo o emulador
- Para web: Google Chrome

Dependencias (ya declaradas en `pubspec.yaml`): `sqflite`, `sqflite_common_ffi_web`, `path`, `http`, `crypto`; para pruebas, `sqflite_common_ffi`.

## Instalación

```bash
git clone https://github.com/DiegoMtzEnciso/Programacion.git
cd Programacion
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
  main.dart                      Arranque, temas claro/oscuro, glass crossfade y BD web
  theme/app_theme.dart           temaApp (ValueNotifier<ThemeMode>) y temas
  widgets/glass.dart             GlassCard, GlassBackground, ThemeToggleButton, GlassThemeTransition
  models/libro.dart              Modelo Libro: toMap, fromMap, fromJson
  models/usuario.dart            Modelo Usuario y sesionActual
  services/database_helper.dart  SQLite: precarga, insertLibro, getLibros, buscarLibros, updateLibro, deleteLibro
  services/api_service.dart      Open Library: buscarLibroPorTitulo (+ respaldo local)
  screens/login_screen.dart      Inicio de sesión y cerrarSesion()
  screens/inicio_screen.dart     Presentación del proyecto y accesos a los módulos
  screens/perfil_screen.dart     Mi perfil: datos de la cuenta y cambio de contraseña
  screens/libros_screen.dart     Lista, buscador y eliminación
  screens/libro_form_screen.dart Formulario para agregar y editar
assets/libros_ejemplo.json       5 libros de precarga y respaldo sin internet
web/sqlite3.wasm, sqflite_sw.js  Motor SQLite para la versión web
test/widget_test.dart            5 pruebas: modelo, reglas de la BD y validadores de login y formulario
test/usuarios_test.dart          5 pruebas de usuarios contra SQLite real (sqflite_common_ffi)
Proyecto APP_Ordinario/          Entregables: documentación, bitácora, pruebas y evidencias
```
