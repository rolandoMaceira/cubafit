import 'package:flutter/material.dart';

import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'ejercicio_screen.dart';
import 'entrenador_logica.dart';

const _iconoPesa = 'M6.5 6.5v11M17.5 6.5v11M3.5 9v6M20.5 9v6M6.5 12h11';

/// Tu entrenador personal: la rutina de la semana y cuánto llevas.
class EntrenadorScreen extends StatelessWidget {
  const EntrenadorScreen({
    super.key,
    required this.rutina,
    required this.hechas,
    required this.onConfigurar,
    required this.onAbrirSesion,
    required this.proteinaDia,
    this.generando = false,
    this.onPersonalizar,
  });

  /// La rutina de la semana: la de la IA si ya existe, si no la estándar.
  final Rutina rutina;

  /// Mientras la IA arma la rutina.
  final bool generando;

  /// Pide a la IA una rutina personalizada; nulo si no hay cómo.
  final VoidCallback? onPersonalizar;

  /// Índices de las sesiones ya hechas esta semana.
  final Set<int> hechas;
  final VoidCallback onConfigurar;
  final ValueChanged<SesionPlan> onAbrirSesion;

  /// Meta diaria de proteína, para el consejo de nutrición.
  final double proteinaDia;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final config = rutina.config;
    final total = rutina.sesiones.length;
    final hechasN = hechas.where((i) => i < total).length;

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
                        child: Text('Tu entrenador', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text(rutina.nombreSplit, style: NeuText.sans(12, color: c.textMuted)),
                    ],
                  ),
                ),
                NeuIconButton(icon: Ico.edit, label: 'Cambiar mi plan', onPressed: onConfigurar),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(24, 8, 24, NeuInsets.bottom(context, 28)),
              children: [
                _Semana(config: config, hechas: hechasN, total: total),
                const SizedBox(height: 14),
                _BannerIA(esIA: rutina.esIA, generando: generando, onPersonalizar: onPersonalizar),
                const SizedBox(height: 22),
                Text('Tu semana', style: NeuText.outfit(17, color: c.text)),
                for (final s in rutina.sesiones) ...[
                  const SizedBox(height: 14),
                  _TarjetaSesion(sesion: s, hecha: hechas.contains(s.indice), onTap: () => onAbrirSesion(s)),
                ],
                const SizedBox(height: 22),
                Text('Para sacarle partido', style: NeuText.outfit(17, color: c.text)),
                const SizedBox(height: 12),
                NeuCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, t) in [
                        ...rutina.consejos,
                        if (proteinaDia > 0)
                          'Tu meta de proteína son ${proteinaDia.round()} g al día: repártela entre las comidas, sobre todo después de entrenar.',
                      ].indexed) ...[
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
                const SizedBox(height: 12),
                Text(
                  'Rutina orientativa. Si tienes una lesión o condición médica, consulta antes con un profesional.',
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

class _BannerIA extends StatelessWidget {
  const _BannerIA({required this.esIA, required this.generando, required this.onPersonalizar});

  final bool esIA;
  final bool generando;
  final VoidCallback? onPersonalizar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    if (!esIA && !generando && onPersonalizar == null) return const SizedBox.shrink();
    final String titulo, texto;
    if (generando) {
      titulo = 'Tu entrenador está pensando…';
      texto = 'Está armando una rutina a tu medida. Mientras, tienes la estándar.';
    } else if (esIA) {
      titulo = 'Rutina personalizada con IA';
      texto = 'Hecha para tus días, meta, nivel y lo que le contaste.';
    } else {
      titulo = 'Personalízala con IA';
      texto = 'Tu entrenador adapta los ejercicios a ti y a tus lesiones o equipo.';
    }
    return NeuCard(
      inset: true,
      depth: 4,
      radius: 18,
      padding: const EdgeInsets.all(14),
      onTap: generando || esIA ? null : onPersonalizar,
      child: Row(
        children: [
          if (generando)
            SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: c.accent))
          else
            NeuIcon(Ico.flash, size: 22, color: c.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: NeuText.sans(14, weight: FontWeight.w700, color: c.text)),
                const SizedBox(height: 2),
                Text(texto, style: NeuText.sans(12, color: c.textMuted, height: 1.4)),
              ],
            ),
          ),
          if (!generando && !esIA) NeuIcon(Ico.chevron, size: 16, color: c.textMuted, stroke: 2.2),
        ],
      ),
    );
  }
}

class _Semana extends StatelessWidget {
  const _Semana({required this.config, required this.hechas, required this.total});

