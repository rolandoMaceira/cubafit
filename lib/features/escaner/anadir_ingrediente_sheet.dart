import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/catalogo_repository.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import 'plato_screen.dart' show r1;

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

/// Hoja para elegir un alimento del catálogo y sumarlo a un plato ya
/// escaneado. Devuelve el elegido, o nulo si se cancela.
Future<Alimento?> elegirAlimento(BuildContext context) => showModalBottomSheet<Alimento>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => const _HojaElegirAlimento(),
);

class _HojaElegirAlimento extends StatefulWidget {
  const _HojaElegirAlimento();

  @override
  State<_HojaElegirAlimento> createState() => _HojaElegirAlimentoState();
}

class _HojaElegirAlimentoState extends State<_HojaElegirAlimento> {
  final _q = TextEditingController();
  late final Future<List<Alimento>> _todos = _cargar();

  Future<List<Alimento>> _cargar() async {
    final cat = CatalogoScope.of(context);
    final (platos, ingredientes, propios) = await (
      cat.platos(),
      cat.ingredientes(),
      cat.propios().catchError((Object _) => <Alimento>[]),
    ).wait;
    return [...propios, ...platos, ...ingredientes];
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

  List<Alimento> _filtrados(List<Alimento> todos) {
    final q = _normal(_q.text.trim());
    if (q.isEmpty) return todos.take(30).toList();
    return todos.where((a) => _normal(a.nombre).contains(q)).take(30).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.85,
        decoration: BoxDecoration(color: c.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Añadir ingrediente', style: NeuText.outfit(17, color: c.text)),
            const SizedBox(height: 14),
            NeuTextField(
              controller: _q,
              hint: 'Busca un alimento',
              autofocus: true,
              height: 50,
              leading: Padding(
                padding: const EdgeInsets.only(left: 2),
                child: NeuIcon(Ico.search, size: 18, color: c.textMuted),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: FutureBuilder<List<Alimento>>(
                future: _todos,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return Center(child: CircularProgressIndicator(color: c.accent));
                  }
                  if (snap.hasError) {
                    return Center(
                      child: Text('No pudimos cargar los alimentos.', style: NeuText.sans(14, color: c.textMuted)),
                    );
                  }
                  final lista = _filtrados(snap.data!);
                  if (lista.isEmpty) {
                    return Center(
                      child: Text('No encontramos nada con ese nombre.', style: NeuText.sans(14, color: c.textMuted)),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: lista.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final a = lista[i];
                      final n = a.por100g.paraGramos(a.porcionTipicaG);
                      return Semantics(
                        button: true,
                        label: 'Añadir ${a.nombre}',
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(a),
                          child: NeuBox.raised(
                            context,
                            n: 5,
                            radius: 18,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(a.nombre, style: NeuText.sans(15, weight: FontWeight.w600, color: c.text)),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${context.unidades.comida(a.porcionTipicaG)} · P ${r1(n.proteina)} · '
                                        'C ${r1(n.carb)} · G ${r1(n.grasa)}',
                                        style: NeuText.sans(12, color: c.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                NeuIcon(Ico.plus, size: 18, stroke: 2.4, color: c.accent),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
