import 'dart:math' as math;

import '../../core/fechas.dart';
import '../../data/diario_store.dart' show soloDia;
import '../../data/estadisticas.dart';
import '../../data/models.dart';

/// Días con registro y cuántos de esos cumplieron la meta de kcal, en los
/// últimos [dias] (por defecto 3 semanas): «cumpliste 12 de 15 días».
({int enMeta, int conRegistro}) diasEnMetaUltimos({
  required List<Registro> historial,
  required Metas metas,
  required DateTime hoy,
  int dias = 21,
}) {
  final e = Estadisticas(historial, hoy: hoy, metas: metas);
  var enMeta = 0, con = 0;
  for (var i = 0; i < dias; i++) {
    final d = soloDia(hoy).subtract(Duration(days: i));
    if (!e.registro(d)) continue;
    con++;
    if (e.delDia(d).kcal <= metas.kcal) enMeta++;
  }
  return (enMeta: enMeta, conRegistro: con);
}

class OpcionAjusteMetas {
  const OpcionAjusteMetas({required this.titulo, required this.cuerpo, required this.recomendada, required this.metas});

  final String titulo;
  final String cuerpo;
  final bool recomendada;
  final Metas metas;
}

/// Baja el kcal de las metas manteniendo la proteína y repartiendo el
/// recorte entre carbos y grasas (igual que [Plan.calcular], pero al revés).
Metas _conMenosKcal(Metas m, double nuevoKcal) {
  final kcalProteina = m.proteina * 4;
  final restanteViejo = m.carb * 4 + m.grasa * 9;
  final restanteNuevo = math.max(0.0, nuevoKcal - kcalProteina);
  final f = restanteViejo == 0 ? 1.0 : restanteNuevo / restanteViejo;
  double redondear(double v) => (v * f / 5).round() * 5;
  return Metas(kcal: nuevoKcal, proteina: m.proteina, carb: redondear(m.carb), grasa: redondear(m.grasa));
}

/// Tres formas de reaccionar a un peso estancado: bajar un poco las
/// calorías (la recomendada), moverse más sin tocar las metas, o esperar.
/// Nunca baja de 1,500 kcal.
List<OpcionAjusteMetas> opcionesAjuste(Metas actuales) {
  final kcalReducido = math.max(1500.0, actuales.kcal - 150);
  final recorte = actuales.kcal - kcalReducido;
  return [
    OpcionAjusteMetas(
      titulo: recorte <= 0 ? 'Mantener tus metas' : 'Bajar ${miles(recorte)} kcal al día',
      cuerpo: recorte <= 0
          ? 'Ya estás en el mínimo recomendado de 1,500 kcal; no conviene bajar más.'
          : 'Tu meta pasa de ${miles(actuales.kcal)} a ${miles(kcalReducido)} kcal. Mantienes la proteína y '
                'reducimos un poco carbos y grasas.',
      recomendada: true,
      metas: recorte <= 0 ? actuales : _conMenosKcal(actuales, kcalReducido),
    ),
    OpcionAjusteMetas(
      titulo: 'Moverte un poco más',
      cuerpo: 'Mismas calorías, pero +2,000 pasos al día (unos 20 minutos de caminata).',
      recomendada: false,
      metas: actuales,
    ),
    OpcionAjusteMetas(
      titulo: 'Esperar 2 semanas más',
      cuerpo: 'A veces el peso se estanca por retención de líquidos. Seguimos igual y volvemos a revisar.',
      recomendada: false,
      metas: actuales,
    ),
  ];
}
