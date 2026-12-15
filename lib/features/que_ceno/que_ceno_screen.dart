import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../escaner/plato_screen.dart' show r1;
import '../onboarding/onboarding_widgets.dart';
import 'ideas.dart';

enum _Filtro {
  paraTi('Para ti'),
  ligero('Ligero'),
  vegetariano('Vegetariano'),
  proteina('Alto en proteína');

  const _Filtro(this.nombre);
  final String nombre;
}

/// 26 · ¿Qué ceno?
class QueCenoScreen extends StatefulWidget {
  const QueCenoScreen({super.key, required this.queda, required this.ideas, required this.onAnadir, this.onCarta});

  /// Lo que falta para cerrar el día.
  final Nutrientes queda;
  final List<IdeaCena> ideas;
  final ValueChanged<IdeaCena> onAnadir;
  final VoidCallback? onCarta;

  @override
  State<QueCenoScreen> createState() => _QueCenoScreenState();
}

class _QueCenoScreenState extends State<QueCenoScreen> {
  _Filtro _filtro = _Filtro.paraTi;
  int _sel = 0;
  int _ronda = 0;

  List<IdeaCena> get _lista {
    final queda = widget.queda;
    var l = switch (_filtro) {
      _Filtro.paraTi => widget.ideas,
      _Filtro.ligero => widget.ideas.where((i) => i.total.kcal <= queda.kcal * 0.7).toList(),
      _Filtro.vegetariano => widget.ideas.where((i) => i.vegetariano).toList(),
      _Filtro.proteina => [...widget.ideas]..sort((a, b) => b.total.proteina.compareTo(a.total.proteina)),
    };
    // «Ver otras ideas» pasa a las tres siguientes.
    if (l.length > 3) {
      final desde = (_ronda * 3) % l.length;
      l = [...l.skip(desde), ...l.take(desde)];
    }
    return l.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = context.unidades;
    final q = widget.queda;
    final lista = _lista;
    final sel = lista.isEmpty ? null : lista[_sel.clamp(0, lista.length - 1)];

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al inicio'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('¿Qué ceno?', style: NeuText.outfit(19, color: c.text)),
                    ),
                  ),
                ),
                NeuIconButton(
                  icon: Ico.refresh,
                  label: 'Ver otras ideas',
                  color: c.accent,
                  onPressed: () => setState(() {
                    _ronda++;
                    _sel = 0;
                  }),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                NeuCard(
                  inset: true,
                  depth: 5,
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Para cerrar el día te quedan', style: NeuText.sans(13, color: c.textMuted)),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: '${u.valorEnergia(q.kcal)} ',
                                style: NeuText.outfit(28, weight: FontWeight.w700, color: c.accent),
                                children: [
                                  TextSpan(
                                    text: u.unidadEnergia,
                                    style: NeuText.outfit(14, weight: FontWeight.w500, color: c.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          for (final (letra, v, color) in [
                            ('P', q.proteina, c.protein),
                            ('C', q.carb, c.carbsText),
                            ('G', q.grasa, c.fat),
                          ]) ...[
                            const SizedBox(width: 10),
                            Text.rich(
                              TextSpan(
                                style: NeuText.sans(13, color: c.text),
                                children: [
                                  TextSpan(
                                    text: letra,
                                    style: TextStyle(color: color, fontWeight: FontWeight.w700),
                                  ),
                                  TextSpan(text: ' ${v.round()} g'),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                NeuCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  onTap: widget.onCarta,
                  child: Row(
                    children: [
                      NeuIconWell(icon: Ico.menu, color: c.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '¿Cenas fuera?',
                              style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              'Escanea la carta y te decimos qué pedir',
                              style: NeuText.sans(12, color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                      NeuIcon(Ico.chevron, size: 16, stroke: 2.2, color: c.textMuted),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    padding: const EdgeInsets.only(top: 2, bottom: 8),
                    children: [
                      for (final (i, f) in _Filtro.values.indexed) ...[
                        if (i > 0) const SizedBox(width: 8),
                        _ChipFiltro(
                          texto: f.nombre,
                          on: f == _filtro,
                          onTap: () => setState(() {
                            _filtro = f;
                            _sel = 0;
                            _ronda = 0;
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Basado en lo que sueles comer y en lo que te falta hoy.',
                  style: NeuText.sans(12, color: c.textMuted),
                ),
                if (lista.isEmpty) ...[
                  const SizedBox(height: 16),
                  NeuCard(
                    inset: true,
                    depth: 5,
                    radius: 22,
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No hay ideas con este filtro todavía.',
                      textAlign: TextAlign.center,
                      style: NeuText.sans(14, color: c.textMuted),
                    ),
                  ),
                ],
                for (final (i, idea) in lista.indexed) ...[
                  const SizedBox(height: 16),
                  _TarjetaIdea(idea: idea, on: idea == sel, onTap: () => setState(() => _sel = i)),
                ],
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: NeuButton(
              label: sel == null ? 'Añadir a la cena' : 'Añadir a la cena · ${u.energia(sel.total.kcal)}',
              height: 56,
              radius: 18,
              fontSize: 15,
              onPressed: sel == null ? null : () => widget.onAnadir(sel),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipFiltro extends StatelessWidget {
  const _ChipFiltro({required this.texto, required this.on, required this.onTap});

  final String texto;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: onTap,
        child: NeuBox(
          height: 38,
          radius: 13,
          color: c.bg,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shadows: on ? null : Neu.raised(c, 4),
          insetShadows: on ? Neu.inset(c, 3) : null,
          alignment: Alignment.center,
          child: Text(
            texto,
            style: NeuText.sans(13, weight: FontWeight.w600, color: on ? c.accent : c.textSoft),
          ),
        ),
      ),
    );
  }
}

class _TarjetaIdea extends StatelessWidget {
  const _TarjetaIdea({required this.idea, required this.on, required this.onTap});

  final IdeaCena idea;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final n = idea.total;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: onTap,
        child: NeuBox(
          radius: 22,
          color: c.bg,
          padding: const EdgeInsets.all(12),
          shadows: on ? null : Neu.raised(c, 6),
          insetShadows: on ? Neu.inset(c, 5) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  NeuIconWell(icon: Ico.basket, color: c.accent, size: 72, radius: 18, iconSize: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          idea.nombre,
                          style: NeuText.sans(15, weight: FontWeight.w600, color: c.text, height: 1.25),
                        ),
                        const SizedBox(height: 3),
                        Text(idea.meta, style: NeuText.sans(12, color: c.textMuted)),
                        const SizedBox(height: 3),
                        Text(
                          '${context.unidades.energia(n.kcal)} · P ${r1(n.proteina)} · C ${r1(n.carb)} · G ${r1(n.grasa)}',
                          style: NeuText.sans(12, color: c.textSoft),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  NeuBox.inset(
                    context,
                    n: 2,
                    width: 24,
                    height: 24,
                    circle: true,
                    alignment: Alignment.center,
                    child: on ? ColorDot(c.accent, size: 12) : null,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: NeuProgressBar(value: idea.encaje / 100, color: c.accent),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Encaja ${idea.encaje}%',
                    style: NeuText.sans(12, weight: FontWeight.w700, color: c.accent),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(idea.porque, style: NeuText.sans(12, color: c.textMuted, height: 1.4)),
            ],
          ),
        ),
      ),
    );
  }
}
