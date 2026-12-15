import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';

/// 24 · Unidades.
class UnidadesScreen extends StatefulWidget {
  const UnidadesScreen({super.key, required this.unidades, required this.onGuardar});

  final Unidades unidades;
  final ValueChanged<Unidades> onGuardar;

  @override
  State<UnidadesScreen> createState() => _UnidadesScreenState();
}

class _UnidadesScreenState extends State<UnidadesScreen> {
  late Unidades _u = widget.unidades;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = _u;
    final filas = [
      ('Comida', 'Porciones y alimentos', 'Gramos (g)', 'Onzas (oz)', u.onzas, (bool v) => u.copyWith(onzas: v)),
      ('Energía', 'Calorías', 'kcal', 'kJ', u.kilojulios, (bool v) => u.copyWith(kilojulios: v)),
      (
        'Peso corporal',
        'Registro de peso',
        'Kilogramos (kg)',
        'Libras (lb)',
        u.libras,
        (bool v) => u.copyWith(libras: v),
      ),
      ('Altura', 'Perfil', 'Centímetros', 'Pies y pulgadas', u.pies, (bool v) => u.copyWith(pies: v)),
      (
        'Líquidos',
        'Agua y bebidas',
        'Mililitros (ml)',
        'Onzas líq. (fl oz)',
        u.onzasLiquidas,
        (bool v) => u.copyWith(onzasLiquidas: v),
      ),
    ];

    Widget muestra(String t) => NeuBox.raised(
      context,
      n: 2,
      radius: 10,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(t, style: NeuText.sans(13, color: c.textSoft)),
    );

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
                      child: Text('Unidades', style: NeuText.outfit(19, color: c.text)),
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
                  inset: true,
                  depth: 5,
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ASÍ SE VERÁ',
                        style: NeuText.sans(
                          12,
                          weight: FontWeight.w600,
                          color: c.textMuted,
                        ).copyWith(letterSpacing: 0.4),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(
                              'Manzana · ${u.comida(182)}',
                              style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                            ),
                          ),
                          Text(
                            u.energia(95),
                            style: NeuText.outfit(18, weight: FontWeight.w700, color: c.accent),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          muestra('Peso ${u.peso(78.4)}'),
                          muestra('Altura ${u.altura(175)}'),
                          muestra('Agua ${u.liquido(250)}'),
                        ],
                      ),
                    ],
                  ),
                ),
                for (final (label, pista, a, b, valor, conValor) in filas) ...[
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                        ),
                      ),
                      Text(pista, style: NeuText.sans(12, color: c.textMuted)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  NeuSegmented<bool>(
                    options: const [false, true],
                    selected: valor,
                    height: 44,
                    fontSize: 14,
                    labelOf: (v) => v ? b : a,
                    onChanged: (v) => setState(() => _u = conValor(v)),
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  'Tus registros se guardan igual; solo cambia cómo se muestran.',
                  style: NeuText.sans(12, color: c.textMuted, height: 1.45),
                ),
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: BotonesPie(
              secundario: 'Métrico',
              principal: 'Guardar',
              relleno: 12,
              onSecundario: () => setState(() => _u = Unidades.metrico),
              onPrincipal: () {
                widget.onGuardar(_u);
                Navigator.of(context).maybePop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
