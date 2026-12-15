import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/catalogo_repository.dart';
import '../../data/cuenta.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../escaner/anadir_al_diario.dart';
import '../escaner/anadir_ingrediente_sheet.dart';
import '../escaner/escaneo.dart';
import '../escaner/escaner_scope.dart';
import '../escaner/servicios_escaner.dart' show ReconocimientoFallo;
import '../onboarding/onboarding_widgets.dart';

/// 36 · Receta casera: raciones a partir de los ingredientes que se van
/// sumando (del catálogo, o escribiendo la receta y dejando que la IA calcule
/// gramos y nutrientes).
class RecetaScreen extends StatefulWidget {
  const RecetaScreen({super.key, this.comida, this.nombre = '', this.ingredientes = const []});

  final Comida? comida;

  /// Para abrirla ya con una receta (vistas previas y tests).
  final String nombre;
  final List<IngredienteDetectado> ingredientes;

  @override
  State<RecetaScreen> createState() => _RecetaScreenState();
}

class _RecetaScreenState extends State<RecetaScreen> {
  late final _nombre = TextEditingController(text: widget.nombre);
  late List<IngredienteDetectado> _ing = [...widget.ingredientes];
  int _raciones = 4;

  /// Peso de la olla terminada; nulo = lo mismo que los ingredientes en crudo.
  double? _ollaG;
  bool _guardada = false;
  bool _pensando = false;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  double get _crudoG => _ing.fold(0.0, (a, i) => a + i.gramos);
  double get _pesoOlla => _ollaG ?? _crudoG;
  String get _titulo => _nombre.text.trim().isEmpty ? 'Mi receta' : _nombre.text.trim();

  void _cambio(VoidCallback f) => setState(() {
    f();
    _guardada = false;
  });

  void _menos() => setState(() => _raciones = (_raciones - 1).clamp(1, 12));
  void _mas() => setState(() => _raciones = (_raciones + 1).clamp(1, 12));

  Future<void> _delCatalogo() async {
    final a = await elegirAlimento(context);
    if (a == null || !mounted) return;
    _cambio(
      () => _ing = [
        ..._ing,
        IngredienteDetectado(
          nombre: a.nombre,
          categoria: a.categoria.toUpperCase(),
          gramos: a.porcionTipicaG,
          por100g: a.por100g,
        ),
      ],
    );
  }

  Future<void> _describir() async {
    final texto = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _HojaDescribir(),
    );
    if (texto == null || !mounted) return;
    final reconocimiento = EscanerScope.of(context).reconocimiento;
    setState(() => _pensando = true);
    try {
      final r = await reconocimiento.interpretarReceta(texto);
      if (!mounted) return;
      _cambio(() {
        _ing = [..._ing, ...r.ingredientes];
        if (_nombre.text.trim().isEmpty) _nombre.text = r.nombre;
      });
    } on ReconocimientoFallo catch (e) {
      if (mounted) avisar(context, e.mensaje);
    } catch (_) {
      if (mounted) avisar(context, 'No pudimos leer la receta. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _pensando = false);
    }
  }

  Future<void> _editarGramos(int i) async {
    final g = await pedirGramos(context, titulo: _ing[i].nombre, inicial: _ing[i].gramos);
    if (g != null) _cambio(() => _ing = [..._ing]..[i] = _ing[i].conGramos(g));
  }

  Future<void> _editarOlla() async {
    final g = await pedirGramos(context, titulo: 'Peso de la olla terminada', inicial: _pesoOlla, maximo: 30000);
    if (g != null) _cambio(() => _ollaG = g);
  }

  void _anadirALaCompra() {
    final cuenta = CuentaScope.read(context);
    final nuevos = _ing.map((i) => i.nombre).where((n) => !cuenta.compraExtra.contains(n));
    for (final n in nuevos) {
      cuenta.anadirCompraExtra(n);
    }
    avisar(context, 'Ingredientes añadidos a la lista de la compra.');
  }

  Future<void> _guardar(Nutrientes total, double racG) async {
    if (_guardada) {
      avisar(context, '$_titulo ya está en Mis alimentos.');
      return;
    }
    try {
      await CatalogoScope.of(context).crearPropio(
        nombre: _titulo,
        marca: 'Receta propia',
        porcionG: racG,
        por100g: total.escalar(100 / _pesoOlla),
      );
      if (!mounted) return;
      setState(() => _guardada = true);
      avisar(context, '$_titulo se guardó en Mis alimentos.');
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo guardar la receta. Revisa tu conexión.');
    }
  }

