import '../../core/fechas.dart';
import '../../data/diario_store.dart' show soloDia;
import '../../data/estadisticas.dart';
import '../../data/models.dart';
import '../onboarding/plan.dart' show Objetivo;

/// De qué trata un consejo del coach: decide el color, el ícono y a dónde
/// lleva su botón (si tiene).
enum TipoInsight { findeCalorias, proteinaMejora, cenaTarde, pesoEstancado, buenaSemana }

class InsightCoach {
  const InsightCoach({required this.tipo, required this.titulo, required this.cuerpo, this.accionTexto});

  final TipoInsight tipo;
  final String titulo;
  final String cuerpo;

  /// Texto del botón; nulo si el consejo no lleva a ningún sitio.
  final String? accionTexto;
}

class RetoCoach {
  const RetoCoach({required this.id, required this.texto});

  /// Estable dentro de la semana (se combina con la fecha del lunes al
  /// guardar si hace falta que la marca se olvide la semana siguiente).
  final String id;
  final String texto;
}

class CoachSemana {
  const CoachSemana({
    required this.puntuacion,
    required this.saludo,
    required this.resumen,
    required this.insights,
    required this.retos,
    required this.lunes,
  });

  /// De 0 a 10.
  final int puntuacion;
  final String saludo;
  final String resumen;
  final List<InsightCoach> insights;
  final List<RetoCoach> retos;

  /// Lunes de la semana que resume (para fechar la pantalla y las marcas).
  final DateTime lunes;
}

