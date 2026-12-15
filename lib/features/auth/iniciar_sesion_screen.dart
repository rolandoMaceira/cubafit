import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/auth_service.dart';
import '../../data/servicios.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/crear_cuenta_screen.dart';
import '../onboarding/datos_screen.dart';
import '../onboarding/onboarding_widgets.dart';
import '../onboarding/plan.dart';
import 'recuperar_screen.dart';

/// 6 · Iniciar sesión.
class IniciarSesionScreen extends StatefulWidget {
  const IniciarSesionScreen({super.key, this.email, this.aviso});

  /// Correo ya escrito (al volver de crear la cuenta).
  final String? email;

  /// Mensaje informativo arriba del formulario.
  final String? aviso;

  @override
  State<IniciarSesionScreen> createState() => _IniciarSesionScreenState();
}

class _IniciarSesionScreenState extends State<IniciarSesionScreen> {
  late final _email = TextEditingController(text: widget.email);
  final _pass = TextEditingController();
  bool _ver = false;
  bool _enviando = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    final email = _email.text.trim();
    final invalido = !correoValido(email)
        ? 'Escribe un correo válido.'
        : (_pass.text.isEmpty ? 'Escribe tu contraseña.' : null);
    if (invalido != null) {
      HapticFeedback.heavyImpact();
      avisar(context, invalido);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _enviando = true);
    try {
      // Al haber sesión, la puerta de autenticación abre la app.
      await Servicios.of(context).auth.iniciarSesion(email, _pass.text);
    } on AuthFallo catch (e) {
      HapticFeedback.heavyImpact();
      if (mounted) avisar(context, e.mensaje);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 8), child: const NeuBackButton()),
          Expanded(
            child: AutofillGroup(
              child: FillScroll(
                padding: EdgeInsets.fromLTRB(24, 12, 24, NeuInsets.bottom(context, 28)),
                gap: 30,
                top: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Hola de nuevo',
                        style: NeuText.outfit(30, weight: FontWeight.w700, color: c.text),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Inicia sesión para ver tu diario y tu progreso.',
                      style: NeuText.sans(15, color: c.textMuted),
                    ),
                    if (widget.aviso != null) ...[
                      const SizedBox(height: 18),
                      NeuCard(
                        inset: true,
                        depth: 4,
                        radius: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Text(
                          widget.aviso!,
                          style: NeuText.sans(13, weight: FontWeight.w600, color: c.accent, height: 1.4),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    NeuTextField(
                      label: 'Correo electrónico',
                      controller: _email,
                      hint: 'tu@correo.com',
                      height: 52,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 18),
                    NeuTextField(
                      label: 'Contraseña',
                      controller: _pass,
                      hint: 'Tu contraseña',
                      height: 52,
                      obscure: !_ver,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _entrar(),
                      trailing: OjoContrasena(visible: _ver, onTap: () => setState(() => _ver = !_ver)),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: NeuLink(
                        '¿Olvidaste tu contraseña?',
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        onTap: () => Navigator.of(context)
                            .push(CupertinoPageRoute<void>(builder: (_) => RecuperarScreen(email: _email.text.trim()))),
                      ),
                    ),
                    const SizedBox(height: 18),
                    NeuButton(label: 'Iniciar sesión', loading: _enviando, onPressed: _entrar),
                  ],
                ),
                bottom: PieEnlace(
                  texto: '¿No tienes cuenta? ',
                  enlace: 'Empieza aquí',
                  onTap: () =>
                      Navigator.of(context)
                          .push(CupertinoPageRoute<void>(builder: (_) => DatosScreen(perfil: PerfilInicial()))),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
