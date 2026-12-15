import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../core/motion.dart';
import '../../core/unidades.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';

enum RangoProgreso {
  semana('Semana'),
  mes('Mes'),
  anio('Año');

  const RangoProgreso(this.etiqueta);
  final String etiqueta;
}

/// Una barra de la gráfica de calorías.
class BarraKcal {
  const BarraKcal({required this.etiqueta, required this.kcal, this.actual = false});

  final String etiqueta;
  final double kcal;

  /// Hoy (o el periodo en curso): se pinta en verde claro.
  final bool actual;
}

class PesoResumen {
  const PesoResumen({required this.actualKg, this.cambioKg, this.puntos = const [], this.inicio});

  final double actualKg;
  final double? cambioKg;

  /// Pesos de los últimos 30 días, del más antiguo al más reciente.
  final List<double> puntos;

  /// «80.0 kg · 26 ago»: el primer punto de la gráfica.
  final String? inicio;
}

class ProgresoData {
  const ProgresoData({
    required this.rango,
    required this.tituloCalorias,
    required this.mediaKcal,
    required this.metas,
    required this.barras,
    required this.racha,
    required this.enMeta,
    required this.conRegistro,
    required this.peso,
    required this.mediaMacros,
    required this.bajarPeso,
    this.coach,
  });

  final RangoProgreso rango;
  final String tituloCalorias;
  final double mediaKcal;
  final Metas metas;
  final List<BarraKcal> barras;
  final int racha;
  final int enMeta;
  final int conRegistro;
  final PesoResumen peso;
  final Nutrientes mediaMacros;

  /// El objetivo es perder peso (bajar es buena noticia).
  final bool bajarPeso;

  /// Resumen del coach semanal; nulo mientras no exista.
  final ({String titulo, String texto})? coach;
}

/// 10 · Progreso.
class ProgresoScreen extends StatelessWidget {
  const ProgresoScreen({super.key, required this.data, this.onRango, this.onCoach, this.onRacha, this.onPeso});

  final ProgresoData data;
  final ValueChanged<RangoProgreso>? onRango;
  final VoidCallback? onCoach;
  final VoidCallback? onRacha;
  final VoidCallback? onPeso;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final d = data;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 48,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    header: true,
                    child: Text('Progreso', style: NeuText.outfit(24, color: c.text)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              NeuSegmented<RangoProgreso>(
                options: RangoProgreso.values,
                selected: d.rango,
                labelOf: (r) => r.etiqueta,
                height: 40,
                fontSize: 14,
                onChanged: onRango ?? (_) {},
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(24, 10, 24, NeuInsets.underTabBar(context)),
            children: [
              if (d.coach != null) ...[_Coach(coach: d.coach!, onTap: onCoach), const SizedBox(height: 18)],
              _Calorias(data: d),
              const SizedBox(height: 18),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Mini(
                        icono: Ico.flame,
                        color: c.protein,
                        valor: d.racha == 1 ? '1 día' : '${d.racha} días',
                        texto: 'Racha registrando comidas ›',
                        onTap: onRacha,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _Mini(
                        icono: Ico.checkCircle,
                        color: c.accent,
                        valor: '${d.enMeta} de ${d.conRegistro}',
                        texto: 'Días dentro de tu meta',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _Peso(peso: d.peso, bajar: d.bajarPeso, onRegistrar: onPeso),
              const SizedBox(height: 18),
              _Macros(media: d.mediaMacros, metas: d.metas),
            ],
          ),
        ),
      ],
    );
  }
}

class _Coach extends StatelessWidget {
  const _Coach({required this.coach, required this.onTap});

  final ({String titulo, String texto}) coach;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: NeuBox(
          radius: 22,
          color: c.accent,
          shadows: Neu.filled(c, darkBlur: 12, lightBlur: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: c.onAccent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: NeuIcon(Ico.sun, size: 22, color: c.onAccent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coach.titulo,
                      style: NeuText.sans(15, weight: FontWeight.w700, color: c.onAccent),
                    ),
                    const SizedBox(height: 1),
                    Text(coach.texto, style: NeuText.sans(12, color: c.onAccent.withValues(alpha: 0.9))),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              NeuIcon(Ico.chevron, size: 16, stroke: 2.4, color: c.onAccent),
            ],
          ),
        ),
      ),
    );
  }
}