  void _comerUnaRacion(Nutrientes total, double racG) {
    final porRacion = total.escalar(1 / _raciones);
    anadirAlDiario(
      context,
      [
        IngredienteDetectado(
          nombre: _titulo,
          categoria: 'PLATO',
          gramos: racG,
          por100g: porRacion.escalar(100 / racG),
        ),
      ],
      comida: widget.comida ?? Comida.segunHora(DateTime.now()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = context.unidades;
    final total = _ing.fold(Nutrientes.cero, (a, i) => a + i.nutrientes);
    final olla = _pesoOlla;
    final racG = olla <= 0 ? 0.0 : olla / _raciones;
    final racional = total.escalar(1 / _raciones);
    final vacia = _ing.isEmpty;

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
                        child: Text('Receta casera', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text('Arma tu receta por raciones', style: NeuText.sans(12, color: c.textMuted)),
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
                NeuTextField(
                  controller: _nombre,
                  hint: 'Nombre de la receta',
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  onChanged: (_) => setState(() => _guardada = false),
                ),
                const SizedBox(height: 16),
                NeuCard(
                  radius: 24,
                  depth: 8,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Raciones', style: NeuText.sans(13, color: c.textMuted)),
                                const SizedBox(height: 2),
                                Text('$_raciones', style: NeuText.outfit(26, weight: FontWeight.w700, color: c.text)),
                              ],
                            ),
                          ),
                          NeuIconButton(
                            key: const Key('menosRaciones'),
                            icon: Ico.minus,
                            label: 'Menos raciones',
                            size: 46,
                            iconSize: 18,
                            onPressed: _menos,
                          ),
                          const SizedBox(width: 12),
                          NeuIconButton(
                            key: const Key('masRaciones'),
                            icon: Ico.plus,
                            label: 'Más raciones',
                            size: 46,
                            iconSize: 18,
                            color: c.accent,
                            onPressed: _mas,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      NeuBox.inset(
                        context,
                        n: 4,
                        radius: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Cada ración · ${u.comida(racG)}',
                                    style: NeuText.sans(13, color: c.textMuted),
                                  ),
                                ),
                                Text.rich(
                                  TextSpan(
                                    text: '${u.valorEnergia(racional.kcal)} ',
                                    style: NeuText.outfit(24, weight: FontWeight.w700, color: c.accent),
                                    children: [
                                      TextSpan(
                                        text: u.unidadEnergia,
                                        style: NeuText.sans(13, weight: FontWeight.w500, color: c.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 14,
                              runSpacing: 4,
                              children: [
                                _Macro(letra: 'P', color: c.protein, valor: racional.proteina),
                                _Macro(letra: 'C', color: c.carbsText, valor: racional.carb),
                                _Macro(letra: 'G', color: c.fat, valor: racional.grasa),
                                Text('Total ${u.energia(total.kcal)}', style: NeuText.sans(13, color: c.textMuted)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        button: true,
                        label: 'Cambiar el peso de la olla terminada',
                        child: GestureDetector(
                          key: const Key('pesoOlla'),
                          behavior: HitTestBehavior.opaque,
                          onTap: vacia ? null : _editarOlla,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Olla terminada${_ollaG == null ? ' (como el crudo)' : ''}',
                                  style: NeuText.sans(13, color: c.textMuted),
                                ),
                              ),
                              Text(
                                u.comida(olla),
                                style: NeuText.sans(14, weight: FontWeight.w600, color: vacia ? c.textMuted : c.accent),
                              ),
                              if (!vacia) ...[
                                const SizedBox(width: 6),
                                NeuIcon(Ico.edit, size: 14, color: c.accent),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Ingredientes (en crudo)', style: NeuText.outfit(17, color: c.text)),
                const SizedBox(height: 10),
                if (vacia)
                  NeuCard(
                    inset: true,
                    depth: 5,
                    radius: 22,
                    padding: const EdgeInsets.all(22),
                    child: Text(
                      'Aún no hay ingredientes. Búscalos en el catálogo o escribe la receta y calculamos todo.',
                      textAlign: TextAlign.center,
                      style: NeuText.sans(14, color: c.textMuted, height: 1.45),
                    ),
                  )
                else
                  NeuCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (final (i, ing) in _ing.indexed)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              border: i < _ing.length - 1 ? Border(bottom: BorderSide(color: c.divider)) : null,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ing.nombre,
                                        style: NeuText.sans(14, weight: FontWeight.w600, color: c.text),
                                      ),
                                      Text(
                                        '${ing.nutrientes.kcal.round()} kcal',
                                        style: NeuText.sans(12, color: c.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: 'Cambiar los gramos de ${ing.nombre}',
                                  child: GestureDetector(
                                    key: Key('gramos_$i'),
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _editarGramos(i),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                      child: Text(
                                        u.comida(ing.gramos),
                                        style: NeuText.sans(14, weight: FontWeight.w600, color: c.accent),
                                      ),
                                    ),
                                  ),
                                ),
                                NeuIconButton(
                                  key: Key('quitar_$i'),
                                  icon: Ico.minus,
                                  label: 'Quitar ${ing.nombre}',
                                  size: 36,
                                  iconSize: 14,
                                  depth: 3,
                                  color: c.danger,
                                  onPressed: () => _cambio(() => _ing = [..._ing]..removeAt(i)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: NeuButton.secondary(
                        key: const Key('delCatalogo'),
                        label: 'Del catálogo',
                        icon: Ico.search,
                        fontSize: 14,
                        onPressed: _pensando ? null : _delCatalogo,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NeuButton.secondary(
                        key: const Key('describir'),
                        label: _pensando ? 'Calculando…' : 'Escribir receta',
                        icon: Ico.edit,
                        fontSize: 14,
                        loading: _pensando,
                        onPressed: _pensando ? null : _describir,
                      ),
                    ),
                  ],
                ),
                if (!vacia) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    button: true,
                    child: GestureDetector(
                      onTap: _anadirALaCompra,
                      child: NeuBox.raised(
                        context,
                        n: 4,
                        height: 48,
                        radius: 16,
                        alignment: Alignment.center,
                        child: Text(
                          'Añadir ingredientes a la lista de la compra',
                          style: NeuText.sans(14, weight: FontWeight.w600, color: c.accent),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  'Pesa la olla al terminar y escribe el peso para calcular los gramos de cada ración. '
                  'Los valores de la IA son estimaciones: puedes corregir cualquier cantidad.',
                  style: NeuText.sans(12, color: c.textMuted, height: 1.45),
                ),
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: BotonesPie(
              secundario: _guardada ? 'Guardada ✓' : 'Guardar receta',
              principal: 'Comer 1 ración',
              onSecundario: vacia ? null : () => _guardar(total, racG),
              onPrincipal: vacia ? null : () => _comerUnaRacion(total, racG),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hoja para escribir la receta con las palabras de siempre.
class _HojaDescribir extends StatefulWidget {
  const _HojaDescribir();

  @override
  State<_HojaDescribir> createState() => _HojaDescribirState();
}

class _HojaDescribirState extends State<_HojaDescribir> {
  final _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(color: c.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Escribe tu receta', style: NeuText.outfit(19, color: c.text)),
            const SizedBox(height: 6),
            Text(
              'Con tus palabras y medidas caseras: «1 libra de carne molida, 1 cebolla, 2 cucharadas de aceite».',
              style: NeuText.sans(13, color: c.textMuted, height: 1.4),
            ),
            const SizedBox(height: 14),
            NeuTextField(
              key: const Key('textoReceta'),
              controller: _texto,
              hint: 'Ingredientes y cantidades',
              height: 130,
              maxLines: 5,
              autofocus: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            NeuButton(
              key: const Key('calcularReceta'),
              label: 'Calcular',
              height: 54,
              radius: 18,
              fontSize: 15,
              onPressed: _texto.text.trim().length < 3 ? null : () => Navigator.of(context).pop(_texto.text.trim()),
            ),
          ],
        ),
      ),
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro({required this.letra, required this.color, required this.valor});

  final String letra;
  final Color color;
  final double valor;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Text.rich(
      TextSpan(
        style: NeuText.sans(13, color: c.text),
        children: [
          TextSpan(text: letra, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          TextSpan(text: ' ${valor < 10 ? valor.toStringAsFixed(1) : valor.round()} g'),
        ],
      ),
    );
  }
}
