/// Textos visibles del juego. Los que tienen género llevan `{chico|chica|neutro}` y se resuelven
/// con `Progreso.texto`.
library;

import 'biomas.dart';

abstract final class Textos {
  // Perfil: nombre y género (después de la introducción)
  static const perfil = 'Mi perfil';
  static const perfilNombre = '¿Cómo te llamás?';
  static const perfilNombreAyuda = 'Tu nombre o un apodo';
  static const perfilListo = 'Listo';
  static const generoPregunta = '¿Cómo querés que te hable?';
  static const generoChico = 'Chico';
  static const generoChica = 'Chica';
  static const generoNeutro = 'Prefiero no decir';

  // Niveles (modo historia)
  static String nivel(int n) => n == 0 ? tutorial : ['Nivel $n', ?nombresDeNivel[n]].join(' · ');
  static String tituloNivel(int n) => n == 0 ? 'Nivel 0 · $tutorial' : nivel(n);
  static String paraElNivel(int hechas, int necesarias, int siguiente) =>
      '$hechas de $necesarias obras para llegar al nivel $siguiente';
  static const historiaCompleta = '¡Le devolviste todos los colores a Gramonia!';
  static const finalTeEspera = '¡Apareció un nivel secreto!';
  static const bloqueadoPorNivel = 'Se desbloquea al terminar el nivel anterior';

  static const tutorial = 'Tutorial';
  static const tutorialSaltar = saltar;
  static const tutorialElegirColor = 'Elegí un color de la paleta de abajo.';
  static const tutorialCompletarColor =
      'Tocá las partes del dibujo que tienen ese número hasta pintarlas todas. '
      'Así completás un color.';
  static const tutorialLupa =
      '¡Muy bien! ¿Y si no encontrás una parte? Tocá la lupa (se enciende) y '
      'después un color: te muestra una parte que falta. Acá es gratis.';
  static const tutorialBomba =
      'Ahora la bomba de color: tocala y después tocá el dibujo. Pinta un montón '
      'de partes de una vez. Acá también es gratis.';
  static const tutorialTerminar = '¡Muy bien! Terminá de pintar el Árbol.';
  static const tutorialListo = '¡Ya sabés pintar! Ahora empieza la historia.';
  static const tutorialRepaso = '¡Muy bien! Ya te acordás de todo.';
  static const tutorialSeguir = '¡A la historia!';
  static const tutorialVolverAHacer = 'Volver a hacer';
  static const tutorialHacer = 'Hacer el tutorial';
  static const tutorialDetalle = 'Aprendé a pintar con un Árbol Mágico sencillito.';
  static String tutorialPremio(int n) => 'La primera vez que lo terminás, ganás $n plumas.';

  // Al completar un nivel
  static const volvioElColor = '¡Volvió el color!';

  static const nivelFinal = 'Nivel final secreto';
  static const finalDetalle =
      'Mututu quiere llevarse todos los colores del mapa. Pintá más rápido que su garra.';
  static String finalPremio(int n) => 'La primera vez que lo terminás, ganás $n plumas.';
  static const finalJugar = 'Jugar';
  static const finalSeguirJugando = 'Seguir';
  static const finalOtraVez = 'Volver a jugar';
  static const finalBarrido = '¡Mututu se lleva todos los colores! (Tocá para saltear)';
  static const finalConsigna =
      '¡Ahora vos! Devolvele el color a todo el mapa. La garra te va a ir apagando partes.';
  static const finalListo = '¡Lo lograste! Todo el mapa tiene color y la garra se quedó quieta.';
  static const gracias = '¡Gracias, {nombre}!';
  static const agradecimiento =
      'Devolviste los colores a toda Gramonia, '
      '{sos nuestro héroe|sos nuestra heroína|nunca lo vamos a olvidar}.';
  static const agradecimientoDeTodos =
      '¡Todos en Gramonia, las Hadas, Dragones, Caperucitas, las Hormiguitas Juana o '
      'Lautaro, los Animales y las SirenHadas, Gobi, Sofía, todos toditos te '
      'agradecemos que nos hayas ayudado a devolver el color a toda Gramonia!';
  static const ideaOriginal = 'Idea original';
  static const ideaOriginalDe = 'Iván y Regina Knopoff';
  static const irAlFinal = '¡Al nivel secreto!';
  static const garra = 'La garra de Mututu';

  static const creditos = 'Créditos';
  static const creditosTitulo = 'Gramonia a Color';
  static const creditosIntro =
      'Estas son las personas (y las ayudas mágicas) que hicieron Gramonia a Color.';

