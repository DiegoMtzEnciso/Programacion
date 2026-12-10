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
| 3 | `03_lista_vacia.png` | "No hay libros, agrega el primero" y botón "Agregar libro" | La app trae 5 libros precargados: bórralos todos (tómala al final o antes de agregar los tuyos). |
| 4 | `04_lista_con_libros.png` | Tarjetas con título, badge de clasificación, autor, editorial y fecha | Entra la primera vez: ya hay 5 libros precargados. |
| 5 | `05_agregar_busqueda_api.png` | Formulario "Agregar libro" con autor y editorial llenos y el aviso "Autor y editorial obtenidos de Open Library" | Escribe "The Hobbit" y presiona "Autocompletar desde Open Library". |
| 6 | `06_editar.png` | Pantalla "Editar libro" con los datos cargados | Toca un libro de la lista. |
| 7 | `07_eliminar_confirmacion.png` | Diálogo "¿Eliminar este libro?" con Cancelar / Eliminar | Toca "Eliminar" en la tarjeta de un libro. |
| 8 | `08_formulario_validaciones.png` | Formulario con "Este campo es obligatorio" en cada campo | Presiona Guardar con el formulario vacío. |
| 9 | `09_selector_fecha.png` | Calendario con los días futuros deshabilitados | Toca el campo Fecha de edición. |
| 10 | `10_modo_oscuro.png` | Lista "Mis libros" en modo oscuro | Toca el botón de luna en la barra superior. |
| 11 | `11_respaldo_local.png` | Aviso "…datos del respaldo local (libros_ejemplo.json)" con la fecha llena | En modo avión, busca "El principito". |
| 12 | `12_inicio.png` | Pantalla "Inicio" con la presentación, el contador y los accesos | Inicia sesión con el usuario de prueba. |
| 13 | `13_registro.png` | Hoja "Crear cuenta nueva" con los 4 campos llenos | En el login, toca "Crear cuenta nueva". |
| 14 | `14_perfil.png` | "Mi perfil" con los datos de la cuenta y el bloque para cambiar la contraseña | Toca el icono de persona del `AppBar`. |

Las capturas 8 a 14 no estaban en la lista original, pero el Documento Técnico usa la 8 y la 9, la 10 y la 11 muestran el tema oscuro y el respaldo, la 12 la pantalla de inicio, y la 13 y la 14 el registro y el perfil.

## Guion del video (3 minutos)

Graba la pantalla del celular (o de Chrome) con audio. Habla en primera persona.

### Minuto 1 (0:00 – 1:00): login y validaciones

| Tiempo | Acción en pantalla | Qué decir |
|---|---|---|
| 0:00 | Abrir la app, pantalla de login | "Soy Diego Emiliano Martínez Enciso, 5° A. Esta es la Pequeña APP Biblioteca, hecha en Flutter con SQLite y la API de Open Library." |
| 0:10 | Presionar Entrar con todo vacío | "Ambos campos son obligatorios; el error aparece debajo de cada uno." |
| 0:20 | Escribir `malo@ucol` y `123`, Entrar | "Se valida el formato del correo y que la contraseña tenga al menos 6 caracteres." |
| 0:35 | Escribir `otro@ucol.mx` / `Incorrecta1`, Entrar | "Con datos bien escritos pero que no son del usuario, muestra 'Correo o contraseña incorrectos'." |
| 0:45 | Tocar "Usar" y luego Entrar | "Con el usuario de prueba entra a la pantalla de inicio: presenta el proyecto, cuenta los libros y da acceso a los módulos." |

### Minuto 2 (1:00 – 2:00): CRUD

| Tiempo | Acción en pantalla | Qué decir |
|---|---|---|
| 1:00 | Lista con los 5 libros precargados | "La primera vez, la base se llena con 5 libros de ejemplo. Arriba están el saludo con el contador, el buscador y los chips por clasificación." |
| 1:05 | Agregar libro → Guardar vacío | "Todos los campos son obligatorios." |
| 1:15 | Llenar a mano un libro (título, autor, editorial, clasificación, fecha) y Guardar | "La clasificación sólo permite las seis opciones, y la fecha se elige con calendario; los días futuros están bloqueados. Al guardar regresa a la lista actualizada." |
| 1:35 | Tocar el libro, cambiar la clasificación, Guardar | "Al tocar un libro se edita." |
| 1:45 | Eliminar → Cancelar; Eliminar → Eliminar | "Eliminar pide confirmación. Si cancelo, se queda; si confirmo, se borra de SQLite." |

### Minuto 3 (2:00 – 3:00): API y persistencia

| Tiempo | Acción en pantalla | Qué decir |
|---|---|---|
| 2:00 | Agregar libro → escribir "The Hobbit" → "Autocompletar desde Open Library" | "Este botón hace un GET a openlibrary.org/search.json con el título, revisa que la respuesta sea 200 y toma el título, autor y editorial del primer resultado." |
| 2:20 | Elegir clasificación y fecha, Guardar | "Lo complemento y lo guardo." |
| 2:30 | (Opcional) Modo avión → buscar "El principito" | "Sin internet usa el archivo local de respaldo con 5 libros." |
| 2:40 | Escribir en el buscador y tocar un chip de clasificación | "El buscador filtra por título y los chips por clasificación." |
| 2:42 | Tocar el botón de luna/sol | "Con un clic cambio entre modo claro y oscuro; la transición es un vidrio esmerilado que se desvanece y no pierde lo que estaba haciendo." |
| 2:48 | Cerrar la app por completo (quitarla de recientes) y abrirla de nuevo, entrar | "Cierro la app y la vuelvo a abrir: los libros siguen ahí porque se guardan en SQLite." |
| 2:55 | Lista con los libros | "Eso es todo, gracias." |
