# 1. Portada

<div align="center">

**UNIVERSIDAD DE COLIMA**

**Facultad de Telemática**

Programación de aplicaciones – 5° A

<br>

# Pequeña APP Biblioteca

### Documento técnico – Segundo instrumento

<br>

**Alumno:** Diego Emiliano Martínez Enciso

**Matrícula:** 20215319

<br>

Colima, Col., 10 de diciembre de 2026

Entrega en Laboratorio 4

</div>

<div style="page-break-after: always;"></div>

# 2. Introducción

La **Pequeña APP Biblioteca** es una aplicación móvil y web desarrollada con **Flutter** y **Dart** que permite a un usuario llevar el catálogo de sus libros. Cada libro se registra con título, autor, editorial, clasificación y fecha de edición, y se guarda en una base de datos **SQLite local**, de modo que la información permanece aunque la aplicación se cierre.

Para facilitar la captura, el formulario puede autocompletar el título, el autor y la editorial consultando la API pública de **Open Library** mediante una petición HTTP que devuelve JSON. Si no hay conexión, se usa un archivo JSON local con libros de ejemplo.

El acceso está protegido por una pantalla de inicio de sesión con validaciones de formato y un usuario de prueba.

# 3. Planteamiento del problema

Llevar el registro de libros en papel o en hojas de cálculo provoca datos incompletos (sin autor o sin editorial), errores de captura (fechas inválidas o futuras, clasificaciones inconsistentes) y pérdida de información. Además, escribir a mano los datos bibliográficos de cada libro es lento.

Se necesita una aplicación sencilla que:

- obligue a capturar todos los datos y los valide,
- guarde la información de forma persistente en el propio dispositivo, sin depender de un servidor,
- ayude a llenar los datos consultando una fuente bibliográfica pública,
- y permita consultar, buscar, modificar y eliminar los registros de forma intuitiva.

# 4. Objetivos

## 4.1 Objetivo general

Desarrollar una aplicación en Flutter que permita administrar un catálogo de libros (alta, consulta, modificación y baja) con persistencia local en SQLite y consumo de una API REST con JSON.

## 4.2 Objetivos específicos

1. Implementar un inicio de sesión con validación de correo (formato) y contraseña (mínimo 6 caracteres).
2. Diseñar el modelo `Libro` con sus conversiones `toMap()`, `fromMap()` y `fromJson()`.
3. Crear la tabla `libros` en SQLite y las operaciones `insertLibro`, `getLibros`, `updateLibro` y `deleteLibro`.
4. Consumir el endpoint `search.json` de Open Library para autocompletar título, autor y editorial, con respaldo local sin internet.
5. Construir una interfaz limpia con lista, buscador por título, formulario validado, selector de fecha y confirmación de eliminación.
6. Verificar el funcionamiento con una matriz de pruebas y generar el APK de la aplicación.

# 5. Justificación

- **Flutter** permite compilar el mismo código para Android y web (Chrome), lo que facilita probar en la computadora del laboratorio y entregar un APK.
- **SQLite** es una base de datos relacional embebida, sin servidor ni costo, y es suficiente para un catálogo personal; garantiza que los datos sobrevivan al cierre de la app.
- **Open Library** es una API abierta que no requiere llave, por lo que no hay credenciales que proteger ni registro previo.
- Las validaciones en el formulario evitan registros incompletos y fechas imposibles, que eran el principal problema del registro manual.

# 6. Tecnologías y herramientas

| Tecnología / herramienta | Versión | Uso en el proyecto |
|---|---|---|
| Flutter | 3.47.7 (stable) | Framework de interfaz multiplataforma |
| Dart | 3.13.5 | Lenguaje de programación |
| sqflite | 2.4.6 | Acceso a SQLite en Android/iOS |
| sqflite_common_ffi_web | 1.3.2 | SQLite en Chrome (WebAssembly + IndexedDB) |
| path | 1.9.1 | Construir la ruta del archivo `biblioteca.db` |
| http | 1.6.0 | Peticiones GET a Open Library |
| flutter_lints | 6.0.0 | Reglas de análisis estático |
| Open Library Search API | – | Fuente de datos bibliográficos (JSON) |
| Material Design 3 | incluido en Flutter | Componentes visuales |
| Google Chrome / Chromium | – | Ejecución y pruebas de la versión web |
| Android SDK | – | Compilación del APK |
| Git y GitHub | – | Control de versiones |
| Claude Code (Anthropic) | – | Asistente de IA para generar código, diagnosticar errores y documentar |

