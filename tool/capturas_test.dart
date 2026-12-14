/// Capturas de las pantallas, para mirarlas sin teléfono. Se corre a mano y deja los PNG en
/// `temp/capturas/<ancho>x<alto>/`: `flutter test tool/capturas_test.dart`
/// El tamaño de pantalla (en píxeles físicos) se elige con
/// `--dart-define=TAMANO=1080x1920`; sin eso, 1080x2400 (20:9).
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:colores_de_gramonia/datos/biomas.dart';
import 'package:colores_de_gramonia/datos/catalogo.dart';
import 'package:colores_de_gramonia/engine/dificultad.dart';
import 'package:gramonia_core/logica.dart';
import 'package:colores_de_gramonia/engine/motor.dart';
import 'package:colores_de_gramonia/ui/manito.dart';
import 'package:colores_de_gramonia/ui/pantallas/pintar.dart';
import 'package:colores_de_gramonia/engine/mututu.dart';
import 'package:colores_de_gramonia/datos/historia.dart';
import 'package:colores_de_gramonia/estado/progreso.dart';
import 'package:colores_de_gramonia/main.dart';
import 'package:colores_de_gramonia/ui/comun.dart';
import 'package:colores_de_gramonia/ui/pantallas/agradecimiento.dart';
import 'package:colores_de_gramonia/ui/pantallas/zona_recuperada.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const tamano = String.fromEnvironment('TAMANO', defaultValue: '1080x2400');
const carpeta = 'temp/capturas/$tamano';
final pantalla = Size(double.parse(tamano.split('x').first), double.parse(tamano.split('x').last));
final fuentesMaterial =
    '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}'
    '/bin/cache/artifacts/material_fonts';

