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

Graba la pantalla del celular o del emulador con audio, y habla en primera persona.

**Antes de grabar:**
- Para que aparezcan los 5 libros precargados, desinstala la app y vuelve a instalar `Aplicacion/proyecto.apk`. Eso borra los datos de pruebas anteriores.
- Ten listo el modo avión para el minuto 3.

Puedes grabar con la herramienta del emulador (menú `⋯` → Screen record) o desde la computadora:
```powershell
adb shell screenrecord --time-limit 180 /sdcard/VideoDemostracion.mp4
```
```powershell
adb pull /sdcard/VideoDemostracion.mp4 "Proyecto APP_Ordinario/Evidencias/VideoDemostracion.mp4"
```
`screenrecord` no graba audio: si usas ese método, agrega tu voz al editar el video.

### Minuto 1 (0:00 – 1:00): acceso y cuentas

| Tiempo | Acción en pantalla | Qué decir |
|---|---|---|
| 0:00 | Abrir la app, pantalla de login | "Soy Diego Emiliano Martínez Enciso, 5° A. Esta es la Pequeña APP Biblioteca, hecha en Flutter con SQLite y la API de Open Library." |
| 0:08 | Escribir `malo@ucol` y `123`, Entrar | "El correo debe tener formato válido y la contraseña al menos 6 caracteres; el error aparece debajo de cada campo." |
| 0:18 | Escribir `otro@ucol.mx` / `Incorrecta1`, Entrar | "Con datos bien escritos pero que no existen en la base, muestra 'Correo o contraseña incorrectos'. El login consulta la tabla usuarios de SQLite." |
| 0:28 | "Crear cuenta nueva" → nombre, correo, contraseña y confirmación → "Crear cuenta" | "Puedo registrarme. El correo no puede repetirse y la contraseña se guarda cifrada, no en texto." |
| 0:45 | Escribir la contraseña de la cuenta nueva → Entrar | "Entro con la cuenta que acabo de crear. La pantalla de inicio presenta el proyecto, cuenta los libros y da acceso a los módulos." |

### Minuto 2 (1:00 – 2:00): CRUD de libros

| Tiempo | Acción en pantalla | Qué decir |
|---|---|---|
| 1:00 | "Mis libros": los 5 libros precargados | "La primera vez la base se llena con 5 libros de ejemplo. Arriba están el saludo, el contador, el buscador y los chips por clasificación." |
| 1:08 | Escribir en el buscador; tocar un chip | "El buscador filtra por título y los chips por clasificación, con consultas en SQLite." |
| 1:15 | "Agregar libro" → Guardar vacío | "Todos los campos son obligatorios." |
| 1:22 | Escribir "The Hobbit" → "Autocompletar desde Open Library" | "Este botón hace un GET a openlibrary.org/search.json, revisa que la respuesta sea 200 y toma título, autor y editorial del primer resultado." |
| 1:35 | Elegir clasificación y fecha (mostrar días futuros bloqueados) → Guardar | "La clasificación sólo permite seis opciones y la fecha no puede ser futura. Al guardar, regresa a la lista con un aviso." |
| 1:45 | Tocar "Editar" en un libro → cambiar la clasificación → Guardar | "Así se edita." |
| 1:52 | "Eliminar" → Cancelar; "Eliminar" → Eliminar | "Eliminar pide confirmación; si confirmo, se borra de SQLite." |

### Minuto 3 (2:00 – 3:00): API sin internet, perfil y persistencia

| Tiempo | Acción en pantalla | Qué decir |
|---|---|---|
| 2:00 | Modo avión → "Agregar libro" → "El principito" → Autocompletar | "Sin internet, la app usa el respaldo local libros_ejemplo.json y me avisa de dónde vienen los datos." Después quita el modo avión. |
| 2:15 | Icono de persona → "Mi perfil" → cambiar el nombre → "Guardar cambios" | "En mi perfil edito mi nombre y correo; se guardan en SQLite." |
| 2:25 | Contraseña actual, nueva y confirmación → "Actualizar contraseña" | "También cambio mi contraseña: verifica la actual y guarda la nueva." |
| 2:35 | Botón de luna/sol | "Con un clic cambio entre modo claro y oscuro con una transición de vidrio esmerilado." |
| 2:40 | Cerrar sesión → cerrar la app desde recientes → abrirla → entrar con la contraseña nueva | "Cierro la app por completo y entro con la contraseña nueva: los usuarios y los libros siguen ahí porque todo se guarda en SQLite." |
| 2:55 | Lista con los libros | "Eso es todo, gracias." |
