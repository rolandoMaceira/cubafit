import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/fechas.dart';
import '../../data/auth_service.dart';
import '../../data/servicios.dart';
import '../../widgets/neu/neu.dart';
import '../auth/iniciar_sesion_screen.dart';
import '../legal/legal_screen.dart';
import 'onboarding_widgets.dart';
import 'plan.dart';

/// Seguridad de una contraseña de 0 a 4, con la regla del diseño.
int seguridadContrasena(String p) {
  var score = 0;
  if (p.length >= 8) score++;
  if (RegExp('[A-Z]').hasMatch(p) && RegExp('[a-z]').hasMatch(p)) score++;
  if (RegExp(r'\d').hasMatch(p)) score++;
  if (RegExp('[^A-Za-z0-9]').hasMatch(p) || p.length >= 12) score++;
  return score;
}

/// 5 · Crear cuenta (onboarding 4/4).
class CrearCuentaScreen extends StatefulWidget {
  const CrearCuentaScreen({super.key, required this.perfil});

  final PerfilInicial perfil;

  @override
  State<CrearCuentaScreen> createState() => _CrearCuentaScreenState();
}

class _CrearCuentaScreenState extends State<CrearCuentaScreen> {
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _ver = false;
  bool _terminos = false;
  bool _enviando = false;

