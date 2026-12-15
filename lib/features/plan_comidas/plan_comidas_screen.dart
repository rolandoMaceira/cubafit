import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import '../onboarding/plan.dart';
import 'plan_comidas_logica.dart';

/// Plan de comidas sugerido a partir de la meta de peso y de cómo quiere comer
/// la persona.
class PlanComidasScreen extends StatefulWidget {
  const PlanComidasScreen({
    super.key,
    required this.perfil,
    this.hoy,
    this.prefs = const PrefsDieta(),
    this.banco,
    this.cambios = const {},
    this.generando = false,
    this.onPersonalizar,
    this.onArmarConIA,
    this.onCambiar,
    this.onCoach,
  });

  final PerfilInicial perfil;

  /// Fecha de partida de los hitos (por defecto, hoy).
  final DateTime? hoy;
  final PrefsDieta prefs;

  /// Platos que armó la IA; si falta se usan los de la app.
  final BancoPlatos? banco;

  /// Platos que la persona cambió a mano («día:puesto» → desplazamiento).
  final Map<String, int> cambios;

  /// La IA está armando los platos.
  final bool generando;
  final VoidCallback? onPersonalizar;
  final VoidCallback? onArmarConIA;

  /// Pide otro plato para la comida [puesto] del día [dia] (1 = primer día).
  final void Function(int dia, int puesto)? onCambiar;
  final VoidCallback? onCoach;

  @override
  State<PlanComidasScreen> createState() => _PlanComidasScreenState();
}

