import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/painting.dart' show ImageProvider;

import '../../data/models.dart';

enum ModoEscaneo {
  comida('Comida', 'Centra el plato dentro del marco'),
  codigo('Código', 'Apunta al código de barras del envase'),
  etiqueta('Etiqueta', 'Encuadra la tabla de información nutricional');

  const ModoEscaneo(this.nombre, this.pista);

  /// Texto del selector («Comida», «Código», «Etiqueta»).
  final String nombre;
  final String pista;
}

enum TipoEscaneo { plato, alimento, codigo, etiqueta }

/// Un alimento reconocido en la foto. Los valores van por 100 g.
class IngredienteDetectado {
  const IngredienteDetectado({
    required this.nombre,
    required this.categoria,
    required this.gramos,
    required this.por100g,
    this.azucar100 = 0,
    this.sodioMg100 = 0,
    this.posicion,
    this.imagen,
    this.porcion,
    this.volumenCm3,
  });

  final String nombre;

  /// «VERDURA», «FRUTA», «CARNE»…
  final String categoria;
  final double gramos;
  final Nutrientes por100g;
  final double azucar100;
  final double sodioMg100;

  /// Centro del alimento en la foto, en fracciones (0–1) del ancho y alto.
  final Offset? posicion;

  /// Foto propia del alimento (asset), si la hay.
  final String? imagen;

  /// La cantidad tal como se dijo («2 unidades · 120 g»); se pierde al cambiar los gramos.
  final String? porcion;

  /// Volumen estimado de la porción, si se midió con fotos.
  final double? volumenCm3;

  Nutrientes get nutrientes => por100g.paraGramos(gramos);
  double get azucar => azucar100 * gramos / 100;
  double get sodioMg => sodioMg100 * gramos / 100;

  IngredienteDetectado conGramos(double g) => IngredienteDetectado(
    nombre: nombre,
    categoria: categoria,
    gramos: g,
    por100g: por100g,
    azucar100: azucar100,
    sodioMg100: sodioMg100,
    posicion: posicion,
    imagen: imagen,
  );

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'categoria': categoria,
    'gramos': gramos,
    'kcal': por100g.kcal,
    'proteina': por100g.proteina,
    'carb': por100g.carb,
    'grasa': por100g.grasa,
    'fibra': por100g.fibra,
    'azucar': azucar100,
    'sodio_mg': sodioMg100,
    if (posicion != null) 'x': posicion!.dx,
    if (posicion != null) 'y': posicion!.dy,
    'imagen': ?imagen,
    'porcion': ?porcion,
    'volumen_cm3': ?volumenCm3,
  };

  factory IngredienteDetectado.fromJson(Map<String, dynamic> j) {
    double d(String k) => (j[k] as num?)?.toDouble() ?? 0;
    return IngredienteDetectado(
      nombre: j['nombre'] as String,
      categoria: j['categoria'] as String? ?? '',
      gramos: d('gramos'),
      por100g: Nutrientes(
        kcal: d('kcal'),
        proteina: d('proteina'),
        carb: d('carb'),
        grasa: d('grasa'),
        fibra: d('fibra'),
      ),
      azucar100: d('azucar'),
      sodioMg100: d('sodio_mg'),
      posicion: j['x'] == null ? null : Offset(d('x'), d('y')),
      imagen: j['imagen'] as String?,
      porcion: j['porcion'] as String?,
      volumenCm3: (j['volumen_cm3'] as num?)?.toDouble(),
    );
  }
}

/// Valoración de un alimento suelto (la da el reconocimiento).
class Calidad {
  const Calidad({required this.puntuacion, required this.titulo, required this.detalle});

  final double puntuacion;

  /// «excelente», «muy buena»…
  final String titulo;

  /// «Natural · con fibra · sin azúcar añadido».
  final String detalle;

  Map<String, dynamic> toJson() => {'puntuacion': puntuacion, 'titulo': titulo, 'detalle': detalle};

  factory Calidad.fromJson(Map<String, dynamic> j) => Calidad(
    puntuacion: (j['puntuacion'] as num).toDouble(),
    titulo: j['titulo'] as String,
    detalle: j['detalle'] as String,
  );
}

