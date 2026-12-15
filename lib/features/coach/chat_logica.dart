import '../../data/models.dart';
import '../entrenador/entrenador_logica.dart';
import '../onboarding/plan.dart';
import '../plan_comidas/plan_comidas_logica.dart';

/// Un mensaje de la charla con el coach.
class MensajeCoach {
  const MensajeCoach({required this.esUsuario, required this.texto, required this.hora});

  final bool esUsuario;
  final String texto;
  final DateTime hora;

  Map<String, dynamic> toJson() => {'u': esUsuario, 't': texto, 'h': hora.millisecondsSinceEpoch};

  static MensajeCoach? fromJson(Object? j) {
    if (j is! Map || j['t'] is! String) return null;
    return MensajeCoach(
      esUsuario: j['u'] == true,
      texto: j['t'] as String,
      hora: DateTime.fromMillisecondsSinceEpoch((j['h'] as num?)?.toInt() ?? 0),
    );
  }
}

/// Lo que responde el coach, con respuestas rápidas para seguir la charla.
class RespuestaCoach {
  const RespuestaCoach(this.texto, {this.sugerencias = const []});

  final String texto;
  final List<String> sugerencias;
}

/// Cuántos mensajes se guardan de la charla.
const maxMensajesGuardados = 60;

/// Cuántos mensajes recientes se mandan a la IA.
const maxMensajesParaIA = 12;

List<MensajeCoach> historialDesdeJson(Object? json) {
  if (json is! List) return const [];
  return [for (final j in json) ?MensajeCoach.fromJson(j)];
}

List<Map<String, dynamic>> historialAJson(List<MensajeCoach> h) => [
  for (final m in h.length > maxMensajesGuardados ? h.sublist(h.length - maxMensajesGuardados) : h) m.toJson(),
];

/// Todo lo que el coach sabe de la persona para contestar con sentido.
String contextoParaCoach({
  required String nombre,
  required PerfilInicial perfil,
  required Metas metas,
  required Nutrientes hoy,
  required List<Registro> registrosHoy,
  int vasosHoy = 0,
  double? pesoActualKg,
  ConfigEntreno? entreno,
  int sesionesHechas = 0,
  PrefsDieta? dieta,
}) {
  final peso = pesoActualKg ?? perfil.pesoKg;
  final plan = perfil.plan;
  final comidas = <String>[
    for (final r in registrosHoy.take(14)) '${r.nombre} (${r.nutrientes.kcal.round()} kcal)',
  ];
  return [
    if (nombre.isNotEmpty) 'Nombre: $nombre',
    '${perfil.sexo.etiqueta}, ${perfil.edad} años, ${perfil.alturaCm} cm, ${peso.toStringAsFixed(1)} kg',
    'Objetivo: ${perfil.objetivo.etiqueta}${perfil.objetivo == Objetivo.mantener ? '' : ' hasta ${plan.pesoMeta.toStringAsFixed(1)} kg'}',
    'Actividad: ${perfil.actividad.etiqueta}',
    'Metas diarias: ${metas.kcal.round()} kcal, ${metas.proteina.round()} g proteína, ${metas.carb.round()} g carbohidratos, ${metas.grasa.round()} g grasas',
    'Hoy lleva: ${hoy.kcal.round()} kcal, ${hoy.proteina.round()} g proteína, ${hoy.carb.round()} g carbohidratos, ${hoy.grasa.round()} g grasas, $vasosHoy vasos de agua',
    if (comidas.isNotEmpty) 'Lo que ha registrado hoy: ${comidas.join('; ')}',
    if (entreno != null)
      'Entrena ${entreno.dias} días por semana (${entreno.meta.etiqueta}, nivel ${entreno.nivel.etiqueta.toLowerCase()}); esta semana lleva $sesionesHechas sesiones.${entreno.notas.isEmpty ? '' : ' Dice: ${entreno.notas}'}',
    if (dieta != null)
      'Come ${dieta.comidasDia} veces al día, ${dieta.alimentacion.etiqueta.toLowerCase()}${dieta.evita.isEmpty ? '' : ', no come ${dieta.evita.map((e) => e.etiqueta.toLowerCase()).join(', ')}'}${dieta.notas.isEmpty ? '' : '. Dice: ${dieta.notas}'}',
  ].join('\n');
}

/// Respuesta para la versión de ejemplo (sin IA): consejos fijos según lo que pregunte.
RespuestaCoach respuestaDeEjemplo(String pregunta) {
  final p = pregunta.toLowerCase();
  if (p.contains('prote')) {
    return const RespuestaCoach(
      'Para subir la proteína suma huevo, pollo, pescado o frijoles en cada comida. Un huevo te da unos 6 g y 100 g de pechuga unos 30 g.',
      sugerencias: ['¿Y en la cena?', 'Dame un ejemplo de día'],
    );
  }
  if (p.contains('cena')) {
    return const RespuestaCoach(
      'En la cena apuesta por proteína y vegetales: por ejemplo tortilla de 2 huevos con ensalada y un poco de viandas.',
      sugerencias: ['¿Y si ceno tarde?', 'Otra idea'],
    );
  }
  if (p.contains('entren') || p.contains('rutina') || p.contains('gym')) {
    return const RespuestaCoach(
      'Con constancia basta: 3 o 4 días, mueve peso en los grandes grupos y sube la carga poco a poco. Duerme bien, que ahí se recupera el músculo.',
      sugerencias: ['¿Cuánto descanso entre series?', 'Me duele algo'],
    );
  }
  return const RespuestaCoach(
    'Estoy aquí para ayudarte con tu comida y tu entrenamiento. Cuéntame qué has comido hoy o qué te cuesta más y lo vemos juntos.',
    sugerencias: ['¿Qué ceno hoy?', '¿Cómo voy esta semana?'],
  );
}

/// Preguntas de arranque cuando la charla está vacía.
const preguntasIniciales = [
  '¿Qué como en la cena para llegar a mi proteína?',
  '¿Cómo voy esta semana?',
  'No tengo ganas de entrenar hoy',
  '¿Qué puedo picar sin pasarme?',
];
