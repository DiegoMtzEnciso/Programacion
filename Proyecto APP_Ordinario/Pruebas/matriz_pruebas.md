# Matriz de pruebas – Pequeña APP Biblioteca

- **Fecha de ejecución:** 2026-12-10
- **Responsable:** Diego Emiliano Martínez Enciso
- **Entorno:** `flutter run -d web-server` abierto en navegador Chromium (misma compilación web que `flutter run -d chrome`), Flutter 3.47.7. Pruebas automáticas: `flutter analyze` sin problemas y `flutter test` 1/1 aprobada.
- **Usuario de prueba:** demo@ucol.mx / Demo1234

Todos los casos se ejecutaron; no quedan pendientes.

| ID | Funcionalidad | Acción | Resultado esperado | Resultado obtenido | Aprobada |
|---|---|---|---|---|---|
| CP-01 | Login – campos vacíos | Presionar Entrar sin escribir nada | "El correo es obligatorio" y "La contraseña es obligatoria" debajo de cada campo | Se muestran ambos mensajes debajo de cada campo | Sí |
| CP-02 | Login – correo inválido | Correo `malo@ucol`, contraseña válida, Entrar | "Formato de correo no válido" debajo del correo; no entra | Se muestra el mensaje y permanece en el login | Sí |
| CP-03 | Login – contraseña corta | Contraseña `123`, Entrar | "Mínimo 6 caracteres" debajo de la contraseña; no entra | Se muestra el mensaje y permanece en el login | Sí |
| CP-04 | Login – credenciales incorrectas | `otro@ucol.mx` / `Incorrecta1`, Entrar | "Correo o contraseña incorrectos"; no entra | Se muestra el mensaje en rojo y permanece en el login | Sí |
| CP-05 | Login – correcto | `demo@ucol.mx` / `Demo1234`, Entrar | Navega a "Mis libros" | Navega a "Mis libros" | Sí |
| CP-06 | Lista vacía | Eliminar todos los libros (incluidos los 5 precargados) | Mensaje "No hay libros, agrega el primero" | Se muestra el mensaje y el botón "Agregar libro" (probado antes de la precarga; con la precarga se llega aquí borrando los libros) | Sí |
| CP-07 | Agregar sin título | Agregar → Guardar con el formulario vacío | No guarda; "Este campo es obligatorio" en título, autor y editorial, y mensajes en clasificación y fecha | No guarda; se muestran los 5 mensajes | Sí |
| CP-08 | Fecha futura | Abrir el selector de fecha | Los días posteriores a hoy no se pueden elegir | Los días 11 a 31 de diciembre de 2026 aparecen deshabilitados | Sí |
| CP-09 | Buscar API con internet | Título "The Hobbit" → "Buscar en Open Library" | Llena título, autor y editorial; aviso "Datos completados desde la API" | Título "The Hobbit", autor "J.R.R. Tolkien", editorial "Izd-vo AST" y aviso mostrado (aprobado tras corregir el problema P-03 de la bitácora) | Sí |
| CP-10 | Buscar API sin internet | Bloquear las peticiones a openlibrary.org (en el navegador se simuló reemplazando `fetch`; en Android, modo avión), título "Breve historia" → "Autocompletar desde Open Library" | Usa `assets/libros_ejemplo.json`: llena título, autor, editorial y fecha, y avisa que vienen del respaldo local | "Breve historia del tiempo", Stephen Hawking, Crítica, 1988-04-01 y aviso "…datos del respaldo local (libros_ejemplo.json)". En el emulador Android (APK release) con modo avión, "El principito" llenó Antoine de Saint-Exupéry, Reynal & Hitchcock y 1943-04-06 | Sí |
| CP-11 | Agregar completo | Llenar los 6 campos (Novela, fecha 2026-12-02) → Guardar | Regresa a la lista y aparece el libro con autor · clasificación | Regresa a la lista; aparece "The Hobbit – J.R.R. Tolkien · Novela" | Sí |
| CP-12 | Buscador de la lista | Escribir "zzz" y luego "hob" | "zzz": "Ningún libro coincide con la búsqueda"; "hob": aparece The Hobbit | Resultado igual al esperado | Sí |
| CP-13 | Editar | Tocar el libro → cambiar clasificación a Juvenil → Guardar | Regresa a la lista con la clasificación actualizada | Muestra "J.R.R. Tolkien · Juvenil" | Sí |
| CP-14 | Eliminar – cancelar | Bote rojo → "¿Eliminar este libro?" → Cancelar | El diálogo se cierra y el libro permanece | El libro permanece | Sí |
| CP-15 | Eliminar – confirmar | Bote rojo → Eliminar | El libro desaparece; si era el único, vuelve el estado vacío | Desaparece y se muestra "No hay libros, agrega el primero" | Sí |
| CP-16 | Persistencia al reiniciar (web) | Cerrar la pestaña, abrir una nueva, iniciar sesión | El libro editado sigue en la lista | Sigue "The Hobbit · Juvenil" | Sí |
| CP-17 | Persistencia al reiniciar (Android) | En el emulador con el APK release: agregar un libro, cerrar la app con `am force-stop`, abrirla e iniciar sesión | Los libros siguen en la lista | Tras cerrar a la fuerza, "Mis libros" mostró los 2 libros, incluido el recién agregado | Sí |
| CP-18 | Modelo Libro | `flutter test` | `toMap` → `fromMap` conserva los 6 campos y hay 6 clasificaciones | All tests passed (1/1) | Sí |
| CP-19 | Filtro por clasificación (interfaz rediseñada) | Con "The Hobbit" (Novela), tocar el chip "Infantil" y luego "Limpiar filtros" | "Infantil": "Ningún libro coincide con la búsqueda" y contador en 0; "Limpiar filtros" vuelve a "Todas" | Resultado igual al esperado | Sí |
| CP-20 | Autocompletar demo | Tocar "Usar" en el panel "Usuario de prueba" y luego Entrar | Llena demo@ucol.mx / Demo1234 y entra a "Mis libros" | Llena ambos campos y entra | Sí |
| CP-21 | Precarga | Borrar la base del navegador e iniciar sesión | La lista aparece con los 5 libros de `libros_ejemplo.json` | "Tienes 5 libros en tu biblioteca" con los 5 títulos | Sí |
| CP-22 | Cambio de tema | Tocar el botón de luna/sol en el login y en "Mis libros" | Cambia a oscuro (#09090B, morado y cian) o a claro (índigo y cian) con transición de vidrio; texto legible en ambos | Cambia en ambos sentidos con texto legible y sin errores en consola. No se capturó el cuadro intermedio de la animación | Sí |
| CP-23 | Estado al cambiar de tema | Con "cien" escrito en el buscador, cambiar de tema | El texto y el resultado se conservan | Se conservan "cien" y "Mostrando 1 de 5 libros" | Sí |
| CP-24 | Cerrar sesión | Tocar el icono de salida en "Mis libros" | Regresa al login | Regresa al login | Sí |
| CP-25 | Pantalla de inicio | Iniciar sesión con el usuario de prueba | Aparece "Inicio" con la presentación (materia, facultad, alumno), el contador de libros y los accesos "Mis libros", "Agregar libro" y el cambio de tema | Se muestra completa en el emulador; los accesos abren la lista, el formulario y cambian el tema | Sí |
| CP-26 | Guardar con varios toques seguidos | En el emulador, tocar "Guardar" tres veces seguidas con el formulario válido | Se guarda un solo libro | El inventario pasó de 1 a 2 libros (un solo registro nuevo); los toques sobrantes cayeron en la pantalla de inicio | Sí |
| CP-27 | Aviso al agregar y eliminar | Agregar desde Inicio; eliminar desde la lista y confirmar | "Libro agregado" y "Libro eliminado", con el contador actualizado | Ambos avisos aparecieron; el contador pasó a 2 y luego a 1 | Sí |
| CP-28 | Pruebas automatizadas | `flutter test` | Modelo, reglas de la BD, validadores y usuarios contra SQLite real | All tests passed (10/10) | Sí |
| CP-29 | Login con el usuario demo desde SQLite | En el emulador, "Usar" y luego Entrar | Entra a Inicio; el saludo usa el nombre guardado | Entró; la lista saluda "Buenos días, Usuario" | Sí |
| CP-30 | Crear cuenta nueva | "Crear cuenta nueva" → Prueba QA / prueba.qa@ucol.mx / Prueba123 (dos veces), usando la tecla Siguiente | Se guarda en SQLite y vuelve al login con el correo y el aviso "Cuenta creada…" | Resultado igual al esperado | Sí |
| CP-31 | Login con la cuenta nueva | prueba.qa@ucol.mx / Prueba123 | Entra; "Mi perfil" muestra Prueba QA | Resultado igual al esperado | Sí |
| CP-32 | Cambiar contraseña | Mi perfil → actual Prueba123, nueva Nueva456, confirmar → Actualizar | Aviso "Contraseña actualizada…" y campos vacíos | Resultado igual al esperado | Sí |
| CP-33 | Contraseña vieja y nueva | Cerrar sesión; entrar con Prueba123; luego con Nueva456 | La vieja se rechaza y la nueva entra | "Correo o contraseña incorrectos" con la vieja; con la nueva, Inicio | Sí |
| CP-34 | Sin errores prematuros | Escribir sólo el correo en el login; abrir Mi perfil y escribir en un campo | Sólo se valida el campo que se está editando | Ningún otro campo muestra errores | Sí |
| CP-35 | Sin estiramiento al hacer scroll | En "Mis libros", arrastrar 800 px hacia abajo más allá del inicio de la lista | La lista no se estira ni brilla | Las tarjetas se quedan en su lugar durante el arrastre | Sí |

**Resumen:** 35 de 35 casos aprobados. CP-10, CP-17, CP-25 a CP-27 y CP-29 a CP-35 se ejecutaron en el emulador Android (Pixel 8a, Android 17) con el APK release; el resto, en el navegador. CP-01 a CP-18 se repitieron tras los rediseños P-06 y P-07 en los flujos principales, con el mismo resultado. Con la precarga (P-07), la app ya no arranca vacía la primera vez.
