import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/neu_theme.dart';
import 'neu_box.dart';
import 'neu_icon.dart';

/// Márgenes del lienzo de 390 × 844. El diseño no dibuja la barra de estado:
/// en el teléfono se respeta la zona segura sin sumar el margen completo.
abstract final class NeuInsets {
  static const side = 24.0;

  static double top(BuildContext context) => math.max(28, MediaQuery.viewPaddingOf(context).top + 8);

  static double bottom(BuildContext context, [double min = 26]) =>
      math.max(min, MediaQuery.viewPaddingOf(context).bottom + 8);

  /// Separación de la barra de pestañas flotante respecto al borde inferior.
  static double tabBarGap(BuildContext context) => bottom(context, 20);

  /// Relleno inferior de las pantallas con barra de pestañas (124 en el diseño).
  static double underTabBar(BuildContext context) => tabBarGap(context) + 104;
}

enum NeuTab { inicio, diario, progreso, perfil }

/// Barra de navegación flotante: 76 px, radio 28, con el botón de escanear
/// de 66 px sobresaliendo por arriba. La pestaña activa va hundida.
class NeuTabBar extends StatelessWidget {
  const NeuTabBar({super.key, required this.current, required this.onSelect, required this.onScan});

  final NeuTab current;
  final ValueChanged<NeuTab> onSelect;
  final VoidCallback onScan;

  static const _items = [
    (NeuTab.inicio, Ico.home, 'Inicio'),
    (NeuTab.diario, Ico.diary, 'Diario'),
    (NeuTab.progreso, Ico.chart, 'Progreso'),
    (NeuTab.perfil, Ico.user, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    Widget tab((NeuTab, String, String) t) {
      final on = t.$1 == current;
      final icon = NeuIcon(t.$2, size: 22, stroke: 1.9, color: on ? c.accent : c.textMuted);
      return Semantics(
        button: true,
        selected: on,
        label: t.$3,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelect(t.$1),
          child: on
              ? NeuBox.inset(context, n: 3, width: 48, height: 48, radius: 16, alignment: Alignment.center, child: icon)
              : SizedBox(width: 48, height: 48, child: Center(child: icon)),
        ),
      );
    }

    return NeuBox(
      height: 76,
      radius: 28,
      shadows: Neu.raised(c, 8, blur: 18),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          tab(_items[0]),
          tab(_items[1]),
          // El botón central sube 34 px por encima de la barra.
          Transform.translate(
            offset: const Offset(0, -17),
            child: Semantics(
              button: true,
              label: 'Escanear comida',
              excludeSemantics: true,
              child: Pressable(
                onTap: onScan,
                pressedScale: 0.94,
                child: NeuBox(
                  width: 66,
                  height: 66,
                  circle: true,
                  color: c.accent,
                  shadows: Neu.filled(c, darkBlur: 14, lightBlur: 14),
                  alignment: Alignment.center,
                  child: NeuIcon(Ico.scan, size: 28, stroke: 1.9, color: c.onAccent),
                ),
              ),
            ),
          ),
          tab(_items[2]),
          tab(_items[3]),
        ],
      ),
    );
  }
}

/// Barra fija al pie con la acción principal y sombra hacia arriba.
class NeuBottomBar extends StatelessWidget {
  const NeuBottomBar({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Container(
      padding: padding ?? EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context)),
      decoration: BoxDecoration(
        color: c.bg,
        boxShadow: [NeuShadow(0, -6, 14, c.shadowDark.withValues(alpha: 0.55)).toBoxShadow()],
      ),
      child: child,
    );
  }
}

/// Cabecera de pantalla interna: botón de volver, título y acción opcional.
class NeuHeader extends StatelessWidget {
  const NeuHeader({
    super.key,
    required this.title,
    this.onBack,
    this.backLabel = 'Volver',
    this.action,
    this.titleSize = 19,
    this.subtitle,
  });

  final String title;
  final VoidCallback? onBack;
  final String backLabel;
  final Widget? action;
  final double titleSize;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Row(
      children: [
        _BackButton(label: backLabel, onPressed: onBack ?? () => Navigator.of(context).maybePop()),
        const SizedBox(width: 16),
        Expanded(
          child: subtitle == null
              ? Text(title, style: NeuText.outfit(titleSize, color: c.text))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: NeuText.outfit(titleSize, color: c.text)),
                    Text(subtitle!, style: NeuText.sans(13, color: c.textMuted)),
                  ],
                ),
        ),
        ?action,
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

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
        child: NeuBox.raised(
          context,
          n: 5,
          width: 48,
          height: 48,
          circle: true,
          alignment: Alignment.center,
          child: NeuIcon(Ico.back, size: 20, color: c.text),
        ),
      ),
    );
  }
}
