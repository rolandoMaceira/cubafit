import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../core/unidades.dart';
import '../../data/catalogo_repository.dart';
import '../../data/cuenta.dart';
import '../../data/diario_store.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../carta/carta_screen.dart';
import '../escaner/anadir_al_diario.dart';
import '../escaner/escaneo.dart';
import '../escaner/ficha_alimento.dart';
import '../escaner/plato_screen.dart' show r1;
import '../escaner/scanner_screen.dart';
import '../onboarding/onboarding_widgets.dart';
import 'crear_alimento_screen.dart';
import 'receta_screen.dart';

/// Chips del diseño más «Platos», que es el corazón de la base cubana.
/// Cada chip agrupa categorías de la base de datos.
const _chips = <String, Set<String>>{
  'Todos': {},
  'Favoritos': {},
  'Platos': {'Plato'},
  'Proteínas': {'Carnes', 'Pescados', 'Huevos', 'Embutidos', 'Legumbres', 'Vegetariano', 'Suplementos'},
  'Verduras': {'Vegetales', 'Viandas'},
  'Frutas': {'Frutas'},
  'Cereales': {'Granos'},
  'Lácteos': {'Lacteos'},
  'Frutos secos': {'Frutos secos', 'Semillas'},
  'Mis alimentos': {'Propio'},
};

String _normal(String t) {
  const de = 'áéíóúüñ';
  const a = 'aeiouun';
  final b = StringBuffer();
  for (final ch in t.toLowerCase().split('')) {
    final i = de.indexOf(ch);
    b.write(i < 0 ? ch : a[i]);
  }
  return b.toString();
}

/// 17 · Buscar alimentos.
class BuscarScreen extends StatefulWidget {
  const BuscarScreen({super.key, required this.comida, this.fecha, this.seleccionInicial = const {}});

  final Comida comida;

  /// Ids ya marcados al abrir (vistas previas).
  final Set<String> seleccionInicial;

  /// Día que se muestra bajo el título (por defecto, hoy).
  final DateTime? fecha;

  @override
  State<BuscarScreen> createState() => _BuscarScreenState();
}

class _BuscarScreenState extends State<BuscarScreen> {
  final _q = TextEditingController();
  String _chip = 'Todos';
  final _elegidos = <String, Alimento>{};
  late Future<List<Alimento>> _todos = _cargar();

  Future<List<Alimento>> _cargar() async {
    final cat = CatalogoScope.of(context);
    final (platos, ingredientes, propios) = await (
      cat.platos(),
      cat.ingredientes(),
      cat.propios().catchError((Object _) => <Alimento>[]),
    ).wait;
    final todos = [...propios, ...platos, ...ingredientes];
    final marcados = todos.where((a) => widget.seleccionInicial.contains(a.id) && !_elegidos.containsKey(a.id));
    if (marcados.isNotEmpty && mounted) setState(() => _elegidos.addAll({for (final a in marcados) a.id: a}));
    return todos;
  }

