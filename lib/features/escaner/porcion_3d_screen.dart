import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'escaneo.dart';
import 'escaner_scope.dart';
import 'plato_screen.dart';
import 'servicios_escaner.dart' show ReconocimientoFallo;

/// Diámetros de plato entre los que elegir; sirven de escala para las fotos.
const _platos = [(22.0, 'Pequeño'), (26.0, 'Mediano'), (30.0, 'Grande')];

/// 25 · Medir la porción con fotos: una desde arriba y, si se quiere, otra de
/// lado. La IA usa el tamaño del plato como escala para estimar el volumen y
/// los gramos de cada alimento. Es una estimación, no un sensor de profundidad.
class Porcion3DScreen extends StatefulWidget {
  const Porcion3DScreen({super.key, this.tomarFoto = _tomarFotoConCamara});

  /// Devuelve la foto hecha, o nulo si se cancela; en los tests se sustituye.
  final Future<Uint8List?> Function() tomarFoto;

  @override
  State<Porcion3DScreen> createState() => _Porcion3DScreenState();
}

Future<Uint8List?> _tomarFotoConCamara() async {
  final foto = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 85);
  return foto?.readAsBytes();
}

class _Porcion3DScreenState extends State<Porcion3DScreen> {
  final _fotos = <Uint8List>[];
  double _platoCm = 26;
  ResultadoEscaneo? _medida;
  bool _midiendo = false;

  Future<void> _fotografiar() async {
    if (_midiendo || _fotos.length >= 2) return;
    try {
      final bytes = await widget.tomarFoto();
      if (bytes == null || !mounted) return;
      setState(() {
        _fotos.add(bytes);
        _medida = null;
      });
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo abrir la cámara.');
    }
  }

  void _repetir() => setState(() {
    _fotos.clear();
    _medida = null;
  });

