import 'package:flutter/material.dart';

import '../../data/diario_store.dart' show soloDia;
import '../../data/habitos.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';

const estadosAnimo = ['Tranquilo', 'Contento', 'Cansado', 'Estresado', 'Ansioso', 'Aburrido'];
const motivosComida = ['Hambre real', 'Hora de comer', 'Antojo', 'Estrés', 'Social'];

/// «Los días que marcas «Estresado» cenas un 35 % más.» Necesita al menos
/// tres registros con ese estado; si no, devuelve nulo.
String? patronAnimo(List<RegistroAnimo> animos, List<Registro> historial) {
  double kcal(DateTime dia, Comida c) =>
      historial.where((r) => soloDia(r.fecha) == dia && r.comida == c).fold(0.0, (a, r) => a + r.nutrientes.kcal);

  for (final estado in ['Estresado', 'Ansioso', 'Cansado', 'Aburrido']) {
    for (final comida in [Comida.cena, Comida.almuerzo, Comida.merienda]) {
      final con = {
        for (final a in animos)
          if (a.estados.contains(estado) && a.comida == comida) soloDia(a.fecha),
      };
      if (con.length < 3) continue;
      final todos = {for (final r in historial.where((r) => r.comida == comida)) soloDia(r.fecha)};
      final sin = todos.difference(con);
      if (sin.length < 3) continue;
      final mCon = con.map((d) => kcal(d, comida)).reduce((a, b) => a + b) / con.length;
      final mSin = sin.map((d) => kcal(d, comida)).reduce((a, b) => a + b) / sin.length;
      if (mSin == 0) continue;
      final pct = ((mCon / mSin - 1) * 100).round();
      if (pct.abs() < 15) continue;
      final verbo = switch (comida) {
        Comida.cena => 'cenas',
        Comida.almuerzo => 'almuerzas',
        _ => 'picas',
      };
      return 'Los días que marcas «$estado» $verbo un ${pct.abs()} % ${pct > 0 ? 'más' : 'menos'}. '
          'Registrarlo te ayuda a darte cuenta a tiempo.';
    }
  }
  return null;
}

/// 42 · Ánimo y hambre.
class AnimoScreen extends StatefulWidget {
  const AnimoScreen({
    super.key,
    required this.comida,
    required this.hora,
    required this.patron,
    required this.onGuardar,
  });

  final Comida comida;
  final DateTime hora;

  /// Texto del patrón detectado (o nulo si aún no hay datos).
  final String? patron;

  /// Devuelve si se guardó.
  final Future<bool> Function(RegistroAnimo) onGuardar;

  @override
  State<AnimoScreen> createState() => _AnimoScreenState();
}

class _AnimoScreenState extends State<AnimoScreen> {
  int _hambre = 3;
  int _saciedad = 3;
  final _estados = <String>{};
  final _motivos = <String>{};
  final _nota = TextEditingController();

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nota = _nota.text.trim();
    final ok = await widget.onGuardar(
      RegistroAnimo(
        fecha: widget.hora,
        comida: widget.comida,
        hambre: _hambre,
        saciedad: _saciedad,
        estados: [..._estados],
        motivos: [..._motivos],
        nota: nota.isEmpty ? null : nota,
      ),
    );
    if (ok && mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final h = widget.hora;
    Widget escala(String titulo, List<String> etiquetas, int valor, ValueChanged<int> onValor) => NeuCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: NeuText.sans(15, weight: FontWeight.w700, color: c.text),
                ),
              ),
              Text(
                etiquetas[valor - 1],
                style: NeuText.sans(13, weight: FontWeight.w600, color: c.accent),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var n = 1; n <= 5; n++) ...[
                if (n > 1) const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: n == valor,
                    label: '$n · ${etiquetas[n - 1]}',
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: () => onValor(n),
                      child: NeuBox(
                        height: 48,
                        radius: 15,
                        color: n == valor ? c.accent : c.bg,
                        shadows: n == valor ? null : Neu.raised(c, 4),
                        insetShadows: n == valor ? const [NeuShadow(3, 3, 6, Color(0x2E000000))] : null,
                        alignment: Alignment.center,
                        child: Text(
                          '$n',
                          style: NeuText.outfit(
                            18,
                            weight: FontWeight.w700,
                            color: n == valor ? c.onAccent : c.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(etiquetas.first, style: NeuText.sans(11, color: c.textMuted)),
              Text(etiquetas.last, style: NeuText.sans(11, color: c.textMuted)),
            ],
          ),
        ],
      ),
    );

    Widget chips(String titulo, List<String> opciones, Set<String> elegidos) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          titulo,
          style: NeuText.sans(15, weight: FontWeight.w700, color: c.text),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in opciones)
              Semantics(
                button: true,
                selected: elegidos.contains(o),
                child: GestureDetector(
                  onTap: () => setState(() => elegidos.contains(o) ? elegidos.remove(o) : elegidos.add(o)),
                  child: NeuBox(
                    height: 38,
                    radius: 13,
                    color: c.bg,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shadows: elegidos.contains(o) ? null : Neu.raised(c, 4),
                    insetShadows: elegidos.contains(o) ? Neu.inset(c, 3) : null,
                    alignment: Alignment.center,
                    child: Text(
                      o,
                      style: NeuText.sans(
                        13,
                        weight: FontWeight.w600,
                        color: elegidos.contains(o) ? c.accent : c.textSoft,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al plato'),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('¿Cómo te sientes?', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${widget.comida.etiqueta} · ${h.hour}:${h.minute.toString().padLeft(2, '0')} · opcional',
                        style: NeuText.sans(12, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                escala(
                  'Hambre antes de comer',
                  const ['Nada', 'Poca', 'Normal', 'Bastante', 'Mucha'],
                  _hambre,
                  (v) => setState(() => _hambre = v),
                ),
                const SizedBox(height: 16),
                escala(
                  'Cómo te quedaste',
                  const ['Con hambre', 'Algo de hambre', 'Bien', 'Lleno', 'Demasiado lleno'],
                  _saciedad,
                  (v) => setState(() => _saciedad = v),
                ),
                const SizedBox(height: 16),
                chips('Tu estado de ánimo', estadosAnimo, _estados),
                const SizedBox(height: 16),
                chips('¿Por qué comiste?', motivosComida, _motivos),
                const SizedBox(height: 16),
                Text.rich(
                  TextSpan(
                    text: 'Nota ',
                    style: NeuText.sans(15, weight: FontWeight.w700, color: c.text),
                    children: [
                      TextSpan(
                        text: '(opcional)',
                        style: NeuText.sans(15, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                NeuTextField(controller: _nota, hint: 'Ej.: día largo en el trabajo', fontSize: 14),
                const SizedBox(height: 16),
                NeuCard(
                  inset: true,
                  depth: 4,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NeuIconWell(icon: Ico.chart, color: c.fat, size: 36, radius: 12, iconSize: 18, raised: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.patron == null ? 'Buscando patrones' : 'Patrón detectado',
                              style: NeuText.sans(14, weight: FontWeight.w700, color: c.text),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              widget.patron ??
                                  'Registra cómo te sientes unos días y te diremos si tu ánimo cambia cuánto comes.',
                              style: NeuText.sans(13, color: c.textMuted, height: 1.45),
                            ),
                          ],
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
            child: BotonesPie(
              secundario: 'Omitir',
              principal: 'Guardar',
              onSecundario: () => Navigator.of(context).maybePop(),
              onPrincipal: _guardar,
            ),
          ),
        ],
      ),
    );
  }
}
