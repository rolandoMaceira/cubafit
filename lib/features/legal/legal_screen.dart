import 'package:flutter/material.dart';

import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'legal_texto.dart';

/// Pantalla de lectura de un texto legal (términos o privacidad).
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.titulo, required this.secciones});

  LegalScreen.terminos({Key? key}) : this(key: key, titulo: 'Términos de uso', secciones: terminosDeUso);

  LegalScreen.privacidad({Key? key})
    : this(key: key, titulo: 'Política de privacidad', secciones: politicaDePrivacidad);

  final String titulo;
  final List<SeccionLegal> secciones;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(titulo, textAlign: TextAlign.center, style: NeuText.outfit(19, color: c.text)),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(24, 8, 24, NeuInsets.bottom(context, 28)),
              children: [
                Text('Última actualización: $kLegalActualizado', style: NeuText.sans(12, color: c.textMuted)),
                for (final s in secciones) ...[
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: Text(s.titulo, style: NeuText.outfit(17, color: c.text)),
                  ),
                  for (final p in s.parrafos) ...[
                    const SizedBox(height: 8),
                    Text(p, style: NeuText.sans(14, color: c.textSoft, height: 1.5)),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
