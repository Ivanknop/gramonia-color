/// La garra de Mututu sobre el lienzo: mueve al [Garra] del motor cuadro a cuadro y la dibuja
/// siempre del mismo tamaño en pantalla, sea cual sea el zoom.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/textos.dart';
import '../engine/mututu.dart';

class CapaGarra extends StatefulWidget {
  const CapaGarra({
    super.key,
    required this.garra,
    required this.pintadas,
    required this.alApagar,
    required this.factor,
    required this.vista,
  });

  final Garra garra;
  final Set<String> pintadas;
  final ValueChanged<List<String>> alApagar;

  /// Puntos por unidad del cuadro y transformación (zoom) del lienzo.
  final double factor;
  final ValueListenable<Matrix4> vista;

  @override
  State<CapaGarra> createState() => _CapaGarraState();
}

class _CapaGarraState extends State<CapaGarra> with SingleTickerProviderStateMixin {
  /// Al volver de segundo plano el reloj salta: ese rato no cuenta.
  static const _pasoMaximo = Duration(milliseconds: 100);

  late final Ticker _ticker;
  final _cambio = _Aviso();
  Duration _antes = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_alTic)..start();
  }

  void _alTic(Duration ahora) {
    final paso = ahora - _antes;
    _antes = ahora;
    final barria = widget.garra.barriendo;
    final apagadas = widget.garra.avanzar(paso > _pasoMaximo ? _pasoMaximo : paso, widget.pintadas);
    _cambio.avisar();
    final terminoDeBarrer = barria && !widget.garra.barriendo;
    if (apagadas.isNotEmpty || terminoDeBarrer) widget.alApagar(apagadas);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _cambio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Semantics(
      label: Textos.garra,
      child: RepaintBoundary(
        child: CustomPaint(
          key: const Key('garra'),
          painter: _PintorGarra(widget.garra, widget.factor, widget.vista, _cambio),
        ),
      ),
    ),
  );
}

class _Aviso extends ChangeNotifier {
  void avisar() => notifyListeners();
}

class _PintorGarra extends CustomPainter {
  _PintorGarra(this.garra, this.factor, this.vista, Listenable cambio)
    : super(repaint: Listenable.merge([cambio, vista]));

  final Garra garra;
  final double factor;
  final ValueListenable<Matrix4> vista;

  static const _lado = 64.0;

  @override
  void paint(Canvas canvas, Size size) {
    final escala = _lado / vista.value.getMaxScaleOnAxis();
    canvas.save();
    canvas.translate(garra.posicion.x * factor, garra.posicion.y * factor);
    canvas.scale(escala);
    // Rasca hacia abajo y hacia los costados.
    final z = garra.zarpazo;
    canvas.rotate(math.sin(z * math.pi * 6) * 0.18);
    canvas.translate(0, math.sin(z * math.pi * 3).abs() * 0.12);
    _dibujarGarra(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorGarra old) =>
      old.garra != garra || old.factor != factor || old.vista != vista;
}

/// Pata de ave (Mututu es una Rocanón oscura) de lado 1, con las uñas apuntando a (0, 0).
void _dibujarGarra(Canvas canvas) {
  const piel = Color(0xFF4A4458);
  const pluma = Color(0xFF231F2B);
  const una = Color(0xFFEFE6C8);
  const borde = Color(0xFFFFFFFF);

  final plumas = Path()
    ..moveTo(-0.17, -1.2)
    ..lineTo(-0.27, -0.84)
    ..lineTo(-0.14, -0.9)
    ..lineTo(-0.08, -0.74)
    ..lineTo(0, -0.88)
    ..lineTo(0.08, -0.74)
    ..lineTo(0.14, -0.9)
    ..lineTo(0.27, -0.84)
    ..lineTo(0.17, -1.2)
    ..close();
  final dedos = [
    _afinado(const Offset(0, -1), const Offset(0, -0.8), const Offset(0, -0.58), 0.18, 0.3),
    _afinado(
      const Offset(0, -0.6),
      const Offset(-0.48, -0.66),
      const Offset(-0.44, -0.3),
      0.26,
      0.17,
    ),
    _afinado(
      const Offset(0, -0.6),
      const Offset(0.48, -0.66),
      const Offset(0.44, -0.3),
      0.26,
      0.17,
    ),
    _afinado(const Offset(0, -0.6), const Offset(0.05, -0.4), const Offset(0, -0.2), 0.28, 0.18),
  ];
  final unas = [
    _afinado(
      const Offset(-0.44, -0.34),
      const Offset(-0.48, -0.1),
      const Offset(-0.2, 0.06),
      0.17,
      0,
    ),
    _afinado(const Offset(0.44, -0.34), const Offset(0.48, -0.1), const Offset(0.2, 0.06), 0.17, 0),
    _afinado(const Offset(0, -0.24), const Offset(0.07, 0), const Offset(-0.05, 0.17), 0.18, 0),
  ];

  void dibujar(Iterable<Path> partes, Color color) {
    for (final parte in partes) {
      canvas.drawPath(
        parte,
        Paint()
          ..color = pluma
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.035
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(parte, Paint()..color = color);
    }
  }

  // Borde claro por detrás: se ve sobre gris y sobre color.
  for (final parte in [plumas, ...dedos, ...unas]) {
    canvas.drawPath(
      parte,
      Paint()
        ..color = borde
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.11
        ..strokeJoin = StrokeJoin.round,
    );
  }
  dibujar(unas, una);
  dibujar(dedos, piel);
  canvas.drawCircle(const Offset(0, -0.58), 0.14, Paint()..color = piel);
  dibujar([plumas], pluma);
}

/// Curva de [desde] a [hasta] que pasa de [anchoInicial] a [anchoFinal].
Path _afinado(Offset desde, Offset control, Offset hasta, double anchoInicial, double anchoFinal) {
  const pasos = 14;
  final ida = <Offset>[], vuelta = <Offset>[];
  for (var i = 0; i <= pasos; i++) {
    final t = i / pasos, u = 1 - t;
    final centro = desde * (u * u) + control * (2 * u * t) + hasta * (t * t);
    final tangente = (control - desde) * u + (hasta - control) * t;
    final normal = Offset(-tangente.dy, tangente.dx) / tangente.distance;
    final medio = (anchoInicial * u + anchoFinal * t) / 2;
    ida.add(centro + normal * medio);
    vuelta.add(centro - normal * medio);
  }
  return Path()..addPolygon([...ida, ...vuelta.reversed], true);
}
