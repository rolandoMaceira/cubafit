import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'racha_logica.dart';

/// 27 · Racha flexible.
class RachaScreen extends StatelessWidget {
  const RachaScreen({
    super.key,
    required this.racha,
    required this.automatico,
    required this.onAutomatico,
    required this.onRetos,
  });

  final RachaFlexible racha;
  final bool automatico;
  final ValueChanged<bool> onAutomatico;
  final VoidCallback onRetos;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final r = racha;
    final dias = r.ultimos(14);
    final hito = r.proximoHito;
    final faltan = hito - r.dias;
    const escudoAzul = Color(0xFFD6E3F5);

    Widget celda(DateTime d) {
      final e = r.estado(d);
      final (Color? fondo, Widget? dentro) = switch (e) {
        EstadoDiaRacha.registrado => (c.accent, NeuIcon(Ico.check, size: 16, stroke: 3, color: c.onAccent)),
        EstadoDiaRacha.comodin => (c.fat, NeuIcon(Ico.shield, size: 16, stroke: 2.2, color: c.onAccent)),
        EstadoDiaRacha.hoy => (null, ColorDot(c.today)),
        EstadoDiaRacha.sinRegistro => (null, null),
      };
      return Column(
        children: [
          Semantics(
            label: '${d.day}: ${e.name}',
            excludeSemantics: true,
            child: NeuBox(
              width: 36,
              height: 36,
              radius: 12,
              color: fondo ?? c.bg,
              shadows: e == EstadoDiaRacha.hoy ? null : Neu.raised(c, 2, blur: 5),
              insetShadows: e == EstadoDiaRacha.hoy ? Neu.inset(c, 3) : null,
              alignment: Alignment.center,
              child: dentro,
            ),
          ),
          const SizedBox(height: 4),
          Text('${d.day}', style: NeuText.sans(11, color: c.textMuted)),
        ],
      );
    }

    Widget leyenda(Color color, String t, {bool redonda = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: redonda ? null : BorderRadius.circular(3),
            shape: redonda ? BoxShape.circle : BoxShape.rectangle,
          ),
        ),
        const SizedBox(width: 6),
        Text(t, style: NeuText.sans(12, color: c.textMuted)),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver a progreso'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Tu racha', style: NeuText.outfit(19, color: c.text)),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(24, 8, 24, NeuInsets.bottom(context, 28)),
              children: [
                Center(
                  child: NeuBox.raised(
                    context,
                    n: 10,
                    width: 170,
                    height: 170,
                    circle: true,
                    alignment: Alignment.center,
                    child: NeuBox.inset(
                      context,
                      n: 6,
                      width: 130,
                      height: 130,
                      circle: true,
                      child: Semantics(
                        label: '${r.dias} días seguidos',
                        excludeSemantics: true,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            NeuIcon(Ico.flame, size: 30, stroke: 1.5, color: const Color(0xFFC98A1E), fill: c.carbs),
                            Text(
                              '${r.dias}',
                              style: NeuText.outfit(38, weight: FontWeight.w700, color: c.text, height: 1.05),
                            ),
                            Text(
                              r.dias == 1 ? 'día seguido' : 'días seguidos',
                              style: NeuText.sans(12, color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 290),
                    child: Text(
                      'Un día malo no borra tu esfuerzo: los comodines protegen tu racha.',
                      textAlign: TextAlign.center,
                      style: NeuText.sans(14, color: c.textSoft, height: 1.45),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                NeuCard(
                  radius: 22,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(
                              'Últimos 14 días',
                              style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                            ),
                          ),
                          Text('${dias.first.day} – ${diaMes(dias.last)}', style: NeuText.sans(12, color: c.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (var fila = 0; fila < 2; fila++) ...[
                        if (fila > 0) const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [for (var i = 0; i < 7; i++) celda(dias[fila * 7 + i])],
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 14,
                        runSpacing: 8,
                        children: [
                          leyenda(c.accent, 'Registrado'),
                          leyenda(c.fat, 'Comodín usado'),
                          leyenda(c.today, 'Hoy', redonda: true),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                NeuCard(
                  radius: 22,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      for (var i = 0; i < r.porMes; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        i < r.comodinesDisponibles
                            ? NeuBox.raised(
                                context,
                                n: 4,
                                width: 44,
                                height: 44,
                                radius: 14,
                                alignment: Alignment.center,
                                child: NeuIcon(Ico.shield, size: 22, color: c.fat, fill: escudoAzul),
                              )
                            : NeuBox.inset(
                                context,
                                n: 3,
                                width: 44,
                                height: 44,
                                radius: 14,
                                alignment: Alignment.center,
                                child: NeuIcon(Ico.shield, size: 22, color: const Color(0xFF9AA79E)),
                              ),
                      ],
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${r.comodinesDisponibles} de ${r.porMes} comodines disponibles',
                              style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                            ),
                            const SizedBox(height: 2),
                            Text('Se recargan el 1 de cada mes', style: NeuText.sans(12, color: c.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                NeuCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Usar comodín automáticamente',
                              style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                            ),
                            const SizedBox(height: 2),
                            Text('Si un día no registras nada', style: NeuText.sans(12, color: c.textMuted)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      NeuSwitch(value: automatico, label: 'Usar comodín automáticamente', onChanged: onAutomatico),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                NeuCard(
                  inset: true,
                  depth: 5,
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Próxima insignia: ${_nombreHito(hito)}',
                              style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                            ),
                          ),
                          Text('${r.dias} / $hito', style: NeuText.sans(14, color: c.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: hito == 0 ? 0 : r.dias / hito,
                          minHeight: 10,
                          backgroundColor: c.divider,
                          color: c.carbs,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        faltan == 1
                            ? 'Registra hoy para conseguirla.'
                            : (faltan == 2
                                  ? 'Registra hoy y mañana para conseguirla.'
                                  : 'Te faltan $faltan días para conseguirla.'),
                        style: NeuText.sans(12, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Semantics(
                  button: true,
                  child: GestureDetector(
                    onTap: onRetos,
                    child: NeuBox.raised(
                      context,
                      n: 5,
                      height: 52,
                      radius: 18,
                      alignment: Alignment.center,
                      child: Text(
                        'Ver retos e insignias ›',
                        style: NeuText.sans(15, weight: FontWeight.w600, color: c.accent),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _nombreHito(int dias) => switch (dias) {
    7 => '1 semana',
    14 => '2 semanas',
    30 => '1 mes',
    60 => '2 meses',
    365 => '1 año',
    _ => '$dias días',
  };
}
