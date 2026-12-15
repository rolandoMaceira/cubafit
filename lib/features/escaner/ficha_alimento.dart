import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/diario_store.dart';
import '../../widgets/neu/neu.dart';
import 'escaneo.dart';
import 'plato_screen.dart' show r1;

/// Ficha nutricional de un alimento con su porción ajustable. Es la base de
/// Ingrediente (14) y Resultado (15).
class FichaAlimento extends StatefulWidget {
  const FichaAlimento({
    super.key,
    required this.titulo,
    required this.ingrediente,
    required this.segundoChip,
    required this.descripcion,
    required this.secundario,
    required this.principal,
    required this.onSecundario,
    required this.onPrincipal,
    this.subtitulo,
    this.calidad,
    this.backLabel = 'Volver',
    this.compacta = false,
    this.favoritoInicial = false,
    this.onFavorito,
  });

  final String titulo;
  final String? subtitulo;
  final IngredienteDetectado ingrediente;

  /// «Ingrediente 4», «92% match».
  final String segundoChip;

  /// «Detectado en tu plato», «1 unidad mediana».
  final String descripcion;
  final Calidad? calidad;
  final String secundario;
  final String principal;
  final ValueChanged<IngredienteDetectado> onSecundario;
  final ValueChanged<IngredienteDetectado> onPrincipal;
  final String backLabel;

  /// Márgenes de Resultado (24 y 14) en lugar de los de Ingrediente (28 y 18).
  final bool compacta;

  /// Si ya está guardado como favorito al abrir la ficha.
  final bool favoritoInicial;

  /// Alterna el favorito de verdad; nulo cuando el alimento no tiene un id
  /// de catálogo estable (p. ej. algo recién escaneado), y entonces no se
  /// muestra el corazón.
  final VoidCallback? onFavorito;

  @override
  State<FichaAlimento> createState() => _FichaAlimentoState();
}

class _FichaAlimentoState extends State<FichaAlimento> {
  late double _g = widget.ingrediente.gramos;
  late bool _favorito = widget.favoritoInicial;

  IngredienteDetectado get _actual => widget.ingrediente.conGramos(_g);

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final i = _actual;
    final n = i.nutrientes;
    final meta = DiarioScope.of(context).metas.kcal;
    final gap = widget.compacta ? 14.0 : 18.0;
    final energia = n.proteina * 4 + n.carb * 4 + n.grasa * 9;
    double parte(double k) => energia == 0 ? 0 : math.max(0.02, k / energia);