class ResultadoEscaneo {
  const ResultadoEscaneo({
    required this.tipo,
    required this.nombre,
    required this.ingredientes,
    this.descripcion,
    this.confianza,
    this.calidad,
    this.foto,
    this.simulado = false,
    this.fecha,
    this.id,
  });

  final TipoEscaneo tipo;

  /// «Plato con pollo y verduras», «Manzana roja».
  final String nombre;
  final List<IngredienteDetectado> ingredientes;

  /// «1 unidad mediana».
  final String? descripcion;

  /// De 0 a 1 («92% match»).
  final double? confianza;
  final Calidad? calidad;
  final ImageProvider? foto;

  /// Viene del reconocimiento de ejemplo (la IA aún no está conectada).
  final bool simulado;
  final DateTime? fecha;
  final String? id;

  double get gramos => ingredientes.fold(0, (a, i) => a + i.gramos);
  Nutrientes get total => ingredientes.fold(Nutrientes.cero, (a, i) => a + i.nutrientes);

  ResultadoEscaneo con({List<IngredienteDetectado>? ingredientes, ImageProvider? foto, DateTime? fecha, String? id}) =>
      ResultadoEscaneo(
        tipo: tipo,
        nombre: nombre,
        ingredientes: ingredientes ?? this.ingredientes,
        descripcion: descripcion,
        confianza: confianza,
        calidad: calidad,
        foto: foto ?? this.foto,
        simulado: simulado,
        fecha: fecha ?? this.fecha,
        id: id ?? this.id,
      );

  Map<String, dynamic> datosJson() => {
    'ingredientes': [for (final i in ingredientes) i.toJson()],
    'descripcion': ?descripcion,
    'confianza': ?confianza,
    if (calidad != null) 'calidad': calidad!.toJson(),
    'simulado': simulado,
  };
}

/// Calidad de un plato con la regla del diseño (Plato.dc.html): pesa la
/// proporción de verduras, la de proteína y la de carbohidratos.
class CalidadPlato {
  CalidadPlato(List<IngredienteDetectado> ingredientes) {
    final t = ingredientes.fold(Nutrientes.cero, (a, i) => a + i.nutrientes);
    final g = ingredientes.fold(0.0, (a, i) => a + i.gramos);
    final energia = t.proteina * 4 + t.carb * 4 + t.grasa * 9;
    final e = energia == 0 ? 1.0 : energia;
    verduras = g == 0 ? 0 : ingredientes.where((i) => i.categoria == 'VERDURA').fold(0.0, (a, i) => a + i.gramos) / g;
    proteina = t.proteina * 4 / e;
    carbos = t.carb * 4 / e;
    puntuacion = math.min(9.8, 3.5 + verduras * 7 + (proteina >= 0.25 ? 2 : 0.5) + (carbos >= 0.1 ? 0.3 : 0));
  }

  late final double verduras;
  late final double proteina;
  late final double carbos;
  late final double puntuacion;

  String get etiqueta => puntuacion >= 8 ? 'Muy equilibrado' : (puntuacion >= 6 ? 'Equilibrado' : 'Mejorable');

  List<(bool, String)> get chequeos => [
    (proteina >= 0.25, 'Rico en proteína'),
    (verduras >= 0.5, 'Mitad del plato verduras'),
    (true, 'Sin ultraprocesados'),
    (carbos >= 0.2, 'Carbohidrato para energía'),
  ];

  String get consejo => verduras >= 0.5
      ? 'Si hoy entrenas, añade un carbohidrato integral (arroz, quinoa o pan) para recuperar energía.'
      : 'Añade más verduras para acercarte a la mitad del plato.';
}

