import 'package:colores_de_gramonia/engine/motor.dart';
import 'package:flutter_test/flutter_test.dart';

const _segundo = Duration(seconds: 1);

/// Aplica una seguidilla de cosas que pasan: 't' = un segundo sin pintar, 'x' = toque
/// equivocado, 'p' = pintó bien (o usó la lupa o la bomba), 'l' = tocó la lupa.
Pista jugar(String pasos, {bool quedanPendientes = true}) {
  var pista = const Pista();
  for (final paso in pasos.split('')) {
    pista = switch (paso) {
      't' => pista.pasar(_segundo, quedanPendientes: quedanPendientes),
      'x' => pista.fallar(quedanPendientes: quedanPendientes),
      'p' => pista.avanzar(),
      'l' => pista.descartar(),
      _ => throw ArgumentError(paso),
    };
  }
  return pista;
}

void main() {
  final segundos = esperaParaPista.inSeconds;
  final errores = erroresParaPista;
  String t(int n) => 't' * n;
  String x(int n) => 'x' * n;

  final casos = <(String, String, EstadoPista)>[
    ('recién empieza', '', EstadoPista.esperando),
    ('casi el tiempo', t(segundos - 1), EstadoPista.esperando),
    ('el tiempo justo', t(segundos), EstadoPista.sugerida),
    ('errores de menos', x(errores - 1), EstadoPista.esperando),
    ('errores seguidos', x(errores), EstadoPista.sugerida),
    (
      'tiempo y errores no se mezclan con pintar',
      '${t(segundos - 1)}p${t(segundos - 1)}',
      EstadoPista.esperando,
    ),
    (
      'pintar corta la seguidilla de errores',
      '${x(errores - 1)}p${x(errores - 1)}',
      EstadoPista.esperando,
    ),
    ('pintar apaga la sugerencia', '${t(segundos)}p', EstadoPista.esperando),
    ('tocar la lupa la descarta', '${t(segundos)}l', EstadoPista.descartada),
    (
      'descartada, no vuelve aunque pase el tiempo',
      '${t(segundos)}l${t(segundos * 2)}${x(errores)}',
      EstadoPista.descartada,
    ),
    (
      'vuelve si pinta y se vuelve a trabar',
      '${t(segundos)}lp${t(segundos)}',
      EstadoPista.sugerida,
    ),
    ('ya sugerida, sigue igual', t(segundos * 3), EstadoPista.sugerida),
    ('tocar la lupa sin sugerencia no cambia nada', 'l${t(segundos)}', EstadoPista.sugerida),
  ];
  for (final (nombre, pasos, esperado) in casos) {
    test('pista: $nombre', () => expect(jugar(pasos).estado, esperado));
  }

  test('sin regiones pendientes no se sugiere nada', () {
    expect(jugar(t(segundos * 2), quedanPendientes: false).sugerida, isFalse);
    expect(jugar(x(errores), quedanPendientes: false).sugerida, isFalse);
  });

  test('solo se permite jugando: ni tutorial, barrido, final, festejo, timelapse, '
      'herramienta encendida ni segundo plano', () {
    bool permitida({
      bool tutorial = false,
      bool barriendo = false,
      bool terminado = false,
      bool festejando = false,
      bool timelapse = false,
      bool herramientaEncendida = false,
      bool enPrimerPlano = true,
    }) => pistaPermitida(
      tutorial: tutorial,
      barriendo: barriendo,
      terminado: terminado,
      festejando: festejando,
      timelapse: timelapse,
      herramientaEncendida: herramientaEncendida,
      enPrimerPlano: enPrimerPlano,
    );
    expect(permitida(), isTrue);
    expect(permitida(tutorial: true), isFalse);
    expect(permitida(barriendo: true), isFalse);
    expect(permitida(terminado: true), isFalse);
    expect(permitida(festejando: true), isFalse);
    expect(permitida(timelapse: true), isFalse);
    expect(permitida(herramientaEncendida: true), isFalse);
    expect(permitida(enPrimerPlano: false), isFalse);
  });
}
