double _d(Object? v) => v is num ? v.toDouble() : double.parse('$v');

class Nutrientes {
  const Nutrientes({this.kcal = 0, this.proteina = 0, this.carb = 0, this.grasa = 0, this.fibra = 0});

  final double kcal;
  final double proteina;
  final double carb;
  final double grasa;
  final double fibra;

  static const cero = Nutrientes();

  Nutrientes operator +(Nutrientes o) => Nutrientes(
    kcal: kcal + o.kcal,
    proteina: proteina + o.proteina,
    carb: carb + o.carb,
    grasa: grasa + o.grasa,
    fibra: fibra + o.fibra,
  );

  Nutrientes escalar(double f) =>
      Nutrientes(kcal: kcal * f, proteina: proteina * f, carb: carb * f, grasa: grasa * f, fibra: fibra * f);

  /// A partir de valores por 100 g, los valores para [gramos].
  Nutrientes paraGramos(double gramos) => escalar(gramos / 100);

  /// Reparto de energia (proteina, carbos, grasa) con 4/4/9 kcal por gramo.
  ({double proteina, double carb, double grasa}) get reparto {
    final p = proteina * 4, c = carb * 4, g = grasa * 9;
    final total = p + c + g;
    if (total == 0) return (proteina: 0, carb: 0, grasa: 0);
    return (proteina: p / total, carb: c / total, grasa: g / total);
  }
}

enum TipoAlimento { plato, ingrediente, propio }

/// Cualquier cosa que se puede registrar: un plato de la base o un
/// ingrediente suelto. Los valores siempre se guardan por 100 g.
class Alimento {
  const Alimento({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.tipo,
    required this.por100g,
    required this.porcionTipicaG,
    this.estado,
    this.pesoRecetaG,
    this.fuente,
  });

  final String id;
  final String nombre;
  final String categoria;
  final TipoAlimento tipo;
  final Nutrientes por100g;
  final double porcionTipicaG;
  final String? estado;
  final double? pesoRecetaG;
  final String? fuente;

  factory Alimento.fromIngrediente(Map<String, dynamic> r) => Alimento(
    id: r['id'] as String,
    nombre: r['nombre'] as String,
    categoria: r['categoria'] as String,
    estado: r['estado'] as String?,
    fuente: r['fuente'] as String?,
    tipo: TipoAlimento.ingrediente,
    porcionTipicaG: 100,
    por100g: Nutrientes(
      kcal: _d(r['kcal_100g']),
      proteina: _d(r['proteina_100g']),
      carb: _d(r['carb_100g']),
      grasa: _d(r['grasa_100g']),
      fibra: _d(r['fibra_100g']),
    ),
  );

  /// Fila de la vista `platos_resumen`.
  factory Alimento.fromPlato(Map<String, dynamic> r) => Alimento(
    id: r['id'] as String,
    nombre: r['nombre'] as String,
    categoria: 'Plato',
    tipo: TipoAlimento.plato,
    porcionTipicaG: _d(r['porcion_tipica_g']),
    pesoRecetaG: _d(r['peso_receta_g']),
    por100g: Nutrientes(
      kcal: _d(r['kcal_100g']),
      proteina: _d(r['proteina_100g']),
      carb: _d(r['carb_100g']),
      grasa: _d(r['grasa_100g']),
      fibra: _d(r['fibra_100g']),
    ),
  );

  /// Fila de `alimentos_propios` (creado por el usuario).
  factory Alimento.fromPropio(Map<String, dynamic> r) => Alimento(
    id: 'propio:${r['id']}',
    nombre: r['nombre'] as String,
    categoria: 'Propio',
    tipo: TipoAlimento.propio,
    fuente: r['marca'] as String?,
    porcionTipicaG: _d(r['porcion_g']),
    por100g: Nutrientes(
      kcal: _d(r['kcal_100g']),
      proteina: _d(r['proteina_100g']),
      carb: _d(r['carb_100g']),
      grasa: _d(r['grasa_100g']),
    ),
  );
}

