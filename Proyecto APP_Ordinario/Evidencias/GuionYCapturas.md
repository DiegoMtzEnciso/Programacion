# Evidencias: capturas y guion del video

Contenido de esta carpeta:

| Carpeta / archivo | Qué va |
|---|---|
| `Capturas/` | Las capturas de pantalla de la lista de abajo, con esos nombres exactos (el Documento Técnico las enlaza así). |
| `VideoDemostracion.mp4` | Video de 3 minutos grabado con el guion de abajo. |
| `Pruebas/` | Capturas de cada caso de la matriz de pruebas (`CP-01.png`, `CP-02.png`, …). |
| `EvidenciasAPI/` | Respuestas reales de Open Library guardadas el 2026-12-10 (`respuesta_200_the_hobbit.json`, `respuesta_200_sin_resultados.json`). |

## Lista de capturas (`Capturas/`)

Tómalas desde el celular con el APK, o en Chrome con `flutter run -d chrome`.

| # | Archivo | Qué debe verse | Cómo llegar |
|---|---|---|---|
| 1 | `01_login_error.png` | Errores en rojo debajo de cada campo y/o "Correo o contraseña incorrectos" | Escribe `malo@ucol` y `123`, presiona Entrar. Toma otra (`01b_login_credenciales.png`) con `otro@ucol.mx` / `Incorrecta1`. |
| 2 | `02_login_correcto.png` | Formulario con `demo@ucol.mx` y contraseña oculta, justo antes de Entrar | Escribe el usuario de prueba, captura antes de presionar Entrar. |
| 3 | `03_lista_vacia.png` | "No hay libros, agrega el primero" y botón Agregar | Entra con la base vacía (primera vez o tras borrar todo). |
| 4 | `04_lista_con_libros.png` | Al menos 3 libros con título, autor · clasificación | Agrega 3 libros de distintas clasificaciones. |
| 5 | `05_agregar_busqueda_api.png` | Formulario "Agregar libro" con autor y editorial llenos y el aviso "Datos completados desde la API" | Escribe "The Hobbit" y presiona "Buscar en Open Library". |
| 6 | `06_editar.png` | Pantalla "Editar libro" con los datos cargados | Toca un libro de la lista. |
| 7 | `07_eliminar_confirmacion.png` | Diálogo "¿Eliminar este libro?" con Cancelar / Eliminar | Toca "Eliminar" en la tarjeta de un libro. |
| 8 | `08_formulario_validaciones.png` | Formulario con "Este campo es obligatorio" en cada campo | Presiona Guardar con el formulario vacío. |
| 9 | `09_selector_fecha.png` | Calendario con los días futuros deshabilitados | Toca el campo Fecha de edición. |

Las capturas 8 y 9 no estaban en la lista original, pero el Documento Técnico las usa en el apartado de validaciones.

## Guion del video (3 minutos)

Graba la pantalla del celular (o de Chrome) con audio. Habla en primera persona.

### Minuto 1 (0:00 – 1:00): login y validaciones

| Tiempo | Acción en pantalla | Qué decir |
|---|---|---|
| 0:00 | Abrir la app, pantalla de login | "Soy Diego Emiliano Martínez Enciso, 5° A. Esta es la Pequeña APP Biblioteca, hecha en Flutter con SQLite y la API de Open Library." |
| 0:10 | Presionar Entrar con todo vacío | "Ambos campos son obligatorios; el error aparece debajo de cada uno." |
| 0:20 | Escribir `malo@ucol` y `123`, Entrar | "Se valida el formato del correo y que la contraseña tenga al menos 6 caracteres." |
| 0:35 | Escribir `otro@ucol.mx` / `Incorrecta1`, Entrar | "Con datos bien escritos pero que no son del usuario, muestra 'Correo o contraseña incorrectos'." |
| 0:45 | Escribir `demo@ucol.mx` / `Demo1234`, Entrar | "Con el usuario de prueba entra a la lista de libros." |

### Minuto 2 (1:00 – 2:00): CRUD

| Tiempo | Acción en pantalla | Qué decir |
|---|---|---|
| 1:00 | Lista vacía | "Si no hay registros se muestra 'No hay libros, agrega el primero'. Arriba está el contador de libros y el botón para cerrar sesión." |
| 1:05 | Nuevo libro → Guardar vacío | "Todos los campos son obligatorios." |
| 1:15 | Llenar a mano un libro (título, autor, editorial, clasificación, fecha) y Guardar | "La clasificación sólo permite las seis opciones, y la fecha se elige con calendario; los días futuros están bloqueados. Al guardar regresa a la lista actualizada." |
| 1:35 | Tocar el libro, cambiar la clasificación, Guardar | "Al tocar un libro se edita." |
| 1:45 | Eliminar → Cancelar; Eliminar → Eliminar | "Eliminar pide confirmación. Si cancelo, se queda; si confirmo, se borra de SQLite." |

### Minuto 3 (2:00 – 3:00): API y persistencia

| Tiempo | Acción en pantalla | Qué decir |
|---|---|---|
| 2:00 | Nuevo libro → escribir "The Hobbit" → "Buscar en Open Library" | "Este botón hace un GET a openlibrary.org/search.json con el título, revisa que la respuesta sea 200 y toma el título, autor y editorial del primer resultado." |
| 2:20 | Elegir clasificación y fecha, Guardar | "Lo complemento y lo guardo." |
| 2:30 | (Opcional) Modo avión → buscar "El principito" | "Sin internet usa el archivo local de respaldo con 5 libros." |
| 2:40 | Escribir en el buscador y tocar un chip de clasificación | "El buscador filtra por título y los chips por clasificación." |
| 2:45 | Cerrar la app por completo (quitarla de recientes) y abrirla de nuevo, entrar | "Cierro la app y la vuelvo a abrir: los libros siguen ahí porque se guardan en SQLite." |
| 2:55 | Lista con los libros | "Eso es todo, gracias." |
