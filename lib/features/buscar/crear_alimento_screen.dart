import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/catalogo_repository.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../escaner/escaneo.dart';
import '../escaner/scanner_screen.dart';
import '../onboarding/onboarding_widgets.dart';

/// Valores con los que abre el formulario (p. ej. leídos de una etiqueta).
class DatosAlimento {
  const DatosAlimento({this.nombre = '', this.porcionG, this.kcal, this.proteina, this.carb, this.grasa});

  /// Desde lo que leyó el escáner en una etiqueta (valores de la porción).
  factory DatosAlimento.deIngrediente(IngredienteDetectado i) {
    final n = i.nutrientes;
    return DatosAlimento(
      nombre: i.nombre,
      porcionG: i.gramos,
      kcal: n.kcal,
      proteina: n.proteina,
      carb: n.carb,
      grasa: n.grasa,
    );
  }

  final String nombre;

  /// Todos los valores van por porción.
  final double? porcionG;
  final double? kcal;
  final double? proteina;
  final double? carb;
  final double? grasa;
}

/// 18 · Crear alimento. Devuelve el [Alimento] guardado.
class CrearAlimentoScreen extends StatefulWidget {
  const CrearAlimentoScreen({super.key, this.inicial = const DatosAlimento()});

  final DatosAlimento inicial;

  @override
  State<CrearAlimentoScreen> createState() => _CrearAlimentoScreenState();
}

class _CrearAlimentoScreenState extends State<CrearAlimentoScreen> {
  static String _num(double? v) => v == null ? '' : (v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1));

  late final _nombre = TextEditingController(text: widget.inicial.nombre);
  final _marca = TextEditingController();
  late final _campos = {
    'por': TextEditingController(text: _num(widget.inicial.porcionG)),
    'kcal': TextEditingController(text: _num(widget.inicial.kcal)),
    'p': TextEditingController(text: _num(widget.inicial.proteina)),
    'c': TextEditingController(text: _num(widget.inicial.carb)),
    'f': TextEditingController(text: _num(widget.inicial.grasa)),
  };
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    for (final c in _campos.values) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _marca.dispose();
    for (final c in _campos.values) {
      c.dispose();
    }
    super.dispose();
  }

  double _v(String k) => double.tryParse(_campos[k]!.text.replaceAll(',', '.')) ?? 0;

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    final por = _v('por');
    final error = nombre.isEmpty
        ? 'Escribe el nombre del alimento.'
        : (por <= 0 ? 'Indica cuántos gramos tiene la porción.' : null);
    if (error != null) {
      HapticFeedback.heavyImpact();
      avisar(context, error);
      return;
    }
    // El formulario pide valores por porción; la base los guarda por 100 g.
    final f = 100 / por;
    setState(() => _guardando = true);
    try {
      final alimento = await CatalogoScope.of(context).crearPropio(
        nombre: nombre,
        marca: _marca.text.trim().isEmpty ? null : _marca.text.trim(),
        porcionG: por,
        por100g: Nutrientes(kcal: _v('kcal') * f, proteina: _v('p') * f, carb: _v('c') * f, grasa: _v('f') * f),
      );
      if (mounted) Navigator.of(context).pop(alimento);
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo guardar el alimento. Revisa tu conexión.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final calc = (_v('p') * 4 + _v('c') * 4 + _v('f') * 9).round();
    final diff = _v('kcal') - calc;
    final ok = diff.abs() <= (calc * 0.1 < 15 ? 15 : calc * 0.1);
    final campos = [
      ('por', 'Porción', 'g', const Color(0xFF9AA79E)),
      ('kcal', 'Calorías', 'kcal', c.accent),
      ('p', 'Proteína', 'g', c.protein),
      ('c', 'Carbohidratos', 'g', c.carbs),
      ('f', 'Grasas', 'g', c.fat),
    ];

    Widget campo((String, String, String, Color) d) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ColorDot(d.$4, size: 8),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                d.$2,
                style: NeuText.sans(13, weight: FontWeight.w600, color: c.text),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        NeuTextField(
          controller: _campos[d.$1],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          fontSize: 16,
          fontWeight: FontWeight.w600,
          textInputAction: TextInputAction.next,
          trailing: Padding(
            padding: const EdgeInsets.only(right: 11),
            child: Text(d.$3, style: NeuText.sans(13, color: c.textMuted)),
          ),
        ),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 12),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver a la búsqueda'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Crear alimento', style: NeuText.outfit(19, color: c.text)),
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
                NeuCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  onTap: () => Navigator.of(context).pushReplacement(
                    CupertinoPageRoute<void>(builder: (_) => const ScannerScreen(modoInicial: ModoEscaneo.etiqueta)),
                  ),
                  child: Row(
                    children: [
                      NeuIconWell(icon: Ico.form, color: c.accent, size: 44, radius: 14),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Escanear la etiqueta',
                              style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                            ),
                            const SizedBox(height: 2),
                            Text('Rellenamos los datos por ti', style: NeuText.sans(12, color: c.textMuted)),
                          ],
                        ),
                      ),
                      NeuIcon(Ico.chevron, size: 16, stroke: 2.2, color: c.textMuted),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: Container(height: 1, color: c.shadowDark)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'O A MANO',
                        style: NeuText.sans(12, weight: FontWeight.w600, color: c.textMuted),
                      ),
                    ),
                    Expanded(child: Container(height: 1, color: c.shadowDark)),
                  ],
                ),
                const SizedBox(height: 16),
                NeuTextField(
                  label: 'Nombre',
                  controller: _nombre,
                  hint: 'Ej.: Tortilla de mi abuela',
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: 'Marca ',
                        style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                        children: [
                          TextSpan(
                            text: '(opcional)',
                            style: NeuText.sans(14, color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    NeuTextField(controller: _marca, hint: 'Ej.: Casera', textInputAction: TextInputAction.next),
                  ],
                ),
                const SizedBox(height: 20),
                const SectionTitle('Información nutricional'),
                const SizedBox(height: 16),
                for (var fila = 0; fila < 3; fila++) ...[
                  if (fila > 0) const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: campo(campos[fila * 2])),
                      const SizedBox(width: 12),
                      Expanded(child: fila * 2 + 1 < campos.length ? campo(campos[fila * 2 + 1]) : const SizedBox()),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                NeuCard(
                  inset: true,
                  depth: 4,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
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
                              const TextSpan(text: 'Por sus macros serían '),
                              TextSpan(
                                text: '$calc kcal',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(
                                text: ok
                                    ? '. Coincide con las calorías que pusiste.'
                                    : '. Revisa los valores: no coinciden con las calorías.',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: NeuButton(
              label: 'Guardar alimento',
              height: 56,
              radius: 18,
              fontSize: 15,
              loading: _guardando,
              onPressed: _guardar,
            ),
          ),
        ],
      ),
    );
  }
}
