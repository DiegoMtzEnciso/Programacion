# Bitácora de desarrollo – Pequeña APP Biblioteca

- **Materia:** Programación de aplicaciones, 5° A
- **Institución:** Universidad de Colima, Facultad de Telemática
- **Alumno:** Diego Emiliano Martínez Enciso (20215319)
- **Asistente de IA:** Claude Code (Anthropic), en la app de escritorio de Claude

## 1. Registro de actividades

| Fecha | Actividad | Responsable | Herramienta | Resultado |
|---|---|---|---|---|
| 2026-12-10 | Crear el proyecto y agregar dependencias (`sqflite`, `path`, `http`) | Diego Martínez | Flutter CLI (`flutter create`, `flutter pub add`) | Proyecto base listo |
| 2026-12-10 | Redactar el prompt con requisitos, estructura de archivos, modelo, API y pruebas obligatorias | Diego Martínez | Claude Code | Prompt P-01 |
| 2026-12-10 | Generar el modelo `Libro`, `DatabaseHelper`, `ApiService`, las 3 pantallas y `libros_ejemplo.json` | Diego Martínez con Claude Code | Claude Code, VS Code | 8 archivos creados según la estructura pedida |
| 2026-12-10 | Agregar soporte de SQLite para Chrome (`sqflite_common_ffi_web`) y copiar `sqlite3.wasm` | Diego Martínez con Claude Code | `flutter pub add`, `dart run sqflite_common_ffi_web:setup` | Archivos `web/sqlite3.wasm` y `web/sqflite_sw.js` |
| 2026-12-10 | Análisis estático y prueba del modelo | Diego Martínez con Claude Code | `flutter analyze`, `flutter test` | Sin problemas; 1/1 prueba aprobada |
| 2026-12-10 | Prueba funcional en navegador: login | Diego Martínez con Claude Code | `flutter run -d web-server`, navegador Chromium | Validaciones correctas |
| 2026-12-10 | Corregir el error al abrir SQLite en el navegador | Diego Martínez con Claude Code | Consola del navegador, Claude Code | Base de datos abre correctamente (P-02) |
| 2026-12-10 | Corregir la editorial vacía que devolvía la API | Diego Martínez con Claude Code | `curl`, Claude Code | La API llena los 3 campos (P-03) |
| 2026-12-10 | Prueba funcional: agregar, buscar, editar, eliminar, persistencia | Diego Martínez con Claude Code | Navegador Chromium | Todos los casos aprobados |
| 2026-12-10 | Agregar permiso de INTERNET para el APK release | Diego Martínez con Claude Code | `AndroidManifest.xml` | La API funciona fuera del modo debug (P-05) |
| 2026-12-10 | Generar APK release | Diego Martínez | `flutter build apk --release` | `Aplicacion/proyecto.apk` |
| 2026-12-10 | Repositorio Git (3 commits), README, matriz de pruebas, bitácora y documento técnico | Diego Martínez con Claude Code | Git, Markdown | Entregables en `Proyecto APP_Ordinario/` |
| 2026-12-10 | Rediseño de la interfaz: tema Material 3, login en tarjeta, tarjetas de libros, chips de filtro y formulario por secciones | Diego Martínez con Claude Code | Claude Code, navegador Chromium | `flutter analyze` sin problemas; pruebas visuales aprobadas (P-06) |
| 2026-12-10 | Refactor: tema claro/oscuro con glass crossfade, precarga, búsqueda/filtro en SQL y fuente de los datos de la API | Diego Martínez con Claude Code | Claude Code, navegador Chromium, Flutter CLI | `flutter analyze` sin problemas, APK release compilado, flujo probado en ambos temas (P-07) |
| 2026-12-10 | Auditoría contra el Segundo Instrumento | Diego Martínez con Claude Code | Claude Code, `flutter analyze`, `git` | Tabla de auditoría; faltaba la pantalla de inicio y había 2 errores de robustez (P-08) |
| 2026-12-10 | Correcciones de la auditoría: pantalla de inicio, guardado sin duplicados, errores de BD, integridad y pruebas | Diego Martínez con Claude Code | Claude Code, Flutter, emulador Android | 5/5 pruebas, APK release y casos CP-10, CP-17 y CP-25 a CP-27 aprobados en el emulador |
| 2026-12-10 | Usuarios en SQLite (registro, login, perfil, cambio de contraseña) y scroll sin estiramiento | Diego Martínez con Claude Code | Claude Code, Flutter, `sqflite_common_ffi`, emulador Android | 10/10 pruebas; registro, cambio de contraseña y login con la contraseña nueva verificados en el emulador (P-09) |

