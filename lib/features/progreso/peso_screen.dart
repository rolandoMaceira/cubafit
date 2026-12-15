import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../core/unidades.dart';
import '../../data/diario_store.dart' show soloDia;
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';

/// 20 · Registrar peso.
class PesoScreen extends StatefulWidget {
  const PesoScreen({
    super.key,
    required this.hoy,
    required this.inicialKg,
    required this.recientes,
    required this.onGuardar,
  });

  final DateTime hoy;

  /// Peso con el que empieza el selector (el último registrado).
  final double inicialKg;

  /// Registros anteriores a hoy, del más reciente al más antiguo.
  final List<RegistroPeso> recientes;
  final void Function(double kg, String? nota) onGuardar;

  @override
  State<PesoScreen> createState() => _PesoScreenState();
}

class _PesoScreenState extends State<PesoScreen> {
  // En décimas para que ±0.1 no acumule error.
  late int _t = (widget.inicialKg * 10).round();
  final _nota = TextEditingController();

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  String get _comparacion {
    if (widget.recientes.isEmpty) return 'Tu primer registro';
    final ultimo = widget.recientes.first;
    final d = _t - (ultimo.kg * 10).round();
    final ayer = soloDia(widget.hoy).difference(soloDia(ultimo.fecha)).inDays == 1;
    final cuando = ayer ? 'que ayer' : 'que el ${diaMes(ultimo.fecha)}';
    if (d == 0) return ayer ? 'Igual que ayer' : 'Igual $cuando';
    final abs = context.unidades.peso(d.abs() / 10);
    return d < 0 ? '$abs menos $cuando' : '$abs más $cuando';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final hoy = widget.hoy;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 12),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver a progreso'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Registrar peso', style: NeuText.outfit(19, color: c.text)),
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
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                Center(
                  child: NeuChip(
                    label: 'Hoy · ${fechaCorta(hoy).toLowerCase()}',
                    color: c.textMuted,
                    radius: 12,
                    depth: 2,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    NeuIconButton(
                      icon: Ico.minus,
                      label: 'Restar 0.1 kg',
                      size: 52,
                      stroke: 2.4,
                      onPressed: _t > 200 ? () => setState(() => _t--) : null,
                    ),
                    const SizedBox(width: 16),
                    NeuBox.raised(
                      context,
                      n: 10,
                      width: 200,
                      height: 200,
                      circle: true,
                      alignment: Alignment.center,
                      child: NeuBox.inset(
                        context,
                        n: 6,
                        width: 160,
                        height: 160,
                        circle: true,
                        child: Semantics(
                          label: context.unidades.peso(_t / 10),
                          excludeSemantics: true,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                context.unidades.valorPeso(_t / 10),
                                style: NeuText.outfit(42, weight: FontWeight.w700, color: c.accent, height: 1),
                              ),
                              const SizedBox(height: 2),
                              Text(context.unidades.unidadPeso, style: NeuText.sans(13, color: c.textMuted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    NeuIconButton(
                      icon: Ico.plus,
                      label: 'Sumar 0.1 kg',
                      size: 52,
                      stroke: 2.4,
                      color: c.accent,
                      onPressed: _t < 4000 ? () => setState(() => _t++) : null,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  _comparacion,
                  textAlign: TextAlign.center,
                  style: NeuText.sans(14, color: c.textMuted),
                ),
                const SizedBox(height: 20),
                NeuTextField(
                  label: 'Nota (opcional)',
                  controller: _nota,
                  hint: 'Ej.: en ayunas, después de entrenar',
                  fontSize: 14,
                  textInputAction: TextInputAction.done,
                ),
                if (widget.recientes.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const SectionTitle('Registros recientes'),
                  const SizedBox(height: 10),
                  NeuCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    child: Column(
                      children: [
                        for (final (i, p) in widget.recientes.take(5).indexed)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              border: i == widget.recientes.take(5).length - 1
                                  ? null
                                  : Border(bottom: BorderSide(color: c.divider)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(fechaCorta(p.fecha), style: NeuText.sans(14, color: c.text)),
                                ),
                                Text(
                                  context.unidades.peso(p.kg),
                                  style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: NeuButton(
              label: 'Guardar peso',
              height: 56,
              radius: 18,
              fontSize: 15,
              onPressed: () {
                final nota = _nota.text.trim();
                widget.onGuardar(_t / 10, nota.isEmpty ? null : nota);
                Navigator.of(context).maybePop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