/// Analiza la semana en curso a partir del historial real: fines de semana
/// más altos en calorías, si la proteína mejoró, cenas tardías y si el peso
/// lleva varias semanas casi igual. Todo puro para poder probarlo con datos
/// fijos, como en [Estadisticas].
CoachSemana calcularCoach({
  required List<Registro> historial,
  required List<RegistroPeso> pesos,
  required Metas metas,
  required DateTime hoy,
  required String nombre,
  required Objetivo objetivo,
}) {
  final e = Estadisticas(historial, hoy: hoy, metas: metas);
  final semana = e.semana;
  final cerrados = semana.where((d) => !d.isAfter(hoy) && e.registro(d)).toList();
  final finde = cerrados.where((d) => d.weekday >= 6).toList();
  final entreSemana = cerrados.where((d) => d.weekday < 6).toList();

  double mediaKcal(List<DateTime> dias) =>
      dias.isEmpty ? 0 : dias.fold(0.0, (a, d) => a + e.delDia(d).kcal) / dias.length;
  final kcalFinde = mediaKcal(finde), kcalSemana = mediaKcal(entreSemana);

  final insights = <InsightCoach>[];

  if (finde.length >= 2 && entreSemana.length >= 2 && kcalFinde - kcalSemana > 250) {
    insights.add(
      InsightCoach(
        tipo: TipoInsight.findeCalorias,
        titulo: 'Los fines de semana comes ~${miles(kcalFinde - kcalSemana)} kcal más',
        cuerpo:
            'Sábado y domingo sueles superar bastante tu media entre semana, sobre todo en la cena. '
            'Planificarla con antelación ayuda mucho.',
        accionTexto: 'Planificar la cena del sábado',
      ),
    );
  }

  final semanaPrevia = e.mediaEntre(semana.first.subtract(const Duration(days: 7)), semana.first.subtract(const Duration(days: 1)));
  final protActual = e.mediaSemana.proteina;
  if (protActual > 0 && semanaPrevia.proteina > 0 && protActual - semanaPrevia.proteina >= 8) {
    insights.add(
      InsightCoach(
        tipo: TipoInsight.proteinaMejora,
        titulo: 'Tu proteína subió: ${protActual.round()} g de media',
        cuerpo:
            '${(protActual - semanaPrevia.proteina).round()} g más que la semana pasada. '
            'Ya estás al ${metas.proteina == 0 ? 0 : (protActual / metas.proteina * 100).round()} % de tu meta.',
      ),
    );
  }

  final desde7 = soloDia(hoy).subtract(const Duration(days: 6));
  final diasTarde = <DateTime>{
    for (final r in historial)
      if (r.comida == Comida.cena && r.fecha.hour >= 22 && !soloDia(r.fecha).isBefore(desde7) && !r.fecha.isAfter(hoy))
        soloDia(r.fecha),
  };
  if (diasTarde.length >= 2) {
    insights.add(
      InsightCoach(
        tipo: TipoInsight.cenaTarde,
        titulo: 'Cenaste tarde ${diasTarde.length} días',
        cuerpo: 'Después de las 22:00 sueles comer porciones más grandes. Intenta cenar antes de las 21:30.',
      ),
    );
  }

  final desde21 = soloDia(hoy).subtract(const Duration(days: 21));
  final pesosVentana = pesos.where((p) => !p.fecha.isBefore(desde21)).toList()
    ..sort((a, b) => a.fecha.compareTo(b.fecha));
  if (objetivo != Objetivo.mantener && pesosVentana.length >= 3) {
    final cambio = pesosVentana.last.kg - pesosVentana.first.kg;
    final semanasVentana = pesosVentana.last.fecha.difference(pesosVentana.first.fecha).inDays / 7;
    if (semanasVentana >= 2 && cambio.abs() < 0.3) {
      insights.add(
        InsightCoach(
          tipo: TipoInsight.pesoEstancado,
          titulo: 'Tu peso lleva ${semanasVentana.round()} semanas casi igual',
          cuerpo:
              'Has ${objetivo == Objetivo.perder ? 'bajado' : 'subido'} solo ${cambio.abs().toStringAsFixed(1)} kg '
              'desde el ${diaMes(pesosVentana.first.fecha)}. Podemos ajustar tus metas.',
          accionTexto: 'Revisar ajuste de metas',
        ),
      );
    }
  }

  final enMeta = e.diasEnMeta;
  if (insights.isEmpty) {
    insights.add(
      InsightCoach(
        tipo: TipoInsight.buenaSemana,
        titulo: enMeta.conRegistro == 0 ? 'Aún no hay suficientes registros' : '${enMeta.enMeta} de ${enMeta.conRegistro} días en tu meta',
        cuerpo: enMeta.conRegistro == 0
            ? 'Registra tus comidas esta semana para que tu coach pueda darte consejos.'
            : 'Sigue así: registrar cada comida es lo que más ayuda a ver patrones.',
      ),
    );
  }

  final puntuacion = enMeta.conRegistro == 0 ? 5 : (enMeta.enMeta / enMeta.conRegistro * 10).round().clamp(0, 10);
  final primerNombre = nombre.trim().isEmpty ? '' : ', ${nombre.trim().split(' ').first}';
  final saludo = puntuacion >= 7
      ? '¡Buena semana$primerNombre!'
      : (puntuacion >= 4 ? 'Semana irregular$primerNombre' : 'Vamos a mejorar esta semana$primerNombre');

  final accionables = insights.where((i) => i.accionTexto != null).length;
  final resumen = enMeta.conRegistro == 0
      ? 'Registra tus comidas para que tu coach pueda seguir tu semana.'
      : '${enMeta.enMeta} de ${enMeta.conRegistro} días en meta'
            '${accionables == 0 ? '.' : (accionables == 1 ? '. Hay algo que te ayudaría a avanzar más.' : '. Hay $accionables cosas que te ayudarían a avanzar más.')}';

  final retos = <RetoCoach>[];
  if (insights.any((i) => i.tipo == TipoInsight.findeCalorias)) {
    retos.add(const RetoCoach(id: 'finde', texto: 'Registrar todas las comidas del fin de semana'));
  }
  if (e.mediaSemana.proteina > 0 && e.mediaSemana.proteina < metas.proteina * 0.85) {
    retos.add(const RetoCoach(id: 'proteina', texto: 'Sumar más proteína a tus comidas'));
  }
  if (insights.any((i) => i.tipo == TipoInsight.cenaTarde)) {
    retos.add(const RetoCoach(id: 'cena_tarde', texto: 'Cenar antes de las 21:30'));
  }
  for (final relleno in const [
    RetoCoach(id: 'verdura_cena', texto: 'Añadir verdura en la cena 5 días'),
    RetoCoach(id: 'agua', texto: 'Beber 2 L de agua al día'),
  ]) {
    if (retos.length >= 3) break;
    if (retos.every((r) => r.id != relleno.id)) retos.add(relleno);
  }

  return CoachSemana(
    puntuacion: puntuacion,
    saludo: saludo,
    resumen: resumen,
    insights: insights,
    retos: retos.take(3).toList(),
    lunes: semana.first,
  );
}
