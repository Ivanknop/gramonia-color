import 'dart:math' as math;

import 'package:colores_de_gramonia/engine/cuadro.dart';
import 'package:colores_de_gramonia/engine/mututu.dart';
import 'package:flutter_test/flutter_test.dart';

const _tic = Duration(milliseconds: 50);

Cuadro _grilla(int lado) {
  final paths = StringBuffer();
  for (var i = 0; i < lado * lado; i++) {
    final x = (i % lado) * 10, y = (i ~/ lado) * 10;
    paths.write('<path id="r$i" data-numero="1" d="M $x $y h 10 v 10 h -10 Z"/>');
  }
  return construirCuadro(
    const MetaCuadro(
      id: 'prueba',
      titulo: '',
      paleta: [ColorPaleta(numero: 1, nombre: 'Rojo', hex: '#FF0000')],
    ),
    '<svg viewBox="0 0 ${lado * 10} ${lado * 10}">$paths</svg>',
  );
}

void main() {
  final cuadro = _grilla(6);
  final todas = [for (final r in cuadro.regiones) r.id];

  Garra garra({bool barrer = false}) => Garra(cuadro, azar: math.Random(1), barrer: barrer);

  /// Avanza hasta que apaga algo: qué apagó y cuánto tardó.
  (List<String>, Duration) hastaApagar(Garra g, Set<String> pintadas) {
    for (var t = _tic; t < const Duration(minutes: 1); t += _tic) {
      final apagadas = g.avanzar(_tic, pintadas);
      if (apagadas.isNotEmpty) return (apagadas, t);
    }
    return (const [], const Duration(minutes: 1));
  }

  test('cuanto más color tiene el cuadro, más rápida es la garra', () {
    expect(RitmoGarra.demora(0), RitmoGarra.demoraInicial);
    expect(RitmoGarra.demora(1), RitmoGarra.demoraFinal);
    expect(RitmoGarra.demora(0.5), greaterThan(RitmoGarra.demora(0.9)));
  });

  test('apaga de a una parte pintada, con la demora del ritmo entre una y otra', () {
    final g = garra();
    final pintadas = todas.take(20).toSet();
    final (primera, _) = hastaApagar(g, pintadas);
    expect(primera, hasLength(1));
    expect(pintadas, contains(primera.single));
    pintadas.removeAll(primera);
    final esperada = RitmoGarra.demora(pintadas.length / todas.length);
    final (segunda, tardo) = hastaApagar(g, pintadas);
    expect(pintadas, contains(segunda.single));
    expect((tardo - esperada).inMilliseconds.abs(), lessThan(4 * _tic.inMilliseconds));
  });

  test('araña donde apaga y después sigue', () {
    final g = garra();
    final pintadas = todas.take(20).toSet();
    final (apagadas, _) = hastaApagar(g, pintadas);
    final region = cuadro.regiones.firstWhere((r) => r.id == apagadas.single);
    expect(g.posicion.distanciaA(region.etiqueta), closeTo(0, 1e-6));
    g.avanzar(_tic, pintadas);
    expect(g.zarpazo, greaterThan(0));
    g.avanzar(RitmoGarra.zarpazo, pintadas);
    expect(g.zarpazo, 0);
  });

  test('las últimas pintadas están a salvo', () {
    final pintadas = todas.take(RitmoGarra.ultimasASalvo).toSet();
    expect(hastaApagar(garra(), pintadas).$1, isEmpty);
    final conUnaMas = {'r30', ...pintadas};
    expect(hastaApagar(garra(), conUnaMas).$1, ['r30']);
  });

  test('el barrido apaga todo, cada parte una vez, en su tiempo', () {
    final g = garra(barrer: true);
    final quedan = todas.toSet();
    var t = Duration.zero;
    while (g.barriendo) {
      quedan.removeAll(g.avanzar(_tic, quedan));
      t += _tic;
    }
    expect(quedan, isEmpty);
    expect((t - RitmoGarra.barrido).abs(), lessThanOrEqualTo(_tic));
  });

  test('el barrido se puede saltear', () {
    final g = garra(barrer: true);
    expect(g.terminarBarrido(todas.toSet()).toSet(), todas.toSet());
    expect(g.barriendo, isFalse);
  });

  test('pintando a ritmo normal se gana; sin pintar, la garra apaga casi todo', () {
    final g = garra();
    final pintadas = <String>{};
    var desdeLaUltima = Duration.zero, total = Duration.zero;
    const ritmoDeQuienJuega = Duration(seconds: 3);
    while (pintadas.length < todas.length && total < const Duration(minutes: 30)) {
      pintadas.removeAll(g.avanzar(_tic, pintadas));
      desdeLaUltima += _tic;
      total += _tic;
      if (desdeLaUltima >= ritmoDeQuienJuega) {
        desdeLaUltima = Duration.zero;
        pintadas.add(todas.firstWhere((id) => !pintadas.contains(id)));
      }
    }
    expect(pintadas, hasLength(todas.length));

    for (var i = 0; i < todas.length * 200; i++) {
      pintadas.removeAll(g.avanzar(_tic, pintadas));
    }
    expect(pintadas, hasLength(RitmoGarra.ultimasASalvo));
  });
}
