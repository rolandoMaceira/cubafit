import 'package:flutter/material.dart';

import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'chat_logica.dart';

/// Charla con el coach: preguntas libres y respuestas de la IA.
class ChatCoachScreen extends StatefulWidget {
  const ChatCoachScreen({
    super.key,
    required this.mensajes,
    required this.sugerencias,
    required this.onEnviar,
    this.escribiendo = false,
    this.onBorrar,
    this.error,
  });

  final List<MensajeCoach> mensajes;

  /// Respuestas rápidas que se ofrecen debajo del último mensaje.
  final List<String> sugerencias;
  final ValueChanged<String> onEnviar;

  /// El coach está pensando la respuesta.
  final bool escribiendo;
  final VoidCallback? onBorrar;

  /// Aviso bajo la charla si la última pregunta no se pudo contestar.
  final String? error;

  @override
  State<ChatCoachScreen> createState() => _ChatCoachScreenState();
}

class _ChatCoachScreenState extends State<ChatCoachScreen> {
  final _texto = TextEditingController();
  final _foco = FocusNode();

  @override
  void dispose() {
    _texto.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _enviar([String? directo]) {
    final t = (directo ?? _texto.text).trim();
    if (t.isEmpty || widget.escribiendo) return;
    widget.onEnviar(t);
    _texto.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final vacio = widget.mensajes.isEmpty;
    // La lista va al revés para que lo más nuevo quede abajo sin tener que desplazarla.
    final items = <Widget>[
      if (widget.error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(widget.error!, style: NeuText.sans(12, color: c.fat, height: 1.4)),
        ),
      if (widget.escribiendo) const _Escribiendo(),
      if (!widget.escribiendo && widget.sugerencias.isNotEmpty && !vacio)
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 2),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [for (final s in widget.sugerencias) NeuChip(label: s, onTap: () => _enviar(s))],
          ),
        ),
      for (final m in widget.mensajes.reversed) _Burbuja(mensaje: m),
    ];

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Tu coach', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text('Nutrición y entrenamiento', style: NeuText.sans(12, color: c.textMuted)),
                    ],
                  ),
                ),
                widget.onBorrar == null || vacio
                    ? const SizedBox(width: 48)
                    : NeuIconButton(icon: Ico.undo, label: 'Empezar de nuevo', onPressed: widget.onBorrar),
              ],
            ),
          ),
          Expanded(
            child: vacio
                ? _Bienvenida(onPregunta: _enviar, deshabilitado: widget.escribiendo, escribiendo: widget.escribiendo, error: widget.error)
                : ListView(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    children: items,
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            child: Text(
              'El coach usa IA: orienta, pero no sustituye a un médico ni a un nutricionista.',
              textAlign: TextAlign.center,
              style: NeuText.sans(11, color: c.textMuted),
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(20, 10, 20, NeuInsets.bottom(context, 10)),
            child: Row(
              children: [
                Expanded(
                  child: NeuTextField(
                    controller: _texto,
                    focusNode: _foco,
                    hint: 'Escríbele a tu coach…',
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) {
                      _enviar();
                      _foco.requestFocus();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                NeuIconButton(
                  icon: Ico.send,
                  label: 'Enviar',
                  color: c.onAccent,
                  fill: c.accent,
                  filledShadow: true,
                  onPressed: widget.escribiendo ? null : _enviar,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bienvenida extends StatelessWidget {
  const _Bienvenida({
    required this.onPregunta,
    required this.deshabilitado,
    required this.escribiendo,
    this.error,
  });

  final ValueChanged<String> onPregunta;
  final bool deshabilitado;
  final bool escribiendo;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      children: [
        NeuCard(
          radius: 26,
          depth: 8,
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NeuIconWell(icon: Ico.smile, color: c.accent, size: 44, radius: 14, raised: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('¿En qué te ayudo?', style: NeuText.outfit(20, weight: FontWeight.w700, color: c.text)),
                    const SizedBox(height: 4),
                    Text(
                      'Conozco tus metas, lo que llevas comido hoy y tu rutina. Pregúntame lo que quieras sobre tu dieta, tu entrenamiento o cómo mantener la constancia.',
                      style: NeuText.sans(13, color: c.textMuted, height: 1.45),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Prueba con…', style: NeuText.outfit(16, color: c.text)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final p in preguntasIniciales)
              NeuChip(label: p, onTap: deshabilitado ? null : () => onPregunta(p)),
          ],
        ),
        if (escribiendo) ...[const SizedBox(height: 18), const _Escribiendo()],
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(error!, style: NeuText.sans(12, color: c.fat, height: 1.4)),
        ],
      ],
    );
  }
}

class _Burbuja extends StatelessWidget {
  const _Burbuja({required this.mensaje});

  final MensajeCoach mensaje;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final yo = mensaje.esUsuario;
    final ancho = MediaQuery.sizeOf(context).width * 0.8;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: yo ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: ancho),
          child: Semantics(
            label: yo ? 'Tú: ${mensaje.texto}' : 'Coach: ${mensaje.texto}',
            excludeSemantics: true,
            child: yo
                ? NeuBox(
                    radius: 20,
                    color: c.accent,
                    shadows: Neu.filled(c),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    child: Text(mensaje.texto, style: NeuText.sans(14, color: c.onAccent, height: 1.4)),
                  )
                : NeuCard(
                    radius: 20,
                    depth: 4,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    child: SelectableText(mensaje.texto, style: NeuText.sans(14, color: c.text, height: 1.45)),
                  ),
          ),
        ),
      ),
    );
  }
}

class _Escribiendo extends StatelessWidget {
  const _Escribiendo();

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: NeuCard(
          radius: 20,
          depth: 3,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2.2, color: c.accent)),
              const SizedBox(width: 10),
              Text('Tu coach está escribiendo…', style: NeuText.sans(13, color: c.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
