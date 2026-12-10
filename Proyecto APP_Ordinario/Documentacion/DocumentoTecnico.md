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
3. Crear la tabla `libros` en SQLite, precargarla con libros de ejemplo y programar las operaciones `insertLibro`, `getLibros`, `buscarLibros`, `updateLibro` y `deleteLibro`.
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
| RF-05 | Buscar en la lista por título y filtrar por clasificación. |
| RF-06 | Mostrar "No hay libros, agrega el primero" cuando no haya registros. |
| RF-07 | Agregar un libro desde un botón flotante. |
| RF-08 | Editar un libro al tocarlo en la lista. |
| RF-09 | Eliminar un libro previa confirmación "¿Eliminar este libro?". |
| RF-10 | En el formulario, todos los campos son obligatorios; la fecha se elige con selector y no puede ser futura. |
| RF-11 | Autocompletar título, autor y editorial consultando Open Library por título. |
| RF-12 | Si no hay internet o Open Library no tiene resultados, usar `assets/libros_ejemplo.json` como respaldo e indicar de dónde vinieron los datos. |
| RF-13 | Al guardar, regresar a la lista actualizada. |
| RF-14 | Precargar los 5 libros de ejemplo la primera vez que se crea la base de datos. |
| RF-15 | Cambiar entre tema claro y oscuro con un clic desde cualquier pantalla. |
| RF-16 | Mostrar después del login una pantalla de inicio que presente el proyecto y dé acceso a sus funciones principales. |
| RF-17 | Rechazar en la base de datos clasificaciones fuera de las 6 permitidas y fechas que no sean `yyyy-MM-dd`. |
| RF-18 | Iniciar sesión contra la tabla `usuarios` de SQLite; el usuario demo siempre existe. |
| RF-19 | Registrar cuentas nuevas con nombre, correo válido y único, y contraseña de mínimo 6 caracteres. |
| RF-20 | En "Mi perfil", editar nombre y correo y cambiar la contraseña (actual, nueva y confirmación), con persistencia en SQLite. |
| RF-21 | Sin efecto de estiramiento ni brillo al llegar al final de una lista (overscroll). |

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
    A[LoginScreen] -- credenciales correctas<br>pushReplacement --> I[InicioScreen<br>presentación y accesos]
    I -- Mis libros --> B[LibrosScreen]
    I -- Agregar libro --> C[LibroFormScreen<br>Agregar libro]
    B -- Agregar libro --> C
    B -- tocar libro / Editar --> D[LibroFormScreen<br>Editar libro]
    C -- Guardar: pop true --> B
    D -- Guardar: pop true --> B
    B -- Eliminar --> E{¿Eliminar este libro?}
    E -- Eliminar / Cancelar --> B
    B -- atrás --> I
    I -- Cerrar sesión --> A
    A -- Crear cuenta nueva --> R[Registro<br>hoja inferior]
    R -- cuenta creada --> A
    I -- Mi perfil --> P[PerfilScreen]
    B -- Mi perfil --> P
    P -- Cerrar sesión --> A
    B -- Cerrar sesión --> A
```

- **Al entrar:** se usa `Navigator.pushReplacement`, así que el botón "atrás" no regresa al login.
- **Al cerrar sesión:** se usa `pushAndRemoveUntil` (función `cerrarSesion` en `login_screen.dart`), que vacía toda la pila y deja sólo el login.
- **Al guardar:** el formulario devuelve `true` con `Navigator.pop(context, true)`; sólo en ese caso la pantalla anterior muestra el aviso y vuelve a consultar SQLite.

# 8.2 Diseño visual y temas

La app tiene dos temas Material 3 definidos en `lib/theme/app_theme.dart` (`construirTema(Brightness)`). Se cambia entre ellos con un clic desde el botón de sol/luna, que está en la barra superior del login y en el `AppBar` de la lista y del formulario.

| Elemento | Tema claro | Tema oscuro |
|---|---|---|
| Fondo | Degradado `#F8FAFC` → `#E0E7FF` | `#09090B` → `#130B26` |
| Color principal | Índigo `#4F46E5` | Morado `#8B5CF6` |
| Acento | Cian `#0891B2` | Cian `#22D3EE` |
| `AppBar` | Azul oscuro `#1E1B4B`, texto blanco | `#09090B`, texto blanco |
| Superficies | Vidrio blanco al 62 % con borde índigo al 16 % | Vidrio blanco al 6 % con borde blanco al 12 % |

