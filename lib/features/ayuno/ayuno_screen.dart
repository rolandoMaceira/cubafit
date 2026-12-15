import 'package:flutter/material.dart';

import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'ayuno_logica.dart';

const _letras = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

/// 43 · Ayuno intermitente.
class AyunoScreen extends StatelessWidget {
  const AyunoScreen({
    super.key,
    required this.estado,
    required this.onPlan,
    required this.onEmpezar,
    required this.onTerminar,
  });

  final EstadoAyuno estado;
  final ValueChanged<int> onPlan;
  final VoidCallback onEmpezar;
  final VoidCallback onTerminar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final e = estado;
    final ayunando = e.fase == FaseAyuno.ayunando;
    final color = ayunando ? c.fat : c.accent;

    final (fase, grande, chico) = switch (e.fase) {
      FaseAyuno.ayunando => (
        'AYUNANDO',
        hMin(e.activo!.duracion(e.ahora)),
        'de ${e.activo!.objetivoH} h · terminas a las ${reloj(e.activo!.inicio.add(Duration(hours: e.activo!.objetivoH)))}',
      ),
      FaseAyuno.ventana => (
        'VENTANA DE COMIDA',
        hMin(e.finVentana!.difference(e.ahora)),
        'para cerrar tu ventana · empezó a las ${reloj(e.inicioVentana!)}',
      ),
      FaseAyuno.ventanaCerrada => ('HORA DE AYUNAR', '0 h 00', 'tu ventana se cerró a las ${reloj(e.finVentana!)}'),
      FaseAyuno.sinEmpezar => ('SIN EMPEZAR', '${e.planHoras} h', 'empieza cuando termines de cenar'),
    };

    // Barra del día: la ventana de comida (la última o la prevista).
    final inicio = e.inicioVentana ?? DateTime(e.ahora.year, e.ahora.month, e.ahora.day, 21 - e.ventanaHoras, 45);
    final fin = inicio.add(Duration(hours: e.ventanaHoras));
    double hora(DateTime t) => (t.hour * 60 + t.minute) / (24 * 60);
    final semana = e.semana();
    final hechos = semana.where((h) => h >= e.planHoras).length;
    final intentos = semana.where((h) => h > 0).length;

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
                      child: Text('Ayuno intermitente', style: NeuText.outfit(19, color: c.text)),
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
                NeuSegmented<int>(
                  options: const [14, 16, 18],
                  selected: e.planHoras,
                  height: 42,
                  labelOf: (h) => '$h:${24 - h}',
                  onChanged: ayunando ? (_) {} : onPlan,
                ),
                const SizedBox(height: 16),
                Center(
                  child: NeuBox.raised(
                    context,
                    n: 12,
                    width: 250,
                    height: 250,
                    circle: true,
                    alignment: Alignment.center,
                    child: NeuBox.inset(
                      context,
                      n: 7,
                      width: 220,
                      height: 220,
                      circle: true,
                      child: ProgressRing(
                        value: e.progreso,
                        size: 220,
                        radius: 96,
                        stroke: 14,
                        color: color,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              fase,
                              style: NeuText.sans(
                                12,
                                weight: FontWeight.w700,
                                color: color,
                              ).copyWith(letterSpacing: 0.5),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              grande,
                              style: NeuText.outfit(38, weight: FontWeight.w700, color: c.text, height: 1),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: 150,
                              child: Text(
                                chico,
                                textAlign: TextAlign.center,
                                style: NeuText.sans(12, color: c.textMuted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ayunando
                    ? NeuButton.secondary(
                        label: 'Terminar ayuno',
                        height: 56,
                        textColor: c.danger,
                        onPressed: onTerminar,
                      )
                    : NeuButton(
                        label: 'Empezar ayuno ahora',
                        height: 56,
                        radius: 18,
                        fontSize: 15,
                        onPressed: onEmpezar,
                      ),
                const SizedBox(height: 16),
                NeuCard(
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Tu día',
                              style: NeuText.sans(13, weight: FontWeight.w700, color: c.text),
                            ),
                          ),
                          Text(
                            'Comes de ${reloj(inicio)} a ${reloj(fin)}',
                            style: NeuText.sans(13, color: c.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: SizedBox(
                          height: 26,
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final w = box.maxWidth;
                              final a = hora(inicio), b = hora(fin);
                              // Si la ventana cruza la medianoche, se pinta en dos trozos.
                              final trozos = b > a ? [(a, b)] : [(a, 1.0), (0.0, b)];
                              return Stack(
                                children: [
                                  Positioned.fill(child: ColoredBox(color: c.divider)),
                                  for (final (x, y) in trozos)
                                    Positioned(
                                      left: w * x,
                                      width: w * (y - x),
                                      top: 0,
                                      bottom: 0,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: c.accent,
                                          borderRadius: BorderRadius.circular(13),
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    left: w * hora(e.ahora) - 1.5,
                                    width: 3,
                                    top: 3,
                                    bottom: 3,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(color: c.text, borderRadius: BorderRadius.circular(2)),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final t in ['0 h', '6', '12', '18', '24'])
                            Text(t, style: NeuText.sans(11, color: c.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          _Leyenda(color: c.accent, texto: 'Ventana de comida'),
                          _Leyenda(color: c.divider, texto: 'Ayuno'),
                          _Leyenda(color: c.text, texto: 'Ahora', linea: true),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                NeuCard(
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Esta semana',
                              style: NeuText.sans(13, weight: FontWeight.w700, color: c.text),
                            ),
                          ),
                          Text(
                            intentos == 0 ? 'Aún sin ayunos' : '$hechos de $intentos ayunos completos',
                            style: NeuText.sans(13, color: c.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final (i, h) in semana.indexed) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                children: [
                                  NeuBox.inset(
                                    context,
                                    n: 2,
                                    blur: 5,
                                    height: 70,
                                    radius: 10,
                                    clip: true,
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        height: 70 * (h.clamp(0, 18) / 18),
                                        decoration: BoxDecoration(
                                          color: h >= e.planHoras ? c.accent : (h > 0 ? c.carbs : null),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(_letras[i], style: NeuText.sans(11, color: c.textMuted)),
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
                Text(
                  'Durante el ayuno puedes tomar agua, café o té sin azúcar. No se recomienda en embarazo, diabetes '
                  'o si has tenido un trastorno de la conducta alimentaria: consulta antes con un profesional.',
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

class _Leyenda extends StatelessWidget {
  const _Leyenda({required this.color, required this.texto, this.linea = false});

  final Color color;
  final String texto;
  final bool linea;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: linea ? 3 : 10,
        height: 10,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(linea ? 0 : 3)),
      ),
      const SizedBox(width: 6),
      Text(texto, style: NeuText.sans(12, color: context.neu.textMuted)),
    ],
  );
}