# 7. Requerimientos

## 7.1 Requerimientos funcionales

| ID | Requerimiento |
|---|---|
| RF-01 | El sistema debe pedir correo y contraseña para entrar. |
| RF-02 | El correo es obligatorio y debe tener formato válido; la contraseña es obligatoria y de mínimo 6 caracteres. Los errores se muestran debajo de cada campo. |
| RF-03 | Sólo el usuario de prueba `demo@ucol.mx` / `Demo1234` puede entrar; de lo contrario se muestra un error. |
| RF-04 | Mostrar la lista de libros con título, autor y clasificación. |
| RF-05 | Buscar en la lista por título. |
| RF-06 | Mostrar "No hay libros, agrega el primero" cuando no haya registros. |
| RF-07 | Agregar un libro desde un botón flotante. |
| RF-08 | Editar un libro al tocarlo en la lista. |
| RF-09 | Eliminar un libro previa confirmación "¿Eliminar este libro?". |
| RF-10 | En el formulario, todos los campos son obligatorios; la fecha se elige con selector y no puede ser futura. |
| RF-11 | Autocompletar título, autor y editorial consultando Open Library por título. |
| RF-12 | Si no hay internet, usar `assets/libros_ejemplo.json` como respaldo. |
| RF-13 | Al guardar, regresar a la lista actualizada. |

## 7.2 Requerimientos no funcionales

| ID | Requerimiento |
|---|---|
| RNF-01 | Desarrollado en Flutter/Dart; sin Firebase. |
| RNF-02 | Persistencia local en SQLite; los datos sobreviven al cierre de la app. |
| RNF-03 | Consumo de API con el paquete `http` y JSON. |
| RNF-04 | Interfaz limpia (Material 3): AppBar azul marino, botones grandes (52 px de alto), mensajes de error claros en español. |
| RNF-05 | Funciona en Android (APK) y en Chrome. |
| RNF-06 | La consulta a la API tiene un tiempo límite de 10 segundos. |

# 8. Diseño

## 8.1 Flujo de navegación

```mermaid
flowchart LR
    A[LoginScreen] -- credenciales correctas<br>pushReplacement --> B[LibrosScreen]
    B -- Nuevo libro --> C[LibroFormScreen<br>Agregar libro]
    B -- tocar libro --> D[LibroFormScreen<br>Editar libro]
    C -- Guardar: pop true --> B
    D -- Guardar: pop true --> B
    B -- Eliminar --> E{¿Eliminar este libro?}
    E -- Eliminar --> B
    E -- Cancelar --> B
```

Se usa `Navigator.pushReplacement` al entrar para que el botón "atrás" no regrese al login. El formulario devuelve `true` con `Navigator.pop(context, true)` y la lista vuelve a consultar SQLite sólo en ese caso.

## 8.2 Diseño visual

El tema se define en `main.dart` con `ThemeData(useMaterial3: true)`:

| Elemento | Valor |
|---|---|
| Color principal (AppBar, botones, foco) | Azul marino `#1E2A5A` (semilla de `ColorScheme.fromSeed`) |
| Color de acento (botón "Nuevo libro", avisos de éxito) | Teal `#0F8B7D` |
| Fondo de pantallas | Neutro suave `#F5F7FB` |
| Tarjetas (`CardThemeData`) | Blancas, sin sombra, borde sutil `outlineVariant`, esquinas de 16 px |
| Campos (`InputDecorationTheme`) | Fondo blanco, esquinas de 14 px, icono al inicio, borde de 2 px al enfocar |
| Botones principales | 52 px de alto, esquinas de 14 px, texto de 16 px en negritas |
| `SnackBar` | Flotante, verde azulado si es éxito y rojo si es error, con icono |

Criterios de UX aplicados:

- **Jerarquía:** el título del libro va en negritas; autor, editorial y fecha van en gris con iconos pequeños; la clasificación es un badge de color propio (por ejemplo, Novela en rosa y Ciencia en verde azulado).
- **Retroalimentación:** errores en rojo debajo de cada campo y validación al escribir en el login; indicador de carga mientras responde la API; avisos en `SnackBar`.
- **Prevención de errores:** la fecha es de sólo lectura y se elige con calendario; los días futuros están bloqueados; eliminar pide confirmación.
- **Acciones visibles:** botones "Editar" y "Eliminar" en cada tarjeta, "Nuevo libro" siempre visible y "Guardar" fijo al pie del formulario.
- **Estados vacíos:** distinguen "no hay libros" de "ningún resultado", y cada uno ofrece una acción (agregar o limpiar filtros).

