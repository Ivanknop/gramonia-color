import 'package:material_ui/material_ui.dart';

import '../../datos/historia.dart';
import '../../datos/textos.dart';
import '../comun.dart';
import '../enlaces.dart';

/// La política de privacidad completa, legible sin internet, sobre el mapa (como los créditos).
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
    const cuerpo = TextStyle(fontSize: 15, height: 1.4, color: Tema.morado);
    return Scaffold(
      backgroundColor: Tema.crema,
      appBar: AppBar(title: const Text(Textos.privacidad), backgroundColor: Colors.transparent),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Opacity(
            key: Key('fondo-privacidad'),
            opacity: 0.28,
            child: Image(image: AssetImage(imagenProvisoria), fit: BoxFit.cover),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                children: [
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TituloLila(Textos.privacidadTitulo, tamano: 32),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Gobi(alto: 96),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Tema.lilaSuave,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(14),
                            child: Text(
                              Textos.privacidadIntro,
                              style: TextStyle(fontSize: 15, height: 1.35, color: Tema.morado),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Tema.crema.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Tema.lilaSuave, width: 2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (titulo, parrafos) in Textos.privacidadSecciones) ...[
                            const SizedBox(height: 16),
                            Text(
                              titulo,
                              style: const TextStyle(
                                fontFamily: Tema.fuenteTitulos,
                                fontSize: 18,
                                height: 1.2,
                                color: Tema.lila,
                              ),
                            ),
                            for (final p in parrafos) ...[
                              const SizedBox(height: 6),
                              Text(p, style: cuerpo),
                            ],
                          ],
                          const SizedBox(height: 20),
                          const Text(
                            Textos.privacidadActualizada,
                            style: TextStyle(
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              color: Tema.gris,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    Textos.privacidadWeb,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Tema.morado),
                  ),
                  Semantics(
                    link: true,
                    child: GestureDetector(
                      key: const Key('enlace-privacidad-web'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _abrirWeb(context),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                        child: Text(
                          Textos.privacidadUrl,
                          textAlign: TextAlign.center,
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
        ],
      ),
    );
  }
}
