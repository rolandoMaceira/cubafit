import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/neu_theme.dart';
import 'neu_box.dart';
import 'neu_controls.dart';
import 'neu_icon.dart';

/// Foto recortada para cubrir su caja (`object-fit: cover`) con marcas
/// encima, colocadas por fracciones de la imagen original. Así la misma
/// posición sirve en cualquier recorte.
class FotoConMarcas extends StatefulWidget {
  const FotoConMarcas({super.key, required this.imagen, this.marcas = const [], this.color});

  final ImageProvider imagen;

  /// (posición 0–1 en la foto, widget centrado en ese punto).
  final List<(Offset, Widget)> marcas;

  /// Fondo mientras carga la foto.
  final Color? color;

  @override
  State<FotoConMarcas> createState() => _FotoConMarcasState();
}

class _FotoConMarcasState extends State<FotoConMarcas> {
  Size? _tam;
  ImageStream? _stream;
  late final _listener = ImageStreamListener((info, _) {
    if (mounted) setState(() => _tam = Size(info.image.width.toDouble(), info.image.height.toDouble()));
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolver();
  }

  @override
  void didUpdateWidget(FotoConMarcas old) {
    super.didUpdateWidget(old);
    if (old.imagen != widget.imagen) _resolver();
  }

  void _resolver() {
    _stream?.removeListener(_listener);
    _stream = widget.imagen.resolve(createLocalImageConfiguration(context))..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final tam = _tam;
      final w = box.maxWidth, h = box.maxHeight;
      Offset? proyectar(Offset p) {
        if (tam == null) return null;
        final s = math.max(w / tam.width, h / tam.height);
        final dx = (w - tam.width * s) / 2, dy = (h - tam.height * s) / 2;
        return Offset(dx + p.dx * tam.width * s, dy + p.dy * tam.height * s);
      }

      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(child: ColoredBox(color: widget.color ?? const Color(0xFF26302A))),
          Positioned.fill(
            child: Image(image: widget.imagen, fit: BoxFit.cover, excludeFromSemantics: true),
          ),
          for (final (p, marca) in widget.marcas)
            if (proyectar(p) case final c?)
              Positioned(
                left: c.dx,
                top: c.dy,
                child: FractionalTranslation(translation: const Offset(-0.5, -0.5), child: marca),
              ),
        ],
      );
    },
  );
}

/// Dos botones al pie como `flex-grow: 1` y `flex-grow: 2` de CSS: cada uno
/// parte del ancho de su texto y el espacio sobrante se reparte 1 : 2.
class BotonesPie extends StatelessWidget {
  const BotonesPie({
    super.key,
    required this.secundario,
    required this.principal,
    required this.onSecundario,
    required this.onPrincipal,
    this.relleno = 0,
    this.principalCargando = false,
  });

  final String secundario;
  final String principal;
  final VoidCallback? onSecundario;
  final VoidCallback? onPrincipal;

  /// Relleno horizontal de cada botón en el HTML (12 si es un `<button>`).
  final double relleno;
  final bool principalCargando;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      double ancho(String t) =>
          (TextPainter(
            text: TextSpan(
              text: t,
              style: NeuText.sans(15, weight: FontWeight.w600),
            ),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
          )..layout()).width +
          relleno;
      const gap = 12.0;
      final a = ancho(secundario), b = ancho(principal);
      final libre = math.max(0.0, box.maxWidth - gap - a - b);
      final wa = math.min(a + libre / 3, box.maxWidth / 2 - gap / 2);
      return Row(
        children: [
          SizedBox(
            width: wa,
            child: NeuButton.secondary(label: secundario, height: 56, onPressed: onSecundario),
          ),
          const SizedBox(width: gap),
          Expanded(
            child: NeuButton(
              label: principal,
              height: 56,
              radius: 18,
              fontSize: 15,
              loading: principalCargando,
              onPressed: onPrincipal,
            ),
          ),
        ],
      );
    },
  );
}

/// − 140 g + dentro de un carril hundido.
class MiniStepper extends StatelessWidget {
  const MiniStepper({
    super.key,
    required this.texto,
    required this.onLess,
    required this.onMore,
    this.boton = 34,
    this.ancho = 52,
    this.fontSize = 14,
    this.lessLabel = 'Restar gramos',
    this.moreLabel = 'Sumar gramos',
  });

  final String texto;
  final VoidCallback? onLess;
  final VoidCallback? onMore;
  final double boton;
  final double ancho;
  final double fontSize;
  final String lessLabel;
  final String moreLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    Widget b(String icono, String label, VoidCallback? onTap, Color color) => Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: NeuBox.raised(
            context,
            n: 2,
            width: boton,
            height: boton,
            radius: boton == 34 ? 11 : 10,
            alignment: Alignment.center,
            child: NeuIcon(icono, size: 14, stroke: 2.6, color: color),
          ),
        ),
      ),
    );
    return NeuBox(
      radius: 14,
      padding: const EdgeInsets.all(3),
      insetShadows: Neu.inset(c, 2, blur: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          b(Ico.minus, lessLabel, onLess, c.text),
          const SizedBox(width: 4),
          SizedBox(
            width: ancho,
            child: Text(
              texto,
              textAlign: TextAlign.center,
              style: NeuText.sans(fontSize, weight: FontWeight.w600, color: c.text),
            ),
          ),
          const SizedBox(width: 4),
          b(Ico.plus, moreLabel, onMore, c.accent),
        ],
      ),
    );
  }
}
