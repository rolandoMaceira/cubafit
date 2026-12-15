import '../../data/diario_store.dart' show soloDia;
import '../../data/models.dart';

class ArticuloCompra {
  const ArticuloCompra({required this.id, required this.nombre, required this.cantidad, required this.uso});

  final String id;
  final String nombre;
  final String cantidad;

  /// «3 cenas», «Desayunos».
  final String uso;
}

class GrupoCompra {
  const GrupoCompra({required this.titulo, required this.articulos});

  final String titulo;
  final List<ArticuloCompra> articulos;
}

const _gruposOrden = ['Proteínas', 'Frutas y verduras', 'Despensa'];

/// A qué grupo de la compra pertenece cada categoría del catálogo.
String _grupoDeCategoria(String categoria) => switch (categoria) {
  'Carnes' || 'Pescados' || 'Huevos' || 'Embutidos' || 'Legumbres' || 'Vegetariano' || 'Suplementos' || 'Plato' =>
    'Proteínas',
  'Vegetales' || 'Viandas' || 'Frutas' => 'Frutas y verduras',
  _ => 'Despensa',
};

String _formatearCantidad(double gramos) {
  if (gramos >= 1000) {
    final kg = gramos / 1000;
    return kg == kg.roundToDouble() ? '${kg.round()} kg' : '${kg.toStringAsFixed(1)} kg';
  }
  return '${gramos.round()} g';
}

/// Los ingredientes que más se repiten en los últimos [dias] (por defecto
/// 2 semanas), agrupados como en la compra real. No es un plan de comidas
/// (la app aún no tiene uno): es lo que de verdad has estado comiendo, para
/// que no te falte la próxima semana.
List<GrupoCompra> listaDeCompra({
  required List<Registro> historial,
  required Map<String, String> categoriaPorAlimento,
  required DateTime hoy,
  int dias = 14,
  int maxArticulos = 14,
}) {
  final desde = soloDia(hoy).subtract(Duration(days: dias - 1));
  final porAlimento = <String, List<Registro>>{};
  for (final r in historial) {
    final d = soloDia(r.fecha);
    if (d.isBefore(desde) || d.isAfter(soloDia(hoy))) continue;
    (porAlimento[r.alimentoId] ??= []).add(r);
  }

  final candidatos = porAlimento.entries
      .where((e) => {for (final r in e.value) soloDia(r.fecha)}.length >= 2)
      .toList()
    ..sort((a, b) {
      final diasA = {for (final r in a.value) soloDia(r.fecha)}.length;
      final diasB = {for (final r in b.value) soloDia(r.fecha)}.length;
      return diasB != diasA ? diasB - diasA : b.value.length.compareTo(a.value.length);
    });

  final porGrupo = {for (final g in _gruposOrden) g: <ArticuloCompra>[]};
  for (final e in candidatos.take(maxArticulos)) {
    final regs = e.value;
    final grupo = _grupoDeCategoria(categoriaPorAlimento[e.key] ?? '');
    final porComida = <Comida, int>{};
    for (final r in regs) {
      porComida[r.comida] = (porComida[r.comida] ?? 0) + 1;
    }
    final comidaTop = (porComida.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
    final diasUsado = {for (final r in regs) soloDia(r.fecha)}.length;
    final totalG = regs.fold(0.0, (a, r) => a + r.gramos);
    porGrupo[grupo]!.add(
      ArticuloCompra(
        id: e.key,
        nombre: regs.first.nombre,
        cantidad: _formatearCantidad(totalG),
        uso: '$diasUsado ${comidaTop.etiqueta.toLowerCase()}${diasUsado == 1 ? '' : 's'}',
      ),
    );
  }

  return [for (final g in _gruposOrden) if (porGrupo[g]!.isNotEmpty) GrupoCompra(titulo: g, articulos: porGrupo[g]!)];
}