  @override
  void initState() {
    super.initState();
    _q.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  /// Lo último que registró el usuario y está en la base, sin repetir.
  List<Alimento> _recientes(List<Alimento> todos) {
    final porId = {for (final a in todos) a.id: a};
    final vistos = <String>{};
    final out = <Alimento>[];
    for (final r in DiarioScope.of(context).historial.reversed) {
      final a = porId[r.alimentoId];
      if (a != null && vistos.add(a.id)) out.add(a);
      if (out.length == 8) break;
    }
    return out;
  }

  (String, List<Alimento>) _lista(List<Alimento> todos) {
    final q = _normal(_q.text.trim());
    final grupo = _chips[_chip]!;
    final enChip = _chip == 'Favoritos'
        ? todos.where((a) => CuentaScope.of(context).favoritos.contains(a.id)).toList()
        : (grupo.isEmpty ? todos : todos.where((a) => grupo.contains(a.categoria)).toList());
    if (q.isNotEmpty) {
      final hallados = enChip.where((a) => _normal(a.nombre).contains(q)).toList()
        ..sort((a, b) {
          // Primero los que empiezan por lo escrito.
          final pa = _normal(a.nombre).startsWith(q) ? 0 : 1, pb = _normal(b.nombre).startsWith(q) ? 0 : 1;
          return pa != pb ? pa - pb : a.nombre.compareTo(b.nombre);
        });
      return ('Resultados', hallados.take(60).toList());
    }
    if (_chip != 'Todos') return (_chip, enChip);
    final recientes = _recientes(todos);
    if (recientes.isNotEmpty) return ('Recientes', recientes);
    return ('Platos cubanos', todos.where((a) => a.tipo == TipoAlimento.plato).take(12).toList());
  }

  IngredienteDetectado _comoIngrediente(Alimento a, [double? gramos]) => IngredienteDetectado(
    nombre: a.nombre,
    categoria: a.categoria.toUpperCase(),
    gramos: gramos ?? a.porcionTipicaG,
    por100g: a.por100g,
  );

  void _alternar(Alimento a) => setState(() {
    if (_elegidos.remove(a.id) == null) _elegidos[a.id] = a;
  });

  void _anadirElegidos() {
    final lista = _elegidos.values.toList();
    anadirAlDiario(
      context,
      [for (final a in lista) _comoIngrediente(a)],
      comida: widget.comida,
      ids: [for (final a in lista) a.id],
      nombre: lista.length == 1 ? null : '${lista.length} alimentos',
    );
  }

  void _abrirFicha(Alimento a) {
    final cuenta = CuentaScope.read(context);
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => FichaAlimento(
          compacta: true,
          titulo: 'Alimento',
          backLabel: 'Volver a la búsqueda',
          ingrediente: _comoIngrediente(a),
          segundoChip: switch (a.tipo) {
            TipoAlimento.plato => 'Plato',
            TipoAlimento.ingrediente => 'Ingrediente',
            TipoAlimento.propio => 'Creado por ti',
          },
          descripcion: a.tipo == TipoAlimento.propio && a.fuente != null
              ? '${a.fuente} · porción de ${context.unidades.comida(a.porcionTipicaG)}'
              : 'Porción típica · ${context.unidades.comida(a.porcionTipicaG)}',
          secundario: 'Cancelar',
          principal: anadirA(widget.comida),
          onSecundario: (_) => Navigator.of(context).maybePop(),
          onPrincipal: (i) => anadirAlDiario(context, [i], comida: widget.comida, ids: [a.id]),
          favoritoInicial: cuenta.favoritos.contains(a.id),
          onFavorito: () => cuenta.alternarFavorito(a.id),
        ),
      ),
    );
  }

  Future<void> _crear() async {
    final nuevo = await Navigator.of(context).push<Alimento>(
      CupertinoPageRoute(
        builder: (_) => CrearAlimentoScreen(inicial: DatosAlimento(nombre: _q.text.trim())),
      ),
    );
    if (nuevo == null || !mounted) return;
    setState(() {
      _todos = _cargar();
      _elegidos[nuevo.id] = nuevo;
      _q.clear();
      _chip = 'Mis alimentos';
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final fecha = widget.fecha ?? DiarioScope.of(context).dia;
    final kcal = _elegidos.values.fold(0.0, (s, a) => s + a.por100g.paraGramos(a.porcionTipicaG).kcal);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const NeuBackButton(label: 'Volver al diario'),
                    Expanded(
                      child: Column(
                        children: [
                          Semantics(
                            header: true,
                            child: Text('Añadir a ${widget.comida.etiqueta}', style: NeuText.outfit(19, color: c.text)),
                          ),
                          const SizedBox(height: 1),
                          Text(fechaCorta(fecha), style: NeuText.sans(12, color: c.textMuted)),
                        ],
                      ),
                    ),
                    NeuIconButton(
                      icon: Ico.scan,
                      label: 'Escanear con la cámara',
                      stroke: 1.9,
                      color: c.accent,
                      onPressed: () =>
                          Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => const ScannerScreen())),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                NeuTextField(
                  controller: _q,
                  hint: 'Busca un alimento o marca',
                  height: 54,
                  radius: 18,
                  depth: 5,
                  textInputAction: TextInputAction.search,
                  leading: Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: NeuIcon(Ico.search, size: 20, color: c.textMuted),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          // Los chips llegan hasta el borde de la pantalla (margin: 0 -24px).
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
              children: [
                for (final (i, chip) in _chips.keys.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  _Chip(texto: chip, on: chip == _chip, onTap: () => setState(() => _chip = chip)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<Alimento>>(
              future: _todos,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return Center(child: CircularProgressIndicator(color: c.accent));
                }
                if (snap.hasError) {
                  return _Mensaje(
                    titulo: 'No pudimos cargar los alimentos',
                    texto: 'Revisa tu conexión e inténtalo de nuevo.',
                    boton: 'Reintentar',
                    onBoton: () => setState(() => _todos = _cargar()),
                  );
                }
                final (titulo, lista) = _lista(snap.data!);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _Atajo(
                            icono: Ico.basket,
                            texto: 'Receta casera',
                            onTap: () => Navigator.of(context).push(
                              CupertinoPageRoute<void>(builder: (_) => RecetaScreen(comida: widget.comida)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Atajo(
                            icono: Ico.menu,
                            texto: 'Carta de restaurante',
                            onTap: () => Navigator.of(context).push(
                              CupertinoPageRoute<void>(
                                builder: (_) => CartaEntradaScreen(
                                  queda: quedaDelDia(DiarioScope.of(context)),
                                  comida: widget.comida,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(titulo, style: NeuText.outfit(16, color: c.text)),
                        ),
                        Text(
                          '${context.unidades.unidadEnergia} por porción',
                          style: NeuText.sans(12, color: c.textMuted),
                        ),
                      ],
                    ),
                    for (final a in lista) ...[
                      const SizedBox(height: 12),
                      _Fila(
                        alimento: a,
                        on: _elegidos.containsKey(a.id),
                        onToggle: () => _alternar(a),
                        onTap: () => _abrirFicha(a),
                      ),
                    ],
                    if (lista.isEmpty) ...[
                      const SizedBox(height: 12),
                      _Vacio(consulta: _q.text.trim(), onCrear: _crear),
                    ],
                  ],
                );
              },
            ),
          ),
          if (_elegidos.isNotEmpty)
            NeuBottomBar(
              padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _elegidos.length == 1
                              ? '1 alimento seleccionado'
                              : '${_elegidos.length} alimentos seleccionados',
                          style: NeuText.sans(13, color: c.textMuted),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          context.unidades.energia(kcal),
                          style: NeuText.outfit(20, weight: FontWeight.w700, color: c.text),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  IntrinsicWidth(
                    child: NeuButton(
                      label: 'Añadir a ${widget.comida.etiqueta}',
                      height: 56,
                      radius: 18,
                      fontSize: 15,
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      onPressed: _anadirElegidos,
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

class _Chip extends StatelessWidget {
  const _Chip({required this.texto, required this.on, required this.onTap});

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
          height: 38,
          radius: 13,
          color: c.bg,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shadows: on ? null : Neu.raised(c, 4),
          insetShadows: on ? Neu.inset(c, 3) : null,
          alignment: Alignment.center,
          child: Text(
            texto,
            style: NeuText.sans(13, weight: FontWeight.w600, color: on ? c.accent : c.textSoft),
          ),
        ),
      ),
    );
  }
}

class _Atajo extends StatelessWidget {
  const _Atajo({required this.icono, required this.texto, required this.onTap});

  final String icono;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: NeuBox.raised(
          context,
          n: 5,
          height: 64,
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              NeuIconWell(icon: icono, color: c.accent, size: 36, radius: 12, iconSize: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  texto,
                  style: NeuText.sans(13, weight: FontWeight.w600, color: c.text, height: 1.25),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.alimento, required this.on, required this.onToggle, required this.onTap});

  final Alimento alimento;
  final bool on;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final a = alimento;
    final n = a.por100g.paraGramos(a.porcionTipicaG);
    final porcion = a.fuente != null && a.tipo == TipoAlimento.propio
        ? '${a.fuente} · ${context.unidades.comida(a.porcionTipicaG)}'
        : context.unidades.comida(a.porcionTipicaG);
    return NeuBox.raised(
      context,
      n: 5,
      radius: 18,
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: 'Ver ${a.nombre}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.nombre,
                      style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$porcion · P ${r1(n.proteina)} · C ${r1(n.carb)} · G ${r1(n.grasa)}',
                      style: NeuText.sans(12, color: c.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(context.unidades.valorEnergia(n.kcal), style: NeuText.outfit(15, color: c.text)),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            toggled: on,
            label: '${on ? 'Quitar' : 'Añadir'} ${a.nombre}',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onToggle,
              child: NeuBox(
                width: 42,
                height: 42,
                radius: 14,
                color: on ? c.accent : c.bg,
                shadows: on ? null : Neu.raised(c, 3),
                insetShadows: on ? const [NeuShadow(2, 2, 5, Color(0x2E000000))] : null,
                alignment: Alignment.center,
                child: on
                    ? NeuIcon(Ico.check, size: 18, stroke: 2.6, color: c.onAccent)
                    : NeuIcon(Ico.plus, size: 18, stroke: 2.4, color: c.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.consulta, required this.onCrear});

  final String consulta;
  final VoidCallback onCrear;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      inset: true,
      depth: 5,
      radius: 22,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            consulta.isEmpty ? 'Aún no hay alimentos aquí' : 'No encontramos “$consulta”',
            textAlign: TextAlign.center,
            style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
          ),
          const SizedBox(height: 12),
          Text(
            'Prueba con otro nombre, escanea el código de barras o crea el alimento tú mismo.',
            textAlign: TextAlign.center,
            style: NeuText.sans(13, color: c.textMuted, height: 1.45),
          ),
          const SizedBox(height: 12),
          Semantics(
            button: true,
            child: GestureDetector(
              onTap: onCrear,
              child: NeuBox.raised(
                context,
                n: 4,
                height: 46,
                radius: 15,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Crear alimento',
                      style: NeuText.sans(14, weight: FontWeight.w600, color: c.accent),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje({required this.titulo, required this.texto, required this.boton, required this.onBoton});

  final String titulo;
  final String texto;
  final String boton;
  final VoidCallback onBoton;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: NeuText.outfit(17, color: c.text),
            ),
            const SizedBox(height: 8),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: NeuText.sans(14, color: c.textMuted),
            ),
            const SizedBox(height: 16),
            NeuButton.secondary(label: boton, onPressed: onBoton),
          ],
        ),
      ),
    );
  }
}
