import '../../core/unidades.dart';
import '../../data/diario_store.dart' show soloDia;
import '../../data/estadisticas.dart';
import '../../data/models.dart';

enum DestinoAviso { cena, diario, progreso }

enum TipoAviso { cena, proteina, racha, peso, resumen }

/// Un aviso de la bandeja de notificaciones.
class Aviso {
  const Aviso({
    required this.id,
    required this.tipo,
    required this.fecha,
    required this.titulo,
    required this.texto,
    required this.destino,
    this.soloDia = false,
  });

  /// Estable entre sesiones (tipo + fecha) para recordar si se leyó.
  final String id;
  final TipoAviso tipo;
  final DateTime fecha;
  final String titulo;
  final String texto;
  final DestinoAviso destino;

  /// No tiene hora propia (p. ej. el peso, que se guarda por día).
  final bool soloDia;
}

String _clave(DateTime d) => '${d.year}-${d.month}-${d.day}';

/// Avisos de hoy y ayer a partir de los datos del usuario. Son las reglas
/// del diseño (Notificaciones.dc.html): cena sin registrar a partir de las
/// 19:30, proteína baja por la tarde, racha, peso y resumen de los lunes.
List<Aviso> generarAvisos({
  required List<Registro> historial,
  required List<RegistroPeso> pesos,
  required Metas metas,
  required DateTime ahora,
  Unidades unidades = Unidades.metrico,
}) {
  final hoy = soloDia(ahora);
  final ayer = hoy.subtract(const Duration(days: 1));
  final e = Estadisticas(historial, hoy: hoy, metas: metas);
  final avisos = <Aviso>[];

  for (final dia in [hoy, ayer]) {
    final esHoy = dia == hoy;
    final total = e.delDia(dia);
    final registros = historial.where((r) => soloDia(r.fecha) == dia);

    final horaCena = DateTime(dia.year, dia.month, dia.day, 19, 30);
    final cenaHecha = registros.any((r) => r.comida == Comida.cena);
    if (!cenaHecha && !ahora.isBefore(horaCena) && esHoy) {
      final quedan = (metas.kcal - total.kcal).clamp(0.0, double.infinity);
      avisos.add(
        Aviso(
          id: 'cena-${_clave(dia)}',
          tipo: TipoAviso.cena,
          fecha: horaCena,
          titulo: 'Es hora de registrar la cena',
          texto: 'Te quedan ${unidades.energia(quedan)} para llegar a tu meta de hoy.',
          destino: DestinoAviso.cena,
        ),
      );
    }

    final horaProteina = DateTime(dia.year, dia.month, dia.day, 16, 5);
    final pct = metas.proteina == 0 ? 1.0 : total.proteina / metas.proteina;
    if (esHoy && !ahora.isBefore(horaProteina) && total.kcal > 0 && pct < 0.75) {
      avisos.add(
        Aviso(
          id: 'proteina-${_clave(dia)}',
          tipo: TipoAviso.proteina,
          fecha: horaProteina,
          titulo: 'Vas al ${(pct * 100).round()}% de tu proteína',
          texto: 'Añade una fuente de proteína en la cena para acercarte a ${metas.proteina.round()} g.',
          destino: DestinoAviso.diario,
        ),
      );
    }

    final racha = Estadisticas(historial, hoy: dia, metas: metas).racha;
    if (racha >= 3 && e.registro(dia)) {
      avisos.add(
        Aviso(
          id: 'racha-${_clave(dia)}',
          tipo: TipoAviso.racha,
          fecha: DateTime(dia.year, dia.month, dia.day, 8),
          titulo: '¡$racha días seguidos!',
          texto: 'Llevas $racha días registrando tus comidas. ¡Sigue así!',
          destino: DestinoAviso.progreso,
        ),
      );
    }

    final idx = pesos.indexWhere((p) => soloDia(p.fecha) == dia);
    if (idx >= 0) {
      final p = pesos[idx];
      final anterior = idx > 0 ? pesos[idx - 1] : null;
      var texto = '¡Buen hábito! Registrar tu peso te ayuda a ver la tendencia.';
      if (anterior != null) {
        final d = p.kg - anterior.kg;
        final cuando = 'que el ${_diaSemana(anterior.fecha)}';
        texto = d.abs() < 0.05
            ? 'Igual $cuando.'
            : '${unidades.peso(d.abs())} ${d < 0 ? 'menos' : 'más'} $cuando.${d < 0 ? ' ¡Sigue así!' : ''}';
      }
      avisos.add(
        Aviso(
          id: 'peso-${_clave(dia)}',
          tipo: TipoAviso.peso,
          fecha: dia,
          soloDia: true,
          titulo: 'Peso registrado: ${unidades.peso(p.kg)}',
          texto: texto,
          destino: DestinoAviso.progreso,
        ),
      );
    }

    // El lunes llega el resumen de la semana anterior.
    if (dia.weekday == DateTime.monday) {
      final semana = Estadisticas(historial, hoy: dia.subtract(const Duration(days: 1)), metas: metas);
      final m = semana.diasEnMeta;
      if (m.conRegistro > 0) {
        avisos.add(
          Aviso(
            id: 'resumen-${_clave(dia)}',
            tipo: TipoAviso.resumen,
            fecha: DateTime(dia.year, dia.month, dia.day, 9),
            titulo: 'Tu resumen semanal está listo',
            texto:
                'Media de ${unidades.energia(semana.mediaSemana.kcal)} y ${m.enMeta} de ${m.conRegistro} días dentro de tu meta.',
            destino: DestinoAviso.progreso,
          ),
        );
      }
    }
  }

  avisos.sort((a, b) => b.fecha.compareTo(a.fecha));
  return avisos;
}

const _dias = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
String _diaSemana(DateTime d) => _dias[d.weekday - 1];