Elementos comunes de ambos temas:
- **Campos:** esquinas de 14 px, icono al inicio y borde de 2 px al enfocar.
- **Botones principales:** 52 px de alto.
- **`SnackBar`:** flotante y con icono; en cian si es éxito y en rojo si es error.

### Superficies de vidrio (glassmorphism)

Las tarjetas (`GlassCard` en `lib/widgets/glass.dart`) desenfocan lo que tienen detrás con `ClipRRect` + `BackdropFilter(ImageFilter.blur(sigmaX: 12, sigmaY: 12))`. Encima llevan un relleno translúcido y un borde semitransparente hecho con `withValues(alpha: …)`. Para que el desenfoque se note, `GlassBackground` pinta un degradado con dos manchas de color (principal y acento).

El texto usa siempre `onSurface` y `onSurfaceVariant` del tema activo, así que el contraste se mantiene en los dos modos. Los badges de clasificación aclaran su color en modo oscuro y lo oscurecen en modo claro.

### Cambio de tema con glass crossfade

1. `temaApp` es un `ValueNotifier<ThemeMode>` global. `alternarTema()` lo cambia y un `ValueListenableBuilder` le pasa el `themeMode` nuevo al `MaterialApp`.
2. `MaterialApp` interpola los colores del tema viejo y del nuevo con `themeAnimationDuration: 420 ms` y `themeAnimationCurve: Curves.easeInOutCubic`.
3. Al mismo tiempo, `GlassThemeTransition` pone sobre toda la app un velo de vidrio esmerilado. Ese velo es un `BackdropFilter` de desenfoque 12 que aparece y desaparece con `FadeTransition` (opacidad 0 → 1 → 0) y `ScaleTransition` (de 1.03 a 1.0).
4. El icono del botón cambia con `AnimatedSwitcher` mediante `FadeTransition` + `ScaleTransition` + `RotationTransition`.

El velo no reconstruye las pantallas. Por eso la navegación, el texto del buscador y lo escrito en el formulario se conservan al cambiar de tema. Además ignora los toques (`IgnorePointer`) y sólo existe mientras dura la animación.

### Criterios de UX

- **Jerarquía:** el título del libro va en negritas; autor, editorial y fecha van con iconos pequeños; la clasificación es un badge de color propio.
- **Contexto:** el encabezado saluda según la hora y dice cuántos libros hay o cuántos se muestran de cuántos.
- **Retroalimentación:** errores en rojo debajo de cada campo (en el login, al escribir); indicador de carga en el botón de la API; el aviso dice si los datos vinieron de Open Library o del respaldo local.
- **Prevención de errores:** la fecha es de sólo lectura y se elige con calendario; los días futuros están bloqueados; eliminar pide confirmación.
- **Acciones visibles:** "Editar" y "Eliminar" en cada tarjeta, "Agregar libro" siempre visible y "Guardar" fijo al pie del formulario.
- **Estados vacíos:** distinguen "no hay libros" de "ningún resultado", y cada uno ofrece una acción.

# 9. Interfaces

> Las imágenes se encuentran en `Evidencias/Capturas/` (ver `Evidencias/GuionYCapturas.md`).

### 9.1 Inicio de sesión con error
![Login con error](../Evidencias/Capturas/01_login_error.png)

Validaciones del correo y de la contraseña debajo de cada campo, y mensaje "Correo o contraseña incorrectos" cuando las credenciales no coinciden.

### 9.2 Inicio de sesión correcto
![Login correcto](../Evidencias/Capturas/02_login_correcto.png)

Arriba a la derecha está el botón de cambio de tema. Al centro aparecen el logotipo con degradado, "Biblioteca UdeC" y una tarjeta de vidrio con el correo (icono de sobre) y la contraseña (icono de candado y botón para mostrarla u ocultarla), más el botón "Entrar". Debajo hay un panel "Usuario de prueba" con `demo@ucol.mx · Demo1234` visibles y el botón "Usar", que llena ambos campos con un toque.

### 9.3 Pantalla de inicio
![Inicio](../Evidencias/Capturas/12_inicio.png)

