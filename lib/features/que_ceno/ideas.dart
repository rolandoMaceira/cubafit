import 'dart:math' as math;

import '../../core/fechas.dart';
import '../../data/diario_store.dart' show soloDia;
import '../../data/models.dart';
import '../shell/vistas.dart' show resumirNombres;

/// Una propuesta para la cena: un plato de la base o algo que ya comiste.
class IdeaCena {
  const IdeaCena({
    required this.id,
    required this.nombre,
    required this.meta,
    required this.componentes,
    required this.encaje,
    required this.porque,
    this.vegetariano = false,
  });

  final String id;
  final String nombre;

  /// «Como tu cena del miércoles», «Plato cubano».
  final String meta;

  /// (id del alimento, nombre, gramos, nutrientes) de cada parte.
  final List<({String alimentoId, String nombre, double gramos, Nutrientes nutrientes})> componentes;

  /// De 0 a 100.
  final int encaje;
  final String porque;
  final bool vegetariano;

  Nutrientes get total => componentes.fold(Nutrientes.cero, (a, c) => a + c.nutrientes);
}

const _dias = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];

/// Cuánto encaja [x] con lo que queda del día: pesa más la energía y la
/// proteína, que es lo que más cuesta completar.
int encaje(Nutrientes x, Nutrientes queda) {
  double rel(double a, double b, double minimo) => (a - b).abs() / math.max(b, minimo);
  final error =
      rel(x.kcal, queda.kcal, 150) * 40 +
      rel(x.proteina, queda.proteina, 20) * 35 +
      rel(x.carb, queda.carb, 20) * 15 +
      rel(x.grasa, queda.grasa, 10) * 10;
  return (100 - error).round().clamp(35, 99);
}

/// «Cubre toda la proteína que te falta y deja margen de calorías.»
String porqueIdea(Nutrientes x, Nutrientes queda, {bool repetida = false}) {
  String? proteina;
  if (queda.proteina > 5) {
    proteina = x.proteina >= queda.proteina * 0.9
        ? 'Cubre toda la proteína que te falta'
        : 'Te quedarías a ${(queda.proteina - x.proteina).round()} g de tu meta de proteína';
  }
  final exceso = x.kcal - queda.kcal;
  final energia = exceso > 50
      ? 'te pasarías ${miles(exceso)} kcal'
      : (exceso < -250 ? 'te sobrarían calorías para un postre' : 'deja margen de calorías');
  var texto = proteina == null
      ? '${energia[0].toUpperCase()}${energia.substring(1)}'
      : '$proteina${energia.startsWith('deja') ? ' y' : ';'} $energia';
  if (repetida) texto += ', pero repetirías comida';
  return '$texto.';
}

/// Ideas ordenadas por encaje: platos de la base (a su porción típica) y
/// las comidas que el usuario ya hizo en las últimas tres semanas.
List<IdeaCena> ideasCena({
  required List<Alimento> platos,
  required List<Registro> historial,
  required Nutrientes queda,
  required DateTime ahora,
  Set<String> vegetarianos = const {},
}) {
  final hoy = soloDia(ahora);
  final ideas = <IdeaCena>[];
  final vistos = <String>{};

  // Comidas propias: se agrupan los registros de un mismo día y comida.
  final grupos = <(DateTime, Comida), List<Registro>>{};
  for (final r in historial.where((r) => !r.fecha.isBefore(hoy.subtract(const Duration(days: 21))))) {
    if (r.comida == Comida.desayuno || r.comida == Comida.merienda) continue;
    (grupos[(soloDia(r.fecha), r.comida)] ??= []).add(r);
  }
  final ordenados = grupos.entries.toList()..sort((a, b) => b.key.$1.compareTo(a.key.$1));
  for (final g in ordenados) {
    final nombre = resumirNombres([for (final r in g.value) r.nombre]);
    if (!vistos.add(nombre.toLowerCase())) continue;
    final (dia, comida) = g.key;
    final esHoy = dia == hoy;
    final quien = comida == Comida.cena ? 'cena' : 'almuerzo';
    final comps = [
      for (final r in g.value) (alimentoId: r.alimentoId, nombre: r.nombre, gramos: r.gramos, nutrientes: r.nutrientes),
    ];
    final total = comps.fold(Nutrientes.cero, (a, c) => a + c.nutrientes);
    ideas.add(
      IdeaCena(
        id: 'propia:${dia.toIso8601String()}:${comida.name}',
        nombre: nombre,
        meta: esHoy ? 'Tu $quien de hoy' : 'Como tu $quien del ${_dias[dia.weekday - 1]}',
        componentes: comps,
        encaje: encaje(total, queda) - (esHoy ? 5 : 0),
        porque: porqueIdea(total, queda, repetida: esHoy),
      ),
    );
  }

  for (final p in platos) {
    if (!vistos.add(p.nombre.toLowerCase())) continue;
    final n = p.por100g.paraGramos(p.porcionTipicaG);
    final veg = vegetarianos.contains(p.id);
    ideas.add(
      IdeaCena(
        id: p.id,
        nombre: p.nombre,
        meta: veg ? 'Vegetariano · ${p.porcionTipicaG.round()} g' : 'Plato cubano · ${p.porcionTipicaG.round()} g',
        componentes: [(alimentoId: p.id, nombre: p.nombre, gramos: p.porcionTipicaG, nutrientes: n)],
        encaje: encaje(n, queda),
        porque: porqueIdea(n, queda),
        vegetariano: veg,
      ),
    );
  }

  ideas.sort((a, b) => b.encaje.compareTo(a.encaje));
  return ideas;
}
