# Play Console: respuestas para "Seguridad de los datos" y "Público objetivo"

Borrador según la auditoría del 7 de diciembre de 2026 (versión 1.2.1+4). Si se suma un permiso
o una dependencia que maneje datos, revisar todo esto y la política (ver CLAUDE.md).

URL de la política: https://ivanknop.github.io/gramonia-color/privacidad/

## Qué se verificó

- Permisos del APK de release (`aapt dump permissions`): solo
  `com.coloresdegramonia.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, que lo agrega AndroidX y es
  interno. **No hay `INTERNET`** (está solo en los manifests de debug y profile, para el hot reload).
- Dependencias: `shared_preferences`, `audioplayers` (y de rebote `path_provider`, `jni`) y
  `material_ui`. Ninguna manda datos, usa identificadores ni muestra anuncios. No hay Firebase,
  analytics, crash reporting ni SDK de anuncios.
- Lo guardado: un JSON local con el progreso, el nombre o apodo (opcional) y el género elegido.
- Red: ninguna. Los dos enlaces (blog y política) los abre el navegador, que es otra app.
- Guardar en el celular (rama `testers-etapa-1`, 7 de diciembre de 2026): se volvió a verificar el
  manifest de release con `aapt dump permissions` y **no hay permisos nuevos** (sigue sin
  `INTERNET`, sin `WRITE_EXTERNAL_STORAGE` ni `SET_WALLPAPER`). En Android 10 o más la imagen va
  con MediaStore a `Pictures/Gramonia a Color/`, que no pide permiso; en Android 9 o menos quien
  juega elige dónde guardarla (`ACTION_CREATE_DOCUMENT`). "Ponerlo de fondo" abre el selector
  del sistema.
- Copia de seguridad de Android: activada por defecto (`allowBackup` sin cambiar).

## Seguridad de los datos (Contenido de la app → Seguridad de los datos)

| Pregunta | Respuesta | Por qué |
|---|---|---|
| ¿Tu app recopila o comparte alguno de los tipos de datos del usuario obligatorios? | **No** | Sin permiso de internet, nada puede salir del celular. |
| (Si pide confirmar) ¿Todos los datos se cifran en tránsito? | No aplica | No hay tránsito. |
| (Si pide confirmar) ¿Ofrecés una forma de solicitar que se borren los datos? | No aplica | No recibimos datos. Se borran desinstalando o con "Borrar datos". |

Con "No" en la primera pregunta, Play Console no pide el resto y la ficha muestra "No se
recopilan datos" y "No se comparten datos con terceros".

Por qué cada cosa **no cuenta** como recopilación para Google:

- **Progreso, nombre y género:** se procesan solo en el dispositivo y nunca se transmiten.
  Google aclara que lo que se procesa de forma local y no sale del dispositivo no es
  "recopilación".
- **Copia de seguridad de Android:** la hace el sistema con la cuenta de Google de quien usa el
  celular; el desarrollador no tiene acceso. Google la excluye de la declaración.
  **(a confirmar)**: revisar que la guía de Play Console siga diciendo lo mismo al cargarla.
- **Enlaces al navegador:** lo que pase en el blog o en GitHub Pages lo maneja el navegador y
  esos sitios, no la app.
- **Música:** son archivos incluidos en el APK; no se descargan.
- **Cuadros guardados en la galería:** los guarda quien juega, en su celular, y no salen del
  dispositivo por el juego. Lo que hagan después la galería u otras apps (por ejemplo, una copia
  de fotos en la nube) es de esas apps. No es recopilación: la respuesta sigue siendo **No**.

## Política de privacidad (Contenido de la app → Política de privacidad)

Pegar: `https://ivanknop.github.io/gramonia-color/privacidad/`
(La versión en inglés está en `.../privacidad/en/`, enlazada desde la página).

## Público objetivo y contenido

| Pregunta | Respuesta sugerida |
|---|---|
| Grupos de edad del público objetivo | **6 a 8** y **9 a 12** (primaria). "5 años o menos" y "13 en adelante" son opcionales **(a confirmar)**. Con cualquier grupo menor de 13, la app entra en el programa Familias. |
| ¿La app podría atraer involuntariamente a niños? | No se pregunta si el público objetivo ya incluye niños. |
| ¿Contiene anuncios? | **No** |
| Programa "Aprobado por docentes" | Opcional. **(a confirmar)** si querés postularla. |
| Política para Familias: SDKs | No usa SDKs de terceros que recolecten datos; nada que certificar. |
| Política para Familias: ubicación, identificadores, cámara, etc. | No accede a ninguno. |
| Política para Familias: enlaces fuera de la app | Dos enlaces de texto (blog de los cuentos y política), sin puerta parental por decisión de Iván. No son anuncios ni compras. |

## Otras declaraciones de "Contenido de la app"

| Sección | Respuesta sugerida |
|---|---|
| Anuncios | No contiene anuncios |
| Acceso a la app | Todas las funciones están disponibles sin restricciones (no hay login) |
| Clasificación de contenido (IARC) | Categoría "Juego"; sin violencia, miedo, lenguaje, drogas, sexo, apuestas ni compras. No hay interacción entre usuarios, ni se comparte ubicación ni información personal. Resultado esperado: apta para todo público. |
| Aplicación gubernamental / financiera / de salud | No |
| ID de publicidad (Android 13+) | **No** usa el ID de publicidad (no hay permiso `AD_ID`) |
| Apps de noticias | No |