class _Calorias extends StatelessWidget {
  const _Calorias({required this.data});

  final ProgresoData data;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final meta = data.metas.kcal;
    final media = data.mediaKcal;
    return NeuCard(
      radius: 24,
      depth: 8,
      padding: const EdgeInsets.all(18),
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
                    Text(data.tituloCalorias, style: NeuText.sans(13, color: c.textMuted)),
                    const SizedBox(height: 2),
                    media == 0
                        ? Text(
                            'Sin registros',
                            style: NeuText.outfit(22, weight: FontWeight.w700, color: c.text),
                          )
                        : ValueWithUnit(
                            context.unidades.valorEnergia(media),
                            '${context.unidades.unidadEnergia} de media',
                            size: 26,
                            weight: FontWeight.w700,
                          ),
                  ],
                ),
              ),
              NeuChip(
                label: 'Meta ${context.unidades.valorEnergia(meta)}',
                color: c.accent,
                fontSize: 12,
                radius: 10,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                depth: 2,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _Barras(barras: data.barras, meta: meta),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _Leyenda(color: c.accent, texto: 'En meta'),
              _Leyenda(color: c.protein, texto: 'Por encima'),
              _Leyenda(color: c.today, texto: data.rango == RangoProgreso.semana ? 'Hoy' : 'En curso'),
              const _Leyenda(texto: 'Meta diaria'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Barras extends StatelessWidget {
  const _Barras({required this.barras, required this.meta});

  final List<BarraKcal> barras;
  final double meta;

  static const _alto = 128.0;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    // La meta queda al 80 % de la altura, como en el diseño (2,000 de 2,500).
    final tope = math.max(meta * 1.25, barras.fold(0.0, (m, b) => math.max(m, b.kcal)));
    final lineaMeta = tope == 0 ? 0.0 : meta / tope * _alto;
    // 172 = 150 de contenido + 22 de relleno inferior (el HTML no usa
    // border-box): las barras de 128 quedan abajo y las letras en el relleno.
    return SizedBox(
      height: 172,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, b) in barras.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      label: '${b.etiqueta}: ${miles(b.kcal)} kilocalorías',
                      excludeSemantics: true,
                      child: Column(
                        children: [
                          NeuBox.inset(
                            context,
                            n: 3,
                            height: _alto,
                            radius: 12,
                            clip: true,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: SpringValue(
                                value: tope == 0 ? 0 : b.kcal / tope * _alto,
                                builder: (context, h, _) => Container(
                                  height: h.clamp(0, _alto),
                                  decoration: BoxDecoration(
                                    color: b.actual ? c.today : (b.kcal > meta ? c.protein : c.accent),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            b.etiqueta,
                            maxLines: 1,
                            style: NeuText.sans(
                              12,
                              weight: b.actual ? FontWeight.w700 : FontWeight.w500,
                              color: b.actual ? c.text : c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Línea de la meta diaria.
          Positioned(
            left: 0,
            right: 0,
            top: 22 + _alto - lineaMeta - 2,
            child: const IgnorePointer(child: _Discontinua()),
          ),
        ],
      ),
    );
  }
}

/// Línea discontinua de 2 px (`border-top: 2px dashed`).
class _Discontinua extends StatelessWidget {
  const _Discontinua({this.width});

  final double? width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: 2,
    child: CustomPaint(painter: _DashPainter(context.neu.textMuted.withValues(alpha: 0.6))),
  );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 5) {
      canvas.drawRect(Rect.fromLTWH(x, 0, math.min(3, size.width - x), size.height), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter o) => o.color != color;
}

class _Leyenda extends StatelessWidget {
  const _Leyenda({required this.texto, this.color});

  final String texto;

  /// Sin color: la muestra es la línea discontinua de la meta.
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (color == null)
        const _Discontinua(width: 14)
      else
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
      const SizedBox(width: 6),
      Text(texto, style: NeuText.sans(12, color: context.neu.textMuted)),
    ],
  );
}

class _Mini extends StatelessWidget {
  const _Mini({required this.icono, required this.color, required this.valor, required this.texto, this.onTap});

  final String icono;
  final Color color;
  final String valor;
  final String texto;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeuIconWell(icon: icono, color: color, size: 38, radius: 12, iconSize: 18),
          const SizedBox(height: 6),
          Text(
            valor,
            style: NeuText.outfit(22, weight: FontWeight.w700, color: c.text),
          ),
          const SizedBox(height: 6),
          Text(texto, style: NeuText.sans(12, color: c.textMuted)),
        ],
      ),
    );
  }
}