    final contenido = <Widget>[
      Row(
        children: [
          NeuIconButton(icon: Ico.back, label: widget.backLabel, onPressed: () => Navigator.of(context).maybePop()),
          Expanded(
            child: Column(
              children: [
                Semantics(
                  header: true,
                  child: Text(widget.titulo, style: NeuText.outfit(19, color: c.text)),
                ),
                if (widget.subtitulo != null) ...[
                  const SizedBox(height: 1),
                  Text(widget.subtitulo!, style: NeuText.sans(12, color: c.textMuted)),
                ],
              ],
            ),
          ),
          if (widget.onFavorito != null)
            NeuIconButton(
              icon: Ico.heart,
              label: _favorito ? 'Quitar de favoritos' : 'Guardar en favoritos',
              stroke: 1.9,
              color: _favorito ? c.danger : c.text,
              fill: _favorito ? c.danger : null,
              onPressed: () {
                setState(() => _favorito = !_favorito);
                widget.onFavorito!();
              },
            )
          else
            const SizedBox(width: 48),
        ],
      ),
      Row(
        children: [
          NeuBox.raised(
            context,
            n: 8,
            width: 112,
            height: 112,
            circle: true,
            alignment: Alignment.center,
            child: NeuBox(
              width: 92,
              height: 92,
              circle: true,
              clip: true,
              color: i.imagen == null ? c.bg : const Color(0xFFFFFFFF),
              insetShadows: Neu.inset(c, 4),
              child: i.imagen == null
                  ? Center(child: NeuIcon(Ico.basket, size: 34, color: c.accent))
                  : Image.asset(i.imagen!, fit: BoxFit.cover, width: 92, height: 92, semanticLabel: i.nombre),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _Chip(i.categoria, color: c.textMuted),
                    _Chip(widget.segundoChip, color: c.accent),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  i.nombre,
                  style: NeuText.outfit(26, weight: FontWeight.w700, color: c.text, height: 1.1),
                ),
                const SizedBox(height: 8),
                Text(widget.descripcion, style: NeuText.sans(13, color: c.textMuted)),
              ],
            ),
          ),
        ],
      ),
      NeuCard(
        radius: 24,
        depth: 8,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Porción', style: NeuText.sans(13, color: c.textMuted)),
                  const SizedBox(height: 2),
                  ValueWithUnit(
                    context.unidades.onzas ? context.unidades.valorComida(_g) : '${_g.round()}',
                    context.unidades.unidadComida,
                    size: 26,
                    weight: FontWeight.w700,
                    unitSize: 15,
                  ),
                ],
              ),
            ),
            NeuStepper(
              lessLabel: 'Restar 10 gramos',
              moreLabel: 'Sumar 10 gramos',
              stroke: 2.2,
              onLess: _g > 10 ? () => setState(() => _g = math.max(10, _g - 10)) : null,
              onMore: () => setState(() => _g += 10),
            ),
          ],
        ),
      ),
      NeuCard(
        inset: true,
        depth: 5,
        radius: 24,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Energía total', style: NeuText.sans(13, color: c.textMuted)),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      text: '${context.unidades.valorEnergia(n.kcal)} ',
                      style: NeuText.outfit(34, weight: FontWeight.w700, color: c.accent, height: 1.1),
                      children: [
                        TextSpan(
                          text: context.unidades.unidadEnergia,
                          style: NeuText.outfit(16, weight: FontWeight.w500, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${meta == 0 ? 0 : (n.kcal / meta * 100).round()}% de tu\nmeta diaria',
              textAlign: TextAlign.right,
              style: NeuText.sans(13, color: c.textMuted),
            ),
          ],
        ),
      ),
      Row(
        children: [
          Expanded(child: _Anillo('Carbos', '${r1(n.carb)}g', parte(n.carb * 4), c.carbs)),
          const SizedBox(width: 14),
          Expanded(child: _Anillo('Proteína', '${r1(n.proteina)}g', parte(n.proteina * 4), c.protein)),
          const SizedBox(width: 14),
          Expanded(child: _Anillo('Grasas', '${r1(n.grasa)}g', parte(n.grasa * 9), c.fat)),
        ],
      ),
      NeuCard(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        child: Column(
          children: [
            if (widget.calidad != null) _FilaCalidad(widget.calidad!),
            _Micro('Fibra', '${r1(n.fibra)} g'),
            _Micro('Azúcares', '${r1(i.azucar)} g'),
            _Micro('Sodio', '${i.sodioMg.round()} mg'),
          ],
        ),
      ),
    ];

    return Scaffold(
      body: FillScroll(
        padding: EdgeInsets.fromLTRB(
          24,
          NeuInsets.top(context) - (widget.compacta ? 4 : 0),
          24,
          NeuInsets.bottom(context, widget.compacta ? 24 : 28),
        ),
        gap: gap,
        top: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (k, w) in contenido.indexed) ...[if (k > 0) SizedBox(height: gap), w],
          ],
        ),
        bottom: BotonesPie(
          secundario: widget.secundario,
          principal: widget.principal,
          onSecundario: () => widget.onSecundario(_actual),
          onPrincipal: () => widget.onPrincipal(_actual),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.texto, {required this.color});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => NeuChip(
    label: texto,
    color: color,
    fontSize: 12,
    radius: 10,
    depth: 2,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  );
}

class _Anillo extends StatelessWidget {
  const _Anillo(this.nombre, this.valor, this.parte, this.color);

  final String nombre;
  final String valor;
  final double parte;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        children: [
          Text(nombre, style: NeuText.sans(13, color: c.textMuted)),
          const SizedBox(height: 8),
          ProgressRing(
            value: parte,
            size: 72,
            radius: 29,
            stroke: 7,
            color: color,
            child: Text(valor, style: NeuText.outfit(16, color: c.text)),
          ),
        ],
      ),
    );
  }
}

class _FilaCalidad extends StatelessWidget {
  const _FilaCalidad(this.calidad);

  final Calidad calidad;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.divider)),
      ),
      child: Row(
        children: [
          NeuBox.inset(
            context,
            n: 3,
            width: 40,
            height: 40,
            circle: true,
            alignment: Alignment.center,
            child: Text(
              calidad.puntuacion.toStringAsFixed(1),
              style: NeuText.outfit(14, weight: FontWeight.w700, color: c.accent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calidad: ${calidad.titulo}',
                  style: NeuText.sans(14, weight: FontWeight.w700, color: c.accent),
                ),
                const SizedBox(height: 1),
                Text(calidad.detalle, style: NeuText.sans(12, color: c.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Micro extends StatelessWidget {
  const _Micro(this.nombre, this.valor);

  final String nombre;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(nombre, style: NeuText.sans(14, color: c.textMuted)),
          Text(
            valor,
            style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
          ),
        ],
      ),
    );
  }
}
