#!/usr/bin/env python3
"""
Convierte todas las imágenes de arte/ listadas en scripts/catalogo-arte.json
en cuadros (assets/cuadros/<id>.svg + <id>.json) y en sus variantes de
dificultad (assets/variantes/<id>--<dificultad>.svg + .json, según
assets/dificultades.json; usan la ilustración del cuadro).

arte/ no se versiona (está en .gitignore): son los originales, que quedan solo
en la máquina de quien dibuja. Si un original no está, se usa la ilustración
del cuadro (assets/cuadros/<id>.webp), que alcanza para la grilla del
conversor; el mapa, la música y los íconos se saltean (quedan los de assets/).

Uso: python3 scripts/convertir_arte.py          (todo: cuadros, variantes, mapa y música)
     python3 scripts/convertir_arte.py <id> ... (solo esos cuadros, con sus variantes;
                                                 "mapa", "musica", "iconos", "personajes", "tutorial", "final" o "variantes" = las de todos;
                                                 --sin-variantes: solo los cuadros)
"""

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import imagen_a_cuadro  # noqa: E402

RAIZ = Path(__file__).resolve().parent.parent
CATALOGO = RAIZ / "scripts" / "catalogo-arte.json"


DIR_MAPA = RAIZ / "assets" / "mapa"

# Igual que lib/engine/niveles.dart: colores(n) = c + c // 2, con c = colores(n-1) y 10 en el 1.
# El nivel de cada obra va en catalogo-arte.json.
COLORES_DEL_NIVEL_1 = 10


def valor_del_nivel(n: int, inicial: int) -> int:
    if n < 1:
        raise ValueError("los niveles con obras empiezan en 1")
    valor = inicial
    for _ in range(1, n):
        valor += valor // 2
    return valor


def colores_del_nivel(nivel: int) -> int:
    """Colores de cada obra del nivel `nivel`."""
    return valor_del_nivel(nivel, COLORES_DEL_NIVEL_1)


DIR_CUADROS = RAIZ / "assets" / "cuadros"
DIR_VARIANTES = RAIZ / "assets" / "variantes"
DIFICULTADES = RAIZ / "assets" / "dificultades.json"


def ancho_para(regiones: int) -> int:
    """Grilla de trabajo según la cantidad de regiones buscada (más regiones, más detalle)."""
    if regiones <= 120:
        return 120
    if regiones <= 250:
        return 170
    if regiones <= 450:
        return 220
    return 260


def fuente(c: dict) -> Path:
    """
    Imagen de origen: el original de arte/ o, si ya se borró, la ilustración
    del cuadro (o la del cuadro `desde`, si la toma prestada, como el tutorial).
    """
    original = RAIZ / "arte" / c["imagen"]
    if original.exists():
        return original
    ilustracion = RAIZ / "assets" / "cuadros" / f"{c.get('desde', c['id'])}.webp"
    if ilustracion.exists():
        return ilustracion
    raise FileNotFoundError(f"No está {original} ni {ilustracion}")


def id_variante(cuadro_id: str, dificultad_id: str) -> str:
    return f"{cuadro_id}--{dificultad_id}"


def leer_dificultades() -> list[dict]:
    return json.loads(DIFICULTADES.read_text(encoding="utf-8"))["dificultades"]


def argumentos(p: dict, imagen: Path, id_: str, colores: int, regiones: int) -> list[str]:
    """Argumentos del conversor (sin --ancho: lo pone convertir_con_objetivo)."""
    return [
        str(imagen),
        "--id", id_,
        "--titulo", p["titulo"],
        "--colores", str(colores),
        "--area-minima", str(p["area_minima"]),
        "--suavizado", str(p["suavizado"]),
        "--tolerancia", str(p["tolerancia"]),
        "--curvas", str(p["curvas"]),
        "--regiones", str(regiones),
    ]


def regiones_de(svg: Path) -> int:
    return svg.read_text(encoding="utf-8").count("<path ")


