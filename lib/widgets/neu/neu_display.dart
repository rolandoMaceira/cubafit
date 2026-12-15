import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/neu_theme.dart';
import 'neu_box.dart';
import 'neu_icon.dart';

/// Tarjeta elevada: profundidad 6 y radio 20 salvo que se diga otra cosa.
class NeuCard extends StatelessWidget {
  const NeuCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 20,
    this.depth = 6,
    this.onTap,
    this.inset = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double depth;
  final VoidCallback? onTap;

  /// Tarjeta hundida (seleccionada o vacía, como «Cena» sin registrar).
  final bool inset;

  @override
  Widget build(BuildContext context) {
    final box = inset
        ? NeuBox.inset(context, n: depth, radius: radius, padding: padding, child: child)
        : NeuBox.raised(context, n: depth, radius: radius, padding: padding, child: child);
    if (onTap == null) return box;
    return Pressable(onTap: onTap, pressedScale: 0.98, child: box);
  }
}

/// Hueco hundido para un ícono (40 × 40, radio 13 en las tarjetas).
class NeuIconWell extends StatelessWidget {
  const NeuIconWell({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
    this.radius = 13,
    this.iconSize = 20,
    this.stroke = 2,
    this.raised = false,
  });

  final String icon;
  final Color color;
  final double size;
  final double radius;
  final double iconSize;
  final double stroke;

  /// Elevado en vez de hundido (p. ej. la opción elegida en Objetivo).
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final child = NeuIcon(icon, size: iconSize, color: color, stroke: stroke);
    return raised
        ? NeuBox.raised(
            context,
            n: 3,
            width: size,
            height: size,
            radius: radius,
            alignment: Alignment.center,
            child: child,
          )
        : NeuBox.inset(
            context,
            n: 3,
            width: size,
            height: size,
            radius: radius,
            alignment: Alignment.center,
            child: child,
          );
  }
}

/// Barra de progreso: pista hundida y relleno de color.
class NeuProgressBar extends StatelessWidget {
  const NeuProgressBar({super.key, required this.value, required this.color, this.height = 8, this.depth = 2});

  /// De 0 a 1 (se recorta si se pasa).
  final double value;
  final Color color;
  final double height;
  final double depth;

  @override
  Widget build(BuildContext context) {
    return NeuBox.inset(
      context,
      n: depth,
      height: height,
      radius: height,
      clip: true,
      child: SpringValue(
        value: value.clamp(0, 1),
        builder: (context, v, _) => FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: v.clamp(0, 1),
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height)),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de un macro: nombre, «82 / 140 g» y su barra.
class MacroBar extends StatelessWidget {
  const MacroBar({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
    required this.color,
    this.unit = 'g',
  });

  final String label;
  final double value;
  final double goal;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: NeuText.sans(13, color: c.textMuted)),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              text: value.round().toString(),
              style: NeuText.outfit(18, color: c.text),
              children: [
                TextSpan(
                  text: ' / ${goal.round()} $unit',
                  style: NeuText.outfit(12, weight: FontWeight.w500, color: c.textMuted),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.fade,
            softWrap: false,
          ),
          const SizedBox(height: 8),
          NeuProgressBar(value: goal == 0 ? 0 : value / goal, color: color),
        ],
      ),
    );
  }
}

/// Anillo de progreso (el `stroke-dasharray` del diseño), empieza arriba.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.size,
    required this.radius,
    required this.stroke,
    this.color,
    this.trackColor,
    this.child,
  });

  final double value;
  final double size;

  /// Radio de la circunferencia, medido al centro del trazo.
  final double radius;
  final double stroke;
  final Color? color;
  final Color? trackColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return SizedBox(
      width: size,
      height: size,
      child: SpringValue(
        value: value.clamp(0, 1),
        builder: (context, v, child) => CustomPaint(
          painter: _RingPainter(v.clamp(0, 1), radius, stroke, color ?? c.accent, trackColor ?? c.track),
          child: child,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.radius, this.stroke, this.color, this.track);

  final double value;
  final double radius;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, paint..color = track);
    if (value <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * value,
      false,
      paint
        ..color = color
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.value != value || o.color != color || o.track != track || o.radius != radius || o.stroke != stroke;
}

/// Anillo repartido en tramos consecutivos (p. ej. el reparto de macros),
/// con extremos rectos. Empieza arriba y va en sentido horario.
class SegmentedRing extends StatelessWidget {
  const SegmentedRing({
    super.key,
    required this.segments,
    required this.size,
    required this.radius,
    required this.stroke,
    this.child,
  });

  /// Pares (fracción, color); las fracciones deberían sumar 1.
  final List<(double, Color)> segments;
  final double size;
  final double radius;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _SegmentsPainter(segments, radius, stroke),
      child: Center(child: child),
    ),
  );
}

class _SegmentsPainter extends CustomPainter {
  _SegmentsPainter(this.segments, this.radius, this.stroke);

  final List<(double, Color)> segments;
  final double radius;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    var start = -math.pi / 2;
    for (final (f, color) in segments) {
      final sweep = 2 * math.pi * f;
      canvas.drawArc(rect, start, sweep, false, paint..color = color);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_SegmentsPainter o) => o.segments != segments || o.radius != radius || o.stroke != stroke;
}

