import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'anadir_al_diario.dart';
import 'dictado.dart';
import 'escaneo.dart';
import 'escaner_scope.dart';
import 'plato_screen.dart' show r1;
import 'servicios_escaner.dart' show ReconocimientoFallo;

/// 28 · Registrar la comida dictando por voz.
class VozScreen extends StatefulWidget {
  const VozScreen({super.key});

  @override
  State<VozScreen> createState() => _VozScreenState();
}

class _VozScreenState extends State<VozScreen> {
  late final Dictado _dictado = EscanerScope.of(context).crearDictado();
  final _texto = TextEditingController();
  List<IngredienteDetectado> _items = [];
  bool _escuchando = false;
  bool _pensando = false;

  @override
  void dispose() {
    _dictado.detener();
    _texto.dispose();
    super.dispose();
  }

  static const _barras = [8.0, 14.0, 22.0, 12.0, 26.0, 18.0, 10.0, 24.0, 16.0, 28.0, 12.0, 20.0, 9.0, 15.0, 6.0];

  Future<void> _alternar() async {
    if (_pensando) return;
    if (_escuchando) {
      await _dictado.detener();
      _terminoDeEscuchar();
      return;
    }
    setState(() {
      _escuchando = true;
      _texto.clear();
      _items = [];
    });
    final ok = await _dictado.iniciar(
      alTexto: (t) {
        if (mounted && _escuchando) setState(() => _texto.text = t);
      },
      alTerminar: _terminoDeEscuchar,
    );
    if (!ok && mounted) {
      setState(() => _escuchando = false);
      avisar(context, 'No pudimos usar el micrófono. Escribe lo que comiste.');
    }
  }

  /// Lo llaman el botón y el propio reconocimiento (silencio o error): solo cuenta la primera vez.
  void _terminoDeEscuchar() {
    if (!mounted || !_escuchando) return;
    setState(() => _escuchando = false);
    if (_texto.text.trim().length >= 3) _calcular();
  }

  Future<void> _calcular() async {
    final reconocimiento = EscanerScope.of(context).reconocimiento;
    setState(() => _pensando = true);
    try {
      final r = await reconocimiento.interpretarDictado(_texto.text.trim());
      if (mounted) setState(() => _items = r.ingredientes);
    } on ReconocimientoFallo catch (e) {
      if (mounted) avisar(context, e.mensaje);
    } catch (_) {
      if (mounted) avisar(context, 'No pudimos entender lo que comiste. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _pensando = false);
    }
  }

  Future<void> _editarGramos(int i) async {
    final g = await pedirGramos(context, titulo: _items[i].nombre, inicial: _items[i].gramos);
    if (g != null && mounted) setState(() => _items = [..._items]..[i] = _items[i].conGramos(g));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final comida = Comida.segunHora(DateTime.now());
    final total = _items.fold(Nutrientes.cero, (a, d) => a + d.nutrientes);
    final listo = !_escuchando && !_pensando && _items.isNotEmpty;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al escáner'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Dictar comida', style: NeuText.outfit(19, color: c.text)),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                Column(
                  children: [
                    Semantics(
                      button: true,
                      toggled: _escuchando,
                      label: _escuchando ? 'Detener' : 'Hablar',
                      excludeSemantics: true,
                      child: GestureDetector(
                        key: const Key('vozMic'),
                        onTap: _alternar,
                        child: NeuBox(
                          width: 150,
                          height: 150,
                          circle: true,
                          shadows: _escuchando ? null : Neu.raised(c, 10, blur: 20),
                          insetShadows: _escuchando ? Neu.inset(c, 8, blur: 16) : null,
                          alignment: Alignment.center,
                          child: NeuBox(
                            width: 104,
                            height: 104,
                            circle: true,
                            color: _escuchando ? c.accent : c.bg,
                            insetShadows: _escuchando ? null : Neu.inset(c, 5, blur: 10),
                            shadows: _escuchando ? const [NeuShadow(4, 4, 10, Color(0x2E000000))] : null,
                            alignment: Alignment.center,
                            child: NeuIcon(
                              Ico.micStand,
                              size: 42,
                              stroke: 1.8,
                              color: _escuchando ? c.onAccent : c.accent,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 28,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final (i, h) in _barras.indexed) ...[
                            if (i > 0) const SizedBox(width: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 4,
                              height: _escuchando ? h : 4,
                              decoration: BoxDecoration(
                                color: _escuchando ? c.accent : c.shadowDark,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _escuchando
                          ? 'Escuchando… toca para terminar'
                          : (_pensando ? 'Calculando…' : 'Toca el micrófono y di lo que comiste'),
                      style: NeuText.sans(14, weight: FontWeight.w600, color: _escuchando ? c.accent : c.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                NeuBox.inset(
                  context,
                  n: 5,
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LO QUE ENTENDIMOS',
                        style: NeuText.sans(
                          12,
                          weight: FontWeight.w600,
                          color: c.textMuted,
                        ).copyWith(letterSpacing: 0.4),
                      ),
                      const SizedBox(height: 6),
                      NeuTextField(
                        key: const Key('vozTexto'),
                        controller: _texto,
                        hint: 'Ej.: dos huevos revueltos, una tostada y un café con leche',
                        height: 96,
                        maxLines: 3,
                        fontSize: 16,
                        onChanged: (_) => setState(() {}),
                      ),
                      if (!_escuchando && !_pensando && _texto.text.trim().length >= 3 && _items.isEmpty) ...[
                        const SizedBox(height: 10),
                        NeuButton.secondary(key: const Key('vozCalcular'), label: 'Calcular', onPressed: _calcular),
                      ],
                    ],
                  ),
                ),
                if (listo) ...[
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text('Alimentos detectados', style: NeuText.outfit(17, color: c.text)),
                      ),
                      Text(
                        context.unidades.energia(total.kcal),
                        style: NeuText.sans(14, weight: FontWeight.w700, color: c.accent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  NeuCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (final (i, d) in _items.indexed)
                          Semantics(
                            button: true,
                            label: 'Cambiar la cantidad de ${d.nombre}',
                            child: GestureDetector(
                              key: Key('vozItem_$i'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _editarGramos(i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                decoration: BoxDecoration(
                                  border: i < _items.length - 1 ? Border(bottom: BorderSide(color: c.divider)) : null,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            d.nombre,
                                            style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                                          ),
                                          const SizedBox(height: 1),
                                          Text(
                                            '${d.porcion ?? context.unidades.comida(d.gramos)} · P ${r1(d.nutrientes.proteina)} · '
                                            'C ${r1(d.nutrientes.carb)} · G ${r1(d.nutrientes.grasa)}',
                                            style: NeuText.sans(12, color: c.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${d.nutrientes.kcal.round()}',
                                      style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Toca un alimento para cambiar la cantidad. Consejo: di las cantidades («200 gramos», '
                    '«una taza») para más precisión.',
                    style: NeuText.sans(12, color: c.textMuted, height: 1.45),
                  ),
                ],
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: Opacity(
              opacity: listo ? 1 : 0.5,
              child: NeuButton(
                label: anadirA(comida),
                height: 56,
                radius: 18,
                fontSize: 15,
                onPressed: listo ? () => anadirAlDiario(context, _items, comida: comida) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
