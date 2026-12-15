import 'dart:math' as math;

import '../../data/models.dart';
import '../onboarding/plan.dart';

/// Etiquetas de un ingrediente para poder filtrar el menú según lo que la
/// persona no come o no consigue.
enum Etiq { res, cerdo, pollo, pescado, marisco, huevo, lacteo, gluten, frutoSeco, legumbre, dificil }

/// Ingrediente con sus valores por 100 g (cifras aproximadas, cocinado).
class Ing100 {
  const Ing100(this.nombre, this.kcal, this.p, this.c, this.g, [this.etiquetas = const {}]);

  final String nombre;
  final double kcal, p, c, g;
  final Set<Etiq> etiquetas;
}

const _arroz = Ing100('Arroz blanco', 130, 2.7, 28, 0.3);
const _congri = Ing100('Congrí', 140, 5, 25, 2, {Etiq.legumbre});
const _frijoles = Ing100('Frijoles negros', 132, 8.9, 23.7, 0.5, {Etiq.legumbre});
const _lentejas = Ing100('Lentejas', 116, 9, 20, 0.4, {Etiq.legumbre});
const _garbanzos = Ing100('Garbanzos', 164, 8.9, 27, 2.6, {Etiq.legumbre});
const _chicharos = Ing100('Chícharos (potaje)', 118, 8, 21, 0.5, {Etiq.legumbre});
const _pollo = Ing100('Pechuga de pollo a la plancha', 165, 31, 0, 3.6, {Etiq.pollo});
const _polloGuisado = Ing100('Pollo guisado (fricasé)', 150, 22, 3, 5.5, {Etiq.pollo});
const _res = Ing100('Res deshebrada (ropa vieja)', 180, 22, 4, 8, {Etiq.res});
const _picadillo = Ing100('Picadillo de res', 190, 17, 5, 11, {Etiq.res});
const _cerdo = Ing100('Cerdo magro asado', 190, 27, 0, 8, {Etiq.cerdo});
const _pescado = Ing100('Pescado a la plancha', 128, 26, 0, 2.7, {Etiq.pescado});
const _atun = Ing100('Atún al natural', 116, 26, 0, 1, {Etiq.pescado, Etiq.dificil});
const _camaron = Ing100('Camarones', 99, 24, 0.2, 0.3, {Etiq.marisco, Etiq.dificil});
const _huevo = Ing100('Huevo', 143, 12.6, 0.7, 9.5, {Etiq.huevo});
const _yuca = Ing100('Yuca hervida', 160, 1.4, 38, 0.3);
const _boniato = Ing100('Boniato hervido', 90, 2, 21, 0.2);
const _papa = Ing100('Papa hervida', 87, 1.9, 20, 0.1);
const _platano = Ing100('Plátano maduro al horno', 120, 1, 31, 0.2);
const _calabaza = Ing100('Calabaza', 26, 1, 6.5, 0.1);
const _ensalada = Ing100('Ensalada (lechuga, tomate, pepino)', 18, 1, 3.5, 0.2);
const _vegetales = Ing100('Vegetales salteados', 40, 2, 8, 0.3);
const _aguacate = Ing100('Aguacate', 160, 2, 9, 15);
const _aceite = Ing100('Aceite', 884, 0, 0, 100);
const _pan = Ing100('Pan', 270, 9, 53, 3, {Etiq.gluten});
const _panIntegral = Ing100('Pan integral', 250, 11, 43, 4, {Etiq.gluten, Etiq.dificil});
const _avena = Ing100('Avena en hojuelas', 380, 13, 67, 7, {Etiq.gluten, Etiq.dificil});
const _leche = Ing100('Leche descremada', 35, 3.4, 5, 0.1, {Etiq.lacteo});
const _yogurGriego = Ing100('Yogur griego natural', 59, 10, 3.6, 0.4, {Etiq.lacteo, Etiq.dificil});
const _queso = Ing100('Queso blanco', 260, 18, 3, 20, {Etiq.lacteo});
const _mani = Ing100('Maní', 567, 26, 16, 49, {Etiq.frutoSeco});
const _mantMani = Ing100('Mantequilla de maní', 588, 25, 20, 50, {Etiq.frutoSeco, Etiq.dificil});
const _banana = Ing100('Plátano fruta (banana)', 89, 1.1, 23, 0.3);
const _mango = Ing100('Mango', 60, 0.8, 15, 0.4);
const _papaya = Ing100('Papaya', 43, 0.5, 11, 0.3);
const _guayaba = Ing100('Guayaba', 68, 2.6, 14, 1);

/// Un ingrediente con su cantidad en gramos dentro de un plato.
class ParteBase {
  const ParteBase(this.ing, this.gramos);

