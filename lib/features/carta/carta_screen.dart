import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/unidades.dart';
import '../../data/diario_store.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../escaner/anadir_al_diario.dart';
import '../escaner/escaneo.dart';
import '../escaner/escaner_scope.dart';
import '../escaner/servicios_escaner.dart' show ReconocimientoFallo;
import '../onboarding/onboarding_widgets.dart';

/// 0 se pasa, 1 con ajustes, 2 encaja: según lo que le queda hoy al usuario.
int _encajeDe(PlatoCarta d, double presupuesto) {
  if (d.kcal <= presupuesto) return 2;
  if (d.kcal <= presupuesto * 1.15) return 1;
  return 0;
}

String _consejoDe(PlatoCarta d, double presupuesto, int encaje) {
  switch (encaje) {
    case 2:
      final sobran = (presupuesto - d.kcal).round();
      return d.proteina >= 35
          ? 'La mejor opción para hoy: mucha proteína y te sobran $sobran kcal.'
          : 'Encaja en lo que te queda hoy; te sobran $sobran kcal.';
    case 1:
      return 'Encaja con algún ajuste: pide la salsa o el aliño aparte y ahorra unas ${(d.kcal * 0.12).round()} kcal.';
    default:
      final delta = (d.kcal - presupuesto).round();
      return 'Te pasarías $delta kcal. Comparte el plato o pide media ración.';
  }
}

/// Lo que le queda al usuario hoy, para valorar la carta.
Nutrientes quedaDelDia(DiarioStore store) {
  final m = store.metas, t = store.totalHoy;
  double resto(double meta, double v) => (meta - v).clamp(0, meta);
  return Nutrientes(
    kcal: resto(m.kcal, t.kcal),
    proteina: resto(m.proteina, t.proteina),
    carb: resto(m.carb, t.carb),
    grasa: resto(m.grasa, t.grasa),
  );
}

/// 35 · Escanear la carta de un restaurante.
class CartaScreen extends StatefulWidget {
  const CartaScreen({super.key, required this.queda, this.comida, this.carta = cartaEjemplo, this.foto});

  /// Lo que le queda al usuario para cerrar el día.
  final Nutrientes queda;
  final Comida? comida;

  /// Los platos de la carta: los leídos de la foto, o los de ejemplo.
  final List<PlatoCarta> carta;

  /// La foto de la carta que hizo el usuario; sin ella se dibuja una carta de muestra.
  final ImageProvider? foto;

  @override
  State<CartaScreen> createState() => _CartaScreenState();
}

class _CartaScreenState extends State<CartaScreen> {
  int _vista = 0;
  int _sel = 0;

