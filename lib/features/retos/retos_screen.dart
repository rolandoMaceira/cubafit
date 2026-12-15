import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../data/diario_store.dart' show soloDia;
import '../../data/habitos.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'retos_catalogo.dart';

const _letras = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
const _diasLargos = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];

/// 40 · Retos e insignias.
class RetosScreen extends StatelessWidget {
  const RetosScreen({
    super.key,
    required this.hoy,
    required this.misRetos,
    required this.insignias,
    required this.onUnirse,
    required this.onSalir,
    required this.onMarcarHoy,
  });

  final DateTime hoy;
  final List<RetoUsuario> misRetos;
  final List<Insignia> insignias;
  final ValueChanged<String> onUnirse;
  final ValueChanged<String> onSalir;
  final void Function(String retoId, bool hecho) onMarcarHoy;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final dia = soloDia(hoy);
    final enCurso = misRetos.where((r) => r.enCurso(dia)).toList()..sort((a, b) => b.inicio.compareTo(a.inicio));
    final actual = enCurso.firstOrNull;
    final otros = retosDisponibles.where((r) => r.id != actual?.retoId).toList();
    final ganadas = insignias.where((i) => i.ganada).length;

    Color color(String clave) => switch (clave) {
      'carbs' => c.carbs,
      'fat' => c.fat,
      'water' => c.waterLight,
      'protein' => c.protein,
      _ => c.accent,
    };

