import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'entrenador_logica.dart';
import 'figura_ejercicio.dart';
import 'guia_ejercicio.dart';

/// Cómo se hace un ejercicio: figura animada, pasos, errores comunes y un
/// enlace para ver un vídeo real.
class EjercicioScreen extends StatefulWidget {
  const EjercicioScreen({super.key, required this.ejercicio, this.abrirEnlace = _abrirEnlace});

  final EjercicioPlan ejercicio;

  /// Abre un enlace fuera de la app; se cambia en los tests.
  final Future<bool> Function(Uri) abrirEnlace;

  @override
  State<EjercicioScreen> createState() => _EjercicioScreenState();
}

Future<bool> _abrirEnlace(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

class _EjercicioScreenState extends State<EjercicioScreen> {
  late final GuiaEjercicio _guia = guiaPara(widget.ejercicio.nombre, widget.ejercicio.grupo);
  bool _ida = true;
  bool _pausa = false;

  Future<void> _verVideo() async {
    final q = Uri.encodeQueryComponent('${widget.ejercicio.nombre} técnica correcta');
    final ok = await widget.abrirEnlace(Uri.parse('https://www.youtube.com/results?search_query=$q'));
    if (!ok && mounted) avisar(context, 'No pudimos abrir el enlace. Búscalo en YouTube como «${widget.ejercicio.nombre}».');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final e = widget.ejercicio;
    final g = _guia;
    final reducir = MediaQuery.disableAnimationsOf(context);
    final quieta = _pausa || reducir;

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
                        child: Text(
                          e.nombre,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: NeuText.outfit(18, color: c.text),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(e.grupo.etiqueta, style: NeuText.sans(12, color: c.textMuted)),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(24, 8, 24, NeuInsets.bottom(context, 24)),
              children: [
                Semantics(
                  label: 'Animación de ${g.movimiento}. ${g.faseIda}. ${g.faseVuelta}.',
                  child: NeuCard(
                    inset: true,
                    depth: 5,
                    radius: 26,
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                    onTap: reducir ? null : () => setState(() => _pausa = !_pausa),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 280,
                          child: FiguraEjercicio(
                            escena: g.escena,
                            quieta: quieta,
                            cuerpo: c.text,
                            acento: c.accent,
                            alCambiarFase: (ida) {
                              // Se avisa durante la animación; el texto se actualiza después del frame.
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted && _ida != ida) setState(() => _ida = ida);
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 6),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Text(
                            g.estatico ? g.faseIda : (_ida ? g.faseIda : g.faseVuelta),
                            key: ValueKey(_ida),
                            textAlign: TextAlign.center,
                            style: NeuText.sans(14, weight: FontWeight.w700, color: c.accent),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reducir ? g.movimiento : (_pausa ? 'Toca para reanudar' : 'Toca para pausar · ${g.movimiento}'),
                          style: NeuText.sans(11, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                NeuCard(
                  radius: 20,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      NeuIconWell(icon: Ico.timer, color: c.accent, size: 40, radius: 13),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${e.series} series × ${e.reps} reps',
                              style: NeuText.sans(14, weight: FontWeight.w700, color: c.text),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Descanso ${e.descanso} · baja en ~2 s, sube en ~1 s',
                              style: NeuText.sans(12, color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (e.nota != null) ...[
                  const SizedBox(height: 14),
                  NeuCard(
                    inset: true,
                    radius: 18,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NeuIcon(Ico.flash, size: 18, color: c.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Tu entrenador: ${e.nota!}',
                            style: NeuText.sans(13, color: c.textSoft, height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Text('Cómo se hace', style: NeuText.outfit(17, color: c.text)),
                const SizedBox(height: 12),
                NeuCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, p) in g.pasos.indexed) ...[
                        if (i > 0) const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 22,
                              child: Text('${i + 1}', style: NeuText.outfit(15, weight: FontWeight.w700, color: c.accent)),
                            ),
                            Expanded(child: Text(p, style: NeuText.sans(13, color: c.textSoft, height: 1.5))),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text('Errores comunes', style: NeuText.outfit(17, color: c.text)),
                const SizedBox(height: 12),
                NeuCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, t) in g.errores.indexed) ...[
                        if (i > 0) const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 5, right: 10),
                              child: ColorDot(c.fat, size: 7),
                            ),
                            Expanded(child: Text(t, style: NeuText.sans(13, color: c.textSoft, height: 1.45))),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('Trabaja: ${g.musculos}', style: NeuText.sans(13, color: c.textMuted, height: 1.45)),
                const SizedBox(height: 18),
                NeuButton.secondary(label: 'Ver un vídeo del ejercicio', icon: Ico.eye, onPressed: _verVideo),
                const SizedBox(height: 12),
                Text(
                  'Si algo te duele (no confundir con el esfuerzo del músculo), para y baja el peso. Ante la duda, consulta a un entrenador o médico.',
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
