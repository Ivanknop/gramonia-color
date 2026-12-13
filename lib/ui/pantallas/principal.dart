/// Modo historia: pestañas Galería, Mis obras, Mapa y Tienda. Con el tutorial de la tienda
/// pendiente, las otras pestañas no responden.
library;

import 'package:material_ui/material_ui.dart';

import '../../datos/textos.dart';
import '../comun.dart';
import '../pestanas.dart';
import 'creditos.dart';
import 'galeria.dart';
import 'historia.dart';
import 'mapa.dart';
import 'mis_obras.dart';
import 'perfil.dart';
import 'tienda.dart';

class Principal extends StatefulWidget {
  const Principal({super.key, this.pestanaInicial = galeria});

  static const galeria = 0;
  static const misObras = 1;
  static const mapa = 2;
  static const tienda = 3;
  final int pestanaInicial;

  /// Cierra todo hasta la portada y abre las pestañas en [pestana].
  static void volver(BuildContext context, {required int pestana}) => Navigator.of(context)
      .pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => Principal(pestanaInicial: pestana)),
        (ruta) => ruta.isFirst,
      );

  @override
  State<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> {
  late int _pestana = widget.pestanaInicial;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Dependencias.of(context).progreso,
    builder: (context, _) {
      final tutorialTienda = tutorialTiendaPendiente(context);
      if (tutorialTienda) {
        _pestana = Principal.tienda;
        // El Lobo regala las plumas para la lupa (una sola vez).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Dependencias.of(context).progreso.empezarTutorialTienda();
        });
      }
      return PopScope(canPop: !tutorialTienda, child: _armar(context, tutorialTienda));
    },
  );

  Widget _armar(BuildContext context, bool tutorialTienda) => PantallaConPestanas(
    actual: _pestana,
    alElegir: (i) => setState(() => _pestana = i),
    permitir: (i) {
      if (!tutorialTienda) return true;
      if (i != Principal.tienda) avisar(context, Textos.tutorialTiendaPrimero);
      return false;
    },
    acciones: [
      PopupMenuButton<VoidCallback>(
        key: const Key('menu'),
        onSelected: (accion) => accion(),
        itemBuilder: (context) => [
          for (final (texto, pantalla) in const [
            (Textos.perfil, PantallaPerfil(editar: true)),
            (Textos.laHistoria, IndiceHistoria()),
            (Textos.creditos, Creditos()),
          ])
            PopupMenuItem(value: () => abrir<void>(context, pantalla), child: Text(texto)),
        ],
      ),
    ],
    pestanas: [
      const Pestana(
        titulo: Textos.galeria,
        icono: Icon(Icons.photo_library_outlined),
        contenido: Galeria(),
      ),
      Pestana(
        titulo: Textos.misObras,
        icono: Pestana.iconoDeMisObras,
        contenido: MisObras(
          irA: (
            detalle: Textos.sinObrasDetalle,
            boton: Textos.irALaGaleria,
            alTocar: () => setState(() => _pestana = Principal.galeria),
          ),
        ),
      ),
      const Pestana(
        titulo: Textos.mapa,
        corto: Textos.mapaCorto,
        icono: Icon(Icons.map_outlined),
        contenido: Mapa(),
      ),
      const Pestana(titulo: Textos.tienda, icono: Pestana.iconoDeTienda, contenido: Tienda()),
    ],
  );
}