  final Ing100 ing;
  final double gramos;
}

/// Un plato con las cantidades de una ración «base»; el plan la escala a las
/// calorías de cada persona.
class PlatoBase {
  const PlatoBase(this.nombre, this.partes, {this.preparacion});

  final String nombre;
  final List<ParteBase> partes;
  final String? preparacion;

  double get kcal => partes.fold(0.0, (s, p) => s + p.ing.kcal * p.gramos / 100);
  double get proteina => partes.fold(0.0, (s, p) => s + p.ing.p * p.gramos / 100);
  Set<Etiq> get etiquetas => {for (final p in partes) ...p.ing.etiquetas};
}

const _desayunos = [
  PlatoBase('Tostada con huevo y aguacate', [
    ParteBase(_pan, 60),
    ParteBase(_huevo, 100),
    ParteBase(_aguacate, 40),
    ParteBase(_papaya, 150),
  ]),
  PlatoBase('Avena con leche y plátano', [
    ParteBase(_avena, 50),
    ParteBase(_leche, 250),
    ParteBase(_banana, 100),
    ParteBase(_mani, 10),
  ]),
  PlatoBase('Yogur griego con mango y avena', [
    ParteBase(_yogurGriego, 200),
    ParteBase(_mango, 120),
    ParteBase(_avena, 30),
    ParteBase(_mani, 10),
  ]),
  PlatoBase('Huevos revueltos con boniato', [
    ParteBase(_huevo, 150),
    ParteBase(_boniato, 150),
    ParteBase(_ensalada, 80),
    ParteBase(_aceite, 5),
  ]),
  PlatoBase('Pan con queso, huevo y guayaba', [
    ParteBase(_pan, 70),
    ParteBase(_queso, 40),
    ParteBase(_huevo, 50),
    ParteBase(_guayaba, 150),
  ]),
  PlatoBase('Pan con tortilla y café con leche', [
    ParteBase(_pan, 70),
    ParteBase(_huevo, 100),
    ParteBase(_leche, 150),
    ParteBase(_aceite, 5),
  ]),
  PlatoBase('Boniato con huevo hervido y fruta', [
    ParteBase(_boniato, 200),
    ParteBase(_huevo, 100),
    ParteBase(_papaya, 150),
  ]),
  PlatoBase('Plátano maduro con huevo y queso', [
    ParteBase(_platano, 150),
    ParteBase(_huevo, 100),
    ParteBase(_queso, 30),
    ParteBase(_guayaba, 100),
  ]),
  PlatoBase('Boniato con maní y fruta', [
    ParteBase(_boniato, 220),
    ParteBase(_mani, 25),
    ParteBase(_mango, 150),
  ]),
  PlatoBase('Plátano maduro con maní y fruta', [
    ParteBase(_platano, 170),
    ParteBase(_mani, 25),
    ParteBase(_papaya, 150),
  ]),
];

const _almuerzos = [
  PlatoBase('Pollo a la plancha con arroz y frijoles', [
    ParteBase(_pollo, 150),
    ParteBase(_arroz, 150),
    ParteBase(_frijoles, 100),
    ParteBase(_ensalada, 120),
    ParteBase(_aceite, 8),
  ]),
  PlatoBase('Ropa vieja con congrí y ensalada', [
    ParteBase(_res, 150),
    ParteBase(_congri, 180),
    ParteBase(_ensalada, 150),
    ParteBase(_aceite, 5),
  ]),
  PlatoBase('Pescado con yuca y ensalada', [
    ParteBase(_pescado, 170),
    ParteBase(_yuca, 150),
    ParteBase(_ensalada, 150),
    ParteBase(_aceite, 8),
  ]),
  PlatoBase('Cerdo magro con arroz y plátano maduro', [
    ParteBase(_cerdo, 140),
    ParteBase(_arroz, 140),
    ParteBase(_platano, 100),
    ParteBase(_ensalada, 120),
  ]),
  PlatoBase('Lentejas con arroz, huevo y ensalada', [
    ParteBase(_lentejas, 200),
    ParteBase(_arroz, 120),
    ParteBase(_huevo, 50),
    ParteBase(_ensalada, 120),
    ParteBase(_aceite, 5),
  ]),
  PlatoBase('Garbanzos con pollo y vegetales', [
    ParteBase(_garbanzos, 150),
    ParteBase(_pollo, 120),
    ParteBase(_vegetales, 150),
    ParteBase(_aceite, 6),
  ]),
  PlatoBase('Picadillo de res con arroz y yuca', [
    ParteBase(_picadillo, 150),
    ParteBase(_arroz, 140),
    ParteBase(_yuca, 100),
    ParteBase(_ensalada, 100),
    ParteBase(_aceite, 5),
  ]),
  PlatoBase('Fricasé de pollo con arroz y yuca', [
    ParteBase(_polloGuisado, 160),
    ParteBase(_arroz, 130),
    ParteBase(_yuca, 100),
    ParteBase(_ensalada, 100),
  ]),
  PlatoBase('Frijoles negros con arroz y huevo frito', [
    ParteBase(_frijoles, 180),
    ParteBase(_arroz, 150),
    ParteBase(_huevo, 50),
    ParteBase(_ensalada, 120),
    ParteBase(_aceite, 8),
  ]),
  PlatoBase('Potaje de chícharos con arroz y ensalada', [
    ParteBase(_chicharos, 220),
    ParteBase(_arroz, 140),
    ParteBase(_ensalada, 150),
    ParteBase(_aceite, 8),
  ]),
  PlatoBase('Lentejas con yuca y vegetales', [
    ParteBase(_lentejas, 220),
    ParteBase(_yuca, 130),
    ParteBase(_vegetales, 150),
    ParteBase(_aceite, 6),
  ]),
  PlatoBase('Arroz con huevo, plátano y ensalada', [
    ParteBase(_arroz, 160),
    ParteBase(_huevo, 100),
    ParteBase(_platano, 100),
    ParteBase(_ensalada, 120),
    ParteBase(_aceite, 8),
  ]),
  PlatoBase('Pescado a la plancha con arroz y vegetales', [
    ParteBase(_pescado, 170),
    ParteBase(_arroz, 140),
    ParteBase(_vegetales, 150),
    ParteBase(_aceite, 6),
  ]),
];

