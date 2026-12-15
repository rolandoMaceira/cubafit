import 'package:flutter/cupertino.dart';

import '../../widgets/neu/neu.dart';
import 'objetivo_screen.dart';
import 'onboarding_widgets.dart';
import 'plan.dart';

/// 2 · Tus datos (onboarding 1/4).
class DatosScreen extends StatefulWidget {
  const DatosScreen({super.key, required this.perfil});

  final PerfilInicial perfil;

  @override
  State<DatosScreen> createState() => _DatosScreenState();
}

class _DatosScreenState extends State<DatosScreen> {
  PerfilInicial get p => widget.perfil;

  // El peso se lleva en décimas para que ±0.1 no acumule error.
  int get _decimas => (p.pesoKg * 10).round();

  void _peso(int delta) => setState(() => p.pesoKg = (_decimas + delta).clamp(300, 3000) / 10);

  @override
  Widget build(BuildContext context) {
    return PasoScaffold(
      header: const [
        PasoProgreso(paso: 1),
        TituloPaso('Cuéntanos de ti', 'Con estos datos calculamos cuánta energía necesitas al día.'),
      ],
      bottom: NeuBottomBar(
        child: NeuButton(
          label: 'Continuar',
          onPressed: () =>
              Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => ObjetivoScreen(perfil: p))),
        ),
      ),
      children: [
        Campo(
          label: 'Sexo',
          child: NeuSegmented<Sexo>(
            options: Sexo.values,
            selected: p.sexo,
            labelOf: (s) => s.etiqueta,
            onChanged: (s) => setState(() => p.sexo = s),
          ),
        ),
        _Dato(
          label: 'Edad',
          valor: '${p.edad}',
          unidad: 'años',
          lessLabel: 'Restar un año',
          moreLabel: 'Sumar un año',
          onLess: p.edad > 14 ? () => setState(() => p.edad--) : null,
          onMore: p.edad < 100 ? () => setState(() => p.edad++) : null,
        ),
        _Dato(
          label: 'Altura',
          valor: '${p.alturaCm}',
          unidad: 'cm',
          lessLabel: 'Restar un centímetro',
          moreLabel: 'Sumar un centímetro',
          onLess: p.alturaCm > 120 ? () => setState(() => p.alturaCm--) : null,
          onMore: p.alturaCm < 230 ? () => setState(() => p.alturaCm++) : null,
        ),
        _Dato(
          label: 'Peso actual',
          valor: p.pesoKg.toStringAsFixed(1),
          unidad: 'kg',
          lessLabel: 'Restar 0.1 kg',
          moreLabel: 'Sumar 0.1 kg',
          onLess: _decimas > 300 ? () => _peso(-1) : null,
          onMore: _decimas < 3000 ? () => _peso(1) : null,
        ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({
    required this.label,
    required this.valor,
    required this.unidad,
    required this.lessLabel,
    required this.moreLabel,
    required this.onLess,
    required this.onMore,
  });

  final String label;
  final String valor;
  final String unidad;
  final String lessLabel;
  final String moreLabel;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: '$label: $valor $unidad',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: NeuText.sans(13, color: c.textMuted)),
                  const SizedBox(height: 2),
                  ValueWithUnit(valor, unidad, size: 26, weight: FontWeight.w700, unitSize: 14),
                ],
              ),
            ),
          ),
          NeuStepper(onLess: onLess, onMore: onMore, lessLabel: lessLabel, moreLabel: moreLabel),
        ],
      ),
    );
  }
}
