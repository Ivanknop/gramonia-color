/// Lienzo con zoom y paneo. Arranca con el cuadro entero, centrado debajo del cartel si hay uno
/// (lo mismo que "Encuadrar"). Las regiones nuevas se pintan expandiendo el color desde el último
/// toque.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/motor.dart';
import '../engine/mututu.dart';
import 'comun.dart';
import 'pintor_cuadro.dart';

const toleranciaDedo = 14.0;

const duracionRelleno = Duration(milliseconds: 650);
const duracionApagado = RitmoGarra.zarpazo;

/// Demora máxima de la onda de la bomba (las regiones más lejanas, al final).
const demoraOndaBomba = Duration(milliseconds: 450);

/// Con más regiones nuevas de golpe que esto no se anima (por ejemplo, al
/// cargar progreso guardado): se muestran pintadas directamente.
const maximoAnimadas = 80;

class Lienzo extends StatefulWidget {
  const Lienzo({
    super.key,
    required this.cuadro,
    required this.pintadas,
    required this.numeroElegido,
    required this.onToque,
    this.imagen,
    this.regionDestacada,
    this.pendientesEnGris = false,
    this.encima,
    this.tapadoArriba = 0,
  });

  final Cuadro cuadro;
  final Set<String> pintadas;
  final int? numeroElegido;
  final ui.Image? imagen;
  final String? regionDestacada;

  /// Lo que falta pintar se ve como la ilustración en gris (no en blanco).
  final bool pendientesEnGris;

  /// Capa sobre el cuadro, que se mueve con él: recibe los puntos por unidad y el zoom.
  final Widget Function(double factor, ValueListenable<Matrix4> vista)? encima;

  final void Function(Punto punto, double tolerancia) onToque;

  /// Cuánto tapa arriba un cartel (en puntos): al encuadrar, el dibujo queda debajo.
  final double tapadoArriba;

  @override
  State<Lienzo> createState() => LienzoState();
}

class LienzoState extends State<Lienzo> with TickerProviderStateMixin {
  final _transformacion = TransformationController();
  late final _animacion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  Animation<Matrix4>? _destinoAnimado;
  Size? _area;
  double _factor = 1;
  double _maximo = 4;

  // Relleno animado: un ticker que corre solo mientras haya regiones llenándose.
  late final Ticker _ticker = createTicker(_alTic);
  final _reloj = ValueNotifier<Duration>(Duration.zero);
  final _animaciones = <String, RellenoAnimado>{};
  Punto? _ultimoToque;