/// Resultados de ejemplo del diseño, para el reconocimiento simulado y las
/// vistas previas.
abstract final class EjemplosEscaneo {
  static const plato = ResultadoEscaneo(
    tipo: TipoEscaneo.plato,
    nombre: 'Plato con pollo y verduras',
    simulado: true,
    ingredientes: [
      IngredienteDetectado(
        nombre: 'Pechuga de pollo',
        categoria: 'CARNE',
        gramos: 150,
        por100g: Nutrientes(kcal: 165, proteina: 31, carb: 0, grasa: 3.6),
        sodioMg100: 74,
        posicion: Offset(0.402, 0.584),
      ),
      IngredienteDetectado(
        nombre: 'Huevo cocido',
        categoria: 'HUEVO',
        gramos: 75,
        por100g: Nutrientes(kcal: 155, proteina: 12.6, carb: 1.1, grasa: 10.6),
        azucar100: 1.1,
        sodioMg100: 124,
        posicion: Offset(0.485, 0.318),
      ),
      IngredienteDetectado(
        nombre: 'Tomates cherry',
        categoria: 'VERDURA',
        gramos: 100,
        por100g: Nutrientes(kcal: 18, proteina: 0.9, carb: 3.9, grasa: 0.2, fibra: 1.2),
        azucar100: 2.6,
        sodioMg100: 5,
        posicion: Offset(0.150, 0.351),
      ),
      IngredienteDetectado(
        nombre: 'Brócoli al vapor',
        categoria: 'VERDURA',
        gramos: 120,
        por100g: Nutrientes(kcal: 35, proteina: 2.4, carb: 7.2, grasa: 0.4, fibra: 3.3),
        azucar100: 1.4,
        sodioMg100: 41,
        posicion: Offset(0.785, 0.376),
        imagen: 'assets/images/brocoli.jpg',
      ),
      IngredienteDetectado(
        nombre: 'Champiñones salteados',
        categoria: 'VERDURA',
        gramos: 80,
        por100g: Nutrientes(kcal: 28, proteina: 3.6, carb: 4.3, grasa: 0.5, fibra: 1),
        azucar100: 2,
        sodioMg100: 5,
        posicion: Offset(0.767, 0.668),
      ),
    ],
  );

  static const manzana = ResultadoEscaneo(
    tipo: TipoEscaneo.alimento,
    nombre: 'Manzana roja',
    descripcion: '1 unidad mediana',
    confianza: 0.92,
    simulado: true,
    calidad: Calidad(puntuacion: 9.2, titulo: 'excelente', detalle: 'Natural · con fibra · sin azúcar añadido'),
    ingredientes: [
      IngredienteDetectado(
        nombre: 'Manzana roja',
        categoria: 'FRUTA',
        gramos: 182,
        por100g: Nutrientes(kcal: 52, proteina: 0.26, carb: 13.8, grasa: 0.17, fibra: 2.4),
        azucar100: 10.4,
        sodioMg100: 1,
        imagen: 'assets/images/manzana.jpg',
      ),
    ],
  );

  static const yogur = ResultadoEscaneo(
    tipo: TipoEscaneo.codigo,
    nombre: 'Yogur griego natural',
    descripcion: '1 envase',
    simulado: true,
    calidad: Calidad(puntuacion: 8.6, titulo: 'muy buena', detalle: 'Alto en proteína · sin azúcar añadido'),
    ingredientes: [
      IngredienteDetectado(
        nombre: 'Yogur griego natural',
        categoria: 'LÁCTEO',
        gramos: 170,
        por100g: Nutrientes(kcal: 59, proteina: 10.2, carb: 3.6, grasa: 0.4),
        azucar100: 3.2,
        sodioMg100: 36,
        imagen: 'assets/images/yogur.jpg',
      ),
    ],
  );

  static const etiqueta = ResultadoEscaneo(
    tipo: TipoEscaneo.etiqueta,
    nombre: 'Barrita de proteína',
    simulado: true,
    ingredientes: [
      IngredienteDetectado(
        nombre: 'Barrita de proteína',
        categoria: 'SNACK',
        gramos: 45,
        por100g: Nutrientes(kcal: 422, proteina: 44, carb: 31, grasa: 13, fibra: 4),
        azucar100: 4,
        sodioMg100: 290,
      ),
    ],
  );
}

/// Un plato de la carta de un restaurante, con lo que aporta una ración.
class PlatoCarta {
  const PlatoCarta({
    required this.nombre,
    required this.kcal,
    required this.proteina,
    required this.carb,
    required this.grasa,
  });

  final String nombre;
  final double kcal;
  final double proteina;
  final double carb;
  final double grasa;

  factory PlatoCarta.fromJson(Map<String, dynamic> j) {
    double d(String k) => (j[k] as num?)?.toDouble() ?? 0;
    return PlatoCarta(
      nombre: j['nombre'] as String,
      kcal: d('kcal'),
      proteina: d('proteina'),
      carb: d('carb'),
      grasa: d('grasa'),
    );
  }
}

