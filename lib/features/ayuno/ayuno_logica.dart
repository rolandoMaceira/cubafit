import '../../data/diario_store.dart' show soloDia;
import '../../data/habitos.dart';

enum FaseAyuno { sinEmpezar, ayunando, ventana, ventanaCerrada }

String hMin(Duration d) {
  final m = d.inMinutes.abs();
  return '${m ~/ 60} h ${(m % 60).toString().padLeft(2, '0')}';
}

String reloj(DateTime t) => '${t.hour}:${t.minute.toString().padLeft(2, '0')}';

/// Estado del ayuno ahora mismo, a partir de las sesiones guardadas.
class EstadoAyuno {
  EstadoAyuno(List<Ayuno> ayunos, {required this.ahora, required this.planHoras})
    : activo = ayunos.where((a) => a.activo).lastOrNull,
      ultimo = ayunos.where((a) => !a.activo).lastOrNull,
      _ayunos = ayunos;

  final DateTime ahora;

  /// Horas de ayuno del plan (14, 16 o 18).
  final int planHoras;
  final Ayuno? activo;
  final Ayuno? ultimo;
  final List<Ayuno> _ayunos;

  int get ventanaHoras => 24 - planHoras;

  FaseAyuno get fase {
    if (activo != null) return FaseAyuno.ayunando;
    final u = ultimo;
    if (u == null) return FaseAyuno.sinEmpezar;
    return ahora.isBefore(finVentana!) ? FaseAyuno.ventana : FaseAyuno.ventanaCerrada;
  }

  /// La ventana de comida empieza al terminar el último ayuno.
  DateTime? get inicioVentana => ultimo?.fin;
  DateTime? get finVentana => inicioVentana?.add(Duration(hours: ventanaHoras));

  /// Progreso del anillo (0–1).
  double get progreso => switch (fase) {
    FaseAyuno.ayunando => (activo!.duracion(ahora).inMinutes / (activo!.objetivoH * 60)).clamp(0, 1),
    FaseAyuno.ventana => (ahora.difference(inicioVentana!).inMinutes / (ventanaHoras * 60)).clamp(0, 1),
    FaseAyuno.ventanaCerrada => 1,
    FaseAyuno.sinEmpezar => 0,
  };

  /// Texto corto para la tarjeta de Inicio.
  String get resumen => switch (fase) {
    FaseAyuno.ayunando => 'Ayunando · llevas ${hMin(activo!.duracion(ahora))}',
    FaseAyuno.ventana => 'Ventana abierta · quedan ${hMin(finVentana!.difference(ahora))}',
    FaseAyuno.ventanaCerrada => 'Hora de empezar tu ayuno',
    FaseAyuno.sinEmpezar => 'Empieza tu primer ayuno',
  };

  /// Horas ayunadas por día de la semana actual (lunes a domingo), según
  /// el día en que terminó cada ayuno.
  List<double> semana() {
    final hoy = soloDia(ahora);
    final lunes = hoy.subtract(Duration(days: hoy.weekday - 1));
    return [
      for (var i = 0; i < 7; i++)
        _ayunos
            .where((a) => a.fin != null && soloDia(a.fin!) == lunes.add(Duration(days: i)))
            .fold(0.0, (m, a) => a.duracion(ahora).inMinutes / 60 > m ? a.duracion(ahora).inMinutes / 60 : m),
    ];
  }
}