  final ConfigEntreno config;
  final int hechas;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final completa = hechas >= total && total > 0;
    return NeuCard(
      radius: 26,
      depth: 8,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          NeuBox.inset(
            context,
            n: 5,
            width: 86,
            height: 86,
            circle: true,
            alignment: Alignment.center,
            child: ProgressRing(
              value: total == 0 ? 0 : hechas / total,
              size: 86,
              radius: 35,
              stroke: 7,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$hechas/$total', style: NeuText.outfit(22, weight: FontWeight.w700, color: c.text, height: 1)),
                  Text('esta semana', style: NeuText.sans(10, color: c.textMuted)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  completa ? '¡Semana completa!' : config.meta.etiqueta,
                  style: NeuText.outfit(19, weight: FontWeight.w700, color: c.text),
                ),
                const SizedBox(height: 4),
                Text(
                  completa
                      ? 'Hiciste todas tus sesiones. Descansa y repite la semana que viene.'
                      : '${config.dias} días · ${config.nivel.etiqueta.toLowerCase()} · ${config.minutos} min'
                            '${config.enfoque == EnfoqueEntreno.equilibrado ? '' : '\nEnfoque: ${config.enfoque.etiqueta.toLowerCase()}'}',
                  style: NeuText.sans(13, color: c.textMuted, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaSesion extends StatelessWidget {
  const _TarjetaSesion({required this.sesion, required this.hecha, required this.onTap});

  final SesionPlan sesion;
  final bool hecha;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final grupos = sesion.grupos.map((g) => g.etiqueta).join(', ');
    return NeuCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          NeuIconWell(
            icon: hecha ? Ico.check : Ico.path(_iconoPesa),
            color: hecha ? c.accent : c.textMuted,
            size: 46,
            radius: 15,
            raised: hecha,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${nombreDiaSemana(sesion.diaSemana).toUpperCase()} · ~${sesion.minutosAprox} MIN',
                  style: NeuText.sans(11, weight: FontWeight.w700, color: c.accent).copyWith(letterSpacing: 0.8),
                ),
                const SizedBox(height: 3),
                Text(sesion.titulo, style: NeuText.outfit(17, color: c.text)),
                const SizedBox(height: 3),
                Text(
                  '${sesion.ejercicios.length} ejercicios · $grupos',
                  style: NeuText.sans(12, color: c.textMuted, height: 1.4),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          NeuIcon(Ico.chevron, size: 18, color: c.textMuted),
        ],
      ),
    );
  }
}

/// El detalle de una sesión: ejercicios con series, repeticiones y descanso.
class SesionScreen extends StatefulWidget {
  const SesionScreen({super.key, required this.sesion, required this.hecha, required this.onTerminar});

  final SesionPlan sesion;
  final bool hecha;

  /// Marca o desmarca la sesión como hecha esta semana.
  final VoidCallback onTerminar;

  @override
  State<SesionScreen> createState() => _SesionScreenState();
}

class _SesionScreenState extends State<SesionScreen> {
  final _listos = <int>{};

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final s = widget.sesion;
    final todos = _listos.length == s.ejercicios.length;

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
                        child: Text(s.titulo, style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${nombreDiaSemana(s.diaSemana)} · ~${s.minutosAprox} min',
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
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              children: [
                NeuCard(
                  inset: true,
                  radius: 18,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      NeuIcon(Ico.flame, size: 18, color: c.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Calentamiento: 5–8 min de cardio suave y 1–2 series ligeras del primer ejercicio.',
                          style: NeuText.sans(12, color: c.textSoft, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final (i, e) in s.ejercicios.indexed) ...[
                  const SizedBox(height: 14),
                  _FilaEjercicio(
                    numero: i + 1,
                    ejercicio: e,
                    listo: _listos.contains(i),
                    onToggle: () => setState(() => _listos.contains(i) ? _listos.remove(i) : _listos.add(i)),
                    onAbrir: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => EjercicioScreen(ejercicio: e)),
                    ),
                  ),
                ],
                if (s.cardio != null) ...[
                  const SizedBox(height: 14),
                  NeuCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        NeuIconWell(icon: Ico.timer, color: c.protein, size: 44, radius: 14),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Cardio final', style: NeuText.sans(14, weight: FontWeight.w700, color: c.text)),
                              const SizedBox(height: 2),
                              Text(s.cardio!, style: NeuText.sans(13, color: c.textMuted, height: 1.4)),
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
            child: NeuButton(
              label: widget.hecha ? 'Marcar como pendiente' : (todos ? '¡Terminé el entrenamiento!' : 'Terminar entrenamiento'),
              onPressed: () {
                widget.onTerminar();
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaEjercicio extends StatelessWidget {
  const _FilaEjercicio({
    required this.numero,
    required this.ejercicio,
    required this.listo,
    required this.onToggle,
    required this.onAbrir,
  });

  final int numero;
  final EjercicioPlan ejercicio;
  final bool listo;
  final VoidCallback onToggle;

  /// Abre la guía de cómo se hace el ejercicio.
  final VoidCallback onAbrir;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final e = ejercicio;
    return NeuCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      onTap: onAbrir,
      child: Row(
        children: [
          NeuCheckbox(value: listo, onChanged: (_) => onToggle()),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.grupo.etiqueta.toUpperCase(),
                  style: NeuText.sans(10, weight: FontWeight.w700, color: c.textMuted).copyWith(letterSpacing: 0.8),
                ),
                const SizedBox(height: 2),
                Text(
                  '$numero. ${e.nombre}',
                  style: NeuText.sans(15, weight: FontWeight.w600, color: listo ? c.textMuted : c.text).copyWith(
                    decoration: listo ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${e.series} series × ${e.reps} reps · descanso ${e.descanso}',
                  style: NeuText.sans(13, color: c.accent, weight: FontWeight.w600),
                ),
                if (e.nota != null) ...[
                  const SizedBox(height: 4),
                  Text(e.nota!, style: NeuText.sans(12, color: c.textMuted, height: 1.4)),
                ],
                const SizedBox(height: 6),
                Text('Ver cómo se hace ›', style: NeuText.sans(12, weight: FontWeight.w600, color: c.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cuestionario para armar la rutina: días, meta, nivel, enfoque y duración.
class ConfigurarEntrenoScreen extends StatefulWidget {
  const ConfigurarEntrenoScreen({super.key, this.inicial, required this.onCrear});

  final ConfigEntreno? inicial;
  final ValueChanged<ConfigEntreno> onCrear;

  @override
  State<ConfigurarEntrenoScreen> createState() => _ConfigurarEntrenoScreenState();
}

class _ConfigurarEntrenoScreenState extends State<ConfigurarEntrenoScreen> {
  late ConfigEntreno _cfg = widget.inicial ?? const ConfigEntreno();
  late final _notas = TextEditingController(text: _cfg.notas);

  @override
  void dispose() {
    _notas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return PasoScaffold(
      gap: 22,
      header: [
        const Row(children: [NeuBackButton()]),
        TituloPaso(
          widget.inicial == null ? 'Arma tu rutina' : 'Cambia tu plan',
          'Cuéntame cómo entrenas y te preparo la semana.',
        ),
      ],
      bottom: NeuBottomBar(
        child: NeuButton(
          label: widget.inicial == null ? 'Crear mi rutina' : 'Guardar cambios',
          onPressed: () {
            widget.onCrear(_cfg);
            Navigator.of(context).pop();
          },
        ),
      ),
      children: [
        Campo(
          label: '¿Cuántos días vas al gimnasio?',
          child: NeuSegmented<int>(
            options: const [2, 3, 4, 5, 6],
            selected: _cfg.dias,
            labelOf: (d) => '$d',
            onChanged: (d) => setState(() => _cfg = _cfg.copyWith(dias: d)),
          ),
        ),
        Campo(
          label: '¿Cuál es tu meta?',
          child: Column(
            children: [
              for (final (i, m) in MetaEntreno.values.indexed) ...[
                if (i > 0) const SizedBox(height: 12),
                _Opcion(
                  titulo: m.etiqueta,
                  pista: m.pista,
                  on: m == _cfg.meta,
                  onTap: () => setState(() => _cfg = _cfg.copyWith(meta: m)),
                ),
              ],
            ],
          ),
        ),
        Campo(
          label: 'Tu experiencia',
          child: NeuSegmented<NivelEntreno>(
            options: NivelEntreno.values,
            selected: _cfg.nivel,
            labelOf: (n) => n.etiqueta,
            hintOf: (n) => n.pista,
            height: 54,
            fontSize: 13,
            onChanged: (n) => setState(() => _cfg = _cfg.copyWith(nivel: n)),
          ),
        ),
        Campo(
          label: '¿Qué quieres priorizar?',
          child: Wrap(
            spacing: 10,
            runSpacing: 12,
            children: [
              for (final e in EnfoqueEntreno.values)
                NeuChip(
                  label: e.etiqueta,
                  selected: e == _cfg.enfoque,
                  onTap: () => setState(() => _cfg = _cfg.copyWith(enfoque: e)),
                ),
            ],
          ),
        ),
        Campo(
          label: 'Tiempo por sesión',
          child: NeuSegmented<int>(
            options: const [45, 60, 75],
            selected: _cfg.minutos,
            labelOf: (m) => '$m min',
            onChanged: (m) => setState(() => _cfg = _cfg.copyWith(minutos: m)),
          ),
        ),
        Campo(
          label: 'Cuéntale a tu entrenador (opcional)',
          child: NeuTextField(
            controller: _notas,
            hint: 'Lesiones, equipo que tienes, ejercicios que odias…',
            maxLines: 3,
            height: 96,
            fontSize: 14,
            keyboardType: TextInputType.multiline,
            onChanged: (t) => _cfg = _cfg.copyWith(notas: t.trim()),
          ),
        ),
        Text(
          'Si lo rellenas, la IA lo tiene en cuenta al armar tu rutina.',
          style: NeuText.sans(12, color: c.textMuted),
        ),
      ],
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({required this.titulo, required this.pista, required this.on, required this.onTap});

  final String titulo;
  final String pista;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: NeuBox(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          color: c.bg,
          shadows: on ? null : Neu.raised(c, 5),
          insetShadows: on ? Neu.inset(c, 4) : null,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: NeuText.sans(15, weight: FontWeight.w600, color: on ? c.accent : c.text),
                    ),
                    const SizedBox(height: 2),
                    Text(pista, style: NeuText.sans(12, color: c.textMuted)),
                  ],
                ),
              ),
              if (on) NeuIcon(Ico.check, size: 18, color: c.accent),
            ],
          ),
        ),
      ),
    );
  }
}