/// La carta de ejemplo del diseño (vistas previas y tests).
const cartaEjemplo = [
  PlatoCarta(nombre: 'Salmón a la plancha con verduras', kcal: 520, proteina: 38, carb: 18, grasa: 32),
  PlatoCarta(nombre: 'Bowl de quinoa y pollo', kcal: 610, proteina: 42, carb: 62, grasa: 18),
  PlatoCarta(nombre: 'Ensalada César con pollo', kcal: 560, proteina: 34, carb: 20, grasa: 38),
  PlatoCarta(nombre: 'Tacos de pescado (3)', kcal: 690, proteina: 30, carb: 70, grasa: 30),
  PlatoCarta(nombre: 'Pasta carbonara', kcal: 980, proteina: 32, carb: 95, grasa: 52),
  PlatoCarta(nombre: 'Hamburguesa con papas', kcal: 1150, proteina: 45, carb: 98, grasa: 62),
];

/// Los ingredientes en crudo de la receta de ejemplo (vistas previas y tests).
const recetaEjemplo = [
  IngredienteDetectado(
    nombre: 'Lentejas pardinas',
    categoria: 'LEGUMBRE',
    gramos: 300,
    por100g: Nutrientes(kcal: 352, proteina: 24.6, carb: 60, grasa: 1.1),
  ),
  IngredienteDetectado(
    nombre: 'Tomate triturado',
    categoria: 'VERDURA',
    gramos: 200,
    por100g: Nutrientes(kcal: 32, proteina: 1.5, carb: 7, grasa: 0.2),
  ),
  IngredienteDetectado(
    nombre: 'Zanahoria',
    categoria: 'VERDURA',
    gramos: 150,
    por100g: Nutrientes(kcal: 41, proteina: 0.9, carb: 9.6, grasa: 0.2),
  ),
  IngredienteDetectado(
    nombre: 'Cebolla',
    categoria: 'VERDURA',
    gramos: 120,
    por100g: Nutrientes(kcal: 40, proteina: 1.1, carb: 9.3, grasa: 0.1),
  ),
  IngredienteDetectado(
    nombre: 'Pimiento rojo',
    categoria: 'VERDURA',
    gramos: 100,
    por100g: Nutrientes(kcal: 31, proteina: 1, carb: 6, grasa: 0.3),
  ),
  IngredienteDetectado(
    nombre: 'Aceite de oliva',
    categoria: 'GRASA',
    gramos: 30,
    por100g: Nutrientes(kcal: 884, proteina: 0, carb: 0, grasa: 100),
  ),
];

/// Lo que se entiende de «dos huevos revueltos, una tostada integral y un café con leche».
const dictadoEjemplo = [
  IngredienteDetectado(
    nombre: 'Huevos revueltos',
    categoria: 'HUEVO',
    gramos: 120,
    porcion: '2 unidades · 120 g',
    por100g: Nutrientes(kcal: 149.17, proteina: 10, carb: 1.67, grasa: 10.83),
  ),
  IngredienteDetectado(
    nombre: 'Tostada de pan integral',
    categoria: 'CEREAL',
    gramos: 32,
    porcion: '1 rebanada · 32 g',
    por100g: Nutrientes(kcal: 246.88, proteina: 12.5, carb: 40.63, grasa: 3.13),
  ),
  IngredienteDetectado(
    nombre: 'Café con leche semidesnatada',
    categoria: 'LÁCTEO',
    gramos: 200,
    porcion: '1 taza · 200 ml',
    por100g: Nutrientes(kcal: 32.5, proteina: 2, carb: 3, grasa: 1.25),
  ),
];

/// El plato de ejemplo con su volumen y gramos «medidos» (vistas previas y tests).
final porcionEjemplo = EjemplosEscaneo.plato.con(
  ingredientes: [
    for (final (i, ing) in EjemplosEscaneo.plato.ingredientes.indexed)
      IngredienteDetectado(
        nombre: ing.nombre,
        categoria: ing.categoria,
        gramos: const [156.0, 74.0, 98.0, 118.0, 84.0][i],
        por100g: ing.por100g,
        azucar100: ing.azucar100,
        sodioMg100: ing.sodioMg100,
        posicion: ing.posicion,
        imagen: ing.imagen,
        volumenCm3: const [212.0, 72.0, 104.0, 380.0, 150.0][i],
      ),
  ],
);
