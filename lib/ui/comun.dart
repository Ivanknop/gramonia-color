import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../datos/catalogo.dart';
import '../datos/historia.dart';
import '../datos/textos.dart';
import '../engine/plumas.dart';
import '../estado/musica.dart';
import '../estado/progreso.dart';

abstract final class Tema {
  static const morado = Color(0xFF3D2C5E);
  static const crema = Color(0xFFFFF8EC);
  static const fondoLienzo = Color(0xFFF4F1EA);
  static const verde = Color(0xFF38761D);
  static const gris = Color(0xFF777777);
  static const marronPluma = Color(0xFF8A5A1E);
  static const dorado = Color(0xFFFFC83D);
  static const lilaApagado = Color(0xFF8E7CC3);
  static const sinImagen = Color(0xFFDDDDDD);
  static const fondoAviso = Color(0xEE3D2C5E);

  /// Avisos que flotan sobre el dibujo: translúcidos, para que se vean los números de abajo.
  static const fondoAvisoSobreDibujo = Color(0x803D2C5E);
  static const sombraTextoAviso = [Shadow(color: Color(0xCC2A1E42), blurRadius: 4)];

  /// Lilas del título "Gramonia… Color" (degradado de arriba hacia abajo) y
  /// su contorno oscuro, para que se lea sobre el mapa en gris.
  static const lilaClaro = Color(0xFFC8A2C8);
  static const lilaOscuro = Color(0xFF9B6FBF);
  static const contornoTitulo = Color(0xFF2E1F47);

  /// Tipografía del canon para títulos y logo (un solo peso: sin negrita).
  static const fuenteTitulos = 'LuckiestGuy';

  // Botones redondos: relleno = lila, con borde = celeste, de texto e íconos = verde agua.
  static const lila = Color(0xFF8A5CB5);
  static const lilaSuave = Color(0xFFE9DDF7);
  static const celeste = Color(0xFF6CC4EE);
  static const celesteSuave = Color(0xFFE0F4FD);
  static const aqua = Color(0xFF3FC9B4);
  static const aquaSuave = Color(0xFFD6F5EF);

  static const _relleno = EdgeInsets.symmetric(horizontal: 22, vertical: 12);

  /// La tipografía va explícita: el estilo del botón reemplaza al del tema.
  static const _textoBoton = TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w700);

  static ThemeData get datos => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: lila, primary: lila),
    scaffoldBackgroundColor: crema,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: lila,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        padding: _relleno,
        textStyle: _textoBoton,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: celesteSuave,
        foregroundColor: morado,
        side: const BorderSide(color: celeste, width: 2),
        shape: const StadiumBorder(),
        padding: _relleno,
        textStyle: _textoBoton,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        backgroundColor: aquaSuave,
        foregroundColor: morado,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: _textoBoton,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        backgroundColor: aquaSuave,
        foregroundColor: morado,
        shape: const CircleBorder(),
      ),
    ),
    // La cruz, como los otros botones de ícono: morada sobre el círculo verde agua.
    snackBarTheme: const SnackBarThemeData(actionTextColor: aqua, closeIconColor: morado),
    navigationBarTheme: const NavigationBarThemeData(
      indicatorColor: lilaSuave,
      indicatorShape: StadiumBorder(),
    ),
  );
}

class IconoEspiral extends StatelessWidget {
  const IconoEspiral({super.key, this.tamano = 20, this.color});
  final double tamano;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? IconTheme.of(context).color ?? Tema.morado;
    return CustomPaint(size: Size.square(tamano), painter: _PintorEspiral(color));
  }
}

class _PintorEspiral extends CustomPainter {
  _PintorEspiral(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    // Espiral de Arquímedes: de adentro hacia afuera, una vuelta y media larga.
    const vueltas = 1.75;
    const pasos = 60;
    final camino = Path();
    Offset punto(double t) {
      final ang = -math.pi / 2 + t * vueltas * 2 * math.pi;
      final radio = r * (0.12 + 0.68 * t);
      return c + Offset(math.cos(ang), math.sin(ang)) * radio;
    }

    for (var i = 0; i <= pasos; i++) {
      final p = punto(i / pasos);
      i == 0 ? camino.moveTo(p.dx, p.dy) : camino.lineTo(p.dx, p.dy);
    }
    final trazo = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.17
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(camino, trazo);
    // Punta de flecha al final, en la dirección del trazo.
    final fin = punto(1);
    final antes = punto(0.97);
    final dir = (fin - antes) / (fin - antes).distance;
    final normal = Offset(-dir.dy, dir.dx);
    final largo = r * 0.42;
    final punta = Path()
      ..moveTo(fin.dx + dir.dx * largo * 0.6, fin.dy + dir.dy * largo * 0.6)
      ..lineTo(fin.dx + normal.dx * largo * 0.55, fin.dy + normal.dy * largo * 0.55)
      ..lineTo(fin.dx - normal.dx * largo * 0.55, fin.dy - normal.dy * largo * 0.55)
      ..close();
    canvas.drawPath(punta, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PintorEspiral old) => old.color != color;
}

class Dependencias extends InheritedWidget {
  const Dependencias({
    super.key,
    required this.catalogo,
    required this.progreso,
    this.musica,
    required super.child,
  });

