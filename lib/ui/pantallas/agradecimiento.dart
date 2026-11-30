/// Después del capítulo final: sobre el mapa a color sube el agradecimiento; sigue con los créditos
/// y la portada.
library;

import 'package:material_ui/material_ui.dart';

import '../../datos/historia.dart';
import '../../datos/textos.dart';
import '../comun.dart';
import 'creditos.dart';

class PantallaAgradecimiento extends StatefulWidget {
  const PantallaAgradecimiento({super.key});

  /// Puntos por segundo: lento, para leerlo tranquilo.
  static const velocidad = 50.0;

  @override
  State<PantallaAgradecimiento> createState() => _PantallaAgradecimientoState();
}

class _PantallaAgradecimientoState extends State<PantallaAgradecimiento> {
  final _subida = ScrollController();
  bool _terminado = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _subir());
  }

  Future<void> _subir() async {
    final recorrido = _subida.position.maxScrollExtent;
    await _subida.animateTo(
      recorrido,
      duration: Duration(
        milliseconds: (recorrido / PantallaAgradecimiento.velocidad * 1000).round(),
      ),
      curve: Curves.linear,
    );
    _seguir();
  }

  void _seguir() {
    if (_terminado || !mounted) return;
    _terminado = true;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => const Creditos(alFinal: true)));
  }

  @override
  void dispose() {
    _subida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progreso = Dependencias.of(context).progreso;
    Widget linea(String texto, double tamano) =>
        TituloLila(progreso.texto(texto), tamano: tamano, alineacion: TextAlign.center);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(imagenProvisoria, fit: BoxFit.cover),
          LayoutBuilder(
            builder: (context, area) => SingleChildScrollView(
              controller: _subida,
              physics: const NeverScrollableScrollPhysics(),
              // Entra desde abajo y se va por arriba.
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: area.maxHeight),
              child: Column(
                children: [
                  linea(Textos.gracias, 40),
                  const SizedBox(height: 32),
                  linea(Textos.agradecimiento, 28),
                  const SizedBox(height: 48),
                  linea(Textos.agradecimientoDeTodos, 28),
                  SizedBox(height: area.maxHeight * 0.5),
                  linea(Textos.ideaOriginal, 24),
                  const SizedBox(height: 8),
                  linea(Textos.ideaOriginalDe, 36),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: TextButton(
                  key: const Key('agradecimiento-saltar'),
                  onPressed: _seguir,
                  child: const Text(Textos.saltar),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
