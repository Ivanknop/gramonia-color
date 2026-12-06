import '../engine/dificultad.dart';
import '../engine/mututu.dart';
import '../engine/tutorial.dart';
import 'progreso.dart';

typedef Obra = ({String cuadroId, ProgresoCuadro progreso});

/// Obras en progreso y terminadas, las más recientes primero. Sin los cuadros sin pintar
/// (salvo rehechos), los que ya no existen, el tutorial ni el final.
({List<Obra> enProgreso, List<Obra> terminadas}) clasificarObras(
  Map<String, ProgresoCuadro> cuadros,
  Set<String> idsExistentes,
) {
  final enProgreso = <Obra>[];
  final terminadas = <Obra>[];
  for (final e in cuadros.entries) {
    if (e.key == idTutorial || e.key == idFinal) continue;
    if (!idsExistentes.contains(cuadroBase(e.key))) continue;
    final obra = (cuadroId: e.key, progreso: e.value);
    if (e.value.terminado) {
      terminadas.add(obra);
    } else if (e.value.pintadas.isNotEmpty || e.value.dificultad != null) {
      // Las rehechas aparecen aunque todavía estén en blanco.
      enProgreso.add(obra);
    }
  }
  enProgreso.sort(
    (a, b) => (b.progreso.actualizadoEn ?? 0).compareTo(a.progreso.actualizadoEn ?? 0),
  );
  terminadas.sort((a, b) => (b.progreso.completadoEn ?? 0).compareTo(a.progreso.completadoEn ?? 0));
  return (enProgreso: enProgreso, terminadas: terminadas);
}
