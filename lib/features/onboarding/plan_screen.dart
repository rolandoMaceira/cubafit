import 'package:flutter/cupertino.dart';

import '../../core/fechas.dart';
import '../../widgets/neu/neu.dart';
import 'crear_cuenta_screen.dart';
import 'onboarding_widgets.dart';
import '../plan_comidas/plan_comidas_screen.dart';
import 'plan.dart';

/// 4 · Tu plan (onboarding 3/4).
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.perfil, this.hoy});

  final PerfilInicial perfil;

  /// Fecha desde la que se estima la llegada (por defecto, hoy).
  final DateTime? hoy;

  String get _resumen => [
    perfil.objetivo.etiqueta,
    if (perfil.objetivo == Objetivo.perder) 'ritmo ${perfil.ritmo.etiqueta.toLowerCase()}',
    'actividad ${perfil.actividad.etiqueta.toLowerCase()}',
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final plan = perfil.plan;
    final m = plan.metas;

    return PasoScaffold(
      gap: 18,
      header: [const PasoProgreso(paso: 3), TituloPaso('Tu plan está listo', _resumen)],
      bottom: NeuBottomBar(
        padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NeuButton(
              label: 'Guardar mi plan',
              onPressed: () =>
                  Navigator.of(context)
                      .push(CupertinoPageRoute<void>(builder: (_) => CrearCuentaScreen(perfil: perfil))),
            ),
            const SizedBox(height: 10),
            Center(
              child: NeuLink(
                'Ajustar metas manualmente',
                padding: const EdgeInsets.all(6),
                // La pantalla de metas (23) llega con el bloque de Perfil.
                onTap: () => avisar(context, 'Podrás ajustar tus metas desde tu perfil al terminar.'),
              ),
            ),
          ],
        ),
      ),
      children: [
        _Reparto(plan: plan),
        _PesoMeta(perfil: perfil, plan: plan, hoy: hoy ?? DateTime.now()),
        NeuButton.secondary(
          label: 'Ver mi plan de comidas',
          icon: Ico.menu,
          onPressed: () => Navigator.of(context).push(
            CupertinoPageRoute<void>(builder: (_) => PlanComidasScreen(perfil: perfil, hoy: hoy)),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Cómo lo calculamos',
              style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
            ),
            const SizedBox(height: 10),
            NeuCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Column(
                children: [
                  _Linea('Metabolismo en reposo', '${miles(plan.reposo)} kcal'),
                  _Linea('Con tu actividad (${perfil.actividad.etiqueta.toLowerCase()})', '${miles(plan.gasto)} kcal'),
                  if (plan.ajuste < 0)
                    _Linea('Déficit ritmo ${perfil.ritmo.etiqueta.toLowerCase()}', '−${miles(-plan.ajuste)} kcal'),
                  if (plan.ajuste > 0) _Linea('Superávit para ganar músculo', '+${miles(plan.ajuste)} kcal'),
                  _Linea('Tu meta (redondeada)', '${miles(m.kcal)} kcal', ultima: true),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Estimación orientativa (fórmula Mifflin-St Jeor). No sustituye el consejo de un profesional de la salud.',
              style: NeuText.sans(12, color: c.textMuted, height: 1.45),
            ),
          ],
        ),
      ],
    );
  }
}

class _Reparto extends StatelessWidget {
  const _Reparto({required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final m = plan.metas;
    final p = m.proteina * 4, cb = m.carb * 4, g = m.grasa * 9;
    final total = p + cb + g;

    Widget macro(String gramos, String nombre, Color color) => Expanded(
      child: Column(
        children: [
          Text(gramos, style: NeuText.outfit(19, color: c.text)),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ColorDot(color, size: 8),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  nombre,
                  style: NeuText.sans(12, color: c.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Semantics(
      label:
          '${miles(m.kcal)} kilocalorías al día: ${m.proteina.round()} gramos de proteína, '
          '${m.carb.round()} de carbohidratos y ${m.grasa.round()} de grasas',
      excludeSemantics: true,
      child: NeuCard(
        radius: 28,
        depth: 9,
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            NeuBox.inset(
              context,
              n: 7,
              width: 180,
              height: 180,
              circle: true,
              child: SegmentedRing(
                size: 180,
                radius: 72,
                stroke: 12,
                segments: [(p / total, c.protein), (cb / total, c.carbs), (g / total, c.fat)],
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      miles(m.kcal),
                      style: NeuText.outfit(38, weight: FontWeight.w700, color: c.accent, height: 1),
                    ),
                    const SizedBox(height: 4),
                    Text('kcal al día', style: NeuText.sans(13, color: c.textMuted)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                macro('${m.proteina.round()} g', 'Proteína', c.protein),
                const SizedBox(width: 8),
                macro('${m.carb.round()} g', 'Carbos', c.carbs),
                const SizedBox(width: 8),
                macro('${m.grasa.round()} g', 'Grasas', c.fat),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PesoMeta extends StatelessWidget {
  const _PesoMeta({required this.perfil, required this.plan, required this.hoy});

  final PerfilInicial perfil;
  final Plan plan;
  final DateTime hoy;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final mantener = perfil.objetivo == Objetivo.mantener;
    final titulo = mantener
        ? 'Mantener ${perfil.pesoKg.toStringAsFixed(1)} kg'
        : '${perfil.pesoKg.toStringAsFixed(1)} kg → ${plan.pesoMeta.toStringAsFixed(1)} kg';
    final texto = mantener
        ? 'Tu meta es sostener tu peso actual'
        : 'Podrías llegar hacia ${epocaDelMes(plan.llegada(hoy))}';
    return NeuCard(
      inset: true,
      depth: 5,
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          NeuIconWell(icon: Ico.flag, color: c.accent, size: 44, radius: 14, raised: true),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                ),
                const SizedBox(height: 2),
                Text(texto, style: NeuText.sans(13, color: c.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea(this.label, this.valor, {this.ultima = false});

  final String label;
  final String valor;
  final bool ultima;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: ultima ? null : Border(bottom: BorderSide(color: c.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: NeuText.sans(14, color: c.textMuted)),
          ),
          Text(
            valor,
            style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
          ),
        ],
      ),
    );
  }
}