    Widget titulo(String t, [String? derecha]) => Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            t,
            style: NeuText.sans(12, weight: FontWeight.w700, color: c.textMuted).copyWith(letterSpacing: 0.5),
          ),
        ),
        if (derecha != null) Text(derecha, style: NeuText.sans(12, color: c.textMuted)),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver a tu racha'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Retos e insignias', style: NeuText.outfit(19, color: c.text)),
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
                titulo('RETO EN CURSO'),
                const SizedBox(height: 16),
                if (actual != null)
                  _RetoActual(reto: actual, hoy: dia, onMarcar: (h) => onMarcarHoy(actual.retoId, h))
                else
                  NeuCard(
                    inset: true,
                    depth: 5,
                    radius: 22,
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Únete a un reto de la lista para empezar a sumar días.',
                      textAlign: TextAlign.center,
                      style: NeuText.sans(14, color: c.textMuted, height: 1.45),
                    ),
                  ),
                const SizedBox(height: 20),
                titulo('MÁS RETOS'),
                for (final r in otros) ...[
                  const SizedBox(height: 16),
                  _FilaReto(
                    reto: r,
                    mio: misRetos.where((m) => m.retoId == r.id && m.enCurso(dia)).firstOrNull,
                    onUnirse: () => onUnirse(r.id),
                    onSalir: () => onSalir(r.id),
                  ),
                ],
                const SizedBox(height: 20),
                titulo('TUS INSIGNIAS', '$ganadas de ${insignias.length}'),
                const SizedBox(height: 16),
                for (var fila = 0; fila < (insignias.length / 3).ceil(); fila++) ...[
                  if (fila > 0) const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var col = 0; col < 3; col++) ...[
                        if (col > 0) const SizedBox(width: 14),
                        Expanded(
                          child: fila * 3 + col < insignias.length
                              ? _Insignia(insignia: insignias[fila * 3 + col], color: color)
                              : const SizedBox(),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RetoActual extends StatelessWidget {
  const _RetoActual({required this.reto, required this.hoy, required this.onMarcar});

  final RetoUsuario reto;
  final DateTime hoy;
  final ValueChanged<bool> onMarcar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final def = retoPorId(reto.retoId)!;
    final dias = [for (var i = 0; i < def.dias; i++) reto.inicio.add(Duration(days: i))];
    final hechoHoy = reto.marcas.contains(hoy);
    final fin = reto.fin;
    return NeuCard(
      radius: 24,
      depth: 8,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              NeuIconWell(icon: Ico.path(def.icono), color: c.accent, size: 48, radius: 16, iconSize: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      def.nombre,
                      style: NeuText.sans(16, weight: FontWeight.w700, color: c.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Termina el ${_diasLargos[fin.weekday - 1]} ${fin.day} ${mesCorto(fin.month)}',
                      style: NeuText.sans(12, color: c.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final d in dias)
                Column(
                  children: [
                    Builder(
                      builder: (context) {
                        final ok = reto.marcas.contains(d);
                        final esHoy = d == hoy;
                        return NeuBox(
                          width: 36,
                          height: 36,
                          radius: 12,
                          color: ok ? c.accent : c.bg,
                          shadows: ok ? null : (esHoy ? Neu.raised(c, 3) : null),
                          insetShadows: ok || esHoy ? null : Neu.inset(c, 2, blur: 5),
                          alignment: Alignment.center,
                          child: ok ? NeuIcon(Ico.check, size: 16, stroke: 3, color: c.onAccent) : null,
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(d == hoy ? 'Hoy' : _letras[d.weekday - 1], style: NeuText.sans(11, color: c.textMuted)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            button: true,
            child: GestureDetector(
              onTap: () => onMarcar(!hechoHoy),
              child: NeuBox(
                height: 48,
                radius: 16,
                color: hechoHoy ? c.bg : c.accent,
                shadows: hechoHoy ? null : Neu.filled(c, n: 4, darkBlur: 10, lightBlur: 8),
                insetShadows: hechoHoy ? Neu.inset(c, 3) : null,
                alignment: Alignment.center,
                child: Text(
                  hechoHoy ? '¡Hecho hoy! ${reto.marcas.length} de ${def.dias}' : 'Marcar hoy como cumplido',
                  style: NeuText.sans(14, weight: FontWeight.w600, color: hechoHoy ? c.accent : c.onAccent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaReto extends StatelessWidget {
  const _FilaReto({required this.reto, required this.mio, required this.onUnirse, required this.onSalir});

  final Reto reto;
  final RetoUsuario? mio;
  final VoidCallback onUnirse;
  final VoidCallback onSalir;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final unido = mio != null;
    final color = switch (reto.id) {
      'refrescos' => c.protein,
      'agua' => c.fat,
      'finde' => const Color(0xFF946A12),
      _ => c.accent,
    };
    return NeuCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Row(
        children: [
          NeuIconWell(icon: Ico.path(reto.icono), color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reto.nombre,
                  style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                ),
                const SizedBox(height: 1),
                Text(
                  unido ? '${reto.dias} días · en curso ${mio!.marcas.length}/${reto.dias}' : reto.descripcion,
                  style: NeuText.sans(12, color: c.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            toggled: unido,
            child: GestureDetector(
              onTap: unido ? onSalir : onUnirse,
              child: NeuBox(
                height: 36,
                radius: 12,
                color: unido ? c.bg : c.accent,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shadows: unido ? null : Neu.raised(c, 3),
                insetShadows: unido ? Neu.inset(c, 2, blur: 5) : null,
                alignment: Alignment.center,
                child: Text(
                  unido ? 'Unido ✓' : 'Unirme',
                  style: NeuText.sans(13, weight: FontWeight.w600, color: unido ? c.accent : c.onAccent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Insignia extends StatelessWidget {
  const _Insignia({required this.insignia, required this.color});

  final Insignia insignia;
  final Color Function(String) color;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final i = insignia;
    final dentro = Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(color: i.ganada ? color(i.color) : null, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: NeuIcon(Ico.path(i.icono), size: 24, color: i.ganada ? const Color(0xFFFFFFFF) : const Color(0xFF9AA79E)),
    );
    return Semantics(
      label: '${i.nombre}${i.ganada ? ', conseguida' : ', pendiente'}',
      excludeSemantics: true,
      child: Column(
        children: [
          i.ganada
              ? NeuBox.raised(
                  context,
                  n: 6,
                  width: 72,
                  height: 72,
                  circle: true,
                  alignment: Alignment.center,
                  child: dentro,
                )
              : NeuBox.inset(
                  context,
                  n: 4,
                  width: 72,
                  height: 72,
                  circle: true,
                  alignment: Alignment.center,
                  child: dentro,
                ),
          const SizedBox(height: 6),
          Text(
            i.nombre,
            textAlign: TextAlign.center,
            style: NeuText.sans(12, weight: FontWeight.w600, color: i.ganada ? c.text : c.textMuted, height: 1.25),
          ),
        ],
      ),
    );
  }
}
