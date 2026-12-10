import 'dart:math' as math;

import 'package:colores_de_gramonia/engine/motor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tamanoNumero se acota entre 1.2 y 18', () {
    expect(tamanoNumero(0.5), 1.2);
    expect(tamanoNumero(10), closeTo(11, 1e-9));
    expect(tamanoNumero(100), 18);
  });

  test('escalaMaxima permite leer y tocar lo más chico, entre 4x y 16x', () {
    expect(escalaMaxima([20, 30], 1), 4); // ya se ve bien: mínimo 4x
    expect(escalaMaxima([0.8], 2), closeTo(10 / 1.6, 1e-9)); // radio 1.6 pt → 6.25x
    expect(escalaMaxima([0.5], 0.1), 16); // tope
  });

  group('encuadreEntero: el dibujo entero, centrado en lo que deja libre el cartel', () {
    // Áreas del lienzo de un 1080x2400 (20:9) y un 1080x1920 (16:9) a densidad 2.625.
    const areas = {'20:9': (411.4, 655.7), '16:9': (411.4, 472.9)};
    const dibujos = {'vertical': (168.0, 300.0), 'horizontal': (300.0, 272.0)};
    for (final MapEntry(key: pantalla, value: (anchoArea, altoArea)) in areas.entries) {
      for (final MapEntry(key: forma, value: (ancho, alto)) in dibujos.entries) {
        for (final tapado in [0.0, 60.0]) {
          test('$pantalla, $forma, cartel de $tapado', () {
            final f = factorEntero(anchoArea, altoArea, ancho, alto);
            final (w, h) = (ancho * f, alto * f);
            final e = encuadreEntero(anchoArea, altoArea, w, h, tapadoArriba: tapado);
            // Dónde queda el dibujo (centrado en el área sin zoom) con el encuadre.
            final izq = e.x + (anchoArea - w) / 2 * e.escala;
            final arriba = e.y + (altoArea - h) / 2 * e.escala;
            final der = izq + w * e.escala, abajo = arriba + h * e.escala;
            // Entero, con el margen, y sin meterse debajo del cartel.
            expect(izq, greaterThanOrEqualTo(margenDibujo - 1e-9));
            expect(der, lessThanOrEqualTo(anchoArea - margenDibujo + 1e-9));
            expect(arriba, greaterThanOrEqualTo(tapado + margenDibujo - 1e-9));
            expect(abajo, lessThanOrEqualTo(altoArea - margenDibujo + 1e-9));
            // Centrado en lo libre y tan grande como entra (contain): toca el margen en
            // algún lado, igual en 20:9 que en 16:9.
            expect((izq + der) / 2, closeTo(anchoArea / 2, 1e-9));
            expect((arriba + abajo) / 2, closeTo((tapado + altoArea) / 2, 1e-9));
            final ajustado = math.min(izq, arriba - tapado) <= margenDibujo + 1e-9;
            expect(ajustado, isTrue);
            // Sin cartel no hay zoom: es la vista sin tocar.
            if (tapado == 0) expect((e.escala, e.x, e.y), (1, 0, 0));
            // Lo que se ve entra en el área más la holgura: el visor no lo despega del encuadre.
            expect(-e.x / e.escala, greaterThanOrEqualTo(-e.holguraIzquierda - 1e-9));
            expect(-e.y / e.escala, greaterThanOrEqualTo(-e.holguraArriba - 1e-9));
            expect(
              (anchoArea - e.x) / e.escala,
              lessThanOrEqualTo(anchoArea + e.holguraDerecha + 1e-9),
            );
            expect(
              (altoArea - e.y) / e.escala,
              lessThanOrEqualTo(altoArea + e.holguraAbajo + 1e-9),
            );
          });
        }
      }
    }
  });

  test('radioParaCubrir llega a la esquina más lejana', () {
    expect(radioParaCubrir(const Caja(0, 0, 3, 4), const Punto(0, 0)), closeTo(5, 1e-9));
    expect(radioParaCubrir(const Caja(0, 0, 10, 10), const Punto(5, 5)), closeTo(7.0711, 1e-4));
  });

  test('avanceAnimacion va de 0 a 1 con salida suave', () {
    const d = Duration(milliseconds: 100);
    expect(avanceAnimacion(Duration.zero, const Duration(milliseconds: 10), d), 0);
    final mitad = avanceAnimacion(const Duration(milliseconds: 50), Duration.zero, d);
    expect(mitad, greaterThan(0.5)); // ease-out: a mitad de tiempo ya pasó la mitad
    expect(avanceAnimacion(const Duration(milliseconds: 200), Duration.zero, d), 1);
  });
}
