# Gramonia a Color — Documento de diseño (GDD corto)

> Juego para teléfonos Android de pintar por números.

## 1. Historia

Basada en el material de Gramonia (`docs/Cuentos.pdf` y `docs/Universo Gramonia.pdf`).
El texto completo, en borrador para revisar, está en `lib/datos/historia.dart`.

**Gramonia** es una isla enorme que se sostiene sobre las raíces del **Árbol
Mágico**, cuya copa es el cielo. Allá arriba vive el **Rocanón**, el ave-sol; de
noche, sus plumas caídas son las estrellas. La memoria de Gramonia vive en sus
**cuadros**.

**Mututu** —el ser misterioso de la Isla Negra, más allá de las Islas Arcoíris—
se llevó los colores de los cuadros, y sin ellos Gramonia se fue apagando.

El guía es **Gobi, el Lobito Guardián**: el más chiquito de los Lobos, nacido de
un huevo carmesí con mariposas bordadas, que no tenía bioma para cuidar… hasta
ahora. Gobi narra la historia: una introducción la primera vez que se juega
(con una imagen inicial todavía no definida) y un capítulo cada vez que se
completa un nivel. La Isla Negra (nivel 8) termina en suspenso y abre el **nivel final
secreto**; al ganarlo llega el final, con un abrazo para Mututu (Gobi es el coleccionista
de abrazos).

## 1b. Portada

