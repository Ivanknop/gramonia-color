/// Pantalla breve al completar un nivel: los lugares que recuperaron el color, con su texto y una
/// de sus obras pasando de gris a color.
library;

import 'package:material_ui/material_ui.dart';

import '../../datos/biomas.dart';
import '../../datos/textos.dart';
import '../../engine/intro.dart';
import '../comun.dart';

class PantallaZonaRecuperada extends StatelessWidget {
  const PantallaZonaRecuperada({super.key, required this.zonas});
  final List<ZonaRecuperada> zonas;

  static const _duracion = Duration(milliseconds: 2200);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Tema.morado,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          children: [
            const FittedBox(child: TituloLila(Textos.volvioElColor, tamano: 34)),
            const SizedBox(height: 16),
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: _duracion,
                curve: Curves.easeInOut,
                builder: (context, saturacion, _) => Column(
                  children: [
                    for (final z in zonas)
                      Expanded(
                        child: _Zona(zona: z, saturacion: saturacion),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('zona-seguir'),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(Textos.seguir),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Zona extends StatelessWidget {
  const _Zona({required this.zona, required this.saturacion});
  final ZonaRecuperada zona;
  final double saturacion;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ColorFiltered(
              colorFilter: ColorFilter.matrix(matrizSaturacion(saturacion)),
              child: IlustracionCuadro(zona.cuadroId, ancho: double.infinity, cacheWidth: 800),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          zona.nombre,
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: Tema.fuenteTitulos, fontSize: 22, color: Tema.dorado),
        ),
        const SizedBox(height: 4),
        Text(
          zona.texto,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, height: 1.35, color: Colors.white),
        ),
      ],
    ),
  );
}