# 9. Interfaces

> Las imágenes se encuentran en `Evidencias/Capturas/` (ver `Evidencias/GuionYCapturas.md`).

### 9.1 Inicio de sesión con error
![Login con error](../Evidencias/Capturas/01_login_error.png)

Validaciones del correo y de la contraseña debajo de cada campo, y mensaje "Correo o contraseña incorrectos" cuando las credenciales no coinciden.

### 9.2 Inicio de sesión correcto
![Login correcto](../Evidencias/Capturas/02_login_correcto.png)

Encabezado "Biblioteca UdeC" con el logotipo y una tarjeta con dos campos: correo (icono de sobre) y contraseña (icono de candado y botón para mostrarla u ocultarla). Abajo están el botón "Entrar", el chip "Autocompletar demo" y las credenciales de prueba visibles.

### 9.3 Lista vacía
![Lista vacía](../Evidencias/Capturas/03_lista_vacia.png)

En la barra superior están el título "Mis libros", el contador de libros visibles y el botón para cerrar sesión. Debajo van el buscador redondeado (con botón para limpiar) y los chips de clasificación (Todas, General, Infantil, Juvenil, Académica, Novela, Ciencia). Al centro, el estado vacío "No hay libros, agrega el primero" con el botón "Agregar libro", y en la esquina el botón flotante "Nuevo libro".

### 9.4 Lista con libros
![Lista con libros](../Evidencias/Capturas/04_lista_con_libros.png)

Cada libro es una tarjeta con:
- el título destacado y el badge de clasificación;
- autor, editorial y fecha de edición legible (por ejemplo, "1 dic 2026");
- los botones "Editar" y "Eliminar".

Tocar la tarjeta también abre la edición. La lista va ordenada por título y se filtra a la vez por búsqueda y por chip. Si no hay coincidencias aparece "Ningún libro coincide con la búsqueda" con el botón "Limpiar filtros".

### 9.5 Agregar libro con búsqueda en la API
![Agregar con API](../Evidencias/Capturas/05_agregar_busqueda_api.png)

El formulario está dividido en tres tarjetas:
- **"Buscar en Open Library"** (destacada en verde azulado): el título y el botón de búsqueda, que muestra un indicador de carga mientras responde la API.
- **"Datos del libro":** autor y editorial.
- **"Clasificación y fecha":** la lista desplegable con las 6 clasificaciones y el campo de fecha, de sólo lectura y con botón de calendario.

El botón "Guardar" queda fijo al pie. Al encontrar el libro, la app llena título, autor y editorial y muestra "Datos completados desde la API: revisa autor y editorial".

### 9.6 Validaciones del formulario
![Validaciones](../Evidencias/Capturas/08_formulario_validaciones.png)

### 9.7 Selector de fecha
![Selector de fecha](../Evidencias/Capturas/09_selector_fecha.png)

Los días posteriores a la fecha actual aparecen deshabilitados.

### 9.8 Editar libro
![Editar](../Evidencias/Capturas/06_editar.png)

El mismo formulario con el título "Editar libro" y los datos precargados.

### 9.9 Eliminar con confirmación
![Eliminar](../Evidencias/Capturas/07_eliminar_confirmacion.png)

# 10. Arquitectura y estructura

La aplicación sigue una arquitectura por capas sencilla: **pantallas** (interfaz y validación), **servicios** (acceso a datos local y remoto) y **modelo**.

```mermaid
flowchart TB
    subgraph UI[Pantallas - lib/screens]
        L[login_screen.dart]
        LS[libros_screen.dart]
        F[libro_form_screen.dart]
    end
    subgraph S[Servicios - lib/services]
        DB[database_helper.dart<br>DatabaseHelper.instance]
        API[api_service.dart<br>ApiService]
    end
    M[models/libro.dart<br>Libro]
    SQL[(SQLite<br>biblioteca.db / tabla libros)]
    OL[[Open Library<br>search.json]]
    J[/assets/libros_ejemplo.json/]
    LS --> DB
    F --> DB
    F --> API
    DB --> M
    API --> M
    DB --> SQL
    API --> OL
    API -. sin internet .-> J
```