Es la primera pantalla después del login. Tiene:
- **Presentación del proyecto:** "Biblioteca UdeC · Pequeña APP · Inventario de libros", una descripción breve, la materia y el grupo, la facultad, y el nombre y la matrícula del alumno.
- **Contador:** "Libros en el inventario". Si la base de datos no responde, muestra el error con un botón "Reintentar".
- **Tres accesos:** "Mis libros", "Agregar libro" y "Cambiar a modo oscuro/claro".
- **En el `AppBar`:** el botón de tema y el de cerrar sesión.

Al volver de cualquier módulo el contador se actualiza. Si se agregó un libro, aparece el aviso "Libro agregado".

### 9.4 Crear cuenta nueva
![Registro](../Evidencias/Capturas/13_registro.png)

El enlace "Crear cuenta nueva" del login abre una hoja inferior con nombre, correo, contraseña y confirmación. Si el correo ya existe aparece "Ese correo ya está registrado". Al terminar, la hoja se cierra, el login queda con el correo nuevo y aparece el aviso "Cuenta creada. Escribe tu contraseña para entrar."

### 9.5 Mi perfil
![Perfil](../Evidencias/Capturas/14_perfil.png)

Se abre con el icono de persona del `AppBar` (en Inicio y en Mis libros) o con la tarjeta "Mi perfil" de Inicio. Tiene:
- un encabezado con las iniciales, el nombre y el correo;
- **Datos de la cuenta:** nombre y correo, con el botón "Guardar cambios";
- **Cambiar contraseña:** la actual, la nueva (mínimo 6 caracteres y distinta de la actual) y su confirmación, con el botón "Actualizar contraseña".

Cada acción muestra su indicador de carga y un aviso de éxito o de error.

### 9.6 Lista vacía
![Lista vacía](../Evidencias/Capturas/03_lista_vacia.png)

En el `AppBar` están "Mis libros", el botón de tema y el de cerrar sesión. Debajo van:
- el encabezado de vidrio con el saludo, el contador y el número de libros visibles;
- el buscador redondeado, con botón para limpiar;
- los chips de clasificación (Todas, General, Infantil, Juvenil, Académica, Novela, Ciencia).

Si se borraron todos los libros aparece "No hay libros, agrega el primero" con el botón "Agregar libro". La primera vez la lista no está vacía porque trae los 5 libros precargados. El botón flotante "Agregar libro" siempre está visible.

### 9.7 Lista con libros
![Lista con libros](../Evidencias/Capturas/04_lista_con_libros.png)

Cada libro es una tarjeta con:
- el título destacado y el badge de clasificación;
- autor, editorial y fecha de edición legible (por ejemplo, "1 dic 2026");
- los botones "Editar" y "Eliminar".

Tocar la tarjeta también abre la edición. La lista va ordenada por título. La búsqueda y el chip se aplican juntos en una consulta SQL (`buscarLibros`), y el encabezado indica "Mostrando X de N libros". Si no hay coincidencias aparece "Ningún libro coincide con la búsqueda" con el botón "Limpiar filtros".

### 9.8 Agregar libro con búsqueda en la API
![Agregar con API](../Evidencias/Capturas/05_agregar_busqueda_api.png)

El formulario está dividido en tres tarjetas de vidrio:
- **"Título"** (con tinte cian): el campo de título y el botón "Autocompletar desde Open Library", que muestra "Buscando…" con un indicador de carga.
- **"Datos del libro":** autor y editorial.
- **"Clasificación y fecha":** la lista desplegable con las 6 clasificaciones y el campo de fecha, de sólo lectura y con botón de calendario.

El botón "Guardar" queda fijo al pie. El aviso dice de dónde vinieron los datos:
- "Autor y editorial obtenidos de Open Library".
- "Sin conexión o sin resultados en Open Library: datos del respaldo local (libros_ejemplo.json)". En este caso también se llena la fecha de edición.

### 9.9 Validaciones del formulario
![Validaciones](../Evidencias/Capturas/08_formulario_validaciones.png)

### 9.10 Selector de fecha
![Selector de fecha](../Evidencias/Capturas/09_selector_fecha.png)

Los días posteriores a la fecha actual aparecen deshabilitados.

### 9.11 Editar libro
![Editar](../Evidencias/Capturas/06_editar.png)

El mismo formulario con el título "Editar libro" y los datos precargados.

### 9.12 Eliminar con confirmación
![Eliminar](../Evidencias/Capturas/07_eliminar_confirmacion.png)

# 10. Arquitectura y estructura