  @override
  void initState() {
    super.initState();
    _animacion.addListener(() {
      final d = _destinoAnimado;
      if (d != null) _transformacion.value = d.value;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _reloj.dispose();
    _transformacion.dispose();
    _animacion.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(Lienzo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tapadoArriba != widget.tapadoArriba) _seguirAlCartel(oldWidget.tapadoArriba);
    if (oldWidget.cuadro != widget.cuadro) return;
    final apagadas = oldWidget.pintadas.difference(widget.pintadas);
    if (apagadas.isNotEmpty && apagadas.length <= maximoAnimadas) _animarApagado(apagadas);
    final nuevas = widget.pintadas.difference(oldWidget.pintadas);
    if (nuevas.isEmpty || nuevas.length > maximoAnimadas) return;
    _animar(nuevas);
  }

  void _arrancarReloj() {
    if (_ticker.isActive) return;
    _reloj.value = Duration.zero;
    _ticker.start();
  }

  void _animarApagado(Set<String> apagadas) {
    _arrancarReloj();
    for (final r in widget.cuadro.regiones) {
      if (!apagadas.contains(r.id)) continue;
      _animaciones[r.id] = RellenoAnimado(
        origen: r.etiqueta,
        inicio: _reloj.value,
        duracion: duracionApagado,
      );
    }
  }

  void _animar(Set<String> nuevas) {
    _arrancarReloj();
    final ahora = _reloj.value;
    final toque = _ultimoToque;
    final regiones = [
      for (final r in widget.cuadro.regiones)
        if (nuevas.contains(r.id)) r,
    ];
    final esOnda = regiones.length > 1 && toque != null;
    final alcance = esOnda
        ? regiones
              .map((r) => r.etiqueta.distanciaA(toque))
              .reduce(math.max)
              .clamp(1e-6, double.infinity)
        : 1.0;
    for (final r in regiones) {
      // Desde el dedo si tocó dentro (o cerca) de la región; si no, desde el número.
      final Punto origen;
      if (esOnda) {
        origen = toque;
      } else if (toque != null && _cerca(r, toque)) {
        origen = toque;
      } else {
        origen = r.etiqueta;
      }
      final demora = esOnda
          ? demoraOndaBomba * (r.etiqueta.distanciaA(toque) / alcance)
          : Duration.zero;
      _animaciones[r.id] = RellenoAnimado(
        origen: origen,
        inicio: ahora + demora,
        duracion: duracionRelleno,
      );
    }
  }

  static bool _cerca(Region r, Punto p) {
    final c = r.caja;
    final m = math.max(c.maxX - c.minX, c.maxY - c.minY) * 0.25;
    return p.x >= c.minX - m && p.x <= c.maxX + m && p.y >= c.minY - m && p.y <= c.maxY + m;
  }

  void _alTic(Duration transcurrido) {
    _reloj.value = transcurrido;
    _animaciones.removeWhere((_, a) => transcurrido >= a.inicio + a.duracion);
    if (_animaciones.isEmpty) {
      _ticker.stop();
      // Un último dibujado ya sin animaciones (contornos finales).
      setState(() {});
    }
  }

  double get _escala => _transformacion.value.getMaxScaleOnAxis();

  Encuadre _encuadre(Size area, [double? tapadoArriba]) => encuadreEntero(
    area.width,
    area.height,
    widget.cuadro.ancho * _factor,
    widget.cuadro.alto * _factor,
    tapadoArriba: tapadoArriba ?? widget.tapadoArriba,
  );

  static Matrix4 _matriz(Encuadre e) => Matrix4.identity()
    ..translateByDouble(e.x, e.y, 0, 1)
    ..scaleByDouble(e.escala, e.escala, 1, 1);

  Matrix4 _matrizCentrada(Size area, double escala, Offset centroContenido) {
    // Lleva el punto `centroContenido` (coordenadas del hijo) al centro del área.
    final tx = area.width / 2 - centroContenido.dx * escala;
    final ty = area.height / 2 - centroContenido.dy * escala;
    return Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1)
      ..scaleByDouble(escala, escala, 1, 1);
  }

  /// Si aparece o se va el cartel con el dibujo encuadrado (o más chico de lo que ahora
  /// se puede), la vista lo sigue para que no quede tapado ni despegado.
  void _seguirAlCartel(double tapadoAntes) {
    final area = _area;
    if (area == null) return;
    final antes = _matriz(_encuadre(area, tapadoAntes));
    final ahora = _encuadre(area);
    final destino = _animacion.isAnimating ? _destinoAnimado?.value : null;
    final vista = destino ?? _transformacion.value;
    final encuadrada = _parecidas(vista, antes);
    if (!encuadrada && vista.getMaxScaleOnAxis() >= ahora.escala) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _animarA(_matriz(ahora));
    });
  }

  static bool _parecidas(Matrix4 a, Matrix4 b) {
    for (var i = 0; i < 16; i++) {
      if ((a.storage[i] - b.storage[i]).abs() > 0.5) return false;
    }
    return true;
  }

  void _animarA(Matrix4 destino) {
    _destinoAnimado = Matrix4Tween(
      begin: _transformacion.value,
      end: destino,
    ).animate(CurvedAnimation(parent: _animacion, curve: Curves.easeInOut));
    _animacion.forward(from: 0);
  }

  void encuadrar() {
    final area = _area;
    if (area == null) return;
    _animarA(_matriz(_encuadre(area)));
  }

  void enfocar(Region region) {
    final area = _area;
    if (area == null) return;
    final c = region.caja;
    final ancho = math.max(c.maxX - c.minX, 8.0) * _factor;
    final alto = math.max(c.maxY - c.minY, 8.0) * _factor;
    // Que la región ocupe ~35% del área, sin pasarse del zoom máximo.
    final escala = math
        .min(area.width * 0.35 / ancho, area.height * 0.35 / alto)
        .clamp(_encuadre(area).escala, _maximo);
    // Si no hace falta acercar (partes grandes), la vista no se mueve: la
    // región ya se ve y queda señalada.
    if (escala <= 1.02) return;
    final centro =
        _origenContenido(area) + Offset(region.etiqueta.x * _factor, region.etiqueta.y * _factor);
    _animarA(_matrizCentrada(area, escala, centro));
  }

  /// Dónde cae [p] (del viewBox) dentro del lienzo, con el zoom y el paneo de ahora.
  Offset? _enLienzo(Punto p) {
    final area = _area;
    if (area == null) return null;
    final enContenido = _origenContenido(area) + Offset(p.x * _factor, p.y * _factor);
    return MatrixUtils.transformPoint(_transformacion.value, enContenido);
  }

  /// [p] (del viewBox) en coordenadas globales de pantalla. Null antes del primer dibujado.
  Offset? aPantalla(Punto p) {
    final caja = context.findRenderObject() as RenderBox?;
    final local = _enLienzo(p);
    if (caja == null || !caja.hasSize || local == null) return null;
    return caja.localToGlobal(local);
  }

  /// Si [p] (del viewBox) se ve en el lienzo, a más de [margen] puntos del borde.
  bool seVe(Punto p, {double margen = 24}) {
    final area = _area, local = _enLienzo(p);
    return area != null && local != null && (Offset.zero & area).deflate(margen).contains(local);
  }

  Offset _origenContenido(Size area) => Offset(
    (area.width - widget.cuadro.ancho * _factor) / 2,
    (area.height - widget.cuadro.alto * _factor) / 2,
  );

  @override
  Widget build(BuildContext context) {
    final cuadro = widget.cuadro;
    return ColoredBox(
      color: Tema.fondoLienzo,
      child: LayoutBuilder(
        builder: (context, limites) {
          final area = Size(limites.maxWidth, limites.maxHeight);
          _factor = factorEntero(area.width, area.height, cuadro.ancho, cuadro.alto);
          final maximo = _maximo = escalaMaxima(
            cuadro.regiones.map((r) => r.radioEtiqueta),
            _factor,
          );
          final encuadre = _encuadre(area);
          if (_area != area) {
            // Primera vez (o cambió el tamaño): el dibujo entero.
            _area = area;
            _transformacion.value = _matriz(encuadre);
          }
          return InteractiveViewer(
            transformationController: _transformacion,
            minScale: encuadre.escala,
            maxScale: maximo,
            boundaryMargin: EdgeInsets.fromLTRB(
              encuadre.holguraIzquierda,
              encuadre.holguraArriba,
              encuadre.holguraDerecha,
              encuadre.holguraAbajo,
            ),
            child: SizedBox(
              width: area.width,
              height: area.height,
              child: Center(
                child: GestureDetector(
                  onTapUp: (d) {
                    final p = Punto(d.localPosition.dx / _factor, d.localPosition.dy / _factor);
                    _ultimoToque = p;
                    widget.onToque(p, toleranciaDedo / (_factor * _escala));
                  },
                  child: Stack(
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(
                          key: const Key('lienzo'),
                          size: Size(cuadro.ancho * _factor, cuadro.alto * _factor),
                          painter: PintorCuadro(
                            cuadro: cuadro,
                            pintadas: widget.pintadas,
                            numeroElegido: widget.numeroElegido,
                            factor: _factor,
                            imagen: widget.imagen,
                            regionDestacada: widget.regionDestacada,
                            pendientesEnGris: widget.pendientesEnGris,
                            animaciones: _animaciones,
                            reloj: _reloj,
                          ),
                        ),
                      ),
                      if (widget.encima case final encima?)
                        Positioned.fill(child: encima(_factor, _transformacion)),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
