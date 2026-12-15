import 'diario_store.dart' show soloDia;
import 'models.dart';

/// Cálculos sobre el historial para Progreso. Todo es puro para poder
/// probarlo con datos fijos.
class Estadisticas {
  Estadisticas(List<Registro> historial, {required this.hoy, required this.metas}) : _porDia = _agrupar(historial);

  final DateTime hoy;
  final Metas metas;
  final Map<DateTime, Nutrientes> _porDia;

  static Map<DateTime, Nutrientes> _agrupar(List<Registro> historial) {
    final m = <DateTime, Nutrientes>{};
    for (final r in historial) {
      final d = soloDia(r.fecha);
      m[d] = (m[d] ?? Nutrientes.cero) + r.nutrientes;
    }
    return m;
  }

  /// Total de un día (cero si no registró nada).
  Nutrientes delDia(DateTime d) => _porDia[soloDia(d)] ?? Nutrientes.cero;

  bool registro(DateTime d) => _porDia.containsKey(soloDia(d));

  /// Lunes a domingo de la semana de [hoy].
  List<DateTime> get semana {
    final lunes = soloDia(hoy).subtract(Duration(days: hoy.weekday - 1));
    return [for (var i = 0; i < 7; i++) DateTime(lunes.year, lunes.month, lunes.day + i)];
  }

  /// Días seguidos registrando hasta hoy. Si hoy aún no hay nada, la racha
  /// sigue viva desde ayer.
  int get racha {
    var d = soloDia(hoy);
    if (!registro(d)) d = DateTime(d.year, d.month, d.day - 1);
    var n = 0;
    while (registro(d)) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  /// Días de la semana con registros y cuántos no pasaron la meta.
  ({int enMeta, int conRegistro}) get diasEnMeta {
    var enMeta = 0, con = 0;
    for (final d in semana) {
      if (d.isAfter(hoy) || !registro(d)) continue;
      con++;
      if (delDia(d).kcal <= metas.kcal) enMeta++;
    }
    return (enMeta: enMeta, conRegistro: con);
  }

  /// Días cerrados (antes de hoy) con registros en [dias]; si no hay
  /// ninguno, cuenta hoy para no mostrar un vacío.
  List<DateTime> _cerrados(Iterable<DateTime> dias) {
    final h = soloDia(hoy);
    final antes = dias.where((d) => d.isBefore(h) && registro(d)).toList();
    if (antes.isNotEmpty) return antes;
    return dias.where((d) => d == h && registro(d)).toList();
  }

  Nutrientes _media(List<DateTime> dias) {
    if (dias.isEmpty) return Nutrientes.cero;
    return dias.fold(Nutrientes.cero, (acc, d) => acc + delDia(d)).escalar(1 / dias.length);
  }

  /// Media diaria de la semana (sin contar hoy, que va a medias).
  Nutrientes get mediaSemana => _media(_cerrados(semana));

  /// Media diaria de un rango de días.
  Nutrientes mediaEntre(DateTime desde, DateTime hasta) {
    final dias = <DateTime>[];
    for (var d = soloDia(desde); !d.isAfter(hasta); d = DateTime(d.year, d.month, d.day + 1)) {
      dias.add(d);
    }
    return _media(_cerrados(dias));
  }
}

/// Cambio de peso en la ventana: último menos el primero.
double? cambioDePeso(List<RegistroPeso> pesos) => pesos.length < 2 ? null : pesos.last.kg - pesos.first.kg;
