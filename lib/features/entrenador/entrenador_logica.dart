import 'dart:math' as math;

/// Qué quiere lograr la persona con el entrenamiento.
enum MetaEntreno {
  masa('Ganar masa muscular', 'Volumen: más series y comer en superávit'),
  grasa('Quemar grasa', 'Definición: descansos cortos y cardio al final'),
  fuerza('Ganar fuerza', 'Pocas repeticiones, mucho peso, descansos largos'),
  forma('Estar en forma', 'Salud general, tonificar y mantener');

  const MetaEntreno(this.etiqueta, this.pista);
  final String etiqueta;
  final String pista;
}

enum NivelEntreno {
  principiante('Principiante', 'Menos de 1 año'),
  intermedio('Intermedio', '1 a 3 años'),
  avanzado('Avanzado', 'Más de 3 años');

  const NivelEntreno(this.etiqueta, this.pista);
  final String etiqueta;
  final String pista;
}

/// Zona del cuerpo a la que dar más prioridad.
enum EnfoqueEntreno {
  equilibrado('Todo el cuerpo', 'Sin prioridades', []),
  superior('Pecho y espalda', 'Torso más ancho', [Grupo.pecho, Grupo.espalda]),
  brazos('Brazos y hombros', 'Bíceps, tríceps y hombros', [Grupo.hombros, Grupo.biceps, Grupo.triceps]),
  piernas('Piernas y glúteos', 'Tren inferior', [Grupo.cuadriceps, Grupo.femorales, Grupo.gluteos]);

  const EnfoqueEntreno(this.etiqueta, this.pista, this.grupos);
  final String etiqueta;
  final String pista;
  final List<Grupo> grupos;
}

enum Grupo {
  pecho('Pecho'),
  espalda('Espalda'),
  hombros('Hombros'),
  biceps('Bíceps'),
  triceps('Tríceps'),
  cuadriceps('Cuádriceps'),
  femorales('Femorales'),
  gluteos('Glúteos'),
  pantorrillas('Pantorrillas'),
  core('Abdomen');

  const Grupo(this.etiqueta);
  final String etiqueta;
}

/// Lo que la persona eligió; con esto la rutina se vuelve a generar igual.
class ConfigEntreno {
  const ConfigEntreno({
    this.dias = 4,
    this.meta = MetaEntreno.masa,
    this.nivel = NivelEntreno.principiante,
    this.enfoque = EnfoqueEntreno.equilibrado,
    this.minutos = 60,
    this.notas = '',
  });

  /// Días por semana en el gimnasio (2 a 6).
  final int dias;
  final MetaEntreno meta;
  final NivelEntreno nivel;
  final EnfoqueEntreno enfoque;

  /// Duración de cada sesión: 45, 60 o 75.
  final int minutos;

  /// Lo que la persona le cuenta al entrenador: lesiones, equipo, gustos.
  final String notas;

  ConfigEntreno copyWith({
    int? dias,
    MetaEntreno? meta,
    NivelEntreno? nivel,
    EnfoqueEntreno? enfoque,
    int? minutos,
    String? notas,
  }) => ConfigEntreno(
    dias: dias ?? this.dias,
    meta: meta ?? this.meta,
    nivel: nivel ?? this.nivel,
    enfoque: enfoque ?? this.enfoque,
    minutos: minutos ?? this.minutos,
    notas: notas ?? this.notas,
  );

  Map<String, dynamic> toJson() => {
    'dias': dias,
    'meta': meta.name,
    'nivel': nivel.name,
    'enfoque': enfoque.name,
    'minutos': minutos,
    if (notas.isNotEmpty) 'notas': notas,
  };

