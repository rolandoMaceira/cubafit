import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/catalogo_repository.dart';
import '../../data/diario_store.dart';
import '../../data/habitos.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../animo/animo_screen.dart';
import '../onboarding/onboarding_widgets.dart';
import 'anadir_al_diario.dart';
import 'anadir_ingrediente_sheet.dart';
import 'antes_despues_screen.dart';
import 'escaneo.dart';
import 'ingrediente_screen.dart';

/// «4.2», «63»: una decimal por debajo de 10, como el diseño.
String r1(double n) => n < 10 ? n.toStringAsFixed(1) : '${n.round()}';

/// 13 · Plato con varios ingredientes.
class PlatoScreen extends StatefulWidget {
  const PlatoScreen({super.key, required this.resultado, this.comida});

  final ResultadoEscaneo resultado;

  /// Comida a la que se añade; por defecto, la de la hora actual.
  final Comida? comida;

  @override
  State<PlatoScreen> createState() => _PlatoScreenState();
}

class _PlatoScreenState extends State<PlatoScreen> {
  late List<IngredienteDetectado> _items = [...widget.resultado.ingredientes];

  void _gramos(int i, double g) => setState(() => _items = [..._items]..[i] = _items[i].conGramos(g.clamp(0, 5000)));

  Future<void> _guardarComoReceta() async {
    if (_items.isEmpty) return;
    final nombre = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _HojaNombreReceta(inicial: widget.resultado.nombre),
    );
    if (nombre == null || nombre.isEmpty || !mounted) return;
    final total = _items.fold(Nutrientes.cero, (a, i) => a + i.nutrientes);
    final gramos = _items.fold(0.0, (a, i) => a + i.gramos);
    try {
      await CatalogoScope.of(context).crearPropio(
        nombre: nombre,
        marca: 'Receta propia',
        porcionG: gramos,
        por100g: total.escalar(100 / gramos),
      );
      if (mounted) avisar(context, '$nombre se guardó en Mis alimentos.');
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo guardar la receta. Revisa tu conexión.');
    }
  }

  Future<void> _anadirIngrediente() async {
    final a = await elegirAlimento(context);
    if (a == null || !mounted) return;
    setState(
      () => _items = [
        ..._items,
        IngredienteDetectado(
          nombre: a.nombre,
          categoria: a.categoria.toUpperCase(),
          gramos: a.porcionTipicaG,
          por100g: a.por100g,
        ),
      ],
    );
  }

  Future<void> _abrirIngrediente(int i) async {
    final cambio = await Navigator.of(context).push<IngredienteDetectado?>(
      CupertinoPageRoute(
        builder: (_) => IngredienteScreen(ingrediente: _items[i], numero: i + 1, total: _items.length),
      ),
    );
    if (!mounted || cambio == null) return;
    setState(() {
      // Quitar devuelve el ingrediente con 0 g.
      _items = cambio.gramos == 0 ? ([..._items]..removeAt(i)) : ([..._items]..[i] = cambio);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final meta = DiarioScope.of(context).metas.kcal;
    final comida = widget.comida ?? Comida.segunHora(DateTime.now());
    final total = _items.fold(Nutrientes.cero, (a, i) => a + i.nutrientes);
    final gramos = _items.fold(0.0, (a, i) => a + i.gramos);
    final calidad = CalidadPlato(_items);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context) - 4, 24, 10),
            child: Row(
              children: [
                NeuIconButton(
                  icon: Ico.back,
                  label: 'Volver al escáner',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Tu plato', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text('${_items.length} ingredientes detectados', style: NeuText.sans(12, color: c.textMuted)),
                    ],
                  ),
                ),
                NeuIconButton(
                  icon: Ico.bookmark,
                  label: 'Guardar como receta',
                  stroke: 1.9,
                  onPressed: _items.isEmpty ? null : _guardarComoReceta,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
              children: [
                _Foto(resultado: widget.resultado, items: _items),
                const SizedBox(height: 16),
                _Total(total: total, gramos: gramos, meta: meta),
                const SizedBox(height: 16),
                _Calidad(calidad: calidad),
                const SizedBox(height: 16),
                _Enlace(
                  icono: Ico.undo,
                  color: c.accent,
                  titulo: '¿Te sobró comida?',
                  texto: 'Escanea el plato al terminar y lo descontamos',
                  onTap: _items.isEmpty
                      ? () => avisar(context, 'Añade al menos un ingrediente para poder descontar las sobras.')
                      : () => Navigator.of(context).push(
                          CupertinoPageRoute<void>(
                            builder: (_) => AntesDespuesScreen(
                              servido: _items,
                              comida: comida,
                              foto: widget.resultado.foto,
                              horaServido: widget.resultado.fecha ?? DateTime.now(),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                _Enlace(
                  icono: Ico.smile,
                  color: c.fat,
                  titulo: '¿Cómo te sientes?',
                  texto: 'Registra tu hambre y ánimo en 5 segundos',
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute<void>(
                      builder: (_) => AnimoScreen(
                        comida: comida,
                        hora: widget.resultado.fecha ?? DateTime.now(),
                        patron: patronAnimo(HabitosScope.of(context).animos, DiarioScope.of(context).historial),
                        onGuardar: HabitosScope.read(context).guardarAnimo,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SectionTitle(
                  'Ingredientes',
                  action: Semantics(
                    button: true,
                    child: GestureDetector(
                      onTap: _anadirIngrediente,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NeuIcon(Ico.plus, size: 16, stroke: 2.4, color: c.accent),
                          const SizedBox(width: 4),
                          Text(
                            'Añadir',
                            style: NeuText.sans(14, weight: FontWeight.w600, color: c.accent),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                for (final (i, it) in _items.indexed) ...[
                  SizedBox(height: i == 0 ? 16 : 10),
                  _FilaIngrediente(
                    numero: i + 1,
                    item: it,
                    onTap: () => _abrirIngrediente(i),
                    onLess: it.gramos >= 10 ? () => _gramos(i, it.gramos - 10) : null,
                    onMore: () => _gramos(i, it.gramos + 10),
                  ),
                ],
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: BotonesPie(
              secundario: 'Reescanear',
              principal: anadirA(comida),
              onSecundario: () => Navigator.of(context).maybePop(),
              onPrincipal: _items.isEmpty
                  ? null
                  : () => anadirAlDiario(context, _items, nombre: _items.length == 1 ? null : 'Tu plato'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Foto extends StatelessWidget {
  const _Foto({required this.resultado, required this.items});

  final ResultadoEscaneo resultado;
  final List<IngredienteDetectado> items;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final foto = resultado.foto;
    // Los números de ejemplo solo encajan sobre la foto de ejemplo.
    final marcas = !resultado.simulado || foto is AssetImage;
    return NeuBox.inset(
      context,
      n: 5,
      radius: 26,
      padding: const EdgeInsets.all(8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 220,
          child: foto == null
              ? ColoredBox(
                  color: const Color(0xFF26302A),
                  child: Center(child: NeuIcon(Ico.camera, size: 32, color: c.textMuted)),
                )
              : FotoConMarcas(
                  imagen: foto,
                  marcas: [
                    if (marcas)
                      for (final (i, it) in items.indexed)
                        if (it.posicion != null) (it.posicion!, _Numero(i + 1)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(this.n);

  final int n;

  @override
  Widget build(BuildContext context) => Container(
    width: 26,
    height: 26,
    decoration: const BoxDecoration(
      color: Color(0xFFFFFFFF),
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: Color(0x59000000), offset: Offset(0, 2), blurRadius: 6)],
    ),
    alignment: Alignment.center,
    child: Text(
      '$n',
      style: NeuText.sans(13, weight: FontWeight.w700, color: const Color(0xFF1D2A22)),
    ),
  );
}

class _Total extends StatelessWidget {
  const _Total({required this.total, required this.gramos, required this.meta});

  final Nutrientes total;
  final double gramos;
  final double meta;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final p = total.proteina * 4, cb = total.carb * 4, g = total.grasa * 9;
    final e = p + cb + g;
    Widget leyenda(Color color, String nombre, double valor) => Row(
      children: [
        ColorDot(color, size: 8),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            nombre,
            overflow: TextOverflow.ellipsis,
            style: NeuText.sans(13, color: c.textMuted),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${valor.round()} g',
          style: NeuText.sans(13, weight: FontWeight.w600, color: c.text),
        ),
      ],
    );
    return NeuCard(
      radius: 24,
      depth: 8,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total del plato · ${context.unidades.comida(gramos)}',
                      style: NeuText.sans(13, color: c.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        text: '${context.unidades.valorEnergia(total.kcal)} ',
                        style: NeuText.outfit(32, weight: FontWeight.w700, color: c.accent, height: 1.05),
                        children: [
                          TextSpan(
                            text: context.unidades.unidadEnergia,
                            style: NeuText.outfit(15, weight: FontWeight.w500, color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${meta == 0 ? 0 : (total.kcal / meta * 100).round()}% de tu\nmeta diaria',
                textAlign: TextAlign.right,
                style: NeuText.sans(13, color: c.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          NeuBox.inset(
            context,
            n: 2,
            height: 10,
            radius: 10,
            clip: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (v, color)) in [(p, c.protein), (cb, c.carbs), (g, c.fat)].indexed) ...[
                  if (i > 0) const SizedBox(width: 3),
                  Expanded(
                    flex: e == 0 ? 1 : (v / e * 1000).round().clamp(1, 1000),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: leyenda(c.protein, 'Prot.', total.proteina)),
              const SizedBox(width: 8),
              Expanded(child: leyenda(c.carbs, 'Carb.', total.carb)),
              const SizedBox(width: 8),
              Expanded(child: leyenda(c.fat, 'Grasa', total.grasa)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Calidad extends StatelessWidget {
  const _Calidad({required this.calidad});

  final CalidadPlato calidad;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final q = calidad.puntuacion;
    final color = q >= 8 ? c.accent : (q >= 6 ? c.carbsText : c.danger);
    return NeuCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NeuBox.inset(
                context,
                n: 4,
                width: 64,
                height: 64,
                circle: true,
                child: ProgressRing(
                  value: q / 10,
                  size: 64,
                  radius: 26,
                  stroke: 6,
                  color: color,
                  child: Text(
                    q.toStringAsFixed(1),
                    style: NeuText.outfit(18, weight: FontWeight.w700, color: c.text),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Calidad del plato', style: NeuText.sans(13, color: c.textMuted)),
                    const SizedBox(height: 2),
                    Text(
                      calidad.etiqueta,
                      style: NeuText.sans(16, weight: FontWeight.w700, color: color),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (ok, texto) in calidad.chequeos)
                NeuChip(
                  label: '${ok ? '✓' : '✗'} $texto',
                  color: ok ? c.accent : c.danger,
                  fontSize: 12,
                  radius: 12,
                  depth: 2,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(calidad.consejo, style: NeuText.sans(12, color: c.textMuted, height: 1.45)),
        ],
      ),
    );
  }
}

class _Enlace extends StatelessWidget {
  const _Enlace({
    required this.icono,
    required this.color,
    required this.titulo,
    required this.texto,
    required this.onTap,
  });

  final String icono;
  final Color color;
  final String titulo;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          NeuIconWell(icon: icono, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                ),
                const SizedBox(height: 1),
                Text(texto, style: NeuText.sans(12, color: c.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          NeuIcon(Ico.chevron, size: 16, stroke: 2.2, color: c.textMuted),
        ],
      ),
    );
  }
}

class _FilaIngrediente extends StatelessWidget {
  const _FilaIngrediente({
    required this.numero,
    required this.item,
    required this.onTap,
    required this.onLess,
    required this.onMore,
  });

  final int numero;
  final IngredienteDetectado item;
  final VoidCallback onTap;
  final VoidCallback? onLess;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final n = item.nutrientes;
    return NeuBox.raised(
      context,
      n: 5,
      radius: 18,
      padding: const EdgeInsets.fromLTRB(12, 7, 10, 7),
      child: Row(
        children: [
          NeuBox.inset(
            context,
            n: 2,
            width: 30,
            height: 30,
            circle: true,
            alignment: Alignment.center,
            child: Text(
              '$numero',
              style: NeuText.sans(13, weight: FontWeight.w700, color: c.text),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              button: true,
              label: 'Ver detalle de ${item.nombre}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.nombre,
                            overflow: TextOverflow.ellipsis,
                            style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                          ),
                        ),
                        const SizedBox(width: 4),
                        NeuIcon(Ico.chevron, size: 14, stroke: 2.2, color: c.textMuted),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${context.unidades.energia(n.kcal)} · P ${r1(n.proteina)} · C ${r1(n.carb)} · G ${r1(n.grasa)}',
                      overflow: TextOverflow.ellipsis,
                      style: NeuText.sans(12, color: c.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          MiniStepper(
            texto: context.unidades.comida(item.gramos),
            boton: 30,
            ancho: 44,
            fontSize: 13,
            onLess: onLess,
            onMore: onMore,
          ),
        ],
      ),
    );
  }
}

class _HojaNombreReceta extends StatefulWidget {
  const _HojaNombreReceta({required this.inicial});

  final String inicial;

  @override
  State<_HojaNombreReceta> createState() => _HojaNombreRecetaState();
}

class _HojaNombreRecetaState extends State<_HojaNombreReceta> {
  late final _nombre = TextEditingController(text: widget.inicial);

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  void _guardar() {
    final t = _nombre.text.trim();
    if (t.isNotEmpty) Navigator.of(context).pop(t);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(color: c.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Guardar como receta', style: NeuText.outfit(17, color: c.text)),
            const SizedBox(height: 14),
            NeuTextField(
              controller: _nombre,
              hint: 'Nombre de la receta',
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _guardar(),
            ),
            const SizedBox(height: 16),
            NeuButton(label: 'Guardar', onPressed: _guardar),
          ],
        ),
      ),
    );
  }
}
