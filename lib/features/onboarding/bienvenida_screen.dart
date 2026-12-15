import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/app_info.dart';
import '../../widgets/neu/neu.dart';
import '../auth/iniciar_sesion_screen.dart';
import 'datos_screen.dart';
import 'plan.dart';

/// 1 · Bienvenida.
class BienvenidaScreen extends StatelessWidget {
  const BienvenidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Scaffold(
      body: FillScroll(
        padding: EdgeInsets.fromLTRB(28, NeuInsets.top(context) + 44, 28, NeuInsets.bottom(context, 36)),
        gap: 40,
        top: Column(
          children: [
            const SizedBox(height: 20),
            const _Emblema(),
            const SizedBox(height: 40),
            Semantics(
              header: true,
              child: Text(
                kNombreApp,
                style: NeuText.outfit(40, weight: FontWeight.w700, color: c.text).copyWith(letterSpacing: -0.5),
              ),
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                'Escanea tu plato y conoce al instante sus gramos, calorías y macros.',
                textAlign: TextAlign.center,
                style: NeuText.sans(17, color: c.textSoft, height: 1.5),
              ),
            ),
            const SizedBox(height: 40),
            const Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                NeuChip(label: 'Escanea'),
                NeuChip(label: 'Controla porciones'),
                NeuChip(label: 'Mide tu progreso'),
              ],
            ),
          ],
        ),
        bottom: Column(
          children: [
            NeuButton(
              label: 'Empezar',
              onPressed: () =>
                  Navigator.of(context)
                      .push(CupertinoPageRoute<void>(builder: (_) => DatosScreen(perfil: PerfilInicial()))),
            ),
            const SizedBox(height: 18),
            NeuLink(
              'Ya tengo una cuenta',
              fontSize: 15,
              padding: const EdgeInsets.all(8),
              onTap: () =>
                  Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => const IniciarSesionScreen())),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tres círculos: elevado, hundido y el botón verde con el escáner.
class _Emblema extends StatelessWidget {
  const _Emblema();

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return ExcludeSemantics(
      child: NeuBox.raised(
        context,
        n: 14,
        width: 260,
        height: 260,
        circle: true,
        alignment: Alignment.center,
        child: NeuBox.inset(
          context,
          n: 8,
          width: 200,
          height: 200,
          circle: true,
          alignment: Alignment.center,
          child: NeuBox(
            width: 112,
            height: 112,
            circle: true,
            color: c.accent,
            shadows: Neu.filled(c, darkBlur: 14, lightBlur: 14),
            alignment: Alignment.center,
            child: NeuIcon(Ico.scan, size: 52, stroke: 1.6, color: c.onAccent),
          ),
        ),
      ),
    );
  }
}
