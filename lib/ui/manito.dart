/// Manito del tutorial: se desliza hasta donde hay que tocar, toca (se achica y sale un círculo)
/// y repite cada [ritmoManito]. No recibe toques: va con IgnorePointer.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/manito.dart';
import 'comun.dart';

class Manito extends StatefulWidget {
  const Manito({super.key, required this.destino});

  /// Dónde tocar, en coordenadas globales (se pregunta en cada cuadro: el lienzo se mueve).
  final Offset? Function() destino;

  static const tamano = 64.0;

  /// Dónde cae la punta del dedo dentro de Icons.touch_app, como fracción del ícono.
  static const punta = Offset(0.40, 0.22);

  @override
  State<Manito> createState() => _ManitoState();
}

class _ManitoState extends State<Manito> with SingleTickerProviderStateMixin {
  late final _gesto = AnimationController(vsync: this, duration: ritmoManito)..repeat();

  @override
  void dispose() {
    _gesto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _gesto,
    builder: (context, _) {
      final caja = context.findRenderObject() as RenderBox?;
      final global = widget.destino();
      if (caja == null || !caja.hasSize || global == null) return const SizedBox.expand();
      final area = caja.size;
      final destino = caja.globalToLocal(global);
      // Llega desde el lado con más lugar.
      final inicio = Offset(
        destino.dx + (destino.dx < area.width * 0.7 ? 120 : -120),
        destino.dy + (destino.dy < area.height * 0.75 ? 140 : -140),
      );
      final t = _gesto.value;
      final llegada = Curves.easeOut.transform((t / 0.4).clamp(0, 1));
      final punto = Offset.lerp(inicio, destino, llegada)!;
      final apretar = t > 0.4 && t < 0.55 ? math.sin(math.pi * (t - 0.4) / 0.15) : 0.0;
      final circulo = ((t - 0.45) / 0.4).clamp(0.0, 1.0);
      final opacidad = t < 0.12
          ? t / 0.12
          : t > 0.85
          ? (1 - t) / 0.15
          : 1.0;
      const lado = Manito.tamano;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          if (circulo > 0 && circulo < 1)
            Positioned(
              left: destino.dx - 40 * circulo,
              top: destino.dy - 40 * circulo,
              child: Opacity(
                opacity: 1 - circulo,
                child: Container(
                  width: 80 * circulo,
                  height: 80 * circulo,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Tema.dorado, width: 3),
                    boxShadow: const [BoxShadow(color: Color(0x88FFF59D), blurRadius: 12)],
                  ),
                ),
              ),
            ),
          Positioned(
            left: punto.dx - Manito.punta.dx * lado,
            top: punto.dy - Manito.punta.dy * lado,
            child: Opacity(
              opacity: opacidad.clamp(0, 1),
              child: Transform.scale(
                scale: 1 - 0.15 * apretar,
                alignment: Alignment(Manito.punta.dx * 2 - 1, Manito.punta.dy * 2 - 1),
                child: const Icon(
                  Icons.touch_app,
                  size: lado,
                  color: Colors.white,
                  shadows: [
                    Shadow(color: Color(0xAA000000), blurRadius: 6, offset: Offset(1, 2)),
                    Shadow(color: Color(0x663D2C5E), blurRadius: 14),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
