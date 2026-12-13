/// Pantalla con pestañas (modo historia y modo libre): el título de la pestaña con las plumas
/// arriba y, abajo, "Portada" (vuelve a la portada) seguida de las pestañas.
library;

import 'package:material_ui/material_ui.dart';

import '../datos/textos.dart';
import 'comun.dart';

class Pestana {
  const Pestana({required this.titulo, required this.icono, required this.contenido, String? corto})
    : etiqueta = corto ?? titulo;

  final String titulo;

  /// En la barra de abajo.
  final String etiqueta;
  final Widget icono;
  final Widget contenido;

  static const iconoDeMisObras = Icon(Icons.palette_outlined);
  static const iconoDeTienda = ImageIcon(AssetImage(iconoTienda), key: Key('icono-tienda'));
}

class PantallaConPestanas extends StatelessWidget {
  const PantallaConPestanas({
    super.key,
    required this.pestanas,
    required this.actual,
    required this.alElegir,
    this.permitir,
    this.acciones = const [],
  });

  final List<Pestana> pestanas;
  final int actual;
  final ValueChanged<int> alElegir;

  /// Si devuelve false, el toque no hace nada. La portada es la -1.
  final bool Function(int pestana)? permitir;

  /// Después de las plumas.
  final List<Widget> acciones;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      // Se vuelve a la portada con la flecha de la barra de abajo.
      automaticallyImplyLeading: false,
      title: Text(pestanas[actual].titulo),
      actions: [const ContadorPlumas(), ...acciones],
    ),
    body: IndexedStack(index: actual, children: [for (final p in pestanas) p.contenido]),
    bottomNavigationBar: NavigationBar(
      // La 0 es "Portada": no es una pestaña, vuelve a la portada.
      selectedIndex: actual + 1,
      onDestinationSelected: (i) {
        if (permitir?.call(i - 1) == false) return;
        i == 0 ? volverAPortada(context) : alElegir(i - 1);
      },
      destinations: [
        const NavigationDestination(
          key: Key('volver-a-portada'),
          icon: Icon(Icons.arrow_back),
          label: Textos.portada,
        ),
        for (final p in pestanas) NavigationDestination(icon: p.icono, label: p.etiqueta),
      ],
    ),
  );
}
