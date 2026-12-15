import 'package:flutter/widgets.dart';

/// Pantalla con un bloque arriba y otro pegado abajo (`margin-top: auto`
/// en el diseño). Si no cabe, hace scroll en vez de desbordarse. No usa
/// medidas intrínsecas, que fallan con textos grandes.
class FillScroll extends StatelessWidget {
  const FillScroll({super.key, required this.top, required this.bottom, this.padding = EdgeInsets.zero, this.gap = 0});

  final Widget top;
  final Widget bottom;
  final EdgeInsets padding;

  /// Separación mínima entre los dos bloques.
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight - padding.vertical),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            top,
            Padding(
              padding: EdgeInsets.only(top: gap),
              child: bottom,
            ),
          ],
        ),
      ),
    ),
  );
}