La aplicación sigue una arquitectura por capas sencilla:
- **Pantallas:** interfaz y validación.
- **Tema y widgets:** apariencia compartida y cambio de tema.
- **Servicios:** acceso a datos local y remoto.
- **Modelo.**

```mermaid
flowchart TB
    subgraph UI[Pantallas - lib/screens]
        L[login_screen.dart]
        I[inicio_screen.dart]
        LS[libros_screen.dart]
        F[libro_form_screen.dart]
    end
    subgraph T[Tema - lib/theme y lib/widgets]
        TH[app_theme.dart<br>temaApp / construirTema]
        G[glass.dart<br>GlassCard / ThemeToggleButton<br>GlassThemeTransition]
    end
    subgraph S[Servicios - lib/services]
        DB[database_helper.dart<br>DatabaseHelper.instance]
        API[api_service.dart<br>ApiService]
    end
    M[models/libro.dart<br>Libro]
    SQL[(SQLite<br>biblioteca.db / tabla libros)]
    OL[[Open Library<br>search.json]]
    J[/assets/libros_ejemplo.json/]
    UI --> G
    G --> TH
    I --> DB
    LS --> DB
    F --> DB
    F --> API
    DB --> M
    API --> M
    DB --> SQL
    DB -. precarga .-> J
    API --> OL
    API -. sin internet o sin resultados .-> J
```

## 10.1 Estructura de carpetas

```
pequena_app_biblioteca/
├── lib/
│   ├── main.dart                      Punto de entrada, temas y glass crossfade
│   ├── theme/
│   │   └── app_theme.dart             temaApp (ValueNotifier) y temas claro/oscuro
│   ├── widgets/
│   │   └── glass.dart                 GlassCard, GlassBackground, ThemeToggleButton, GlassThemeTransition
│   ├── models/
│   │   ├── libro.dart                 Modelo Libro
│   │   └── usuario.dart               Modelo Usuario (sin contraseña) y sesionActual
│   ├── services/
│   │   ├── database_helper.dart       CRUD, búsqueda/filtro y precarga en SQLite
│   │   └── api_service.dart           Consumo de Open Library y respaldo local
│   └── screens/
│       ├── login_screen.dart          Inicio de sesión y cerrarSesion()
│       ├── inicio_screen.dart         Presentación del proyecto y accesos
│       ├── perfil_screen.dart         Mi perfil: datos y contraseña
│       ├── libros_screen.dart         Lista, buscador, eliminar
│       └── libro_form_screen.dart     Agregar / editar
├── assets/
│   └── libros_ejemplo.json            Precarga y respaldo sin internet (5 libros)
├── web/
│   ├── sqlite3.wasm                   Motor SQLite para Chrome
│   └── sqflite_sw.js
├── test/
│   ├── widget_test.dart               Modelo, reglas de la BD y validadores (5)
│   └── usuarios_test.dart             Usuarios contra SQLite real (5)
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

class BibliotecaApp extends StatelessWidget {
  const BibliotecaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaApp,
      builder: (context, modo, _) => MaterialApp(
        title: 'Biblioteca UdeC',
        theme: construirTema(Brightness.light),
        darkTheme: construirTema(Brightness.dark),
        themeMode: modo,
        themeAnimationDuration: duracionTema, // 420 ms
        themeAnimationCurve: curvaTema,       // Curves.easeInOutCubic
        builder: (context, child) => GlassThemeTransition(child: child!),
        home: const LoginScreen(),
      ),
    );
  }
}
```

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

## 11.3 Tabla `usuarios`

```sql
CREATE TABLE IF NOT EXISTS usuarios (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  correo TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL
)
```

| Columna | Tipo | Restricción | Contenido |
|---|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | Identificador |
| nombre | TEXT | NOT NULL | Nombre visible |
| correo | TEXT | NOT NULL UNIQUE | Se guarda en minúsculas y sin espacios, así que "Demo@UCol.mx" y "demo@ucol.mx" son el mismo |
| password | TEXT | NOT NULL | `sal$sha256(sal:contraseña)`; la contraseña nunca se guarda en texto plano |