const _meriendas = [
  PlatoBase('Yogur griego con papaya', [ParteBase(_yogurGriego, 170), ParteBase(_papaya, 150)]),
  PlatoBase('Maní y plátano', [ParteBase(_mani, 25), ParteBase(_banana, 110)]),
  PlatoBase('Tostada con mantequilla de maní', [
    ParteBase(_panIntegral, 40),
    ParteBase(_mantMani, 15),
    ParteBase(_banana, 60),
  ]),
  PlatoBase('Queso blanco con guayaba', [ParteBase(_queso, 40), ParteBase(_guayaba, 150)]),
  PlatoBase('Batido de leche, avena y mango', [ParteBase(_leche, 250), ParteBase(_avena, 25), ParteBase(_mango, 100)]),
  PlatoBase('Fruta y maní', [ParteBase(_mango, 150), ParteBase(_mani, 25)]),
  PlatoBase('Boniato hervido con maní', [ParteBase(_boniato, 150), ParteBase(_mani, 20)]),
  PlatoBase('Huevo duro y fruta', [ParteBase(_huevo, 100), ParteBase(_papaya, 150)]),
  PlatoBase('Pan con queso blanco', [ParteBase(_pan, 60), ParteBase(_queso, 40)]),
  PlatoBase('Batido de leche y plátano', [ParteBase(_leche, 250), ParteBase(_banana, 100)]),
];

const _cenas = [
  PlatoBase('Pollo con vegetales salteados y boniato', [
    ParteBase(_pollo, 140),
    ParteBase(_vegetales, 180),
    ParteBase(_boniato, 150),
    ParteBase(_aceite, 6),
  ]),
  PlatoBase('Tortilla de huevos con ensalada y yuca', [
    ParteBase(_huevo, 150),
    ParteBase(_ensalada, 150),
    ParteBase(_yuca, 120),
    ParteBase(_aceite, 6),
  ]),
  PlatoBase('Pescado con calabaza y ensalada', [
    ParteBase(_pescado, 170),
    ParteBase(_calabaza, 200),
    ParteBase(_ensalada, 150),
    ParteBase(_aceite, 8),
  ]),
  PlatoBase('Camarones con arroz y vegetales', [
    ParteBase(_camaron, 160),
    ParteBase(_arroz, 130),
    ParteBase(_vegetales, 150),
    ParteBase(_aceite, 6),
  ]),
  PlatoBase('Atún con boniato y ensalada', [
    ParteBase(_atun, 130),
    ParteBase(_boniato, 170),
    ParteBase(_ensalada, 150),
    ParteBase(_aguacate, 40),
  ]),
  PlatoBase('Frijoles con arroz y huevo', [
    ParteBase(_frijoles, 180),
    ParteBase(_arroz, 120),
    ParteBase(_huevo, 50),
    ParteBase(_ensalada, 120),
  ]),
  PlatoBase('Pollo con papa y ensalada', [
    ParteBase(_pollo, 130),
    ParteBase(_papa, 200),
    ParteBase(_ensalada, 150),
    ParteBase(_aceite, 6),
  ]),
  PlatoBase('Potaje de chícharos con boniato y ensalada', [
    ParteBase(_chicharos, 200),
    ParteBase(_boniato, 150),
    ParteBase(_ensalada, 150),
    ParteBase(_aceite, 6),
  ]),
  PlatoBase('Huevos revueltos con vegetales y pan', [
    ParteBase(_huevo, 150),
    ParteBase(_vegetales, 150),
    ParteBase(_pan, 60),
    ParteBase(_aceite, 5),
  ]),
  PlatoBase('Cerdo magro con yuca y ensalada', [
    ParteBase(_cerdo, 130),
    ParteBase(_yuca, 130),
    ParteBase(_ensalada, 150),
    ParteBase(_aceite, 5),
  ]),
  PlatoBase('Lentejas con vegetales y plátano maduro', [
    ParteBase(_lentejas, 200),
    ParteBase(_vegetales, 150),
    ParteBase(_platano, 100),
    ParteBase(_aceite, 5),
  ]),
  PlatoBase('Pescado con papa y ensalada', [
    ParteBase(_pescado, 160),
    ParteBase(_papa, 200),
    ParteBase(_ensalada, 150),
    ParteBase(_aceite, 6),
  ]),
];

