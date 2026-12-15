import 'package:flutter/material.dart';

import '../../widgets/neu/neu.dart';

/// Botón redondo de volver (48 px), el de todas las pantallas internas.
class NeuBackButton extends StatelessWidget {
  const NeuBackButton({super.key, this.label = 'Volver', this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      NeuIconButton(icon: Ico.back, label: label, onPressed: onPressed ?? () => Navigator.of(context).maybePop());
}

/// Volver + barra de avance hundida + «n de 4».
class PasoProgreso extends StatelessWidget {
  const PasoProgreso({super.key, required this.paso, this.total = 4, this.backLabel = 'Volver'});

  final int paso;
  final int total;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Row(
      children: [
        NeuBackButton(label: backLabel),
        const SizedBox(width: 16),
        Expanded(
          child: Semantics(
            label: 'Paso $paso de $total',
            excludeSemantics: true,
            child: NeuProgressBar(value: paso / total, color: c.accent, height: 10),
          ),
        ),
        const SizedBox(width: 16),
        ExcludeSemantics(
          child: Text(
            '$paso de $total',
            style: NeuText.sans(13, weight: FontWeight.w600, color: c.textMuted),
          ),
        ),
      ],
    );
  }
}

/// Título grande (Outfit 700) con su explicación debajo.
class TituloPaso extends StatelessWidget {
  const TituloPaso(this.titulo, this.texto, {super.key, this.size = 28, this.center = false, this.gap = 6});

  final String titulo;
  final String texto;
  final double size;
  final bool center;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final align = center ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            titulo,
            textAlign: align,
            style: NeuText.outfit(size, weight: FontWeight.w700, color: c.text),
          ),
        ),
        SizedBox(height: gap),
        Text(
          texto,
          textAlign: align,
          style: NeuText.sans(15, color: c.textMuted, height: 1.45),
        ),
      ],
    );
  }
}

/// Estructura de los pasos del onboarding: cabecera fija, contenido con
/// scroll y barra inferior con la acción principal.
class PasoScaffold extends StatelessWidget {
  const PasoScaffold({
    super.key,
    required this.header,
    required this.children,
    this.bottom,
    this.gap = 16,
    this.headerGap = 18,
  });

  final List<Widget> header;
  final List<Widget> children;
  final Widget? bottom;
  final double gap;
  final double headerGap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, w) in header.indexed) ...[if (i > 0) SizedBox(height: headerGap), w],
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(24, 12, 24, bottom == null ? NeuInsets.bottom(context, 24) : 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                for (final (i, w) in children.indexed) ...[if (i > 0) SizedBox(height: gap), w],
              ],
            ),
          ),
          ?bottom,
        ],
      ),
    );
  }
}

/// Etiqueta de campo (14, seminegrita) con su contenido 8 px debajo.
class Campo extends StatelessWidget {
  const Campo({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: NeuText.sans(14, weight: FontWeight.w600, color: context.neu.text),
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}

/// Casilla de verificación como la del navegador: 22 px, acento al marcarla.
class NeuCheckbox extends StatelessWidget {
  const NeuCheckbox({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: value ? c.accent : c.bg,
          borderRadius: BorderRadius.circular(3),
          border: value ? null : Border.all(color: c.textMuted, width: 1.5),
        ),
        child: value ? Center(child: NeuIcon(Ico.check, size: 18, color: c.onAccent, stroke: 3.2)) : null,
      ),
    );
  }
}

/// Línea «—— o regístrate con ——».
class Separador extends StatelessWidget {
  const Separador(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final linea = Expanded(child: Container(height: 1, color: c.shadowDark));
    return Row(
      children: [
        linea,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(texto, style: NeuText.sans(13, color: c.textMuted)),
        ),
        linea,
      ],
    );
  }
}

/// Aviso breve al pie (errores del servidor, etc.).
void avisar(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensaje)));
}