  static const realizadores = <(String, String)>[
    ('Guion y desarrollo', 'Iván y Regina Knopoff'),
    ('Imágenes y Música', 'Gemini'),
    ('Ícono de la manito', 'Magnific'),
    ('Colaboración Código', 'Claude'),
  ];
  static const creditosCuentosAntes = 'Los cuentos se leen en';
  static const creditosCuentosEnlace = 'cuentosdegramonia.substack.com';
  static const creditosSinNavegador = 'No pudimos abrir el navegador.';
  // Política de privacidad: la misma que en pagina/privacidad/ (lo verifica test/privacidad_test.dart).
  static const privacidad = 'Privacidad';
  static const privacidadTitulo = 'Política de privacidad';
  static const privacidadUrl = 'https://ivanknop.github.io/gramonia-color/privacidad/';
  static const privacidadFechaIso = '2026-12-07';
  static const privacidadActualizada = 'Última actualización: 7 de diciembre de 2026';
  static const privacidadEmail = 'ivan.knopoff@gmail.com';
  static const privacidadWeb = 'También está en la web:';
  static const privacidadIntro =
      'En Gramonia a Color le devolvés los colores a los cuadros que se llevó Mututu. '
      'Los colores vuelven, pero tus datos no viajan: todo queda en el celular.';
  static const privacidadSecciones = <(String, List<String>)>[
    (
      'Quiénes hacen el juego',
      [
        'Gramonia a Color es un juego gratis de Iván y Reshu, basado en los Cuentos de Gramonia. '
            'No tiene fines comerciales.',
      ],
    ),
    (
      'Qué datos usa el juego y dónde quedan',
      [
        'Para funcionar, el juego guarda en el celular tu avance: qué partes pintaste y cuándo, '
            'las plumas, lupas y bombas, y si la música está silenciada.',
        'También guarda un nombre o apodo, si lo escribís, y cómo querés que te hable el juego '
            '(chico, chica o prefiero no decir). Solo se usan en los textos del juego. '
            'No hace falta poner un nombre real.',
        'Todo eso queda en el celular. No se manda a ningún lado: '
            'el juego no tiene permiso para usar internet.',
        'Si guardás un cuadro, la imagen va a la galería del celular. Desde ahí la manejás vos '
            '(y las apps que uses para fotos o copias de seguridad). El juego no la manda a '
            'ningún lado.',
      ],
    ),
    (
      'Lo que no hacemos',
      [
        'No hay cuentas ni registro. No hay publicidad. No hay estadísticas de uso, seguimiento '
            'ni reportes de errores. No hay chat. No hay compras con dinero: las plumas se ganan '
            'jugando.',
        'No vendemos ni compartimos datos con nadie, porque no recibimos ninguno.',
      ],
    ),
    (
      'Para chicas y chicos',
      [
        'El juego está pensado para chicas y chicos de primaria. No le pide información personal '
            'a nadie: el nombre es opcional y no sale del celular.',
        'No usa servicios de terceros que junten datos. Por eso cumple con la Política para '
            'Familias de Google Play y con COPPA, la ley de Estados Unidos que cuida la '
            'privacidad de menores de 13 años.',
      ],
    ),
    (
      'Permisos',
      [
        'El juego no pide ningún permiso: ni internet, ni cámara, ni micrófono, ni ubicación, '
            'ni contactos, ni fotos o archivos. Para guardar un cuadro en la galería tampoco hace '
            'falta permiso.',
        'Android le agrega uno interno (DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION). Solo protege '
            'mensajes dentro del mismo juego y no da acceso a nada del celular.',
      ],
    ),
    (
      'Enlaces',
      [
        'El juego tiene dos enlaces: uno al blog de los Cuentos de Gramonia '
            '(cuentosdegramonia.substack.com), en los créditos, y otro a esta política en la web. '
            'Si los tocás, se abren en el navegador del celular, fuera del juego. El blog tiene su '
            'propia política de privacidad.',
      ],
    ),
    (
      'Copia de seguridad de Android',
      [
        'Si el celular tiene activada la copia de seguridad de Google, Android puede guardar el '
            'avance del juego en esa cuenta de Google, cifrado. Así no se pierde al cambiar de '
            'celular.',
        'Eso lo hace Android con la cuenta de tu familia: nosotros no recibimos ni vemos esos '
            'datos. Se puede desactivar en los ajustes de Android, en la sección de copia de '
            'seguridad.',
      ],
    ),
    (
      'Cómo borrar los datos',
      [
        'Desinstalá el juego, o andá a Ajustes › Aplicaciones › Gramonia a Color › '
            'Almacenamiento › Borrar datos. Se borra todo el avance.',
        'Si hay copia de seguridad, se puede borrar desde la cuenta de Google, en la sección de '
            'copias de seguridad.',
      ],
    ),
    (
      'Cambios a esta política',
      [
        'Si el juego cambia lo que hace con los datos, actualizamos esta política en el juego y '
            'en la web, y cambiamos la fecha.',
      ],
    ),
    ('Contacto', ['¿Dudas? Escribinos a $privacidadEmail.']),
  ];

