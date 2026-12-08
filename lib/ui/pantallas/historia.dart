import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../datos/biomas.dart';
import '../../datos/historia.dart';
import '../../engine/intro.dart';
import '../../engine/mututu.dart';
import '../../engine/niveles.dart';
import '../../datos/textos.dart';
import '../comun.dart';

enum ColoresDeEscenas {
  /// De todos los colores a blanco y negro (la introducción: Mututu se los lleva).
  seApagan,

  /// De blanco y negro a todos los colores (los capítulos: se recuperan).
  seEncienden,
}

/// Muestra una serie de escenas, una por página. Al terminar (o saltear)
/// llama a [alTerminar] (por defecto, vuelve atrás).
class PantallaHistoria extends StatefulWidget {
  const PantallaHistoria({
    super.key,
    required this.escenas,
    this.textoFinal = Textos.vamos,
    this.alTerminar,
    this.colores = ColoresDeEscenas.seEncienden,
  });

  final List<Escena> escenas;
  final String textoFinal;
  final VoidCallback? alTerminar;
  final ColoresDeEscenas colores;

  /// Saturación del dibujo en la página [pagina] (puede ser fraccionaria,
  /// mientras se desliza) de [total].
  static double saturacion(ColoresDeEscenas colores, double pagina, int total) {
    final avance = total <= 1 ? 1.0 : (pagina / (total - 1)).clamp(0.0, 1.0);
    return colores == ColoresDeEscenas.seApagan ? 1 - avance : avance;
  }

  @override
  State<PantallaHistoria> createState() => _PantallaHistoriaState();
}