class _PlanComidasScreenState extends State<PlanComidasScreen> {
  int _dia = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final perfil = widget.perfil;
    final plan = planDeComidas(perfil, prefs: widget.prefs, banco: widget.banco, cambios: widget.cambios);
    final dia = plan.dias[_dia.clamp(0, plan.dias.length - 1)];
    final m = plan.metas;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Tu plan de comidas', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${miles(m.kcal)} kcal · ${m.proteina.round()} g de proteína',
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
              padding: EdgeInsets.fromLTRB(24, 8, 24, NeuInsets.bottom(context, 28)),
              children: [
                _Camino(perfil: perfil, hitos: plan.hitos, hoy: widget.hoy ?? DateTime.now()),
                const SizedBox(height: 18),
                _TuDieta(
                  prefs: widget.prefs,
                  esIA: plan.esIA,
                  generando: widget.generando,
                  onPersonalizar: widget.onPersonalizar,
                  onArmarConIA: widget.onArmarConIA,
                ),
                if (plan.avisos.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final a in plan.avisos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(a, style: NeuText.sans(12, color: c.fat, height: 1.4)),
                    ),
                ],
                const SizedBox(height: 22),
                Text('Un día de comidas', style: NeuText.outfit(17, color: c.text)),
                const SizedBox(height: 12),
                _SelectorDia(total: plan.dias.length, actual: _dia, onChanged: (d) => setState(() => _dia = d)),
                const SizedBox(height: 14),
                _ResumenDia(dia: dia, metas: m),
                for (final comida in dia.comidas) ...[
                  const SizedBox(height: 14),
                  _TarjetaComida(
                    comida: comida,
                    onCambiar: widget.onCambiar == null ? null : () => widget.onCambiar!(dia.numero, comida.puesto),
                  ),
                ],
                const SizedBox(height: 22),
                Text('Para que te funcione', style: NeuText.outfit(17, color: c.text)),
                const SizedBox(height: 12),
                NeuCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, t) in plan.consejos.indexed) ...[
                        if (i > 0) const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 5, right: 10),
                              child: ColorDot(c.accent, size: 7),
                            ),
                            Expanded(child: Text(t, style: NeuText.sans(13, color: c.textSoft, height: 1.45))),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.onCoach != null) ...[
                  const SizedBox(height: 14),
                  NeuCard(
                    radius: 20,
                    padding: const EdgeInsets.all(14),
                    onTap: widget.onCoach,
                    child: Row(
                      children: [
                        NeuIconWell(icon: Ico.smile, color: c.accent, size: 40, radius: 13),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '¿Algo no te cuadra? Pregúntale al coach',
                                style: NeuText.sans(14, weight: FontWeight.w700, color: c.text),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Sustituciones, qué hacer si no tienes un ingrediente…',
                                style: NeuText.sans(12, color: c.textMuted),
                              ),
                            ],
                          ),
                        ),
                        NeuIcon(Ico.chevron, size: 16, color: c.textMuted, stroke: 2.2),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  'Sugerencia orientativa con cantidades aproximadas. No sustituye el consejo de un profesional de la salud.',
                  style: NeuText.sans(12, color: c.textMuted, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Resumen de cómo está armada la dieta y los botones para cambiarla.
class _TuDieta extends StatelessWidget {
  const _TuDieta({
    required this.prefs,
    required this.esIA,
    required this.generando,
    required this.onPersonalizar,
    required this.onArmarConIA,
  });

  final PrefsDieta prefs;
  final bool esIA;
  final bool generando;
  final VoidCallback? onPersonalizar;
  final VoidCallback? onArmarConIA;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final resumen = [
      '${prefs.comidasDia} comidas',
      prefs.alimentacion.etiqueta,
      prefs.disponibilidad.etiqueta,
      if (prefs.evita.isNotEmpty) 'sin ${prefs.evita.map((e) => e.etiqueta.toLowerCase()).join(', ')}',
    ].join(' · ');
    return NeuCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NeuIconWell(icon: esIA ? Ico.flash : Ico.menu, color: c.accent, size: 40, radius: 13),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      esIA ? 'Dieta armada por la IA' : 'Tu dieta a tu manera',
                      style: NeuText.sans(14, weight: FontWeight.w700, color: c.text),
                    ),
                    const SizedBox(height: 2),
                    Text(resumen, style: NeuText.sans(12, color: c.textMuted, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          if (onPersonalizar != null || onArmarConIA != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (onPersonalizar != null)
                  Expanded(
                    child: NeuButton.secondary(label: 'Personalizar', height: 46, onPressed: generando ? null : onPersonalizar),
                  ),
                if (onPersonalizar != null && onArmarConIA != null) const SizedBox(width: 12),
                if (onArmarConIA != null)
                  Expanded(
                    child: NeuButton(
                      label: esIA ? 'Rehacer con IA' : 'Armar con IA',
                      height: 46,
                      fontSize: 14,
                      radius: 16,
                      loading: generando,
                      onPressed: generando ? null : onArmarConIA,
                    ),
                  ),
              ],
            ),
            if (generando) ...[
              const SizedBox(height: 10),
              Text(
                'La IA está pensando tus platos. Puede tardar hasta un minuto.',
                style: NeuText.sans(12, color: c.textMuted, height: 1.4),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// El recorrido «78.4 kg → 74.0 kg» con sus hitos semanales.
class _Camino extends StatelessWidget {
  const _Camino({required this.perfil, required this.hitos, required this.hoy});

  final PerfilInicial perfil;
  final List<HitoPeso> hitos;
  final DateTime hoy;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final plan = perfil.plan;
    final mantener = perfil.objetivo == Objetivo.mantener || hitos.isEmpty;
    final dif = (plan.pesoMeta - perfil.pesoKg).abs();
    final titulo = mantener
        ? 'Mantener ${perfil.pesoKg.toStringAsFixed(1)} kg'
        : '${perfil.pesoKg.toStringAsFixed(1)} → ${plan.pesoMeta.toStringAsFixed(1)} kg';
    final texto = mantener
        ? 'Tu plan reparte tus calorías para sostener el peso.'
        : '${perfil.objetivo == Objetivo.perder ? 'Bajar' : 'Subir'} ${dif.toStringAsFixed(1)} kg · '
              'llegarías hacia ${epocaDelMes(plan.llegada(hoy))}';

    return NeuCard(
      radius: 26,
      depth: 8,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NeuIconWell(icon: Ico.flag, color: c.accent, size: 44, radius: 14, raised: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: NeuText.outfit(22, weight: FontWeight.w700, color: c.text)),
                    const SizedBox(height: 2),
                    Text(texto, style: NeuText.sans(13, color: c.textMuted, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          if (!mantener) ...[
            const SizedBox(height: 18),
            for (final (i, h) in hitos.indexed)
              _FilaHito(
                hito: h,
                ultimo: i == hitos.length - 1,
                fecha: hoy.add(Duration(days: h.semana * 7)),
              ),
          ],
        ],
      ),
    );
  }
}

class _FilaHito extends StatelessWidget {
  const _FilaHito({required this.hito, required this.ultimo, required this.fecha});

  final HitoPeso hito;
  final bool ultimo;
  final DateTime fecha;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Padding(
      padding: EdgeInsets.only(bottom: ultimo ? 0 : 10),
      child: Row(
        children: [
          ColorDot(ultimo ? c.accent : c.textMuted, size: ultimo ? 10 : 8),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              ultimo ? 'Semana ${hito.semana} · meta' : 'Semana ${hito.semana}',
              style: NeuText.sans(13, weight: ultimo ? FontWeight.w600 : FontWeight.w500, color: c.textSoft),
            ),
          ),
          Text(diaMes(fecha), style: NeuText.sans(12, color: c.textMuted)),
          const SizedBox(width: 12),
          SizedBox(
            width: 64,
            child: Text(
              '${hito.kg.toStringAsFixed(1)} kg',
              textAlign: TextAlign.end,
              style: NeuText.sans(14, weight: FontWeight.w700, color: ultimo ? c.accent : c.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectorDia extends StatelessWidget {
  const _SelectorDia({required this.total, required this.actual, required this.onChanged});

  final int total;
  final int actual;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
    child: Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          NeuChip(label: 'Día ${i + 1}', selected: i == actual, onTap: () => onChanged(i)),
        ],
      ],
    ),
  );
}

class _ResumenDia extends StatelessWidget {
  const _ResumenDia({required this.dia, required this.metas});

  final DiaPlan dia;
  final Metas metas;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    Widget macro(String valor, String nombre, Color color) => Expanded(
      child: Column(
        children: [
          Text(valor, style: NeuText.outfit(17, color: c.text)),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ColorDot(color, size: 8),
              const SizedBox(width: 5),
              Text(nombre, style: NeuText.sans(12, color: c.textMuted)),
            ],
          ),
        ],
      ),
    );

    final falta = (metas.proteina - dia.proteina).round();
    return NeuCard(
      inset: true,
      depth: 5,
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              macro(miles(dia.kcal), 'kcal', c.accent),
              macro('${dia.proteina.round()} g', 'Proteína', c.protein),
              macro('${dia.carb.round()} g', 'Carbos', c.carbs),
              macro('${dia.grasa.round()} g', 'Grasas', c.fat),
            ],
          ),
          if (falta >= 15) ...[
            const SizedBox(height: 12),
            Text(
              'Te faltan unos $falta g de proteína para tu meta. Suma una fuente (2 huevos ≈ 12 g, 100 g de pollo ≈ 30 g) o prueba «Armar con IA».',
              textAlign: TextAlign.center,
              style: NeuText.sans(12, color: c.textMuted, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

class _TarjetaComida extends StatelessWidget {
  const _TarjetaComida({required this.comida, this.onCambiar});

  final ComidaPlan comida;
  final VoidCallback? onCambiar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  comida.etiqueta.toUpperCase(),
                  style: NeuText.sans(11, weight: FontWeight.w700, color: c.accent).copyWith(letterSpacing: 0.8),
                ),
              ),
              Text('${miles(comida.kcal)} kcal', style: NeuText.sans(13, weight: FontWeight.w700, color: c.text)),
            ],
          ),
          const SizedBox(height: 4),
          Text(comida.nombre, style: NeuText.outfit(17, color: c.text)),
          if (comida.preparacion != null) ...[
            const SizedBox(height: 4),
            Text(comida.preparacion!, style: NeuText.sans(12, color: c.textMuted, height: 1.4)),
          ],
          const SizedBox(height: 10),
          for (final comp in comida.componentes)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: comp.nombre,
                        style: NeuText.sans(13, color: c.textSoft),
                        children: [
                          if (comp.medida != null)
                            TextSpan(text: '  ≈ ${comp.medida}', style: NeuText.sans(12, color: c.textMuted)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('${comp.gramos} g', style: NeuText.sans(13, weight: FontWeight.w600, color: c.textMuted)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'P ${comida.proteina.round()} g · C ${comida.carb.round()} g · G ${comida.grasa.round()} g',
                  style: NeuText.sans(12, color: c.textMuted),
                ),
              ),
              if (onCambiar != null)
                Semantics(
                  button: true,
                  label: 'Cambiar ${comida.nombre}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onCambiar,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NeuIcon(Ico.refresh, size: 15, color: c.accent),
                          const SizedBox(width: 6),
                          Text('Cambiar', style: NeuText.sans(13, weight: FontWeight.w700, color: c.accent)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cuestionario para personalizar la dieta.
class PersonalizarDietaScreen extends StatefulWidget {
  const PersonalizarDietaScreen({super.key, required this.inicial, required this.onGuardar});

  final PrefsDieta inicial;
  final ValueChanged<PrefsDieta> onGuardar;

  @override
  State<PersonalizarDietaScreen> createState() => _PersonalizarDietaScreenState();
}

class _PersonalizarDietaScreenState extends State<PersonalizarDietaScreen> {
  late PrefsDieta _p = widget.inicial;
  late final _notas = TextEditingController(text: _p.notas);

  @override
  void dispose() {
    _notas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Personaliza tu dieta', textAlign: TextAlign.center, style: NeuText.outfit(19, color: c.text)),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              children: [
                Text(
                  'Cuanto más real sea lo que cuentes, más real será tu menú.',
                  style: NeuText.sans(13, color: c.textMuted, height: 1.45),
                ),
                const SizedBox(height: 20),
                Text('Comidas al día', style: NeuText.outfit(16, color: c.text)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final n in const [3, 4, 5]) ...[
                      if (n > 3) const SizedBox(width: 10),
                      NeuChip(
                        label: '$n',
                        selected: _p.comidasDia == n,
                        onTap: () => setState(() => _p = _p.copyWith(comidasDia: n)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  switch (_p.comidasDia) {
                    3 => 'Desayuno, almuerzo y cena.',
                    5 => 'Con una merienda a media mañana y otra por la tarde.',
                    _ => 'Desayuno, almuerzo, merienda y cena.',
                  },
                  style: NeuText.sans(12, color: c.textMuted),
                ),
                const SizedBox(height: 22),
                Text('Cómo comes', style: NeuText.outfit(16, color: c.text)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final a in Alimentacion.values)
                      NeuChip(
                        label: a.etiqueta,
                        selected: _p.alimentacion == a,
                        onTap: () => setState(() => _p = _p.copyWith(alimentacion: a)),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(_p.alimentacion.pista, style: NeuText.sans(12, color: c.textMuted)),
                const SizedBox(height: 22),
                Text('Lo que no comes', style: NeuText.outfit(16, color: c.text)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final e in Evita.values)
                      NeuChip(
                        label: e.etiqueta,
                        selected: _p.evita.contains(e),
                        onTap: () => setState(() {
                          final nuevo = {..._p.evita};
                          nuevo.contains(e) ? nuevo.remove(e) : nuevo.add(e);
                          _p = _p.copyWith(evita: nuevo);
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text('Lo que consigues', style: NeuText.outfit(16, color: c.text)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final d in Disponibilidad.values)
                      NeuChip(
                        label: d.etiqueta,
                        selected: _p.disponibilidad == d,
                        onTap: () => setState(() => _p = _p.copyWith(disponibilidad: d)),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(_p.disponibilidad.pista, style: NeuText.sans(12, color: c.textMuted)),
                const SizedBox(height: 22),
                Campo(
                  label: 'Cuéntale a la IA (opcional)',
                  child: NeuTextField(
                    controller: _notas,
                    hint: 'Alergias, horarios, no tengo horno, lo que me gusta…',
                    maxLines: 3,
                    height: 96,
                    fontSize: 14,
                    onChanged: (t) => _p = _p.copyWith(notas: t.trim()),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Esto solo lo usa «Armar con IA»: el menú de la app aplica lo de arriba.',
                  style: NeuText.sans(12, color: c.textMuted, height: 1.4),
                ),
              ],
            ),
          ),
          NeuBottomBar(
            child: NeuButton(
              label: 'Guardar',
              onPressed: () {
                widget.onGuardar(_p);
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