## 2. Registro de prompts de IA

Los prompts P-02, P-03 y P-04 no fueron mensajes nuevos: son iteraciones dentro del prompt P-01, que surgieron cuando la IA ejecutó la verificación obligatoria que el prompt pedía (`flutter analyze` y prueba en Chrome).

### P-01. Construir la aplicación

- **Problema planteado:** "Eres mi programador en Flutter. Construye la Pequeña APP…" Se pidió la app completa con estructura de archivos exacta en `lib/`, modelo `Libro` con 6 campos, SQLite con `insertLibro`, `getLibros`, `updateLibro` y `deleteLibro`, consumo de Open Library con `buscarLibroPorTitulo`, login con `demo@ucol.mx / Demo1234`, lista con buscador, formulario con fecha no futura, AppBar azul oscuro y verificación obligatoria (`pub get`, `analyze`, `run -d chrome`), sin Firebase ni campos extra.
- **Respuesta de la IA:** Generó los 8 archivos pedidos. El modelo tiene `toMap`, `fromMap` y `fromJson`, y la lista fija de 6 clasificaciones. `DatabaseHelper` es un singleton con la tabla `libros`. `ApiService` hace el GET, revisa `statusCode == 200` y usa el JSON local como respaldo. Las pantallas usan `Form` y `validator`. Avisó que `sqflite` no funciona en Chrome y agregó `sqflite_common_ffi_web`.
- **Modificaciones realizadas:** Se agregó la dependencia `sqflite_common_ffi_web` y sus archivos web. Se registró el asset en `pubspec.yaml`. La prueba por defecto se reemplazó (ver P-04).
- **Cómo se verificó:** `flutter analyze` sin problemas, `flutter test` aprobado y prueba manual en el navegador de los 7 escenarios pedidos.
- **Qué se aprendió:** Un prompt con estructura, campos y criterios de aceptación exactos evita que la IA invente pantallas o campos. Pedir "no digas que quedó si no compiló" obliga a que la IA reporte las fallas reales.

### P-02. SQLite no abría en el navegador

- **Problema planteado:** Después de iniciar sesión la lista se quedaba cargando. En la consola apareció: `DatabaseException(... sqflite web worker initialization failed (sqlite3.wasm ...): TypeError: Failed to fetch)`.
- **Respuesta de la IA:** Primero comprobó con `curl` que el servidor sí entregaba `sqlite3.wasm` (código 200). Luego comprobó desde la página que `fetch('sqlite3.wasm')` funcionaba. Concluyó que la falla estaba en la descarga desde el *SharedWorker* y propuso usar la fábrica sin worker del mismo paquete.
- **Modificaciones realizadas:** En `main.dart` se cambió `databaseFactoryFfiWeb` por `databaseFactoryFfiWebNoWebWorker`. SQLite corre en el hilo principal y sigue guardando en IndexedDB.
- **Cómo se verificó:** Se reinició el servidor. La lista mostró "No hay libros, agrega el primero" sin errores en consola, y después se probó la persistencia cerrando la pestaña.
- **Qué se aprendió:** En web, SQLite no es nativo: corre como WebAssembly y guarda en IndexedDB. Para diagnosticar hay que aislar la capa que falla (servidor, página o worker) en lugar de cambiar código a ciegas.

### P-03. La API no devolvía la editorial

