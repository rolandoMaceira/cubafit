import 'package:flutter/material.dart';

import '../../data/diario_store.dart' show soloDia;
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'avisos.dart';

const _diasCap = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];

/// 21 · Notificaciones.
class NotificacionesScreen extends StatelessWidget {
  const NotificacionesScreen({
    super.key,
    required this.avisos,
    required this.leidas,
    required this.hoy,
    required this.onLeer,
    required this.onAbrir,
  });

  final List<Aviso> avisos;
  final Set<String> leidas;
  final DateTime hoy;

  /// Marca como leídos (uno o todos).
  final ValueChanged<Iterable<String>> onLeer;
  final ValueChanged<Aviso> onAbrir;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final sinLeer = avisos.where((a) => !leidas.contains(a.id)).length;
    final dia = soloDia(hoy);

    final hijos = <Widget>[];
    String? grupo;
    for (final a in avisos) {
      final g = soloDia(a.fecha) == dia ? 'Hoy' : 'Ayer';
      if (g != grupo) {
        grupo = g;
        hijos.add(
          Padding(
            padding: EdgeInsets.only(top: hijos.isEmpty ? 6 : 18, bottom: 12),
            child: Text(
              g,
              style: NeuText.sans(13, weight: FontWeight.w600, color: c.textMuted),
            ),
          ),
        );
      } else {
        hijos.add(const SizedBox(height: 12));
      }
      hijos.add(
        _Tarjeta(
          aviso: a,
          hora: _hora(a, dia),
          noLeido: !leidas.contains(a.id),
          onTap: () {
            onLeer([a.id]);
            onAbrir(a);
          },
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 12),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al inicio'),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Notificaciones', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        sinLeer == 0 ? 'Todo al día' : '$sinLeer sin leer',
                        style: NeuText.sans(12, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                NeuIconButton(
                  icon: Ico.checkDouble,
                  label: 'Marcar todo como leído',
                  stroke: 2.2,
                  color: c.accent,
                  onPressed: () => onLeer(avisos.map((a) => a.id)),
                ),
              ],
            ),
          ),
          Expanded(
            child: avisos.isEmpty
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
                    children: [
                      NeuCard(
                        inset: true,
                        depth: 5,
                        radius: 22,
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No tienes avisos por ahora. Aquí te recordaremos la cena, tu proteína y tus logros.',
                          textAlign: TextAlign.center,
                          style: NeuText.sans(14, color: c.textMuted, height: 1.45),
                        ),
                      ),
                    ],
                  )
                : ListView(padding: const EdgeInsets.fromLTRB(24, 10, 24, 24), children: hijos),
          ),
        ],
      ),
    );
  }

  static String _hora(Aviso a, DateTime hoy) {
    final f = a.fecha;
    final hm = '${f.hour.toString().padLeft(2, '0')}:${f.minute.toString().padLeft(2, '0')}';
    if (soloDia(f) == hoy) return a.soloDia ? 'Hoy' : hm;
    return a.soloDia ? _diasCap[f.weekday - 1] : '${_diasCap[f.weekday - 1]} $hm';
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.aviso, required this.hora, required this.noLeido, required this.onTap});

  final Aviso aviso;
  final String hora;
  final bool noLeido;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final (icono, color) = switch (aviso.tipo) {
      TipoAviso.cena => (Ico.path('M12 8v4l3 2M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z'), c.accent),
      TipoAviso.proteina => (Ico.chart, c.protein),
      TipoAviso.racha => (Ico.flame, c.carbs),
      TipoAviso.peso => (Ico.flag, c.fat),
      TipoAviso.resumen => (Ico.path('M3 4h18v16H3ZM3 10h18M9 4v16'), c.accent),
    };
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: NeuBox(
          radius: 20,
          padding: const EdgeInsets.all(14),
          shadows: noLeido ? Neu.raised(c, 6) : Neu.raised(c, 3, blur: 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NeuIconWell(icon: icono, color: color, size: 42, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      aviso.titulo,
                      style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                    ),
                    const SizedBox(height: 3),
                    Text(aviso.texto, style: NeuText.sans(13, color: c.textMuted, height: 1.4)),
                    const SizedBox(height: 3),
                    Text(hora, style: NeuText.sans(12, color: c.textMuted)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ColorDot(noLeido ? c.accent : const Color(0x00000000)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
