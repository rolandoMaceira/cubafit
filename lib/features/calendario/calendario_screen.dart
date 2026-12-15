import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../core/unidades.dart';
import '../../data/diario_store.dart';
import '../../data/estadisticas.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';

enum _Estado { futuro, hoy, antes, sinRegistro, porEncima, enMeta }

const _diasSemana = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];

/// 19 · Calendario. Devuelve el día elegido con «Ver día».
class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key, this.seleccionInicial});

  final DateTime? seleccionInicial;

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  late DateTime _sel = soloDia(widget.seleccionInicial ?? DiarioScope.read(context).dia);
  late DateTime _mes = DateTime(_sel.year, _sel.month);

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = context.unidades;
    final store = DiarioScope.of(context);
    final hoy = store.dia;
    final e = Estadisticas(store.historial, hoy: hoy, metas: store.metas);
    final primero = store.historial.isEmpty ? hoy : soloDia(store.historial.first.fecha);

    _Estado estado(DateTime d) {
      if (d.isAfter(hoy)) return _Estado.futuro;
      if (d == hoy) return _Estado.hoy;
      if (!e.registro(d)) return d.isBefore(primero) ? _Estado.antes : _Estado.sinRegistro;
      return e.delDia(d).kcal > store.metas.kcal ? _Estado.porEncima : _Estado.enMeta;
    }

    final diasMes = DateTime(_mes.year, _mes.month + 1, 0).day;
    final dias = [for (var d = 1; d <= diasMes; d++) DateTime(_mes.year, _mes.month, d)];
    final hueco = dias.first.weekday - 1;
    final enMeta = dias.where((d) => estado(d) == _Estado.enMeta).length;
    final conDatos = dias.where((d) => {_Estado.enMeta, _Estado.porEncima}.contains(estado(d))).toList();
    final media = conDatos.isEmpty ? null : conDatos.fold(0.0, (s, d) => s + e.delDia(d).kcal) / conDatos.length;

    final minimo = DateTime(hoy.year, hoy.month - 12);
    final maximo = DateTime(hoy.year, hoy.month + 1);
    final puedeAtras = _mes.isAfter(minimo);
    final puedeAdelante = _mes.isBefore(maximo);

    void ir(int delta) => setState(() {
      _mes = DateTime(_mes.year, _mes.month + delta);
      _sel = _mes.year == hoy.year && _mes.month == hoy.month ? hoy : _mes;
    });

    final est = estado(_sel);
    final kcalSel = e.delDia(_sel).kcal;
    final (texto, color) = switch (est) {
      _Estado.enMeta => ('Dentro de tu meta', c.accent),
      _Estado.porEncima => ('Por encima de tu meta', c.danger),
      _Estado.sinRegistro || _Estado.antes => ('No registraste comidas', c.textMuted),
      _Estado.hoy => ('Día en curso', c.accent),
      _Estado.futuro => ('Todavía no ha llegado', c.textMuted),
    };
    final tituloSel =
        '${est == _Estado.hoy ? 'Hoy, ' : ''}${_diasSemana[_sel.weekday - 1]} ${_sel.day} ${mesCorto(_sel.month)}';

    Widget celda(DateTime d) {
      final x = estado(d);
      final on = d == _sel;
      final punto = switch (x) {
        _Estado.enMeta => c.accent,
        _Estado.porEncima => c.protein,
        _Estado.hoy => c.today,
        _Estado.sinRegistro => const Color(0xFF9AA79E),
        _ => const Color(0x00000000),
      };
      return Semantics(
        button: true,
        selected: on,
        label: '${d.day} de ${nombreMes(d.month)}',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => setState(() => _sel = d),
          child: NeuBox(
            height: 44,
            radius: 13,
            color: c.bg,
            shadows: on || x == _Estado.futuro ? null : Neu.raised(c, 3),
            insetShadows: on ? Neu.inset(c, 3) : null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${d.day}',
                  style: NeuText.sans(
                    14,
                    weight: on || x == _Estado.hoy ? FontWeight.w700 : FontWeight.w500,
                    color: on ? c.accent : (x == _Estado.futuro ? const Color(0xFF6B786F) : c.text),
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: punto, shape: BoxShape.circle),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final celdas = <Widget>[for (var i = 0; i < hueco; i++) const SizedBox(height: 44), for (final d in dias) celda(d)];
    while (celdas.length % 7 != 0) {
      celdas.add(const SizedBox(height: 44));
    }

    Widget flecha(String icono, String label, bool activo, VoidCallback onTap) => Opacity(
      opacity: activo ? 1 : 0.4,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: activo ? onTap : null,
          child: NeuBox.raised(
            context,
            n: 3,
            width: 44,
            height: 44,
            radius: 14,
            alignment: Alignment.center,
            child: NeuIcon(icono, size: 18, stroke: 2.2, color: c.text),
          ),
        ),
      ),
    );

    Widget leyenda(Color color, String t) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorDot(color, size: 8),
        const SizedBox(width: 6),
        Text(t, style: NeuText.sans(12, color: c.textMuted)),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 12),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al diario'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Calendario', style: NeuText.outfit(19, color: c.text)),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
              children: [
                NeuCard(
                  radius: 26,
                  depth: 8,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          flecha(Ico.back, 'Mes anterior', puedeAtras, () => ir(-1)),
                          Expanded(
                            child: Text(
                              '${nombreMes(_mes.month)[0].toUpperCase()}${nombreMes(_mes.month).substring(1)} ${_mes.year}',
                              textAlign: TextAlign.center,
                              style: NeuText.outfit(18, color: c.text),
                            ),
                          ),
                          flecha(Ico.chevron, 'Mes siguiente', puedeAdelante, () => ir(1)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (final l in ['L', 'M', 'X', 'J', 'V', 'S', 'D'])
                            Expanded(
                              child: Text(
                                l,
                                textAlign: TextAlign.center,
                                style: NeuText.sans(12, weight: FontWeight.w600, color: c.textMuted),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (var fila = 0; fila < celdas.length ~/ 7; fila++) ...[
                        if (fila > 0) const SizedBox(height: 4),
                        Row(
                          children: [
                            for (var col = 0; col < 7; col++) ...[
                              if (col > 0) const SizedBox(width: 4),
                              Expanded(child: celdas[fila * 7 + col]),
                            ],
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 14,
                        runSpacing: 8,
                        children: [
                          leyenda(c.accent, 'En meta'),
                          leyenda(c.protein, 'Por encima'),
                          leyenda(const Color(0xFF9AA79E), 'Sin registro'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                NeuCard(
                  inset: true,
                  depth: 5,
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tituloSel, style: NeuText.sans(13, color: c.textMuted)),
                            const SizedBox(height: 3),
                            Text(
                              kcalSel > 0 ? u.energia(kcalSel) : '—',
                              style: NeuText.outfit(24, weight: FontWeight.w700, color: c.text),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              texto,
                              style: NeuText.sans(13, weight: FontWeight.w600, color: color),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Semantics(
                        button: true,
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(_sel),
                          child: NeuBox.raised(
                            context,
                            n: 4,
                            height: 48,
                            radius: 16,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            alignment: Alignment.center,
                            child: Text(
                              'Ver día',
                              style: NeuText.sans(14, weight: FontWeight.w600, color: c.accent),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _Dato(enMeta == 1 ? '1 día' : '$enMeta días', 'En meta este mes')),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _Dato(media == null ? '—' : u.valorEnergia(media), '${u.unidadEnergia} de media al día'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.valor, this.texto);

  final String valor;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: NeuText.outfit(22, weight: FontWeight.w700, color: c.text),
          ),
          const SizedBox(height: 4),
          Text(texto, style: NeuText.sans(12, color: c.textMuted)),
        ],
      ),
    );
  }
}
