import 'dart:async';

import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../datos/textos.dart';
import '../comun.dart';
import '../enlaces.dart';

/// Los créditos de Gramonia (gramonia_core, iguales en todos los juegos), con
/// el título de este juego y sus líneas propias.
class Creditos extends StatefulWidget {
  const Creditos({super.key, this.alFinal = false});

  /// Al terminar el juego: después de [espera] vuelven solos a la portada.
  final bool alFinal;

  static const espera = Duration(seconds: 12);

  @override
  State<Creditos> createState() => _CreditosState();
}

class _CreditosState extends State<Creditos> {
  Timer? _vuelta;

  @override
  void initState() {
    super.initState();
    if (widget.alFinal) _vuelta = Timer(Creditos.espera, _volver);
  }

  void _volver() {
    // Si se está abriendo otra cosa encima (o ya se está yendo), no se interrumpe.
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) volverAPortada(context);
  }

  @override
  void dispose() {
    _vuelta?.cancel();
    super.dispose();
  }

  /// Con el canal nativo propio (sin url_launcher). Si no abre, avisa.
  Future<bool> _abrirCuentos(Uri link) async {
    final mensajero = ScaffoldMessenger.of(context);
    final abrio = await abrirEnlace(link.toString());
    if (!abrio) {
      mensajero.showSnackBar(const SnackBar(content: Text(Textos.creditosSinNavegador)));
    }
    return abrio;
  }

  @override
  Widget build(BuildContext context) {
    return CreditsScreen(
      gameName: Textos.creditosTitulo,
      version: Textos.version.replaceFirst('v', ''),
      background: 'assets/fondos/gramonia.webp',
      logo: const FittedBox(
        fit: BoxFit.scaleDown,
        child: TituloLila(Textos.creditosTitulo, tamano: 36),
      ),
      extras: Textos.creditosExtras,
      openLink: _abrirCuentos,
    );
  }
}
