/// Modo libre: los cuadros que no son de la historia y los ya coloreados en ella, en la dificultad
/// que se elija. Pestañas: cuadros, mis obras y tienda (sin el tutorial de la historia).
library;

import 'package:material_ui/material_ui.dart';

import '../../datos/biomas.dart';
import '../../datos/textos.dart';
import '../../engine/dificultad.dart';
import '../../engine/motor.dart';
import '../comun.dart';
import '../pestanas.dart';
import '../selector_dificultad.dart';
import 'mis_obras.dart';
import 'pintar.dart';
import 'tienda.dart';

class ModoLibre extends StatefulWidget {
  const ModoLibre({super.key});

  static const cuadros = 0;
  static const misObras = 1;
  static const tienda = 2;

  @override
  State<ModoLibre> createState() => _ModoLibreState();
}

class _ModoLibreState extends State<ModoLibre> {
  int _pestana = ModoLibre.cuadros;

  void _ir(int pestana) => setState(() => _pestana = pestana);

  @override
  Widget build(BuildContext context) => PantallaConPestanas(
    actual: _pestana,
    alElegir: _ir,
    pestanas: [
      const Pestana(
        titulo: Textos.modoLibre,
        corto: Textos.libreCuadros,
        icono: Icon(Icons.photo_library_outlined),
        contenido: _Cuadros(),
      ),
      Pestana(
        titulo: Textos.misObras,
        icono: Pestana.iconoDeMisObras,
        contenido: MisObras(
          irA: (
            detalle: Textos.libreSinObras,
            boton: Textos.irALosCuadros,
            alTocar: () => _ir(ModoLibre.cuadros),
          ),
        ),
      ),
      const Pestana(
        titulo: Textos.tienda,
        icono: Pestana.iconoDeTienda,
        contenido: Tienda(conTutorial: false),
      ),
    ],
  );
}

class _Cuadros extends StatelessWidget {
  const _Cuadros();

  @override
  Widget build(BuildContext context) {
    final dep = Dependencias.of(context);
    return ListenableBuilder(
      listenable: dep.progreso,
      builder: (context, _) {
        final ids = cuadrosLibres(
          biomas,
          dep.progreso.completados,
          dep.catalogo.metas.map((m) => m.id),
        );
        if (ids.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(Textos.libreVacio, textAlign: TextAlign.center),
            ),
          );
        }
        return CustomScrollView(
          slivers: [
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Text(Textos.libreIntro, style: TextStyle(fontSize: 15, color: Tema.gris)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 180,
                  childAspectRatio: 0.62,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: ids.length,
                itemBuilder: (context, i) => _Tarjeta(cuadroId: ids[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}

Future<void> pintarLibre(BuildContext context, String cuadroId, {String? actual}) async {
  final catalogo = Dependencias.of(context).catalogo;
  final navegador = Navigator.of(context);
  final d = await elegirDificultad(
    context,
    titulo: Textos.libreElegir,
    actual: actual,
    conPlumas: true,
  );
  if (d == null) return;
  await catalogo.cargarVariante(cuadroId, d.id);
  await navegador.push(
    MaterialPageRoute<void>(builder: (_) => Pintar(cuadroId: idVariante(cuadroId, d.id))),
  );
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.cuadroId});
  final String cuadroId;

  @override
  Widget build(BuildContext context) {
    final meta = Dependencias.of(context).catalogo.meta(cuadroId)!;
    return Semantics(
      button: true,
      label: meta.titulo,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => pintarLibre(context, cuadroId),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: IlustracionCuadro(
                  cuadroId,
                  ancho: double.infinity,
                  alto: double.infinity,
                  cacheWidth: 360,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              meta.titulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, color: Tema.morado),
            ),
          ],
        ),
      ),
    );
  }
}
