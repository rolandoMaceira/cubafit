import 'package:flutter/painting.dart';

import 'entrenador_logica.dart';
import 'figura_ejercicio.dart';

/// Cómo se hace un movimiento: la animación y las explicaciones.
class GuiaEjercicio {
  const GuiaEjercicio({
    required this.id,
    required this.movimiento,
    required this.escena,
    required this.faseIda,
    required this.faseVuelta,
    required this.pasos,
    required this.errores,
    required this.musculos,
    this.estatico = false,
  });

  final String id;

  /// «Sentadilla», «Press de pecho»…
  final String movimiento;
  final EscenaEjercicio escena;

  /// Qué pasa mientras la figura va a la postura final y mientras vuelve.
  final String faseIda, faseVuelta;
  final List<String> pasos;
  final List<String> errores;
  final String musculos;

  /// Se mantiene la postura (plancha) en vez de repetirse.
  final bool estatico;
}

String _sinTildes(String t) {
  const de = 'áéíóúüñ';
  const a = 'aeiouun';
  var r = t.toLowerCase();
  for (var i = 0; i < de.length; i++) {
    r = r.replaceAll(de[i], a[i]);
  }
  return r;
}

/// Busca la guía que corresponde al ejercicio por su nombre; si no la
/// reconoce, usa el movimiento típico de su grupo muscular.
GuiaEjercicio guiaPara(String nombre, Grupo grupo) {
  final n = _sinTildes(nombre);
  bool tiene(String patron) => RegExp(patron).hasMatch(n);

  String? id;
  if (tiene(r'hip thrust|puente|empuje de cadera')) {
    id = 'hip_thrust';
  } else if (tiene(r'bulgara|zancada|estocada|desplante|paso largo')) {
    id = 'zancada';
  } else if (tiene('prensa')) {
    id = 'prensa';
  } else if (tiene(r'sentadilla|squat|goblet|hack')) {
    id = 'sentadilla';
  } else if (tiene(r'peso muerto|rumano|buenos dias|hiperextension')) {
    id = 'bisagra';
  } else if (tiene(r'extension de cuadriceps|extension de pierna|sillon')) {
    id = 'extension_cuadriceps';
  } else if (tiene(r'curl femoral|curl de pierna|femoral')) {
    id = 'curl_femoral';
  } else if (tiene(r'patada|coz')) {
    id = 'patada';
  } else if (tiene(r'talon|gemelo|pantorrilla')) {
    id = 'talones';
  } else if (tiene('plancha')) {
    id = 'plancha';
  } else if (tiene('elevacion de piernas|elevaciones de piernas')) {
    id = 'elevacion_piernas';
  } else if (tiene(r'crunch|abdominal|encogimiento')) {
    id = 'crunch';
  } else if (tiene('flexion')) {
    id = 'flexiones';
  } else if (tiene(r'fondos|dips')) {
    id = 'fondos';
  } else if (tiene(r'jalon|dominada|pull up|pulldown')) {
    id = 'jalon';
  } else if (tiene('pullover')) {
    id = 'pullover';
  } else if (tiene('remo')) {
    id = tiene(r'polea|sentado|maquina') ? 'remo_polea' : 'remo';
  } else if (tiene(r'pajaro|posterior|face pull')) {
    id = 'pajaros';
  } else if (tiene(r'elevacion lateral|elevaciones laterales|elevacion frontal|elevaciones frontales|vuelo')) {
    id = 'elevacion';
  } else if (tiene(r'press frances|sobre la cabeza|rompecraneos|trasnuca')) {
    id = 'triceps_cabeza';
  } else if (tiene(r'pushdown|extension en polea|triceps|jalon de triceps|patada de triceps')) {
    id = 'pushdown';
  } else if (tiene('curl')) {
    id = 'curl';
  } else if (tiene(r'apertura|peck|cruce|mariposa')) {
    id = 'apertura';
  } else if (tiene('press') && tiene('inclinado')) {
    id = 'press_inclinado';
  } else if (tiene(r'militar|arnold|hombro')) {
    id = 'press_hombros';
  } else if (tiene(r'press|banca|pecho')) {
    id = 'press_pecho';
  }
  id ??= switch (grupo) {
    Grupo.pecho => 'press_pecho',
    Grupo.espalda => 'remo',
    Grupo.hombros => 'press_hombros',
    Grupo.biceps => 'curl',
    Grupo.triceps => 'pushdown',
    Grupo.cuadriceps => 'sentadilla',
    Grupo.femorales => 'bisagra',
    Grupo.gluteos => 'hip_thrust',
    Grupo.pantorrillas => 'talones',
    Grupo.core => 'crunch',
  };
  return guias[id]!;
}

const _banco = Mueble(Rect.fromLTRB(0.1, 0.69, 0.66, 0.75));