/// Fila de lista dentro de una tarjeta agrupada: texto, valor y chevron,
/// con separador inferior salvo en la última.
class NeuListRow extends StatelessWidget {
  const NeuListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.leading,
    this.trailing,
    this.onTap,
    this.divider = true,
    this.chevron = true,
    this.valueBold = false,
    this.padding = const EdgeInsets.symmetric(vertical: 13),
  });

  final String title;
  final String? subtitle;
  final String? value;
  final Widget? leading;

  /// Sustituye al valor y al chevron (p. ej. un interruptor).
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool divider;
  final bool chevron;

  /// Valor en negrita y color de texto (metas) o apagado (preferencias).
  final bool valueBold;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final row = Container(
      padding: padding,
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: c.divider)) : null,
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: subtitle == null
                ? Text(title, style: NeuText.sans(15, color: c.text))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: NeuText.sans(15, color: c.text)),
                      const SizedBox(height: 1),
                      Text(subtitle!, style: NeuText.sans(12, color: c.textMuted)),
                    ],
                  ),
          ),
          if (trailing != null)
            trailing!
          else ...[
            if (value != null) ...[
              const SizedBox(width: 12),
              Text(
                value!,
                style: valueBold
                    ? NeuText.sans(14, weight: FontWeight.w600, color: c.text)
                    : NeuText.sans(14, color: c.textMuted),
              ),
            ],
            if (chevron) ...[
              const SizedBox(width: 12),
              NeuIcon(Ico.chevron, size: 16, color: c.textMuted, stroke: 2.2),
            ],
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: row),
    );
  }
}

/// Fila con casilla de una lista de comprobación agrupada (retos del coach,
/// lista de la compra): casilla cuadrada, texto y borde inferior salvo en
/// la última.
class NeuCheckRow extends StatelessWidget {
  const NeuCheckRow({
    super.key,
    required this.label,
    this.subtitle,
    this.trailing,
    required this.checked,
    required this.onToggle,
    this.divider = true,
    this.tachar = false,
  });

  final String label;
  final String? subtitle;
  final String? trailing;
  final bool checked;
  final VoidCallback onToggle;
  final bool divider;

  /// Tacha el texto y atenúa la fila al marcarla (lista de la compra).
  final bool tachar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      toggled: checked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
        child: Opacity(
          opacity: tachar && checked ? 0.6 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: c.divider)) : null),
            child: Row(
              children: [
                NeuBox(
                  width: 24,
                  height: 24,
                  radius: 8,
                  color: checked ? c.accent : c.bg,
                  insetShadows: checked ? null : Neu.inset(c, 2, blur: 4),
                  alignment: Alignment.center,
                  child: checked ? NeuIcon(Ico.check, size: 13, stroke: 3, color: c.onAccent) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: NeuText.sans(14, weight: FontWeight.w600, color: c.text).copyWith(
                          decoration: tachar && checked ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (subtitle != null) Text(subtitle!, style: NeuText.sans(12, color: c.textMuted)),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  Text(trailing!, style: NeuText.sans(13, color: c.textSoft)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Punto de color de 10 px (leyendas de macros).
class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {super.key, this.size = 10});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Cifra en Outfit con su unidad pequeña y apagada: «2,000 kcal».
class ValueWithUnit extends StatelessWidget {
  const ValueWithUnit(
    this.value,
    this.unit, {
    super.key,
    this.size = 19,
    this.unitSize = 13,
    this.weight = FontWeight.w600,
    this.color,
    this.unitWeight = FontWeight.w500,
    this.unitFamilySans = false,
  });

  final String value;
  final String unit;
  final double size;
  final double unitSize;
  final FontWeight weight;
  final Color? color;
  final FontWeight unitWeight;

  /// La unidad en DM Sans en lugar de Outfit.
  final bool unitFamilySans;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final unitStyle = unitFamilySans
        ? NeuText.sans(unitSize, weight: unitWeight, color: c.textMuted)
        : NeuText.outfit(unitSize, weight: unitWeight, color: c.textMuted);
    return Text.rich(
      TextSpan(
        // El espacio va con la cifra, como en el HTML del diseño.
        text: '$value ',
        style: NeuText.outfit(size, weight: weight, color: color ?? c.text),
        children: [TextSpan(text: unit, style: unitStyle)],
      ),
    );
  }
}

/// Miniatura de comida en un marco hundido (48 × 48, radio 14).
class FoodThumb extends StatelessWidget {
  const FoodThumb(this.asset, {super.key, this.size = 48, this.radius = 14, this.semanticLabel});

  final String asset;
  final double size;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => NeuBox.inset(
    context,
    n: 3,
    width: size,
    height: size,
    radius: radius,
    padding: const EdgeInsets.all(3),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius - 3),
      child: Image.asset(
        asset,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: semanticLabel,
      ),
    ),
  );
}

/// Título de sección (Outfit 17–18) con enlace opcional a la derecha.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.size = 17, this.action});

  final String title;
  final double size;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = Text(title, style: NeuText.outfit(size, color: context.neu.text));
    if (action == null) return t;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: t),
        const SizedBox(width: 12),
        action!,
      ],
    );
  }
}
