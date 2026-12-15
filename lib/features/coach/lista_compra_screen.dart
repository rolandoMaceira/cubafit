import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../../core/fechas.dart';
import '../../data/catalogo_repository.dart';
import '../../data/cuenta.dart';
import '../../data/diario_store.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'lista_compra_logica.dart';

/// 39 · Lista de la compra.
class ListaCompraScreen extends StatefulWidget {
  const ListaCompraScreen({super.key, required this.semana});

  /// Lunes de la semana del coach: la compra es para los 7 días siguientes,
  /// y esa fecha también marca cuándo se olvidan las casillas marcadas.
  final DateTime semana;

  @override
  State<ListaCompraScreen> createState() => _ListaCompraScreenState();
}

class _ListaCompraScreenState extends State<ListaCompraScreen> {
  late final Future<List<GrupoCompra>> _grupos = _cargar();

  Future<List<GrupoCompra>> _cargar() async {
    final cat = CatalogoScope.of(context);
    final store = DiarioScope.of(context);
    final (platos, ingredientes, propios) = await (
      cat.platos(),
      cat.ingredientes(),
      cat.propios().catchError((Object _) => <Alimento>[]),
    ).wait;
    final categorias = {for (final a in [...platos, ...ingredientes, ...propios]) a.id: a.categoria};
    return listaDeCompra(historial: store.historial, categoriaPorAlimento: categorias, hoy: store.dia);
  }

  String _idArticulo(String id) => 'compra:${claveFecha(widget.semana)}:$id';
  String _idExtra(String texto) => 'compra:${claveFecha(widget.semana)}:extra:$texto';

