import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/neu_theme.dart';
import 'neu_box.dart';
import 'neu_icon.dart';

enum NeuButtonKind {
  /// Relleno de acento, con sombra fuerte (acción principal).
  primary,

  /// Del color del fondo y elevado.
  secondary,
}

/// Botón ancho del diseño: 58 px de alto y radio 20 en el principal.
class NeuButton extends StatelessWidget {
  const NeuButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = NeuButtonKind.primary,
    this.height = 58,
    this.radius = 20,
    this.color,
    this.textColor,
    this.icon,
    this.fontSize = 16,
    this.loading = false,
    this.padding = EdgeInsets.zero,
  });

  const NeuButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52,
    this.radius = 18,
    this.color,
    this.textColor,
    this.icon,
    this.fontSize = 15,
    this.loading = false,
    this.padding = EdgeInsets.zero,
  }) : kind = NeuButtonKind.secondary;

  final String label;
  final VoidCallback? onPressed;
  final NeuButtonKind kind;
  final double height;
  final double radius;
  final Color? color;
  final Color? textColor;
  final String? icon;
  final double fontSize;

  /// Muestra un indicador en lugar del texto y no responde a toques.
  final bool loading;

  /// Relleno interior (para botones que se ajustan a su texto).
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final primary = kind == NeuButtonKind.primary;
    final fg = textColor ?? (primary ? c.onAccent : c.text);
    final label = loading
        ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
        : Text(
            this.label,
            style: NeuText.sans(fontSize, weight: FontWeight.w600, color: fg),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: loading ? this.label : null,
      child: Pressable(
        onTap: loading ? () {} : onPressed,
        pressedScale: 0.98,
        child: NeuBox(
          height: height,
          radius: radius,
          color: primary ? (color ?? c.accent) : color,
          shadows: primary ? Neu.filled(c) : Neu.raised(c, 5),
          alignment: Alignment.center,
          padding: padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null && !loading) ...[
                NeuIcon(icon!, size: 20, color: fg, stroke: 2.2),
                const SizedBox(width: 10),
              ],
              Flexible(child: label),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón redondo con ícono (volver, campana, − / +). 48 px por defecto.
class NeuIconButton extends StatelessWidget {
  const NeuIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 48,
    this.iconSize = 20,
    this.depth = 5,
    this.stroke = 2,
    this.color,
    this.fill,
    this.filledShadow = false,
  });

  final String icon;

  /// Texto para lectores de pantalla (el `aria-label` del diseño).
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final double depth;
  final double stroke;
  final Color? color;

  /// Relleno de color (p. ej. el + del agua); si falta, el del fondo.
  final Color? fill;

  /// Usa la sombra fuerte de los botones rellenos.
  final bool filledShadow;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        onTap: onPressed,
        pressedScale: 0.94,
        child: NeuBox(
          width: size,
          height: size,
          circle: true,
          color: fill,
          shadows: filledShadow
              ? Neu.filled(c, n: depth, darkBlur: depth * 2 + 2, lightBlur: depth * 2)
              : Neu.raised(c, depth),
          alignment: Alignment.center,
          child: NeuIcon(icon, size: iconSize, color: color ?? c.text, stroke: stroke),
        ),
      ),
    );
  }
}

/// Control segmentado: contenedor hundido y la opción elegida elevada.
class NeuSegmented<T> extends StatelessWidget {
  const NeuSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.labelOf,
    this.hintOf,
    this.height = 46,
    this.fontSize = 15,
  });

  final List<T> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final String Function(T) labelOf;

  /// Segunda línea pequeña (como «−0.35 kg/sem»).
  final String Function(T)? hintOf;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuBox.inset(
      context,
      n: 4,
      radius: 18,
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          for (final (i, o) in options.indexed) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _Segment(
                label: labelOf(o),
                hint: hintOf?.call(o),
                on: o == selected,
                height: height,
                fontSize: fontSize,
                onTap: () => onChanged(o),
                colors: c,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.hint,
    required this.on,
    required this.height,
    required this.fontSize,
    required this.onTap,
    required this.colors,
  });

  final String label;
  final String? hint;
  final bool on;
  final double height;
  final double fontSize;
  final VoidCallback onTap;
  final NeuColors colors;

  @override
  Widget build(BuildContext context) {
    final fg = on ? colors.accent : colors.textMuted;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: height,
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: BorderRadius.circular(14),
            boxShadow: on ? Neu.raised(colors, 3).map((s) => s.toBoxShadow()).toList() : const [],
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: NeuText.sans(hint == null ? fontSize : 14, weight: FontWeight.w600, color: fg),
              ),
              if (hint != null) ...[
                const SizedBox(height: 1),
                Text(
                  hint!,
                  style: NeuText.sans(11, weight: FontWeight.w500, color: fg),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Par de botones − / + de 46 px (o el tamaño indicado).
class NeuStepper extends StatelessWidget {
  const NeuStepper({
    super.key,
    required this.onLess,
    required this.onMore,
    required this.lessLabel,
    required this.moreLabel,
    this.size = 46,
    this.gap = 12,
    this.iconSize = 18,
    this.depth = 4,
    this.stroke = 2.4,
  });

  final VoidCallback? onLess;
  final VoidCallback? onMore;
  final String lessLabel;
  final String moreLabel;
  final double size;
  final double gap;
  final double iconSize;
  final double depth;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Repetir(
          onStep: onLess,
          child: NeuIconButton(
            icon: Ico.minus,
            label: lessLabel,
            onPressed: onLess,
            size: size,
            iconSize: iconSize,
            depth: depth,
            stroke: stroke,
          ),
        ),
        SizedBox(width: gap),
        _Repetir(
          onStep: onMore,
          child: NeuIconButton(
            icon: Ico.plus,
            label: moreLabel,
            onPressed: onMore,
            size: size,
            iconSize: iconSize,
            depth: depth,
            stroke: stroke,
            color: c.accent,
          ),
        ),
      ],
    );
  }
}