La contraseña se guarda como huella SHA-256 con una sal aleatoria de 16 bytes por usuario (paquete `crypto`). Para verificarla se recalcula la huella con la misma sal. Es un nivel adecuado para un proyecto escolar; en una app con cuentas reales se usaría un algoritmo lento como bcrypt o Argon2. La clase `Usuario` sólo expone `id`, `nombre` y `correo`, así que la contraseña nunca sale de `DatabaseHelper`. El usuario con la sesión abierta está en `sesionActual` (`ValueNotifier<Usuario?>`).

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
| `docs[0].title` | Título | el título escrito |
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
      final docs = (jsonDecode(res.body)['docs'] as List?) ?? const [];
      if (docs.isNotEmpty) {
        final d = docs[0] as Map<String, dynamic>;
        return {
          'titulo': (d['title'] as String?) ?? titulo,
          'autor': _primero(d['author_name']),
          'editorial': _primero(d['publisher']),
          'fuente': fuenteOpenLibrary,
        };
      }
    }
  } catch (_) {
    // Sin conexión, tiempo agotado o JSON inesperado: se usa el respaldo.
  }
  return _buscarEnEjemplos(titulo);
}

static String _primero(Object? lista) =>
    lista is List && lista.isNotEmpty ? '${lista.first}' : '';
