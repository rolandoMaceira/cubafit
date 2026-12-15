import '../../data/diario_store.dart' show soloDia;
import '../../data/models.dart';

/// Los recordatorios que se pueden activar.
enum TipoRecordatorio {
  desayuno('Desayuno', 8, 0),
  almuerzo('Almuerzo', 13, 0),
  cena('Cena', 21, 0),
  snack('Snack', 17, 0),
  pesarte('Pesarte', 7, 30);

  const TipoRecordatorio(this.nombre, this.horaFija, this.minutoFijo);
  final String nombre;
  final int horaFija;
  final int minutoFijo;

  Comida? get comida => switch (this) {
    desayuno => Comida.desayuno,
    almuerzo => Comida.almuerzo,
    cena => Comida.cena,
    snack => Comida.merienda,
    pesarte => null,
  };
}

/// Hora en minutos desde medianoche.
typedef Minutos = int;

String hhmm(Minutos m) => '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';

/// Configuración guardada en las preferencias de la cuenta.
class ConfigRecordatorios {
  const ConfigRecordatorios({
    this.inteligente = true,
    this.activos = const {},
    this.silencioDesde = 22 * 60 + 30,
    this.silencioHasta = 7 * 60,
  });

  final bool inteligente;

  /// «No molestar»: sin avisos desde esta hora hasta la siguiente (cruza la medianoche).
  final Minutos silencioDesde;
  final Minutos silencioHasta;

  /// Los que no aparecen están activos, salvo el snack.
  final Map<TipoRecordatorio, bool> activos;

  bool activo(TipoRecordatorio t) => activos[t] ?? t != TipoRecordatorio.snack;

  int get cuantosActivos => TipoRecordatorio.values.where(activo).length;

  ConfigRecordatorios con({
    bool? inteligente,
    TipoRecordatorio? cambiar,
    Minutos? silencioDesde,
    Minutos? silencioHasta,
  }) => ConfigRecordatorios(
    inteligente: inteligente ?? this.inteligente,
    activos: cambiar == null ? activos : {...activos, cambiar: !activo(cambiar)},
    silencioDesde: silencioDesde ?? this.silencioDesde,
    silencioHasta: silencioHasta ?? this.silencioHasta,
  );

  Map<String, dynamic> toJson() => {
    'inteligente': inteligente,
    'silencioDesde': silencioDesde,
    'silencioHasta': silencioHasta,
    'activos': {for (final e in activos.entries) e.key.name: e.value},
  };

  static Minutos? _minutos(Object? v) => v is int && v >= 0 && v < 24 * 60 ? v : null;

  factory ConfigRecordatorios.fromJson(Object? j) {
    if (j is! Map) return const ConfigRecordatorios();
    final a = j['activos'];
    return ConfigRecordatorios(
      inteligente: j['inteligente'] != false,
      silencioDesde: _minutos(j['silencioDesde']) ?? 22 * 60 + 30,
      silencioHasta: _minutos(j['silencioHasta']) ?? 7 * 60,
      activos: {
        if (a is Map)
          for (final t in TipoRecordatorio.values)
            if (a[t.name] is bool) t: a[t.name] as bool,
      },
    );
  }
}

/// Horario habitual de cada comida en las últimas tres semanas: la mediana
/// de la hora del primer registro de ese tipo en cada día.
class HorarioHabitual {
  HorarioHabitual(List<Registro> historial, {required DateTime hoy}) {
    final desde = soloDia(hoy).subtract(const Duration(days: 21));
    final primeros = <(DateTime, Comida, bool), Minutos>{};
    for (final r in historial.where((r) => !r.fecha.isBefore(desde))) {
      final finde = r.fecha.weekday >= DateTime.saturday;
      final k = (soloDia(r.fecha), r.comida, finde);
      final m = r.fecha.hour * 60 + r.fecha.minute;
      if (primeros[k] == null || m < primeros[k]!) primeros[k] = m;
    }
    for (final c in Comida.values) {
      _semana[c] = _mediana([
        for (final e in primeros.entries)
          if (e.key.$2 == c && !e.key.$3) e.value,
      ]);
      _finde[c] = _mediana([
        for (final e in primeros.entries)
          if (e.key.$2 == c && e.key.$3) e.value,
      ]);
    }
  }

  final _semana = <Comida, Minutos?>{};
  final _finde = <Comida, Minutos?>{};

  static Minutos? _mediana(List<Minutos> v) {
    if (v.length < 3) return null; // Pocos datos para aprender nada.
    v.sort();
    return v[v.length ~/ 2];
  }

  Minutos? entreSemana(Comida c) => _semana[c];
  Minutos? finDeSemana(Comida c) => _finde[c];

  /// Hora del aviso: la habitual más un margen, redondeada a 5 minutos.
  /// Sin datos suficientes se usa la hora fija.
  Minutos aviso(TipoRecordatorio t) {
    final c = t.comida;
    final base = c == null || t == TipoRecordatorio.snack ? null : entreSemana(c);
    if (base == null) return t.horaFija * 60 + t.minutoFijo;
    return ((base + 30) / 5).round() * 5;
  }

  /// «Sueles cenar a las 21:05 · fines de semana 22:00».
  String explicacion(TipoRecordatorio t) {
    if (t == TipoRecordatorio.snack) return 'Solo si vas bajo de proteína';
    if (t == TipoRecordatorio.pesarte) return 'Los lunes, al despertar';
    final c = t.comida!;
    final s = entreSemana(c);
    if (s == null) return 'Aún aprendemos tu horario';
    final verbo = switch (c) {
      Comida.desayuno => 'desayunar',
      Comida.almuerzo => 'comer',
      _ => 'cenar',
    };
    final f = finDeSemana(c);
    final extra = f != null && (f - s).abs() >= 30 ? ' · fines de semana ${hhmm(f)}' : '';
    return 'Sueles $verbo a las ${hhmm(s)}$extra';
  }
}