El mapa de Gramonia arranca a todo color y en unos 2,5 segundos se apaga hasta
el blanco y negro (Mututu robando los colores). Ya en gris aparece el título en
dos tiempos, "Gramonia…" y después "Color", en Luckiest Guy con degradado de
lilas (#C8A2C8 → #9B6FBF, en `Tema`) y contorno oscuro. Debajo, dos opciones:

- **Modo historia**: la primera vez, la historia de Gobi (el mapa arranca a
  color y se va apagando escena por escena), el **perfil** (nombre y cómo
  hablarle) y el **tutorial**; después, las pestañas (galería, mis obras, mapa y tienda).
- **Modo libre**: los dibujos para pintar sin historia.

Los dos botones van uno al lado del otro. Debajo, más chico, **Mis obras** (solo si hay
alguna obra guardada): abre las obras en curso y terminadas sin entrar a la historia. Abajo, el link a **Créditos** y la
versión (v1.0.0); arriba a la izquierda, el perfil (nombre y género, para
corregirlos). En los dos modos, la barra de abajo tiene una
opción con flecha hacia atrás ("Portada") que vuelve a la portada. Tocar la
pantalla saltea la animación. Línea de tiempo en `lib/engine/intro.dart`.

## 1c. Tutorial (nivel 0)

Un Árbol Mágico sencillo (por ahora, la ilustración de "El Árbol Mágico de
noche"), con **5 colores y 20 partes**. Los pasos son **obligatorios y en
orden**, y arriba del dibujo se muestra el que toca: elegir un color, pintar
hasta completar uno, usar la lupa y tirar la bomba (en el tutorial no se
gastan); después, terminar el dibujo. En cada paso solo responde lo que pide
(lo demás se ve apagado). Si pasan **6 segundos** sin avanzar, una manito se desliza hasta
donde hay que tocar y hace el gesto de tocar, cada 2 segundos, hasta que se cumpla el paso. Al terminarlo se pasa al **nivel 1** y se ganan
**20 plumas**. Se juega una vez al empezar la historia y se puede **saltar**
(se pasa igual al nivel 1; las 20 plumas quedan para la primera vez que se
termine: los premios son por cumplir las tareas). Desde la galería se puede
**volver a hacer**, ya sin premio. Al llegar al nivel 1 (terminando o
salteando) se regalan **3 lupas y 3 bombas**. Pasos en `lib/engine/tutorial.dart`.

**Tutorial de la tienda**: al completar el nivel 1, el panel final dice "¡A la
tienda!" y el juego se queda en la Tienda (las otras pestañas no responden):
el Lobo regala **5 plumas** y pide comprar una **lupa**. Termina al comprarla;
también se puede saltar.

## 2. Mecánica principal

1. El cuadro se muestra en **blanco y negro puro**, como un libro para
   colorear: regiones blancas con contorno negro y su **número**.
2. Abajo hay una **paleta** con los colores numerados; al abrir un cuadro ya
   está elegido el **color 1**, y sus regiones pendientes se marcan con un tinte.
3. Al tocar una región del número correcto, el color **se expande con
   movimiento desde el dedo** hasta llenarla, mostrando la ilustración a color
   en esa región: con sus luces, sombras y brillos (no un color plano).
   - Toque tolerante: si el dedo cae un poco al costado (~14 puntos) de una
     región pendiente del color elegido, se pinta igual.
   - Número incorrecto: no pinta (vibración suave). Correcto: vibración leve.
4. Al completar un color, la paleta lo marca con ✓ y se pasa al siguiente.
5. **Zoom y paneo** con gestos. El cuadro arranca entero y centrado, con un margen chico y
   debajo del cartel de arriba si hay uno; el botón **Encuadrar** (un cuadrado del que se ven
   las cuatro esquinas, al lado de la lupa y la bomba) vuelve a esa vista.
6. **Lupa** (solo el ícono, con un globito de cuántas quedan): al tocarla se
   enciende (brilla) y al tocarla de nuevo se apaga. Encendida, tocar un color
   que todavía tenga partes sin pintar gasta una y lleva la vista a una de esas
   partes, que se señala. Con un color completo no hace nada (no se gasta).
   Si se traba (20 s sin pintar o 3 toques equivocados seguidos), la lupa late con un anillo
   dorado y arriba dice "¿No encontrás una parte? Probá la lupa." (sin gastarla; ni en el
   tutorial ni mientras la garra barre el mapa).
7. **Bomba de color** (solo el ícono): se enciende y se apaga igual; encendida,
   el próximo toque en el dibujo pinta todas las regiones cercanas, cada una
   con su color, en una onda desde donde cae.
8. Al terminar el cuadro: **festejo** (confeti arcoíris, cartel "¡Terminaste!",
   campanitas y tres vibraciones), mensaje, parte del mapa recuperada y plumas.
   Después, un **timelapse**: la repetición acelerada (2,5 a 6 s) de cómo se
   pintó, región por región en el orden guardado; se puede repetir desde el
   principio, saltear y volver a ver desde el panel final o desde Mis obras. Si se completó un
   nivel, sigue una pantalla breve, "¡Volvió el color!", con el nombre y el texto de cada
   lugar recuperado y una de sus obras pasando de gris a color. El capítulo de Gobi, si lo
   hay, llega al final.

9. **Música**: en cada dibujo suena un tema al azar (de `arte/musica`); al
   terminar sigue otro. Botones "Cambiar música" y "Silenciar".

No hay derrota ni tiempo límite (tampoco en el nivel final). El progreso se guarda en todo momento.

## 2b. Plumas del Rocanón (moneda) y tienda

- Se ganan: **5 por día** al entrar, **3 por cuadro** terminado de la historia
  (también una obra rehecha), en el **modo libre según la dificultad** (Súper
  fácil 1, Fácil 2, Normal 4, Difícil 10, Extremo 25, Imposible 40, Insano 100; campo `plumas` de
  `assets/dificultades.json`, que se ve al elegir la dificultad), **10 por nivel** que se sube en la historia y **20 al
  terminar el tutorial** por primera vez (valores
  en `lib/engine/plumas.dart`).
- Se gastan en la **Tienda** (pestaña con ícono de tienda, la atiende el Lobo
  de la tienda: "No explico mucho. Vendo."): **lupa 5 plumas, bomba 10**. Cada
  compra se confirma ("¿Comprás una lupa por 5 plumas?") y al hacerla aparece
  un cartelito.
- Usar la lupa o la bomba gasta una del inventario. Sin ninguna, se avisa que
  se consiguen en la Tienda.

## 3. Progresión

Gramonia se recorre **nivel por nivel**, con **dificultad creciente**: cada
lugar tiene más obras que el anterior y cada obra más regiones y colores.

| Nivel | Lugares | Colores por obra |
|---|---|---|
| 0 | Tutorial | 5 |
| 1 | Árbol Mágico (3 obras) | 10 |
| 2 | Bosque Mágico (4) | 15 |
| 3 | Reino Animal (5) | 22 |
| 4 | Tierra de las Caperucitas (4) y Prado de las Hadas (3) | 33 |
| 5 | Montaña Dragón (5) y Reino Helado (2) | 49 |
| 6 | La Ciudad (4, linda con el Muelle) y La Costa (6) | 73 |
| 7 | **Islas Arcoíris**: las siete islas (roja, naranja, amarilla, verde, celeste, azul y violeta), una obra por isla; en el mapa se colorean de a una | 109 |
| 8 | Isla Negra (3, con 700 regiones cada una: la dificultad máxima) | 163 |
| Final | Secreto: el mapa entero, contra la garra de Mututu (ver 3b) | 24 |

**Niveles** (`lib/engine/niveles.dart`, nivel de cada lugar en
`lib/datos/biomas.dart`): al llegar a un nivel se abren **todos sus lugares
juntos**, y se pasa al siguiente al terminar todas sus obras disponibles. Los
colores siguen la regla valor(n) = valor(n-1) + ⌊valor(n-1)/2⌋ con el nivel 1
en 10; el conversor genera cada obra con los colores de su nivel (campo
`nivel` de `scripts/catalogo-arte.json`). La galería muestra el nivel actual y
cuántas obras faltan para el siguiente, y agrupa los lugares por nivel.

**Modo libre** (botón en la portada): pintar sin la historia de Mututu ni el
revelado de lugares. Tiene pestañas como la historia: Cuadros, Mis obras (todas, también las de
la historia) y Tienda (las mismas plumas, lupas y bombas; el tutorial de la tienda es solo de la
historia: acá no aparece ni se da por hecho). Entran los cuadros que solo son del modo libre
(`arte/libre<n>`) y los de la historia que ya se colorearon en la historia
(menos el tutorial).

**Capítulos de nivel**: al completar cada nivel, Gobi cuenta qué se recuperó,
cómo sigue la historia y avisa que hay que estar atentos por si vuelve
Mututu (también al terminar el tutorial). Gobi habla solo al completar un
nivel (no hay capítulos por lugar), y los capítulos quedan en "La historia".

**Tienda**: de fondo, la ilustración de la tienda; la atiende el Lobo de la
tienda (dibujo del canon). Al elegir un dibujo se elige la
dificultad; la partida se guarda aparte (clave `<cuadro>--<dificultad>`), da
las plumas de su dificultad, no destapa piezas, y aparece en Mis obras con su dificultad. Al terminar
hay festejo y timelapse igual.

**Rehacer** (Mis obras, en las terminadas): la obra queda en blanco y se
vuelve a pintar en la dificultad que se elija (se puede cambiar cada vez). Lo
desbloqueado no se pierde: las obras terminadas se guardan aparte
(`desbloqueadas`), así que la pieza sigue destapada y el lugar siguiente
abierto. Terminarla de nuevo festeja, pero no da plumas ni pieza.

**Dificultades** (modo libre y "rehacer obra"): súper fácil, fácil, normal,
difícil, extremo, imposible e insano (eran diez: se sacaron mediano, muy difícil
e insano, y divino pasó a llamarse insano, con id `divino`; para achicar el APK). Cada una
tiene colores fijos y un objetivo de regiones, a mano en
`assets/dificultades.json` (de 4 colores y 20 regiones a 50 y 700). El
conversor genera una variante de cada cuadro por dificultad.

- Un lugar se puede jugar cuando los de los niveles anteriores están
  recuperados en todo lo que tienen disponible. Las piezas **"próximamente"**
  (todavía sin obra) no traban.
- Cada obra terminada colorea una parte del **mapa**; con el lugar completo se
  colorea entero. Al completar el nivel, Gobi cuenta su capítulo.
- Las regiones por obra hoy van de 70 (Árbol) a 700 (Isla Negra).

## 3b. Nivel final secreto

Se abre al terminar **todas las obras de la historia** (antes no se anuncia): aparece arriba
de la galería y en el panel de la última obra. Es el mapa de la portada ("Gramonia
entera", 24 colores y 200 regiones). Empieza a todo color y una **garra** (la de Mututu)
lo barre hasta dejarlo gris, en 7 segundos (se saltea tocando). Después se pinta como
siempre, pero la garra **se desplaza y va apagando de a una las partes pintadas**. Acá lo
pendiente se ve como la ilustración en gris, no en blanco.

- **Ritmo** (`RitmoGarra`, en `lib/engine/mututu.dart`): una parte cada 8 segundos con el
  mapa gris, que bajan de forma pareja hasta 5 con el mapa casi completo. En ese tiempo
  viaja hasta la parte y la araña 1,5 segundos mientras pierde el color.
- **Qué apaga**: una al azar entre las 8 pintadas más cercanas a la garra. Las 3 últimas
  que se pintaron están a salvo.
- **Se gana** con todo el mapa a color. **No se pierde**: al salir se guarda lo pintado y la
  garra espera (tampoco avanza en segundo plano). Lupas y bombas valen.
- **Premio**: 100 plumas la primera vez, el capítulo final de Gobi, el
  agradecimiento (sobre el mapa a color sube de a poco el texto, en lila y según el género,
  y al final "Idea original"; se puede saltar), los créditos, que a los 12 segundos vuelven solos a la
  portada, y la portada queda para siempre a todo color. Se puede volver a jugar (3 plumas). No está en Mis obras ni en el modo libre.

## 4. Contenido

- **Cuadros**: SVG con regiones numeradas + JSON con paleta y metadatos
  (ver [formato-cuadros.md](formato-cuadros.md)). Se pueden hacer a mano en un
  editor vectorial o generar desde una imagen con `scripts/imagen_a_cuadro.py`.
- **Lugares (biomas)**: `lib/datos/biomas.dart`. Zonas del mapa provisorio:
  `lib/datos/mapa.dart` (sobre `fondo-caminatas`, que después volverá a ser obra).
- **Historia**: `lib/datos/historia.dart`.
- **Mensaje al terminar una obra**: uno al azar entre varios (`Textos.mensajesObra`),
  según cuántas obras le faltan a su lugar ("¡Falta menos! Ya casi le devolvemos el
  color al Árbol Mágico.").

## 5. Pantallas

- **Inicio** (portada): plumas, "Modo historia", "Modo libre", "Mis obras" (si hay) y, abajo,
  Créditos. La primera vez, el modo historia muestra la introducción y el
  tutorial.
- Pestañas del modo historia (la primera opción de la barra vuelve a la
  portada; el menú de arriba abre "La historia" y los créditos):
  - **Galería**: el tutorial (nivel 0) y las obras agrupadas por nivel y por
    lugar, en orden; lugares bloqueados con candado y piezas "próximamente".
  - **Mis obras**: cuadros empezados (para retomar) y terminados, con miniatura.
  - **Mapa**: Gramonia en gris que se va coloreando; lista de lugares.
- **Pintar**: lienzo grande con zoom, lupa, bomba, avance y paleta.
- **Historia**: escenas con su texto (introducción y capítulos). Gobi aparece cuando habla
  él; en las que cuenta la voz narradora, no. También está en los créditos.

## 6. Ideas para más adelante (fuera del alcance inicial)

- Pistas: un toque largo en un color muestra dónde quedan regiones pendientes.
- Galería por categorías y cuadros "especiales" de Gramonia.
- Exportar/compartir el cuadro terminado.
- Coleccionables de Mututu (frases, apariciones escondidas en los cuadros).
- Modo "pincel": arrastrar para pintar varias regiones seguidas.