  final Catalogo catalogo;
  final Progreso progreso;
  final Musica? musica;

  static Dependencias of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Dependencias>()!;

  @override
  bool updateShouldNotify(Dependencias old) =>
      catalogo != old.catalogo || progreso != old.progreso || musica != old.musica;
}

class TituloLila extends StatelessWidget {
  const TituloLila(this.texto, {super.key, this.tamano = 48, this.alineacion});
  final String texto;
  final double tamano;
  final TextAlign? alineacion;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(fontFamily: Tema.fuenteTitulos, fontSize: tamano, height: 1.1);
    // El degradado solo cubre la caja del texto, y las tildes de las mayúsculas la pasan.
    final aireParaTildes = EdgeInsets.only(top: tamano * 0.2);
    return Stack(
      children: [
        Padding(
          padding: aireParaTildes,
          child: Text(
            texto,
            textAlign: alineacion,
            style: base.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = tamano / 7
                ..strokeJoin = StrokeJoin.round
                ..color = Tema.contornoTitulo,
            ),
          ),
        ),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (r) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Tema.lilaClaro, Tema.lilaOscuro],
          ).createShader(r),
          child: Padding(
            padding: aireParaTildes,
            child: Text(
              texto,
              textAlign: alineacion,
              style: base.copyWith(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class Gobi extends StatelessWidget {
  const Gobi({super.key, this.alto});
  final double? alto;

  @override
  Widget build(BuildContext context) => Image.asset(
    imagenGobi,
    height: alto,
    fit: BoxFit.contain,
    alignment: Alignment.bottomCenter,
    semanticLabel: Textos.gobi,
  );
}

String fechaCorta(int? ms) {
  if (ms == null) return '';
  final f = DateTime.fromMillisecondsSinceEpoch(ms);
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(f.day)}/${dos(f.month)}/${f.year}';
}

/// Pluma del Rocanón (moneda del juego), dibujada a mano: no depende de que
/// el teléfono tenga el emoji de pluma.
class IconoPluma extends StatelessWidget {
  const IconoPluma({super.key, this.tamano = 20, this.color = const Color(0xFFE8A33D)});
  final double tamano;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(tamano), painter: _PintorPluma(color));
}

class _PintorPluma extends CustomPainter {
  _PintorPluma(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final vane = Path()
      ..moveTo(w * 0.18, h * 0.92)
      ..cubicTo(w * 0.10, h * 0.45, w * 0.45, h * 0.08, w * 0.88, h * 0.06)
      ..cubicTo(w * 0.86, h * 0.50, w * 0.55, h * 0.85, w * 0.18, h * 0.92)
      ..close();
    canvas.drawPath(vane, Paint()..color = color);
    canvas.drawLine(
      Offset(w * 0.08, h * 0.98),
      Offset(w * 0.80, h * 0.16),
      Paint()
        ..color = Tema.marronPluma
        ..strokeWidth = w * 0.07
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PintorPluma old) => old.color != color;
}

class ContadorPlumas extends StatelessWidget {
  const ContadorPlumas({super.key});

  @override
  Widget build(BuildContext context) {
    final progreso = Dependencias.of(context).progreso;
    return ListenableBuilder(
      listenable: progreso,
      builder: (context, _) => Semantics(
        label: '${progreso.plumas} plumas',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3D6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const IconoPluma(tamano: 18),
              const SizedBox(width: 4),
              Text(
                '${progreso.plumas}',
                style: const TextStyle(fontWeight: FontWeight.w800, color: Tema.marronPluma),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<T?> abrir<T>(BuildContext context, Widget pantalla) =>
    Navigator.of(context).push(MaterialPageRoute<T>(builder: (_) => pantalla));

void avisar(BuildContext context, String texto) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(texto), duration: const Duration(seconds: 2)));

void volverAPortada(BuildContext context) => Navigator.of(context).popUntil((ruta) => ruta.isFirst);

class BarraPortada extends StatelessWidget {
  const BarraPortada({super.key});

  @override
  Widget build(BuildContext context) => BottomAppBar(
    height: 64,
    child: Row(
      children: [
        TextButton.icon(
          key: const Key('volver-a-portada'),
          onPressed: () => volverAPortada(context),
          icon: const Icon(Icons.arrow_back),
          label: const Text(Textos.portada),
        ),
      ],
    ),
  );
}

const iconoTienda = 'assets/iconos/tienda.png';

extension HerramientaEnPantalla on Herramienta {
  String get icono => 'assets/iconos/$name.png';

  String get nombre => switch (this) {
    Herramienta.lupa => Textos.lupa,
    Herramienta.bomba => Textos.bomba,
  };

  String get detalle => switch (this) {
    Herramienta.lupa => Textos.lupaDetalle,
    Herramienta.bomba => Textos.bombaDetalle,
  };
}

class IlustracionCuadro extends StatelessWidget {
  const IlustracionCuadro(
    this.cuadroId, {
    super.key,
    this.ancho,
    this.alto,
    required this.cacheWidth,
  });

  final String cuadroId;
  final double? ancho, alto;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final catalogo = Dependencias.of(context).catalogo;
    if (!catalogo.tieneImagen(cuadroId)) {
      return ColoredBox(
        color: Tema.sinImagen,
        child: SizedBox(width: ancho, height: alto),
      );
    }
    return Image.asset(
      Catalogo.ilustracion(cuadroId),
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      width: ancho,
      height: alto,
    );
  }
}

/// Un cuadrado del que solo se ven las esquinas: vuelve a la vista inicial del lienzo.
class BotonEncuadrar extends StatelessWidget {
  const BotonEncuadrar({super.key, required this.alTocar});
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: Textos.encuadrar,
    onPressed: alTocar,
    icon: const Icon(Icons.crop_free, size: 30),
    style: IconButton.styleFrom(
      fixedSize: const Size.square(IconoHerramienta.lado),
      side: const BorderSide(color: Tema.aqua, width: 1.5),
    ),
  );
}

class IconoHerramienta extends StatefulWidget {
  const IconoHerramienta({
    super.key,
    required this.herramienta,
    required this.encendida,
    required this.alTocar,
    this.cantidad,
    this.habilitada = true,
    this.sugerida = false,
  });

  final Herramienta herramienta;
  final bool encendida;
  final VoidCallback alTocar;
  final int? cantidad;
  final bool habilitada;

  /// Late y la rodea un anillo dorado que brilla y se agranda, para invitar a tocarla.
  final bool sugerida;
  static const lado = 52.0;

  /// Una vuelta del latido y del anillo.
  static const latido = Duration(milliseconds: 1200);

  static const brillo = [
    BoxShadow(color: Color(0xCCFFD54F), blurRadius: 18, spreadRadius: 4),
    BoxShadow(color: Color(0x88FFF59D), blurRadius: 30, spreadRadius: 8),
  ];

  @override
  State<IconoHerramienta> createState() => _IconoHerramientaState();
}

class _IconoHerramientaState extends State<IconoHerramienta> with SingleTickerProviderStateMixin {
  late final _latido = AnimationController(vsync: this, duration: IconoHerramienta.latido);

  @override
  void initState() {
    super.initState();
    _animar();
  }

  @override
  void didUpdateWidget(IconoHerramienta viejo) {
    super.didUpdateWidget(viejo);
    if (viejo.sugerida != widget.sugerida) _animar();
  }

  void _animar() {
    if (widget.sugerida) {
      _latido.repeat();
    } else {
      _latido
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _latido.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const lado = IconoHerramienta.lado;
    final encendida = widget.encendida;
    final cantidad = widget.cantidad;
    return Semantics(
      button: true,
      toggled: encendida,
      enabled: widget.habilitada,
      label: cantidad == null
          ? widget.herramienta.nombre
          : '${widget.herramienta.nombre}, quedan $cantidad',
      excludeSemantics: true,
      child: Opacity(
        opacity: widget.habilitada ? 1 : 0.35,
        child: GestureDetector(
          onTap: widget.alTocar,
          child: SizedBox(
            width: lado + 8,
            height: lado + 4,
            child: AnimatedBuilder(
              animation: _latido,
              builder: (context, icono) {
                final t = _latido.value;
                // 1 → 1,15 → 1 en cada vuelta.
                final escala = 1 + 0.15 * math.sin(math.pi * t);
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    if (widget.sugerida)
                      Opacity(
                        key: const Key('anillo-sugerida'),
                        opacity: 1 - t,
                        child: Container(
                          width: lado * (1 + 0.5 * t),
                          height: lado * (1 + 0.5 * t),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Tema.dorado, width: 3),
                            boxShadow: IconoHerramienta.brillo,
                          ),
                        ),
                      ),
                    Transform.scale(scale: escala, child: icono),
                    if (cantidad case final n?) Positioned(right: 0, top: -2, child: _Globito(n)),
                  ],
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: lado,
                height: lado,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: encendida ? const Color(0xFFFFF4C2) : Tema.aquaSuave,
                  border: Border.all(
                    color: encendida || widget.sugerida ? Tema.dorado : Tema.aqua,
                    width: encendida ? 3 : 1.5,
                  ),
                  boxShadow: encendida ? IconoHerramienta.brillo : const [],
                ),
                child: AnimatedScale(
                  scale: encendida ? 1.12 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: Image.asset(widget.herramienta.icono, cacheWidth: 144),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cuántas quedan de una herramienta.
class _Globito extends StatelessWidget {
  const _Globito(this.n);
  final int n;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 20),
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(
      color: n == 0 ? Tema.gris : Tema.lila,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white, width: 1.5),
    ),
    child: Text(
      '$n',
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
    ),
  );
}