```

`_primero` evita errores cuando `author_name` o `publisher` faltan, vienen vacíos o no son listas.

## 12.4 Comportamiento según el resultado

| Situación | Resultado en la app |
|---|---|
| 200 con `docs` | Llena título, autor y editorial; aviso "Autor y editorial obtenidos de Open Library" |
| 200 con `docs` vacío, código distinto de 200, sin conexión o más de 10 s | Busca en `assets/libros_ejemplo.json` un título que contenga el texto. Si lo encuentra, llena título, autor, editorial y fecha, con el aviso "…datos del respaldo local (libros_ejemplo.json)". Si no, "No se encontró el libro en Open Library ni en el respaldo local" |
| Título vacío | "Escribe un título para buscar" (no se hace la petición) |

## 12.5 Respaldo local (`assets/libros_ejemplo.json`)

Contiene 5 libros con los mismos campos del modelo, uno por clasificación principal: *Cien años de soledad* (Novela), *El principito* (Infantil), *Harry Potter y la piedra filosofal* (Juvenil), *Breve historia del tiempo* (Ciencia) y *Cálculo de una variable* (Académica). `ApiService.librosDeEjemplo()` lo lee con `rootBundle.loadString` y lo convierte con `Libro.fromJson`. Se usa en dos lugares: como respaldo de la búsqueda y para la precarga de la base de datos.

En Android, el APK release declara `<uses-permission android:name="android.permission.INTERNET"/>` en `android/app/src/main/AndroidManifest.xml`; sin él la petición fallaría y siempre se usaría el respaldo.

# 13. Almacenamiento

- **Android:** `sqflite` crea el archivo `biblioteca.db` en el directorio de bases de datos de la app (`getDatabasesPath()`), unido con `path.join`.
- **Chrome:** `sqflite_common_ffi_web` ejecuta SQLite compilado a WebAssembly (`web/sqlite3.wasm`) y guarda la base en IndexedDB del navegador. Los datos permanecen mientras se use el mismo navegador y la misma dirección (origen).

`DatabaseHelper` es un singleton. Guarda el `Future` de apertura, así que aunque varias consultas lleguen al mismo tiempo la base se abre una sola vez.

**Precarga.** La base está en la versión 2:
- **`onCreate`:** crea la tabla y, si está vacía, inserta en un `batch` los 5 libros de `libros_ejemplo.json`.
- **`onUpgrade` (v1 → v2):** aplica la misma precarga a las bases creadas antes de esta versión.

Como sólo corre al crear o actualizar la base, si el usuario borra todos sus libros no vuelven a aparecer.

**Integridad de los datos.**
- **En la aplicación:** `DatabaseHelper.esValido(libro)` exige una de las 6 clasificaciones y una fecha `yyyy-MM-dd` válida. `insertLibro` y `updateLibro` lanzan `ArgumentError` si no se cumple, y la precarga descarta los registros inválidos.
- **En SQLite:** las bases nuevas crean la columna como `clasificacion TEXT NOT NULL CHECK (clasificacion IN ('General', 'Infantil', 'Juvenil', 'Académica', 'Novela', 'Ciencia'))`. Las bases creadas antes no tienen el `CHECK`, porque añadirlo obligaría a reconstruir la tabla; quedan protegidas por la validación de la aplicación.
- **En el formulario:** si un libro guardado trae una clasificación inválida, la lista desplegable aparece vacía y obliga a elegir una válida, en lugar de fallar.

**Errores al abrir la base.** Si la apertura falla, se descarta el `Future` guardado para que el siguiente intento vuelva a abrirla.

**Versiones de la base.**
- **v1:** tabla `libros`.
- **v2:** precarga de libros.
- **v3:** tabla `usuarios`.

`onUpgrade` aplica sólo los pasos que faltan: una base v2, como la del emulador, recibe la tabla de usuarios sin perder sus libros. En cada apertura, `onOpen` inserta el usuario demo con `ConflictAlgorithm.ignore`; como `correo` es `UNIQUE`, nunca se duplica.

| Función de usuarios | Qué hace | Errores (`ErrorUsuario`) |
|---|---|---|
| `registrarUsuario(nombre, correo, password)` | Inserta la cuenta con la contraseña cifrada | Nombre vacío, correo inválido o ya registrado, contraseña de menos de 6 caracteres |
| `autenticarUsuario(correo, password)` | Busca el correo y compara la huella | Devuelve `null` si no coinciden |
| `actualizarUsuario(id, nombre, correo)` | `UPDATE` de nombre y correo | El correo pertenece a otro usuario |
| `cambiarPassword(id, actual, nueva)` | Verifica la actual y hace `db.update('usuarios', {'password': …})` | La actual no coincide, o la nueva tiene menos de 6 caracteres |

| Función | Operación SQL | Devuelve |
|---|---|---|
| `insertLibro(Libro libro)` | `INSERT INTO libros` | id generado |
| `getLibros()` | `SELECT * FROM libros ORDER BY titulo COLLATE NOCASE` | `List<Libro>` |
| `buscarLibros({texto, clasificacion})` | `SELECT … WHERE titulo LIKE ? AND clasificacion = ?` (cada condición sólo si aplica) | `List<Libro>` |
| `contarLibros()` | `SELECT COUNT(*) FROM libros` | `int` |
| `updateLibro(Libro libro)` | `UPDATE libros ... WHERE id = ?` | filas afectadas |
| `deleteLibro(int id)` | `DELETE FROM libros WHERE id = ?` | filas afectadas |

```dart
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
```

La pantalla de lista llama a `buscarLibros` y `contarLibros` en paralelo cada vez que cambia el texto o el chip. Lleva un contador de consultas para ignorar las respuestas viejas cuando se escribe rápido.

Las consultas usan parámetros (`whereArgs`) en lugar de concatenar texto, lo que evita inyección SQL.

# 14. Validaciones y manejo de errores

## 14.1 Inicio de sesión

| Campo | Regla | Mensaje |
|---|---|---|
| Correo | Obligatorio | "El correo es obligatorio" |
| Correo | Expresión regular `^[\w.+-]+@[\w-]+(\.[\w-]+)+$` | "Formato de correo no válido" |
| Contraseña | Obligatoria | "La contraseña es obligatoria" |
| Contraseña | Longitud ≥ 6 | "Mínimo 6 caracteres" |
| Ambos | `autenticarUsuario` debe encontrar el correo en la tabla `usuarios` con esa contraseña | "Correo o contraseña incorrectos" |
| — | Error al consultar SQLite | "No se pudo consultar la base de datos. Inténtalo de nuevo." |

Registro y perfil: nombre obligatorio, correo con el mismo formato, contraseña de mínimo 6 caracteres, confirmación igual a la nueva y nueva distinta de la actual. Cada campo se valida al escribir en él (`autovalidateMode` por campo), así que no aparecen errores en campos que el usuario todavía no ha tocado.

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
| Sin resultados ni en Open Library ni en el respaldo | `SnackBar` "No se encontró el libro en Open Library ni en el respaldo local" |
| Pantalla cerrada mientras responde la API | Se revisa `mounted` antes de actualizar la interfaz |
| Eliminar por accidente | Diálogo de confirmación; sólo con "Eliminar" se borra |
| Doble toque en "Guardar" | Estado `_guardando`: el botón se desactiva y muestra "Guardando…", y `_guardar` ignora llamadas repetidas. No se duplican registros |
| Falla al cargar la lista | Estado de error "No se pudo cargar la biblioteca" con botón "Reintentar", en lugar de un indicador de carga infinito |
| Falla al guardar o eliminar | `SnackBar` rojo "No se pudo guardar/eliminar el libro. Inténtalo de nuevo."; el formulario conserva lo escrito |
| Guardado o eliminación correctos | `SnackBar` "Libro agregado", "Cambios guardados" o "Libro eliminado" |
| Clasificación o fecha inválida al guardar | `ArgumentError` en `DatabaseHelper`; en bases nuevas, además, el `CHECK` de SQLite |

# 15. Pruebas

Las pruebas se ejecutaron el 2026-12-10 en la versión web (navegador Chromium) y con las herramientas de Flutter. El detalle completo está en `Pruebas/matriz_pruebas.md`.

| Tipo | Herramienta | Resultado |
|---|---|---|
| Análisis estático | `flutter analyze` | No issues found |
| Pruebas automatizadas (modelo, reglas de la BD, validadores y usuarios contra SQLite real) | `flutter test` | All tests passed (10/10) |
| Pruebas funcionales | Navegador y emulador Android (APK release), manual | 35 de 35 casos aprobados |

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
| CP-10 | Buscar en API sin internet | Sí |
| CP-11 | Agregar completo | Sí |
| CP-12 | Buscador de la lista | Sí |
| CP-13 | Editar | Sí |
| CP-14 | Eliminar – cancelar | Sí |
| CP-15 | Eliminar – confirmar | Sí |
| CP-16 | Persistencia al reiniciar (web) | Sí |
| CP-17 | Persistencia al reiniciar (Android) | Sí |
| CP-18 | Modelo `toMap`/`fromMap` | Sí |
| CP-19 | Filtro por clasificación | Sí |
| CP-20 | Autocompletar demo | Sí |
| CP-21 | Precarga de 5 libros | Sí |
| CP-22 | Cambio de tema con glass crossfade | Sí |
| CP-23 | Estado al cambiar de tema | Sí |
| CP-24 | Cerrar sesión | Sí |
| CP-25 | Pantalla de inicio | Sí |
| CP-26 | Guardar con varios toques seguidos | Sí |
| CP-27 | Aviso al agregar y eliminar | Sí |
| CP-28 | Pruebas automatizadas | Sí |
| CP-29 | Login con el usuario demo desde SQLite | Sí |
| CP-30 | Crear cuenta nueva | Sí |
| CP-31 | Login con la cuenta nueva | Sí |
| CP-32 | Cambiar contraseña en Mi perfil | Sí |
| CP-33 | Contraseña vieja rechazada y nueva aceptada | Sí |
| CP-34 | Sin errores prematuros en los formularios | Sí |
| CP-35 | Sin estiramiento al hacer scroll | Sí |

Pruebas automatizadas (10 pruebas: 5 en `test/widget_test.dart` y 5 en `test/usuarios_test.dart`, que usa SQLite real mediante `sqflite_common_ffi`):

| Prueba | Qué comprueba |
|---|---|
| `Libro toMap/fromMap conserva los 6 campos` | Conversión del modelo y la lista exacta de 6 clasificaciones |
| `La BD sólo acepta las 6 clasificaciones y fechas yyyy-MM-dd` | `DatabaseHelper.esValido` rechaza "Terror", "novela" (minúsculas), "06/04/1943" y la fecha vacía |
| `Login valida campos y credenciales` | Mensajes de campos vacíos, correo inválido, contraseña corta y credenciales incorrectas; "Usar" llena los campos |
| `Formulario exige todos los campos antes de guardar` | Los 5 mensajes de obligatorio y el aviso "Revisa los campos marcados en rojo" |
| `Editar un libro con clasificación inválida no rompe el formulario` | El formulario abre sin errores y no muestra el valor inválido |
| `El usuario demo existe una sola vez y la contraseña no se guarda en texto` | Login demo, correo sin importar mayúsculas, contraseña incorrecta, no se duplica al reabrir y la columna `password` no contiene "Demo1234" |
| `Registrar valida correo repetido y contraseña corta` | Registro y login de la cuenta nueva; rechaza correo repetido, contraseña corta y correo inválido |
| `Actualizar perfil no permite el correo de otro usuario` | Rechaza el correo del demo; tras el cambio, sólo funciona el correo nuevo |
| `Cambiar contraseña verifica la actual y persiste al reabrir` | Rechaza la actual incorrecta y la nueva corta; tras cerrar y reabrir la base, sólo funciona la nueva |
| `Una base v2 (sin usuarios) migra a v3 sin perder libros` | Conserva el libro existente y crea el usuario demo |

```dart
test('La BD sólo acepta las 6 clasificaciones y fechas yyyy-MM-dd', () {
  expect(DatabaseHelper.esValido(_libro()), isTrue);
  expect(DatabaseHelper.esValido(_libro(clasificacion: 'Terror')), isFalse);
  expect(DatabaseHelper.esValido(_libro(clasificacion: 'novela')), isFalse);
  expect(DatabaseHelper.esValido(_libro(fecha: '06/04/1943')), isFalse);
  expect(DatabaseHelper.esValido(_libro(fecha: '')), isFalse);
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
| P-09 | Usuarios en SQLite y scroll sin estiramiento | Tabla `usuarios` (v3), registro, login real, Mi perfil, cambio de contraseña con huella SHA-256 y `ScrollBehavior` global |
| P-08 | Auditoría contra el Segundo Instrumento y correcciones | Pantalla de inicio, guardado sin duplicados, manejo de errores de BD, integridad de clasificación y 5 pruebas automatizadas |
| P-07 | Refactor con tema claro/oscuro y glass crossfade | Temas con `ValueNotifier`, superficies de vidrio, precarga, búsqueda/filtro en SQL y fuente de los datos de la API |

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
| 7 | Cambiar de tema reconstruyendo la app con `AnimatedSwitcher` habría perdido la navegación y lo escrito | El `AnimatedSwitcher` reemplaza el árbol de widgets completo | Dejar que `MaterialApp` interpole los colores y animar encima sólo un velo de vidrio (`GlassThemeTransition`); el `AnimatedSwitcher` se usa en el icono |
| 8 | El saludo decía "Buenos días" a las 2 a. m. | La condición sólo revisaba `hora < 12` | "Buenos días" de 6 a 12, "Buenas tardes" de 12 a 19 y "Buenas noches" el resto |
| 9 | Tocar "Guardar" varias veces podía insertar el libro dos veces | El botón seguía activo mientras se guardaba | Estado `_guardando` que desactiva el botón; en el emulador, tres toques seguidos crearon un solo registro |
| 10 | Si SQLite fallaba, la lista se quedaba cargando para siempre | `_cargar` no capturaba errores | `try/catch` con estado de error y "Reintentar"; avisos de error al guardar o eliminar |
| 11 | La clasificación sólo se limitaba en la interfaz | La tabla no tenía restricción | Validación en `DatabaseHelper` y `CHECK` en la tabla para bases nuevas |
| 12 | En el registro, la tecla "Siguiente" saltaba de la contraseña al botón del ojo y se perdía lo escrito | El botón del ojo también recibía el foco | `FocusNode(skipTraversal: true)` en el botón del ojo (registro y perfil) |
| 13 | Aparecían errores en campos que el usuario no había tocado ("La contraseña es obligatoria", "Las contraseñas no coinciden") | La validación automática estaba en el `Form`, que valida todos los campos cuando cambia cualquiera | Validación automática en cada `TextFormField` |
| 14 | Guardar contraseñas legibles en SQLite sería un riesgo | La columna `password` es texto | Huella SHA-256 con sal aleatoria por usuario |

# 18. Conclusiones

Se desarrolló una aplicación funcional que cumple los requerimientos: inicio de sesión validado, pantalla de inicio con la presentación del proyecto y acceso a sus módulos, CRUD completo de libros sobre SQLite con persistencia comprobada al cerrar y reabrir, búsqueda por título, y autocompletado desde la API de Open Library con respaldo local. Las pruebas funcionales en la versión web fueron aprobadas y el código pasa el análisis estático sin observaciones.

Los aprendizajes principales fueron:

- La misma base de código de Flutter corre en Android y en web, pero la persistencia en web requiere otra implementación de SQLite (WebAssembly + IndexedDB).
- Antes de parsear una API hay que revisar su respuesta real: el campo `publisher` ya no venía por defecto.
- Los permisos de Android cambian entre debug y release, por lo que el APK final debe revisarse aparte.
- La IA acelera el desarrollo, pero su código debe verificarse con pruebas reales; los errores 2 y 3 sólo aparecieron al probar la aplicación.

Como trabajo futuro se podría agregar autenticación real con usuarios guardados de forma segura, recordar el tema elegido entre sesiones y mostrar portadas de los libros (Open Library ofrece `cover_i`).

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
