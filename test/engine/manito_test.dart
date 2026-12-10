import 'package:colores_de_gramonia/engine/motor.dart';
import 'package:flutter_test/flutter_test.dart';

// Una región sola a la izquierda (color 1) y tres juntas a la derecha (color 2).
const meta = MetaCuadro(
  id: 'prueba',
  titulo: 'Prueba',
  paleta: [
    ColorPaleta(numero: 1, nombre: 'Uno', hex: '#FF0000'),
    ColorPaleta(numero: 2, nombre: 'Dos', hex: '#00FF00'),
  ],
);
const svg = '''<svg viewBox="0 0 100 100">
  <path id="sola" data-numero="1" d="M0 0 H20 V20 H0 Z" />
  <path id="a" data-numero="2" d="M60 60 H70 V70 H60 Z" />
  <path id="b" data-numero="2" d="M72 60 H82 V70 H72 Z" />
  <path id="c" data-numero="2" d="M84 60 H94 V70 H84 Z" />
</svg>''';

bool todo(Punto _) => true;

void main() {
  final cuadro = construirCuadro(meta, svg);

  final destinos = <(PasoTutorial, bool, bool, DestinoManito)>[
    (PasoTutorial.elegirColor, false, false, DestinoManito.color),
    (PasoTutorial.completarColor, false, false, DestinoManito.region),
    (PasoTutorial.lupa, false, false, DestinoManito.lupa),
    (PasoTutorial.lupa, true, false, DestinoManito.color),
    (PasoTutorial.bomba, false, false, DestinoManito.bomba),
    (PasoTutorial.bomba, false, true, DestinoManito.zonaBomba),
    (PasoTutorial.terminar, false, false, DestinoManito.region),
  ];
  for (final (paso, lupa, bomba, destino) in destinos) {
    test('manito: en ${paso.name}${lupa ? ' con la lupa encendida' : ''}'
        '${bomba ? ' con la bomba encendida' : ''} señala ${destino.name}', () {
      expect(destinoManito(paso, lupaEncendida: lupa, bombaEncendida: bomba), destino);
    });
  }

  test('aparece recién después de la espera', () {
    expect(manitoVisible(Duration.zero), isFalse);
    expect(manitoVisible(esperaManito - const Duration(milliseconds: 1)), isFalse);
    expect(manitoVisible(esperaManito), isTrue);
    expect(ritmoManito, lessThan(esperaManito));
  });

  test('el color es el primero que todavía tiene partes', () {
    expect(colorParaManito(cuadro, {}), 1);
    expect(colorParaManito(cuadro, {'sola'}), 2);
    expect(colorParaManito(cuadro, {'sola', 'a', 'b', 'c'}), isNull);
  });

  test('la región es una pendiente del color elegido que se ve; si no, otra; si no, ninguna', () {
    expect(regionParaManito(cuadro, {}, 2, todo)?.numero, 2);
    expect(regionParaManito(cuadro, {'a'}, 2, todo)?.id, 'b');
    expect(regionParaManito(cuadro, {'a', 'b', 'c'}, 2, todo)?.id, 'sola');
    expect(regionParaManito(cuadro, {}, 2, (p) => p.x < 50)?.id, 'sola');
    expect(regionParaManito(cuadro, {}, 1, (_) => false), isNull);
  });

  test('la bomba va donde alcanza más regiones pendientes, entre las que se ven', () {
    final enElMedio = cuadro.regiones.firstWhere((r) => r.id == 'b').etiqueta;
    expect(zonaBombaParaManito(cuadro, {}, 14, todo), enElMedio);
    expect(
      zonaBombaParaManito(cuadro, {}, 14, (p) => p.x < 50),
      cuadro.regiones.firstWhere((r) => r.id == 'sola').etiqueta,
    );
    expect(zonaBombaParaManito(cuadro, {}, 14, (_) => false), isNull);
  });
}