## 10.1 Estructura de carpetas

```
pequena_app_biblioteca/
├── lib/
│   ├── main.dart                      Punto de entrada y tema
│   ├── models/
│   │   └── libro.dart                 Modelo Libro
│   ├── services/
│   │   ├── database_helper.dart       CRUD en SQLite
│   │   └── api_service.dart           Consumo de Open Library
│   └── screens/
│       ├── login_screen.dart          Inicio de sesión
│       ├── libros_screen.dart         Lista, buscador, eliminar
│       └── libro_form_screen.dart     Agregar / editar
├── assets/
│   └── libros_ejemplo.json            Respaldo sin internet (5 libros)
├── web/
│   ├── sqlite3.wasm                   Motor SQLite para Chrome
│   └── sqflite_sw.js
├── test/
│   └── widget_test.dart               Prueba del modelo
├── android/ ios/ linux/ macos/ windows/
└── pubspec.yaml
```

## 10.2 Punto de entrada (`main.dart`)

```dart
void main() {
  // En Chrome, SQLite corre en WebAssembly y se guarda en IndexedDB.
  if (kIsWeb) databaseFactory = databaseFactoryFfiWebNoWebWorker;
  runApp(const BibliotecaApp());
}
```

`BibliotecaApp` define un `MaterialApp` con `home: LoginScreen()` y el tema Material 3 descrito en el apartado 8.2: azul marino `Color(0xFF1E2A5A)`, acento teal `Color(0xFF0F8B7D)` y botones de 52 px de alto.

# 11. Modelo de datos

## 11.1 Clase `Libro` (`lib/models/libro.dart`)

| Campo | Tipo Dart | Descripción |
|---|---|---|
| `id` | `int?` | Identificador; nulo antes de insertarse |
| `titulo` | `String` | Título del libro |
| `autor` | `String` | Autor |
| `editorial` | `String` | Editorial |
| `clasificacion` | `String` | Una de: General, Infantil, Juvenil, Académica, Novela, Ciencia |
| `fechaEdicion` | `String` | Fecha en formato `yyyy-MM-dd` |

```dart
static const clasificaciones = [
  'General', 'Infantil', 'Juvenil', 'Académica', 'Novela', 'Ciencia',
];

Map<String, dynamic> toMap() => {
      if (id != null) 'id': id,
      'titulo': titulo,
      'autor': autor,
      'editorial': editorial,
      'clasificacion': clasificacion,
      'fechaEdicion': fechaEdicion,
    };

factory Libro.fromMap(Map<String, dynamic> map) => Libro(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      autor: map['autor'] as String,
      editorial: map['editorial'] as String,
      clasificacion: map['clasificacion'] as String,
      fechaEdicion: map['fechaEdicion'] as String,
    );

// El JSON de ejemplo usa las mismas llaves que la tabla.
factory Libro.fromJson(Map<String, dynamic> json) => Libro.fromMap(json);
```

`toMap()` omite `id` cuando es nulo para que SQLite lo genere con `AUTOINCREMENT`.

## 11.2 Tabla `libros`

```sql
CREATE TABLE libros (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  titulo TEXT NOT NULL,
  autor TEXT NOT NULL,
  editorial TEXT NOT NULL,
  clasificacion TEXT NOT NULL,
  fechaEdicion TEXT NOT NULL
)
```

| Columna | Tipo SQLite | Restricción |
|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| titulo | TEXT | NOT NULL |
| autor | TEXT | NOT NULL |
| editorial | TEXT | NOT NULL |
| clasificacion | TEXT | NOT NULL |
| fechaEdicion | TEXT | NOT NULL (`yyyy-MM-dd`) |

La fecha se guarda como texto ISO (`yyyy-MM-dd`), por lo que también se puede ordenar y comparar como cadena.

# 12. Consumo de API

## 12.1 Endpoint

| Concepto | Valor |
|---|---|
| Servicio | Open Library Search API (sin llave) |
| Método | `GET` |
| URL base | `https://openlibrary.org/search.json` |
| Función | `ApiService.buscarLibroPorTitulo(String titulo)` en `lib/services/api_service.dart` |
| Tiempo límite | 10 segundos |

### Parámetros

| Parámetro | Valor | Motivo |
|---|---|---|
| `q` | Título escrito por el usuario | Texto de búsqueda |
| `fields` | `title,author_name,publisher` | Sin este parámetro la API ya no incluye `publisher` en la respuesta |
| `limit` | `1` | Sólo se usa el primer resultado (`docs[0]`) |