def convertir_con_objetivo(argv: list[str], regiones: int, ancho: int, carpeta: Path, id_: str) -> None:
    """
    Convierte y, si la imagen tiene poco detalle (mucho fondo liso) y no llega
    al 90 % de las regiones buscadas, reintenta con una grilla más fina.
    """
    for _ in range(4):
        imagen_a_cuadro.main(argv + ["--ancho", str(ancho)])
        if regiones_de(carpeta / f"{id_}.svg") >= 0.9 * regiones:
            return
        ancho = round(ancho * 1.35)
        print(f"  {id_}: pocas regiones, otra vez con grilla de {ancho}")


def convertir_variantes(p: dict) -> None:
    """
    Una variante por dificultad, con sus colores exactos y su objetivo de regiones.
    Con pocos colores hay menos regiones naturales: la grilla es la de un objetivo
    del doble, para que alcancen.
    """
    imagen = fuente(p)
    for d in leer_dificultades():
        id_ = id_variante(p["id"], d["id"])
        argv = argumentos(p, imagen, id_, d["colores"], d["regiones"])
        argv += ["--carpeta", str(DIR_VARIANTES), "--sin-ilustracion"]
        convertir_con_objetivo(argv, d["regiones"], ancho_para(d["regiones"] * 2), DIR_VARIANTES, id_)


def convertir_mapa(catalogo: dict) -> None:
    """Mapa provisorio: la ilustración comprimida; la app la muestra en gris y la colorea."""
    from PIL import Image

    fuente_mapa = RAIZ / "arte" / catalogo["mapa"]["imagen"]
    if not fuente_mapa.exists():
        print(f"Mapa: falta {fuente_mapa.name} en arte/ (queda el de assets/mapa)")
        return
    DIR_MAPA.mkdir(parents=True, exist_ok=True)
    img = Image.open(fuente_mapa).convert("RGB")
    img.thumbnail((imagen_a_cuadro.LADO_MAXIMO_IMAGEN,) * 2)
    img.save(DIR_MAPA / "gramonia.webp", "WEBP", quality=80, method=6)
    print(f"Mapa → {DIR_MAPA / 'gramonia.webp'} ({img.width}x{img.height})")


DIR_ICONOS = RAIZ / "assets" / "iconos"

# Íconos de la app: arte/<origen>.png → assets/iconos/<destino>.png.
ICONOS = {"lupa": "lupa", "bomba": "bomba", "carro": "tienda", "manito": "manito"}
LADO_ICONO = 144  # px: unos 48 dp en una pantalla de densidad 3x.

# Íconos de contorno que se tiñen: (líneas, relleno de lo encerrado, brillos), así se leen sobre
# cualquier color. Los brillos son las líneas sueltas dentro del relleno. Son colores del tema
# (lib/ui/comun.dart): LILA es Tema.lila y CONTORNO, Tema.contornoTitulo.
LILA = (0x8A, 0x5C, 0xB5)
CONTORNO = (0x2E, 0x1F, 0x47)
BLANCO = (255, 255, 255)
TENIDOS = {"manito": (LILA, BLANCO, None), "bomba": (CONTORNO, LILA, BLANCO)}


def tenir_contorno(img, color, relleno=BLANCO, brillo=None):
    """
    Pinta de [color] las líneas de un ícono de contorno (respetando su transparencia), rellena de
    [relleno] lo que queda encerrado por ellas y pinta de [brillo] las líneas sueltas que quedan
    dentro del relleno (los reflejos). Lo transparente que toca el borde sigue igual.
    """
    import numpy as np
    from PIL import Image
    from scipy import ndimage

    rgba = np.array(img.convert("RGBA"))
    alfa = rgba[..., 3]
    huecos, _ = ndimage.label(alfa <= 128)
    de_afuera = set(np.unique(np.concatenate([huecos[0], huecos[-1], huecos[:, 0], huecos[:, -1]])))
    adentro = (alfa <= 128) & ~np.isin(huecos, list(de_afuera))
    lineas = np.zeros_like(rgba)
    lineas[..., :3] = color
    lineas[..., 3] = alfa
    if brillo is not None:
        trazos, n = ndimage.label(alfa > 0)
        for i in range(1, n + 1):
            trazo = trazos == i
            alrededor = ndimage.binary_dilation(trazo, iterations=2) & ~trazo
            if adentro[alrededor].all():
                lineas[trazo, :3] = brillo
    # Un poco más grande, para que no quede un filo transparente bajo el borde suavizado.
    adentro = ndimage.binary_dilation(adentro, iterations=2)
    fondo = np.zeros_like(rgba)
    fondo[adentro] = (*relleno, 255)
    resultado = Image.fromarray(fondo, "RGBA")
    resultado.alpha_composite(Image.fromarray(lineas, "RGBA"))
    return resultado