class IngredienteReceta {
  const IngredienteReceta({required this.nombre, required this.gramos});

  final String nombre;
  final double gramos;
}

/// Comidas del día con los nombres del diseño.
enum Comida {
  desayuno('Desayuno'),
  almuerzo('Almuerzo'),
  merienda('Snacks'),
  cena('Cena');

  const Comida(this.etiqueta);
  final String etiqueta;

  static Comida segunHora(DateTime t) {
    if (t.hour < 11) return desayuno;
    if (t.hour < 16) return almuerzo;
    if (t.hour < 19) return merienda;
    return cena;
  }
}

/// Un peso registrado en un día.
class RegistroPeso {
  const RegistroPeso({required this.fecha, required this.kg, this.nota});

  final DateTime fecha;
  final double kg;
  final String? nota;

  factory RegistroPeso.fromRow(Map<String, dynamic> r) =>
      RegistroPeso(fecha: DateTime.parse(r['fecha'] as String), kg: _d(r['kg']), nota: r['nota'] as String?);
}

class Registro {
  const Registro({
    required this.id,
    required this.alimentoId,
    required this.nombre,
    required this.gramos,
    required this.nutrientes,
    required this.fecha,
    required this.comida,
  });

  final String id;
  final String alimentoId;
  final String nombre;
  final double gramos;
  final Nutrientes nutrientes;
  final DateTime fecha;
  final Comida comida;

  /// Fila de la tabla `registros` (el user_id lo pone la base de datos).
  Map<String, dynamic> toRow() => {
    'id': id,
    'alimento_id': alimentoId,
    'nombre': nombre,
    'gramos': gramos,
    'kcal': nutrientes.kcal,
    'proteina': nutrientes.proteina,
    'carb': nutrientes.carb,
    'grasa': nutrientes.grasa,
    'fibra': nutrientes.fibra,
    'comida': comida.name,
    'consumido_en': fecha.toUtc().toIso8601String(),
  };

  factory Registro.fromRow(Map<String, dynamic> r) => Registro(
    id: r['id'] as String,
    alimentoId: r['alimento_id'] as String,
    nombre: r['nombre'] as String,
    gramos: _d(r['gramos']),
    nutrientes: Nutrientes(
      kcal: _d(r['kcal']),
      proteina: _d(r['proteina']),
      carb: _d(r['carb']),
      grasa: _d(r['grasa']),
      fibra: _d(r['fibra']),
    ),
    fecha: DateTime.parse(r['consumido_en'] as String).toLocal(),
    comida: Comida.values.byName(r['comida'] as String),
  );
}

class Metas {
  const Metas({this.kcal = 2000, this.proteina = 140, this.carb = 220, this.grasa = 65});

  final double kcal;
  final double proteina;
  final double carb;
  final double grasa;

  /// Calorias que suman las metas de macros (4/4/9).
  double get kcalDeMacros => proteina * 4 + carb * 4 + grasa * 9;

  Metas copyWith({double? kcal, double? proteina, double? carb, double? grasa}) => Metas(
    kcal: kcal ?? this.kcal,
    proteina: proteina ?? this.proteina,
    carb: carb ?? this.carb,
    grasa: grasa ?? this.grasa,
  );

  /// Fila de la tabla `metas` (el user_id lo pone la base de datos).
  Map<String, dynamic> toRow() => {
    'kcal': kcal,
    'proteina': proteina,
    'carb': carb,
    'grasa': grasa,
    'updated_at': DateTime.now().toUtc().toIso8601String(),
  };

  factory Metas.fromRow(Map<String, dynamic> j) =>
      Metas(kcal: _d(j['kcal']), proteina: _d(j['proteina']), carb: _d(j['carb']), grasa: _d(j['grasa']));
}