Ejemplo de petición:

```
GET https://openlibrary.org/search.json?q=The+Hobbit&fields=title,author_name,publisher&limit=1
```

## 12.2 Respuestas JSON

**200 – con resultados** (recortada; el arreglo `publisher` real tiene 227 elementos; completa en `Evidencias/EvidenciasAPI/respuesta_200_the_hobbit.json`):

```json
{
  "numFound": 469,
  "start": 0,
  "numFoundExact": true,
  "num_found": 469,
  "q": "The Hobbit",
  "offset": null,
  "docs": [
    {
      "title": "The Hobbit",
      "author_name": ["J.R.R. Tolkien"],
      "publisher": ["Izd-vo AST", "Unwin Hyman", "Recorded Books", "..."]
    }
  ]
}
```

**200 – sin resultados** (`Evidencias/EvidenciasAPI/respuesta_200_sin_resultados.json`):

```json
{
  "numFound": 0,
  "start": 0,
  "numFoundExact": true,
  "num_found": 0,
  "documentation_url": "https://openlibrary.org/dev/docs/api/search",
  "q": "xqzvwqk123nada",
  "offset": null,
  "docs": []
}
```

## 12.3 Mapeo de la respuesta

| Campo JSON | Campo del formulario | Si falta |
|---|---|---|
| `docs[0].title` | Título | cadena vacía |
| `docs[0].author_name[0]` | Autor | cadena vacía |
| `docs[0].publisher[0]` | Editorial | cadena vacía |

```dart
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
```

## 12.4 Comportamiento según el resultado

| Situación | Resultado en la app |
|---|---|
| 200 con `docs` | Llena los 3 campos y muestra "Datos completados desde la API" |
| 200 con `docs` vacío | "No se encontró el libro" |
| Código distinto de 200, sin conexión o más de 10 s | Busca en `assets/libros_ejemplo.json` un título que contenga el texto; si lo encuentra, llena los campos; si no, "No se encontró el libro" |
| Título vacío | "Escribe un título para buscar" (no se hace la petición) |

## 12.5 Respaldo local (`assets/libros_ejemplo.json`)

Contiene 5 libros con los mismos campos del modelo, uno por clasificación principal: *Cien años de soledad* (Novela), *El principito* (Infantil), *Harry Potter y la piedra filosofal* (Juvenil), *Breve historia del tiempo* (Ciencia) y *Cálculo de una variable* (Académica). Se lee con `rootBundle.loadString` y se convierte con `Libro.fromJson`.

En Android, el APK release declara `<uses-permission android:name="android.permission.INTERNET"/>` en `android/app/src/main/AndroidManifest.xml`; sin él la petición fallaría y siempre se usaría el respaldo.

# 13. Almacenamiento

- **Android:** `sqflite` crea el archivo `biblioteca.db` en el directorio de bases de datos de la app (`getDatabasesPath()`), unido con `path.join`.
- **Chrome:** `sqflite_common_ffi_web` ejecuta SQLite compilado a WebAssembly (`web/sqlite3.wasm`) y guarda la base en IndexedDB del navegador. Los datos permanecen mientras se use el mismo navegador y la misma dirección (origen).

`DatabaseHelper` es un singleton que abre la base una sola vez (`_db ??= await openDatabase(...)`) y crea la tabla en `onCreate` (versión 1).

| Función | Operación SQL | Devuelve |
|---|---|---|
| `insertLibro(Libro libro)` | `INSERT INTO libros` | id generado |
| `getLibros()` | `SELECT * FROM libros ORDER BY titulo` | `List<Libro>` |
| `updateLibro(Libro libro)` | `UPDATE libros ... WHERE id = ?` | filas afectadas |
| `deleteLibro(int id)` | `DELETE FROM libros WHERE id = ?` | filas afectadas |

```dart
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
```

Las consultas usan parámetros (`whereArgs`) en lugar de concatenar texto, lo que evita inyección SQL.

# 14. Validaciones y manejo de errores

## 14.1 Inicio de sesión