  Future<void> _medir() async {
    if (_fotos.isEmpty || _midiendo) return;
    final reconocimiento = EscanerScope.of(context).reconocimiento;
    setState(() => _midiendo = true);
    try {
      final r = await reconocimiento.medirPorcion([..._fotos], platoCm: _platoCm);
      if (mounted) setState(() => _medida = r);
    } on ReconocimientoFallo catch (e) {
      if (mounted) avisar(context, e.mensaje);
    } catch (_) {
      if (mounted) avisar(context, 'No pudimos medir la porción. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _midiendo = false);
    }
  }

  void _usar() {
    final medida = _medida;
    if (medida == null) return;
    final resultado = _fotos.isEmpty ? medida : medida.con(foto: MemoryImage(_fotos.first));
    Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => PlatoScreen(resultado: resultado)));
  }

  static String _confianza(double? v) => switch (v ?? 0) {
    >= 0.8 => 'alta',
    >= 0.6 => 'media',
    _ => 'baja',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final medida = _medida;
    final medidos = medida?.ingredientes ?? const <IngredienteDetectado>[];

    final (titulo, detalle) = medida != null
        ? ('Medición lista', 'Confianza ${_confianza(medida.confianza)} · revisa y corrige si hace falta')
        : switch (_fotos.length) {
            0 => ('Foto 1 de 2 · desde arriba', 'Pon el plato completo dentro del encuadre'),
            1 => ('Foto 2 de 2 · de lado (opcional)', 'A unos 45° mejora el cálculo de la altura'),
            _ => ('Fotos listas', 'Toca «Medir porciones»'),
          };

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al escáner'),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Medir porción', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text('Estimación con IA y fotos', style: NeuText.sans(12, color: c.textMuted)),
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
                NeuBox.inset(
                  context,
                  n: 6,
                  radius: 30,
                  padding: const EdgeInsets.all(8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      height: 300,
                      child: _Visor(
                        fotos: _fotos,
                        medidos: medidos,
                        titulo: _midiendo ? 'Midiendo…' : titulo,
                        detalle: _midiendo ? 'Calculando volumen y gramos' : detalle,
                        progreso: medida != null ? 1 : _fotos.length / 2,
                        onTap: _fotos.isEmpty ? _fotografiar : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                NeuCard(
                  radius: 22,
                  depth: 6,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Tamaño del plato', style: NeuText.sans(13, color: c.textMuted)),
                      const SizedBox(height: 4),
                      Text(
                        'Lo usamos como regla para calcular los gramos',
                        style: NeuText.sans(12, color: c.textMuted, height: 1.4),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (final (i, (cm, nombre)) in _platos.indexed) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _OpcionPlato(
                                key: Key('plato_${cm.round()}'),
                                texto: '$nombre · ${cm.round()} cm',
                                on: _platoCm == cm,
                                onTap: () => setState(() {
                                  _platoCm = cm;
                                  _medida = null;
                                }),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (medida != null) ...[
                  Text('Porciones estimadas', style: NeuText.outfit(17, color: c.text)),
                  const SizedBox(height: 10),
                  NeuCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (final (i, ing) in medidos.indexed)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              border: i < medidos.length - 1 ? Border(bottom: BorderSide(color: c.divider)) : null,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(ing.nombre, style: NeuText.sans(14, color: c.text)),
                                ),
                                if (ing.volumenCm3 != null)
                                  Text(
                                    '${ing.volumenCm3!.round()} cm³',
                                    style: NeuText.sans(12, color: c.textMuted),
                                  ),
                                SizedBox(
                                  width: 64,
                                  child: Text(
                                    '${r1(ing.gramos)} g',
                                    textAlign: TextAlign.right,
                                    style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ] else
                  NeuCard(
                    inset: true,
                    depth: 5,
                    radius: 22,
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      _fotos.isEmpty
                          ? 'Haz una foto del plato desde arriba. Una segunda foto de lado ayuda a calcular la altura.'
                          : 'Cuando tengas las fotos, toca «Medir porciones».',
                      textAlign: TextAlign.center,
                      style: NeuText.sans(14, color: c.textMuted, height: 1.45),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'Es una estimación hecha con IA a partir de tus fotos y del tamaño del plato, no una medición con '
                  'sensor: puede fallar sobre todo en la altura de los alimentos. Revisa las cantidades antes de '
                  'guardar.',
                  style: NeuText.sans(12, color: c.textMuted, height: 1.45),
                ),
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: BotonesPie(
              secundario: medida != null || _fotos.length >= 2
                  ? 'Repetir'
                  : (_fotos.isEmpty ? 'Foto desde arriba' : 'Foto de lado'),
              principal: medida != null ? 'Usar estas porciones' : (_midiendo ? 'Midiendo…' : 'Medir porciones'),
              onSecundario: _midiendo ? null : (medida != null || _fotos.length >= 2 ? _repetir : _fotografiar),
              onPrincipal: medida != null ? _usar : (_fotos.isEmpty || _midiendo ? null : _medir),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpcionPlato extends StatelessWidget {
  const _OpcionPlato({super.key, required this.texto, required this.on, required this.onTap});

  final String texto;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: onTap,
        child: NeuBox(
          height: 44,
          radius: 14,
          color: c.bg,
          shadows: on ? null : Neu.raised(c, 3),
          insetShadows: on ? Neu.inset(c, 3) : null,
          alignment: Alignment.center,
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: NeuText.sans(12, weight: FontWeight.w600, color: on ? c.accent : c.textMuted),
          ),
        ),
      ),
    );
  }
}

class _Visor extends StatelessWidget {
  const _Visor({
    required this.fotos,
    required this.medidos,
    required this.titulo,
    required this.detalle,
    required this.progreso,
    required this.onTap,
  });

  final List<Uint8List> fotos;
  final List<IngredienteDetectado> medidos;
  final String titulo;
  final String detalle;
  final double progreso;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    const claro = Color(0xFFA9B8AE);
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onTap,
            child: ColoredBox(
              color: const Color(0xFF26302A),
              child: fotos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NeuIcon(Ico.camera, size: 34, color: claro),
                          const SizedBox(height: 8),
                          Text('Toca para fotografiar el plato', style: NeuText.sans(13, color: claro)),
                        ],
                      ),
                    )
                  : Image.memory(fotos.first, fit: BoxFit.cover, excludeFromSemantics: true),
            ),
          ),
        ),
        for (final ing in medidos.where((i) => i.posicion != null && i.volumenCm3 != null).take(6))
          Positioned.fill(
            child: IgnorePointer(
              child: Align(
                alignment: Alignment(
                  (ing.posicion!.dx * 2 - 1).clamp(-0.78, 0.78),
                  (ing.posicion!.dy * 2 - 1).clamp(-0.85, 0.5),
                ),
                child: _Etiqueta(texto: '${_corto(ing.nombre)} · ${ing.volumenCm3!.round()} cm³'),
              ),
            ),
          ),
        if (fotos.length > 1)
          Positioned(
            right: 10,
            top: 10,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.memory(fotos[1], fit: BoxFit.cover, excludeFromSemantics: true),
            ),
          ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: const Color(0xF0FFFFFF), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                ProgressRing(
                  value: progreso,
                  size: 40,
                  radius: 16,
                  stroke: 5,
                  color: c.accent,
                  trackColor: c.divider,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: NeuText.sans(14, weight: FontWeight.w600, color: const Color(0xFF1D2A22)),
                      ),
                      Text(detalle, style: NeuText.sans(12, color: const Color(0xFF56645B))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _corto(String nombre) {
    final primera = nombre.split(' ').first;
    return primera.length > 10 ? '${primera.substring(0, 9)}…' : primera;
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: const Color(0xF0FFFFFF), borderRadius: BorderRadius.circular(10)),
    child: Text(
      texto,
      style: NeuText.sans(12, weight: FontWeight.w700, color: const Color(0xFF1D2A22)),
    ),
  );
}
