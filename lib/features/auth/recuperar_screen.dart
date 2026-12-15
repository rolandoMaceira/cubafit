import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/auth_service.dart';
import '../../data/servicios.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';

/// 7 · Recuperar contraseña.
class RecuperarScreen extends StatefulWidget {
  const RecuperarScreen({super.key, this.email, this.enviado = false});

  final String? email;

  /// Abre directamente en «Revisa tu correo» (vistas previas).
  final bool enviado;

  @override
  State<RecuperarScreen> createState() => _RecuperarScreenState();
}

class _RecuperarScreenState extends State<RecuperarScreen> {
  late final _email = TextEditingController(text: widget.email);
  late bool _enviado = widget.enviado;
  bool _reenviado = false;
  bool _enviando = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _enviar({bool reenvio = false}) async {
    final email = _email.text.trim();
    if (!correoValido(email)) {
      HapticFeedback.heavyImpact();
      avisar(context, 'Escribe un correo válido.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _enviando = true);
    try {
      await Servicios.of(context).auth.recuperarContrasena(email);
      if (mounted) {
        setState(() {
          _enviado = true;
          _reenviado = reenvio;
        });
      }
    } on AuthFallo catch (e) {
      if (mounted) avisar(context, e.mensaje);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final email = _email.text.trim();
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, NeuInsets.bottom(context, 32)),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: NeuBackButton(label: 'Volver a iniciar sesión'),
          ),
          const SizedBox(height: 34),
          Center(
            child: ExcludeSemantics(
              child: NeuBox.raised(
                context,
                n: 10,
                width: 150,
                height: 150,
                circle: true,
                alignment: Alignment.center,
                child: NeuBox.inset(
                  context,
                  n: 6,
                  width: 110,
                  height: 110,
                  circle: true,
                  alignment: Alignment.center,
                  child: NeuIcon(_enviado ? Ico.mail : Ico.lock, size: 44, stroke: 1.7, color: c.accent),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          if (!_enviado) ...[
            const TituloPaso(
              '¿Olvidaste tu contraseña?',
              'Escribe tu correo y te enviaremos un enlace para crear una nueva.',
              size: 26,
              center: true,
              gap: 8,
            ),
            const SizedBox(height: 22),
            NeuTextField(
              label: 'Correo electrónico',
              controller: _email,
              hint: 'tu@correo.com',
              height: 52,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _enviar(),
            ),
            const SizedBox(height: 22),
            NeuButton(label: 'Enviar enlace', loading: _enviando, onPressed: _enviar),
          ] else ...[
            Semantics(
              header: true,
              child: Text(
                'Revisa tu correo',
                textAlign: TextAlign.center,
                style: NeuText.outfit(26, weight: FontWeight.w700, color: c.text),
              ),
            ),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                style: NeuText.sans(15, color: c.textMuted, height: 1.45),
                children: [
                  const TextSpan(text: 'Si hay una cuenta con '),
                  TextSpan(
                    text: email.isEmpty ? 'tu correo' : email,
                    style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: ', recibirás un enlace en unos minutos.'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            NeuButton(label: 'Volver a iniciar sesión', onPressed: () => Navigator.of(context).maybePop()),
            const SizedBox(height: 22),
            NeuButton.secondary(
              label: _reenviado ? 'Enlace reenviado' : 'Reenviar enlace',
              loading: _enviando,
              onPressed: _reenviado ? () {} : () => _enviar(reenvio: true),
            ),
          ],
        ],
      ),
    );
  }
}
