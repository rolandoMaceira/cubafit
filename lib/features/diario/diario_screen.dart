import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../inicio/inicio_screen.dart' show AguaCard;

/// Un alimento dentro de una comida del diario.
class ItemDiario {
  const ItemDiario({required this.nombre, required this.gramos, required this.kcal, this.id});

  /// Id del registro (para borrarlo); nulo en los datos de ejemplo.
  final String? id;
  final String nombre;
  final double gramos;
  final double kcal;
}

class SeccionDiario {
  const SeccionDiario({required this.comida, required this.items, this.imagen});

  final Comida comida;
  final List<ItemDiario> items;

  /// Foto de la comida, si se registró con la cámara.
  final String? imagen;

  double get kcal => items.fold(0, (a, i) => a + i.kcal);
}

class DiarioData {
  const DiarioData({
    required this.semana,
    required this.seleccionado,
    required this.hoy,
    required this.total,
    required this.gramos,
    required this.metaKcal,
    required this.secciones,
    required this.vasos,
    required this.metaAguaL,
  });

  /// Lunes a domingo.
  final List<DateTime> semana;
  final DateTime seleccionado;
  final DateTime hoy;
  final Nutrientes total;
  final double gramos;
  final double metaKcal;
  final List<SeccionDiario> secciones;

  /// Vasos del día seleccionado (solo se muestran si es hoy).
  final int vasos;
  final double metaAguaL;

  bool get esHoy => seleccionado == hoy;
}

const _letras = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

/// 9 · Diario.
class DiarioScreen extends StatelessWidget {
  const DiarioScreen({
    super.key,
    required this.data,
    this.onDia,
    this.onCalendario,
    this.onAgua,
    this.onAnadir,
    this.onEliminar,
  });

  final DiarioData data;
  final ValueChanged<DateTime>? onDia;
  final VoidCallback? onCalendario;
  final ValueChanged<int>? onAgua;
  final ValueChanged<Comida>? onAnadir;
  final ValueChanged<ItemDiario>? onEliminar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final d = data;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    header: true,
                    child: Text('Diario', style: NeuText.outfit(24, color: c.text)),
                  ),
                  NeuIconButton(icon: Ico.calendar, label: 'Abrir calendario', stroke: 1.9, onPressed: onCalendario),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final (i, dia) in d.semana.indexed) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _Dia(
                        letra: _letras[i],
                        numero: dia.day,
                        on: dia == d.seleccionado,
                        finDeSemana: i > 4,
                        onTap: onDia == null ? null : () => onDia!(dia),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(24, 10, 24, NeuInsets.underTabBar(context)),
            children: [
              _Total(data: d),
              if (d.esHoy) ...[
                const SizedBox(height: 18),
                AguaCard(vasos: d.vasos, metaL: d.metaAguaL, onChanged: onAgua),
              ],
              for (final s in d.secciones) ...[
                const SizedBox(height: 18),
                _Seccion(
                  seccion: s,
                  onAnadir: onAnadir == null ? null : () => onAnadir!(s.comida),
                  onEliminar: onEliminar,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Dia extends StatelessWidget {
  const _Dia({
    required this.letra,
    required this.numero,
    required this.on,
    required this.finDeSemana,
    required this.onTap,
  });

  final String letra;
  final int numero;
  final bool on;
  final bool finDeSemana;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final color = on ? c.accent : (finDeSemana ? c.textMuted : c.text);
    return Semantics(
      button: true,
      selected: on,
      label: 'Día $numero',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: NeuBox(
          height: 62,
          radius: 16,
          color: c.bg,
          shadows: on ? null : Neu.raised(c, 4),
          insetShadows: on ? Neu.inset(c, 3) : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                letra,
                style: NeuText.sans(11, weight: FontWeight.w500, color: color),
              ),
              const SizedBox(height: 3),
              Text('$numero', style: NeuText.outfit(17, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.data});

  final DiarioData data;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final t = data.total;
    final pie = NeuText.sans(12, color: c.textMuted);
    return NeuCard(
      inset: true,
      depth: 5,
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  data.esHoy ? 'Total del día' : 'Total',
                  style: NeuText.sans(13, color: c.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              ValueWithUnit(
                context.unidades.valorEnergia(t.kcal),
                '/ ${context.unidades.energia(data.metaKcal)}',
                size: 17,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: c.divider)),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    heightFactor: 1,
                    widthFactor: data.metaKcal == 0 ? 0 : (t.kcal / data.metaKcal).clamp(0, 1),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Wrap: con letra grande pasa a otra línea en vez de desbordarse.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text('P ${t.proteina.round()} g', style: pie),
              Text('C ${t.carb.round()} g', style: pie),
              Text('G ${t.grasa.round()} g', style: pie),
              Text('${context.unidades.comida(data.gramos)} de comida', style: pie),
            ],
          ),
        ],
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion({required this.seccion, required this.onAnadir, required this.onEliminar});

  final SeccionDiario seccion;
  final VoidCallback? onAnadir;
  final ValueChanged<ItemDiario>? onEliminar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final s = seccion;
    final vacia = s.items.isEmpty;
    final titulo = Text(s.comida.etiqueta, style: NeuText.outfit(17, color: c.text));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (s.imagen == null)
              titulo
            else
              Row(children: [FoodThumb(s.imagen!, size: 40, radius: 12), const SizedBox(width: 10), titulo]),
            vacia
                ? Text('Sin registrar', style: NeuText.sans(14, color: c.textMuted))
                : Text(
                    context.unidades.energia(s.kcal),
                    style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                  ),
          ],
        ),
        const SizedBox(height: 10),
        if (vacia)
          Semantics(
            button: true,
            label: 'Añadir comida a ${s.comida.etiqueta}',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAnadir,
              child: NeuBox.inset(
                context,
                n: 4,
                height: 60,
                radius: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    NeuIcon(Ico.plus, size: 18, stroke: 2.2, color: c.accent),
                    const SizedBox(width: 8),
                    Text(
                      'Añadir comida',
                      style: NeuText.sans(15, weight: FontWeight.w600, color: c.accent),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          NeuCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (final (i, item) in s.items.indexed)
                  _Fila(item: item, ultima: i == s.items.length - 1, onEliminar: onEliminar),
              ],
            ),
          ),
      ],
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.item, required this.ultima, required this.onEliminar});

  final ItemDiario item;
  final bool ultima;
  final ValueChanged<ItemDiario>? onEliminar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final fila = Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: ultima ? null : Border(bottom: BorderSide(color: c.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nombre,
                  style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                ),
                Text(context.unidades.comida(item.gramos), style: NeuText.sans(12, color: c.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(context.unidades.energia(item.kcal), style: NeuText.sans(14, color: c.text)),
        ],
      ),
    );
    if (onEliminar == null || item.id == null) return fila;
    // Deslizar a la izquierda para borrar (el diseño no lo dibuja, pero
    // hace falta poder corregir un registro).
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onEliminar!(item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 4),
        child: Text(
          'Eliminar',
          style: NeuText.sans(14, weight: FontWeight.w600, color: c.danger),
        ),
      ),
      child: fila,
    );
  }
}
