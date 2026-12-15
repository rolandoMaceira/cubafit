import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'ajuste_metas_logica.dart';

/// 38 · Ajuste automático de metas.
class AjusteMetasScreen extends StatefulWidget {
  const AjusteMetasScreen({
    super.key,
    required this.metasActuales,
    required this.pesos,
    required this.kgSemanaEsperado,
    required this.diasEnMeta,
    required this.diasConRegistro,
    required this.onAplicar,
  });

  final Metas metasActuales;

  /// Pesos de las últimas ~3 semanas, del más antiguo al más reciente.
  final List<RegistroPeso> pesos;

  /// Kg/semana que se esperaría perder (negativo) o ganar (positivo) según
  /// el ritmo elegido en el onboarding; 0 si el objetivo es mantener.
  final double kgSemanaEsperado;
  final int diasEnMeta;
  final int diasConRegistro;
  final ValueChanged<Metas> onAplicar;

  @override
  State<AjusteMetasScreen> createState() => _AjusteMetasScreenState();
}

class _AjusteMetasScreenState extends State<AjusteMetasScreen> {
  late final _opciones = opcionesAjuste(widget.metasActuales);
  int _sel = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final pesos = widget.pesos;
    final actual = _opciones[_sel];

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al coach'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Ajuste de metas', style: NeuText.outfit(19, color: c.text)),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              children: [
                NeuCard(
                  radius: 24,
                  depth: 8,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Peso · últimas 3 semanas', style: NeuText.sans(13, color: c.textMuted)),
                                const SizedBox(height: 2),
                                pesos.length < 2
                                    ? Text('Sin datos suficientes', style: NeuText.outfit(20, color: c.text))
                                    : Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text:
                                                  '${pesos.first.kg.toStringAsFixed(1)} → ${pesos.last.kg.toStringAsFixed(1)} ',
                                              style: NeuText.outfit(24, weight: FontWeight.w700, color: c.text),
                                            ),
                                            TextSpan(text: 'kg', style: NeuText.sans(13, color: c.textMuted)),
                                          ],
                                        ),
                                      ),
                              ],
                            ),
                          ),
                          NeuChip(label: 'Estancado', color: c.carbsText, selected: true),
                        ],
                      ),
                      if (pesos.length >= 2) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 84,
                          child: CustomPaint(
                            painter: _GraficaAjuste(
                              [for (final p in pesos) p.kg],
                              c,
                              kgSemanaEsperado: widget.kgSemanaEsperado,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 14,
                          runSpacing: 6,
                          children: [
                            _leyenda(c.accent, 'Tu peso'),
                            _leyendaDiscontinua(
                              c,
                              widget.kgSemanaEsperado == 0
                                  ? 'Lo esperado'
                                  : 'Lo esperado (${widget.kgSemanaEsperado > 0 ? '+' : '−'}'
                                        '${widget.kgSemanaEsperado.abs().toStringAsFixed(1)} kg/sem)',
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.diasConRegistro == 0
                      ? 'Registra tus comidas para que podamos ver si el esfuerzo está ahí. Elige cómo quieres seguir.'
                      : 'Cumpliste tu meta ${widget.diasEnMeta} de ${widget.diasConRegistro} días, así que no es '
                            'falta de esfuerzo: tu cuerpo se ha adaptado. Elige cómo quieres seguir.',
                  style: NeuText.sans(14, color: c.textSoft, height: 1.5),
                ),
                const SizedBox(height: 16),
                for (final (i, o) in _opciones.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _Opcion(opcion: o, on: i == _sel, onTap: () => setState(() => _sel = i)),
                ],
                const SizedBox(height: 16),
                NeuBox.inset(
                  context,
                  n: 4,
                  radius: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TUS NUEVAS METAS',
                        style: NeuText.sans(
                          12,
                          weight: FontWeight.w700,
                          color: c.textMuted,
                        ).copyWith(letterSpacing: 0.4),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _meta(miles(actual.metas.kcal), 'kcal', c.accent, c),
                          _meta('${actual.metas.proteina.round()} g', 'Proteína', c.text, c),
                          _meta('${actual.metas.carb.round()} g', 'Carbos', c.text, c),
                          _meta('${actual.metas.grasa.round()} g', 'Grasas', c.text, c),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Nunca bajaremos de 1,500 kcal sin avisarte. Si tienes alguna condición médica, consulta con un '
                  'profesional antes de cambiar tus metas.',
                  style: NeuText.sans(12, color: c.textMuted, height: 1.45),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: Row(
              children: [
                Expanded(
                  child: NeuButton.secondary(label: 'Ahora no', onPressed: () => Navigator.of(context).maybePop()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: NeuButton(label: 'Aplicar cambio', onPressed: () => widget.onAplicar(actual.metas)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _meta(String valor, String etiqueta, Color color, NeuColors c) => Expanded(
  child: Column(
    children: [
      Text(valor, style: NeuText.outfit(17, weight: FontWeight.w700, color: color)),
      Text(etiqueta, style: NeuText.sans(11, color: c.textMuted)),
    ],
  ),
);

Widget _leyenda(Color color, String texto) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Container(width: 14, height: 3, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
    const SizedBox(width: 6),
    Builder(builder: (context) => Text(texto, style: NeuText.sans(12, color: context.neu.textMuted))),
  ],
);

Widget _leyendaDiscontinua(NeuColors c, String texto) =>
    Row(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(width: 14, height: 2, child: CustomPaint(painter: _DashCorta(c.textMuted))),
      const SizedBox(width: 6),
      Text(texto, style: NeuText.sans(12, color: c.textMuted)),
    ]);

class _DashCorta extends CustomPainter {
  _DashCorta(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 5) {
      canvas.drawRect(Rect.fromLTWH(x, 0, math.min(3, size.width - x), size.height), p);
    }
  }

  @override
  bool shouldRepaint(_DashCorta o) => o.color != color;
}

/// El peso real (línea sólida) y una discontinua con lo que se esperaría al
/// ritmo del plan, desde el mismo punto de partida.
class _GraficaAjuste extends CustomPainter {
  _GraficaAjuste(this.puntos, this.c, {required this.kgSemanaEsperado});

  final List<double> puntos;
  final NeuColors c;
  final double kgSemanaEsperado;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final semanas = (puntos.length - 1) / 2.0;
    final esperadoFinal = puntos.first + kgSemanaEsperado * semanas;
    final maxKg = math.max(puntos.reduce(math.max), math.max(puntos.first, esperadoFinal));
    final minKg = math.min(puntos.reduce(math.min), math.min(puntos.first, esperadoFinal));
    final rango = maxKg - minKg;
    const top = 10.0, bottom = 74.0;

    double y(double kg) => rango == 0 ? (top + bottom) / 2 : top + (maxKg - kg) / rango * (bottom - top);
    Offset punto(int i) => Offset(puntos.length == 1 ? w : i / (puntos.length - 1) * w, y(puntos[i]));

    // Discontinua: lo esperado.
    final dash = Paint()
      ..color = c.textMuted.withValues(alpha: 0.7)
      ..strokeWidth = 2;
    final yIni = y(puntos.first), yFin = y(esperadoFinal);
    var x = 0.0;
    while (x < w) {
      final x2 = math.min(x + 5, w);
      canvas.drawLine(Offset(x, yIni + (yFin - yIni) * (x / w)), Offset(x2, yIni + (yFin - yIni) * (x2 / w)), dash);
      x += 8;
    }

    // Sólida: el peso real.
    final path = Path()..moveTo(punto(0).dx, punto(0).dy);
    for (var i = 1; i < puntos.length; i++) {
      path.lineTo(punto(i).dx, punto(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = c.accent,
    );
    final ultimo = punto(puntos.length - 1);
    canvas.drawCircle(ultimo, 5, Paint()..color = c.accent);
  }

  @override
  bool shouldRepaint(_GraficaAjuste o) => o.puntos != puntos || o.c != c || o.kgSemanaEsperado != kgSemanaEsperado;
}

class _Opcion extends StatelessWidget {
  const _Opcion({required this.opcion, required this.on, required this.onTap});

  final OpcionAjusteMetas opcion;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: NeuBox(
          radius: 20,
          color: c.bg,
          padding: const EdgeInsets.all(14),
          shadows: on ? null : Neu.raised(c, 5),
          insetShadows: on ? Neu.inset(c, 5) : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NeuBox.inset(
                context,
                n: 2,
                width: 24,
                height: 24,
                circle: true,
                alignment: Alignment.center,
                child: on ? ColorDot(c.accent, size: 12) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(opcion.titulo, style: NeuText.sans(15, weight: FontWeight.w700, color: c.text)),
                        if (opcion.recomendada)
                          NeuBox(
                            radius: 8,
                            color: c.accent,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            child: Text(
                              'Recomendado',
                              style: NeuText.sans(11, weight: FontWeight.w700, color: c.onAccent),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(opcion.cuerpo, style: NeuText.sans(13, color: c.textMuted, height: 1.45)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
