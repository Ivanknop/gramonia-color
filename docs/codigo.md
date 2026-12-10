# Notas del código

Lo que no entra en un comentario corto.

## Pintar (`lib/engine/pintura.dart`, `lib/engine/vista.dart`)

- **Toque tolerante** (`regionParaToque`): si el dedo no cae justo en una región pendiente del
  número elegido, pero hay una a menos de `tolerancia` (unidades del viewBox), se toma la más
  cercana. Así las regiones chicas se pueden pintar aunque el dedo caiga un poco al costado.
- **Encuadrar** (`encuadreEntero`): el dibujo se arma entero en el área con `margenDibujo`
  alrededor, y eso es el zoom 1 (la vista inicial y la de "Encuadrar"). Si hay un cartel arriba,
  el encuadre lo achica y lo baja a lo libre; el `InteractiveViewer` recibe esa escala como
  `minScale` y las holguras como `boundaryMargin`, porque si no, con zoom menor a 1, el primer
  gesto lo vuelve a pegar al borde. Cuando el cartel aparece o se va con el dibujo encuadrado,
  la vista lo sigue (`_seguirAlCartel` en `lib/ui/lienzo.dart`).
- **Sugerir la lupa** (`lib/engine/pista.dart`): cuenta como trabado con `esperaParaPista`
  (20 s) sin pintar una región, mirando o moviendo el dibujo, o con `erroresParaPista` (3)
  toques equivocados seguidos, y si quedan regiones pendientes. El reloj de `Pintar` avanza de a
  un segundo solo cuando `pistaPermitida`. Pintar bien, usar la lupa o la bomba reinicia todo;
  tocar la lupa descarta la sugerencia hasta que se pinte algo.
- **Manito del tutorial** (`lib/engine/manito.dart`, `lib/ui/manito.dart`): aparece con
  `esperaManito` (6 s) sin un toque válido y repite el gesto cada `ritmoManito` (2 s). El motor
  dice a qué apunta (`DestinoManito`: un color, una región, la lupa, la bomba o la zona de la
  bomba) y la pantalla lo pasa a coordenadas con GlobalKeys y `LienzoState.aPantalla`. Si la
  región quedó fuera de la vista por el zoom, señala "Encuadrar".
- **Zoom máximo** (`escalaMaxima`): el necesario para que el número más chico se lea con al menos
  `tamanoLegible` puntos y la región más chica tenga un radio tocable de al menos `radioTocable`
  puntos. Siempre entre 4x y 16x.

## Dibujo (`lib/ui/pintor_cuadro.dart`)

Con ilustración, el cuadro es un libro para colorear: lo pendiente es blanco con contorno negro y
cada región pintada se rellena con la ilustración a color (`ImageShader`), con sus luces y
sombras, no con un color plano.

## Guardar en el celular (`lib/ui/galeria.dart`, `MainActivity.kt`)

Canal `gramonia/galeria`, sin permisos ni dependencias:

- `guardar` (`bytes`, `nombre`, `carpeta`) devuelve `{uri, enGaleria}`, o null si se canceló.
  En Android 10 o más va con MediaStore a `Pictures/Gramonia a Color/` (`IS_PENDING` mientras se
  escribe; si el nombre ya existe, MediaStore lo numera). En Android 9 o menos (el minSdk es 24)
  abre `ACTION_CREATE_DOCUMENT` y quien juega elige dónde guardarlo: así no hace falta
  `WRITE_EXTERNAL_STORAGE`.
  Si Android cierra la Activity con el selector abierto, responde null; y si al volver al juego
  la respuesta no llega en `esperaAlVolver`, el botón se habilita igual.
- `usarComo` (`uri`, `titulo`) abre el selector del sistema con `ACTION_ATTACH_DATA` y permiso
  de lectura para esa uri (fondo de pantalla, contacto…): sin `SET_WALLPAPER`.

La imagen la arma `pngDeObra` con el mismo `PintorCuadro`, todo pintado y sin números, al tamaño
de la ilustración (o con lado mayor 1440 si no hay). Qué obras se guardan y con qué nombre:
`lib/engine/guardar.dart`.

## Mapa (`lib/datos/mapa.dart`)

Las manchas de color de una zona se reparten eligiendo cada vez el punto más alejado de los ya
elegidos (muestreo del punto más lejano), así cubren la zona de forma pareja.

## Obras y modo libre

- `clasificarObras` (`lib/estado/obras.dart`): en progreso, la más reciente primero; terminadas,
  la terminada más recientemente primero. El tutorial y el final no aparecen: se juegan desde la
  galería.
- `cuadrosLibres` (`lib/engine/progresion.dart`): los cuadros `solo_libre` y los de la historia
  que ya se colorearon ahí. El tutorial y el final se juegan desde la historia.
- `Progreso.rehacer`: una obra de la historia se sigue pintando con la misma clave; una del modo
  libre pasa a la clave de la variante de la dificultad nueva.

## Niveles (`scripts/convertir_arte.py`, `lib/engine/niveles.dart`)

La cantidad de colores de cada nivel es la misma en Dart y en Python, y los tests de los dos lados
usan los mismos valores: 10 en el nivel 1 y, de ahí en más, `c + c // 2`.

## Capturas y GIF (`tool/`)

No son tests: se corren a mano y dejan todo en `temp/` (ignorada por git).

```bash
flutter test tool/capturas_test.dart   # → temp/capturas/*.png
flutter test tool/gif_test.dart        # → temp/gif/<nombre>/ (PNG + cuadros.json)
python3 scripts/armar_gif.py           # → temp/gif/introduccion.gif, tutorial.gif
```

`cuadros.json` dice cuánto dura cada cuadro y dónde tocó el dedo. El GIF de la intro va de la
portada a la pantalla de niveles; el del tutorial simula a alguien que lo juega entero.