| Campo | Regla | Mensaje |
|---|---|---|
| Correo | Obligatorio | "El correo es obligatorio" |
| Correo | Expresión regular `^[\w.+-]+@[\w-]+(\.[\w-]+)+$` | "Formato de correo no válido" |
| Contraseña | Obligatoria | "La contraseña es obligatoria" |
| Contraseña | Longitud ≥ 6 | "Mínimo 6 caracteres" |
| Ambos | Deben ser `demo@ucol.mx` / `Demo1234` | "Correo o contraseña incorrectos" |

## 14.2 Formulario de libro

| Campo | Regla | Mensaje |
|---|---|---|
| Título, Autor, Editorial | No vacíos (se ignoran espacios) | "Este campo es obligatorio" |
| Clasificación | Seleccionar una de las 6 opciones (lista desplegable) | "Selecciona una clasificación" |
| Fecha de edición | Obligatoria | "Selecciona la fecha de edición" |
| Fecha de edición | No futura: el selector tiene `lastDate: DateTime.now()` y además se valida comparando con la fecha de hoy | "La fecha no puede ser futura" |

El campo de fecha es de sólo lectura (`readOnly: true`); sólo se llena con el selector, así que siempre queda en formato `yyyy-MM-dd`.

## 14.3 Errores de API y base de datos

| Error | Manejo |
|---|---|
| Sin conexión, tiempo agotado o código ≠ 200 | Se captura con `try/catch` y se usa el JSON local |
| Sin resultados | `SnackBar` "No se encontró el libro" |
| Pantalla cerrada mientras responde la API | Se revisa `mounted` antes de actualizar la interfaz |
| Eliminar por accidente | Diálogo de confirmación; sólo con "Eliminar" se borra |

# 15. Pruebas

Las pruebas se ejecutaron el 2026-12-10 en la versión web (navegador Chromium) y con las herramientas de Flutter. El detalle completo está en `Pruebas/matriz_pruebas.md`.

| Tipo | Herramienta | Resultado |
|---|---|---|
| Análisis estático | `flutter analyze` | No issues found |
| Prueba unitaria del modelo | `flutter test` | All tests passed (1/1) |
| Pruebas funcionales | Navegador, manual | 18 de 20 casos aprobados, 2 pendientes en Android |

Resumen de la matriz:

| ID | Caso | Aprobada |
|---|---|---|
| CP-01 | Login con campos vacíos | Sí |
| CP-02 | Login con correo inválido | Sí |
| CP-03 | Login con contraseña corta | Sí |
| CP-04 | Login con credenciales incorrectas | Sí |
| CP-05 | Login correcto | Sí |
| CP-06 | Lista vacía | Sí |
| CP-07 | Agregar sin título | Sí |
| CP-08 | Fecha futura bloqueada | Sí |
| CP-09 | Buscar en API con internet | Sí |
| CP-10 | Buscar en API sin internet | Pendiente |
| CP-11 | Agregar completo | Sí |
| CP-12 | Buscador de la lista | Sí |
| CP-13 | Editar | Sí |
| CP-14 | Eliminar – cancelar | Sí |
| CP-15 | Eliminar – confirmar | Sí |
| CP-16 | Persistencia al reiniciar (web) | Sí |
| CP-17 | Persistencia al reiniciar (Android) | Pendiente |
| CP-18 | Modelo `toMap`/`fromMap` | Sí |
| CP-19 | Filtro por clasificación | Sí |
| CP-20 | Autocompletar demo | Sí |

Prueba automatizada (`test/widget_test.dart`):

```dart
test('Libro toMap/fromMap conserva los 6 campos', () {
  final l = Libro(id: 1, titulo: 'El principito', autor: 'Saint-Exupéry',
      editorial: 'Salamandra', clasificacion: 'Infantil', fechaEdicion: '1943-04-06');
  expect(Libro.fromMap(l.toMap()).toMap(), l.toMap());
  expect(Libro.clasificaciones.length, 6);
});
```

# 16. Uso de inteligencia artificial

Se utilizó **Claude Code** (Anthropic) como asistente de programación. La IA generó el código inicial a partir de un prompt con los requisitos exactos y ejecutó la verificación (`analyze`, pruebas en el navegador). También diagnosticó los errores y redactó la documentación con base en el código y los resultados reales.