- **Problema planteado:** Al buscar "The Hobbit" se llenaban el título y el autor, pero la editorial quedaba vacía.
- **Respuesta de la IA:** Consultó la API con `curl` y mostró que la respuesta por defecto de `search.json` ya no incluye `publisher`. Con el parámetro `fields=title,author_name,publisher` sí lo devuelve.
- **Modificaciones realizadas:** En `api_service.dart` se agregaron los parámetros `fields=title,author_name,publisher` y `limit=1` al mismo endpoint. No se cambió el endpoint ni la lógica.
- **Cómo se verificó:** La búsqueda en la app llenó la editorial "Izd-vo AST". La respuesta real quedó guardada en `Evidencias/EvidenciasAPI/`.
- **Qué se aprendió:** La documentación o los ejemplos de una API pueden quedar desactualizados. Hay que revisar la respuesta real antes de parsear y pedir sólo los campos necesarios, lo que además reduce el tamaño de la respuesta.

### P-04. `flutter analyze` fallaba por la prueba de ejemplo

- **Problema planteado:** La prueba que genera `flutter create` (`test/widget_test.dart`) usa la clase `MyApp` y un contador que ya no existen.
- **Respuesta de la IA:** Reemplazó la prueba por una del modelo: `toMap` seguido de `fromMap` conserva los 6 campos, y hay exactamente 6 clasificaciones.
- **Modificaciones realizadas:** Se reescribió `test/widget_test.dart`.
- **Cómo se verificó:** `flutter analyze` sin problemas y `flutter test` con resultado "All tests passed!".
- **Qué se aprendió:** El código de plantilla también se mantiene. Una prueba pequeña del modelo protege la conversión hacia y desde la base de datos.

### P-05. Entregables finales

- **Problema planteado:** "Con la app pequena_app_biblioteca ya funcionando en Flutter, haz los entregables finales, sin cambiar la lógica del CRUD…" Se pidió el APK release, Git con 3 commits, README, la estructura de evidencias con el guion del video, la matriz de pruebas, esta bitácora y el documento técnico de 19 apartados.
- **Respuesta de la IA:** Antes de compilar revisó el `AndroidManifest.xml` de `main` y detectó que no tenía el permiso `INTERNET`. Flutter sólo lo agrega en debug, así que el APK release no habría podido consultar Open Library. Después generó los documentos usando el código y los resultados reales de las pruebas, y marcó como pendientes los casos que no se pudieron ejecutar.
- **Modificaciones realizadas:** Se agregó `<uses-permission android:name="android.permission.INTERNET"/>`. Se agregaron `*.apk` y `*.mp4` al `.gitignore` para no subir binarios. Se creó la carpeta `Proyecto APP_Ordinario/`.
- **Cómo se verificó:** `flutter build apk --release` terminó correctamente y el APK se copió a `Aplicacion/proyecto.apk`. `git log` muestra los 3 commits.
- **Qué se aprendió:** Lo que funciona en debug no siempre funciona en release (permisos). La documentación debe distinguir entre lo probado y lo pendiente.

### P-06. Rediseño de la interfaz (UI/UX)

- **Problema planteado:** "Rediseña la interfaz (UI/UX) de la aplicación… para que se vea moderna, limpia, profesional y mucho más intuitiva, conservando intactas toda la lógica de negocio, la base de datos SQLite, el modelo Libro, las clasificaciones, el usuario de prueba y el consumo de Open Library."
- **Respuesta de la IA:** Reescribió sólo la capa visual, sin tocar `models/` ni `services/`:
  - **Tema:** `ThemeData` Material 3 con azul marino `#1E2A5A`, acento teal `#0F8B7D`, tarjetas con borde sutil y campos redondeados.
  - **Login:** en tarjeta, con iconos, botón para mostrar u ocultar la contraseña, validación al escribir y chip "Autocompletar demo".
  - **Lista:** contador y botón de cerrar sesión, buscador redondeado con botón para limpiar, chips por clasificación, tarjetas con badge de color, fecha legible y botones Editar/Eliminar, y dos estados vacíos distintos.
  - **Formulario:** tres secciones, con un bloque destacado "Buscar en Open Library" que muestra un indicador de carga.