const _bancoTotal = {
  Comida.desayuno: _desayunos,
  Comida.almuerzo: _almuerzos,
  Comida.merienda: _meriendas,
  Comida.cena: _cenas,
};

// --- Preferencias ----------------------------------------------------------

enum Alimentacion {
  omnivora('De todo', 'Carne, pescado, huevo y lácteos'),
  pescetariana('Sin carne', 'Pescado, huevo y lácteos'),
  vegetariana('Vegetariana', 'Sin carne ni pescado');

  const Alimentacion(this.etiqueta, this.pista);
  final String etiqueta;
  final String pista;
}

/// Alimentos que la persona prefiere no comer.
enum Evita {
  res('Res', {Etiq.res}),
  cerdo('Cerdo', {Etiq.cerdo}),
  pollo('Pollo', {Etiq.pollo}),
  pescado('Pescado', {Etiq.pescado}),
  marisco('Mariscos', {Etiq.marisco}),
  huevo('Huevo', {Etiq.huevo}),
  lacteos('Lácteos', {Etiq.lacteo}),
  gluten('Gluten (pan, avena)', {Etiq.gluten}),
  frutosSecos('Maní', {Etiq.frutoSeco}),
  legumbres('Frijoles y legumbres', {Etiq.legumbre});

  const Evita(this.etiqueta, this.etiquetas);
  final String etiqueta;
  final Set<Etiq> etiquetas;
}

enum Disponibilidad {
  basica('Lo básico y barato', 'Arroz, frijoles, huevo, viandas, pollo, fruta de temporada'),
  variada('De todo', 'También yogur, atún, avena, camarones…');

  const Disponibilidad(this.etiqueta, this.pista);
  final String etiqueta;
  final String pista;
}

/// Cómo quiere comer la persona; con esto se arma el menú.
class PrefsDieta {
  const PrefsDieta({
    this.comidasDia = 4,
    this.alimentacion = Alimentacion.omnivora,
    this.evita = const {},
    this.disponibilidad = Disponibilidad.basica,
    this.notas = '',
  });

  /// Comidas al día: 3, 4 o 5.
  final int comidasDia;
  final Alimentacion alimentacion;
  final Set<Evita> evita;
  final Disponibilidad disponibilidad;

  /// Texto libre para la IA: alergias, horarios, equipo de cocina…
  final String notas;

  Set<Etiq> get excluidas => {
    for (final e in evita) ...e.etiquetas,
    if (alimentacion != Alimentacion.omnivora) ...{Etiq.res, Etiq.cerdo, Etiq.pollo},
    if (alimentacion == Alimentacion.vegetariana) ...{Etiq.pescado, Etiq.marisco},
    if (disponibilidad == Disponibilidad.basica) Etiq.dificil,
  };

  PrefsDieta copyWith({
    int? comidasDia,
    Alimentacion? alimentacion,
    Set<Evita>? evita,
    Disponibilidad? disponibilidad,
    String? notas,
  }) => PrefsDieta(
    comidasDia: comidasDia ?? this.comidasDia,
    alimentacion: alimentacion ?? this.alimentacion,
    evita: evita ?? this.evita,
    disponibilidad: disponibilidad ?? this.disponibilidad,
    notas: notas ?? this.notas,
  );