| Prompt | Propósito | Resultado |
|---|---|---|
| P-01 | Construir la app con la estructura, modelo, BD, API y pantallas definidas | 8 archivos; analyze y pruebas correctas |
| P-02 | SQLite no abría en el navegador | Se usó `databaseFactoryFfiWebNoWebWorker` |
| P-03 | La API no devolvía la editorial | Parámetro `fields=title,author_name,publisher` |
| P-04 | La prueba de plantilla rompía `flutter analyze` | Prueba del modelo |
| P-05 | Entregables finales | APK, Git, documentación; se agregó el permiso INTERNET |
| P-06 | Rediseño de la interfaz (UI/UX) | Tema Material 3, tarjetas, chips de filtro y formulario por secciones, sin cambiar la lógica |

El detalle de cada prompt (problema planteado, respuesta, modificaciones, verificación y aprendizaje) está en `Bitacora/BitacoraDesarrollo.md`. Todo el código generado se revisó y se probó antes de aceptarse; cuando una prueba falló, se reportó y se corrigió en lugar de darla por buena.

# 17. Problemas y soluciones

| # | Problema | Causa | Solución |
|---|---|---|---|
| 1 | `sqflite` no funciona en Chrome | Usa código nativo de Android/iOS | Agregar `sqflite_common_ffi_web`, copiar `sqlite3.wasm` con `dart run sqflite_common_ffi_web:setup` y asignar la fábrica web en `main()` |
| 2 | "sqflite web worker initialization failed … Failed to fetch" | El *SharedWorker* no podía descargar `sqlite3.wasm` en el navegador de pruebas | Usar `databaseFactoryFfiWebNoWebWorker` (SQLite en el hilo principal, mismo almacenamiento IndexedDB) |
| 3 | La editorial quedaba vacía al buscar en la API | `search.json` ya no incluye `publisher` por defecto | Pedirlo explícitamente con `fields=title,author_name,publisher` |
| 4 | `flutter analyze` marcaba error en `test/widget_test.dart` | La prueba de plantilla usaba `MyApp`, que ya no existe | Sustituirla por una prueba del modelo `Libro` |
| 5 | El servidor de pruebas no arrancaba: "Solo se permite un uso de cada dirección de socket" | Un proceso anterior de `flutter run` seguía ocupando el puerto 8085 | Detener ese proceso antes de volver a lanzar |
| 6 | En el APK release la API no tendría acceso a internet | Flutter sólo declara el permiso `INTERNET` en los manifiestos de debug y profile | Agregar `<uses-permission android:name="android.permission.INTERNET"/>` al manifiesto principal |

# 18. Conclusiones

Se desarrolló una aplicación funcional que cumple los requerimientos: inicio de sesión validado, CRUD completo de libros sobre SQLite con persistencia comprobada al cerrar y reabrir, búsqueda por título, y autocompletado desde la API de Open Library con respaldo local. Las pruebas funcionales en la versión web fueron aprobadas y el código pasa el análisis estático sin observaciones.

Los aprendizajes principales fueron:

- La misma base de código de Flutter corre en Android y en web, pero la persistencia en web requiere otra implementación de SQLite (WebAssembly + IndexedDB).
- Antes de parsear una API hay que revisar su respuesta real: el campo `publisher` ya no venía por defecto.
- Los permisos de Android cambian entre debug y release, por lo que el APK final debe revisarse aparte.
- La IA acelera el desarrollo, pero su código debe verificarse con pruebas reales; los errores 2 y 3 sólo aparecieron al probar la aplicación.

Como trabajo futuro se podría agregar autenticación real con usuarios guardados de forma segura, filtros por clasificación y portadas de los libros (Open Library ofrece `cover_i`).

# 19. Referencias

- Flutter. (2026). *Flutter documentation*. https://docs.flutter.dev
- Dart. (2026). *Dart language documentation*. https://dart.dev/guides
- Tekartik. (2026). *sqflite* [paquete de Dart]. https://pub.dev/packages/sqflite
- Tekartik. (2026). *sqflite_common_ffi_web* [paquete de Dart]. https://pub.dev/packages/sqflite_common_ffi_web
- Dart Team. (2026). *http* [paquete de Dart]. https://pub.dev/packages/http
- Dart Team. (2026). *path* [paquete de Dart]. https://pub.dev/packages/path
- Internet Archive. (2026). *Open Library Search API*. https://openlibrary.org/dev/docs/api/search
- SQLite Consortium. (2026). *SQLite documentation*. https://www.sqlite.org/docs.html
- Android Developers. (2026). *Permissions on Android*. https://developer.android.com/guide/topics/permissions/overview
- Anthropic. (2026). *Claude Code*. https://claude.com/claude-code
