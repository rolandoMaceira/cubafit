import '../../data/diario_store.dart' show soloDia;
import '../../data/models.dart';

enum EstadoDiaRacha { registrado, comodin, hoy, sinRegistro }

/// Racha flexible (Racha.dc.html): cada mes hay [porMes] comodines que
/// cubren, si está activado, los días en que no se registró nada.
class RachaFlexible {
  RachaFlexible._(this.hoy, this.porMes, this.dias, this.comodinesUsadosEsteMes, this._estados);

  factory RachaFlexible(List<Registro> historial, {required DateTime hoy, bool automatico = true, int porMes = 2}) {
    final h = soloDia(hoy);
    final registrados = {for (final r in historial) soloDia(r.fecha)};
    final primero = registrados.isEmpty ? h : registrados.reduce((a, b) => a.isBefore(b) ? a : b);
    final estados = <DateTime, EstadoDiaRacha>{};
    final usados = <int, int>{};
    int mes(DateTime d) => d.year * 12 + d.month;

    // Hoy todavía se puede registrar: si no hay nada, la racha sigue desde ayer.
    var n = 0;
    if (registrados.contains(h)) {
      estados[h] = EstadoDiaRacha.registrado;
      n = 1;
    } else {
      estados[h] = EstadoDiaRacha.hoy;
    }
    for (var d = h.subtract(const Duration(days: 1)); !d.isBefore(primero); d = d.subtract(const Duration(days: 1))) {
      if (registrados.contains(d)) {
        estados[d] = EstadoDiaRacha.registrado;
        n++;
      } else if (automatico && (usados[mes(d)] ?? 0) < porMes) {
        estados[d] = EstadoDiaRacha.comodin;
        usados[mes(d)] = (usados[mes(d)] ?? 0) + 1;
      } else {
        break;
      }
    }
    return RachaFlexible._(h, porMes, n, usados[mes(h)] ?? 0, estados);
  }

  final DateTime hoy;
  final int porMes;

  /// Días registrados seguidos (los comodines la sostienen, no suman).
  final int dias;
  final int comodinesUsadosEsteMes;
  final Map<DateTime, EstadoDiaRacha> _estados;

  int get comodinesDisponibles => porMes - comodinesUsadosEsteMes;

  EstadoDiaRacha estado(DateTime d) => _estados[soloDia(d)] ?? EstadoDiaRacha.sinRegistro;

  /// Los últimos [n] días, del más antiguo a hoy.
  List<DateTime> ultimos(int n) => [for (var i = n - 1; i >= 0; i--) hoy.subtract(Duration(days: i))];

  static const hitos = [3, 7, 14, 30, 60, 100, 200, 365];

  /// Próxima insignia de racha.
  int get proximoHito => hitos.firstWhere((h) => h > dias, orElse: () => dias + 100);
}