- **Modificaciones realizadas:** En la primera revisión visual, la etiqueta del chip ("Autocompletar demo: demo@ucol.mx / Demo1234") se cortaba en pantallas de 412 px. Se dejó el chip sólo con "Autocompletar demo" y las credenciales en una línea de texto visible debajo. Se conservaron los textos que pedía el planteamiento original: "No hay libros, agrega el primero", "¿Eliminar este libro?" y "Correo o contraseña incorrectos".
- **Cómo se verificó:** `flutter analyze` sin problemas y `flutter test` aprobado. Revisión visual en el navegador con una ventana de 412×860 px:
  - login con error y con el chip de demo;
  - lista vacía;
  - agregar "The Hobbit" con la API (se llenaron autor y editorial);
  - tarjeta con el badge "Novela" y la fecha "1 dic 2026";
  - filtro "Infantil" sin resultados, "Limpiar filtros" y el diálogo de eliminar.
- **Qué se aprendió:** Separar la interfaz de los servicios permite cambiar el diseño por completo sin riesgo para los datos. Hay que revisar el diseño en un ancho de teléfono real, porque los textos largos en chips se cortan.

### P-07. Refactor con cambio de tema y glass crossfade

- **Problema planteado:** "Haz un refactor completo y limpio… cuente con cambio de tema con un clic mediante una animación glass crossfade fluida." También pidió:
  - precargar `libros_ejemplo.json` si la base está vacía;
  - búsqueda y filtro por clasificación en `database_helper.dart`;
  - respaldo local cuando Open Library no tiene resultados;
  - un aviso que indique de dónde vinieron los datos.
- **Respuesta de la IA:**
  - **Tema:** creó `lib/theme/app_theme.dart` (`temaApp`, un `ValueNotifier<ThemeMode>`, y los temas claro índigo/cian y oscuro `#09090B` morado/cian) y `lib/widgets/glass.dart`. Este último tiene `GlassCard` (con `BackdropFilter` de desenfoque 12), `GlassBackground`, `ThemeToggleButton` (un `AnimatedSwitcher` con fade, escala y giro) y `GlassThemeTransition`.
  - **Animación:** propuso no envolver toda la app en un `AnimatedSwitcher`, porque eso reconstruiría el `Navigator` y se perderían la pantalla y lo escrito. En su lugar, `MaterialApp` interpola los colores en 420 ms y encima se anima un velo de vidrio con `FadeTransition` + `ScaleTransition`.
  - **Datos:** `DatabaseHelper` pasó a la versión 2, con precarga en `onCreate`/`onUpgrade`, `buscarLibros` y `contarLibros`. `ApiService` devuelve `fuente` y, del respaldo, también `fechaEdicion`.
- **Modificaciones realizadas:** El saludo decía "Buenos días" a las 2 a. m.; se corrigió para que diga "Buenas noches" de 19 a 6.
  - **Lo que se conservó:** el remoto de Git (`Programacion`) y la dependencia `sqflite_common_ffi_web`, necesaria para Chrome.
  - **Precarga:** sólo corre al crear la base, para que borrar todo no regrese los libros en cada inicio.
- **Cómo se verificó:**
  - `flutter analyze` sin problemas, `flutter test` aprobado y `flutter build apk --release` correcto (54.5 MB).
  - En el navegador, a 412×860 px y con la base borrada: precarga de 5 libros; cambio de tema en el login y en la lista; búsqueda conservada al cambiar de tema; filtro "Infantil"; Open Library real con "El principito"; respaldo local con `fetch` bloqueado ("Breve historia del tiempo", con fecha 1988-04-01); validación de clasificación; guardar; eliminar con confirmación y cerrar sesión.
  - No se capturó un cuadro intermedio de la animación, sólo los estados inicial y final.
- **Qué se aprendió:** Un `AnimatedSwitcher` sobre el árbol completo parece la forma obvia de animar un cambio de tema, pero destruye el estado. Interpolar el tema y animar una capa encima da el mismo efecto visual sin perder nada. Además, la red se puede simular dentro del navegador para probar el respaldo sin desconectar el equipo.

### P-08. Auditoría y correcciones

