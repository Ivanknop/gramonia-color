/// Sugerir la lupa cuando alguien se traba pintando.
library;

/// Tiempo sin pintar una región (mirar, hacer zoom o panear también cuenta) para sugerirla.
const esperaParaPista = Duration(seconds: 20);

/// Toques seguidos en un lugar equivocado para sugerirla.
const erroresParaPista = 3;

enum EstadoPista { esperando, sugerida, descartada }

/// Lo que lleva trabado: se reinicia al pintar bien (o al usar la lupa o la bomba). Una vez
/// sugerida, no se vuelve a sugerir hasta que pinte algo y se vuelva a trabar.
class Pista {
  const Pista({this.quieto = Duration.zero, this.errores = 0, this.estado = EstadoPista.esperando});

  final Duration quieto;
  final int errores;
  final EstadoPista estado;

  bool get sugerida => estado == EstadoPista.sugerida;

  /// Pasó [tiempo] sin pintar.
  Pista pasar(Duration tiempo, {required bool quedanPendientes}) => estado == EstadoPista.esperando
      ? Pista(quieto: quieto + tiempo, errores: errores)._revisar(quedanPendientes)
      : this;

  /// Tocó en un lugar equivocado.
  Pista fallar({required bool quedanPendientes}) => estado == EstadoPista.esperando
      ? Pista(quieto: quieto, errores: errores + 1)._revisar(quedanPendientes)
      : this;

  /// Pintó bien, o usó la lupa o la bomba: empieza de cero.
  Pista avanzar() => const Pista();

  /// Tocó la lupa: la sugerencia se apaga y no vuelve hasta que pinte algo.
  Pista descartar() =>
      sugerida ? Pista(quieto: quieto, errores: errores, estado: EstadoPista.descartada) : this;

  Pista _revisar(bool quedanPendientes) =>
      quedanPendientes && (quieto >= esperaParaPista || errores >= erroresParaPista)
      ? Pista(quieto: quieto, errores: errores, estado: EstadoPista.sugerida)
      : this;
}

/// Cuándo el reloj corre y la sugerencia se puede ver: nunca en el tutorial (ahí guía la
/// manito), ni mientras la garra barre el mapa, con la obra terminada, durante el festejo o el
/// timelapse, con la lupa o la bomba encendidas, o con el juego en segundo plano.
bool pistaPermitida({
  required bool tutorial,
  required bool barriendo,
  required bool terminado,
  required bool festejando,
  required bool timelapse,
  required bool herramientaEncendida,
  required bool enPrimerPlano,
}) =>
    !tutorial &&
    !barriendo &&
    !terminado &&
    !festejando &&
    !timelapse &&
    !herramientaEncendida &&
    enPrimerPlano;