class _PantallaHistoriaState extends State<PantallaHistoria> {
  final _paginas = PageController();
  int _actual = 0;

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  void _terminar() {
    final alTerminar = widget.alTerminar;
    if (alTerminar != null) {
      alTerminar();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ultima = _actual == widget.escenas.length - 1;
    return Scaffold(
      backgroundColor: const Color(0xFF1E1830),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _terminar, child: const Text(Textos.saltar)),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, lugar) {
                  // Todas las cajas miden como la de la escena más larga (con tope: si no
                  // entra, se desplaza), así la imagen y las primeras líneas no saltan.
                  final altoCaja = math.min(
                    _VistaEscena.medirCaja(context, widget.escenas, anchoPagina: lugar.maxWidth),
                    lugar.maxHeight * _VistaEscena.topeCaja,
                  );
                  return PageView(
                    controller: _paginas,
                    onPageChanged: (i) => setState(() => _actual = i),
                    children: [
                      for (final e in widget.escenas)
                        AnimatedBuilder(
                          animation: _paginas,
                          builder: (context, _) => _VistaEscena(
                            escena: e,
                            altoCaja: altoCaja,
                            saturacion: PantallaHistoria.saturacion(
                              widget.colores,
                              _paginas.hasClients && _paginas.position.haveDimensions
                                  ? _paginas.page ?? 0
                                  : _actual.toDouble(),
                              widget.escenas.length,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(
                children: [
                  for (var i = 0; i < widget.escenas.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _actual ? Colors.white : Colors.white24,
                      ),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: ultima
                        ? _terminar
                        : () => _paginas.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                    child: Text(ultima ? widget.textoFinal : Textos.siguiente),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VistaEscena extends StatelessWidget {
  const _VistaEscena({required this.escena, required this.altoCaja, required this.saturacion});
  final Escena escena;
  final double altoCaja;

  /// 1 = todos los colores; 0 = blanco y negro.
  final double saturacion;

  static const margen = 16.0, relleno = 14.0, separacionTitulo = 6.0;

  /// Parte del alto disponible que puede ocupar la caja de texto.
  static const topeCaja = 0.4;

  static const estiloTitulo = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    color: Tema.morado,
  );
  static const estiloTexto = TextStyle(fontSize: 15, height: 1.35, color: Color(0xFF333333));

  /// Alto de la caja de texto que necesita la escena más larga de [escenas].
  static double medirCaja(
    BuildContext context,
    List<Escena> escenas, {
    required double anchoPagina,
  }) {
    final progreso = Dependencias.of(context).progreso;
    final base = DefaultTextStyle.of(context).style;
    final escala = MediaQuery.textScalerOf(context);
    final ancho = anchoPagina - 2 * margen - 2 * relleno;
    double medir(String texto, TextStyle estilo) {
      final pintor = TextPainter(
        text: TextSpan(text: texto, style: base.merge(estilo)),
        textDirection: TextDirection.ltr,
        textScaler: escala,
      )..layout(maxWidth: ancho);
      final alto = pintor.height;
      pintor.dispose();
      return alto;
    }

    var mayor = 0.0;
    for (final e in escenas) {
      var alto = medir(progreso.texto(e.texto), estiloTexto);
      if (e.titulo case final titulo?) {
        alto += medir(progreso.texto(titulo), estiloTitulo) + separacionTitulo;
      }
      mayor = math.max(mayor, alto);
    }
    // Un poco de aire por redondeos de la medición.
    return mayor + 2 * relleno + 2;
  }

  @override
  Widget build(BuildContext context) {
    final progreso = Dependencias.of(context).progreso;
    final imagen = Image.asset(
      escena.imagen ?? imagenProvisoria,
      fit: BoxFit.cover,
      width: double.infinity,
      cacheWidth: 800,
    );
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: margen),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ColorFiltered(
                    colorFilter: ColorFilter.matrix(matrizSaturacion(saturacion)),
                    child: imagen,
                  ),
                ),
                if (escena.hablaGobi)
                  const Align(
                    alignment: Alignment.bottomLeft,
                    child: FractionallySizedBox(heightFactor: 0.55, child: Gobi()),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(margen, 16, margen, 0),
          child: Container(
            key: const Key('caja-escena'),
            height: altoCaja,
            width: double.infinity,
            decoration: BoxDecoration(color: Tema.crema, borderRadius: BorderRadius.circular(14)),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(relleno),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (escena.titulo case final titulo?) ...[
                    Text(progreso.texto(titulo), style: estiloTitulo),
                    const SizedBox(height: separacionTitulo),
                  ],
                  Text(progreso.texto(escena.texto), style: estiloTexto),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class IndiceHistoria extends StatelessWidget {
  const IndiceHistoria({super.key});

  @override
  Widget build(BuildContext context) {
    final progreso = Dependencias.of(context).progreso;
    void leer(List<Escena> escenas) =>
        abrir<void>(context, PantallaHistoria(escenas: escenas, textoFinal: Textos.listo));
    Widget nivel(int n) {
      final escenas = capitulosDeNivel[n];
      if (escenas == null) return const SizedBox.shrink();
      // Cuenta cómo se pasa al nivel que viene: lleva su nombre y su lugar.
      return _Capitulo(
        titulo: Textos.capitulo(
          progreso.texto(escenas.first.titulo ?? Textos.nivel(n + 1)),
          lugarDelNivel(n + 1),
        ),
        nivel: n,
        abierto: progreso.capitulosVistos.contains(idCapituloDeNivel(n)),
        alTocar: () => leer(escenas),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text(Textos.laHistoria)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Capitulo(
            titulo: Textos.introduccion,
            abierto: true,
            alTocar: () => abrir<void>(
              context,
              const PantallaHistoria(
                escenas: introduccion,
                textoFinal: Textos.listo,
                colores: ColoresDeEscenas.seApagan,
              ),
            ),
          ),
          for (final n in {nivelTutorial, for (final b in biomas) b.nivel}) nivel(n),
          // Es secreto: no se anuncia hasta haberlo ganado.
          if (progreso.capitulosVistos.contains(idCapituloFinal) &&
              finalGanado(biomas, progreso.completados))
            _Capitulo(
              titulo: progreso.texto(capituloFinal.first.titulo!),
              abierto: true,
              alTocar: () => leer(capituloFinal),
            ),
        ],
      ),
    );
  }
}

class _Capitulo extends StatelessWidget {
  const _Capitulo({
    required this.titulo,
    required this.abierto,
    required this.alTocar,
    this.nivel = 0,
  });
  final String titulo;
  final bool abierto;

  /// El que hay que completar para que se cuente.
  final int nivel;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: ListTile(
      leading: Icon(
        abierto ? Icons.menu_book : Icons.lock_outline,
        color: abierto ? Tema.morado : Tema.gris,
      ),
      title: Text(titulo, style: abierto ? null : const TextStyle(color: Tema.gris)),
      subtitle: abierto ? null : Text(Textos.capituloCerrado(nivel)),
      enabled: abierto,
      onTap: abierto ? alTocar : null,
    ),
  );
}
