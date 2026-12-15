import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'horarios.dart';

/// 41 · Recordatorios inteligentes.
class RecordatoriosScreen extends StatelessWidget {
  const RecordatoriosScreen({
    super.key,
    required this.config,
    required this.horario,
    required this.onCambiar,
  });

  final ConfigRecordatorios config;
  final HorarioHabitual horario;
  final ValueChanged<ConfigRecordatorios> onCambiar;

  static const _orden = [
    TipoRecordatorio.desayuno,
    TipoRecordatorio.almuerzo,
    TipoRecordatorio.cena,
    TipoRecordatorio.snack,
    TipoRecordatorio.pesarte,
  ];

  /// Pide la hora de inicio y la de fin del silencio, una tras otra.
  Future<void> _elegirSilencio(BuildContext context) async {
    TimeOfDay de(Minutos m) => TimeOfDay(hour: m ~/ 60, minute: m % 60);
    final desde = await showTimePicker(
      context: context,
      initialTime: de(config.silencioDesde),
      helpText: 'NO MOLESTAR · DESDE',
    );
    if (desde == null || !context.mounted) return;
    final hasta = await showTimePicker(
      context: context,
      initialTime: de(config.silencioHasta),
      helpText: 'NO MOLESTAR · HASTA',
    );
    if (hasta == null) return;
    onCambiar(config.con(
      silencioDesde: desde.hour * 60 + desde.minute,
      silencioHasta: hasta.hour * 60 + hasta.minute,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final smart = config.inteligente;
    final aprendido = [Comida.desayuno, Comida.almuerzo, Comida.cena].any((x) => horario.entreSemana(x) != null);
    final intro = smart
        ? (aprendido
              ? 'Aprendimos tu horario de las últimas 3 semanas. Te avisamos solo si se te pasa una comida.'
              : 'Aún aprendemos tu horario: mientras tanto usamos horas fijas y te avisamos solo si se te pasa una comida.')
        : 'Recibirás los avisos siempre a la misma hora, aunque ya hayas registrado.';

    // Barras del día: la hora habitual de cada comida (o la fija).
    final barras = [
      (Comida.desayuno, c.carbs, 'Desayuno'),
      (Comida.almuerzo, c.accent, 'Almuerzo'),
      (Comida.merienda, const Color(0xFF9AA79E), 'Snack'),
      (Comida.cena, c.fat, 'Cena'),
    ];
    int minuto(Comida x) =>
        horario.entreSemana(x) ??
        switch (x) {
          Comida.desayuno => 8 * 60,
          Comida.almuerzo => 13 * 60,
          Comida.merienda => 17 * 60,
          Comida.cena => 21 * 60,
        };

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al perfil'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Recordatorios', style: NeuText.outfit(19, color: c.text)),
                    ),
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
                NeuSegmented<bool>(
                  options: const [true, false],
                  selected: smart,
                  height: 42,
                  fontSize: 14,
                  labelOf: (v) => v ? 'Inteligente' : 'Horas fijas',
                  onChanged: (v) => onCambiar(config.con(inteligente: v)),
                ),
                const SizedBox(height: 16),
                NeuCard(
                  radius: 24,
                  depth: 8,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          NeuIconWell(icon: Ico.sun, color: c.accent, size: 36, radius: 12, iconSize: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(intro, style: NeuText.sans(14, color: c.text, height: 1.4)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      NeuBox.inset(
                        context,
                        n: 3,
                        height: 54,
                        radius: 14,
                        clip: true,
                        child: LayoutBuilder(
                          builder: (context, box) => Stack(
                            children: [
                              for (final (comida, color, _) in barras)
                                Positioned(
                                  left: box.maxWidth * (minuto(comida) - 45) / (24 * 60),
                                  width: box.maxWidth * 90 / (24 * 60),
                                  top: 10,
                                  bottom: 18,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              Positioned(
                                left: 8,
                                right: 8,
                                bottom: 2,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    for (final t in ['0 h', '6', '12', '18', '24'])
                                      Text(t, style: NeuText.sans(10, color: c.textMuted)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          for (final (_, color, nombre) in barras)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                                ),
                                const SizedBox(width: 5),
                                Text(nombre, style: NeuText.sans(11, color: c.textMuted)),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                NeuCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: Column(
                    children: [
                      for (final (i, t) in _orden.indexed)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: i < _orden.length - 1 ? Border(bottom: BorderSide(color: c.divider)) : null,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.nombre,
                                      style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      smart
                                          ? horario.explicacion(t)
                                          : (t == TipoRecordatorio.pesarte ? 'Lunes' : 'Todos los días'),
                                      style: NeuText.sans(12, color: c.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                hhmm(smart ? horario.aviso(t) : t.horaFija * 60 + t.minutoFijo),
                                style: NeuText.outfit(15, color: config.activo(t) ? c.text : const Color(0xFF9AA79E)),
                              ),
                              const SizedBox(width: 12),
                              NeuSwitch(
                                value: config.activo(t),
                                label: t.nombre,
                                compacto: true,
                                onChanged: (_) => onCambiar(config.con(cambiar: t)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                NeuCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  onTap: () => _elegirSilencio(context),
                  child: Row(
                    children: [
                      NeuIconWell(icon: Ico.moon, color: c.fat, size: 36, radius: 12, iconSize: 18),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'No molestar',
                              style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                            ),
                            const SizedBox(height: 1),
                            Text('Sin avisos de ${hhmm(config.silencioDesde)} a ${hhmm(config.silencioHasta)}', style: NeuText.sans(12, color: c.textMuted)),
                          ],
                        ),
                      ),
                      NeuIcon(Ico.chevron, size: 16, stroke: 2.2, color: c.textMuted),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Si registras una comida antes de la hora, el aviso no llega. Nunca más de 4 avisos al día.',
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
