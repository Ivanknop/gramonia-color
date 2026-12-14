/// Pantallas con el catálogo real (sin ilustraciones: colores planos) y el progreso en memoria, en
/// un teléfono vertical.
library;

import 'dart:async';

import 'package:colores_de_gramonia/datos/biomas.dart';
import 'package:colores_de_gramonia/datos/catalogo.dart';
import 'package:colores_de_gramonia/datos/historia.dart';
import 'package:colores_de_gramonia/datos/textos.dart';
import 'package:colores_de_gramonia/engine/dificultad.dart';
import 'package:colores_de_gramonia/engine/intro.dart';
import 'package:colores_de_gramonia/engine/motor.dart';
import 'package:colores_de_gramonia/engine/mututu.dart';
import 'package:colores_de_gramonia/engine/niveles.dart';
import 'package:colores_de_gramonia/engine/timelapse.dart';
import 'package:colores_de_gramonia/estado/progreso.dart';
import 'package:colores_de_gramonia/main.dart';
import 'package:colores_de_gramonia/ui/comun.dart';
import 'package:colores_de_gramonia/ui/festejo.dart';
import 'package:colores_de_gramonia/ui/manito.dart';
import 'package:colores_de_gramonia/ui/lienzo.dart';
import 'package:colores_de_gramonia/ui/galeria.dart';
import 'package:colores_de_gramonia/ui/pantallas/creditos.dart';
import 'package:colores_de_gramonia/ui/pantallas/historia.dart';
import 'package:colores_de_gramonia/ui/pantallas/mis_obras.dart';
import 'package:colores_de_gramonia/ui/pantallas/pintar.dart';
import 'package:colores_de_gramonia/ui/pintor_cuadro.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import 'ayuda.dart';

final Catalogo catalogo = catalogoDeDisco();

/// Progreso en blanco. Con [introVista], también con el género elegido y los
/// tutoriales salteados (salvo que [tutorialPasado] o [tutorialTienda] digan
/// otra cosa).
Future<Progreso> progresoNuevo({
  bool introVista = true,
  bool? tutorialPasado,
  bool? tutorialTienda,
}) async {
  final p = await Progreso.cargar(AlmacenEnMemoria());
  if (introVista) {
    p.marcarIntroVista();
    p.elegirGenero(Genero.neutro);
    p.cambiarNombre('Regi');
  }
  if (tutorialPasado ?? introVista) p.saltarTutorial();
  if (tutorialTienda ?? introVista) p.terminarTutorialTienda();
  return p;
}

Future<void> entrarALaHistoria(WidgetTester tester) async {
  await tester.tap(find.text('Modo historia'));
  await tester.pumpAndSettle();
}

/// Pinta todo [cuadro] menos una región visible, que se pinta tocándola.
Future<void> terminarTocando(
  WidgetTester tester,
  Progreso progreso,
  String clave,
  Cuadro cuadro, {
  int? numero,
}) async {
  final ultima = regionVisible(
    tester,
    cuadro,
    numero: numero,
    sin: {...?progreso.de(clave)?.pintadas},
  );
  progreso.pintarRegiones(clave, [
    for (final r in cuadro.regiones)
      if (r.id != ultima.id) r.id,
  ]);
  await tester.pump();
  await tester.tap(find.byKey(Key('color-${ultima.numero}')));
  await tester.pump();
  await tester.tapAt(enPantalla(tester, cuadro, ultima.etiqueta));
  await tester.pump();
}

void usarTelefono(WidgetTester tester, {Size tamano = const Size(1080, 2340)}) {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> abrirPintar(
  WidgetTester tester,
  Progreso progreso,
  String id, {
  Size tamano = const Size(1080, 2340),
}) async {
  usarTelefono(tester, tamano: tamano);
  await tester.pumpWidget(
    Dependencias(
      catalogo: catalogo,
      progreso: progreso,
      child: MaterialApp(home: Pintar(cuadroId: id)),
    ),
  );
  await tester.pumpAndSettle();
}

Offset enPantalla(WidgetTester tester, Cuadro cuadro, Punto p) {
  final rect = tester.getRect(find.byKey(const Key('lienzo')));
  final factor = rect.width / cuadro.ancho;
  return rect.topLeft + Offset(p.x * factor, p.y * factor);
}

/// Área visible del lienzo (lo que no tapan la barra ni la paleta).
Rect areaVisible(WidgetTester tester) => tester.getRect(find.byType(InteractiveViewer));

/// Una región del número dado cuya etiqueta se ve en pantalla (con margen).
Region regionVisible(
  WidgetTester tester,
  Cuadro cuadro, {
  int? numero,
  Set<String> sin = const {},
}) {
  final area = areaVisible(tester).deflate(20);
  return cuadro.regiones.firstWhere(
    (r) =>
        (numero == null || r.numero == numero) &&
        !sin.contains(r.id) &&
        area.contains(enPantalla(tester, cuadro, r.etiqueta)),
  );
}

/// Todas las obras de la historia terminadas, con sus capítulos vistos.
Future<Progreso> progresoConHistoriaCompleta() async {
  final p = await progresoNuevo();
  for (final b in biomas) {
    b.cuadroIds.forEach(p.marcarCompletado);
    p.marcarCapituloVisto(idCapituloDeNivel(b.nivel));
  }
  return p;
}

/// Deja pasar [tiempo] de a cuadros: la garra no para nunca, así que `pumpAndSettle` no sirve.
Future<void> jugar(WidgetTester tester, Duration tiempo) async {
  const cuadro = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < tiempo; t += cuadro) {
    await tester.pump(cuadro);
  }
}

Future<void> abrirFinal(WidgetTester tester, Progreso progreso) async {
  usarTelefono(tester);
  await tester.pumpWidget(
    Dependencias(
      catalogo: catalogo,
      progreso: progreso,
      child: const MaterialApp(home: Pintar(cuadroId: idFinal)),
    ),
  );
  await jugar(tester, const Duration(milliseconds: 500));
}