  static const gobi = 'Gobi';
  static const creditosGobi = '¡Gracias por devolverle los colores a Gramonia!';

  // Al terminar una obra de la historia (uno al azar)
  // {lugar}: el lugar con artículo ("el Árbol Mágico"); {Lugar}: igual, con
  // mayúscula; {n}: obras que le faltan. "a el" queda "al".
  static const mensajesObra = (
    faltan: [
      '¡Falta menos! Ya casi le devolvemos el color a {lugar}.',
      'Un cuadro menos. Quedan {n} para que {lugar} vuelva a brillar.',
      '¡Muy bien! Cada cuadro le devuelve un poquito de color a {lugar}.',
      'Mututu se va a quedar con las ganas: a {lugar} le faltan solo {n} cuadros.',
      'Gobi mueve la cola: ¡quedan {n} cuadros de {lugar}!',
    ],
    faltaUna: [
      '¡Falta uno solo! Ya casi le devolvemos todo el color a {lugar}.',
      '¡Queda el último cuadro de {lugar}! Gobi ya prepara el festejo.',
    ],
    completo: [
      '¡Listo! Le devolviste todos los colores a {lugar}.',
      '¡{Lugar} brilla otra vez, con todos sus colores!',
      '¡Lo lograste! Cada rincón de {lugar} tiene su color.',
    ],
  );
  static String destapaste(String lugarConArticulo) =>
      'Destapaste una parte de $lugarConArticulo.'.replaceAll('de el ', 'del ');

  static const festejo = '¡Terminaste!';

  static const timelapse = 'Así lo pintaste';
  static const saltear = 'Saltear';
  static const repetir = 'Repetir';
  static const verComoLoPinte = 'Ver cómo lo pinté';

  // Si se traba pintando (lib/engine/pista.dart)
  static const pistaLupa = '¿No encontrás una parte? Probá la lupa.';
  static const pistaSinLupas = '¿No encontrás una parte? En la Tienda hay lupas.';

  // Guardar en el celular (lib/ui/galeria.dart)
  static const guardarEnCelular = 'Guardar en el celular';
  static const guardadoEnGaleria = '¡Listo! Está en la galería, en Gramonia a Color.';
  static const guardadoElegido = '¡Listo! Quedó guardado.';
  static const ponerDeFondo = 'Ponerlo de fondo';
  static const usarComo = 'Usar como';
  static const noSeGuardo = 'No se pudo guardar. Probá de nuevo.';

  // Dificultades
  static String plumasDificultad(int n) => '+$n';
  static String detalleDificultad(int colores, int regiones) =>
      '$colores colores · unas $regiones partes para pintar';

  static const modoLibre = 'Modo libre';
  static const libreIntro =
      'Acá no hay historia ni mapa: elegí un dibujo y pintalo como quieras, '
      'tan fácil o tan difícil como te guste. Los que colorees en la historia '
      'también aparecen acá.';
  static const libreElegir = '¿Qué tan difícil lo querés?';
  static const libreTerminado = '¡Obra terminada! Quedó hermosa.';
  static const libreOtro = 'Elegir otro dibujo';
  static const libreVacio =
      'Todavía no hay dibujos para el modo libre. Coloreá dibujos en la historia y aparecen acá.';
  static const libreCuadros = 'Cuadros';
  static const libreSinObras = 'Elegí un cuadro y pintalo como quieras.';
  static const irALosCuadros = 'Ir a los cuadros';
  static String etiquetaLibre(String dificultad) => 'Modo libre · $dificultad';

  static const rehacer = 'Rehacer';
  static const rehacerElegir = '¿En qué dificultad la volvés a pintar?';
  static const rehacerAviso =
      'Se borra lo pintado y empezás de nuevo. Lo que destapaste en Gramonia queda destapado.';
  static String etiquetaRehecha(String dificultad) => 'Rehecha · $dificultad';

