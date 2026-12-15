import 'package:flutter/widgets.dart';

import '../../core/neu_theme.dart';

enum NeuDepth { flat, raised, inset }

/// Superficie neumórfica: el color del fondo más sombras elevadas
/// (por fuera) o hundidas (por dentro), como `box-shadow` de CSS.
class NeuBox extends StatelessWidget {
  const NeuBox({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.radius = 20,
    this.borderRadius,
    this.circle = false,
    this.color,
    this.shadows,
    this.insetShadows,
    this.clip = false,
    this.alignment,
  });

  /// Elevada con la receta simétrica de profundidad [n].
  factory NeuBox.raised(
    BuildContext context, {
    Key? key,
    required double n,
    double? blur,
    Widget? child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    double radius = 20,
    bool circle = false,
    Color? color,
    bool clip = false,
    AlignmentGeometry? alignment,
  }) => NeuBox(
    key: key,
    width: width,
    height: height,
    padding: padding,
    radius: radius,
    circle: circle,
    color: color,
    clip: clip,
    alignment: alignment,
    shadows: Neu.raised(context.neu, n, blur: blur),
    child: child,
  );

  /// Hundida con la receta simétrica de profundidad [n].
  factory NeuBox.inset(
    BuildContext context, {
    Key? key,
    required double n,
    double? blur,
    Widget? child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    double radius = 20,
    bool circle = false,
    Color? color,
    bool clip = false,
    AlignmentGeometry? alignment,
  }) => NeuBox(
    key: key,
    width: width,
    height: height,
    padding: padding,
    radius: radius,
    circle: circle,
    color: color,
    clip: clip,
    alignment: alignment,
    insetShadows: Neu.inset(context.neu, n, blur: blur),
    child: child,
  );

  final Widget? child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final double radius;

  /// Radios distintos por esquina; si se indica, manda sobre [radius].
  final BorderRadius? borderRadius;

  /// Radio del 50 %: sirve para botones redondos de cualquier tamaño.
  final bool circle;

  /// Relleno; por defecto el fondo (transparente si solo es hundida,
  /// porque en CSS esas cajas no declaran fondo).
  final Color? color;
  final List<NeuShadow>? shadows;
  final List<NeuShadow>? insetShadows;

  /// Recorta el contenido a la forma (imágenes, barras de progreso).
  final bool clip;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    final fill = color ?? (shadows != null || insetShadows == null ? context.neu.bg : null);
    final corners = circle ? null : (borderRadius ?? BorderRadius.circular(radius));

    Widget content = Padding(
      padding: padding ?? EdgeInsets.zero,
      child: alignment == null ? child : Align(alignment: alignment!, child: child),
    );
    if (clip) {
      content = circle ? ClipOval(child: content) : ClipRRect(borderRadius: corners!, child: content);
    }
    if (insetShadows != null) {
      content = CustomPaint(painter: _InsetShadowPainter(insetShadows!, corners, circle), child: content);
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: corners,
        boxShadow: shadows?.map((s) => s.toBoxShadow()).toList(),
      ),
      child: content,
    );
  }
}

/// Sombra interior: se recorta a la forma y se pinta un marco desplazado
/// y desenfocado, que es lo que hace `box-shadow: inset` en el navegador.
class _InsetShadowPainter extends CustomPainter {
  _InsetShadowPainter(this.shadows, this.corners, this.circle);

  final List<NeuShadow> shadows;
  final BorderRadius? corners;
  final bool circle;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = circle
        ? RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2))
        : corners!.toRRect(rect);
    canvas.save();
    canvas.clipRRect(shape);
    for (final s in shadows) {
      final spread = s.blur * 2 + s.dx.abs() + s.dy.abs();
      final frame = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(spread))
        ..addRRect(shape.shift(Offset(s.dx, s.dy)));
      final paint = Paint()..color = s.color;
      if (s.sigma > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, s.sigma);
      canvas.drawPath(frame, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InsetShadowPainter old) =>
      old.corners != corners || old.circle != circle || !_same(old.shadows, shadows);

  static bool _same(List<NeuShadow> a, List<NeuShadow> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final x = a[i], y = b[i];
      if (x.dx != y.dx || x.dy != y.dy || x.blur != y.blur || x.color != y.color) return false;
    }
    return true;
  }
}