/// Las guías, por identificador.
const guias = <String, GuiaEjercicio>{
  'sentadilla': GuiaEjercicio(
    id: 'sentadilla',
    movimiento: 'Sentadilla',
    escena: EscenaEjercicio(
      aparato: Aparato.barra,
      inicio: Pose(brazo: -30, antebrazo: 150),
      fin: Pose(tronco: 38, brazo: -30, antebrazo: 150, muslo: 100, pierna: -28),
    ),
    faseIda: 'Baja: cadera atrás y abajo',
    faseVuelta: 'Sube empujando el suelo',
    pasos: [
      'Pies a la anchura de los hombros y puntas algo hacia fuera. La barra descansa sobre los trapecios, no sobre el cuello.',
      'Aprieta el abdomen y mira al frente. Empieza el movimiento llevando la cadera atrás, como si te fueras a sentar.',
      'Baja hasta que los muslos queden paralelos al suelo (o lo que tu movilidad permita) con la espalda recta.',
      'Sube empujando todo el pie contra el suelo y estira la cadera y las rodillas a la vez.',
    ],
    errores: [
      'Que las rodillas se vayan hacia dentro: empújalas hacia afuera, siguiendo la línea de los pies.',
      'Despegar los talones del suelo o redondear la zona lumbar al bajar.',
      'Bajar demasiado rápido y rebotar abajo: controla la bajada.',
    ],
    musculos: 'Cuádriceps, glúteos, femorales y abdomen',
  ),
  'bisagra': GuiaEjercicio(
    id: 'bisagra',
    movimiento: 'Bisagra de cadera (peso muerto)',
    escena: EscenaEjercicio(
      aparato: Aparato.barra,
      inicio: Pose(),
      fin: Pose(tronco: 70, brazo: -12, antebrazo: -5, muslo: 22, pierna: -4),
    ),
    faseIda: 'Baja: cadera atrás, espalda recta',
    faseVuelta: 'Sube: empuja la cadera hacia delante',
    pasos: [
      'De pie, pies a la anchura de la cadera y la barra pegada a los muslos. Rodillas ligeramente flexionadas.',
      'Lleva la cadera hacia atrás, como cerrando una puerta con el trasero. El torso se inclina con la espalda neutra.',
      'Baja la barra rozando muslos y espinillas hasta sentir tensión en la parte trasera del muslo (a media espinilla).',
      'Sube apretando glúteos y empujando la cadera al frente hasta quedar erguido, sin echarte hacia atrás.',
    ],
    errores: [
      'Redondear la espalda: baja solo hasta donde puedas mantenerla recta.',
      'Convertirlo en una sentadilla doblando mucho las rodillas.',
      'Separar la barra del cuerpo: debe viajar pegada a las piernas.',
    ],
    musculos: 'Femorales, glúteos y zona lumbar',
  ),
  'zancada': GuiaEjercicio(
    id: 'zancada',
    movimiento: 'Zancada',
    escena: EscenaEjercicio(
      aparato: Aparato.mancuerna,
      inicio: Pose(muslo2: 0, pierna2: 0),
      fin: Pose(tronco: 4, muslo: 88, pierna: -5, muslo2: -30, pierna2: -82),
    ),
    faseIda: 'Baja: rodilla de atrás hacia el suelo',
    faseVuelta: 'Sube empujando con la pierna de delante',
    pasos: [
      'De pie con una mancuerna en cada mano. Da un paso largo al frente.',
      'Baja recto, sin inclinarte, hasta que las dos rodillas formen unos 90°. La rodilla de atrás casi roza el suelo.',
      'La rodilla de delante queda sobre el tobillo, no mucho más allá de la punta del pie.',
      'Empuja con la pierna de delante para volver. Alterna las piernas o termina todas las repeticiones de un lado.',
    ],
    errores: [
      'Dar un paso demasiado corto: la rodilla se adelanta y carga la articulación.',
      'Inclinar el torso hacia delante o balancearte de lado a lado.',
      'Apoyar el peso en la pierna de atrás: el trabajo lo hace la de delante.',
    ],
    musculos: 'Cuádriceps, glúteos y equilibrio',
  ),
  'prensa': GuiaEjercicio(
    id: 'prensa',
    movimiento: 'Prensa de piernas',
    escena: EscenaEjercicio(
      muebles: [
        Mueble.linea(Offset(0.3, 0.7), Offset(0.12, 0.5), grosor: 0.05),
        Mueble.linea(Offset(0.45, 0.72), Offset(0.9, 0.28), grosor: 0.025),
      ],
      inicio: Pose(tronco: -55, brazo: 30, antebrazo: 80, cadera: Offset(0.4, 0.66), muslo: 165, pierna: 40),
      fin: Pose(tronco: -55, brazo: 30, antebrazo: 80, cadera: Offset(0.4, 0.66), muslo: 125, pierna: 125),
    ),
    faseIda: 'Empuja la plataforma sin bloquear las rodillas',
    faseVuelta: 'Vuelve despacio controlando el peso',
    pasos: [
      'Siéntate con la espalda y la cadera pegadas al respaldo. Pies en el centro de la plataforma, a la anchura de los hombros.',
      'Suelta los seguros y baja la plataforma hasta que las rodillas lleguen a unos 90°, sin que la cadera se despegue.',
      'Empuja con todo el pie hasta casi estirar las piernas, sin bloquear las rodillas.',
      'Vuelve despacio. Cuanto más arriba pongas los pies, más trabajan glúteos y femorales.',
    ],
    errores: [
      'Bloquear las rodillas arriba: deja siempre una pequeña flexión.',
      'Bajar tanto que la cadera se levanta del asiento y la espalda se redondea.',
      'Cargar demasiado peso y hacer un recorrido de pocos centímetros.',
    ],
    musculos: 'Cuádriceps, glúteos y femorales',
  ),
  'extension_cuadriceps': GuiaEjercicio(
    id: 'extension_cuadriceps',
    movimiento: 'Extensión de cuádriceps',
    escena: EscenaEjercicio(
      muebles: [
        Mueble(Rect.fromLTRB(0.3, 0.64, 0.58, 0.69)),
        Mueble(Rect.fromLTRB(0.27, 0.3, 0.32, 0.66)),
      ],
      inicio: Pose(tronco: -6, brazo: 20, antebrazo: 70, cadera: Offset(0.45, 0.6), muslo: 90, pierna: 0),
      fin: Pose(tronco: -6, brazo: 20, antebrazo: 70, cadera: Offset(0.45, 0.6), muslo: 90, pierna: 88),
    ),
    faseIda: 'Estira las rodillas y aprieta el muslo',
    faseVuelta: 'Baja despacio, sin soltar el peso',
    pasos: [
      'Ajusta el respaldo para que las rodillas queden alineadas con el eje de la máquina y el rodillo sobre los tobillos.',
      'Agárrate a las asas. Estira las piernas hasta casi quedar rectas y aprieta el cuádriceps un segundo arriba.',
      'Baja en 2-3 segundos, sin dejar caer el peso, hasta unos 90° de rodilla.',
    ],
    errores: [
      'Usar impulso y balancear el cuerpo: baja el peso.',
      'Bloquear la rodilla arriba con un golpe seco.',
      'Soltar el peso al bajar: la bajada también trabaja el músculo.',
    ],
    musculos: 'Cuádriceps',
  ),
  'curl_femoral': GuiaEjercicio(
    id: 'curl_femoral',
    movimiento: 'Curl femoral',
    escena: EscenaEjercicio(
      muebles: [Mueble(Rect.fromLTRB(0.1, 0.66, 0.64, 0.71))],
      inicio: Pose(tronco: -90, brazo: 15, antebrazo: 20, cadera: Offset(0.42, 0.62), muslo: 90, pierna: 90),
      fin: Pose(tronco: -90, brazo: 15, antebrazo: 20, cadera: Offset(0.42, 0.62), muslo: 90, pierna: 165),
    ),
    faseIda: 'Dobla las rodillas llevando los talones al glúteo',
    faseVuelta: 'Estira despacio, sin soltar el peso',
    pasos: [
      'Túmbate boca abajo (o siéntate, según la máquina) con el rodillo apoyado justo encima de los talones.',
      'Dobla las rodillas llevando los talones hacia los glúteos, sin levantar la cadera del banco.',
      'Aprieta los femorales un segundo arriba.',
      'Baja en 2-3 segundos hasta casi estirar las piernas, manteniendo la tensión.',
    ],
    errores: [
      'Levantar la cadera para ayudarte con la espalda.',
      'Hacerlo muy rápido y dejar caer el peso abajo.',
      'Recorrido muy corto: lleva el movimiento de casi estirado a bien doblado.',
    ],
    musculos: 'Femorales (parte trasera del muslo)',
  ),
  'hip_thrust': GuiaEjercicio(
    id: 'hip_thrust',
    movimiento: 'Hip thrust (empuje de cadera)',
    escena: EscenaEjercicio(
      aparato: Aparato.barra,
      muebles: [Mueble(Rect.fromLTRB(0.02, 0.7, 0.2, 0.9))],
      tobillo: Offset(0.62, 0.9),
      inicio: Pose(tronco: -68, brazo: 80, antebrazo: 100, muslo: 115, pierna: 0),
      fin: Pose(tronco: -90, brazo: 80, antebrazo: 100, muslo: 90, pierna: 0),
    ),
    faseIda: 'Empuja la cadera hacia arriba y aprieta glúteos',
    faseVuelta: 'Baja la cadera despacio',
    pasos: [
      'Apoya la parte alta de la espalda en el borde de un banco. Pies en el suelo, a la anchura de la cadera. La barra va sobre la cadera (con una toalla o almohadilla).',
      'Mete la barbilla y mantén las costillas hacia abajo. Empuja con los talones.',
      'Sube la cadera hasta que torso y muslos queden en línea recta. Aprieta fuerte los glúteos un segundo.',
      'Baja controlando, sin dejar caer la cadera al suelo entre repeticiones.',
    ],
    errores: [
      'Arquear mucho la zona lumbar arriba: el trabajo debe sentirse en los glúteos, no en la espalda.',
      'Pies muy lejos o muy cerca: las espinillas deben quedar verticales arriba.',
      'Subir con impulso y sin la pausa de apretar.',
    ],
    musculos: 'Glúteos y femorales',
  ),
  'talones': GuiaEjercicio(
    id: 'talones',
    movimiento: 'Elevación de talones',
    escena: EscenaEjercicio(
      aparato: Aparato.mancuerna,
      inicio: Pose(),
      fin: Pose(talon: 0.07),
    ),
    faseIda: 'Sube de puntillas lo más alto que puedas',
    faseVuelta: 'Baja despacio hasta estirar el gemelo',
    pasos: [
      'De pie, con la punta del pie sobre un escalón o disco si tienes. Mantén el cuerpo recto y las rodillas casi estiradas.',
      'Sube de puntillas lo más alto que puedas y aprieta las pantorrillas un segundo arriba.',
      'Baja despacio hasta que el talón quede por debajo del escalón y notes el estiramiento.',
    ],
    errores: [
      'Rebotar sin pausa arriba ni abajo.',
      'Recorrido corto: la clave es subir del todo y estirar del todo.',
      'Doblar las rodillas para ayudarte con los muslos.',
    ],
    musculos: 'Pantorrillas (gemelos y sóleo)',
  ),
  'plancha': GuiaEjercicio(
    id: 'plancha',
    movimiento: 'Plancha',
    estatico: true,
    escena: EscenaEjercicio(
      tobillo: Offset(0.92, 0.86),
      inicio: Pose(tronco: -80, brazo: 0, antebrazo: -90, muslo: 80, pierna: 80),
      fin: Pose(tronco: -79, brazo: 0, antebrazo: -90, muslo: 79, pierna: 79),
    ),
    faseIda: 'Mantén el cuerpo recto como una tabla',
    faseVuelta: 'Respira sin dejar caer la cadera',
    pasos: [
      'Apóyate sobre los antebrazos, con los codos justo debajo de los hombros, y sobre las puntas de los pies.',
      'Cuerpo en línea recta de la cabeza a los talones. Aprieta abdomen y glúteos como si te fueran a dar un golpe.',
      'Mira al suelo, entre las manos, con el cuello relajado. Respira de forma normal.',
      'Aguanta el tiempo que puedas con buena postura (empieza con 20-30 s) y para cuando la cadera se hunda.',
    ],
    errores: [
      'Dejar caer la cadera y arquear la zona lumbar.',
      'Subir mucho el trasero formando una «V».',
      'Aguantar la respiración.',
    ],
    musculos: 'Abdomen, hombros y glúteos',
  ),
  'crunch': GuiaEjercicio(
    id: 'crunch',
    movimiento: 'Abdominales (crunch)',
    escena: EscenaEjercicio(
      inicio: Pose(tronco: -90, brazo: 120, antebrazo: 100, cadera: Offset(0.5, 0.85), muslo: 135, pierna: -30),
      fin: Pose(tronco: -50, brazo: 90, antebrazo: 90, cadera: Offset(0.5, 0.85), muslo: 135, pierna: -30),
    ),
    faseIda: 'Sube los hombros enrollando el abdomen',
    faseVuelta: 'Baja despacio sin soltar la tensión',
    pasos: [
      'Tumbado boca arriba, rodillas dobladas y pies en el suelo. Las manos junto a las sienes o cruzadas en el pecho, sin tirar del cuello.',
      'Aprieta el abdomen y despega hombros y parte alta de la espalda del suelo, como acercando las costillas a la cadera.',
      'Aguanta un segundo arriba y baja controlando. La zona lumbar se queda en el suelo.',
      'Si lo haces en polea, mantén la cadera quieta y flexiona solo la columna hacia las rodillas.',
    ],
    errores: [
      'Tirar del cuello con las manos.',
      'Subir todo el torso: basta con despegar los hombros.',
      'Usar impulso en lugar de contraer el abdomen.',
    ],
    musculos: 'Abdomen (recto abdominal)',
  ),
  'elevacion_piernas': GuiaEjercicio(
    id: 'elevacion_piernas',
    movimiento: 'Elevación de piernas',
    escena: EscenaEjercicio(
      inicio: Pose(tronco: -90, brazo: 85, antebrazo: 88, cadera: Offset(0.4, 0.84), muslo: 90, pierna: 90),
      fin: Pose(tronco: -90, brazo: 85, antebrazo: 88, cadera: Offset(0.4, 0.84), muslo: 170, pierna: 172),
    ),
    faseIda: 'Sube las piernas rectas hasta la vertical',
    faseVuelta: 'Baja despacio sin que arquee la espalda',
    pasos: [
      'Tumbado boca arriba (o colgado de una barra) con las piernas estiradas. Pega la zona lumbar al suelo.',
      'Sube las piernas juntas, casi rectas, hasta formar 90° con el torso.',
      'Baja despacio sin tocar el suelo y sin que la zona lumbar se despegue.',
      'Colgado: evita balancearte; sube las rodillas o las piernas usando el abdomen.',
    ],
    errores: [
      'Arquear la espalda al bajar las piernas.',
      'Balancear el cuerpo para coger impulso.',
      'Hacerlo muy rápido.',
    ],
    musculos: 'Abdomen bajo y flexores de cadera',
  ),
  'flexiones': GuiaEjercicio(
    id: 'flexiones',
    movimiento: 'Flexiones',
    escena: EscenaEjercicio(
      tobillo: Offset(0.9, 0.87),
      inicio: Pose(tronco: -68, brazo: 0, antebrazo: 0, muslo: 68, pierna: 68),
      fin: Pose(tronco: -82, brazo: -40, antebrazo: 25, muslo: 82, pierna: 82),
    ),
    faseIda: 'Baja el pecho hacia el suelo con el cuerpo recto',
    faseVuelta: 'Empuja el suelo hasta estirar los brazos',
    pasos: [
      'Manos en el suelo un poco más anchas que los hombros, cuerpo recto de la cabeza a los talones.',
      'Baja flexionando los codos (unos 45° del cuerpo) hasta que el pecho casi toque el suelo.',
      'Empuja el suelo para volver arriba sin hundir ni subir la cadera.',
      'Si cuesta, apoya las rodillas o las manos en un banco hasta ganar fuerza.',
    ],
    errores: [
      'Hundir la cadera o levantarla en forma de «V».',
      'Abrir los codos a 90° del cuerpo: tensa los hombros.',
      'Hacer un recorrido de pocos centímetros.',
    ],
    musculos: 'Pecho, hombros y tríceps',
  ),
  'fondos': GuiaEjercicio(
    id: 'fondos',
    movimiento: 'Fondos en paralelas',
    escena: EscenaEjercicio(
      muebles: [Mueble(Rect.fromLTRB(0.4, 0.5, 0.64, 0.525), radio: 0.01), Mueble(Rect.fromLTRB(0.62, 0.5, 0.65, 0.9), radio: 0.01)],
      inicio: Pose(tronco: 12, brazo: 0, antebrazo: 0, cadera: Offset(0.44, 0.48), muslo: -5, pierna: -85),
      fin: Pose(tronco: 12, brazo: -50, antebrazo: 65, cadera: Offset(0.44, 0.63), muslo: -5, pierna: -85),
    ),
    faseIda: 'Baja flexionando los codos hacia atrás',
    faseVuelta: 'Empuja hasta estirar los brazos',
    pasos: [
      'Agarra las barras y sube con los brazos estirados. Cruza los tobillos detrás. Si usas la máquina asistida, ajusta el contrapeso.',
      'Inclina un poco el torso hacia delante para trabajar el pecho (más erguido trabaja más el tríceps).',
      'Baja controlando hasta que los codos lleguen a unos 90° o notes estiramiento en el pecho.',
      'Empuja las barras hasta estirar los brazos, sin encoger los hombros hacia las orejas.',
    ],
    errores: [
      'Bajar más de lo que tus hombros toleran: sube antes si molesta.',
      'Encoger los hombros hacia las orejas.',
      'Balancear las piernas para impulsarte.',
    ],
    musculos: 'Pecho, tríceps y hombros',
  ),
  'press_pecho': GuiaEjercicio(
    id: 'press_pecho',
    movimiento: 'Press de pecho',
    escena: EscenaEjercicio(
      aparato: Aparato.barra,
      muebles: [_banco],
      tobillo: Offset(0.74, 0.9),
      inicio: Pose(tronco: -90, brazo: 10, antebrazo: 180, muslo: 80, pierna: -17),
      fin: Pose(tronco: -90, brazo: -178, antebrazo: -180, muslo: 80, pierna: -17),
    ),
    faseIda: 'Empuja la barra hacia arriba',
    faseVuelta: 'Baja la barra hasta rozar el pecho',
    pasos: [
      'Túmbate en el banco con los pies firmes en el suelo, hombros hacia atrás y abajo y un pequeño arco natural en la espalda.',
      'Agarra la barra un poco más ancha que los hombros. Descuélgala y llévala sobre el pecho con los brazos estirados.',
      'Baja controlando hasta rozar la parte media del pecho, con los codos a unos 45° del cuerpo.',
      'Empuja hacia arriba hasta estirar los brazos. Pide a alguien que te asista si vas cargado.',
    ],
    errores: [
      'Abrir los codos a 90° del cuerpo: castiga el hombro.',
      'Levantar la cadera del banco o rebotar la barra en el pecho.',
      'Bajar la barra hacia el cuello o el abdomen.',
    ],
    musculos: 'Pecho, hombros y tríceps',
  ),
  'press_inclinado': GuiaEjercicio(
    id: 'press_inclinado',
    movimiento: 'Press inclinado',
    escena: EscenaEjercicio(
      aparato: Aparato.mancuerna,
      muebles: [
        Mueble(Rect.fromLTRB(0.46, 0.69, 0.68, 0.73)),
        Mueble.linea(Offset(0.5, 0.67), Offset(0.34, 0.46), grosor: 0.05),
      ],
      tobillo: Offset(0.74, 0.9),
      inicio: Pose(tronco: -42, brazo: -10, antebrazo: 175, muslo: 80, pierna: -17),
      fin: Pose(tronco: -42, brazo: 178, antebrazo: 180, muslo: 80, pierna: -17),
    ),
    faseIda: 'Empuja las mancuernas hacia arriba',
    faseVuelta: 'Baja con control hasta la altura del pecho',
    pasos: [
      'Ajusta el banco a unos 30-45°. Siéntate con la espalda pegada y los pies firmes en el suelo.',
      'Sube las mancuernas a la altura del pecho, con las palmas hacia delante y los codos a unos 45° del cuerpo.',
      'Empuja hacia arriba hasta estirar los brazos, acercando las mancuernas sin chocarlas.',
      'Baja despacio hasta sentir el estiramiento del pecho.',
    ],
    errores: [
      'Poner el banco demasiado vertical: se convierte en un press de hombros.',
      'Abrir los codos hacia los lados.',
      'Chocar las mancuernas arriba y perder la tensión.',
    ],
    musculos: 'Parte alta del pecho, hombros y tríceps',
  ),
  'apertura': GuiaEjercicio(
    id: 'apertura',
    movimiento: 'Aperturas de pecho',
    escena: EscenaEjercicio(
      muebles: [
        Mueble(Rect.fromLTRB(0.3, 0.64, 0.58, 0.69)),
        Mueble(Rect.fromLTRB(0.27, 0.3, 0.32, 0.66)),
      ],
      inicio: Pose(tronco: -4, brazo: 20, antebrazo: 100, cadera: Offset(0.45, 0.6), muslo: 90, pierna: 0),
      fin: Pose(tronco: -4, brazo: 90, antebrazo: 90, cadera: Offset(0.45, 0.6), muslo: 90, pierna: 0),
    ),
    faseIda: 'Junta los brazos delante del pecho',
    faseVuelta: 'Abre despacio hasta estirar el pecho',
    pasos: [
      'Siéntate con la espalda pegada, el pecho alto y los codos ligeramente doblados.',
      'Lleva los brazos hacia delante, abrazando un tronco imaginario, hasta juntar las manos delante del pecho.',
      'Aprieta el pecho un segundo y vuelve despacio hasta sentir el estiramiento, sin pasar los codos mucho por detrás del cuerpo.',
    ],
    errores: [
      'Estirar del todo los codos y cargar el hombro.',
      'Llevar el peso con impulso en lugar de contraer el pecho.',
      'Dejar que los hombros se adelanten.',
    ],
    musculos: 'Pecho',
  ),
  'press_hombros': GuiaEjercicio(
    id: 'press_hombros',
    movimiento: 'Press de hombros',
    escena: EscenaEjercicio(
      aparato: Aparato.mancuerna,
      inicio: Pose(brazo: 15, antebrazo: 175),
      fin: Pose(tronco: -4, brazo: 175, antebrazo: 178),
    ),
    faseIda: 'Empuja las mancuernas sobre la cabeza',
    faseVuelta: 'Baja hasta la altura de las orejas',
    pasos: [
      'De pie o sentado con la espalda recta. Mancuernas a la altura de los hombros, palmas al frente.',
      'Aprieta el abdomen y los glúteos para no arquear la espalda.',
      'Empuja hacia arriba hasta estirar los brazos sobre la cabeza, sin chocar las mancuernas.',
      'Baja despacio hasta que los codos queden a unos 90°.',
    ],
    errores: [
      'Arquear la zona lumbar para ayudarte a subir.',
      'Dejar los codos muy hacia atrás o muy abiertos.',
      'Usar las piernas para impulsar.',
    ],
    musculos: 'Hombros y tríceps',
  ),
  'elevacion': GuiaEjercicio(
    id: 'elevacion',
    movimiento: 'Elevaciones de hombro',
    escena: EscenaEjercicio(
      aparato: Aparato.mancuerna,
      inicio: Pose(brazo: 5, antebrazo: 5),
      fin: Pose(brazo: 85, antebrazo: 90),
    ),
    faseIda: 'Sube los brazos hasta la altura de los hombros',
    faseVuelta: 'Baja despacio sin dejarlos caer',
    pasos: [
      'De pie, mancuernas a los lados, codos ligeramente doblados y espalda recta. (La figura se ve de perfil; en las laterales los brazos suben hacia los lados.)',
      'Sube los brazos hasta la altura de los hombros, con el codo un poco más alto que la muñeca, como si vertieras una jarra.',
      'Aguanta un instante y baja en 2-3 segundos.',
      'Usa poco peso: el hombro es una zona delicada y se trabaja mejor con control.',
    ],
    errores: [
      'Balancear el cuerpo para subir el peso.',
      'Subir los brazos por encima de los hombros.',
      'Encoger los hombros hacia las orejas.',
    ],
    musculos: 'Deltoides (hombros)',
  ),
  'pajaros': GuiaEjercicio(
    id: 'pajaros',
    movimiento: 'Pájaros (deltoide posterior)',
    escena: EscenaEjercicio(
      aparato: Aparato.mancuerna,
      inicio: Pose(tronco: 65, brazo: 0, antebrazo: 0, muslo: 18, pierna: -8),
      fin: Pose(tronco: 65, brazo: -40, antebrazo: -30, muslo: 18, pierna: -8),
    ),
    faseIda: 'Abre los brazos hacia los lados y atrás',
    faseVuelta: 'Baja despacio con los brazos controlados',
    pasos: [
      'Inclínate hacia delante con la espalda recta y las rodillas ligeramente dobladas. Mancuernas colgando bajo el pecho.',
      'Abre los brazos hacia los lados, con los codos algo flexionados, hasta la altura de la espalda.',
      'Aprieta los omóplatos un segundo y baja despacio.',
    ],
    errores: [
      'Usar impulso con la espalda para subir.',
      'Subir con las manos en lugar de abrir con los codos.',
      'Encoger los hombros.',
    ],
    musculos: 'Parte posterior del hombro y espalda alta',
  ),
  'remo': GuiaEjercicio(
    id: 'remo',
    movimiento: 'Remo',
    escena: EscenaEjercicio(
      aparato: Aparato.barra,
      inicio: Pose(tronco: 62, brazo: 0, antebrazo: 0, muslo: 24, pierna: -10),
      fin: Pose(tronco: 62, brazo: -105, antebrazo: 12, muslo: 24, pierna: -10),
    ),
    faseIda: 'Tira del peso hacia el abdomen',
    faseVuelta: 'Estira los brazos sin perder la espalda recta',
    pasos: [
      'Inclina el torso hacia delante con la espalda recta y las rodillas ligeramente dobladas. El peso cuelga con los brazos estirados.',
      'Tira de la barra o mancuerna hacia el abdomen llevando los codos hacia atrás y pegados al cuerpo.',
      'Aprieta los omóplatos un segundo arriba.',
      'Baja despacio hasta estirar los brazos sin redondear la espalda.',
    ],
    errores: [
      'Redondear la espalda o subir el torso para ayudarte.',
      'Tirar solo con los brazos: piensa en llevar los codos hacia atrás.',
      'Usar demasiado peso y mover medio recorrido.',
    ],
    musculos: 'Espalda (dorsales y romboides) y bíceps',
  ),
  'remo_polea': GuiaEjercicio(
    id: 'remo_polea',
    movimiento: 'Remo en polea baja',
    escena: EscenaEjercicio(
      aparato: Aparato.polea,
      ancla: Offset(0.95, 0.76),
      muebles: [Mueble(Rect.fromLTRB(0.28, 0.74, 0.52, 0.78))],
      inicio: Pose(tronco: 12, brazo: 90, antebrazo: 90, cadera: Offset(0.4, 0.72), muslo: 85, pierna: 95),
      fin: Pose(tronco: -6, brazo: -45, antebrazo: 90, cadera: Offset(0.4, 0.72), muslo: 85, pierna: 95),
    ),
    faseIda: 'Tira del agarre hacia el abdomen',
    faseVuelta: 'Vuelve estirando los brazos con control',
    pasos: [
      'Siéntate con los pies en los apoyos, rodillas ligeramente dobladas y la espalda recta.',
      'Tira del agarre hacia el abdomen llevando los codos hacia atrás, pegados al cuerpo.',
      'Aprieta los omóplatos un segundo, con el pecho abierto.',
      'Vuelve despacio estirando los brazos, sin redondear la espalda hacia delante.',
    ],
    errores: [
      'Balancear el torso hacia atrás para mover el peso.',
      'Encoger los hombros.',
      'Redondear la espalda al estirar los brazos.',
    ],
    musculos: 'Espalda media y bíceps',
  ),
  'jalon': GuiaEjercicio(
    id: 'jalon',
    movimiento: 'Jalón al pecho',
    escena: EscenaEjercicio(
      aparato: Aparato.polea,
      ancla: Offset(0.6, 0.04),
      muebles: [Mueble(Rect.fromLTRB(0.34, 0.64, 0.6, 0.68))],
      inicio: Pose(tronco: 0, brazo: 172, antebrazo: 178, cadera: Offset(0.46, 0.62), muslo: 85, pierna: -5),
      fin: Pose(tronco: -12, brazo: -12, antebrazo: 145, cadera: Offset(0.46, 0.62), muslo: 85, pierna: -5),
    ),
    faseIda: 'Baja la barra hasta la parte alta del pecho',
    faseVuelta: 'Sube despacio hasta estirar los brazos',
    pasos: [
      'Siéntate con los muslos bajo los rodillos. Agarra la barra algo más ancha que los hombros.',
      'Inclínate un poco hacia atrás, saca el pecho y tira de la barra hacia la parte alta del pecho llevando los codos abajo.',
      'Aprieta la espalda un segundo.',
      'Sube la barra despacio hasta estirar los brazos, sin que el peso te levante del asiento.',
    ],
    errores: [
      'Tirar de la barra por detrás de la nuca.',
      'Balancearte mucho hacia atrás para bajar el peso.',
      'Tirar solo con los brazos: piensa en bajar los codos hacia las caderas.',
    ],
    musculos: 'Dorsales, bíceps y espalda media',
  ),
  'pullover': GuiaEjercicio(
    id: 'pullover',
    movimiento: 'Pullover en polea',
    escena: EscenaEjercicio(
      aparato: Aparato.polea,
      ancla: Offset(0.64, 0.03),
      inicio: Pose(tronco: 14, brazo: 160, antebrazo: 160),
      fin: Pose(tronco: 14, brazo: 15, antebrazo: 15),
    ),
    faseIda: 'Baja los brazos casi rectos hacia los muslos',
    faseVuelta: 'Sube despacio sintiendo el estiramiento',
    pasos: [
      'De pie frente a la polea alta, ligeramente inclinado hacia delante. Agarra la cuerda o barra con los brazos casi rectos.',
      'Baja los brazos en arco, casi sin doblar los codos, hasta los muslos, apretando los dorsales.',
      'Vuelve despacio hasta sentir el estiramiento de la espalda.',
    ],
    errores: [
      'Doblar los codos y convertirlo en un tríceps.',
      'Mover el torso arriba y abajo para ayudarte.',
      'Soltar la tensión arriba.',
    ],
    musculos: 'Dorsales',
  ),
  'curl': GuiaEjercicio(
    id: 'curl',
    movimiento: 'Curl de bíceps',
    escena: EscenaEjercicio(
      aparato: Aparato.mancuerna,
      inicio: Pose(brazo: 3, antebrazo: 3),
      fin: Pose(brazo: 5, antebrazo: 150),
    ),
    faseIda: 'Sube el peso doblando solo el codo',
    faseVuelta: 'Baja despacio hasta estirar el brazo',
    pasos: [
      'De pie, espalda recta y codos pegados a los costados. Agarra las mancuernas o la barra con las palmas al frente.',
      'Sube el peso doblando el codo, sin mover el brazo hacia delante, hasta que el bíceps esté bien contraído.',
      'Aprieta un segundo arriba.',
      'Baja en 2-3 segundos hasta estirar casi del todo el brazo.',
    ],
    errores: [
      'Balancear el cuerpo para subir el peso: baja la carga.',
      'Despegar los codos del cuerpo.',
      'Bajar de golpe sin controlar.',
    ],
    musculos: 'Bíceps y antebrazos',
  ),
  'pushdown': GuiaEjercicio(
    id: 'pushdown',
    movimiento: 'Extensión de tríceps en polea',
    escena: EscenaEjercicio(
      aparato: Aparato.polea,
      ancla: Offset(0.62, 0.04),
      inicio: Pose(tronco: 6, brazo: 5, antebrazo: 100),
      fin: Pose(tronco: 6, brazo: 5, antebrazo: 2),
    ),
    faseIda: 'Estira los codos empujando hacia abajo',
    faseVuelta: 'Sube despacio sin despegar los codos',
    pasos: [
      'De pie frente a la polea alta, pies firmes. Agarra la cuerda o barra con los codos pegados a los costados.',
      'Empuja hacia abajo estirando los codos del todo y aprieta el tríceps un segundo.',
      'Sube despacio hasta que el antebrazo quede casi paralelo al suelo, sin mover los codos.',
    ],
    errores: [
      'Despegar los codos del cuerpo o balancearte hacia delante.',
      'Usar demasiado peso y ayudarte con los hombros.',
      'No estirar del todo abajo.',
    ],
    musculos: 'Tríceps',
  ),
  'triceps_cabeza': GuiaEjercicio(
    id: 'triceps_cabeza',
    movimiento: 'Extensión de tríceps sobre la cabeza',
    escena: EscenaEjercicio(
      aparato: Aparato.mancuerna,
      inicio: Pose(brazo: 175, antebrazo: -10),
      fin: Pose(brazo: 177, antebrazo: -182),
    ),
    faseIda: 'Estira los codos llevando el peso arriba',
    faseVuelta: 'Baja el peso detrás de la cabeza',
    pasos: [
      'De pie o sentado, sujeta una mancuerna con las dos manos y súbela con los brazos estirados sobre la cabeza.',
      'Dobla los codos para bajar el peso por detrás de la cabeza, manteniendo los codos apuntando al techo y cerca de las orejas.',
      'Estira los codos para subir el peso sin mover los brazos.',
      'En el press francés (tumbado) el movimiento es el mismo: el peso baja hacia la frente y sube estirando los codos.',
    ],
    errores: [
      'Abrir los codos hacia los lados.',
      'Arquear la espalda al subir el peso.',
      'Usar demasiado peso y perder la técnica.',
    ],
    musculos: 'Tríceps (cabeza larga)',
  ),
  'patada': GuiaEjercicio(
    id: 'patada',
    movimiento: 'Patada de glúteo en polea',
    escena: EscenaEjercicio(
      tobillo: Offset(0.5, 0.9),
      inicio: Pose(tronco: 18, brazo: 70, antebrazo: 100, muslo2: 8, pierna2: 8),
      fin: Pose(tronco: 22, brazo: 70, antebrazo: 100, muslo2: -42, pierna2: -42),
    ),
    faseIda: 'Lleva la pierna hacia atrás apretando el glúteo',
    faseVuelta: 'Vuelve despacio sin balancearte',
    pasos: [
      'Colócate frente a la polea baja con la correa en el tobillo. Apóyate en el soporte con el torso algo inclinado.',
      'Lleva la pierna hacia atrás con la rodilla casi estirada, apretando el glúteo, sin arquear la espalda.',
      'Aguanta un segundo arriba y vuelve despacio sin apoyar el peso.',
    ],
    errores: [
      'Arquear la zona lumbar para subir la pierna más alto.',
      'Balancear la pierna con impulso.',
      'Girar la cadera al subir.',
    ],
    musculos: 'Glúteos',
  ),
};
