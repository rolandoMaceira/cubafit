import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Resorte definido como en UIKit/SwiftUI: [response] es el periodo en
/// segundos (rapidez), [damping] la razon de amortiguacion (1 = sin rebote).
SpringDescription appleSpring({required double response, double damping = 1}) {
  final stiffness = math.pow(2 * math.pi / response, 2).toDouble();
  return SpringDescription(mass: 1, stiffness: stiffness, damping: 4 * math.pi * damping / response);
}

/// Valores de referencia de Apple para cada tipo de interaccion.
abstract final class Springs {
  /// Resorte por defecto de la interfaz: critico, sin rebote.
  static final ui = appleSpring(response: 0.35);

  /// Respuesta a toques: rapido y sin rebote.
  static final press = appleSpring(response: 0.2);

  /// Interacciones con impulso (lanzar, soltar): ligero rebote.
  static final momentum = appleSpring(response: 0.35, damping: 0.8);

  /// Hojas y cajones.
  static final sheet = appleSpring(response: 0.3, damping: 0.8);
}

/// Si el usuario pidio reducir movimiento, los resortes se sustituyen por
/// fundidos cortos o saltos directos.
bool reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Proyecta donde se detendria un lanzamiento con desaceleracion
/// exponencial (formula de UIScrollView). [velocity] en unidades/segundo.
double projectMomentum(double velocity, {double decelerationRate = 0.998}) =>
    (velocity / 1000) * decelerationRate / (1 - decelerationRate);

/// Resistencia progresiva al pasar un limite, en vez de un tope duro.
double rubberBand(double overshoot, double dimension) {
  const c = 0.55;
  return (overshoot * dimension * c) / (dimension + c * overshoot.abs());
}

/// Curva basada en un resorte, para APIs que solo aceptan [Curve]
/// (hojas modales, transiciones de ruta).
class SpringCurve extends Curve {
  SpringCurve(SpringDescription spring, {required Duration settle})
    : _sim = SpringSimulation(spring, 0, 1, 0),
      _settleSeconds = settle.inMicroseconds / Duration.microsecondsPerSecond;

  final SpringSimulation _sim;
  final double _settleSeconds;

  @override
  double transformInternal(double t) => _sim.x(t * _settleSeconds);
}

/// Anima un valor numerico con un resorte. Si el objetivo cambia a mitad de
/// animacion, el resorte parte del valor en pantalla y conserva su velocidad
/// en vez de reiniciarse: la interfaz nunca se bloquea ni da tirones.
class SpringValue extends StatefulWidget {
  const SpringValue({super.key, required this.value, required this.builder, this.from, this.child, this.spring});

  final double value;

  /// Valor inicial; si se indica, anima desde aqui al aparecer.
  final double? from;
  final SpringDescription? spring;
  final Widget? child;
  final Widget Function(BuildContext context, double value, Widget? child) builder;

  @override
  State<SpringValue> createState() => _SpringValueState();
}

class _SpringValueState extends State<SpringValue> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(vsync: this, value: widget.from ?? widget.value);

  @override
  void initState() {
    super.initState();
    if (widget.from != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _animateTo(widget.value);
      });
    }
  }

  @override
  void didUpdateWidget(SpringValue old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _animateTo(widget.value);
  }

  void _animateTo(double target) {
    if (reduceMotion(context)) {
      _c.value = target;
      return;
    }
    _c.animateWith(SpringSimulation(widget.spring ?? Springs.ui, _c.value, target, _c.velocity));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) => widget.builder(context, _c.value, child),
  );
}

/// Superficie tactil: responde al tocar (no al soltar) hundiendose, y al
/// soltar vuelve con un leve rebote. Se puede interrumpir en cualquier punto.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, required this.onTap, this.pressedScale = 0.96});

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(vsync: this, value: 1);

  void _to(double target, SpringDescription spring) {
    if (reduceMotion(context)) {
      _c.value = 1;
      return;
    }
    _c.animateWith(SpringSimulation(spring, _c.value, target, _c.velocity));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _to(widget.pressedScale, Springs.press) : null,
      onTapUp: enabled ? (_) => _to(1, Springs.momentum) : null,
      onTapCancel: enabled ? () => _to(1, Springs.momentum) : null,
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            }
          : null,
      child: AnimatedBuilder(
        animation: _c,
        child: Opacity(opacity: enabled ? 1 : 0.4, child: widget.child),
        builder: (context, child) => Transform.scale(scale: _c.value, child: child),
      ),
    );
  }
}
