import 'dart:math' as math;

import '../../core/fechas.dart';
import '../../data/cuenta.dart';
import '../../data/diario_store.dart';
import '../../data/estadisticas.dart';
import '../../data/habitos.dart';
import '../../data/models.dart';
import '../ayuno/ayuno_logica.dart';
import '../coach/coach_logica.dart';
import '../diario/diario_screen.dart';
import '../inicio/inicio_screen.dart';
import '../onboarding/plan.dart';
import '../perfil/perfil_screen.dart';
import '../progreso/progreso_screen.dart';

/// Meta de agua: el diseño la fija en 2.5 L (10 vasos de 250 ml).
const metaAguaL = 2.5;

/// «Arroz», «Arroz y pollo», «Arroz, pollo y ensalada», «… y 2 más».
String resumirNombres(List<String> nombres) {
  final unicos = nombres.toSet().toList();
  if (unicos.length <= 1) return unicos.firstOrNull ?? '';
  if (unicos.length == 2) return '${unicos[0]} y ${unicos[1]}';
  if (unicos.length == 3) return '${unicos[0]}, ${unicos[1]} y ${unicos[2]}';
  return '${unicos[0]}, ${unicos[1]} y ${unicos.length - 2} más';
}

double _gramos(Iterable<Registro> rs) => rs.fold(0.0, (a, r) => a + r.gramos);

double pesoActual(DiarioStore s, CuentaStore cuenta) =>
    s.pesos.isNotEmpty ? s.pesos.last.kg : cuenta.perfilOPorDefecto.pesoKg;

InicioData inicioDesde(DiarioStore s, CuentaStore cuenta, {HabitosStore? habitos}) {
  final hoy = s.hoy;
  final total = s.totalHoy;
  final m = s.metas;
  return InicioData(
    nombre: cuenta.nombre,
    avatar: cuenta.avatarUrl,
    fecha: s.dia,
    ayuno: habitos == null
        ? null
        : EstadoAyuno(habitos.ayunos, ahora: DateTime.now(), planHoras: cuenta.planAyuno).resumen,
    metaKcal: m.kcal,
    kcal: total.kcal,
    gramos: _gramos(hoy),
    proteina: total.proteina,
    carb: total.carb,
    grasa: total.grasa,
    metaProteina: m.proteina,
    metaCarb: m.carb,
    metaGrasa: m.grasa,
    vasosAgua: s.vasosHoy,
    metaAguaL: metaAguaL,
    cenaRegistrada: hoy.any((r) => r.comida == Comida.cena),
    comidas: [
      for (final c in Comida.values)
        if (hoy.where((r) => r.comida == c).toList() case final rs when rs.isNotEmpty)
          ComidaResumen(
            titulo: c.etiqueta,
            detalle: resumirNombres([for (final r in rs) r.nombre]),
            gramos: _gramos(rs),
            kcal: rs.fold(0.0, (a, r) => a + r.nutrientes.kcal),
          ),
    ],
  );
}

DiarioData diarioDesde(DiarioStore s, DateTime seleccionado) {
  final dia = soloDia(seleccionado);
  final registros = s.registrosDe(dia);
  final lunes = dia.subtract(Duration(days: dia.weekday - 1));
  return DiarioData(
    semana: [for (var i = 0; i < 7; i++) DateTime(lunes.year, lunes.month, lunes.day + i)],
    seleccionado: dia,
    hoy: s.dia,
    total: registros.fold(Nutrientes.cero, (a, r) => a + r.nutrientes),
    gramos: _gramos(registros),
    metaKcal: s.metas.kcal,
    vasos: s.vasosHoy,
    metaAguaL: metaAguaL,
    secciones: [
      for (final c in Comida.values)
        SeccionDiario(
          comida: c,
          items: [
            for (final r in registros.where((r) => r.comida == c))
              ItemDiario(id: r.id, nombre: r.nombre, gramos: r.gramos, kcal: r.nutrientes.kcal),
          ],
        ),
    ],
  );
}

