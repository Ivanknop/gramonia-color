/// Guardar en el celular una obra terminada (para usarla, por ejemplo, de fondo de pantalla).
library;

import 'dificultad.dart';
import 'tutorial.dart';

/// Carpeta dentro de Pictures/ (Android 10 o más).
const carpetaGaleria = 'Gramonia a Color';

/// Lado mayor de la imagen de un cuadro sin ilustración.
const ladoMayorSinIlustracion = 1440;

/// Toda obra terminada se puede guardar, menos el tutorial.
bool sePuedeGuardar(String clave, {required bool terminada}) =>
    terminada && cuadroBase(clave) != idTutorial;

/// `gramonia-<clave>.png`, solo con minúsculas, números y guiones.
String nombreDeArchivo(String clave) {
  final limpio = clave
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9-]+'), '-')
      .replaceAll(RegExp('^-+|-+\$'), '');
  return 'gramonia-${limpio.isEmpty ? 'cuadro' : limpio}.png';
}

/// Tamaño en píxeles de la imagen guardada: el de la ilustración si la hay; si no, el del cuadro
/// con su lado mayor en [ladoMayorSinIlustracion].
(int, int) tamanoDeImagen(double ancho, double alto, {(int, int)? ilustracion}) {
  if (ilustracion != null) return ilustracion;
  final escala = ladoMayorSinIlustracion / (ancho > alto ? ancho : alto);
  return ((ancho * escala).round(), (alto * escala).round());
}