  /// Lo que falte o venga raro queda con el valor por defecto.
  factory ConfigEntreno.fromJson(Object? json) {
    if (json is! Map) return const ConfigEntreno();
    T de<T extends Enum>(List<T> values, Object? name, T porDefecto) =>
        values.where((v) => v.name == name).firstOrNull ?? porDefecto;
    const base = ConfigEntreno();
    return ConfigEntreno(
      dias: ((json['dias'] as num?)?.toInt() ?? base.dias).clamp(2, 6),
      meta: de(MetaEntreno.values, json['meta'], base.meta),
      nivel: de(NivelEntreno.values, json['nivel'], base.nivel),
      enfoque: de(EnfoqueEntreno.values, json['enfoque'], base.enfoque),
      minutos: const [45, 60, 75].contains(json['minutos']) ? json['minutos'] as int : base.minutos,
      notas: _limpiarNotas(json['notas']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ConfigEntreno &&
      other.dias == dias &&
      other.meta == meta &&
      other.nivel == nivel &&
      other.enfoque == enfoque &&
      other.minutos == minutos &&
      other.notas == notas;

  @override
  int get hashCode => Object.hash(dias, meta, nivel, enfoque, minutos, notas);
}

String _limpiarNotas(Object? v) {
  if (v is! String) return '';
  final t = v.trim();
  return t.substring(0, math.min(300, t.length));
}

class _Ejercicio {
  const _Ejercicio(this.nombre, {this.compuesto = false});

  final String nombre;
  final bool compuesto;
}

/// Ejercicios de gimnasio por grupo, de más a menos importante.
const _catalogo = <Grupo, List<_Ejercicio>>{
  Grupo.pecho: [
    _Ejercicio('Press de banca con barra', compuesto: true),
    _Ejercicio('Press inclinado con mancuernas', compuesto: true),
    _Ejercicio('Aperturas en polea o máquina'),
    _Ejercicio('Fondos asistidos en paralelas', compuesto: true),
  ],
  Grupo.espalda: [
    _Ejercicio('Jalón al pecho', compuesto: true),
    _Ejercicio('Remo con barra o mancuerna', compuesto: true),
    _Ejercicio('Remo en polea baja', compuesto: true),
    _Ejercicio('Pullover en polea'),
  ],
  Grupo.hombros: [
    _Ejercicio('Press militar con mancuernas', compuesto: true),
    _Ejercicio('Elevaciones laterales'),
    _Ejercicio('Pájaros (deltoide posterior)'),
    _Ejercicio('Press Arnold', compuesto: true),
  ],
  Grupo.biceps: [
    _Ejercicio('Curl con barra Z'),
    _Ejercicio('Curl martillo'),
    _Ejercicio('Curl en banco inclinado'),
  ],
  Grupo.triceps: [
    _Ejercicio('Extensión en polea (pushdown)'),
    _Ejercicio('Press francés'),
    _Ejercicio('Extensión sobre la cabeza'),
  ],
  Grupo.cuadriceps: [
    _Ejercicio('Sentadilla con barra', compuesto: true),
    _Ejercicio('Prensa de piernas', compuesto: true),
    _Ejercicio('Zancadas con mancuernas', compuesto: true),
    _Ejercicio('Extensión de cuádriceps'),
  ],
  Grupo.femorales: [
    _Ejercicio('Peso muerto rumano', compuesto: true),
    _Ejercicio('Curl femoral tumbado'),
    _Ejercicio('Curl femoral sentado'),
  ],
  Grupo.gluteos: [
    _Ejercicio('Hip thrust con barra', compuesto: true),
    _Ejercicio('Sentadilla búlgara', compuesto: true),
    _Ejercicio('Patada de glúteo en polea'),
  ],
  Grupo.pantorrillas: [_Ejercicio('Elevación de talones de pie'), _Ejercicio('Elevación de talones sentado')],
  Grupo.core: [
    _Ejercicio('Plancha'),
    _Ejercicio('Elevación de piernas colgado'),
    _Ejercicio('Crunch en polea'),
  ],
};

enum TipoSesion {
  cuerpo('Cuerpo completo', [
    Grupo.cuadriceps,
    Grupo.pecho,
    Grupo.espalda,
    Grupo.femorales,
    Grupo.hombros,
    Grupo.core,
    Grupo.gluteos,
  ]),
  empuje('Empuje', [Grupo.pecho, Grupo.pecho, Grupo.hombros, Grupo.hombros, Grupo.triceps, Grupo.triceps, Grupo.core]),
  tiron('Tirón', [
    Grupo.espalda,
    Grupo.espalda,
    Grupo.espalda,
    Grupo.biceps,
    Grupo.biceps,
    Grupo.hombros,
    Grupo.core,
  ]),
  pierna('Piernas', [
    Grupo.cuadriceps,
    Grupo.femorales,
    Grupo.gluteos,
    Grupo.cuadriceps,
    Grupo.pantorrillas,
    Grupo.core,
    Grupo.gluteos,
  ]),
  superior('Tren superior', [
    Grupo.pecho,
    Grupo.espalda,
    Grupo.hombros,
    Grupo.espalda,
    Grupo.biceps,
    Grupo.triceps,
    Grupo.pecho,
  ]),
  inferior('Tren inferior', [
    Grupo.cuadriceps,
    Grupo.femorales,
    Grupo.gluteos,
    Grupo.pantorrillas,
    Grupo.core,
    Grupo.cuadriceps,
    Grupo.gluteos,
  ]);

  const TipoSesion(this.etiqueta, this._slots);
  final String etiqueta;
  final List<Grupo> _slots;
}

class EjercicioPlan {
  const EjercicioPlan({
    required this.nombre,
    required this.grupo,
    required this.series,
    required this.reps,
    required this.descansoSeg,
    this.nota,
  });

  final String nombre;
  final Grupo grupo;

  /// Consejo corto de técnica o variante (lo escribe la IA).
  final String? nota;
  final int series;

  /// «8–10», «12–15», «3–5».
  final String reps;
  final int descansoSeg;

  String get descanso => descansoSeg >= 90
      ? '${descansoSeg ~/ 60}:${(descansoSeg % 60).toString().padLeft(2, '0')} min'
      : '$descansoSeg s';
}

class SesionPlan {
  const SesionPlan({
    required this.indice,
    required this.nombre,
    required this.diaSemana,
    required this.ejercicios,
    this.cardio,
  });

  /// 0 = primera sesión de la semana.
  final int indice;

  /// «Empuje», «Tren inferior»…
  final String nombre;

  /// Día sugerido: 1 = lunes … 7 = domingo.
  final int diaSemana;
  final List<EjercicioPlan> ejercicios;

  /// Cardio para después de las pesas (solo en definición).
  final String? cardio;

  /// Título corto: «Día 2 · Tirón».
  String get titulo => 'Día ${indice + 1} · $nombre';

  Set<Grupo> get grupos => {for (final e in ejercicios) e.grupo};

  /// Minutos aproximados: series de trabajo más descansos (45 s por serie) y calentamiento.
  int get minutosAprox {
    var seg = 8 * 60;
    for (final e in ejercicios) {
      seg += e.series * (45 + e.descansoSeg);
    }
    if (cardio != null) seg += 12 * 60;
    return (seg / 60 / 5).round() * 5;
  }
}

class Rutina {
  const Rutina({
    required this.config,
    required this.sesiones,
    required this.consejos,
    this.titulo,
    this.esIA = false,
  });

  final ConfigEntreno config;

  /// Nombre que le dio la IA a la rutina; sin él se usa el reparto estándar.
  final String? titulo;

  /// Si la armó la IA en vez del generador fijo.
  final bool esIA;
  final List<SesionPlan> sesiones;
  final List<String> consejos;

  String get nombreSplit => titulo ?? _splitEstandar;

  String get _splitEstandar => switch (config.dias) {
    2 => 'Cuerpo completo ×2',
    3 => config.nivel == NivelEntreno.principiante ? 'Cuerpo completo ×3' : 'Empuje · Tirón · Piernas',
    4 => 'Tren superior / inferior ×2',
    5 => 'Empuje · Tirón · Piernas + Superior / Inferior',
    _ => 'Empuje · Tirón · Piernas ×2',
  };
}

const _nombresDia = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];

String nombreDiaSemana(int d) => _nombresDia[d - 1];

/// Reparte las sesiones de la semana según los días de gimnasio.
List<TipoSesion> _tiposPara(ConfigEntreno c) => switch (c.dias) {
  2 => [TipoSesion.cuerpo, TipoSesion.cuerpo],
  3 =>
    c.nivel == NivelEntreno.principiante
        ? [TipoSesion.cuerpo, TipoSesion.cuerpo, TipoSesion.cuerpo]
        : [TipoSesion.empuje, TipoSesion.tiron, TipoSesion.pierna],
  4 => [TipoSesion.superior, TipoSesion.inferior, TipoSesion.superior, TipoSesion.inferior],
  5 => [TipoSesion.empuje, TipoSesion.tiron, TipoSesion.pierna, TipoSesion.superior, TipoSesion.inferior],
  _ => [
    TipoSesion.empuje,
    TipoSesion.tiron,
    TipoSesion.pierna,
    TipoSesion.empuje,
    TipoSesion.tiron,
    TipoSesion.pierna,
  ],
};

/// Días de la semana (1 = lunes) con descanso repartido.
const _diasPara = {
  2: [1, 4],
  3: [1, 3, 5],
  4: [1, 2, 4, 5],
  5: [1, 2, 3, 5, 6],
  6: [1, 2, 3, 4, 5, 6],
};

/// Arma la rutina semanal para [c]. Es determinista: la misma configuración
/// siempre da la misma rutina.
Rutina generarRutina(ConfigEntreno c) {
  final tipos = _tiposPara(c);
  final dias = _diasPara[c.dias]!;
  final repeticiones = <TipoSesion, int>{};
  final sesiones = <SesionPlan>[];
  for (final (i, tipo) in tipos.indexed) {
    final vez = repeticiones.update(tipo, (v) => v + 1, ifAbsent: () => 0);
    sesiones.add(
      SesionPlan(
        indice: i,
        nombre: tipo.etiqueta,
        diaSemana: dias[i],
        ejercicios: _ejerciciosDe(tipo, vez, c),
        cardio: _cardio(c, i),
      ),
    );
  }
  return Rutina(config: c, sesiones: sesiones, consejos: _consejosEntreno(c));
}

int _cuantosEjercicios(ConfigEntreno c) => switch (c.minutos) {
  45 => 5,
  75 => 7,
  _ => 6,
};

List<EjercicioPlan> _ejerciciosDe(TipoSesion tipo, int vez, ConfigEntreno c) {
  final maximo = _cuantosEjercicios(c);
  var slots = [...tipo._slots];
  final foco = c.enfoque.grupos;

  // Si hay que recortar, se quitan primero los grupos que no son del enfoque.
  while (slots.length > maximo) {
    final idx = slots.lastIndexWhere((g) => !foco.contains(g));
    slots.removeAt(idx == -1 ? slots.length - 1 : idx);
  }

  final usados = <Grupo, int>{};
  final salida = <EjercicioPlan>[];
  for (final g in slots) {
    final lista = _catalogo[g]!;
    final n = usados.update(g, (v) => v + 1, ifAbsent: () => 0);
    // La segunda sesión del mismo tipo arranca más adelante en la lista.
    final e = lista[(n + vez * 2) % lista.length];
    final esFoco = foco.contains(g);
    salida.add(
      EjercicioPlan(
        nombre: e.nombre,
        grupo: g,
        series: _series(c, e.compuesto, esFoco),
        reps: _reps(c.meta, e.compuesto),
        descansoSeg: _descanso(c.meta, e.compuesto),
      ),
    );
  }
  return salida;
}

int _series(ConfigEntreno c, bool compuesto, bool foco) {
  var s = switch (c.meta) {
    MetaEntreno.masa => compuesto ? 4 : 3,
    MetaEntreno.fuerza => compuesto ? 5 : 3,
    MetaEntreno.grasa => 3,
    MetaEntreno.forma => 3,
  };
  s += switch (c.nivel) {
    NivelEntreno.principiante => compuesto ? -1 : 0,
    NivelEntreno.intermedio => 0,
    NivelEntreno.avanzado => 1,
  };
  if (foco) s += 1;
  return s.clamp(2, 6);
}

String _reps(MetaEntreno meta, bool compuesto) => switch (meta) {
  MetaEntreno.masa => compuesto ? '6–10' : '10–15',
  MetaEntreno.fuerza => compuesto ? '3–5' : '8–10',
  MetaEntreno.grasa => compuesto ? '10–12' : '12–15',
  MetaEntreno.forma => compuesto ? '8–12' : '12–15',
};

int _descanso(MetaEntreno meta, bool compuesto) => switch (meta) {
  MetaEntreno.masa => compuesto ? 90 : 60,
  MetaEntreno.fuerza => compuesto ? 180 : 90,
  MetaEntreno.grasa => 45,
  MetaEntreno.forma => compuesto ? 75 : 60,
};

String? _cardio(ConfigEntreno c, int sesion) {
  if (c.meta != MetaEntreno.grasa) return null;
  // Alterna intensidad para no cansar siempre igual.
  return sesion.isEven
      ? '12 min de intervalos: 30 s fuerte / 60 s suave (bici o elíptica)'
      : '15–20 min de caminata inclinada a ritmo constante';
}

List<String> _consejosEntreno(ConfigEntreno c) => [
  'Calienta 5–8 minutos y haz 1–2 series ligeras antes del primer ejercicio.',
  switch (c.meta) {
    MetaEntreno.masa =>
      'Cuando llegues al tope de repeticiones en todas las series, sube un poco el peso. Come en ligero superávit y duerme 7–9 horas.',
    MetaEntreno.grasa =>
      'Mantén el peso de los ejercicios aunque cueste: el músculo se protege entrenando duro y comiendo proteína en déficit.',
    MetaEntreno.fuerza =>
      'Descansa lo que marca la rutina: para mover pesos altos necesitas recuperarte entre series. Anota cada marca.',
    MetaEntreno.forma => 'Busca constancia antes que peso: terminar todas las sesiones de la semana vale más que una sesión épica.',
  },
  if (c.nivel == NivelEntreno.principiante)
    'Aprende bien la técnica con poco peso. Pide a alguien del gimnasio que te corrija las primeras semanas.',
  'Deja 1–2 repeticiones «en la recámara»: termina cada serie sintiendo que podrías hacer una o dos más con buena técnica.',
];

/// Texto que se manda a la IA con todo lo que sabe de la persona.
String descripcionParaIA(ConfigEntreno c, {double? pesoKg, int? edad, String? sexo}) => [
  'Días por semana en el gimnasio: ${c.dias}',
  'Meta: ${c.meta.etiqueta} (${c.meta.name})',
  'Experiencia: ${c.nivel.etiqueta} (${c.nivel.pista})',
  'Prioridad: ${c.enfoque.etiqueta}',
  'Tiempo por sesión: ${c.minutos} minutos',
  if (sexo != null) 'Sexo: $sexo',
  if (edad != null) 'Edad: $edad años',
  if (pesoKg != null) 'Peso: ${pesoKg.toStringAsFixed(1)} kg',
  if (c.notas.isNotEmpty) 'Notas del usuario (lesiones, equipo, gustos): ${c.notas}',
].join('\n');

/// Lee la rutina que devolvió la IA (o la guardada en la cuenta). Devuelve
/// nulo si no tiene sesiones válidas.
Rutina? rutinaDesdeJson(ConfigEntreno c, Object? json) {
  if (json is! Map) return null;
  final sesionesJson = json['sesiones'];
  if (sesionesJson is! List) return null;
  final sesiones = <SesionPlan>[];
  final dias = _diasPara[sesionesJson.length.clamp(2, 6)]!;
  for (final sj in sesionesJson.take(6)) {
    if (sj is! Map) continue;
    final ejercicios = <EjercicioPlan>[];
    for (final ej in (sj['ejercicios'] as List? ?? const []).take(10)) {
      if (ej is! Map || ej['nombre'] is! String) continue;
      final nota = ej['nota'];
      ejercicios.add(
        EjercicioPlan(
          nombre: ej['nombre'] as String,
          grupo: Grupo.values.where((g) => g.name == ej['grupo']).firstOrNull ?? Grupo.core,
          series: ((ej['series'] as num?)?.toInt() ?? 3).clamp(1, 8),
          reps: ej['reps']?.toString() ?? '10',
          descansoSeg: ((ej['descanso_seg'] as num?)?.toInt() ?? 60).clamp(20, 300),
          nota: nota is String && nota.isNotEmpty ? nota : null,
        ),
      );
    }
    if (ejercicios.isEmpty) continue;
    final i = sesiones.length;
    final cardio = sj['cardio'];
    sesiones.add(
      SesionPlan(
        indice: i,
        nombre: (sj['nombre'] as String?) ?? 'Sesión ${i + 1}',
        diaSemana: dias[math.min(i, dias.length - 1)],
        ejercicios: ejercicios,
        cardio: cardio is String && cardio.isNotEmpty ? cardio : null,
      ),
    );
  }
  if (sesiones.isEmpty) return null;
  return Rutina(
    config: c,
    sesiones: sesiones,
    titulo: json['titulo'] is String ? json['titulo'] as String : null,
    consejos: [
      for (final t in (json['consejos'] as List? ?? const []))
        if (t is String) t,
    ],
    esIA: true,
  );
}

/// La rutina en el formato que guarda la cuenta (el mismo que lee [rutinaDesdeJson]).
Map<String, dynamic> rutinaAJson(Rutina r) => {
  if (r.titulo != null) 'titulo': r.titulo,
  'sesiones': [
    for (final s in r.sesiones)
      {
        'nombre': s.nombre,
        if (s.cardio != null) 'cardio': s.cardio,
        'ejercicios': [
          for (final e in s.ejercicios)
            {
              'nombre': e.nombre,
              'grupo': e.grupo.name,
              'series': e.series,
              'reps': e.reps,
              'descanso_seg': e.descansoSeg,
              if (e.nota != null) 'nota': e.nota,
            },
        ],
      },
  ],
  'consejos': r.consejos,
};
