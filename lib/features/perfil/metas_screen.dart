import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';

/// 23 · Metas diarias.
class MetasDiariasScreen extends StatefulWidget {
  const MetasDiariasScreen({super.key, required this.metas, required this.recomendadas, required this.onGuardar});

  final Metas metas;

  /// Las del plan calculado; «Restablecer» vuelve a ellas.
  final Metas recomendadas;
  final ValueChanged<Metas> onGuardar;

  @override
  State<MetasDiariasScreen> createState() => _MetasDiariasScreenState();
}

class _MetasDiariasScreenState extends State<MetasDiariasScreen> {
  late Metas _m = widget.metas;

  void _set(Metas m) => setState(() => _m = m);

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = context.unidades;
    final kc = [_m.proteina * 4, _m.carb * 4, _m.grasa * 9];
    final suma = kc[0] + kc[1] + kc[2];
    final diff = suma - _m.kcal;
    final ok = diff.abs() <= 50;
    final estado = ok
        ? 'Coinciden con tu meta de calorías.'
        : (diff > 0 ? 'Son ${u.energia(diff)} más que tu meta.' : 'Faltan ${u.energia(-diff)} para tu meta.');

    final macros = [
      ('Proteína', c.protein, _m.proteina, (double g) => _m.copyWith(proteina: g)),
      ('Carbohidratos', c.carbs, _m.carb, (double g) => _m.copyWith(carb: g)),
      ('Grasas', c.fat, _m.grasa, (double g) => _m.copyWith(grasa: g)),
    ];

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 12),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al perfil'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Metas diarias', style: NeuText.outfit(19, color: c.text)),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
              children: [
                NeuCard(
                  radius: 26,
                  depth: 8,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text('Calorías al día', style: NeuText.sans(13, color: c.textMuted)),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          NeuIconButton(
                            icon: Ico.minus,
                            label: 'Restar 50 kcal',
                            size: 52,
                            stroke: 2.4,
                            onPressed: _m.kcal > 1200 ? () => _set(_m.copyWith(kcal: _m.kcal - 50)) : null,
                          ),
                          const SizedBox(width: 18),
                          NeuBox.inset(
                            context,
                            n: 5,
                            width: 150,
                            height: 88,
                            radius: 22,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  u.valorEnergia(_m.kcal),
                                  style: NeuText.outfit(34, weight: FontWeight.w700, color: c.accent, height: 1),
                                ),
                                const SizedBox(height: 4),
                                Text(u.unidadEnergia, style: NeuText.sans(12, color: c.textMuted)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 18),
                          NeuIconButton(
                            icon: Ico.plus,
                            label: 'Sumar 50 kcal',
                            size: 52,
                            stroke: 2.4,
                            color: c.accent,
                            onPressed: _m.kcal < 6000 ? () => _set(_m.copyWith(kcal: _m.kcal + 50)) : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SectionTitle('Macronutrientes'),
                for (final (i, (nombre, color, gramos, conGramos)) in macros.indexed) ...[
                  const SizedBox(height: 10),
                  NeuCard(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Row(
                      children: [
                        ColorDot(color, size: 12),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nombre,
                                style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                '${u.energia(kc[i])} · ${suma == 0 ? 0 : (kc[i] / suma * 100).round()}% del total',
                                style: NeuText.sans(12, color: c.textMuted),
                              ),
                            ],
                          ),
                        ),
                        MiniStepper(
                          texto: '${gramos.round()} g',
                          lessLabel: 'Restar 5 gramos',
                          moreLabel: 'Sumar 5 gramos',
                          onLess: gramos >= 5 ? () => _set(conGramos(gramos - 5)) : null,
                          onMore: () => _set(conGramos(gramos + 5)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                NeuCard(
                  inset: true,
                  depth: 5,
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 12,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, color) in [c.protein, c.carbs, c.fat].indexed) ...[
                              if (i > 0) const SizedBox(width: 3),
                              Expanded(
                                flex: suma == 0 ? 1 : (kc[i] / suma * 1000).round().clamp(1, 1000),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ok ? c.accent : const Color(0xFFC0662A),
                            ),
                            alignment: Alignment.center,
                            child: NeuIcon(ok ? Ico.check : Ico.alert, size: 14, stroke: 3, color: c.onAccent),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: NeuText.sans(13, color: c.text, height: 1.4),
                                children: [
                                  const TextSpan(text: 'Tus macros suman '),
                                  TextSpan(
                                    text: u.energia(suma),
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  TextSpan(text: '. $estado'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            // «Restablecer» es un <button> en el HTML: lleva 6 px de relleno por lado.
            child: BotonesPie(
              secundario: 'Restablecer',
              principal: 'Guardar metas',
              relleno: 12,
              onSecundario: () => _set(widget.recomendadas),
              onPrincipal: () {
                widget.onGuardar(_m);
                Navigator.of(context).maybePop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
