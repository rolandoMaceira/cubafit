import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'coach_logica.dart';

(Color, String) _estilo(NeuColors c, TipoInsight t) => switch (t) {
  TipoInsight.findeCalorias => (c.protein, Ico.path('M3 4h18v16H3ZM3 10h18M9 4v16')),
  TipoInsight.proteinaMejora => (c.accent, Ico.chart),
  TipoInsight.cenaTarde => (c.carbsText, Ico.moon),
  TipoInsight.pesoEstancado => (c.fat, Ico.flag),
  TipoInsight.buenaSemana => (c.accent, Ico.smile),
};

/// 37 · Coach semanal.
class CoachScreen extends StatelessWidget {
  const CoachScreen({
    super.key,
    required this.coach,
    required this.retosHechos,
    required this.onAlternarReto,
    required this.onQueCeno,
    required this.onAjusteMetas,
    required this.onListaCompra,
    this.onPlanComidas,
    this.onEntrenador,
    this.onChat,
  });

  final CoachSemana coach;

  /// Ids de [RetoCoach] ya marcados esta semana.
  final Set<String> retosHechos;
  final ValueChanged<String> onAlternarReto;
  final VoidCallback onQueCeno;
  final VoidCallback onAjusteMetas;
  final VoidCallback onListaCompra;
  final VoidCallback? onPlanComidas;
  final VoidCallback? onEntrenador;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final s = coach;
    final domingo = s.lunes.add(const Duration(days: 6));

    void accion(InsightCoach i) => switch (i.tipo) {
      TipoInsight.findeCalorias => onQueCeno(),
      TipoInsight.pesoEstancado => onAjusteMetas(),
      _ => null,
    };

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver a progreso'),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Tu coach semanal', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text('Semana del ${rangoDias(s.lunes, domingo)}', style: NeuText.sans(12, color: c.textMuted)),
                    ],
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
                NeuCard(
                  radius: 26,
                  depth: 8,
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      NeuBox.inset(
                        context,
                        n: 5,
                        width: 86,
                        height: 86,
                        circle: true,
                        alignment: Alignment.center,
                        child: ProgressRing(
                          value: s.puntuacion / 10,
                          size: 86,
                          radius: 35,
                          stroke: 7,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${s.puntuacion}',
                                style: NeuText.outfit(24, weight: FontWeight.w700, color: c.text, height: 1),
                              ),
                              Text('de 10', style: NeuText.sans(11, color: c.textMuted)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.saludo, style: NeuText.outfit(20, weight: FontWeight.w700, color: c.text)),
                            const SizedBox(height: 4),
                            Text(s.resumen, style: NeuText.sans(13, color: c.textMuted, height: 1.45)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (onChat != null) ...[
                  const SizedBox(height: 14),
                  _Enlace(
                    icono: Ico.smile,
                    titulo: 'Habla con tu coach',
                    pista: 'Pregúntale lo que quieras y te responde',
                    onTap: onChat!,
                  ),
                ],
                const SizedBox(height: 18),
                Text('Lo que vimos esta semana', style: NeuText.outfit(17, color: c.text)),
                for (final i in s.insights) ...[
                  const SizedBox(height: 14),
                  _Insight(insight: i, onAccion: i.accionTexto == null ? null : () => accion(i)),
                ],
                const SizedBox(height: 18),
                Text('Tus retos para la próxima semana', style: NeuText.outfit(17, color: c.text)),
                const SizedBox(height: 14),
                NeuCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    children: [
                      for (final (i, r) in s.retos.indexed)
                        NeuCheckRow(
                          label: r.texto,
                          checked: retosHechos.contains(r.id),
                          onToggle: () => onAlternarReto(r.id),
                          divider: i < s.retos.length - 1,
                        ),
                    ],
                  ),
                ),
                if (onPlanComidas != null) ...[
                  const SizedBox(height: 18),
                  _Enlace(
                    icono: Ico.menu,
                    titulo: 'Tu plan de comidas',
                    pista: 'Menú sugerido para tu meta',
                    onTap: onPlanComidas!,
                  ),
                ],
                if (onEntrenador != null) ...[
                  const SizedBox(height: 14),
                  _Enlace(
                    icono: Ico.path('M6.5 6.5v11M17.5 6.5v11M3.5 9v6M20.5 9v6M6.5 12h11'),
                    titulo: 'Tu entrenador personal',
                    pista: 'Rutina del gym según tus días y meta',
                    onTap: onEntrenador!,
                  ),
                ],
                const SizedBox(height: 18),
                Semantics(
                  button: true,
                  child: GestureDetector(
                    onTap: onListaCompra,
                    child: NeuBox(
                      height: 56,
                      radius: 18,
                      color: c.accent,
                      shadows: Neu.filled(c),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NeuIcon(Ico.cart, size: 18, color: c.onAccent),
                          const SizedBox(width: 8),
                          Text(
                            'Ver lista de la compra de la semana',
                            style: NeuText.sans(15, weight: FontWeight.w600, color: c.onAccent),
                          ),
                        ],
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
}

class _Enlace extends StatelessWidget {
  const _Enlace({required this.icono, required this.titulo, required this.pista, required this.onTap});

  final String icono;
  final String titulo;
  final String pista;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          NeuIconWell(icon: icono, color: c.accent, size: 40, radius: 13),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: NeuText.sans(14, weight: FontWeight.w700, color: c.text)),
                const SizedBox(height: 2),
                Text(pista, style: NeuText.sans(12, color: c.textMuted)),
              ],
            ),
          ),
          NeuIcon(Ico.chevron, size: 16, color: c.textMuted, stroke: 2.2),
        ],
      ),
    );
  }
}

class _Insight extends StatelessWidget {
  const _Insight({required this.insight, required this.onAccion});

  final InsightCoach insight;
  final VoidCallback? onAccion;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final (color, icono) = _estilo(c, insight.tipo);
    return NeuCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeuIconWell(icon: icono, color: color, size: 40, radius: 13),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.titulo, style: NeuText.sans(14, weight: FontWeight.w700, color: c.text)),
                const SizedBox(height: 4),
                Text(insight.cuerpo, style: NeuText.sans(13, color: c.textMuted, height: 1.45)),
                if (onAccion != null) ...[
                  const SizedBox(height: 4),
                  Semantics(
                    button: true,
                    child: GestureDetector(
                      onTap: onAccion,
                      child: NeuBox.raised(
                        context,
                        n: 3,
                        height: 36,
                        radius: 12,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        child: Text(
                          '${insight.accionTexto} ›',
                          style: NeuText.sans(13, weight: FontWeight.w600, color: c.accent),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