/// Al mantener pulsado, repite el paso cada vez más rápido.
class _Repetir extends StatefulWidget {
  const _Repetir({required this.onStep, required this.child});

  final VoidCallback? onStep;
  final Widget child;

  @override
  State<_Repetir> createState() => _RepetirState();
}

class _RepetirState extends State<_Repetir> {
  Timer? _timer;
  int _pasos = 0;

  void _start() {
    _pasos = 0;
    _tick();
  }

  void _tick() {
    widget.onStep?.call();
    _pasos++;
    final ms = _pasos < 5 ? 160 : (_pasos < 20 ? 80 : 40);
    _timer = Timer(Duration(milliseconds: ms), _tick);
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onStep == null) return widget.child;
    return GestureDetector(
      onLongPressStart: (_) => _start(),
      onLongPressEnd: (_) => _stop(),
      onLongPressCancel: _stop,
      child: widget.child,
    );
  }
}

/// Interruptor: pista hundida de 56 × 32 y botón de 24 px.
class NeuSwitch extends StatelessWidget {
  const NeuSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.compacto = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  /// 52 × 30 con botón de 22 (Recordatorios) en vez de 56 × 32.
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final ancho = compacto ? 52.0 : 56.0, alto = compacto ? 30.0 : 32.0, boton = compacto ? 22.0 : 24.0;
    return Semantics(
      toggled: value,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: NeuBox.inset(
          context,
          n: 3,
          width: ancho,
          height: alto,
          radius: alto / 2,
          color: c.bg,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                top: 4,
                left: value ? ancho - boton - 4 : 4,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: boton,
                  height: boton,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? c.accent : c.bg,
                    boxShadow: [
                      NeuShadow(2, 2, 4, c.shadowDarkStrong).toBoxShadow(),
                      NeuShadow(-1, -1, 3, c.shadowLight).toBoxShadow(),
                    ],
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

/// Chip seleccionable: elevado si está libre, hundido y en acento si está
/// elegido (la regla general del diseño).
class NeuChip extends StatelessWidget {
  const NeuChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.radius = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.fontSize = 13,
    this.color,
    this.depth = 3,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  /// Color del texto; por defecto acento si está elegido.
  final Color? color;
  final double depth;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final fg = color ?? (selected ? c.accent : c.textSoft);
    final text = Text(
      label,
      style: NeuText.sans(fontSize, weight: FontWeight.w600, color: fg),
    );
    final box = selected || onTap == null
        ? NeuBox.inset(context, n: depth, radius: radius, padding: padding, child: text)
        : NeuBox.raised(context, n: depth, radius: radius, padding: padding, child: text);
    if (onTap == null) return box;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: box),
    );
  }
}

/// Campo de texto hundido: 50 px de alto y radio 16.
class NeuTextField extends StatelessWidget {
  const NeuTextField({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.keyboardType,
    this.obscure = false,
    this.autofillHints,
    this.onChanged,
    this.trailing,
    this.textInputAction,
    this.onSubmitted,
    this.leading,
    this.height = 50,
    this.autofocus = false,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w400,
    this.depth = 4,
    this.radius = 16,
    this.focusNode,
    this.maxLines = 1,
  });

  final TextEditingController? controller;
  final String? hint;

  /// Etiqueta en negrita encima del campo.
  final String? label;
  final TextInputType? keyboardType;
  final bool obscure;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;
  final Widget? leading;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final double height;
  final bool autofocus;
  final double fontSize;
  final FontWeight fontWeight;
  final double depth;
  final double radius;
  final FocusNode? focusNode;

  /// Más de una línea: el campo crece hacia abajo y Intro baja de línea.
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final field = NeuBox.inset(
      context,
      n: depth,
      height: height,
      radius: radius,
      color: c.bg,
      child: Row(
        children: [
          if (leading != null) Padding(padding: const EdgeInsets.only(left: 16), child: leading),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
              maxLines: maxLines,
              obscureText: obscure,
              autofillHints: autofillHints,
              onChanged: onChanged,
              autofocus: autofocus,
              textInputAction: maxLines > 1 ? TextInputAction.newline : textInputAction,
              onSubmitted: onSubmitted,
              focusNode: focusNode,
              style: NeuText.sans(fontSize, weight: fontWeight, color: c.text),
              cursorColor: c.accent,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: NeuText.sans(fontSize, color: c.textMuted),
                contentPadding: EdgeInsets.fromLTRB(leading == null ? 16 : 12, maxLines > 1 ? 14 : 0, trailing == null ? 16 : 4, maxLines > 1 ? 14 : 0),
              ),
            ),
          ),
          if (trailing != null) Padding(padding: const EdgeInsets.only(right: 3), child: trailing),
        ],
      ),
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label!,
          style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
        ),
        const SizedBox(height: 8),
        field,
      ],
    );
  }
}

/// Enlace de texto en acento (el `<a>` del diseño).
class NeuLink extends StatelessWidget {
  const NeuLink(this.label, {super.key, required this.onTap, this.fontSize = 14, this.padding = EdgeInsets.zero});

  final String label;
  final VoidCallback onTap;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Text(
          label,
          style: NeuText.sans(fontSize, weight: FontWeight.w600, color: context.neu.accent),
        ),
      ),
    ),
  );
}