  Map<String, dynamic> toJson() => {
    'comidas': comidasDia,
    'alimentacion': alimentacion.name,
    'evita': [for (final e in Evita.values) if (evita.contains(e)) e.name],
    'disponibilidad': disponibilidad.name,
    if (notas.isNotEmpty) 'notas': notas,
  };

  factory PrefsDieta.fromJson(Object? json) {
    if (json is! Map) return const PrefsDieta();
    T de<T extends Enum>(List<T> values, Object? name, T porDefecto) =>
        values.where((v) => v.name == name).firstOrNull ?? porDefecto;
    const base = PrefsDieta();
    final notas = json['notas'];
    return PrefsDieta(
      comidasDia: ((json['comidas'] as num?)?.toInt() ?? base.comidasDia).clamp(3, 5),
      alimentacion: de(Alimentacion.values, json['alimentacion'], base.alimentacion),
      evita: {
        for (final n in (json['evita'] as List? ?? const []))
          ...Evita.values.where((e) => e.name == n),
      },
      disponibilidad: de(Disponibilidad.values, json['disponibilidad'], base.disponibilidad),
      notas: notas is String ? notas.trim().substring(0, math.min(300, notas.trim().length)) : '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PrefsDieta &&
      other.comidasDia == comidasDia &&
      other.alimentacion == alimentacion &&
      other.disponibilidad == disponibilidad &&
      other.notas == notas &&
      other.evita.length == evita.length &&
      other.evita.containsAll(evita);

  @override
  int get hashCode => Object.hash(comidasDia, alimentacion, disponibilidad, notas, Object.hashAllUnordered(evita));
}

/// El texto que se manda a la IA para que arme los platos de esta persona.
String descripcionDietaParaIA(Metas m, Objetivo objetivo, PrefsDieta p) => [
  'Calorías diarias: ${m.kcal.round()} kcal; proteína ${m.proteina.round()} g; carbohidratos ${m.carb.round()} g; grasas ${m.grasa.round()} g',
  'Objetivo: ${objetivo.etiqueta}',
  'Comidas al día: ${p.comidasDia}${p.comidasDia == 3 ? ' (desayuno, almuerzo y cena)' : p.comidasDia == 5 ? ' (con dos meriendas)' : ''}',
  'Alimentación: ${p.alimentacion.etiqueta.toLowerCase()} (${p.alimentacion.pista.toLowerCase()})',
  if (p.evita.isNotEmpty) 'No come: ${p.evita.map((e) => e.etiqueta.toLowerCase()).join(', ')}',
  'Disponibilidad: ${p.disponibilidad == Disponibilidad.basica ? 'solo lo básico y barato que se consigue fácil en Cuba' : 'puede conseguir variedad de alimentos'}',
  if (p.notas.isNotEmpty) 'Notas de la persona (alergias, horarios, equipo de cocina, gustos): ${p.notas}',
].join('\n');

// --- Banco de platos -------------------------------------------------------

/// Los platos entre los que se arma la semana.
class BancoPlatos {
  const BancoPlatos(this.porTipo, {this.consejos = const [], this.esIA = false, this.avisos = const []});

  final Map<Comida, List<PlatoBase>> porTipo;
  final List<String> consejos;
  final bool esIA;
  final List<String> avisos;

  List<PlatoBase> de(Comida c) => porTipo[c] ?? const [];
}

/// Los platos de la app que cumplen las exclusiones de [p]. Si de un tipo de
/// comida quedan muy pocos, lo avisa.
BancoPlatos bancoLocal(PrefsDieta p) {
  final fuera = p.excluidas;
  final avisos = <String>[];
  final banco = <Comida, List<PlatoBase>>{};
  for (final e in _bancoTotal.entries) {
    final validos = [for (final plato in e.value) if (plato.etiquetas.intersection(fuera).isEmpty) plato];
    if (validos.isEmpty) {
      banco[e.key] = e.value;
      avisos.add('Con tus exclusiones no tenemos ${_plural(e.key)} que las cumplan; te mostramos los de siempre. Prueba «Armar con IA».');
    } else {
      banco[e.key] = validos;
      if (validos.length < 3) {
        avisos.add('Hay pocas opciones de ${_plural(e.key)} con tus exclusiones, así que se repetirán. «Armar con IA» te da más variedad.');
      }
    }
  }
  return BancoPlatos(banco, avisos: avisos);
}

String _plural(Comida c) => switch (c) {
  Comida.desayuno => 'desayunos',
  Comida.almuerzo => 'almuerzos',
  Comida.merienda => 'meriendas',
  Comida.cena => 'cenas',
};

/// Lee la respuesta de la IA (o lo guardado) y la convierte en un banco.
/// Devuelve nulo si no hay platos aprovechables.
BancoPlatos? bancoDesdeJson(Object? json) {
  if (json is! Map) return null;
  final porTipo = <Comida, List<PlatoBase>>{};
  for (final p in (json['platos'] as List? ?? const [])) {
    if (p is! Map) continue;
    final tipo = Comida.values.where((c) => c.name == p['tipo']).firstOrNull;
    if (tipo == null || p['nombre'] is! String) continue;
    final partes = <ParteBase>[];
    for (final i in (p['ingredientes'] as List? ?? const []).take(8)) {
      if (i is! Map || i['nombre'] is! String) continue;
      double n(String k, double max) => ((i[k] as num?)?.toDouble() ?? 0).clamp(0, max).toDouble();
      final gramos = n('gramos', 1000);
      if (gramos <= 0) continue;
      partes.add(
        ParteBase(Ing100(i['nombre'] as String, n('kcal', 900), n('proteina', 100), n('carb', 100), n('grasa', 100)), gramos),
      );
    }
    if (partes.length < 2) continue;
    final prep = p['preparacion'];
    final plato = PlatoBase(p['nombre'] as String, partes, preparacion: prep is String && prep.isNotEmpty ? prep : null);
    if (plato.kcal < 30) continue;
    (porTipo[tipo] ??= []).add(plato);
  }
  if (porTipo.values.fold<int>(0, (s, l) => s + l.length) < 4) return null;
  return BancoPlatos(
    porTipo,
    esIA: true,
    consejos: [
      for (final t in (json['consejos'] as List? ?? const []))
        if (t is String && t.trim().isNotEmpty) t,
    ],
  );
}

/// Lo contrario de [bancoDesdeJson], para guardarlo.
Map<String, dynamic> bancoAJson(BancoPlatos b) => {
  'platos': [
    for (final e in b.porTipo.entries)
      for (final p in e.value)
        {
          'tipo': e.key.name,
          'nombre': p.nombre,
          if (p.preparacion != null) 'preparacion': p.preparacion,
          'ingredientes': [
            for (final x in p.partes)
              {
                'nombre': x.ing.nombre,
                'gramos': x.gramos,
                'kcal': x.ing.kcal,
                'proteina': x.ing.p,
                'carb': x.ing.c,
                'grasa': x.ing.g,
              },
          ],
        },
  ],
  'consejos': b.consejos,
};

// --- El plan ---------------------------------------------------------------

/// Un ingrediente ya escalado a la comida de alguien.
class ComponentePlan {
  const ComponentePlan(this.nombre, this.gramos);

  final String nombre;
  final int gramos;

  /// «2 huevos», «1 taza»… o nulo si no hay una medida casera conocida.
  String? get medida => medidaCasera(nombre, gramos);
}

class ComidaPlan {
  ComidaPlan({
    required this.comida,
    required this.nombre,
    required this.componentes,
    required this.kcal,
    required this.proteina,
    required this.carb,
    required this.grasa,
    String? etiqueta,
    this.puesto = 0,
    this.preparacion,
  }) : etiqueta = etiqueta ?? comida.etiqueta;

  final Comida comida;
  final String nombre;
  final List<ComponentePlan> componentes;
  final double kcal, proteina, carb, grasa;

  /// «Media mañana», «Merienda»…; por defecto el nombre de la comida.
  final String etiqueta;

  /// Posición de la comida dentro del día (para cambiarla).
  final int puesto;
  final String? preparacion;
}

class DiaPlan {
  const DiaPlan({required this.numero, required this.comidas});

  /// 1 = primer día del plan.
  final int numero;
  final List<ComidaPlan> comidas;

  double get kcal => comidas.fold(0.0, (s, c) => s + c.kcal);
  double get proteina => comidas.fold(0.0, (s, c) => s + c.proteina);
  double get carb => comidas.fold(0.0, (s, c) => s + c.carb);
  double get grasa => comidas.fold(0.0, (s, c) => s + c.grasa);
}

/// Un hito del camino hacia el peso meta.
class HitoPeso {
  const HitoPeso({required this.semana, required this.kg});

  final int semana;
  final double kg;
}

/// Plan de comidas de una semana más el camino hacia el peso meta.
class PlanComidas {
  const PlanComidas({
    required this.metas,
    required this.dias,
    required this.hitos,
    required this.consejos,
    this.avisos = const [],
    this.esIA = false,
  });

  /// Metas diarias que el plan intenta cumplir.
  final Metas metas;
  final List<DiaPlan> dias;
  final List<HitoPeso> hitos;
  final List<String> consejos;

  /// Cosas que la persona debería saber (pocas opciones con sus exclusiones…).
  final List<String> avisos;
  final bool esIA;
}

class _Hueco {
  const _Hueco(this.comida, this.etiqueta, this.parte);

  final Comida comida;
  final String etiqueta;
  final double parte;
}

/// Cómo se reparte la energía del día según cuántas comidas haga.
List<_Hueco> _huecos(int comidas) => switch (comidas) {
  3 => const [
    _Hueco(Comida.desayuno, 'Desayuno', 0.30),
    _Hueco(Comida.almuerzo, 'Almuerzo', 0.40),
    _Hueco(Comida.cena, 'Cena', 0.30),
  ],
  5 => const [
    _Hueco(Comida.desayuno, 'Desayuno', 0.22),
    _Hueco(Comida.merienda, 'Media mañana', 0.10),
    _Hueco(Comida.almuerzo, 'Almuerzo', 0.30),
    _Hueco(Comida.merienda, 'Merienda', 0.10),
    _Hueco(Comida.cena, 'Cena', 0.28),
  ],
  _ => const [
    _Hueco(Comida.desayuno, 'Desayuno', 0.25),
    _Hueco(Comida.almuerzo, 'Almuerzo', 0.35),
    _Hueco(Comida.merienda, 'Merienda', 0.12),
    _Hueco(Comida.cena, 'Cena', 0.28),
  ],
};

/// Arma el plan de comidas de [dias] días a partir del perfil.
///
/// [banco] son los platos entre los que elegir (por defecto, los de la app que
/// cumplen [prefs]); [cambios] desplaza el plato elegido en un hueco concreto
/// del día (clave «día:puesto») cuando la persona pidió cambiarlo.
PlanComidas planDeComidas(
  PerfilInicial perfil, {
  int dias = 7,
  PrefsDieta prefs = const PrefsDieta(),
  BancoPlatos? banco,
  Map<String, int> cambios = const {},
}) {
  final plan = perfil.plan;
  final metas = plan.metas;
  final porProteina = metas.kcal == 0 ? 0.25 : metas.proteina * 4 / metas.kcal;
  final origen = banco ?? bancoLocal(prefs);
  final huecos = _huecos(prefs.comidasDia);

  List<PlatoBase> ordenados(Comida c) {
    // Primero los que mejor se acercan a la proteína que pide el objetivo.
    final lista = [...origen.de(c)];
    lista.sort(
      (a, b) =>
          (a.proteina * 4 / a.kcal - porProteina).abs().compareTo((b.proteina * 4 / b.kcal - porProteina).abs()),
    );
    return lista;
  }

  final bancos = {for (final c in Comida.values) c: ordenados(c)};

  ComidaPlan armar(_Hueco h, int puesto, int dia) {
    var lista = bancos[h.comida]!;
    if (lista.isEmpty) lista = ordenados(Comida.almuerzo); // un banco de IA sin meriendas, por ejemplo
    if (lista.isEmpty) lista = _bancoTotal[h.comida]!;
    final desplazado = (dia + puesto + (cambios['${dia + 1}:$puesto'] ?? 0)) % lista.length;
    final base = lista[desplazado];
    final objetivo = metas.kcal * h.parte;
    final factor = (objetivo / base.kcal).clamp(0.55, 2.2);
    var kcal = 0.0, p = 0.0, c = 0.0, g = 0.0;
    final comps = <ComponentePlan>[];
    for (final parte in base.partes) {
      final gr = (parte.gramos * factor / 5).round() * 5;
      final g5 = gr < 5 ? 5 : gr;
      kcal += parte.ing.kcal * g5 / 100;
      p += parte.ing.p * g5 / 100;
      c += parte.ing.c * g5 / 100;
      g += parte.ing.g * g5 / 100;
      comps.add(ComponentePlan(parte.ing.nombre, g5));
    }
    return ComidaPlan(
      comida: h.comida,
      etiqueta: h.etiqueta,
      puesto: puesto,
      nombre: base.nombre,
      preparacion: base.preparacion,
      componentes: comps,
      kcal: kcal,
      proteina: p,
      carb: c,
      grasa: g,
    );
  }

  final lista = [
    for (var d = 0; d < dias; d++)
      DiaPlan(numero: d + 1, comidas: [for (final (i, h) in huecos.indexed) armar(h, i, d)]),
  ];

  return PlanComidas(
    metas: metas,
    dias: lista,
    hitos: hitosDePeso(perfil),
    consejos: [...origen.consejos, ..._consejos(perfil)],
    avisos: origen.avisos,
    esIA: origen.esIA,
  );
}

/// Camino de [perfil.pesoKg] al peso meta, con un hito aproximadamente cada
/// cuarto del recorrido (y siempre uno al final).
List<HitoPeso> hitosDePeso(PerfilInicial perfil) {
  final plan = perfil.plan;
  if (perfil.objetivo == Objetivo.mantener || plan.semanas <= 0) return const [];
  final total = plan.semanas.ceil();
  final paso = (total / 4).ceil().clamp(1, total);
  final hitos = <HitoPeso>[];
  for (var s = paso; s < total; s += paso) {
    hitos.add(HitoPeso(semana: s, kg: _kgEnSemana(perfil, plan, s)));
  }
  hitos.add(HitoPeso(semana: total, kg: plan.pesoMeta));
  return hitos;
}

double _kgEnSemana(PerfilInicial perfil, Plan plan, int semana) {
  final fraccion = (semana / plan.semanas).clamp(0.0, 1.0);
  final kg = perfil.pesoKg + (plan.pesoMeta - perfil.pesoKg) * fraccion;
  return (kg * 10).round() / 10;
}

List<String> _consejos(PerfilInicial p) {
  final plan = p.plan;
  return [
    switch (p.objetivo) {
      Objetivo.perder =>
        'Mantén la proteína en ${plan.metas.proteina.round()} g al día: te sacia y protege el músculo mientras bajas.',
      Objetivo.ganar =>
        'Reparte la proteína (${plan.metas.proteina.round()} g) entre todas las comidas y no te saltes la merienda: el superávit se logra sumando.',
      Objetivo.mantener => 'Come siempre más o menos a las mismas horas: es la forma más fácil de sostener tu peso.',
    },
    'Bebe agua con cada comida. Muchas veces la sed se confunde con hambre.',
    'Toca «Cambiar» en un plato si no te apetece o no lo tienes: las cantidades se ajustan solas a tu meta.',
    if (p.objetivo != Objetivo.mantener)
      'Pésate una vez por semana, en ayunas, y compara con los hitos: el peso sube y baja de un día a otro.',
  ];
}

// --- Medidas caseras -------------------------------------------------------

String _sinTildes(String t) {
  const de = 'áéíóúüñ';
  const a = 'aeiouun';
  var r = t.toLowerCase();
  for (var i = 0; i < de.length; i++) {
    r = r.replaceAll(de[i], a[i]);
  }
  return r;
}

String _mitades(double n) {
  final r = (n * 2).round() / 2;
  final entero = r.floor();
  final medio = r - entero >= 0.5;
  if (entero == 0) return '½';
  return medio ? '$entero½' : '$entero';
}

/// Una medida de andar por casa para [gramos] de [nombre] («2 huevos»,
/// «1½ tazas»), o nulo si no la conocemos. Es solo orientativa.
String? medidaCasera(String nombre, int gramos) {
  final n = _sinTildes(nombre);
  String unidades(double porUnidad, String uno, String varios) {
    final cuantas = gramos / porUnidad;
    final r = cuantas.round().clamp(1, 99);
    return '$r ${r == 1 ? uno : varios}';
  }

  String tazas(double porTaza) {
    final cuantas = gramos / porTaza;
    final s = _mitades(cuantas);
    return '$s ${cuantas > 1.25 ? 'tazas' : 'taza'}';
  }

  if (n.contains('clara')) return null;
  if (n.contains('huevo')) return unidades(50, 'huevo', 'huevos');
  if (n.startsWith('pan ') || n == 'pan' || n.contains(' pan ') || n.contains('pan blanco') || n.contains('pan integral')) {
    return unidades(60, 'rebanada o pan pequeño', 'rebanadas o panes pequeños');
  }
  if (n.contains('banana') || n.contains('platano fruta')) return unidades(100, 'plátano', 'plátanos');
  if (n.contains('aguacate')) return gramos >= 90 ? unidades(150, 'aguacate', 'aguacates') : '${(gramos / 40).clamp(1, 9).round()} rodajas';
  if (n.contains('leche') || n.contains('yogur')) return unidades(250, 'vaso', 'vasos');
  if (n.contains('arroz') || n.contains('congri')) return tazas(160);
  if (n.contains('frijol') || n.contains('lenteja') || n.contains('garbanzo') || n.contains('chicharo')) return tazas(180);
  if (n.contains('aceite')) return gramos >= 14 ? unidades(14, 'cucharada', 'cucharadas') : unidades(5, 'cucharadita', 'cucharaditas');
  if (n.contains('mani') || n.contains('mantequilla')) return gramos >= 20 ? 'un buen puñado' : 'un puñado pequeño';
  if (n.contains('queso')) return unidades(30, 'loncha', 'lonchas');
  return null;
}
