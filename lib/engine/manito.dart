/// Tutorial de pintar: si quien juega tarda en hacer el paso, una manito señala dónde tocar.
library;

import 'cuadro.dart';
import 'geometria.dart';
import 'pintura.dart';
import 'tutorial.dart';

/// Tiempo sin avanzar en un paso para que aparezca la manito.
const esperaManito = Duration(seconds: 6);

/// Cada cuánto repite el gesto (deslizarse y tocar).
const ritmoManito = Duration(seconds: 2);

bool manitoVisible(Duration sinAvanzar) => sinAvanzar >= esperaManito;

enum DestinoManito {
  /// Un color de la paleta con partes pendientes.
  color,

  /// Una región pendiente, en el lienzo.
  region,
  lupa,
  bomba,

  /// Con la bomba encendida: la zona del lienzo con más regiones pendientes al alcance.
  zonaBomba,
}

DestinoManito destinoManito(
  PasoTutorial paso, {
  bool lupaEncendida = false,
  bool bombaEncendida = false,
}) => switch (paso) {
  PasoTutorial.elegirColor => DestinoManito.color,
  PasoTutorial.completarColor || PasoTutorial.terminar => DestinoManito.region,
  PasoTutorial.lupa => lupaEncendida ? DestinoManito.color : DestinoManito.lupa,
  PasoTutorial.bomba => bombaEncendida ? DestinoManito.zonaBomba : DestinoManito.bomba,
};

/// El primer color de la paleta que todavía tiene partes sin pintar.
int? colorParaManito(Cuadro cuadro, Set<String> pintadas) => cuadro.paleta
    .map((c) => c.numero)
    .where((n) => faltantesDeColor(cuadro, pintadas, n) > 0)
    .firstOrNull;

/// Una región pendiente del color [numero] (o, si no le quedan, cualquiera) cuyo número se ve.
/// Null si ninguna se ve: entonces la manito señala "Encuadrar".
Region? regionParaManito(
  Cuadro cuadro,
  Set<String> pintadas,
  int? numero,
  bool Function(Punto) seVe,
) {
  final pendientes = [
    for (final r in cuadro.regiones)
      if (!pintadas.contains(r.id) && seVe(r.etiqueta)) r,
  ];
  return pendientes.where((r) => r.numero == numero).firstOrNull ?? pendientes.firstOrNull;
}

/// Dónde tirar la bomba: el número visible de una región pendiente que deja más regiones
/// pendientes a su [radio]. Null si ninguna se ve.
Punto? zonaBombaParaManito(
  Cuadro cuadro,
  Set<String> pintadas,
  double radio,
  bool Function(Punto) seVe,
) {
  Punto? mejor;
  var alcance = 0;
  for (final r in cuadro.regiones) {
    if (pintadas.contains(r.id) || !seVe(r.etiqueta)) continue;
    final n = regionesDeBomba(cuadro, pintadas, r.etiqueta, radio).length;
    if (n > alcance) {
      alcance = n;
      mejor = r.etiqueta;
    }
  }
  return mejor;
}