  Future<void> _anadir() async {
    final texto = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _HojaAnadirArticulo(),
    );
    if (texto == null || texto.isEmpty || !mounted) return;
    CuentaScope.read(context).anadirCompraExtra(texto);
  }

  Future<void> _compartir() async {
    final grupos = await _grupos;
    if (!mounted) return;
    final extra = CuentaScope.read(context).compraExtra;
    final texto = StringBuffer('Lista de la compra');
    for (final g in grupos) {
      texto
        ..writeln()
        ..writeln('${g.titulo}:')
        ..writeAll(g.articulos.map((a) => '- ${a.nombre} (${a.cantidad})'), '\n');
    }
    if (extra.isNotEmpty) {
      texto
        ..writeln()
        ..writeln('Añadidos por ti:')
        ..writeAll(extra.map((t) => '- $t'), '\n');
    }
    await Clipboard.setData(ClipboardData(text: texto.toString().trim()));
    if (mounted) avisar(context, 'Lista copiada. Pégala donde quieras compartirla.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final cuenta = CuentaScope.of(context);
    final desde = widget.semana.add(const Duration(days: 7));
    final hasta = widget.semana.add(const Duration(days: 13));

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 14),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al coach'),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Lista de la compra', style: NeuText.outfit(19, color: c.text)),
                      ),
                      const SizedBox(height: 1),
                      Text(rangoDias(desde, hasta), style: NeuText.sans(12, color: c.textMuted)),
                    ],
                  ),
                ),
                NeuIconButton(
                  icon: Ico.share,
                  label: 'Compartir lista',
                  color: c.accent,
                  onPressed: _compartir,
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<GrupoCompra>>(
              future: _grupos,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return Center(child: CircularProgressIndicator(color: c.accent));
                }
                final grupos = snap.data ?? const [];
                final extra = cuenta.compraExtra;
                final baseTotal = grupos.fold(0, (a, g) => a + g.articulos.length);
                final baseHechos = grupos.fold(
                  0,
                  (a, g) => a + g.articulos.where((it) => cuenta.marcados.contains(_idArticulo(it.id))).length,
                );
                final total = baseTotal + extra.length;
                final hechos = baseHechos + extra.where((t) => cuenta.marcados.contains(_idExtra(t))).length;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
                  children: [
                    NeuBox.inset(
                      context,
                      n: 4,
                      radius: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Según lo que más repites en las últimas 2 semanas',
                                  style: NeuText.sans(13, color: c.textMuted),
                                ),
                              ),
                              if (total > 0)
                                Text(
                                  '$hechos de $total',
                                  style: NeuText.sans(13, weight: FontWeight.w700, color: c.text),
                                ),
                            ],
                          ),
                          if (total > 0) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: hechos / total,
                                minHeight: 8,
                                backgroundColor: c.divider,
                                color: c.accent,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (grupos.isEmpty && extra.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Registra tus comidas un par de semanas y aquí verás lo que sueles necesitar comprar.',
                          textAlign: TextAlign.center,
                          style: NeuText.sans(14, color: c.textMuted, height: 1.45),
                        ),
                      ),
                    for (final g in grupos) ...[
                      _Grupo(
                        titulo: g.titulo,
                        cuenta: '${g.articulos.where((it) => cuenta.marcados.contains(_idArticulo(it.id))).length} '
                            'de ${g.articulos.length}',
                        children: [
                          for (final (i, it) in g.articulos.indexed)
                            NeuCheckRow(
                              label: it.nombre,
                              subtitle: it.uso,
                              trailing: it.cantidad,
                              checked: cuenta.marcados.contains(_idArticulo(it.id)),
                              onToggle: () => cuenta.alternarMarcado(_idArticulo(it.id)),
                              divider: i < g.articulos.length - 1,
                              tachar: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (extra.isNotEmpty)
                      _Grupo(
                        titulo: 'Añadidos por ti',
                        cuenta: '${extra.where((t) => cuenta.marcados.contains(_idExtra(t))).length} de ${extra.length}',
                        children: [
                          for (final (i, t) in extra.indexed)
                            NeuCheckRow(
                              label: t,
                              checked: cuenta.marcados.contains(_idExtra(t)),
                              onToggle: () => cuenta.alternarMarcado(_idExtra(t)),
                              divider: i < extra.length - 1,
                              tachar: true,
                            ),
                        ],
                      ),
                    const SizedBox(height: 14),
                    Text(
                      'No incluimos lo que ya tienes en casa (aceite de oliva, sal y especias).',
                      style: NeuText.sans(12, color: c.textMuted, height: 1.45),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: Semantics(
              button: true,
              child: GestureDetector(
                onTap: _anadir,
                child: NeuBox.raised(
                  context,
                  n: 5,
                  height: 56,
                  radius: 18,
                  alignment: Alignment.center,
                  child: Text('+ Añadir artículo', style: NeuText.sans(15, weight: FontWeight.w600, color: c.text)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Grupo extends StatelessWidget {
  const _Grupo({required this.titulo, required this.cuenta, required this.children});

  final String titulo;
  final String cuenta;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(titulo, style: NeuText.outfit(16, color: c.text)),
            ),
            Text(cuenta, style: NeuText.sans(12, color: c.textMuted)),
          ],
        ),
        const SizedBox(height: 8),
        NeuCard(padding: const EdgeInsets.symmetric(horizontal: 14), child: Column(children: children)),
      ],
    );
  }
}

class _HojaAnadirArticulo extends StatefulWidget {
  const _HojaAnadirArticulo();

  @override
  State<_HojaAnadirArticulo> createState() => _HojaAnadirArticuloState();
}

class _HojaAnadirArticuloState extends State<_HojaAnadirArticulo> {
  final _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _guardar() {
    final t = _texto.text.trim();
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
            Text('Añadir artículo', style: NeuText.outfit(17, color: c.text)),
            const SizedBox(height: 14),
            NeuTextField(
              controller: _texto,
              hint: 'Por ejemplo, aguacates',
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _guardar(),
            ),
            const SizedBox(height: 16),
            NeuButton(label: 'Añadir', onPressed: _guardar),
          ],
        ),
      ),
    );
  }
}