def convertir_iconos() -> None:
    """Achica los íconos (PNG con transparencia) al tamaño en que se usan."""
    from PIL import Image

    DIR_ICONOS.mkdir(parents=True, exist_ok=True)
    for origen, destino in ICONOS.items():
        fuente_icono = RAIZ / "arte" / f"{origen}.png"
        if not fuente_icono.exists():
            print(f"Ícono: falta {fuente_icono.name} en arte/ (queda el de assets/iconos)")
            continue
        img = Image.open(fuente_icono).convert("RGBA")
        if origen in TENIDOS:
            img = tenir_contorno(img, *TENIDOS[origen])
        img.thumbnail((LADO_ICONO, LADO_ICONO), Image.Resampling.LANCZOS)
        img.save(DIR_ICONOS / f"{destino}.png", optimize=True)
        print(f"Ícono → {DIR_ICONOS / destino}.png ({img.width}x{img.height})")


DIR_PERSONAJES = RAIZ / "assets" / "personajes"

# arte/<id>.png con transparencia, o arte/<id>.jpeg con fondo claro o cuadriculado (el
# "transparente" pintado) → <id>.webp sin fondo y ajustado a la figura.
PERSONAJES = ["gobi"]
ALTO_PERSONAJE = 800
# Lo casi transparente de un PNG (polvo que deja el borrado del fondo) no cuenta como figura.
ALFA_MINIMO = 10


def recortar_fondo(img):
    """
    Deja transparente lo claro y sin color que se conecta con el borde de la
    imagen. El contorno oscuro del personaje hace de límite (lo claro de adentro,
    como los ojos, queda).
    """
    import numpy as np
    from PIL import Image
    from scipy import ndimage

    rgb = np.asarray(img.convert("RGB")).astype(int)
    claro = (rgb.min(axis=2) > 185) & (rgb.max(axis=2) - rgb.min(axis=2) < 16)
    etiquetas, _ = ndimage.label(claro)
    del_borde = set(np.unique(np.concatenate(
        [etiquetas[0], etiquetas[-1], etiquetas[:, 0], etiquetas[:, -1]])))
    fondo = np.isin(etiquetas, list(del_borde - {0}))
    # Cerrar el ruido de compresión que queda suelto en el fondo y comer el halo del contorno.
    figura = ndimage.binary_fill_holes(ndimage.binary_opening(~fondo, iterations=3))
    piezas, n = ndimage.label(figura)
    if n > 1:
        figura = piezas == 1 + int(np.argmax(ndimage.sum(figura, piezas, range(1, n + 1))))
    figura = ndimage.binary_erosion(figura, iterations=2)
    alfa = ndimage.gaussian_filter(figura.astype(float), 1.2)
    salida = np.dstack([rgb, np.round(alfa * 255)]).astype("uint8")
    recortada = Image.fromarray(salida, "RGBA")
    return recortada.crop(recortada.getchannel("A").getbbox())


def tiene_transparencia(img) -> bool:
    return img.mode in ("RGBA", "LA", "PA") and img.getchannel("A").getextrema()[0] < 255


def ajustar_a_la_figura(img):
    """Borra el polvo casi transparente y recorta al borde de la figura, sin tocarla."""
    import numpy as np
    from PIL import Image

    rgba = np.array(img.convert("RGBA"))
    rgba[rgba[..., 3] < ALFA_MINIMO, 3] = 0
    limpia = Image.fromarray(rgba, "RGBA")
    return limpia.crop(limpia.getchannel("A").getbbox())


def original_del_personaje(id_):
    for extension in ("png", "jpeg", "jpg"):
        origen = RAIZ / "arte" / f"{id_}.{extension}"
        if origen.exists():
            return origen
    return None