  static const tienda = 'Tienda';
  static const tiendaLobo = 'El Lobo de la tienda';
  static const tiendaFrase = 'No explico mucho. Vendo.';
  static const tiendaPlumas = 'Tus plumas';
  static const lupa = 'Lupa';
  static const bomba = 'Bomba de color';
  static const lupaDetalle = 'Te lleva a una parte que falta pintar.';
  static const bombaDetalle = 'Pinta un montón de partes de una vez.';
  static String tenes(int n) => 'Tenés $n';
  static String compraste(String que, int n) => '¡Listo! Compraste una $que. Ahora tenés $n.';
  static String confirmarCompra(String que, int precio) => '¿Comprás una $que por $precio plumas?';
  static const compraSi = '¡Sí, comprar!';
  static const compraNo = 'Mejor no';
  static const tiendaFraseTutorial = 'Tomá. Regalo. Comprá una lupa.';
  static String tutorialTienda(int plumas) =>
      'El Lobo te regaló $plumas plumas. Comprá una lupa: te muestra dónde '
      'faltan partes de un color.';
  static const irALaTienda = '¡A la tienda!';
  static const tutorialTiendaPrimero = 'Primero comprá la lupa (o tocá Saltar).';
  static const faltanPlumas = 'Te faltan plumas. Terminá cuadros para juntar más.';
  static const sinLupas = 'No te quedan lupas. Conseguí más en la Tienda.';
  static const sinBombas = 'No te quedan bombas. Conseguí más en la Tienda.';
  static const lupaArmada = 'Tocá un color y la lupa te muestra una parte que falta.';
  static const lupaColorCompleto = 'Ese color ya está completo. Tocá otro.';
  static const bombaArmada = 'Tocá el dibujo donde quieras tirar la bomba de color.';
  static String subisteDeNivel(int n) => '¡Llegaste al nivel $n!';

  // Portada
  static const tituloGramonia = 'Gramonia...';
  static const tituloColor = 'a Color';

  /// Versión de la app (la misma que `version` en pubspec.yaml; lo verifica un test).
  static const version = 'v1.3.0';
  static const modoHistoria = 'Modo historia';
  static const empezar = '¡Empezar!';
  static const portada = 'Portada';
  static const galeria = 'Galería';
  static const misObras = 'Mis obras';
  static const mapa = 'Mapa de Gramonia';
  static const mapaCorto = 'Mapa';
  static const laHistoria = 'La historia';

  // Comunes
  static const saltar = 'Saltar';
  static const siguiente = 'Siguiente';
  static const seguir = 'Seguir';
  static const listo = 'Listo';
  static const vamos = '¡Vamos!';
  static const encuadrar = 'Encuadrar';
  static const proximamente = 'Próximamente';
  static String colorDePaleta(int numero, String nombre, {required bool completo}) =>
      'Color $numero, $nombre${completo ? ', completo' : ''}';

  // Historia
  static const introduccion = 'Introducción';
  static String capituloCerrado(int nivel) =>
      nivel == 0 ? 'Se cuenta al terminar el tutorial' : 'Se cuenta al completar el nivel $nivel';
  static String capitulo(String titulo, String? lugar) => [titulo, ?lugar].join(' · ');

  // Mapa
  static const lugarBloqueado = 'Bloqueado: primero recuperá el lugar anterior';
  static String partesRecuperadas(int hechas, int total, {required int proximamente}) =>
      '$hechas de $total partes recuperadas'
      '${proximamente > 0 ? ' ($proximamente próximamente)' : ''}';

  // Mis obras
  static String enProgreso(int n) => 'En progreso ($n)';
  static String terminadas(int n) => 'Terminadas ($n)';
  static String terminadaEl(String fecha) => 'Terminada el $fecha';
  static String ultimaPincelada(String fecha) => 'Última pincelada: $fecha';
  static const obraConColor = '¡Con color!';
  static const sinObras = 'Todavía no hay obras';
  static const sinObrasDetalle = 'Elegí un cuadro en la Galería y empezá a devolverle sus colores.';
  static const sinObrasPortada = 'Empezá en el modo historia o en el libre.';
  static const irALaGaleria = 'Ir a la Galería';

  // Pintar
  static String conColor(int porcentaje) => '$porcentaje% con color';
  static String plumasGanadas(int n) => ' +$n plumas del Rocanón';
  static const verElMapa = 'Ver el mapa';
  static const cuadroNoEncontrado = 'No encontramos ese cuadro.';
  static const cambiarMusica = 'Cambiar música';
  static const silenciar = 'Silenciar';
  static const activarSonido = 'Activar sonido';
  static String sonando(String tema) => 'Sonando: $tema';
  static String plumasDelDia(int n) => 'Gobi te trae $n plumas del Rocanón. ¡Buen día!';
}
