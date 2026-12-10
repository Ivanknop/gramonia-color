import 'dart:math' as math;

import 'geometria.dart';

/// Tamaño de fuente (unidades del viewBox) del número de una región:
/// proporcional al espacio libre para que entre, entre 1.2 y 18.
/// Los números chicos se leen con zoom (ver [escalaMaxima]).
double tamanoNumero(double radioEtiqueta) => (radioEtiqueta * 1.1).clamp(1.2, 18.0);

/// Zoom máximo, entre 4x y 16x: el número más chico se lee ([tamanoLegible]) y la región
/// más chica se toca con el dedo ([radioTocable]).
double escalaMaxima(
  Iterable<double> radios,
  double factor, {
  double tamanoLegible = 14,
  double radioTocable = 10,
}) {
  if (radios.isEmpty || factor <= 0) return 4;
  final menorRadio = radios.reduce(math.min);
  final porNumero = tamanoLegible / (tamanoNumero(menorRadio) * factor);
  final porRadio = menorRadio > 0 ? radioTocable / (menorRadio * factor) : 0.0;
  return math.max(4.0, math.max(porNumero, porRadio)).clamp(4.0, 16.0);
}

/// Espacio (en puntos) que queda alrededor del dibujo entero, para que se vea su borde.
const margenDibujo = 8.0;

/// Puntos por unidad del viewBox para que un dibujo de [ancho]x[alto] entre entero en un área
/// de [anchoArea]x[altoArea], con [margen] alrededor (contain, no cover).
double factorEntero(
  double anchoArea,
  double altoArea,
  double ancho,
  double alto, {
  double margen = margenDibujo,
}) => math.max(0, math.min((anchoArea - 2 * margen) / ancho, (altoArea - 2 * margen) / alto));

/// Zoom y corrimiento del visor ([escala], [x], [y]) para ver el dibujo entero, y cuánto tiene
/// que dejar moverse el visor más allá del área en cada lado para no despegarse de ahí.
typedef Encuadre = ({
  double escala,
  double x,
  double y,
  double holguraIzquierda,
  double holguraArriba,
  double holguraDerecha,
  double holguraAbajo,
});

/// Encuadre de un dibujo de [ancho]x[alto] puntos, centrado en un área de
/// [anchoArea]x[altoArea] (a escala 1 entra con [margen] alrededor; ver [factorEntero]): queda
/// entero y centrado en lo que deja libre lo que tapa arriba ([tapadoArriba], un cartel).
Encuadre encuadreEntero(
  double anchoArea,
  double altoArea,
  double ancho,
  double alto, {
  double tapadoArriba = 0,
  double margen = margenDibujo,
}) {
  final libre = math.max(0.0, altoArea - tapadoArriba);
  final escala = math
      .min((anchoArea - 2 * margen) / ancho, (libre - 2 * margen) / alto)
      .clamp(1e-3, 1.0);
  final x = anchoArea / 2 * (1 - escala);
  final y = tapadoArriba + libre / 2 - altoArea / 2 * escala;
  // Lo que se ve, en coordenadas del área sin zoom.
  final izquierda = -x / escala, arriba = -y / escala;
  final derecha = (anchoArea - x) / escala, abajo = (altoArea - y) / escala;
  return (
    escala: escala,
    x: x,
    y: y,
    holguraIzquierda: math.max(0, -izquierda),
    holguraArriba: math.max(0, -arriba),
    holguraDerecha: math.max(0, derecha - anchoArea),
    holguraAbajo: math.max(0, abajo - altoArea),
  );
}

/// Radio que tiene que alcanzar un círculo que crece desde [origen] para
/// cubrir toda la caja de una región (distancia a la esquina más lejana).
double radioParaCubrir(Caja caja, Punto origen) => [
  Punto(caja.minX, caja.minY),
  Punto(caja.maxX, caja.minY),
  Punto(caja.minX, caja.maxY),
  Punto(caja.maxX, caja.maxY),
].map(origen.distanciaA).reduce(math.max);

/// con salida suave (ease-out): arranca rápido y frena al llenar.
double avanceAnimacion(Duration ahora, Duration inicio, Duration duracion) {
  if (ahora <= inicio) return 0;
  final t = ((ahora - inicio).inMicroseconds / duracion.inMicroseconds).clamp(0.0, 1.0);
  return 1 - (1 - t) * (1 - t) * (1 - t);
}