  List<PlatoCarta> get _lista => _vista == 0
      ? widget.carta.where((d) => _encajeDe(d, widget.queda.kcal) > 0).toList()
      : widget.carta;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = context.unidades;
    final presupuesto = widget.queda.kcal;
    final lista = _lista;
    final sel = lista.isEmpty ? 0 : _sel.clamp(0, lista.length - 1);
    final elegido = lista.isEmpty ? null : lista[sel];
    const badges = ['Se pasa', 'Con ajustes', 'Encaja'];
    Color colorDe(int e) => e == 2 ? c.accent : (e == 1 ? c.carbsText : c.danger);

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
                        child: Text('Carta del restaurante', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Te quedan ${u.energia(presupuesto)} · P ${presupuesto == 0 ? 0 : widget.queda.proteina.round()} g',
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
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                _Menu(carta: widget.carta, foto: widget.foto, elegido: elegido, encajeDe: (d) => _encajeDe(d, presupuesto), badges: badges, colorDe: colorDe),
                const SizedBox(height: 14),
                NeuBox.inset(
                  context,
                  n: 4,
                  radius: 18,
                  padding: const EdgeInsets.all(5),
                  child: Row(
                    children: [
                      for (final (i, texto) in ['Solo lo que encaja', 'Toda la carta'].indexed) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: _BotonVista(
                            texto: texto,
                            on: _vista == i,
                            onTap: () => setState(() {
                              _vista = i;
                              _sel = 0;
                            }),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (lista.isEmpty) ...[
                  const SizedBox(height: 14),
                  NeuCard(
                    inset: true,
                    depth: 5,
                    radius: 22,
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Nada de la carta encaja hoy; prueba con «Toda la carta» o comparte un plato.',
                      textAlign: TextAlign.center,
                      style: NeuText.sans(14, color: c.textMuted),
                    ),
                  ),
                ],
                for (final (i, d) in lista.indexed) ...[
                  const SizedBox(height: 14),
                  _TarjetaPlato(
                    plato: d,
                    encaje: _encajeDe(d, presupuesto),
                    consejo: _consejoDe(d, presupuesto, _encajeDe(d, presupuesto)),
                    badge: badges[_encajeDe(d, presupuesto)],
                    color: colorDe(_encajeDe(d, presupuesto)),
                    on: i == sel,
                    onTap: () => setState(() => _sel = i),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Valores estimados a partir de recetas típicas; las porciones de restaurante varían.',
                  style: NeuText.sans(12, color: c.textMuted, height: 1.45),
                ),
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: NeuButton(
              label: elegido == null ? 'Pedir y registrar' : 'Pedir y registrar · ${u.energia(elegido.kcal)}',
              height: 56,
              radius: 18,
              fontSize: 15,
              onPressed: elegido == null
                  ? null
                  : () => anadirAlDiario(
                      context,
                      [
                        IngredienteDetectado(
                          nombre: elegido.nombre,
                          categoria: 'PLATO',
                          gramos: 100,
                          por100g: Nutrientes(
                            kcal: elegido.kcal,
                            proteina: elegido.proteina,
                            carb: elegido.carb,
                            grasa: elegido.grasa,
                          ),
                        ),
                      ],
                      comida: widget.comida ?? Comida.segunHora(DateTime.now()),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.carta, required this.foto, required this.elegido, required this.encajeDe, required this.badges, required this.colorDe});

  final List<PlatoCarta> carta;
  final ImageProvider? foto;
  final PlatoCarta? elegido;
  final int Function(PlatoCarta) encajeDe;
  final List<String> badges;
  final Color Function(int) colorDe;

  @override
  Widget build(BuildContext context) => NeuBox.inset(
    context,
    n: 5,
    radius: 26,
    padding: const EdgeInsets.all(8),
    child: Container(
      decoration: BoxDecoration(color: const Color(0xFF26302A), borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.all(14),
      child: Stack(
        children: [
          if (foto != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image(image: foto!, height: 220, width: double.infinity, fit: BoxFit.cover),
            )
          else
            Transform.rotate(
            angle: -0.026,
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFFF6F1E7), borderRadius: BorderRadius.circular(6)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                children: [
                  const Text(
                    'Platos principales',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      fontStyle: FontStyle.italic,
                      fontSize: 18,
                      color: Color(0xFF3A2F25),
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final d in carta)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 1),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        border: d == elegido ? Border.all(color: const Color(0xFF2F7D4F), width: 2) : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              d.nombre,
                              style: const TextStyle(fontFamily: 'DMSans', fontSize: 12, color: Color(0xFF3A2F25)),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: colorDe(encajeDe(d)), borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              badges[encajeDe(d)],
                              style: const TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 22,
            right: 22,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Center(
                child: Container(height: 2, color: const Color(0x9F9FD8AE)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _BotonVista extends StatelessWidget {
  const _BotonVista({required this.texto, required this.on, required this.onTap});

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
          height: 40,
          radius: 14,
          color: c.bg,
          shadows: on ? Neu.raised(c, 3) : const [],
          alignment: Alignment.center,
          child: Text(
            texto,
            style: NeuText.sans(13, weight: FontWeight.w600, color: on ? c.accent : c.textMuted),
          ),
        ),
      ),
    );
  }
}

class _TarjetaPlato extends StatelessWidget {
  const _TarjetaPlato({
    required this.plato,
    required this.encaje,
    required this.consejo,
    required this.badge,
    required this.color,
    required this.on,
    required this.onTap,
  });

  final PlatoCarta plato;
  final int encaje;
  final String consejo;
  final String badge;
  final Color color;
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
          radius: 20,
          color: c.bg,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shadows: on ? null : Neu.raised(c, 5),
          insetShadows: on ? Neu.inset(c, 5) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(plato.nombre, style: NeuText.sans(15, weight: FontWeight.w600, color: c.text)),
                        const SizedBox(height: 2),
                        Text(
                          '≈ ${plato.kcal.round()} kcal · P ${plato.proteina.round()} · C ${plato.carb.round()} · '
                          'G ${plato.grasa.round()}',
                          style: NeuText.sans(12, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      badge,
                      style: NeuText.sans(12, weight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(consejo, style: NeuText.sans(12, color: c.textSoft, height: 1.4)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Antes de la carta: se fotografía (o se elige de la galería) y la IA lee
/// los platos; después se abre [CartaScreen] con esos platos.
class CartaEntradaScreen extends StatefulWidget {
  const CartaEntradaScreen({super.key, required this.queda, this.comida});

  final Nutrientes queda;
  final Comida? comida;

  @override
  State<CartaEntradaScreen> createState() => _CartaEntradaScreenState();
}

class _CartaEntradaScreenState extends State<CartaEntradaScreen> {
  bool _leyendo = false;

  Future<void> _elegir(ImageSource origen) async {
    if (_leyendo) return;
    final reconocimiento = EscanerScope.of(context).reconocimiento;
    try {
      final foto = await ImagePicker().pickImage(source: origen, maxWidth: 1600, imageQuality: 85);
      final bytes = await foto?.readAsBytes();
      if (bytes == null || !mounted) return;
      setState(() => _leyendo = true);
      final platos = await reconocimiento.leerCarta(bytes);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        CupertinoPageRoute<void>(
          builder: (_) => CartaScreen(queda: widget.queda, comida: widget.comida, carta: platos, foto: MemoryImage(bytes)),
        ),
      );
    } on ReconocimientoFallo catch (e) {
      if (mounted) avisar(context, e.mensaje);
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo abrir la foto. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _leyendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Row(
              children: [
                const NeuBackButton(),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Carta del restaurante',
                      textAlign: TextAlign.center,
                      style: NeuText.outfit(19, color: c.text),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  NeuIconWell(icon: Ico.menu, color: c.accent, size: 84, radius: 28, iconSize: 38),
                  const SizedBox(height: 22),
                  Text('Fotografía la carta', style: NeuText.outfit(22, color: c.text)),
                  const SizedBox(height: 8),
                  Text(
                    'Leemos los platos y te decimos cuáles encajan con lo que te queda hoy.',
                    textAlign: TextAlign.center,
                    style: NeuText.sans(14, color: c.textMuted, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeuButton(
                  label: _leyendo ? 'Leyendo la carta…' : 'Hacer foto',
                  icon: Ico.camera,
                  height: 56,
                  radius: 18,
                  fontSize: 15,
                  loading: _leyendo,
                  onPressed: _leyendo ? null : () => _elegir(ImageSource.camera),
                ),
                const SizedBox(height: 12),
                NeuButton.secondary(
                  label: 'Elegir de la galería',
                  icon: Ico.image,
                  onPressed: _leyendo ? null : () => _elegir(ImageSource.gallery),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