  void _leer(Widget pantalla) => Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => pantalla));

  late final _verTerminos = TapGestureRecognizer()..onTap = () => _leer(LegalScreen.terminos());
  late final _verPrivacidad = TapGestureRecognizer()..onTap = () => _leer(LegalScreen.privacidad());

  @override
  void initState() {
    super.initState();
    _pass.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _pass.dispose();
    _verTerminos.dispose();
    _verPrivacidad.dispose();
    super.dispose();
  }

  String? _validar() {
    if (_nombre.text.trim().isEmpty) return 'Escribe tu nombre.';
    if (!correoValido(_email.text)) return 'Escribe un correo válido.';
    if (_pass.text.length < 8) return 'La contraseña debe tener al menos 8 caracteres.';
    if (!_terminos) return 'Para continuar, acepta los términos y la política de privacidad.';
    return null;
  }

  Future<void> _crear() async {
    final invalido = _validar();
    if (invalido != null) {
      HapticFeedback.heavyImpact();
      avisar(context, invalido);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _enviando = true);
    final email = _email.text.trim();
    try {
      final r = await Servicios.of(context).auth
          .crearCuenta(nombre: _nombre.text.trim(), email: email, password: _pass.text, perfil: widget.perfil);
      // Con sesión, la puerta de autenticación abre la app sola.
      if (r == ResultadoRegistro.confirmarCorreo && mounted) {
        Navigator.of(context)
          ..popUntil((route) => route.isFirst)
          ..push(
            CupertinoPageRoute<void>(
              builder: (_) => IniciarSesionScreen(
                email: email,
                aviso: 'Te enviamos un correo a $email. Confírmalo y vuelve aquí para entrar.',
              ),
            ),
          );
      }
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
    final perfil = widget.perfil;
    final m = perfil.plan.metas;
    final score = seguridadContrasena(_pass.text);
    final colores = [c.shadowDark, c.protein, c.carbs, c.today, c.accent];
    const etiquetas = [
      'Usa al menos 8 caracteres, con números y mayúsculas',
      'Débil',
      'Regular',
      'Buena',
      'Muy segura',
    ];

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 8),
            child: const PasoProgreso(paso: 4, backLabel: 'Volver al plan'),
          ),
          Expanded(
            child: AutofillGroup(
              child: ListView(
                padding: EdgeInsets.fromLTRB(24, 12, 24, NeuInsets.bottom(context, 24)),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  const TituloPaso(
                    'Guarda tu plan',
                    'Crea tu cuenta para no perder tus metas y registrar desde cualquier teléfono.',
                  ),
                  const SizedBox(height: 16),
                  NeuBox.inset(
                    context,
                    n: 4,
                    radius: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        NeuIconWell(
                          icon: Ico.check,
                          color: c.accent,
                          size: 36,
                          radius: 12,
                          iconSize: 18,
                          stroke: 2.4,
                          raised: true,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: NeuText.sans(13, color: c.text, height: 1.4),
                              children: [
                                TextSpan(
                                  text: '${miles(m.kcal)} kcal al día',
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text:
                                      ' · P ${m.proteina.round()} g · C ${m.carb.round()} g · G ${m.grasa.round()} g\n',
                                ),
                                TextSpan(
                                  text: [
                                    perfil.objetivo.etiqueta,
                                    if (perfil.objetivo == Objetivo.perder)
                                      'ritmo ${perfil.ritmo.etiqueta.toLowerCase()}',
                                  ].join(' · '),
                                  style: TextStyle(color: c.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  NeuTextField(
                    label: 'Nombre',
                    controller: _nombre,
                    hint: '¿Cómo te llamas?',
                    autofillHints: const [AutofillHints.givenName],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  NeuTextField(
                    label: 'Correo electrónico',
                    controller: _email,
                    hint: 'tu@correo.com',
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  NeuTextField(
                    label: 'Contraseña',
                    controller: _pass,
                    hint: 'Mínimo 8 caracteres',
                    obscure: !_ver,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _crear(),
                    trailing: OjoContrasena(visible: _ver, onTap: () => setState(() => _ver = !_ver)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 0; i < 4; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 6,
                            decoration: BoxDecoration(
                              color: i < score ? colores[score] : c.divider,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _pass.text.isEmpty ? etiquetas[0] : 'Seguridad: ${etiquetas[score]}',
                    style: NeuText.sans(12, color: c.textMuted),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _terminos = !_terminos),
                    child: Semantics(
                      checked: _terminos,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NeuCheckbox(value: _terminos, onChanged: (v) => setState(() => _terminos = v)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: NeuText.sans(13, color: c.textSoft, height: 1.45),
                                children: [
                                  const TextSpan(text: 'Acepto los '),
                                  TextSpan(
                                    text: 'términos',
                                    recognizer: _verTerminos,
                                    style: TextStyle(color: c.accent, fontWeight: FontWeight.w600),
                                  ),
                                  const TextSpan(text: ' y la '),
                                  TextSpan(
                                    text: 'política de privacidad',
                                    recognizer: _verPrivacidad,
                                    style: TextStyle(color: c.accent, fontWeight: FontWeight.w600),
                                  ),
                                  const TextSpan(text: '.'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  NeuButton(label: 'Crear cuenta', loading: _enviando, onPressed: _crear),
                  const SizedBox(height: 16),
                  const Separador('o regístrate con'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: NeuButton.secondary(
                          label: 'Google',
                          onPressed: () => avisar(context, 'El registro con Google estará disponible pronto.'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: NeuButton.secondary(
                          label: 'Apple',
                          onPressed: () => avisar(context, 'El registro con Apple estará disponible pronto.'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PieEnlace(
                    texto: '¿Ya tienes cuenta? ',
                    enlace: 'Inicia sesión',
                    onTap: () =>
                        Navigator.of(context)
                            .push(CupertinoPageRoute<void>(builder: (_) => const IniciarSesionScreen())),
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

/// Botón del ojo para mostrar u ocultar la contraseña (44 × 44).
class OjoContrasena extends StatelessWidget {
  const OjoContrasena({super.key, required this.visible, required this.onTap});

  final bool visible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: visible ? 'Ocultar contraseña' : 'Mostrar contraseña',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(child: NeuIcon(Ico.eye, size: 20, stroke: 1.9, color: context.neu.textMuted)),
      ),
    ),
  );
}

/// «¿Ya tienes cuenta? Inicia sesión», centrado.
class PieEnlace extends StatelessWidget {
  const PieEnlace({super.key, required this.texto, required this.enlace, required this.onTap});

  final String texto;
  final String enlace;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Center(
      child: Semantics(
        link: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Text.rich(
            TextSpan(
              style: NeuText.sans(14, color: c.textMuted),
              children: [
                TextSpan(text: texto),
                TextSpan(
                  text: enlace,
                  style: TextStyle(color: c.accent, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