Future<void> cargarFuente(String familia, List<String> archivos) async {
  final cargador = FontLoader(familia);
  for (final a in archivos) {
    final bytes = File(a).readAsBytesSync();
    cargador.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await cargador.load();
}

Future<ui.Image?> decodificar(String asset) async {
  final archivo = File(asset);
  if (!archivo.existsSync()) return null;
  final codec = await ui.instantiateImageCodec(archivo.readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

final imagenes = <String, ui.Image?>{};

Catalogo catalogo() {
  final jsons = Directory('assets/cuadros')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'));
  return Catalogo.desdeTextos(
    [
      for (final j in jsons)
        (
          json: j.readAsStringSync(),
          svg: File(j.path.replaceFirst(RegExp(r'\.json$'), '.svg')).readAsStringSync(),
        ),
    ],
    conImagen: {
      for (final f in Directory('assets/cuadros').listSync())
        if (f.path.endsWith('.webp')) f.uri.pathSegments.last.replaceAll('.webp', ''),
    },
    // Ya decodificadas (con tiempo real, en setUpAll): dentro del test el
    // reloj es simulado y una decodificación larga no termina.
    cargarImagen: (asset) async => imagenes[asset],
    dificultades: leerDificultades(File(Catalogo.tablaDificultades).readAsStringSync()),
    leer: (asset) async => File(asset).readAsStringSync(),
  );
}

Future<Progreso> progreso({bool nuevo = false}) async {
  final p = await Progreso.cargar(AlmacenEnMemoria());
  p.reclamarRecompensaDiaria(); // sin el aviso de plumas tapando
  if (!nuevo) {
    p.marcarIntroVista();
    p.elegirGenero(Genero.chica);
    p.cambiarNombre('Regi');
    p.saltarTutorial();
  }
  return p;
}

/// Deja correr el tiempo real para que se decodifiquen las imágenes (hasta que
/// no quede ninguna rueda de "cargando", o unos segundos).
Future<void> asentar(WidgetTester t) async {
  for (var i = 0; i < 40; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await t.pump(const Duration(milliseconds: 100));
    if (i >= 3 && find.byType(CircularProgressIndicator).evaluate().isEmpty) return;
  }
}

Future<void> foto(WidgetTester t, String nombre) async {
  await asentar(t);
  final raiz = t.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
  await t.runAsync(() async {
    final img = await raiz.toImage(pixelRatio: 2);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$carpeta/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Toca y deja pasar las transiciones (reloj simulado) y la carga de
/// ilustraciones (tiempo real).
Future<void> tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(f);
  for (var i = 0; i < 8; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late Catalogo cat;

  setUpAll(() async {
    final roboto = [
      for (final peso in ['Regular', 'Medium', 'Bold', 'Black'])
        '$fuentesMaterial/Roboto-$peso.ttf',
    ];
    await cargarFuente('Roboto', roboto);
    await cargarFuente('MaterialIcons', ['$fuentesMaterial/MaterialIcons-Regular.otf']);
    await cargarFuente('LuckiestGuy', ['canon/assets/fuentes/LuckiestGuy/LuckiestGuy-Regular.ttf']);
    for (final f in [
      ...Directory('assets/cuadros').listSync().where((f) => f.path.endsWith('.webp')),
      File('assets/fondos/gramonia.webp'),
    ]) {
      imagenes[f.path] = await decodificar(f.path);
    }
    cat = catalogo();
  });

  Future<void> abrirApp(WidgetTester t, Progreso p) async {
    // Un catálogo por test: guarda las cargas de imágenes, que son de cada test.
    cat = catalogo();
    t.view.physicalSize = pantalla;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(App(catalogo: cat, progreso: p));
    await t.pumpAndSettle();
  }

  testWidgets('primera vez: portada, historia, perfil y tutorial', (t) async {
    final p = await progreso(nuevo: true);
    await abrirApp(t, p);
    await foto(t, '01-portada');
    await tocar(t, find.text('Modo historia'));
    await foto(t, '02-historia-a-color');
    for (var i = 0; i < 4; i++) {
      await tocar(t, find.text('Siguiente'));
    }
    await foto(t, '03-historia-apagandose');
    await tocar(t, find.text('Saltar'));
    await t.enterText(find.byKey(const Key('nombre')), 'Regi');
    await tocar(t, find.byKey(const Key('genero-chica')));
    await foto(t, '04-perfil');
    await tocar(t, find.byKey(const Key('perfil-listo')));
    await foto(t, '05-tutorial-elegir-color');
    final tutorial = cat.obtener(idTutorial)!;
    await tocar(t, find.byKey(Key('color-${tutorial.paleta.first.numero}')));
    await foto(t, '06-tutorial-tocar-parte');
  });

  testWidgets('portada con los niveles 1 y 2 recuperados', (t) async {
    cat = catalogo();
    final p = await progreso();
    for (final b in biomas.where((b) => b.nivel <= 2)) {
      for (final id in b.cuadroIds) {
        p.pintarRegiones(id, [for (final r in cat.obtener(id)!.regiones) r.id]);
        p.marcarCompletado(id);
      }
    }
    await abrirApp(t, p);
    await foto(t, '01b-portada-niveles-recuperados');
  });

  testWidgets('portada con obras: Mis obras sin entrar a la historia', (t) async {
    cat = catalogo();
    final p = await progreso();
    final nido = cat.obtener('nido-de-rocanon')!;
    p.pintarRegiones(nido.id, [for (final r in nido.regiones) r.id]);
    p.marcarCompletado(nido.id);
    final copa = cat.obtener('rocanon-en-la-copa')!;
    p.pintarRegiones(copa.id, [for (final r in copa.regiones.take(40)) r.id]);
    await abrirApp(t, p);
    await foto(t, '01c-portada-con-obras');
    await tocar(t, find.byKey(const Key('portada-mis-obras')));
    await foto(t, '01d-mis-obras-desde-portada');
  });

  testWidgets('aviso de guardado en el celular', (t) async {
    const canal = MethodChannel('gramonia/galeria');
    final llamadas = <MethodCall>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, (llamada) async {
      llamadas.add(llamada);
      return {'uri': 'content://media/external/images/media/7', 'enGaleria': true};
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, null));
    cat = catalogo();
    final p = await progreso();
    final nido = cat.obtener('nido-de-rocanon')!;
    p.pintarRegiones(nido.id, [for (final r in nido.regiones) r.id]);
    p.marcarCompletado(nido.id);
    await abrirApp(t, p);
    await tocar(t, find.byKey(const Key('portada-mis-obras')));
    await t.runAsync(() async {
      await t.tap(find.byKey(Key('guardar-${nido.id}')));
      for (var i = 0; i < 300 && llamadas.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await foto(t, '08b-aviso-guardado');
  });

  testWidgets('modo historia: galería, mis obras, mapa y tienda', (t) async {
    final p = await progreso();
    p.sumarPlumas(30);
    for (final id in ['nido-de-rocanon', 'arbol-magico-de-noche']) {
      p.pintarRegiones(id, [for (final r in cat.obtener(id)!.regiones) r.id]);
      p.marcarCompletado(id);
    }
    final copa = cat.obtener('rocanon-en-la-copa')!;
    p.pintarRegiones(copa.id, [for (final r in copa.regiones.take(40)) r.id]);
    await abrirApp(t, p);
    await tocar(t, find.text('Modo historia'));
    await foto(t, '07-galeria');
    await tocar(t, find.text('Mis obras').last);
    await foto(t, '08-mis-obras');
    await tocar(t, find.text('Mapa').last);
    await foto(t, '09-mapa');
    await tocar(t, find.text('Tienda').last);
    await foto(t, '10-tienda');
    p.marcarCapituloVisto(idCapituloDeNivel(0));
    p.marcarCapituloVisto(idCapituloDeNivel(1));
    await tocar(t, find.byKey(const Key('menu')));
    await tocar(t, find.text('La historia'));
    await foto(t, '10b-indice-historia');
  });

  testWidgets('pintar, festejo, repetición, panel final y capítulos', (t) async {
    final p = await progreso();
    p.sumarPlumas(30);
    p.comprar(Herramienta.lupa);
    p.comprar(Herramienta.bomba);
    // Las otras dos obras del Árbol, hechas: el nido completa el nivel 1.
    for (final id in ['arbol-magico-de-noche', 'rocanon-en-la-copa']) {
      p.pintarRegiones(id, [for (final r in cat.obtener(id)!.regiones) r.id]);
      p.marcarCompletado(id);
    }
    final nido = cat.obtener('nido-de-rocanon')!;
    p.pintarRegiones(nido.id, [for (final r in nido.regiones.take(35)) r.id]);
    await abrirApp(t, p);
    await tocar(t, find.text('Modo historia'));
    await tocar(t, find.text('El nido del Rocanón'));
    await foto(t, '12-pintar');
    await tocar(t, find.byKey(const Key('bomba')));
    await foto(t, '13-bomba-armada');
    await tocar(t, find.byKey(const Key('bomba'))); // cancelar
    // Terminar: todo menos una región (de un color visible en la paleta), que se toca.
    final pendientes = [
      for (final r in nido.regiones)
        if (!p.de(nido.id)!.pintadas.contains(r.id)) r,
    ]..sort((a, b) => a.numero.compareTo(b.numero));
    final ultima = pendientes.first;
    p.pintarRegiones(nido.id, [for (final r in pendientes.skip(1)) r.id]);
    await t.pump();
    await t.tap(find.byKey(Key('color-${ultima.numero}')));
    await t.pump();
    final lienzo = t.getRect(find.byKey(const Key('lienzo')));
    final factor = lienzo.width / nido.ancho;
    await t.tapAt(lienzo.topLeft + Offset(ultima.etiqueta.x * factor, ultima.etiqueta.y * factor));
    await t.pump(const Duration(milliseconds: 700));
    await foto(t, '14-festejo');
    await t.pump(const Duration(seconds: 4));
    await t.pump(const Duration(seconds: 2));
    await foto(t, '15-asi-lo-pintaste');
    await tocar(t, find.byKey(const Key('saltear')));
    await t.pump(const Duration(seconds: 3));
    await foto(t, '16-volvio-el-color');
    await tocar(t, find.byKey(const Key('zona-seguir')));
    await foto(t, '17-capitulo-del-nivel');
    await tocar(t, find.text('Siguiente'));
    await foto(t, '18-capitulo-del-nivel-mututu');
    await tocar(t, find.text('Seguir'));
    await foto(t, '19-panel-final');
  });

  testWidgets('nivel final secreto', (t) async {
    final p = await progreso();
    p.terminarTutorialTienda();
    for (final b in biomas) {
      b.cuadroIds.forEach(p.marcarCompletado);
    }
    await abrirApp(t, p);
    await tocar(t, find.text('Modo historia'));
    await foto(t, '24-galeria-con-final');
    await tocar(t, find.byKey(const Key('final')));
    await t.pump(const Duration(seconds: 1));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await foto(t, '25-final-barrido');
    for (var i = 0; i < 80; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await foto(t, '26-final-consigna');
    final cuadro = cat.obtener(idFinal)!;
    p.pintarRegiones(idFinal, [for (final r in cuadro.regiones.take(120)) r.id]);
    for (var i = 0; i < 64; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await foto(t, '27-final-jugando');
    await t.pageBack();
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('volvió el color: un nivel con dos lugares', (t) async {
    cat = catalogo();
    t.view.physicalSize = pantalla;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final nivelConVarios = biomas
        .map((b) => b.nivel)
        .firstWhere((n) => zonasRecuperadas(n).length > 1);
    await t.pumpWidget(
      RepaintBoundary(
        child: Dependencias(
          catalogo: cat,
          progreso: await progreso(),
          child: MaterialApp(
            theme: Tema.datos,
            home: PantallaZonaRecuperada(zonas: zonasRecuperadas(nivelConVarios)),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    await foto(t, '16b-volvio-el-color-dos-lugares');
  });

  testWidgets('agradecimiento y créditos del final', (t) async {
    cat = catalogo();
    t.view.physicalSize = pantalla;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RepaintBoundary(
        child: Dependencias(
          catalogo: cat,
          progreso: await progreso(),
          child: MaterialApp(theme: Tema.datos, home: const PantallaAgradecimiento()),
        ),
      ),
    );
    for (final (i, espera) in const [14, 12, 9].indexed) {
      await t.pump(Duration(seconds: espera));
      await foto(t, '29-agradecimiento-$i');
    }
  });

  // Como un Motorola g56: densidad 2.625, barra de estado y barra de 3 botones.
  for (final (nombre, id) in [
    ('12c-encuadrar-vertical', 'todos-los-caminos'),
    ('12d-encuadrar-horizontal', 'el-lobo-del-bosque'),
    ('12e-encuadrar-con-cartel', idTutorial),
  ]) {
    testWidgets('encuadrar: $id entero', (t) async {
      t.view.physicalSize = pantalla;
      t.view.devicePixelRatio = 2.625;
      t.view.padding = const FakeViewPadding(top: 96, bottom: 126);
      t.view.viewPadding = const FakeViewPadding(top: 96, bottom: 126);
      addTearDown(t.view.reset);
      final p = await progreso(nuevo: id == idTutorial);
      p.marcarIntroVista();
      p.elegirGenero(Genero.chica);
      p.terminarTutorialTienda();
      await t.pumpWidget(
        RepaintBoundary(
          child: Dependencias(
            catalogo: catalogo(),
            progreso: p,
            child: MaterialApp(
              theme: Tema.datos,
              home: Pintar(cuadroId: id),
            ),
          ),
        ),
      );
      await asentar(t);
      await tocar(t, find.byKey(const Key('encuadrar')));
      await t.pump(const Duration(seconds: 1));
      await foto(t, nombre);
    });
  }

  testWidgets('pintar trabado: la lupa sugerida', (t) async {
    t.view.physicalSize = pantalla;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final p = await progreso();
    p.terminarTutorialTienda();
    await t.pumpWidget(
      RepaintBoundary(
        child: Dependencias(
          catalogo: cat,
          progreso: p,
          child: MaterialApp(
            theme: Tema.datos,
            home: const Pintar(cuadroId: 'nido-de-rocanon'),
          ),
        ),
      ),
    );
    await asentar(t);
    await t.pump(esperaParaPista);
    await foto(t, '13b-pintar-lupa-sugerida');
  });

  testWidgets('tutorial: la manito señala el color', (t) async {
    t.view.physicalSize = pantalla;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final p = await progreso(nuevo: true);
    p.marcarIntroVista();
    p.elegirGenero(Genero.chica);
    await t.pumpWidget(
      RepaintBoundary(
        child: Dependencias(
          catalogo: cat,
          progreso: p,
          child: MaterialApp(
            theme: Tema.datos,
            home: const Pintar(cuadroId: idTutorial),
          ),
        ),
      ),
    );
    await asentar(t);
    await t.pump(esperaManito);
    // Hasta que la punta del dedo llega al color (se queda ahí casi un segundo).
    final destino = t.widget<Manito>(find.byKey(const Key('manito'))).destino()!;
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 50));
      final mano = t.getRect(find.byKey(const Key('dibujo-manito')));
      final punta =
          mano.topLeft + Offset(Manito.punta.dx * mano.width, Manito.punta.dy * mano.height);
      if ((punta - destino).distance < 1) break;
    }
    await foto(t, '20b-tutorial-manito');
  });

  testWidgets('pintar la Isla Negra', (t) async {
    final p = await progreso();
    p.terminarTutorialTienda();
    for (final b in biomas.where((b) => b.nivel < 8)) {
      b.cuadroIds.forEach(p.marcarCompletado);
    }
    final obra = cat.obtener('rocanon-y-mututu')!;
    p.pintarRegiones(obra.id, [for (final r in obra.regiones.take(350)) r.id]);
    await abrirApp(t, p);
    await tocar(t, find.text('Modo historia'));
    for (var i = 0; i < 4; i++) {
      await t.drag(find.byType(ListView).first, const Offset(0, -20000));
      await t.pumpAndSettle();
    }
    await tocar(t, find.text('El Rocanón y Mututu'));
    await foto(t, '28-isla-negra');
  });

  testWidgets('modo libre y créditos', (t) async {
    final p = await progreso();
    p.sumarPlumas(30);
    // En progreso: así no se suma a la grilla del modo libre.
    final nido = cat.obtener('nido-de-rocanon')!;
    p.pintarRegiones(nido.id, [for (final r in nido.regiones.take(30)) r.id]);
    await abrirApp(t, p);
    await tocar(t, find.text('Modo libre'));
    await foto(t, '20-modo-libre');
    await tocar(t, find.bySemanticsLabel('El colibrí'));
    await foto(t, '21-elegir-dificultad');
    await tocar(t, find.byKey(const Key('dificultad-normal')));
    await foto(t, '22-pintar-modo-libre');
    await t.pageBack();
    await t.pumpAndSettle();
    await tocar(t, find.text('Mis obras').last);
    await foto(t, '22b-modo-libre-mis-obras');
    await tocar(t, find.text('Tienda').last);
    await foto(t, '22c-modo-libre-tienda');
    await tocar(t, find.text('Portada').last);
    await t.pump(const Duration(seconds: 3));
    await tocar(t, find.text('Créditos'));
    await foto(t, '23-creditos');
  });

  testWidgets('privacidad', (t) async {
    await abrirApp(t, await progreso());
    await tocar(t, find.byKey(const Key('enlace-privacidad')));
    await foto(t, '24-privacidad');
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, -5000));
    await t.pumpAndSettle();
    await foto(t, '25-privacidad-final');
  });
}