void main() {
  testWidgets('Gobi aparece en las escenas que cuenta él y no en las narradas', (tester) async {
    usarTelefono(tester);
    for (final escena in const [Escena('Hola'), Escena.narrada('Había una vez')]) {
      await tester.pumpWidget(
        Dependencias(
          catalogo: catalogo,
          progreso: await progresoNuevo(),
          child: MaterialApp(
            home: PantallaHistoria(key: UniqueKey(), escenas: [escena]),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(Gobi), escena.hablaGobi ? findsOneWidget : findsNothing);
    }
  });

  testWidgets('historia: las cajas de texto de todas las escenas miden lo mismo', (tester) async {
    usarTelefono(tester);
    final porLargo = [...introduccion]..sort((a, b) => a.texto.length - b.texto.length);
    final escenas = [porLargo.first, porLargo.last];
    await tester.pumpWidget(
      Dependencias(
        catalogo: catalogo,
        progreso: await progresoNuevo(),
        child: MaterialApp(home: PantallaHistoria(escenas: escenas)),
      ),
    );
    await tester.pump();
    final caja = find.byKey(const Key('caja-escena'));
    final corta = tester.getRect(caja);
    await tester.tap(find.text(Textos.siguiente));
    await tester.pumpAndSettle();
    final larga = tester.getRect(caja);
    expect(larga.size, corta.size);
    expect(larga.top, corta.top);
    // Con tope: no pasa del 40 % del alto; lo que no entra se desplaza.
    expect(larga.height, lessThanOrEqualTo(tester.getSize(find.byType(PageView)).height * 0.4));
  });

  testWidgets('historia: si entra, la escena más larga se lee entera sin desplazar', (
    tester,
  ) async {
    usarTelefono(tester);
    const larga = Escena.narrada(
      'Una frase bastante más larga, que ocupa varias líneas en la caja.',
    );
    await tester.pumpWidget(
      Dependencias(
        catalogo: catalogo,
        progreso: await progresoNuevo(),
        child: const MaterialApp(
          home: PantallaHistoria(
            escenas: [
              Escena.narrada('Hola', titulo: 'Título'),
              larga,
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final caja = find.byKey(const Key('caja-escena'));
    expect(tester.getTopLeft(find.text('Título')).dy - tester.getTopLeft(caja).dy, 14);
    await tester.tap(find.text(Textos.siguiente));
    await tester.pumpAndSettle();
    final desplazable = tester.state<ScrollableState>(
      find.descendant(of: caja, matching: find.byType(Scrollable)),
    );
    expect(desplazable.position.maxScrollExtent, 0);
    expect(tester.getTopLeft(find.text(larga.texto)).dy - tester.getTopLeft(caja).dy, 14);
  });

  testWidgets('índice de la historia: los capítulos cerrados muestran su nivel y no se abren', (
    tester,
  ) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    await tester.pumpWidget(
      Dependencias(
        catalogo: catalogo,
        progreso: progreso,
        child: const MaterialApp(home: IndiceHistoria()),
      ),
    );
    await tester.pump();
    expect(find.text('???'), findsNothing);
    final titulo = progreso.texto(capitulosDeNivel[2]!.first.titulo!);
    final cerrado = find.textContaining(titulo);
    await tester.scrollUntilVisible(cerrado, 100);
    expect(find.text(Textos.capituloCerrado(2)), findsOneWidget);
    await tester.tap(cerrado);
    await tester.pumpAndSettle();
    expect(find.byType(PantallaHistoria), findsNothing);
  });

  testWidgets('final: aparece en la galería recién con toda la historia terminada', (tester) async {
    final boton = find.byKey(const Key('final'));
    for (final (progreso, aparece) in [
      (await progresoNuevo(), false),
      (await progresoConHistoriaCompleta(), true),
    ]) {
      usarTelefono(tester);
      await tester.pumpWidget(App(key: UniqueKey(), catalogo: catalogo, progreso: progreso));
      await tester.pumpAndSettle();
      await entrarALaHistoria(tester);
      expect(boton, aparece ? findsOneWidget : findsNothing);
    }
  });

  testWidgets('final: la garra deja todo gris, apaga lo pintado y se gana pintando todo', (
    tester,
  ) async {
    final progreso = await progresoConHistoriaCompleta();
    final plumas = progreso.plumas;
    final cuadro = catalogo.obtener(idFinal)!;
    await abrirFinal(tester, progreso);
    expect(find.text(Textos.finalBarrido), findsOneWidget);
    await jugar(tester, RitmoGarra.barrido);
    expect(find.text(Textos.finalConsigna), findsOneWidget);
    expect(find.text(Textos.conColor(0)), findsOneWidget);

    final primerColor = cuadro.paleta.first.numero;
    final primeras = [
      for (final r in cuadro.regiones)
        if (r.numero != primerColor) r.id,
    ];
    progreso.pintarRegiones(idFinal, primeras);
    await jugar(tester, RitmoGarra.demoraInicial + const Duration(seconds: 1));
    expect(progreso.de(idFinal)!.pintadas.length, lessThan(primeras.length));

    await terminarTocando(tester, progreso, idFinal, cuadro, numero: primerColor);
    expect(progreso.de(idFinal)!.terminado, isTrue);
    expect(progreso.plumas, plumas + ReglasPlumas.porFinal);
    // La garra ya no está y lo terminado no se apaga.
    expect(find.byKey(const Key('garra')), findsNothing);
    await tester.pumpAndSettle();
    expect(progreso.de(idFinal)!.pintadas, hasLength(cuadro.regiones.length));
    await tester.pumpAndSettle();
    expect(progreso.capitulosVistos, contains(idCapituloFinal));
    expect(find.text(capituloFinal.first.titulo!), findsOneWidget);
  });

  testWidgets('final: capítulo, agradecimiento según el género, créditos y portada a color', (
    tester,
  ) async {
    usarTelefono(tester);
    final progreso = await progresoConHistoriaCompleta();
    progreso.elegirGenero(Genero.chica);
    final cuadro = catalogo.obtener(idFinal)!;
    final primerColor = cuadro.paleta.first.numero;
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    progreso.pintarRegiones(idFinal, [cuadro.regiones.last.id]); // sin barrido
    await entrarALaHistoria(tester);
    await tester.tap(find.byKey(const Key('final')));
    await jugar(tester, const Duration(seconds: 1));
    await terminarTocando(tester, progreso, idFinal, cuadro, numero: primerColor);
    await tester.pumpAndSettle();
    while (find.text('Siguiente').evaluate().isNotEmpty) {
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Seguir'));
    await jugar(tester, const Duration(seconds: 1));
    expect(find.textContaining('sos nuestra heroína'), findsWidgets);
    double altura() => tester.getTopLeft(find.text(Textos.ideaOriginal).first).dy;
    final antes = altura();
    await jugar(tester, const Duration(seconds: 2));
    expect(altura(), lessThan(antes)); // va subiendo
    // Al terminar de subir, sigue solo con los créditos.
    await tester.pumpAndSettle();
    expect(find.text(creditosSubtitulo), findsOneWidget);
    await tester.pump(Creditos.espera);
    await tester.pumpAndSettle();
    expect(find.text(creditosSubtitulo), findsNothing);
    expect(find.text(Textos.modoHistoria), findsOneWidget);
    final filtro = tester.widget<ColorFiltered>(find.byType(ColorFiltered).first);
    expect(filtro.colorFilter, ColorFilter.matrix(matrizSaturacion(1)));
  });

  testWidgets('final: al volver a una partida empezada no hay barrido', (tester) async {
    final progreso = await progresoConHistoriaCompleta();
    final cuadro = catalogo.obtener(idFinal)!;
    progreso.pintarRegiones(idFinal, [for (final r in cuadro.regiones.take(40)) r.id]);
    await abrirFinal(tester, progreso);
    expect(find.text(Textos.finalBarrido), findsNothing);
    expect(find.byKey(const Key('garra')), findsOneWidget);
    expect(progreso.de(idFinal)!.pintadas, hasLength(40));
  });

  testWidgets('final: un toque saltea el barrido, sin pintar nada', (tester) async {
    final progreso = await progresoConHistoriaCompleta();
    await abrirFinal(tester, progreso);
    await tester.tapAt(tester.getCenter(find.byType(InteractiveViewer)));
    await jugar(tester, const Duration(milliseconds: 500));
    expect(find.text(Textos.finalConsigna), findsOneWidget);
    expect(progreso.de(idFinal), isNull);
  });

  testWidgets('intro: el mapa se apaga y aparece el título en dos tiempos', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo(introVista: false);
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    double opacidad(String texto) => tester
        .widget<Opacity>(
          find.ancestor(of: find.text(texto).last, matching: find.byType(Opacity)).first,
        )
        .opacity;
    // Al principio, a color y sin título.
    expect(opacidad('Gramonia...'), 0);
    await tester.pump(
      Duration(milliseconds: ((Intro.inicioGramonia + Intro.aparicion) * 1000).round()),
    );
    // Ya en gris: "Gramonia…" sí, "Color" todavía no.
    expect(opacidad('Gramonia...'), closeTo(1, 1e-6));
    expect(opacidad('a Color'), 0);
    await tester.pumpAndSettle();
    expect(opacidad('a Color'), closeTo(1, 1e-6));
    expect(find.text('Modo historia'), findsOneWidget);
    expect(find.text('Modo libre'), findsOneWidget);
    expect(find.text('Créditos'), findsOneWidget);
  });

  testWidgets('primera vez: el modo historia cuenta la historia, pregunta el género y '
      'arranca el tutorial, que se puede saltear', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo(introVista: false);
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pump(const Duration(milliseconds: 500));
    // Tocar durante la animación la saltea: título y botones de una.
    await tester.tapAt(const Offset(180, 700));
    await tester.pump();
    await entrarALaHistoria(tester);
    expect(find.text('Saltar'), findsOneWidget); // la historia de Gobi
    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle();
    expect(progreso.introVista, isTrue);
    expect(find.text('¿Cómo te llamás?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('genero-chica')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('perfil-listo')));
    await tester.pumpAndSettle();
    expect(progreso.genero, isNull); // falta el nombre: no se guardó nada
    await tester.enterText(find.byKey(const Key('nombre')), '  Regi  ');
    await tester.pump();
    await tester.tap(find.byKey(const Key('perfil-listo')));
    await tester.pumpAndSettle();
    expect((progreso.nombre, progreso.genero), ('Regi', Genero.chica));
    expect(find.byType(Pintar), findsOneWidget);
    expect(find.text('Elegí un color de la paleta de abajo.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('saltar-tutorial')));
    await tester.pumpAndSettle();
    expect(find.text('Nivel 1'), findsWidgets); // la galería
    expect((progreso.tutorialPasado, progreso.tutorialPremiado), (true, false));
    expect(progreso.plumas, ReglasPlumas.porDia);
    expect(find.text('Hacer el tutorial'), findsOneWidget);
    expect(find.text('La primera vez que lo terminás, ganás 20 plumas.'), findsOneWidget);
  });

  testWidgets('con el tutorial pasado, el modo historia abre la galería; la flecha vuelve '
      'a la portada', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    expect(find.text('Nivel 1'), findsWidgets);
    await tester.tap(find.text('Portada'));
    await tester.pumpAndSettle();
    expect(find.text('Modo historia'), findsOneWidget);
    await tester.tap(find.text('Modo libre'));
    await tester.pumpAndSettle();
    expect(find.text('Modo libre'), findsOneWidget); // el título
    await tester.tap(find.byKey(const Key('volver-a-portada')));
    await tester.pumpAndSettle();
    expect(find.text('Modo historia'), findsOneWidget);
  });

  testWidgets('tutorial: pasos obligatorios en orden, lupa y bomba gratis, y al terminar '
      'nivel 1, sus plumas y el regalo inicial', (tester) async {
    final progreso = await progresoNuevo(tutorialPasado: false);
    progreso.reclamarRecompensaDiaria();
    await abrirPintar(tester, progreso, idTutorial);
    final cuadro = catalogo.obtener(idTutorial)!;
    expect(find.text('Elegí un color de la paleta de abajo.'), findsOneWidget);

    // Paso 1: antes de elegir color, ni el dibujo ni la bomba responden.
    final r = regionVisible(tester, cuadro);
    await tester.tap(find.byKey(const Key('bomba')));
    await tester.pump();
    expect(find.text('Tocá el dibujo donde quieras tirar la bomba de color.'), findsNothing);
    await tester.tap(find.byKey(Key('color-${r.numero}')));
    await tester.pump();
    expect(find.textContaining('hasta pintarlas todas'), findsOneWidget);

    // Paso 2: la lupa todavía no responde; se pinta hasta completar el color.
    await tester.tap(find.byKey(const Key('lupa')));
    await tester.pump();
    expect(find.text('Tocá un color y la lupa te muestra una parte que falta.'), findsNothing);
    progreso.pintarRegiones(idTutorial, [
      for (final o in cuadro.regiones)
        if (o.numero == r.numero && o.id != r.id) o.id,
    ]);
    await tester.pump();
    await tester.tapAt(enPantalla(tester, cuadro, r.etiqueta));
    await tester.pump();
    expect(find.textContaining('Tocá la lupa (se enciende)'), findsOneWidget);

    // Paso 3: pintar no vale; la lupa se enciende y se usa tocando un color.
    final pintadasAntes = progreso.de(idTutorial)!.pintadas.length;
    final otra = regionVisible(tester, cuadro, sin: progreso.de(idTutorial)!.pintadas.toSet());
    await tester.tap(find.byKey(Key('color-${otra.numero}')));
    await tester.pump();
    await tester.tapAt(enPantalla(tester, cuadro, otra.etiqueta));
    await tester.pump();
    expect(progreso.de(idTutorial)!.pintadas, hasLength(pintadasAntes));
    await tester.tap(find.byKey(const Key('lupa')));
    await tester.pump();
    expect(find.text('Tocá un color y la lupa te muestra una parte que falta.'), findsOneWidget);
    // Un color completo no gasta la lupa: sigue encendida.
    await tester.tap(find.byKey(Key('color-${r.numero}')));
    await tester.pump();
    expect(find.text('Tocá un color y la lupa te muestra una parte que falta.'), findsOneWidget);
    await tester.tap(find.byKey(Key('color-${otra.numero}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ahora la bomba de color'), findsOneWidget);
    await tester.tap(find.byKey(const Key('encuadrar')));
    await tester.pumpAndSettle();

    // Paso 4: la bomba se enciende, se apaga y se vuelve a encender; después, al dibujo.
    await tester.tap(find.byKey(const Key('bomba')));
    await tester.pump();
    expect(find.text('Tocá el dibujo donde quieras tirar la bomba de color.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('bomba')));
    await tester.pump();
    expect(find.text('Tocá el dibujo donde quieras tirar la bomba de color.'), findsNothing);
    await tester.tap(find.byKey(const Key('bomba')));
    await tester.pump();
    final pendiente = regionVisible(tester, cuadro, sin: progreso.de(idTutorial)!.pintadas.toSet());
    await tester.tapAt(enPantalla(tester, cuadro, pendiente.etiqueta));
    await tester.pump();
    expect(find.text('¡Muy bien! Terminá de pintar el Árbol.'), findsOneWidget);
    expect(inventario(progreso), {Herramienta.lupa: 0, Herramienta.bomba: 0});
    await tester.pump(const Duration(seconds: 4)); // se apaga el destacado de la lupa
    tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger)).removeCurrentSnackBar();
    await tester.pumpAndSettle();

    await terminarTocando(tester, progreso, idTutorial, cuadro);
    expect(progreso.de(idTutorial)!.terminado, isTrue);
    expect((progreso.tutorialPasado, progreso.tutorialPremiado), (true, true));
    expect(progreso.plumas, ReglasPlumas.porDia + ReglasPlumas.porTutorial);
    expect(inventario(progreso), herramientasIniciales);
    expect(find.text('¡Llegaste al nivel 1!'), findsOneWidget);
    expect(find.text(' +${ReglasPlumas.porTutorial} plumas del Rocanón'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.byKey(const Key('saltear')));
    await tester.pumpAndSettle();
    expect(find.text('¡Nivel 1!'), findsOneWidget);
    expect(find.textContaining('¡Ya sabés pintar, Regi!'), findsOneWidget);
    await tester.tap(find.text('Seguir'));
    await tester.pumpAndSettle();
    expect(find.text('¡A la historia!'), findsOneWidget);
    expect(progreso.capitulosVistos, {'nivel-0'});
  });

  testWidgets('tutorial: volver a hacerlo desde la galería ya no da premio', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    progreso.reclamarRecompensaDiaria();
    final cuadro = catalogo.obtener(idTutorial)!;
    progreso.pintarRegiones(idTutorial, [for (final r in cuadro.regiones) r.id]);
    progreso.marcarCompletado(idTutorial);
    progreso.terminarTutorial();
    final plumas = progreso.plumas;
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    await tester.tap(find.text('Volver a hacer'));
    await tester.pumpAndSettle();
    expect(find.text('0% con color'), findsOneWidget);
    await terminarTocando(tester, progreso, idTutorial, cuadro);
    expect(progreso.de(idTutorial)!.terminado, isTrue);
    expect(progreso.plumas, plumas);
    expect(find.text('¡Muy bien! Ya te acordás de todo.'), findsOneWidget);
    expect(find.textContaining('Llegaste'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.byKey(const Key('saltear')));
    await tester.pumpAndSettle();
  });

  testWidgets('galería por lugares: el primero abierto, el siguiente bloqueado', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    expect(find.text('Árbol Mágico'), findsOneWidget);
    expect(find.text('Nivel 1'), findsWidgets); // el actual y el encabezado
    expect(find.text('0 de 3 obras para llegar al nivel 2'), findsOneWidget);
    expect(
      find.text('Se desbloquea al terminar el nivel anterior', skipOffstage: false),
      findsWidgets,
    );
    await tester.scrollUntilVisible(
      find.text('El hormiguero del árbol'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('El hormiguero del árbol'));
    await tester.pumpAndSettle();
    expect(find.byType(Pintar), findsNothing);
    await tester.scrollUntilVisible(
      find.text('El nido del Rocanón'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('El nido del Rocanón'));
    await tester.pumpAndSettle();
    expect(find.byType(Pintar), findsOneWidget);
  });

  testWidgets('galería: las Islas Arcoíris van juntas en una fila, sin el nombre de cada isla', (
    tester,
  ) async {
    usarTelefono(tester);
    await tester.pumpWidget(App(catalogo: catalogo, progreso: await progresoNuevo()));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    final titulo = find.text('Nivel 7 · Islas Arcoíris');
    await tester.scrollUntilVisible(titulo, 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(titulo, findsOneWidget);
    expect(find.text('Isla Roja', skipOffstage: false), findsNothing);
    expect(find.text('0/7', skipOffstage: false), findsOneWidget);
  });

  testWidgets('arranca con el color 1 y el toque perdona un dedo que cae al costado', (
    tester,
  ) async {
    final progreso = await progresoNuevo();
    await abrirPintar(tester, progreso, 'nido-de-rocanon');
    final cuadro = catalogo.obtener('nido-de-rocanon')!;
    final r = regionVisible(tester, cuadro, numero: 1);
    // Desde el número, avanzar hacia la derecha hasta salir de la región…
    var x = r.etiqueta.x;
    while (regionEnPunto(cuadro, Punto(x, r.etiqueta.y))?.id == r.id) {
      x += 0.1;
    }
    // …y tocar 6 puntos de pantalla más afuera (dentro de la tolerancia de 14).
    final afuera = enPantalla(tester, cuadro, Punto(x, r.etiqueta.y)) + const Offset(6, 0);
    expect(regionEnPunto(cuadro, Punto(x + 0.5, r.etiqueta.y))?.numero, isNot(1));
    await tester.tapAt(afuera);
    await tester.pump();
    final pintadas = progreso.de(cuadro.id)?.pintadas ?? const <String>[];
    // Puede haber tomado esa u otra región del color 1 igual de cerca: lo
    // importante es que pintó una del color elegido.
    expect(pintadas, hasLength(1));
    expect(cuadro.regiones.firstWhere((x) => x.id == pintadas.single).numero, 1);
  });

  testWidgets('el color se expande con movimiento desde el toque', (tester) async {
    final progreso = await progresoNuevo();
    await abrirPintar(tester, progreso, 'nido-de-rocanon');
    final cuadro = catalogo.obtener('nido-de-rocanon')!;
    final r = regionVisible(tester, cuadro, numero: 1);
    PintorCuadro pintor() =>
        tester.widget<CustomPaint>(find.byKey(const Key('lienzo'))).painter! as PintorCuadro;

    await tester.tapAt(enPantalla(tester, cuadro, r.etiqueta));
    await tester.pump(); // registra el toque
    await tester.pump(const Duration(milliseconds: 100));
    // A mitad de camino: pintada en el progreso, pero todavía llenándose.
    expect(progreso.de(cuadro.id)!.pintadas, [r.id]);
    final anim = pintor().animaciones[r.id];
    expect(anim, isNotNull);
    expect(anim!.origen.x, closeTo(r.etiqueta.x, 0.5)); // nace donde se tocó
    expect(
      avanceAnimacion(pintor().reloj!.value, anim.inicio, anim.duracion),
      inExclusiveRange(0, 1),
    );

    await tester.pumpAndSettle();
    expect(pintor().animaciones, isEmpty); // terminó de llenarse
  });

  testWidgets('un color equivocado no pinta', (tester) async {
    final progreso = await progresoNuevo();
    await abrirPintar(tester, progreso, 'nido-de-rocanon');
    final cuadro = catalogo.obtener('nido-de-rocanon')!;
    final r = regionVisible(tester, cuadro, numero: 2);
    // Color 1 elegido; se toca justo en el número de una región del 2.
    await tester.tapAt(enPantalla(tester, cuadro, r.etiqueta));
    await tester.pump();
    final pintadas = progreso.de(cuadro.id)?.pintadas ?? const <String>[];
    expect(pintadas, isNot(contains(r.id)));
  });

  testWidgets('la bomba se enciende y se apaga; encendida, pinta varias regiones y gasta una', (
    tester,
  ) async {
    final progreso = await progresoNuevo();
    final bombas = progreso.cantidad(Herramienta.bomba);
    await abrirPintar(tester, progreso, 'nido-de-rocanon');
    final cuadro = catalogo.obtener('nido-de-rocanon')!;
    expect(
      find.descendant(of: find.byKey(const Key('bomba')), matching: find.text('$bombas')),
      findsOne,
    );
    await tester.tap(find.byKey(const Key('bomba')));
    await tester.pump();
    expect(find.textContaining('tirar la bomba'), findsOneWidget);
    await tester.tap(find.byKey(const Key('bomba'))); // se apaga sin gastar
    await tester.pump();
    expect(find.textContaining('tirar la bomba'), findsNothing);
    await tester.tapAt(areaVisible(tester).center);
    await tester.pump();
    expect(progreso.cantidad(Herramienta.bomba), bombas);
    await tester.tap(find.byKey(const Key('bomba')));
    await tester.pump();
    await tester.tapAt(areaVisible(tester).center);
    await tester.pump();
    expect(progreso.de(cuadro.id)!.pintadas.length, greaterThan(1));
    expect(find.textContaining('tirar la bomba'), findsNothing);
    expect(progreso.cantidad(Herramienta.bomba), bombas - 1);
    while (progreso.usar(Herramienta.bomba)) {}
    await tester.pump();
    await tester.tap(find.byKey(const Key('bomba')));
    await tester.pump();
    expect(find.textContaining('tirar la bomba'), findsNothing);
    expect(find.text('No te quedan bombas. Conseguí más en la Tienda.'), findsOneWidget);
  });

  testWidgets('la lupa se enciende y, al tocar un color, acerca la vista a una parte que falta', (
    tester,
  ) async {
    final progreso = await progresoNuevo();
    final lupas = progreso.cantidad(Herramienta.lupa);
    await abrirPintar(tester, progreso, 'nido-de-rocanon');
    final antes = tester.getRect(find.byKey(const Key('lienzo')));
    await tester.tap(find.byKey(const Key('lupa')));
    await tester.pump();
    expect(find.text('Tocá un color y la lupa te muestra una parte que falta.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lupa')));
    await tester.pump();
    expect(find.text('Tocá un color y la lupa te muestra una parte que falta.'), findsNothing);
    expect(progreso.cantidad(Herramienta.lupa), lupas);
    await tester.tap(find.byKey(const Key('lupa')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('color-2')));
    await tester.pumpAndSettle();
    final despues = tester.getRect(find.byKey(const Key('lienzo')));
    expect(despues.width, greaterThan(antes.width)); // hizo zoom
    await tester.tap(find.byKey(const Key('encuadrar')));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const Key('lienzo'))).width, closeTo(antes.width, 0.5));
    expect(progreso.cantidad(Herramienta.lupa), lupas - 1);
    expect(find.text('Tocá un color y la lupa te muestra una parte que falta.'), findsNothing);
    await tester.pump(const Duration(seconds: 4)); // se apaga el destacado
  });

  testWidgets('terminar la última obra del Árbol: festejo, plumas y capítulo del nivel', (
    tester,
  ) async {
    final progreso = await progresoNuevo();
    for (final id in biomas.first.cuadroIds.where((id) => id != 'nido-de-rocanon')) {
      final c = catalogo.obtener(id)!;
      progreso.pintarRegiones(id, [for (final r in c.regiones) r.id]);
      progreso.marcarCompletado(id);
    }

    final nido = catalogo.obtener('nido-de-rocanon')!;
    await abrirPintar(tester, progreso, nido.id);
    final ultima = regionVisible(tester, nido);
    progreso.pintarRegiones(nido.id, [
      for (final r in nido.regiones)
        if (r.id != ultima.id) r.id,
    ]);
    await tester.pump();
    await tester.tap(find.byKey(Key('color-${ultima.numero}')));
    await tester.pump();
    await tester.tapAt(enPantalla(tester, nido, ultima.etiqueta));
    await tester.pump();

    expect(progreso.de(nido.id)!.terminado, isTrue);
    // Última obra del Árbol: se completa el nivel 1 y se pasa al 2.
    const ganadas = ReglasPlumas.porObra + ReglasPlumas.porNivel;
    expect(progreso.plumas, ganadas);
    expect(find.text(' +$ganadas plumas del Rocanón'), findsOneWidget);
    expect(find.text('¡Llegaste al nivel 2!'), findsOneWidget);
    expect(find.text('Destapaste una parte del Árbol Mágico.'), findsOneWidget);

    // Festejo con confeti; el capítulo espera a que termine.
    expect(find.byType(Festejo), findsOneWidget);
    expect(find.text('¡Terminaste!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('¡Nivel 2!'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.byType(Festejo), findsNothing);
    expect(find.text('Así lo pintaste'), findsOneWidget);
    expect(find.text('¡Nivel 2!'), findsNothing);
    await tester.tap(find.byKey(const Key('saltear')));
    await tester.pumpAndSettle();
    // Primero, el lugar que recuperó el color.
    expect(find.text(Textos.volvioElColor), findsWidgets);
    expect(find.text(biomas.first.descripcion), findsOneWidget);
    expect(find.text('¡Nivel 2!'), findsNothing);
    await tester.tap(find.byKey(const Key('zona-seguir')));
    await tester.pumpAndSettle();
    // Gobi habla solo al completar el nivel (no hay capítulo del lugar).
    expect(find.text('¡Nivel 2!'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mututu anda cerca'), findsOneWidget);
    expect(progreso.capitulosVistos, {'nivel-1'});
  });

  testWidgets('Mis obras: en progreso y terminadas, y se pueden retomar', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    final nido = catalogo.obtener('nido-de-rocanon')!;
    progreso.pintarRegion(nido.id, nido.regiones.first.id);
    final hormiguero = catalogo.obtener('hormiguero-del-arbol')!;
    progreso.pintarRegiones(hormiguero.id, [for (final r in hormiguero.regiones) r.id]);
    progreso.marcarCompletado(hormiguero.id);

    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    await tester.tap(find.text('Mis obras').last);
    await tester.pumpAndSettle();

    expect(find.text('En progreso (1)'), findsOneWidget);
    expect(find.text('Terminadas (1)'), findsOneWidget);
    final pct = porcentaje(1, nido.regiones.length);
    expect(find.bySemanticsLabel('${nido.meta.titulo}, $pct%'), findsOneWidget);
    expect(find.bySemanticsLabel('${hormiguero.meta.titulo}, terminada'), findsOneWidget);
    expect(find.text('Ver cómo lo pinté'), findsOneWidget); // solo en la terminada

    await tester.tap(find.bySemanticsLabel('${nido.meta.titulo}, $pct%'));
    await tester.pumpAndSettle();
    expect(find.text('$pct% con color'), findsOneWidget);
  });

  testWidgets('el mapa lista los lugares con su estado', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    await tester.tap(find.text('Mapa'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('0 de ${biomas.first.piezas.length} partes recuperadas'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('0 de ${biomas.first.piezas.length} partes recuperadas'), findsOneWidget);
  });

  testWidgets('créditos desde la portada y desde el menú', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    // En la portada, "Créditos" es solo texto (un enlace), sin botón.
    expect(find.byKey(const Key('enlace-creditos')), findsOneWidget);
    expect(
      find.ancestor(of: find.text('Créditos'), matching: find.byType(TextButton)),
      findsNothing,
    );
    await tester.tap(find.text('Créditos'));
    await tester.pumpAndSettle();
    // Los créditos comunes (gramonia_core), con las líneas de este juego.
    expect(find.byType(CreditsScreen), findsOneWidget);
    expect(find.text('Gramonia a Color'), findsWidgets);
    expect(find.text(creditosHistoria), findsOneWidget);
    expect(find.text(creditosIA), findsOneWidget);
    expect(find.text('Ícono de la manito: Magnific'), findsOneWidget);
    expect(find.text(creditosLicencias), findsOneWidget);
    final abiertos = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('gramonia/enlaces'),
      (llamada) async {
        abiertos.add(llamada.arguments);
        return true;
      },
    );
    await tester.tap(find.text(creditosBlogBoton));
    await tester.pumpAndSettle();
    expect(abiertos, [
      {'url': 'https://cuentosdegramonia.substack.com/'},
    ]);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créditos'));
    await tester.pumpAndSettle();
    expect(find.text('Colaboración Código: Claude'), findsOneWidget);
  });

  testWidgets('privacidad desde la portada: la política entera y el enlace a la web', (
    tester,
  ) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('enlace-privacidad')));
    await tester.pumpAndSettle();
    expect(find.text(Textos.privacidadTitulo), findsWidgets);
    for (final (titulo, _) in Textos.privacidadSecciones) {
      expect(find.text(titulo), findsOneWidget);
    }
    final abiertos = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('gramonia/enlaces'),
      (llamada) async {
        abiertos.add(llamada.arguments);
        return true;
      },
    );
    final enlace = find.byKey(const Key('enlace-privacidad-web'));
    await tester.scrollUntilVisible(enlace, 300);
    await tester.tap(enlace);
    await tester.pumpAndSettle();
    expect(abiertos, [
      {'url': Textos.privacidadUrl},
    ]);
  });

  testWidgets('timelapse: termina solo y se puede volver a ver desde el panel final', (
    tester,
  ) async {
    final progreso = await progresoNuevo();
    final nido = catalogo.obtener('nido-de-rocanon')!;
    progreso.pintarRegiones(nido.id, [for (final r in nido.regiones.reversed) r.id]);
    progreso.marcarCompletado(nido.id);
    await abrirPintar(tester, progreso, nido.id);
    await tester.tap(find.text('Ver cómo lo pinté'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Así lo pintaste'), findsOneWidget);
    // "Repetir" la vuelve a empezar: casi al final, se reinicia y sigue en pantalla.
    await tester.pump(Timelapse.maximo - const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const Key('repetir')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Así lo pintaste'), findsOneWidget);
    await tester.pump(Timelapse.maximo);
    await tester.pumpAndSettle();
    expect(find.text('Así lo pintaste'), findsNothing); // volvió solo
    expect(find.byType(Pintar), findsOneWidget);
  });

  testWidgets(
    'modo libre: elegir dibujo y dificultad, pintar con las plumas de la dificultad y sin piezas',
    (tester) async {
      usarTelefono(tester);
      final progreso = await progresoNuevo();
      // Una obra de la historia ya coloreada; el nido, todavía no.
      final copa = catalogo.obtener('arbol-magico-de-noche')!;
      progreso.pintarRegiones(copa.id, [for (final r in copa.regiones) r.id]);
      progreso.marcarCompletado(copa.id);
      await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modo libre'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('El Árbol Mágico de noche'), findsOneWidget);
      expect(find.bySemanticsLabel('El nido del Rocanón'), findsNothing);
      expect(find.bySemanticsLabel('La casa de la abuelita'), findsNothing);
      await tester.scrollUntilVisible(find.bySemanticsLabel('El petirrojo'), 300);

      await tester.tap(find.bySemanticsLabel('El petirrojo'));
      await tester.pumpAndSettle();
      expect(find.text('¿Qué tan difícil lo querés?'), findsOneWidget);
      final (facil, dificil) = (catalogo.dificultades.first, catalogo.dificultades.last);
      Finder plumasDe(Dificultad d) => find.descendant(
        of: find.byKey(Key('plumas-${d.id}')),
        matching: find.text('+${d.plumas}'),
      );
      expect(plumasDe(facil), findsOneWidget);
      final hoja = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(plumasDe(dificil), 200, scrollable: hoja);
      expect(plumasDe(dificil), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(Key('dificultad-${facil.id}')),
        -200,
        scrollable: hoja,
      );
      await tester.tap(find.byKey(Key('dificultad-${facil.id}')));
      await tester.pumpAndSettle();
      expect(find.text('El petirrojo · ${facil.nombre}'), findsOneWidget);
      final clave = idVariante('el-petirrojo', facil.id);
      final v = catalogo.obtener(clave)!;
      for (final c in v.paleta) {
        expect(find.byKey(Key('color-${c.numero}')), findsOneWidget);
      }
      expect(find.byKey(Key('color-${v.paleta.length + 1}')), findsNothing);

      final ultima = regionVisible(tester, v);
      progreso.pintarRegiones(clave, [
        for (final r in v.regiones)
          if (r.id != ultima.id) r.id,
      ]);
      await tester.pump();
      await tester.tap(find.byKey(Key('color-${ultima.numero}')));
      await tester.pump();
      await tester.tapAt(enPantalla(tester, v, ultima.etiqueta));
      await tester.pump();
      expect(progreso.de(clave)!.terminado, isTrue);
      expect(find.byType(Festejo), findsOneWidget);
      expect(progreso.plumas, ReglasPlumas.porDia + facil.plumas);
      expect(find.text(' +${facil.plumas} plumas del Rocanón'), findsOneWidget);
      expect(progreso.completados.contains('el-petirrojo'), isFalse); // no es de la historia
      expect(find.text('¡Obra terminada! Quedó hermosa.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.tap(find.byKey(const Key('saltear')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Elegir otro dibujo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('volver-a-portada')));
      await tester.pumpAndSettle();
      await entrarALaHistoria(tester);
      await tester.tap(find.text('Mis obras').last);
      await tester.pumpAndSettle();
      expect(find.text('Modo libre · ${facil.nombre}'), findsOneWidget);
    },
  );

  testWidgets('rehacer en Mis obras: otra dificultad, en blanco y sin perder el desbloqueo', (
    tester,
  ) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    progreso.reclamarRecompensaDiaria(); // sin el aviso de plumas tapando botones
    final arbol = biomas.first.cuadroIds.toList();
    for (final id in arbol) {
      final c = catalogo.obtener(id)!;
      progreso.pintarRegiones(id, [for (final r in c.regiones) r.id]);
      progreso.marcarCompletado(id);
    }
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    await tester.tap(find.text('Mis obras').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('rehacer-nido-de-rocanon')),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    // Centrado, para que no quede debajo de la barra de navegación.
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('rehacer-nido-de-rocanon'))),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rehacer-nido-de-rocanon')));
    await tester.pumpAndSettle();
    expect(find.text('¿En qué dificultad la volvés a pintar?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dificultad-facil')));
    await tester.pumpAndSettle();

    // Se pinta la variante Fácil, en blanco; el Bosque sigue desbloqueado.
    expect(find.text('El nido del Rocanón · Fácil'), findsOneWidget);
    expect(find.text('0% con color'), findsOneWidget);
    expect(find.byKey(const Key('color-6')), findsOneWidget);
    expect(find.byKey(const Key('color-7')), findsNothing);
    final obra = progreso.de('nido-de-rocanon')!;
    expect((obra.terminado, obra.dificultad), (false, 'facil'));
    expect(progreso.completados, containsAll(arbol));
    expect(estadoBiomas(biomas, progreso.completados)[1].accesible, isTrue);

    // Terminarla de nuevo: festejo, pero sin plumas extra ni pieza nueva.
    final v = catalogo.obtener('nido-de-rocanon--facil')!;
    final plumas = progreso.plumas;
    final ultima = regionVisible(tester, v);
    progreso.pintarRegiones('nido-de-rocanon', [
      for (final r in v.regiones)
        if (r.id != ultima.id) r.id,
    ]);
    await tester.pump();
    await tester.tap(find.byKey(Key('color-${ultima.numero}')));
    await tester.pump();
    await tester.tapAt(enPantalla(tester, v, ultima.etiqueta));
    await tester.pump();
    expect(progreso.de('nido-de-rocanon')!.terminado, isTrue);
    expect(find.byType(Festejo), findsOneWidget);
    expect(progreso.plumas, plumas + ReglasPlumas.porObra); // plumas sí; pieza no
    expect(find.textContaining('Destapaste'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.byKey(const Key('saltear')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    // Vuelve a Mis obras: la rehecha, ahora la terminada más reciente, arriba.
    await tester.scrollUntilVisible(
      find.text('Rehecha · Fácil'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Rehecha · Fácil'), findsOneWidget);
  });

  testWidgets('tienda: comprar lupas y bombas con plumas', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    const lupa = Herramienta.lupa, bomba = Herramienta.bomba;
    progreso.sumarPlumas(lupa.precio + bomba.precio);
    final antes = inventario(progreso);
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    final saldo = progreso.plumas;
    await tester.tap(find.text('Tienda').last);
    await tester.pumpAndSettle();
    expect(find.text('«No explico mucho. Vendo.»'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('saldo-tienda'))).data, '$saldo');
    expect(find.byKey(const Key('tenes-lupa')), findsOneWidget);
    expect(find.text('Tenés ${antes[lupa]}'), findsWidgets);

    await tester.tap(find.byKey(const Key('comprar-bomba')));
    await tester.pumpAndSettle();
    expect(find.text('¿Comprás una bomba de color por ${bomba.precio} plumas?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cancelar-compra')));
    await tester.pumpAndSettle();
    expect(progreso.plumas, saldo);
    expect(inventario(progreso), antes);

    await tester.tap(find.byKey(const Key('comprar-bomba')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar-compra')));
    await tester.pump();
    expect(
      find.text('¡Listo! Compraste una bomba de color. Ahora tenés ${antes[bomba]! + 1}.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('comprar-lupa')));
    await tester.pumpAndSettle();
    expect(find.text('¿Comprás una lupa por ${lupa.precio} plumas?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmar-compra')));
    await tester.pumpAndSettle();
    expect(progreso.plumas, saldo - lupa.precio - bomba.precio);
    expect(inventario(progreso), {lupa: antes[lupa]! + 1, bomba: antes[bomba]! + 1});
    expect(
      tester.widget<Text>(find.byKey(const Key('tenes-lupa'))).data,
      'Tenés ${antes[lupa]! + 1}',
    );

    progreso.sumarPlumas(-progreso.plumas);
    await tester.pump();
    await tester.tap(find.byKey(const Key('comprar-lupa')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('confirmar-compra')), findsNothing);
    expect(progreso.cantidad(lupa), antes[lupa]! + 1);
    expect(find.text('Te faltan plumas. Terminá cuadros para juntar más.'), findsOneWidget);
  });

  testWidgets('al completar el nivel 1, el juego lleva a la tienda, regala 5 plumas y pide '
      'comprar una lupa', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo(tutorialTienda: false);
    progreso.reclamarRecompensaDiaria();
    progreso.sumarPlumas(-progreso.plumas); // sin plumas propias
    final arbol = biomas.first.cuadroIds.toList();
    for (final id in arbol.skip(1)) {
      final c = catalogo.obtener(id)!;
      progreso.pintarRegiones(id, [for (final r in c.regiones) r.id]);
      progreso.marcarCompletado(id);
    }
    final ultima = catalogo.obtener(arbol.first)!;
    await abrirPintar(tester, progreso, ultima.id);
    await terminarTocando(tester, progreso, ultima.id, ultima);
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.byKey(const Key('saltear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('zona-seguir')));
    await tester.pumpAndSettle();
    while (find.text('Siguiente').evaluate().isNotEmpty) {
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Seguir'));
    await tester.pumpAndSettle();
    final plumas = progreso.plumas;

    await tester.tap(find.text('¡A la tienda!'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tutorial-tienda')), findsOneWidget);
    expect(progreso.plumas, plumas + plumasTutorialTienda);
    await tester.tap(find.text('Mapa'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tutorial-tienda')), findsOneWidget);
    expect(find.text('Primero comprá la lupa (o tocá Saltar).'), findsOneWidget);
    tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger)).removeCurrentSnackBar();
    await tester.pumpAndSettle();
    final lupas = progreso.cantidad(Herramienta.lupa);
    await tester.tap(find.byKey(const Key('comprar-lupa')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar-compra')));
    await tester.pumpAndSettle();
    expect(progreso.cantidad(Herramienta.lupa), lupas + 1);
    expect(progreso.tutorialTiendaHecho, isTrue);
    expect(find.byKey(const Key('tutorial-tienda')), findsNothing);
    await tester.tap(find.text('Mapa'));
    await tester.pumpAndSettle();
    expect(find.text('Mapa de Gramonia'), findsWidgets);
  });

  group('modo libre con pestañas', () {
    Future<void> entrarAlLibre(WidgetTester tester, Progreso progreso) async {
      usarTelefono(tester);
      await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modo libre'));
      await tester.pumpAndSettle();
    }

    Finder enLaBarra(String texto) =>
        find.descendant(of: find.byType(NavigationBar), matching: find.text(texto));

    testWidgets('portada, cuadros, mis obras y tienda; mis obras muestra las guardadas', (
      tester,
    ) async {
      final progreso = await progresoNuevo();
      final nido = catalogo.obtener('nido-de-rocanon')!;
      progreso.pintarRegion(nido.id, nido.regiones.first.id);
      await entrarAlLibre(tester, progreso);
      for (final opcion in [Textos.portada, Textos.libreCuadros, Textos.misObras, Textos.tienda]) {
        expect(enLaBarra(opcion), findsOneWidget);
      }
      expect(find.byKey(const Key('icono-tienda')), findsOneWidget);

      await tester.tap(enLaBarra(Textos.misObras));
      await tester.pumpAndSettle();
      expect(find.text('En progreso (1)'), findsOneWidget);
      expect(find.widgetWithText(AppBar, Textos.misObras), findsOneWidget);

      await tester.tap(enLaBarra(Textos.portada));
      await tester.pumpAndSettle();
      expect(find.text('Modo historia'), findsOneWidget);
    });

    testWidgets('sin obras, el vacío lleva a los cuadros', (tester) async {
      await entrarAlLibre(tester, await progresoNuevo());
      await tester.tap(enLaBarra(Textos.misObras));
      await tester.pumpAndSettle();
      expect(find.text(Textos.irALaGaleria), findsNothing);
      await tester.tap(find.text(Textos.irALosCuadros));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, Textos.modoLibre), findsOneWidget);
    });

    testWidgets('en la tienda se compra una lupa con las mismas plumas', (tester) async {
      final progreso = await progresoNuevo();
      progreso.sumarPlumas(20);
      await entrarAlLibre(tester, progreso);
      final plumas = progreso.plumas;
      final lupas = progreso.cantidad(Herramienta.lupa);
      await tester.tap(enLaBarra(Textos.tienda));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('comprar-lupa')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirmar-compra')));
      await tester.pumpAndSettle();
      expect(progreso.cantidad(Herramienta.lupa), lupas + 1);
      expect(progreso.plumas, plumas - Herramienta.lupa.precio);
      expect(tester.widget<Text>(find.byKey(const Key('tenes-lupa'))).data, 'Tenés ${lupas + 1}');
    });

    testWidgets('pintando en el modo libre se gastan las mismas lupas', (tester) async {
      final progreso = await progresoNuevo();
      final clave = idVariante('el-petirrojo', 'facil');
      await catalogo.cargarVariante('el-petirrojo', 'facil');
      final lupas = progreso.cantidad(Herramienta.lupa);
      await abrirPintar(tester, progreso, clave);
      await tester.tap(find.byKey(const Key('lupa')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('color-1')));
      await tester.pumpAndSettle();
      expect(progreso.cantidad(Herramienta.lupa), lupas - 1);
      await tester.pump(const Duration(seconds: 4)); // se apaga el destacado
    });

    testWidgets('el tutorial de la tienda no aparece ni traba, y sigue pendiente en la historia', (
      tester,
    ) async {
      final progreso = await progresoNuevo(tutorialTienda: false);
      for (final id in biomas.first.cuadroIds) {
        final c = catalogo.obtener(id)!;
        progreso.pintarRegiones(id, [for (final r in c.regiones) r.id]);
        progreso.marcarCompletado(id);
      }
      progreso.sumarPlumas(20);
      await entrarAlLibre(tester, progreso);
      final plumas = progreso.plumas;
      await tester.tap(enLaBarra(Textos.tienda));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tutorial-tienda')), findsNothing);
      expect(find.text('«${Textos.tiendaFrase}»'), findsOneWidget);
      // Ni el regalo del Lobo: ese es de la historia.
      expect(progreso.plumas, plumas);
      // Comprar una lupa acá no da por hecho el tutorial de la historia.
      await tester.tap(find.byKey(const Key('comprar-lupa')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirmar-compra')));
      await tester.pumpAndSettle();
      expect(progreso.tutorialTiendaHecho, isFalse);
      await tester.tap(enLaBarra(Textos.misObras));
      await tester.pumpAndSettle();
      expect(find.text('Terminadas (${biomas.first.cuadroIds.length})'), findsOneWidget);

      await tester.tap(enLaBarra(Textos.portada));
      await tester.pumpAndSettle();
      await entrarALaHistoria(tester);
      expect(find.byKey(const Key('tutorial-tienda')), findsOneWidget);
      expect(progreso.plumas, plumas - Herramienta.lupa.precio + plumasTutorialTienda);
    });
  });

  testWidgets('el tutorial de la tienda se puede saltear (sin la lupa)', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo(tutorialTienda: false);
    progreso.reclamarRecompensaDiaria();
    for (final id in biomas.first.cuadroIds) {
      final c = catalogo.obtener(id)!;
      progreso.pintarRegiones(id, [for (final r in c.regiones) r.id]);
      progreso.marcarCompletado(id);
    }
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    expect(find.byKey(const Key('tutorial-tienda')), findsOneWidget);
    final lupas = progreso.cantidad(Herramienta.lupa);
    await tester.tap(find.byKey(const Key('saltar-tutorial-tienda')));
    await tester.pumpAndSettle();
    expect(progreso.tutorialTiendaHecho, isTrue);
    expect(progreso.cantidad(Herramienta.lupa), lupas);
    expect(find.byKey(const Key('tutorial-tienda')), findsNothing);
  });

  testWidgets('una obra que no completa el nivel da solo las plumas del cuadro', (tester) async {
    final progreso = await progresoNuevo();
    final primera = biomas.first.cuadroIds.first;
    await abrirPintar(tester, progreso, primera);
    await terminarTocando(tester, progreso, primera, catalogo.obtener(primera)!);
    expect(progreso.de(primera)!.terminado, isTrue);
    expect(progreso.plumas, ReglasPlumas.porObra);
    expect(find.textContaining('Llegaste'), findsNothing);
    await tester.pump(const Duration(seconds: 4)); // termina el festejo
    await tester.tap(find.byKey(const Key('saltear')));
    await tester.pumpAndSettle();
  });

  testWidgets('el perfil se puede editar desde el menú y desde la portada', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mi perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Regi'), findsOneWidget); // lo que ya estaba
    await tester.enterText(find.byKey(const Key('nombre')), 'Regina');
    await tester.tap(find.byKey(const Key('genero-chica')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('perfil-listo')));
    await tester.pumpAndSettle();
    expect((progreso.nombre, progreso.genero), ('Regina', Genero.chica));
    // Desde la portada; volver sin tocar "Listo" no cambia nada.
    await tester.tap(find.text('Portada'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('editar-perfil')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('nombre')), 'Otra');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(progreso.nombre, 'Regina');
  });

  testWidgets('portada: los lugares de los niveles completos no pierden el color', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('portada-recuperada')), findsNothing);
    // Se completa el nivel 1 (el Árbol Mágico): su zona queda a color.
    for (final id in biomas.first.cuadroIds) {
      final c = catalogo.obtener(id)!;
      progreso.pintarRegiones(id, [for (final r in c.regiones) r.id]);
      progreso.marcarCompletado(id);
    }
    await tester.pump();
    expect(find.byKey(const Key('portada-recuperada')), findsOneWidget);
  });

  testWidgets('portada: los dos modos, créditos y la versión', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    final historia = tester.getRect(find.text('Modo historia'));
    final libre = tester.getRect(find.text('Modo libre'));
    expect(historia.center.dy, closeTo(libre.center.dy, 1)); // uno al lado del otro
    expect(find.text(Textos.version), findsOneWidget);
  });

  group('Mis obras desde la portada', () {
    final botonMisObras = find.byKey(const Key('portada-mis-obras'));

    testWidgets('aparece al terminar la animación y abre las obras guardadas', (tester) async {
      usarTelefono(tester);
      final progreso = await progresoNuevo();
      final nido = catalogo.obtener('nido-de-rocanon')!;
      progreso.pintarRegion(nido.id, nido.regiones.first.id);
      await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
      await tester.pump();
      // Mientras corre la intro, no responde.
      await tester.tap(botonMisObras, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(PantallaMisObras), findsNothing);

      final historia = tester.getRect(find.text('Modo historia'));
      final boton = tester.getRect(botonMisObras);
      expect(boton.top, greaterThan(historia.bottom));
      expect(boton.bottom, lessThan(tester.getRect(find.text(Textos.version)).top));

      await tester.tap(botonMisObras);
      await tester.pumpAndSettle();
      expect(find.text('En progreso (1)'), findsOneWidget);

      // Tocar la obra la sigue pintando; al volver, de nuevo en Mis obras.
      final pct = porcentaje(1, nido.regiones.length);
      await tester.tap(find.bySemanticsLabel('${nido.meta.titulo}, $pct%'));
      await tester.pumpAndSettle();
      expect(find.byType(Pintar), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(PantallaMisObras), findsOneWidget);

      await tester.tap(find.byKey(const Key('volver-a-portada')));
      await tester.pumpAndSettle();
      expect(find.text('Modo historia'), findsOneWidget);
    });

    testWidgets('sin obras no aparece; la pantalla vacía no ofrece la galería', (tester) async {
      usarTelefono(tester);
      final progreso = await progresoNuevo(introVista: false);
      await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
      await tester.pumpAndSettle();
      expect(botonMisObras, findsNothing);

      await tester.pumpWidget(
        Dependencias(
          catalogo: catalogo,
          progreso: progreso,
          child: const MaterialApp(home: PantallaMisObras()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(Textos.sinObrasPortada), findsOneWidget);
      expect(find.text(Textos.irALaGaleria), findsNothing);
    });

    testWidgets('una obra de la historia se retoma aunque falten la intro y el perfil', (
      tester,
    ) async {
      usarTelefono(tester);
      final progreso = await progresoNuevo(introVista: false);
      final nido = catalogo.obtener('nido-de-rocanon')!;
      progreso.pintarRegion(nido.id, nido.regiones.first.id);
      await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
      await tester.pumpAndSettle();
      await tester.tap(botonMisObras);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining(nido.meta.titulo));
      await tester.pumpAndSettle();
      expect(find.byType(Pintar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('tienda: el Lobo, con la tienda de fondo', (tester) async {
    usarTelefono(tester);
    final progreso = await progresoNuevo();
    progreso.reclamarRecompensaDiaria();
    await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
    await tester.pumpAndSettle();
    await entrarALaHistoria(tester);
    await tester.tap(find.text('Tienda').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lobo-tienda')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is ResizeImage &&
            ((w.image as ResizeImage).imageProvider as AssetImage).assetName ==
                'assets/cuadros/la-tienda.webp',
      ),
      findsOneWidget,
    );
  });

  group('guardar en el celular', () {
    const canal = MethodChannel('gramonia/galeria');

    // La fuente de los tests (Ahem) es mucho más ancha que Roboto: en 360 de ancho, "Ponerlo de
    // fondo" y la cruz del aviso no entran, aunque en el teléfono sí (ver la captura
    // 08b-aviso-guardado). 1260 / 3 = 420 de ancho.
    const ancho = Size(1260, 2340);

    Future<Progreso> conTerminada(String id) async {
      final progreso = await progresoNuevo();
      final cuadro = catalogo.obtener(id)!;
      progreso.pintarRegiones(id, [for (final r in cuadro.regiones) r.id]);
      progreso.marcarCompletado(id);
      return progreso;
    }

    /// Toca el botón y deja que el PNG se arme (eso necesita tiempo real).
    Future<void> guardar(WidgetTester tester, String id, List<MethodCall> llamadas) async {
      final boton = find.byKey(Key('guardar-$id'));
      await tester.ensureVisible(boton);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(boton);
        for (var i = 0; i < 200 && llamadas.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('el botón está en una obra terminada, no en una sin terminar ni en el tutorial', (
      tester,
    ) async {
      const id = 'nido-de-rocanon';
      await abrirPintar(tester, await conTerminada(id), id, tamano: ancho);
      expect(find.text(Textos.guardarEnCelular), findsOneWidget);

      final empezada = await progresoNuevo();
      empezada.pintarRegion(id, catalogo.obtener(id)!.regiones.first.id);
      await abrirPintar(tester, empezada, id);
      expect(find.text(Textos.guardarEnCelular), findsNothing);

      await abrirPintar(tester, await conTerminada(idTutorial), idTutorial);
      expect(find.text(Textos.verComoLoPinte), findsOneWidget);
      expect(find.text(Textos.guardarEnCelular), findsNothing);
    });

    testWidgets('guarda el PNG por el canal, avisa y ofrece ponerlo de fondo', (tester) async {
      const id = 'nido-de-rocanon';
      final llamadas = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, (llamada) async {
        llamadas.add(llamada);
        return llamada.method == 'guardar'
            ? {'uri': 'content://media/external/images/media/7', 'enGaleria': true}
            : true;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, null),
      );
      await abrirPintar(tester, await conTerminada(id), id, tamano: ancho);
      await guardar(tester, id, llamadas);

      expect(llamadas.single.method, 'guardar');
      final args = llamadas.single.arguments as Map;
      expect(args['nombre'], 'gramonia-$id.png');
      expect(args['carpeta'], 'Gramonia a Color');
      final bytes = args['bytes'] as Uint8List;
      expect(bytes.sublist(1, 4), 'PNG'.codeUnits); // firma de un PNG
      expect(find.text(Textos.guardadoEnGaleria), findsOneWidget);

      await tester.tap(find.text(Textos.ponerDeFondo));
      await tester.pump();
      expect(llamadas.last.method, 'usarComo');
      expect((llamadas.last.arguments as Map)['uri'], 'content://media/external/images/media/7');
    });

    testWidgets('el aviso tiene una cruz y se va solo a los 5 s, aunque tenga acción', (
      tester,
    ) async {
      const id = 'nido-de-rocanon';
      final llamadas = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, (llamada) async {
        llamadas.add(llamada);
        return {'uri': 'content://media/external/images/media/7', 'enGaleria': true};
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, null),
      );
      final aviso = find.byKey(const Key('aviso-guardado'));
      final cruz = find.descendant(of: aviso, matching: find.byIcon(Icons.close));
      await abrirPintar(tester, await conTerminada(id), id, tamano: ancho);

      await guardar(tester, id, llamadas);
      expect(find.text(Textos.ponerDeFondo), findsOneWidget);
      expect(cruz, findsOneWidget);
      await tester.pump(duracionAvisoGuardado);
      await tester.pumpAndSettle();
      expect(aviso, findsNothing);

      llamadas.clear();
      await guardar(tester, id, llamadas);
      expect(aviso, findsOneWidget);
      await tester.tap(cruz);
      await tester.pumpAndSettle();
      expect(aviso, findsNothing);
    });

    testWidgets('si la respuesta no llega al volver al juego, el botón se habilita otra vez', (
      tester,
    ) async {
      const id = 'nido-de-rocanon';
      final llamadas = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, (llamada) {
        llamadas.add(llamada);
        return Completer<Object?>().future; // Android cerró el juego: no responde nunca
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, null),
      );
      await abrirPintar(tester, await conTerminada(id), id, tamano: ancho);
      bool habilitado() =>
          tester.widget<ButtonStyleButton>(find.byKey(const Key('guardar-$id'))).enabled;

      await guardar(tester, id, llamadas);
      expect(habilitado(), isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(esperaAlVolver);
      expect(habilitado(), isTrue);
    });

    testWidgets('en Mis obras, solo en las terminadas; si falla, un aviso amable', (tester) async {
      usarTelefono(tester);
      final llamadas = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, (llamada) async {
        llamadas.add(llamada);
        throw PlatformException(code: 'guardar');
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, null),
      );
      const terminada = 'hormiguero-del-arbol';
      final progreso = await conTerminada(terminada);
      final nido = catalogo.obtener('nido-de-rocanon')!;
      progreso.pintarRegion(nido.id, nido.regiones.first.id);

      await tester.pumpWidget(App(catalogo: catalogo, progreso: progreso));
      await tester.pumpAndSettle();
      await entrarALaHistoria(tester);
      await tester.tap(find.text('Mis obras').last);
      await tester.pumpAndSettle();
      expect(find.text(Textos.guardarEnCelular), findsOneWidget);
      expect(find.byKey(const Key('guardar-$terminada')), findsOneWidget);

      await guardar(tester, terminada, llamadas);
      expect(llamadas.single.method, 'guardar');
      expect(find.text(Textos.noSeGuardo), findsOneWidget);
    });
  });

  group('si se traba, se sugiere la lupa', () {
    const id = 'nido-de-rocanon';
    final aviso = find.byKey(const Key('aviso-pista'));
    bool lupaSugerida(WidgetTester tester) =>
        tester.widget<IconoHerramienta>(find.byKey(const Key('lupa'))).sugerida;

    testWidgets('a los 20 s sin pintar aparece el aviso y la lupa late; al pintar se va', (
      tester,
    ) async {
      final progreso = await progresoNuevo();
      await abrirPintar(tester, progreso, id);
      await tester.pump(esperaParaPista - const Duration(seconds: 2));
      expect(aviso, findsNothing);
      expect(lupaSugerida(tester), isFalse);

      await tester.pump(const Duration(seconds: 2));
      expect(find.text(Textos.pistaLupa), findsOneWidget);
      expect(lupaSugerida(tester), isTrue);
      expect(find.byKey(const Key('anillo-sugerida')), findsOneWidget);
      final lupas = progreso.cantidad(Herramienta.lupa);

      final cuadro = catalogo.obtener(id)!;
      final region = regionVisible(tester, cuadro, numero: cuadro.paleta.first.numero);
      await tester.tapAt(enPantalla(tester, cuadro, region.etiqueta));
      await tester.pump();
      expect(aviso, findsNothing);
      expect(lupaSugerida(tester), isFalse);
      expect(progreso.cantidad(Herramienta.lupa), lupas); // sugerirla no la gasta
    });

    testWidgets('tres toques seguidos en un lugar equivocado; sin lupas, señala la Tienda', (
      tester,
    ) async {
      final progreso = await progresoNuevo();
      while (progreso.usar(Herramienta.lupa)) {}
      await abrirPintar(tester, progreso, id);
      final cuadro = catalogo.obtener(id)!;
      final otra = cuadro.paleta.firstWhere((c) => c.numero != cuadro.paleta.first.numero);
      final equivocada = regionVisible(tester, cuadro, numero: otra.numero);
      for (var i = 0; i < erroresParaPista; i++) {
        expect(aviso, findsNothing);
        await tester.tapAt(enPantalla(tester, cuadro, equivocada.etiqueta));
        await tester.pump();
      }
      expect(find.text(Textos.pistaSinLupas), findsOneWidget);

      // Tocar la lupa la descarta, y no vuelve hasta pintar algo.
      await tester.tap(find.byKey(const Key('lupa')));
      await tester.pump();
      expect(lupaSugerida(tester), isFalse);
      await tester.pump(esperaParaPista * 2);
      expect(aviso, findsNothing);
    });

    testWidgets('en el tutorial no aparece', (tester) async {
      final progreso = await progresoNuevo(tutorialPasado: false);
      await abrirPintar(tester, progreso, idTutorial);
      await tester.pump(esperaParaPista * 2);
      expect(aviso, findsNothing);
      expect(lupaSugerida(tester), isFalse);
    });
  });

  testWidgets('lienzo: un punto del dibujo va a la pantalla con el zoom y el paneo de ahora', (
    tester,
  ) async {
    const id = 'nido-de-rocanon';
    await abrirPintar(tester, await progresoNuevo(), id);
    final cuadro = catalogo.obtener(id)!;
    final lienzo = tester.state<LienzoState>(find.byType(Lienzo));
    void mismoLugar(Punto p) {
      final esperado = enPantalla(tester, cuadro, p);
      expect((lienzo.aPantalla(p)! - esperado).distance, lessThan(0.5));
    }

    final region = regionVisible(tester, cuadro);
    mismoLugar(region.etiqueta);
    expect(lienzo.seVe(region.etiqueta, margen: 20), isTrue); // como regionVisible
    expect(lienzo.seVe(Punto(-cuadro.ancho, -cuadro.alto)), isFalse);

    final chica = cuadro.regiones.reduce((a, b) => a.radioEtiqueta < b.radioEtiqueta ? a : b);
    lienzo.enfocar(chica);
    await tester.pumpAndSettle();
    mismoLugar(chica.etiqueta);
    mismoLugar(cuadro.regiones.first.etiqueta);
  });

  group('manito del tutorial', () {
    final manito = find.byKey(const Key('manito'));
    Offset? destino(WidgetTester tester) => tester.widget<Manito>(manito).destino();

    testWidgets('a los 6 s sin avanzar señala el color; al elegirlo, se va', (tester) async {
      await abrirPintar(tester, await progresoNuevo(tutorialPasado: false), idTutorial);
      await tester.pump(esperaManito - const Duration(seconds: 1));
      expect(manito, findsNothing);
      await tester.pump(const Duration(seconds: 1, milliseconds: 250));
      expect(manito, findsOneWidget);
      final cuadro = catalogo.obtener(idTutorial)!;
      final color = find.byKey(Key('color-${cuadro.paleta.first.numero}'));
      expect(destino(tester), tester.getCenter(color));

      await tester.tap(color);
      await tester.pump();
      expect(manito, findsNothing);

      // Siguiente paso: a los 6 s, una región pendiente del color elegido.
      await tester.pump(esperaManito + const Duration(milliseconds: 250));
      expect(manito, findsOneWidget);
      final lienzo = tester.state<LienzoState>(find.byType(Lienzo));
      final region = cuadro.regiones.firstWhere(
        (r) => lienzo.aPantalla(r.etiqueta) == destino(tester),
      );
      expect(region.numero, cuadro.paleta.first.numero);
    });

    testWidgets('fuera del tutorial no aparece nunca', (tester) async {
      await abrirPintar(tester, await progresoNuevo(), 'nido-de-rocanon');
      await tester.pump(esperaManito * 5);
      expect(manito, findsNothing);
    });
  });

  group('al terminar todas las obras de un nivel, Gobi cuenta su capítulo', () {
    /// Termina [id] en la pantalla de pintar, tocando la última región, y deja pasar el festejo
    /// y el timelapse.
    Future<void> terminarEnPintar(WidgetTester tester, Progreso progreso, String id) async {
      await tester.pumpWidget(const SizedBox()); // si no, se reusa el Pintar de la obra anterior
      await abrirPintar(tester, progreso, id);
      final cuadro = catalogo.obtener(id)!;
      // Del color 1, que ya viene elegido (con muchos colores, la paleta no entra en pantalla).
      await terminarTocando(tester, progreso, id, cuadro, numero: cuadro.paleta.first.numero);
      expect(progreso.de(id)!.terminado, isTrue);
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();
      await tester.tap(find.byKey(const Key('saltear')));
      await tester.pumpAndSettle();
    }

    for (final n in {for (final b in biomas) b.nivel}.toList()..sort()) {
      testWidgets('nivel $n', (tester) async {
        final progreso = await progresoNuevo();
        for (final b in biomas.where((b) => b.nivel < n)) {
          for (final id in b.cuadroIds) {
            progreso.pintarRegiones(id, [for (final r in catalogo.obtener(id)!.regiones) r.id]);
            progreso.marcarCompletado(id);
          }
        }
        final obras = [for (final b in lugaresDelNivel(biomas, n)) ...b.cuadroIds];
        final capitulo = capitulosDeNivel[n]!;

        // Todas menos las dos últimas, ya terminadas.
        for (final id in obras.take(obras.length - 2)) {
          progreso.pintarRegiones(id, [for (final r in catalogo.obtener(id)!.regiones) r.id]);
          progreso.marcarCompletado(id);
        }

        // La anteúltima no completa el nivel: no hay capítulo.
        await terminarEnPintar(tester, progreso, obras[obras.length - 2]);
        expect(find.byType(PantallaHistoria), findsNothing);
        expect(find.text(progreso.texto(capitulo.first.texto)), findsNothing);
        expect(progreso.capitulosVistos, isNot(contains(idCapituloDeNivel(n))));

        // La última sí: después de los lugares recuperados, el capítulo entero.
        await terminarEnPintar(tester, progreso, obras.last);
        while (find.byKey(const Key('zona-seguir')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('zona-seguir')));
          await tester.pumpAndSettle();
        }
        for (final (i, escena) in capitulo.indexed) {
          expect(find.text(progreso.texto(escena.texto)), findsOneWidget, reason: 'escena $i');
          if (escena.titulo case final titulo?) {
            expect(find.text(progreso.texto(titulo)), findsOneWidget);
          }
          final ultima = i == capitulo.length - 1;
          await tester.tap(find.text(ultima ? Textos.seguir : Textos.siguiente));
          await tester.pumpAndSettle();
        }
        expect(find.byType(PantallaHistoria), findsNothing);
        expect(progreso.capitulosVistos, contains(idCapituloDeNivel(n)));
      });
    }
  });
}
