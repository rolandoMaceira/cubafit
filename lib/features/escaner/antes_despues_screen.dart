import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/unidades.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'anadir_al_diario.dart';
import 'escaneo.dart';
import 'plato_screen.dart' show r1;

/// 34 · Antes y después: descuenta lo que sobró del plato servido.
class AntesDespuesScreen extends StatefulWidget {
  const AntesDespuesScreen({super.key, required this.servido, required this.comida, this.foto, this.horaServido});

  /// Los ingredientes tal como se sirvieron, a su gramaje completo.
  final List<IngredienteDetectado> servido;
  final Comida comida;
  final ImageProvider? foto;
  final DateTime? horaServido;

  @override
  State<AntesDespuesScreen> createState() => _AntesDespuesScreenState();
}

class _AntesDespuesScreenState extends State<AntesDespuesScreen> {
  late List<int> _pct = List.filled(widget.servido.length, 100);

  Uint8List? _despues;
  DateTime? _horaDespues;

  Future<void> _fotografiar() async {
    try {
      final foto = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 85);
      final bytes = await foto?.readAsBytes();
      if (bytes == null || !mounted) return;
      setState(() {
        _despues = bytes;
        _horaDespues = DateTime.now();
      });
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo abrir la cámara.');
    }
  }

  void _mover(int i, int delta) =>
      setState(() => _pct = [..._pct]..[i] = (_pct[i] + delta).clamp(0, 100));

  void _guardar() {
    final comidos = [
      for (final (i, it) in widget.servido.indexed)
        if (_pct[i] > 0) it.conGramos(it.gramos * _pct[i] / 100),
    ];
    anadirAlDiario(
      context,
      comidos,
      comida: widget.comida,
      nombre: comidos.length == 1 ? null : 'Lo que comiste',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = context.unidades;
    final servidoKcal = widget.servido.fold(0.0, (a, it) => a + it.nutrientes.kcal);
    final comidoKcal = widget.servido.indexed.fold(0.0, (a, e) => a + e.$2.nutrientes.kcal * _pct[e.$1] / 100);
    final sobroG = widget.servido.indexed.fold(0.0, (a, e) => a + e.$2.gramos * (100 - _pct[e.$1]) / 100);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al plato'),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Antes y después', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text('Descontamos lo que sobró', style: NeuText.sans(12, color: c.textMuted)),
                    ],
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _Foto(titulo: 'Antes', hora: widget.horaServido, foto: widget.foto)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _despues == null
                          ? _FotoPendiente(onTap: _fotografiar)
                          : _Foto(titulo: 'Después', hora: _horaDespues, foto: MemoryImage(_despues!)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                NeuCard(
                  radius: 24,
                  depth: 8,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(child: _Stat(titulo: 'Servido', valor: u.valorEnergia(servidoKcal), unidad: u.unidadEnergia)),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(left: BorderSide(color: c.divider), right: BorderSide(color: c.divider)),
                          ),
                          child: _Stat(
                            titulo: 'Comido',
                            valor: u.valorEnergia(comidoKcal),
                            unidad: u.unidadEnergia,
                            color: c.accent,
                            grande: true,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _Stat(
                          titulo: 'Sobró',
                          valor: '−${u.valorEnergia(servidoKcal - comidoKcal)}',
                          unidad: '${u.unidadEnergia} · ${u.comida(sobroG)}',
                          color: c.danger,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text('¿Cuánto comiste?', style: NeuText.outfit(17, color: c.text)),
                    ),
                    Text('Ajusta si hace falta', style: NeuText.sans(12, color: c.textMuted)),
                  ],
                ),
                for (final (i, it) in widget.servido.indexed) ...[
                  const SizedBox(height: 16),
                  NeuBox.raised(
                    context,
                    n: 5,
                    radius: 18,
                    padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(it.nombre, style: NeuText.sans(14, weight: FontWeight.w600, color: c.text)),
                                  const SizedBox(height: 1),
                                  Text(
                                    '${r1(it.gramos * _pct[i] / 100)} de ${r1(it.gramos)} g · '
                                    '${(it.nutrientes.kcal * _pct[i] / 100).round()} kcal',
                                    style: NeuText.sans(12, color: c.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            NeuBox.inset(
                              context,
                              n: 2,
                              radius: 14,
                              padding: const EdgeInsets.all(3),
                              child: Row(
                                children: [
                                  _BotonPct(
                                    key: ValueKey('menos_$i'),
                                    icono: Ico.minus,
                                    color: c.text,
                                    label: 'Comí menos ${it.nombre}',
                                    onTap: _pct[i] <= 0 ? null : () => _mover(i, -10),
                                  ),
                                  SizedBox(
                                    width: 44,
                                    child: Text(
                                      '${_pct[i]}%',
                                      textAlign: TextAlign.center,
                                      style: NeuText.sans(13, weight: FontWeight.w700, color: c.text),
                                    ),
                                  ),
                                  _BotonPct(
                                    key: ValueKey('mas_$i'),
                                    icono: Ico.plus,
                                    color: c.accent,
                                    label: 'Comí más ${it.nombre}',
                                    onTap: _pct[i] >= 100 ? null : () => _mover(i, 10),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        NeuProgressBar(value: _pct[i] / 100, color: c.accent, height: 6),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: NeuButton(
              label: 'Guardar lo que comí · ${u.energia(comidoKcal)}',
              height: 56,
              radius: 18,
              fontSize: 15,
              onPressed: _guardar,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.titulo, required this.valor, required this.unidad, this.color, this.grande = false});

  final String titulo;
  final String valor;
  final String unidad;
  final Color? color;
  final bool grande;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Column(
      children: [
        Text(titulo, style: NeuText.sans(12, color: c.textMuted)),
        const SizedBox(height: 2),
        Text(valor, style: NeuText.outfit(grande ? 22 : 19, weight: grande ? FontWeight.w700 : FontWeight.w600, color: color ?? c.text)),
        Text(unidad, textAlign: TextAlign.center, style: NeuText.sans(11, color: c.textMuted)),
      ],
    );
  }
}

class _Foto extends StatelessWidget {
  const _Foto({required this.titulo, required this.hora, required this.foto});

  final String titulo;
  final DateTime? hora;
  final ImageProvider? foto;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeuBox.inset(
          context,
          n: 4,
          radius: 22,
          padding: const EdgeInsets.all(6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: SizedBox(
              height: 150,
              child: foto == null
                  ? const ColoredBox(color: Color(0xFF26302A))
                  : Image(image: foto!, fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(titulo, style: NeuText.sans(12, weight: FontWeight.w700, color: c.text)),
            Text(hora == null ? '' : _hora(hora!), style: NeuText.sans(12, color: c.textMuted)),
          ],
        ),
      ],
    );
  }

  static String _hora(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

class _FotoPendiente extends StatelessWidget {
  const _FotoPendiente({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeuBox.inset(
          context,
          n: 4,
          radius: 22,
          padding: const EdgeInsets.all(6),
          child: Semantics(
            button: true,
            label: 'Fotografiar el plato al terminar',
            child: GestureDetector(
              onTap: onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: SizedBox(
                  height: 150,
                  child: ColoredBox(
                    color: const Color(0xFF26302A),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NeuIcon(Ico.camera, size: 28, color: const Color(0xFFA9B8AE)),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              'Foto del plato al terminar',
                              textAlign: TextAlign.center,
                              style: NeuText.sans(11, color: const Color(0xFFA9B8AE)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Después', style: NeuText.sans(12, weight: FontWeight.w700, color: c.text)),
          ],
        ),
      ],
    );
  }
}

class _BotonPct extends StatelessWidget {
  const _BotonPct({super.key, required this.icono, required this.color, required this.label, required this.onTap});

  final String icono;
  final Color color;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1,
        child: NeuBox.raised(
          context,
          n: 2,
          width: 30,
          height: 30,
          radius: 10,
          alignment: Alignment.center,
          child: NeuIcon(icono, size: 14, stroke: 2.6, color: color),
        ),
      ),
    ),
  );
}
