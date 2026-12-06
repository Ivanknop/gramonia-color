# Notas del código

Lo que no entra en un comentario corto.

## Pintar (`lib/engine/pintura.dart`, `lib/engine/vista.dart`)

- **Toque tolerante** (`regionParaToque`): si el dedo no cae justo en una región pendiente del
  número elegido, pero hay una a menos de `tolerancia` (unidades del viewBox), se toma la más
  cercana. Así las regiones chicas se pueden pintar aunque el dedo caiga un poco al costado.
- **Zoom máximo** (`escalaMaxima`): el necesario para que el número más chico se lea con al menos
  `tamanoLegible` puntos y la región más chica tenga un radio tocable de al menos `radioTocable`
  puntos. Siempre entre 4x y 16x.

## Dibujo (`lib/ui/pintor_cuadro.dart`)

Con ilustración, el cuadro es un libro para colorear: lo pendiente es blanco con contorno negro y
cada región pintada se rellena con la ilustración a color (`ImageShader`), con sus luces y
sombras, no con un color plano.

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
