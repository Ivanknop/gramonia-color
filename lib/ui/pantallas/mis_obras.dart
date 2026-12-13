import 'package:material_ui/material_ui.dart';

import '../../datos/textos.dart';
import '../../engine/dificultad.dart';
import '../../engine/guardar.dart';
import '../../engine/motor.dart';
import '../../estado/obras.dart';
import '../comun.dart';
import '../galeria.dart';
import '../miniatura.dart';
import '../selector_dificultad.dart';
import '../timelapse.dart';
import 'pintar.dart';

/// Desde la portada, quien juega todavía no está en la historia: el vacío no ofrece la galería.
class PantallaMisObras extends StatelessWidget {
  const PantallaMisObras({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      title: const Text(Textos.misObras),
      actions: const [ContadorPlumas()],
    ),
    bottomNavigationBar: const BarraPortada(),
    body: const MisObras(),
  );
}

/// Adónde lleva el estado vacío: un texto que invita y el botón que lleva ahí.
typedef IrA = ({String detalle, String boton, VoidCallback alTocar});

class MisObras extends StatelessWidget {
  const MisObras({super.key, this.irA});

  /// Sin esto, el vacío solo invita a empezar en alguno de los modos.
  final IrA? irA;

  @override
  Widget build(BuildContext context) {
    final dep = Dependencias.of(context);
    return ListenableBuilder(
      listenable: dep.progreso,
      builder: (context, _) {
        final obras = clasificarObras(dep.progreso.cuadros, dep.catalogo.ids);
        if (obras.enProgreso.isEmpty && obras.terminadas.isEmpty) {
          return _Vacio(irA: irA);
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (obras.enProgreso.isNotEmpty) ...[
              _Seccion(Textos.enProgreso(obras.enProgreso.length)),
              for (final o in obras.enProgreso) _TarjetaObra(obra: o),
            ],
            if (obras.terminadas.isNotEmpty) ...[
              _Seccion(Textos.terminadas(obras.terminadas.length)),
              for (final o in obras.terminadas) _TarjetaObra(obra: o),
            ],
          ],
        );
      },
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion(this.titulo);
  final String titulo;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 8),
    child: Text(
      titulo,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Tema.morado),
    ),
  );
}

class _TarjetaObra extends StatelessWidget {
  const _TarjetaObra({required this.obra});
  final Obra obra;

  @override
  Widget build(BuildContext context) {
    final catalogo = Dependencias.of(context).catalogo;
    // Las variantes del modo libre se leen recién al mostrarlas.
    final dificultad = obra.progreso.dificultad;
    final enMemoria = catalogo.obtenerDeObra(obra.cuadroId, dificultad: dificultad);
    if (enMemoria != null) return _Tarjeta(obra: obra, cuadro: enMemoria);
    return FutureBuilder<Cuadro?>(
      future: catalogo.cuadroDeObra(obra.cuadroId, dificultad: dificultad),
      builder: (context, c) =>
          c.data == null ? const SizedBox.shrink() : _Tarjeta(obra: obra, cuadro: c.data!),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.obra, required this.cuadro});
  final Obra obra;
  final Cuadro cuadro;

  @override
  Widget build(BuildContext context) {
    final libre = dificultadDe(obra.cuadroId);
    final dificultad = Dependencias.of(context).catalogo
        .dificultadDeObra(obra.cuadroId, rehecha: obra.progreso.dificultad);
    final pintadas = sanearPintadas(cuadro, obra.progreso.pintadas);
    final terminada = obra.progreso.terminado;
    final pct = porcentajeCompletado(cuadro, pintadas);
    final detalle = terminada
        ? Textos.terminadaEl(fechaCorta(obra.progreso.completadoEn))
        : Textos.ultimaPincelada(fechaCorta(obra.progreso.actualizadoEn));

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Semantics(
              button: true,
              label: '${cuadro.meta.titulo}, ${terminada ? 'terminada' : '$pct%'}',
              excludeSemantics: true,
              child: InkWell(
                onTap: () => abrir<void>(context, Pintar(cuadroId: obra.cuadroId)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Miniatura(cuadro: cuadro, pintadas: pintadas),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cuadro.meta.titulo,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Tema.morado,
                              ),
                            ),
                            if (dificultad != null)
                              Text(
                                libre != null
                                    ? Textos.etiquetaLibre(dificultad.nombre)
                                    : Textos.etiquetaRehecha(dificultad.nombre),
                                style: const TextStyle(fontSize: 12, color: Tema.lilaApagado),
                              ),
                            const SizedBox(height: 4),
                            Text(detalle, style: const TextStyle(fontSize: 13, color: Tema.gris)),
                            if (!terminada) ...[
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: pct / 100,
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(3),
                                color: Tema.lilaApagado,
                                backgroundColor: const Color(0xFFEEEEEE),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        terminada ? Textos.obraConColor : '$pct%',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: terminada ? Tema.verde : const Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (terminada)
              _Acciones(cuadroId: obra.cuadroId, dificultad: libre ?? obra.progreso.dificultad),
          ],
        ),
      ),
    );
  }
}

class _Acciones extends StatelessWidget {
  const _Acciones({required this.cuadroId, this.dificultad});

  final String cuadroId;

  /// Dificultad en que se pintó (null = la de la historia).
  final String? dificultad;

  Future<void> _rehacer(BuildContext context) async {
    final dep = Dependencias.of(context);
    final navegador = Navigator.of(context);
    final d = await elegirDificultad(
      context,
      titulo: Textos.rehacerElegir,
      aviso: Textos.rehacerAviso,
      actual: dificultad,
    );
    if (d == null) return;
    final clave = dep.progreso.rehacer(cuadroId, d.id);
    await dep.catalogo.cuadroDeObra(clave, dificultad: d.id);
    await navegador.push(MaterialPageRoute<void>(builder: (_) => Pintar(cuadroId: clave)));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
    child: Wrap(
      alignment: WrapAlignment.end,
      spacing: 4,
      runSpacing: 4,
      children: [
        TextButton.icon(
          onPressed: () => abrir<void>(context, PantallaTimelapse(cuadroId: cuadroId)),
          icon: const Icon(Icons.slow_motion_video, size: 18),
          label: const Text(Textos.verComoLoPinte),
        ),
        if (sePuedeGuardar(cuadroId, terminada: true)) BotonGuardarObra(clave: cuadroId),
        TextButton.icon(
          key: Key('rehacer-$cuadroId'),
          onPressed: () => _rehacer(context),
          icon: const IconoEspiral(tamano: 18),
          label: const Text(Textos.rehacer),
        ),
      ],
    ),
  );
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.irA});
  final IrA? irA;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            Textos.sinObras,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Tema.morado),
          ),
          const SizedBox(height: 12),
          Text(
            irA?.detalle ?? Textos.sinObrasPortada,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: Color(0xFF666666)),
          ),
          if (irA case final ir?) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: ir.alTocar, child: Text(ir.boton)),
          ],
        ],
      ),
    ),
  );
}
