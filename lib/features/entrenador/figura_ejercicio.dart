import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Postura de una figura vista de perfil, mirando a la derecha.
///
/// Los ángulos van en grados medidos desde «hacia abajo» y son positivos hacia
/// delante (la derecha de la pantalla). El tronco se mide desde la vertical
/// hacia arriba: 0 = erguido, 90 = horizontal hacia delante, -90 = tumbado
/// boca arriba con la cabeza a la izquierda.
class Pose {
  const Pose({
    this.tronco = 0,
    this.brazo = 0,
    this.antebrazo = 0,
    this.muslo = 0,
    this.pierna = 0,
    this.cadera,
    this.muslo2,
    this.pierna2,
    this.talon = 0,
  });

  final double tronco, brazo, antebrazo, muslo, pierna;

  /// Posición de la cadera en el recuadro 0-1. Si es nula, la figura se apoya
  /// con el tobillo fijo en el suelo y la cadera sale de las piernas.
  final Offset? cadera;

  /// La pierna de atrás (zancadas); si no se da, solo se dibuja una.
  final double? muslo2, pierna2;

  /// Cuánto se levanta el talón del suelo (elevación de talones), en unidades del recuadro.
  final double talon;

  static Pose mezcla(Pose a, Pose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    double? l2(double? x, double? y) => x == null && y == null ? null : l(x ?? y!, y ?? x!);
    final Offset? cadera = a.cadera == null || b.cadera == null ? a.cadera ?? b.cadera : Offset.lerp(a.cadera, b.cadera, t);
    return Pose(
      tronco: l(a.tronco, b.tronco),
      brazo: l(a.brazo, b.brazo),
      antebrazo: l(a.antebrazo, b.antebrazo),
      muslo: l(a.muslo, b.muslo),
      pierna: l(a.pierna, b.pierna),
      cadera: cadera,
      muslo2: l2(a.muslo2, b.muslo2),
      pierna2: l2(a.pierna2, b.pierna2),
      talon: l(a.talon, b.talon),
    );
  }
}

enum Aparato { ninguno, barra, mancuerna, polea }

/// Un banco o un objeto fijo de la escena, en el recuadro 0-1.
class Mueble {
  const Mueble(Rect this.rect, {this.radio = 0.02}) : desde = null, hasta = null, grosor = 0;

  /// Un respaldo o barra inclinada.
  const Mueble.linea(Offset this.desde, Offset this.hasta, {this.grosor = 0.04}) : rect = null, radio = 0;

  final Rect? rect;
  final Offset? desde, hasta;
  final double radio, grosor;
}

/// Todo lo que hace falta para dibujar un movimiento.
class EscenaEjercicio {
  const EscenaEjercicio({
    required this.inicio,
    required this.fin,
    this.aparato = Aparato.ninguno,
    this.muebles = const [],
    this.ancla,
    this.tobillo = const Offset(0.42, 0.9),
  });

  final Pose inicio, fin;
  final Aparato aparato;
  final List<Mueble> muebles;

  /// De dónde tira la polea.
  final Offset? ancla;

  /// Dónde se apoya el tobillo cuando la cadera no tiene posición fija.
  final Offset tobillo;
}

const double _suelo = 0.9;
const double _largoPierna = 0.22, _largoMuslo = 0.23, _largoTronco = 0.3;
const double _largoBrazo = 0.16, _largoAntebrazo = 0.15, _largoPie = 0.07, _radioCabeza = 0.05;

Offset _dir(double grados) {
  final r = grados * math.pi / 180;
  return Offset(math.sin(r), math.cos(r));
}

/// Los puntos del esqueleto de una [Pose], en el recuadro 0-1.
class Esqueleto {
  Esqueleto(Pose p, Offset tobilloFijo) {
    final muslo = _dir(p.muslo) * _largoMuslo;
    final pierna = _dir(p.pierna) * _largoPierna;
    cadera =
        p.cadera ??
        tobilloFijo + Offset(0, -p.talon) - pierna - muslo;
    rodilla = cadera + muslo;
    tobillo = rodilla + pierna;
    final t = p.tronco * math.pi / 180;
    final arriba = Offset(math.sin(t), -math.cos(t));
    hombro = cadera + arriba * _largoTronco;
    cabeza = hombro + arriba * (_radioCabeza + 0.055);
    codo = hombro + _dir(p.brazo) * _largoBrazo;
    muneca = codo + _dir(p.antebrazo) * _largoAntebrazo;
    // El pie se mantiene horizontal salvo si la pierna está tumbada.
    final inclinado = p.cadera != null && p.pierna.abs() > 100;
    punta = p.talon > 0
        ? tobillo + Offset(math.sqrt(math.max(0, _largoPie * _largoPie - p.talon * p.talon)), p.talon)
        : tobillo + (inclinado ? _dir(p.pierna + 90) : const Offset(1, 0)) * _largoPie;
    if (p.muslo2 != null) {
      rodilla2 = cadera + _dir(p.muslo2!) * _largoMuslo;
      tobillo2 = rodilla2! + _dir(p.pierna2 ?? p.muslo2!) * _largoPierna;
      punta2 = tobillo2! + const Offset(1, 0) * _largoPie;
    }
  }