class _Peso extends StatelessWidget {
  const _Peso({required this.peso, required this.bajar, required this.onRegistrar});

  final PesoResumen peso;
  final bool bajar;
  final VoidCallback? onRegistrar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final cambio = peso.cambioKg;
    final bueno = cambio != null && (bajar ? cambio <= 0 : cambio >= 0);
    return NeuCard(
      radius: 24,
      depth: 8,
      padding: const EdgeInsets.all(18),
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
                    Text('Peso · últimos 30 días', style: NeuText.sans(13, color: c.textMuted)),
                    const SizedBox(height: 2),
                    ValueWithUnit(
                      context.unidades.valorPeso(peso.actualKg),
                      context.unidades.unidadPeso,
                      size: 26,
                      weight: FontWeight.w700,
                    ),
                  ],
                ),
              ),
              if (cambio != null)
                Text(
                  '${cambio > 0 ? '+' : (cambio < 0 ? '−' : '')}${context.unidades.peso(cambio.abs())}',
                  style: NeuText.sans(13, weight: FontWeight.w600, color: bueno ? c.accent : c.textMuted),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (peso.puntos.length >= 2) ...[
            SizedBox(height: 80, child: CustomPaint(painter: _LineaPeso(peso.puntos, c))),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(peso.inicio ?? '', style: NeuText.sans(12, color: c.textMuted)),
                Text('Hoy', style: NeuText.sans(12, color: c.textMuted)),
              ],
            ),
          ] else
            Text(
              'Registra tu peso cada semana para ver cómo cambia.',
              style: NeuText.sans(13, color: c.textMuted, height: 1.4),
            ),
          const SizedBox(height: 12),
          Semantics(
            button: true,
            child: GestureDetector(
              onTap: onRegistrar,
              child: NeuBox.raised(
                context,
                n: 4,
                height: 48,
                radius: 16,
                alignment: Alignment.center,
                child: Text(
                  'Registrar peso de hoy',
                  style: NeuText.sans(14, weight: FontWeight.w600, color: c.accent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Polilínea del peso: el máximo arriba (y = 14) y el mínimo abajo (y = 62),
/// con la base en y = 79 y un punto al final, como el SVG del diseño.
class _LineaPeso extends CustomPainter {
  _LineaPeso(this.puntos, this.c);

  final List<double> puntos;
  final NeuColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawLine(Offset(0, 79.5), Offset(w, 79.5), Paint()..color = c.shadowDark);
    final maxKg = puntos.reduce(math.max), minKg = puntos.reduce(math.min);
    final rango = maxKg - minKg;
    Offset punto(int i) {
      final x = puntos.length == 1 ? w : i / (puntos.length - 1) * w;
      final y = rango == 0 ? 38.0 : 14 + (maxKg - puntos[i]) / rango * 48;
      return Offset(x, y);
    }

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
    final ultimo = punto(puntos.length - 1) - const Offset(5, 0);
    canvas.drawCircle(ultimo, 5, Paint()..color = c.accent);
    canvas.drawCircle(
      ultimo,
      5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = c.bg,
    );
  }

  @override
  bool shouldRepaint(_LineaPeso o) => o.puntos != puntos || o.c != c;
}

class _Macros extends StatelessWidget {
  const _Macros({required this.media, required this.metas});

  final Nutrientes media;
  final Metas metas;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    Widget fila(String nombre, double valor, double meta, Color color) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                nombre,
                style: NeuText.sans(14, color: c.text),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${valor.round()} / ${meta.round()} g',
              style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
            ),
          ],
        ),
        const SizedBox(height: 6),
        NeuProgressBar(value: meta == 0 ? 0 : valor / meta, color: color),
      ],
    );
    return NeuCard(
      radius: 24,
      depth: 8,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Macros medios de la semana', style: NeuText.sans(13, color: c.textMuted)),
          const SizedBox(height: 14),
          fila('Proteína', media.proteina, metas.proteina, c.protein),
          const SizedBox(height: 14),
          fila('Carbohidratos', media.carb, metas.carb, c.carbs),
          const SizedBox(height: 14),
          fila('Grasas', media.grasa, metas.grasa, c.fat),
        ],
      ),
    );
  }
}