const _letrasDia = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
const _letrasMes = ['E', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

ProgresoData progresoDesde(DiarioStore s, CuentaStore cuenta, RangoProgreso rango) {
  final hoy = s.dia;
  final e = Estadisticas(s.historial, hoy: hoy, metas: s.metas);
  final semana = e.semana;

  final (String titulo, double media, List<BarraKcal> barras) = switch (rango) {
    RangoProgreso.semana => (
      'Calorías · ${rangoDias(semana.first, semana.last)}',
      e.mediaSemana.kcal,
      [
        for (final (i, d) in semana.indexed)
          BarraKcal(etiqueta: _letrasDia[i], kcal: d.isAfter(hoy) ? 0 : e.delDia(d).kcal, actual: d == hoy),
      ],
    ),
    RangoProgreso.mes => () {
      final inicios = [for (var w = 3; w >= 0; w--) semana.first.subtract(Duration(days: 7 * w))];
      return (
        'Calorías · últimas 4 semanas',
        e.mediaEntre(inicios.first, hoy).kcal,
        [
          for (final ini in inicios)
            BarraKcal(
              etiqueta: diaMes(ini),
              kcal: e.mediaEntre(ini, _min(ini.add(const Duration(days: 6)), hoy)).kcal,
              actual: ini == semana.first,
            ),
        ],
      );
    }(),
    RangoProgreso.anio => (
      'Calorías · ${hoy.year}',
      e.mediaEntre(DateTime(hoy.year), hoy).kcal,
      [
        for (var mes = 1; mes <= 12; mes++)
          BarraKcal(
            etiqueta: _letrasMes[mes - 1],
            kcal: mes > hoy.month
                ? 0
                : e.mediaEntre(DateTime(hoy.year, mes), _min(DateTime(hoy.year, mes + 1, 0), hoy)).kcal,
            actual: mes == hoy.month,
          ),
      ],
    ),
  };

  final desde30 = hoy.subtract(const Duration(days: 30));
  final pesos30 = s.pesos.where((p) => !p.fecha.isBefore(desde30)).toList();
  final enMeta = e.diasEnMeta;
  final coach = coachDesde(s, cuenta);
  return ProgresoData(
    rango: rango,
    tituloCalorias: titulo,
    mediaKcal: media,
    metas: s.metas,
    barras: barras,
    racha: e.racha,
    enMeta: enMeta.enMeta,
    conRegistro: enMeta.conRegistro,
    bajarPeso: cuenta.perfilOPorDefecto.objetivo == Objetivo.perder,
    peso: PesoResumen(
      actualKg: pesoActual(s, cuenta),
      cambioKg: cambioDePeso(pesos30),
      puntos: [for (final p in pesos30) p.kg],
      inicio: pesos30.isEmpty ? null : '${cuenta.unidades.peso(pesos30.first.kg)} · ${diaMes(pesos30.first.fecha)}',
    ),
    mediaMacros: e.mediaSemana,
    coach: (titulo: 'Tu coach semanal · ${coach.puntuacion}/10', texto: coach.resumen),
  );
}

/// Analiza la semana en curso: fines de semana más altos en calorías, si la
/// proteína mejoró, cenas tardías y si el peso lleva varias semanas casi
/// igual.
CoachSemana coachDesde(DiarioStore s, CuentaStore cuenta) => calcularCoach(
  historial: s.historial,
  pesos: s.pesos,
  metas: s.metas,
  hoy: s.dia,
  nombre: cuenta.nombre,
  objetivo: cuenta.perfilOPorDefecto.objetivo,
);

DateTime _min(DateTime a, DateTime b) => a.isBefore(b) ? a : b;

PerfilData perfilDesde(DiarioStore s, CuentaStore cuenta) {
  final p = cuenta.perfilOPorDefecto;
  return PerfilData(
    nombre: cuenta.nombre,
    avatar: cuenta.avatarUrl,
    objetivo: p.objetivo.etiqueta.toLowerCase(),
    pesoKg: pesoActual(s, cuenta),
    pesoMetaKg: math.max(0, p.plan.pesoMeta),
    alturaCm: p.alturaCm,
    metas: s.metas,
    recordatorios: cuenta.recordatorios,
    oscuro: cuenta.oscuro,
    unidades: cuenta.unidades.resumen,
  );
}