  late final Offset cadera, rodilla, tobillo, hombro, cabeza, codo, muneca, punta;
  Offset? rodilla2, tobillo2, punta2;
}

/// Anima una [EscenaEjercicio]: pausa en la postura inicial, va a la final,
/// pausa y vuelve. [fase] devuelve de 0 a 1 la posición de la animación.
class FiguraEjercicio extends StatefulWidget {
  const FiguraEjercicio({
    super.key,
    required this.escena,
    this.alCambiarFase,
    this.quieta = false,
    this.cuerpo,
    this.acento,
  });

  final EscenaEjercicio escena;

  /// Avisa cuando la figura va hacia la postura final (true) o vuelve (false).
  final ValueChanged<bool>? alCambiarFase;

  /// Sin animación (si la persona pidió reducir el movimiento): muestra la postura final.
  final bool quieta;

  /// Colores; por defecto los del tema.
  final Color? cuerpo, acento;

  @override
  State<FiguraEjercicio> createState() => _FiguraEjercicioState();
}

class _FiguraEjercicioState extends State<FiguraEjercicio> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  bool? _ida;

  @override
  void initState() {
    super.initState();
    _ctl.addListener(_avisar);
    if (!widget.quieta) _ctl.repeat();
  }

  void _avisar() {
    final ida = _ctl.value < 0.55;
    if (ida != _ida) {
      _ida = ida;
      widget.alCambiarFase?.call(ida);
    }
  }

  @override
  void didUpdateWidget(FiguraEjercicio old) {
    super.didUpdateWidget(old);
    if (widget.quieta && _ctl.isAnimating) {
      _ctl.stop();
    } else if (!widget.quieta && !_ctl.isAnimating) {
      _ctl.repeat();
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  /// 0 = postura inicial, 1 = final, con una pausa en cada extremo.
  static double progreso(double v) {
    if (v < 0.1) return 0;
    if (v < 0.5) return Curves.easeInOut.transform((v - 0.1) / 0.4);
    if (v < 0.6) return 1;
    if (v < 1.0) return 1 - Curves.easeInOut.transform((v - 0.6) / 0.4);
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final tinta = widget.cuerpo ?? c.onSurface;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctl,
        builder: (context, _) => CustomPaint(
          painter: PintorFigura(
            escena: widget.escena,
            avance: widget.quieta ? 1 : progreso(_ctl.value),
            cuerpo: tinta,
            acento: widget.acento ?? c.primary,
            mueble: tinta.withValues(alpha: 0.14),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class PintorFigura extends CustomPainter {
  PintorFigura({
    required this.escena,
    required this.avance,
    required this.cuerpo,
    required this.acento,
    required this.mueble,
  });

  final EscenaEjercicio escena;
  final double avance;
  final Color cuerpo, acento, mueble;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height);
    // La escena se encuadra para que quepa entera en todo el movimiento.
    final caja = _encuadre();
    final escala = math.min(1.5, math.min(1 / caja.width, 1 / caja.height)) * lado;
    final centro = Offset(size.width / 2, size.height / 2);
    Offset px(Offset o) => centro + (o - caja.center) * escala;
    final grosor = escala * 0.034;

    // Suelo.
    final pSuelo = Paint()
      ..color = mueble
      ..strokeWidth = escala * 0.012
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(px(Offset(caja.left, _suelo + 0.012)), px(Offset(caja.right, _suelo + 0.012)), pSuelo);

    for (final m in escena.muebles) {
      if (m.rect == null) {
        canvas.drawLine(
          px(m.desde!),
          px(m.hasta!),
          Paint()
            ..color = mueble
            ..strokeWidth = m.grosor * escala
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }
      final r = Rect.fromPoints(px(m.rect!.topLeft), px(m.rect!.bottomRight));
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(m.radio * escala)), Paint()..color = mueble);
    }

    final pose = Pose.mezcla(escena.inicio, escena.fin, avance);
    final e = Esqueleto(pose, escena.tobillo);

    final hueso = Paint()
      ..color = cuerpo
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final lejano = Paint()
      ..color = cuerpo.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Pierna de atrás.
    if (e.rodilla2 != null) {
      canvas.drawPath(
        Path()
          ..moveTo(px(e.cadera).dx, px(e.cadera).dy)
          ..lineTo(px(e.rodilla2!).dx, px(e.rodilla2!).dy)
          ..lineTo(px(e.tobillo2!).dx, px(e.tobillo2!).dy)
          ..lineTo(px(e.punta2!).dx, px(e.punta2!).dy),
        lejano,
      );
    }

    // Polea: el cable va de la muñeca al ancla.
    if (escena.aparato == Aparato.polea && escena.ancla != null) {
      canvas.drawLine(
        px(e.muneca),
        px(escena.ancla!),
        Paint()
          ..color = acento.withValues(alpha: 0.7)
          ..strokeWidth = escala * 0.01
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(px(escena.ancla!), escala * 0.018, Paint()..color = mueble);
    }

    // Pierna cercana, tronco y brazo.
    canvas.drawPath(
      Path()
        ..moveTo(px(e.hombro).dx, px(e.hombro).dy)
        ..lineTo(px(e.cadera).dx, px(e.cadera).dy)
        ..lineTo(px(e.rodilla).dx, px(e.rodilla).dy)
        ..lineTo(px(e.tobillo).dx, px(e.tobillo).dy)
        ..lineTo(px(e.punta).dx, px(e.punta).dy),
      hueso,
    );
    canvas.drawCircle(px(e.cabeza), escala * 0.052, Paint()..color = cuerpo);
    canvas.drawPath(
      Path()
        ..moveTo(px(e.hombro).dx, px(e.hombro).dy)
        ..lineTo(px(e.codo).dx, px(e.codo).dy)
        ..lineTo(px(e.muneca).dx, px(e.muneca).dy),
      Paint()
        ..color = acento
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Articulaciones.
    final junta = Paint()..color = cuerpo.withValues(alpha: 0.55);
    for (final p in [e.rodilla, e.cadera]) {
      canvas.drawCircle(px(p), grosor * 0.55, junta);
    }

    switch (escena.aparato) {
      case Aparato.barra:
        canvas.drawCircle(px(e.muneca), escala * 0.058, Paint()..color = acento.withValues(alpha: 0.22));
        canvas.drawCircle(
          px(e.muneca),
          escala * 0.058,
          Paint()
            ..color = acento
            ..style = PaintingStyle.stroke
            ..strokeWidth = escala * 0.012,
        );
        canvas.drawCircle(px(e.muneca), escala * 0.018, Paint()..color = acento);
      case Aparato.mancuerna:
        canvas.drawCircle(px(e.muneca), escala * 0.034, Paint()..color = acento);
        canvas.drawCircle(px(e.muneca), escala * 0.034, Paint()
          ..color = cuerpo
          ..style = PaintingStyle.stroke
          ..strokeWidth = escala * 0.01);
      case Aparato.polea:
        canvas.drawCircle(px(e.muneca), escala * 0.024, Paint()..color = acento);
      case Aparato.ninguno:
        break;
    }
  }

  /// El rectángulo que contiene la figura en todo el recorrido, los muebles y el suelo.
  Rect _encuadre() {
    var izq = double.infinity, arr = double.infinity, der = -double.infinity, aba = -double.infinity;
    void punto(Offset o, [double margen = 0]) {
      izq = math.min(izq, o.dx - margen);
      der = math.max(der, o.dx + margen);
      arr = math.min(arr, o.dy - margen);
      aba = math.max(aba, o.dy + margen);
    }

    for (var i = 0; i <= 8; i++) {
      final e = Esqueleto(Pose.mezcla(escena.inicio, escena.fin, i / 8), escena.tobillo);
      for (final o in [e.cadera, e.rodilla, e.tobillo, e.punta, e.hombro, e.codo]) {
        punto(o, 0.02);
      }
      punto(e.cabeza, 0.06);
      punto(e.muneca, escena.aparato == Aparato.barra ? 0.06 : 0.035);
      if (e.punta2 != null) punto(e.punta2!, 0.02);
    }
    for (final m in escena.muebles) {
      if (m.rect != null) {
        punto(m.rect!.topLeft);
        punto(m.rect!.bottomRight);
      } else {
        punto(m.desde!, m.grosor / 2);
        punto(m.hasta!, m.grosor / 2);
      }
    }
    if (escena.ancla != null) punto(escena.ancla!, 0.02);
    aba = math.max(aba, _suelo + 0.02);
    return Rect.fromLTRB(izq - 0.06, arr - 0.03, der + 0.06, aba + 0.02);
  }

  @override
  bool shouldRepaint(PintorFigura old) =>
      old.avance != avance || old.escena != escena || old.cuerpo != cuerpo || old.acento != acento;
}
