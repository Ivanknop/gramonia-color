import 'package:material_ui/material_ui.dart';

import '../../datos/textos.dart';
import '../comun.dart';
import '../enlaces.dart';

/// La política de privacidad completa, legible sin internet.
class PantallaPrivacidad extends StatelessWidget {
  const PantallaPrivacidad({super.key});

  Future<void> _abrirWeb(BuildContext context) async {
    final mensajero = ScaffoldMessenger.of(context);
    if (!await abrirEnlace(Textos.privacidadUrl)) {
      mensajero.showSnackBar(const SnackBar(content: Text(Textos.creditosSinNavegador)));
    }
  }

  @override
  Widget build(BuildContext context) {
    const cuerpo = TextStyle(fontSize: 15, height: 1.35, color: Tema.morado);
    return Scaffold(
      backgroundColor: Tema.crema,
      appBar: AppBar(title: const Text(Textos.privacidad), backgroundColor: Colors.transparent),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: TituloLila(Textos.privacidadTitulo, tamano: 30),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                Textos.privacidadIntro,
                style: TextStyle(fontSize: 16, height: 1.35, color: Tema.morado),
              ),
              for (final (titulo, parrafos) in Textos.privacidadSecciones) ...[
                const SizedBox(height: 20),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Tema.lila,
                  ),
                ),
                for (final p in parrafos) ...[const SizedBox(height: 6), Text(p, style: cuerpo)],
              ],
              const SizedBox(height: 24),
              const Text(
                Textos.privacidadActualizada,
                style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: Tema.gris),
              ),
              const SizedBox(height: 16),
              const Text(Textos.privacidadWeb, style: cuerpo),
              Semantics(
                link: true,
                child: GestureDetector(
                  key: const Key('enlace-privacidad-web'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _abrirWeb(context),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      Textos.privacidadUrl,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Tema.lila,
                        decoration: TextDecoration.underline,
                        decorationColor: Tema.lila,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
