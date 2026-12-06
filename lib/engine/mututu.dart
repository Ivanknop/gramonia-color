/// Nivel final secreto: la garra de Mututu deja el mapa en gris y, mientras se lo pinta, va
/// apagando de a una las partes ya pintadas.
library;

import 'dart:math' as math;

import 'cuadro.dart';
import 'geometria.dart';
import 'progresion.dart';

const idFinal = 'gramonia-entera';

bool finalAbierto(List<Bioma> biomas, Set<String> completados) =>
    biomas.every((b) => b.piezas.every((p) => completados.contains(p.cuadroId)));

/// Solo cuenta con la historia terminada, aunque el final figure completado.
bool finalGanado(List<Bioma> biomas, Set<String> completados) =>
    finalAbierto(biomas, completados) && completados.contains(idFinal);

abstract final class RitmoGarra {
  /// Entre una parte apagada y la siguiente, con el cuadro recién empezado y casi terminado.
  static const demoraInicial = Duration(seconds: 8);
  static const demoraFinal = Duration(seconds: 5);

  /// Cuánto se queda sobre la parte que apaga (incluido en la demora).
  static const zarpazo = Duration(milliseconds: 1500);

  /// Lo que tarda al principio en dejar todo gris.
  static const barrido = Duration(seconds: 7);

  /// Las últimas pintadas están a salvo: se llega a disfrutarlas.
  static const ultimasASalvo = 3;

  /// Elige al azar entre las más cercanas: se desplaza de a poco, sin ser previsible.
  static const candidatas = 8;

  /// [coloreado]: de 0 (todo gris) a 1 (todo a color).
  static Duration demora(double coloreado) =>
      demoraInicial + (demoraFinal - demoraInicial) * coloreado.clamp(0.0, 1.0);
}

enum _Fase { barriendo, esperando, viajando, zarpazo }

/// Avanza con el tiempo que le pasan ([avanzar]): no usa relojes propios.
class Garra {
  Garra(this.cuadro, {required this.azar, required bool barrer})
    : _posicion = Punto(barrer ? 0 : cuadro.ancho / 2, barrer ? 0 : cuadro.alto / 2),
      _fase = barrer ? _Fase.barriendo : _Fase.esperando;

  static const _pasadas = 7;

  final Cuadro cuadro;
  final math.Random azar;
  Punto _posicion;
  _Fase _fase;
  Duration _enFase = Duration.zero;
  Duration _viaje = Duration.zero;
  Punto _origen = const Punto(0, 0);
  Region? _objetivo;

  Punto get posicion => _posicion;
  bool get barriendo => _fase == _Fase.barriendo;

  /// De 0 a 1 mientras araña la parte que está apagando; 0 el resto del tiempo.
  double get zarpazo => _fase == _Fase.zarpazo ? _fraccion(RitmoGarra.zarpazo) : 0;

  /// Deja pasar [dt]. Devuelve las partes que apaga en ese rato, entre las [pintadas] (en el
  /// orden en que se pintaron).
  List<String> avanzar(Duration dt, Set<String> pintadas) {
    _enFase += dt;
    switch (_fase) {
      case _Fase.barriendo:
        return _barrer(pintadas);
      case _Fase.esperando:
        _salir(pintadas);
      case _Fase.viajando:
        return _viajar(pintadas);
      case _Fase.zarpazo:
        if (_enFase >= RitmoGarra.zarpazo) _pasarA(_Fase.esperando);
    }
    return const [];
  }

  List<String> terminarBarrido(Set<String> pintadas) {
    if (!barriendo) return const [];
    _enFase = RitmoGarra.barrido;
    return _barrer(pintadas);
  }

  List<String> _barrer(Set<String> pintadas) {
    final avance = _fraccion(RitmoGarra.barrido);
    final pasada = math.min((avance * _pasadas).floor(), _pasadas - 1);
    _posicion = Punto(
      _haciaLaDerecha(pasada, avance * _pasadas - pasada) * cuadro.ancho,
      avance * cuadro.alto,
    );
    if (avance >= 1) _pasarA(_Fase.esperando);
    return [
      for (final r in cuadro.regiones)
        if (pintadas.contains(r.id) && _momentoDelBarrido(r) <= avance) r.id,
    ];
  }

  double _momentoDelBarrido(Region r) {
    final pasada = (r.etiqueta.y / cuadro.alto * _pasadas).floor().clamp(0, _pasadas - 1);
    return (pasada + _haciaLaDerecha(pasada, r.etiqueta.x / cuadro.ancho)) / _pasadas;
  }

  /// Las pasadas impares van de derecha a izquierda.
  static double _haciaLaDerecha(int pasada, double x) => pasada.isEven ? x : 1 - x;

  void _salir(Set<String> pintadas) {
    final objetivo = _elegir(pintadas);
    if (objetivo == null) return;
    _objetivo = objetivo;
    _origen = _posicion;
    _viaje = RitmoGarra.demora(pintadas.length / cuadro.regiones.length) - RitmoGarra.zarpazo;
    _pasarA(_Fase.viajando);
  }

  Region? _elegir(Set<String> pintadas) {
    final alcanzables = pintadas.take(math.max(0, pintadas.length - RitmoGarra.ultimasASalvo));
    final ids = alcanzables.toSet();
    final regiones = [
      for (final r in cuadro.regiones)
        if (ids.contains(r.id)) r,
    ]..sort((a, b) => _distancia(a).compareTo(_distancia(b)));
    if (regiones.isEmpty) return null;
    return regiones[azar.nextInt(math.min(RitmoGarra.candidatas, regiones.length))];
  }

  double _distancia(Region r) => r.etiqueta.distanciaA(_posicion);

  List<String> _viajar(Set<String> pintadas) {
    final objetivo = _objetivo!;
    final t = _fraccion(_viaje);
    final suave = t * t * (3 - 2 * t);
    final destino = objetivo.etiqueta;
    _posicion = Punto(
      _origen.x + (destino.x - _origen.x) * suave,
      _origen.y + (destino.y - _origen.y) * suave,
    );
    if (t < 1) return const [];
    _pasarA(_Fase.zarpazo);
    return [if (pintadas.contains(objetivo.id)) objetivo.id];
  }

  void _pasarA(_Fase fase) {
    _fase = fase;
    _enFase = Duration.zero;
  }

  double _fraccion(Duration total) =>
      (_enFase.inMicroseconds / total.inMicroseconds).clamp(0.0, 1.0);
}