- **Problema planteado:** "Audita de forma estricta y honesta el proyecto… contra las especificaciones del Segundo Instrumento… NO modifiques archivos todavía." Después: "Aplica 1-7".
- **Respuesta de la IA:** La auditoría encontró que faltaba la **pantalla de inicio** (presentación y acceso a las funciones). También encontró que:
  - "Guardar" podía insertar duplicados con varios toques;
  - un error de SQLite dejaba la lista cargando para siempre;
  - la clasificación sólo se limitaba en la interfaz;
  - faltaban las capturas, el video y CP-17.
- **Modificaciones realizadas:**
  - **Pantalla de inicio:** se creó `lib/screens/inicio_screen.dart` (presentación, contador y accesos) y se agregó `cerrarSesion()`, que vacía la pila de navegación.
  - **Formulario:** estado `_guardando`; `try/catch` al cargar, guardar y eliminar, con estado de error y "Reintentar"; avisos "Libro agregado", "Cambios guardados" y "Libro eliminado".
  - **Base de datos:** `DatabaseHelper.esValido` y `CHECK` de clasificación; reintento si falla la apertura de la base.
  - **Nombre:** "Biblioteca UdeC" en Android, iOS, web y `pubspec.yaml`.
  - **Pruebas:** 5 pruebas automatizadas.
  - **Repositorio:** se mantuvo `Programacion` como repositorio oficial.
- **Cómo se verificó:**
  - `flutter analyze` sin problemas, `flutter test` 5/5 y `flutter build apk --release`.
  - En el emulador Android con el APK release: pantalla de inicio; agregar con el respaldo en modo avión (CP-10); tres toques a "Guardar" que crearon un solo libro (CP-26); persistencia tras `am force-stop` (CP-17); eliminar con aviso (CP-27); tema oscuro.
- **Qué se aprendió:** Auditar contra la rúbrica antes de entregar revela huecos que las pruebas del flujo feliz no muestran. La robustez (doble toque, fallos de la base) también es parte de la retroalimentación al usuario.

### P-09. Usuarios en SQLite y scroll sin estiramiento

- **Problema planteado:** "Actualiza la aplicación… para aplicar exactamente estos dos cambios…":
  1. un `ScrollBehavior` global sin estiramiento de overscroll;
  2. una tabla `usuarios` en SQLite con el demo siempre presente, más `registrarUsuario`, `autenticarUsuario`, `actualizarUsuario` y `cambiarPassword`, login real, registro y una pantalla de perfil.
- **Respuesta de la IA:**
  - **Scroll:** `_SinEstiramiento` (un `MaterialScrollBehavior` cuyo `buildOverscrollIndicator` devuelve `child`).
  - **Base de datos:** pasa a la versión 3, con la tabla `usuarios` creada en `onCreate` y en `onUpgrade`, y el demo insertado con `ConflictAlgorithm.ignore` en `onOpen`.
  - **Usuarios:** los 4 métodos con `ErrorUsuario`, el modelo `Usuario` y `sesionActual`.
  - **Pantallas:** login asíncrono, registro en hoja inferior, `perfil_screen.dart` y accesos a "Mi perfil" en Inicio y en Mis libros.
  - **Seguridad:** propuso guardar la contraseña como huella SHA-256 con sal (paquete `crypto`, que ya venía como dependencia transitiva) en lugar de texto plano.
- **Modificaciones realizadas:** al probar en el emulador aparecieron dos problemas de UX que se corrigieron:
  - la tecla "Siguiente" del registro saltaba al botón del ojo (`skipTraversal`);
  - aparecían errores en campos no tocados (validación por campo en lugar de por formulario).
- **Cómo se verificó:**
  - `flutter analyze` sin problemas y 10/10 pruebas, 5 de ellas contra SQLite real (registro, login, perfil, persistencia de la contraseña al reabrir y migración v2 → v3).
  - En el emulador con el APK release: crear una cuenta; entrar con ella; cambiar la contraseña; comprobar que la vieja se rechaza y la nueva entra; login demo; arrastrar más allá del inicio de la lista sin estiramiento.
- **Qué se aprendió:** Las pruebas del navegador o con datos fijos no detectan problemas de teclado y foco; hay que probar con el teclado real. Además, guardar contraseñas sin cifrar es un error aunque la app sea local.
