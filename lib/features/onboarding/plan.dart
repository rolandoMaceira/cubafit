import '../../core/fechas.dart';
import '../../data/models.dart';

enum Sexo {
  hombre('Hombre'),
  mujer('Mujer');

  const Sexo(this.etiqueta);
  final String etiqueta;
}

enum Objetivo {
  perder('Perder grasa', 'Déficit calórico moderado', 'M12 5v14M6 13l6 6 6-6'),
  mantener('Mantener mi peso', 'Comer lo que gastas', 'M5 9h14M5 15h14'),
  ganar('Ganar músculo', 'Superávit y más proteína', 'M12 19V5M6 11l6-6 6 6');

  const Objetivo(this.etiqueta, this.pista, this.icono);
  final String etiqueta;
  final String pista;

  /// Trazo del ícono (lienzo 24 × 24).
  final String icono;
}

enum Ritmo {
  suave('Suave', 0.25),
  moderado('Moderado', 0.35),
  rapido('Rápido', 0.5);

  const Ritmo(this.etiqueta, this.kgSemana);
  final String etiqueta;
  final double kgSemana;

  String get pista => '−${kgSemana.toStringAsFixed(kgSemana == 0.5 ? 1 : 2)} kg/sem';
}

enum Actividad {
  sedentaria('Sedentaria', 'Poco o nada de ejercicio', 1.2),
  ligera('Ligera', '1–3 días por semana', 1.375),
  moderada('Moderada', '3–5 días por semana', 1.55),
  alta('Alta', '6–7 días por semana', 1.725);

  const Actividad(this.etiqueta, this.pista, this.factor);
  final String etiqueta;
  final String pista;

  /// Multiplicador del metabolismo en reposo.
  final double factor;
}

/// Lo que el usuario cuenta de sí mismo en el onboarding.
class PerfilInicial {
  PerfilInicial({
    this.sexo = Sexo.hombre,
    this.edad = 30,
    this.alturaCm = 175,
    this.pesoKg = 78.4,
    this.objetivo = Objetivo.perder,
    this.ritmo = Ritmo.moderado,
    this.actividad = Actividad.ligera,
    this.pesoMetaKg,
  });

  Sexo sexo;
  int edad;
  int alturaCm;
  double pesoKg;
  Objetivo objetivo;
  Ritmo ritmo;
  Actividad actividad;

  /// Peso meta elegido por el usuario; si falta, se sugiere uno.
  double? pesoMetaKg;

  Plan get plan => Plan.calcular(this);

  PerfilInicial copia() => PerfilInicial.fromJson(toJson());

  Map<String, dynamic> toJson() => {
    'sexo': sexo.name,
    'edad': edad,
    'altura_cm': alturaCm,
    'peso_kg': pesoKg,
    'objetivo': objetivo.name,
    'ritmo': ritmo.name,
    'actividad': actividad.name,
    'peso_meta_kg': ?pesoMetaKg,
  };

  /// Lee lo guardado con [toJson]; lo que falte queda con el valor por defecto.
  factory PerfilInicial.fromJson(Map<String, dynamic> j) {
    T de<T extends Enum>(List<T> values, Object? name, T porDefecto) =>
        values.where((v) => v.name == name).firstOrNull ?? porDefecto;
    return PerfilInicial(
      sexo: de(Sexo.values, j['sexo'], Sexo.hombre),
      edad: (j['edad'] as num?)?.toInt() ?? 30,
      alturaCm: (j['altura_cm'] as num?)?.toInt() ?? 175,
      pesoKg: (j['peso_kg'] as num?)?.toDouble() ?? 78.4,
      objetivo: de(Objetivo.values, j['objetivo'], Objetivo.perder),
      ritmo: de(Ritmo.values, j['ritmo'], Ritmo.moderado),
      actividad: de(Actividad.values, j['actividad'], Actividad.ligera),
      pesoMetaKg: (j['peso_meta_kg'] as num?)?.toDouble(),
    );
  }
}

/// Plan diario con la fórmula de Mifflin-St Jeor.
class Plan {
  const Plan({
    required this.reposo,
    required this.gasto,
    required this.ajuste,
    required this.metas,
    required this.pesoMeta,
    required this.semanas,
  });

  factory Plan.calcular(PerfilInicial p) {
    final reposo = 10 * p.pesoKg + 6.25 * p.alturaCm - 5 * p.edad + (p.sexo == Sexo.hombre ? 5 : -161);
    final gasto = reposo * p.actividad.factor;
    // 1 kg de grasa ≈ 7,700 kcal: el ritmo semanal se reparte en 7 días.
    final ajuste = switch (p.objetivo) {
      Objetivo.perder => -_redondear(p.ritmo.kgSemana * 7700 / 7, 50),
      Objetivo.mantener => 0.0,
      Objetivo.ganar => 300.0,
    };
    final kcal = _redondear(gasto + ajuste, 50);

    // Proteína según el peso; grasa el 30 % de la energía; el resto, carbos.
    final proteina = _redondear(p.pesoKg * (p.objetivo == Objetivo.ganar ? 2.0 : 1.8), 5);
    final grasa = _redondear(kcal * 0.3 / 9, 5);
    final carb = _redondear((kcal - proteina * 4 - grasa * 9) / 4, 5);

    // Meta de peso sugerida: un 5.5 % menos (o más), que el usuario puede cambiar.
    final pesoMeta =
        p.pesoMetaKg ??
        switch (p.objetivo) {
          Objetivo.perder => _redondear(p.pesoKg * 0.945, 0.5),
          Objetivo.mantener => p.pesoKg,
          Objetivo.ganar => _redondear(p.pesoKg * 1.03, 0.5),
        };
    final kgSemana = p.objetivo == Objetivo.ganar ? 0.25 : p.ritmo.kgSemana;
    final semanas = p.objetivo == Objetivo.mantener ? 0.0 : (pesoMeta - p.pesoKg).abs() / kgSemana;

    return Plan(
      reposo: reposo,
      gasto: gasto,
      ajuste: ajuste,
      metas: Metas(kcal: kcal, proteina: proteina, carb: carb, grasa: grasa),
      pesoMeta: pesoMeta,
      semanas: semanas,
    );
  }

  final double reposo;
  final double gasto;

  /// Déficit (negativo) o superávit en kcal.
  final double ajuste;
  final Metas metas;
  final double pesoMeta;
  final double semanas;

  /// Fecha aproximada en que se llegaría al peso meta.
  DateTime llegada(DateTime desde) => desde.add(Duration(days: (semanas * 7).round()));

  static double _redondear(double v, double paso) => (v / paso).round() * paso;
}

/// «principios de enero», «mediados de marzo», «finales de diciembre».
String epocaDelMes(DateTime d) {
  final parte = d.day <= 10 ? 'principios' : (d.day <= 20 ? 'mediados' : 'finales');
  return '$parte de ${nombreMes(d.month)}';
}
