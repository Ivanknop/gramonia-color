/// Guarda una obra terminada como PNG con un canal nativo propio (MainActivity.kt), sin permisos
/// ni dependencias. Ver docs/codigo.md.
library;

import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/textos.dart';
import '../engine/guardar.dart';
import '../engine/motor.dart';
import 'comun.dart';
import 'pintor_cuadro.dart';

const _canal = MethodChannel('gramonia/galeria');

/// [enGaleria]: quedó en Pictures/Gramonia a Color (Android 10 o más); si no, donde se eligió.
typedef Guardado = ({String uri, bool enGaleria});

/// La obra tal como se ve terminada: sin números ni contornos.
Future<Uint8List> pngDeObra(Cuadro cuadro, ui.Image? ilustracion) async {
  final (ancho, alto) = tamanoDeImagen(
    cuadro.ancho,
    cuadro.alto,
    ilustracion: ilustracion == null ? null : (ilustracion.width, ilustracion.height),
  );
  final grabadora = ui.PictureRecorder();
  PintorCuadro(
    cuadro: cuadro,
    pintadas: {for (final r in cuadro.regiones) r.id},
    factor: ancho / cuadro.ancho,
    imagen: ilustracion,
    mostrarNumeros: false,
  ).paint(Canvas(grabadora), Size(ancho.toDouble(), alto.toDouble()));
  final imagen = await grabadora.endRecording().toImage(ancho, alto);
  try {
    final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
    if (datos == null) throw StateError('No se pudo codificar el PNG');
    return datos.buffer.asUint8List();
  } finally {
    imagen.dispose();
  }
}

/// Null si se canceló (en Android 9 o menos se elige dónde guardarlo).
Future<Guardado?> guardarPng(Uint8List png, String nombre) async {
  final r = await _canal.invokeMapMethod<String, Object?>('guardar', {
    'bytes': png,
    'nombre': nombre,
    'carpeta': carpetaGaleria,
  });
  if (r == null) return null;
  return (uri: r['uri']! as String, enGaleria: r['enGaleria'] == true);
}

/// Abre el selector "Usar como" del sistema (fondo de pantalla, contacto…).
Future<bool> usarComo(String uri) async {
  try {
    return await _canal.invokeMethod<bool>('usarComo', {'uri': uri, 'titulo': Textos.usarComo}) ??
        false;
  } on PlatformException {
    return false;
  }
}

/// Botón "Guardar en el celular" de una obra terminada.
class BotonGuardarObra extends StatefulWidget {
  const BotonGuardarObra({super.key, required this.clave, this.conBorde = false});

  final String clave;

  /// Con borde (panel final); si no, de texto (Mis obras).
  final bool conBorde;

  @override
  State<BotonGuardarObra> createState() => _BotonGuardarObraState();
}

class _BotonGuardarObraState extends State<BotonGuardarObra> {
  bool _guardando = false;

  Future<void> _guardar() async {
    final dep = Dependencias.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    setState(() => _guardando = true);
    SnackBar aviso;
    try {
      final clave = widget.clave;
      final cuadro = await dep.catalogo.cuadroDeObra(
        clave,
        dificultad: dep.progreso.de(clave)?.dificultad,
      );
      if (cuadro == null) throw StateError('Sin cuadro: $clave');
      final png = await pngDeObra(cuadro, await dep.catalogo.imagen(clave));
      final guardado = await guardarPng(png, nombreDeArchivo(clave));
      if (guardado == null) return;
      aviso = SnackBar(
        key: const Key('aviso-guardado'),
        content: Text(guardado.enGaleria ? Textos.guardadoEnGaleria : Textos.guardadoElegido),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(label: Textos.ponerDeFondo, onPressed: () => usarComo(guardado.uri)),
      );
    } on Object catch (e) {
      debugPrint('No se pudo guardar ${widget.clave}: $e');
      aviso = const SnackBar(key: Key('aviso-guardado'), content: Text(Textos.noSeGuardo));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
    mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(aviso);
  }

  @override
  Widget build(BuildContext context) {
    final alTocar = _guardando ? null : _guardar;
    const icono = Icon(Icons.save_alt, size: 18);
    const texto = Text(Textos.guardarEnCelular);
    final clave = Key('guardar-${widget.clave}');
    return widget.conBorde
        ? OutlinedButton.icon(key: clave, onPressed: alTocar, icon: icono, label: texto)
        : TextButton.icon(key: clave, onPressed: alTocar, icon: icono, label: texto);
  }
}