def convertir_personajes() -> None:
    from PIL import Image

    for id_ in PERSONAJES:
        origen = original_del_personaje(id_)
        if origen is None:
            print(f"Personaje: falta arte/{id_}.png o .jpeg (queda el de assets/personajes)")
            continue
        img = Image.open(origen)
        img = ajustar_a_la_figura(img) if tiene_transparencia(img) else recortar_fondo(img)
        img.thumbnail((ALTO_PERSONAJE, ALTO_PERSONAJE), Image.Resampling.LANCZOS)
        destino = DIR_PERSONAJES / f"{id_}.webp"
        img.save(destino, "WEBP", quality=85, method=6)
        print(f"Personaje → {destino} ({img.width}x{img.height}, {destino.stat().st_size // 1024} KB)")


DIR_MUSICA = RAIZ / "assets" / "musica"


def convertir_musica() -> None:
    """Comprime arte/musica/*.mp3 a AAC 80 kbps (assets/musica/<nombre>.m4a)."""
    import subprocess

    DIR_MUSICA.mkdir(parents=True, exist_ok=True)
    for mp3 in sorted((RAIZ / "arte" / "musica").glob("*.mp3")):
        nombre = mp3.stem.lower().replace("_", "-").replace(" ", "-")
        destino = DIR_MUSICA / f"{nombre}.m4a"
        subprocess.run(
            ["ffmpeg", "-v", "error", "-y", "-i", str(mp3), "-vn", "-c:a", "aac", "-b:a", "80k",
             "-ar", "44100", str(destino)],
            check=True,
        )
        print(f"Música → {destino} ({destino.stat().st_size // 1024} KB)")


def convertir_cuadro(p: dict, colores: int, orden: int) -> None:
    """Un cuadro de la historia (o el tutorial) con sus colores exactos."""
    imagen = fuente(p)
    argv = argumentos(p, imagen, p["id"], colores, p["regiones"])
    argv += ["--orden", str(orden)]
    # Si la fuente ya es la ilustración del cuadro, no se reescribe
    # (se volvería a comprimir con pérdida).
    if imagen == DIR_CUADROS / f"{p['id']}.webp":
        argv.append("--sin-ilustracion")
    ancho = p.get("ancho") or ancho_para(p["regiones"])
    convertir_con_objetivo(argv, p["regiones"], ancho, DIR_CUADROS, p["id"])


def main() -> int:
    catalogo = json.loads(CATALOGO.read_text(encoding="utf-8"))
    base = catalogo["por_defecto"]
    sin_variantes = "--sin-variantes" in sys.argv[1:]
    pedidos = {a for a in sys.argv[1:] if a != "--sin-variantes"}
    if not pedidos or "mapa" in pedidos:
        convertir_mapa(catalogo)
    if not pedidos or "musica" in pedidos:
        convertir_musica()
    if not pedidos or "iconos" in pedidos:
        convertir_iconos()
    if not pedidos or "personajes" in pedidos:
        convertir_personajes()
    if not pedidos or "tutorial" in pedidos:
        # El tutorial va primero en el catálogo (orden 0) y no tiene variantes.
        t = {**base, **catalogo["tutorial"]}
        convertir_cuadro(t, t["colores"], 0)
    if not pedidos or "final" in pedidos:
        f = {**base, **catalogo["final"]}
        convertir_cuadro(f, f["colores"], len(catalogo["cuadros"]) + 1)
    todas_las_variantes = not pedidos or "variantes" in pedidos
    for orden, c in enumerate(catalogo["cuadros"], start=1):
        p = {**base, **c}
        if not pedidos or c["id"] in pedidos:
            # En la historia, los colores salen del nivel de la obra; los de
            # solo modo libre traen los suyos (se juegan en las variantes).
            colores = p["colores"] if p.get("solo_libre") else colores_del_nivel(p["nivel"])
            convertir_cuadro(p, colores, orden)
        if todas_las_variantes or (c["id"] in pedidos and not sin_variantes):
            convertir_variantes(p)
    print("Listo. Si hay cuadros nuevos, asignales una pieza en lib/datos/biomas.dart.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
