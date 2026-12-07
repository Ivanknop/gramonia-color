import 'package:colores_de_gramonia/engine/guardar.dart';
import 'package:colores_de_gramonia/engine/mututu.dart';
import 'package:colores_de_gramonia/engine/tutorial.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('se guarda cualquier obra terminada menos el tutorial', () {
    expect(sePuedeGuardar('nido-de-rocanon', terminada: true), isTrue);
    expect(sePuedeGuardar('nido-de-rocanon--facil', terminada: true), isTrue);
    expect(sePuedeGuardar(idFinal, terminada: true), isTrue);
    expect(sePuedeGuardar('nido-de-rocanon', terminada: false), isFalse);
    expect(sePuedeGuardar(idTutorial, terminada: true), isFalse);
  });

  test('el nombre del archivo es legible y no tiene caracteres raros', () {
    expect(nombreDeArchivo('nido-de-rocanon'), 'gramonia-nido-de-rocanon.png');
    expect(nombreDeArchivo('nido-de-rocanon--facil'), 'gramonia-nido-de-rocanon--facil.png');
    expect(nombreDeArchivo('Árbol/Mágico '), 'gramonia-rbol-m-gico.png');
    expect(nombreDeArchivo('///'), 'gramonia-cuadro.png');
  });

  test('la imagen tiene el tamaño de la ilustración o, sin ella, conserva la proporción', () {
    expect(tamanoDeImagen(300, 540, ilustracion: (800, 1440)), (800, 1440));
    final (ancho, alto) = tamanoDeImagen(300, 150);
    expect(ancho, ladoMayorSinIlustracion);
    expect(alto, ladoMayorSinIlustracion ~/ 2);
  });
}
