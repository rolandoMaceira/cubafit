import '../../core/app_info.dart';

/// Un apartado de un texto legal: un título y uno o más párrafos.
class SeccionLegal {
  const SeccionLegal(this.titulo, this.parrafos);

  final String titulo;
  final List<String> parrafos;
}

/// Fecha de la última revisión de los textos. Cámbiala cuando los edites.
const kLegalActualizado = '11 de octubre de 2026';

final _contacto = kCorreoContacto.isEmpty
    ? 'Puedes contactarnos por el canal donde descargaste la app.'
    : 'Escríbenos a $kCorreoContacto.';

final _quien = kResponsable.isEmpty ? '' : 'Responsable: $kResponsable. ';

/// Términos de uso.
final List<SeccionLegal> terminosDeUso = [
  SeccionLegal('1. Qué es $kNombreApp', [
    '$kNombreApp te ayuda a llevar un diario de lo que comes: calcula calorías y macronutrientes a partir de '
        'fotos, códigos de barras, etiquetas, cartas de restaurante, recetas o lo que dictas, y te propone metas '
        'diarias según los datos que nos das.',
    'Al crear una cuenta o usar la app aceptas estos términos. Si no estás de acuerdo, no la uses.',
  ]),
  const SeccionLegal('2. No es consejo médico', [
    'La información de la app es orientativa y no sustituye el consejo de un médico, nutricionista o dietista. '
        'Antes de cambiar tu alimentación de forma importante, consulta con un profesional de la salud.',
    'Consúltalo siempre si tienes una enfermedad (por ejemplo, diabetes), un trastorno de la conducta alimentaria, '
        'estás embarazada o en lactancia, o si eres menor de edad. No uses las metas de la app para perder peso '
        'de forma extrema.',
  ]),
  const SeccionLegal('3. Los resultados son estimaciones', [
    'Los gramos, calorías y macros que muestra la app son aproximados. Los que se calculan con inteligencia '
        'artificial (fotos, carta, receta, voz y medición de porciones) pueden contener errores: la IA puede '
        'confundir un alimento o equivocarse con las cantidades, sobre todo con el tamaño de las porciones.',
    'Revisa y corrige las cantidades antes de guardarlas. No garantizamos que los valores sean exactos ni que '
        'sirvan para un fin médico.',
  ]),
  const SeccionLegal('4. Tu cuenta', [
    'Debes tener al menos 16 años para usar la app. Eres responsable de mantener tu contraseña en secreto y de lo '
        'que ocurra desde tu cuenta.',
    'Los datos que nos des (edad, peso, altura, objetivo) deben ser tuyos y veraces, porque con ellos se '
        'calculan tus metas.',
  ]),
  const SeccionLegal('5. Uso aceptable', [
    'No uses la app para algo ilegal, para intentar acceder a datos de otras personas, para sobrecargar o '
        'atacar el servicio, ni para extraer sus datos de forma automática. Tampoco envíes a la IA fotos de '
        'otras personas ni contenido que no te corresponda.',
  ]),
  const SeccionLegal('6. Tu contenido', [
    'Tus datos, fotos y textos siguen siendo tuyos. Nos das permiso para procesarlos únicamente para ofrecerte '
        'el servicio, como se explica en la Política de privacidad.',
  ]),
  const SeccionLegal('7. Servicios de terceros', [
    'Para funcionar, la app usa servicios de otras empresas: Supabase (cuenta y datos), Google Gemini '
        '(reconocimiento de comida con IA), Open Food Facts (datos de productos por código de barras) y el '
        'reconocimiento de voz de tu teléfono. Su disponibilidad y sus condiciones no dependen de nosotros.',
  ]),
  const SeccionLegal('8. Disponibilidad y responsabilidad', [
    'La app se ofrece «tal cual», sin garantías de que esté siempre disponible o libre de errores. Puede cambiar, '
        'tener límites de uso o dejar de ofrecer alguna función.',
    'En la medida en que la ley lo permita, no somos responsables de daños derivados de usar la app o de fiarte '
        'de sus estimaciones, ni de decisiones sobre tu salud o tu dieta que tomes a partir de ellas.',
  ]),
  SeccionLegal('9. Terminar el uso', [
    'Puedes dejar de usar la app cuando quieras, y borrar tu cuenta y todos tus datos desde Perfil › '
        'Eliminar mi cuenta.',
    'Podemos suspender una cuenta si se incumplen estos términos.',
  ]),
  const SeccionLegal('10. Cambios en los términos', [
    'Podemos actualizar estos términos. Si el cambio es importante, te avisaremos en la app. Seguir usándola '
        'después significa que aceptas la versión nueva.',
  ]),
  SeccionLegal('11. Contacto', ['$_quien$_contacto'.trim()]),
];

/// Política de privacidad.
final List<SeccionLegal> politicaDePrivacidad = [
  SeccionLegal('1. Quién trata tus datos', [
    '$_quien$_contacto'.trim(),
    'Esta política explica qué datos guarda $kNombreApp, para qué los usa y con quién los comparte.',
  ]),
  const SeccionLegal('2. Qué datos guardamos', [
    'Cuenta: tu nombre, correo electrónico y contraseña (la contraseña se guarda cifrada por el proveedor de '
        'autenticación; nosotros no la vemos).',
    'Perfil y objetivos: sexo, edad, altura, peso, peso meta, objetivo, ritmo y nivel de actividad, y las metas '
        'diarias de calorías y macros que se calculan con ellos.',
    'Tu diario: comidas registradas, agua, peso a lo largo del tiempo, ayunos, ánimo y hambre, retos, '
        'alimentos y recetas que creas, y el historial de tus escaneos (el resultado, no la foto).',
    'Preferencias: unidades, modo oscuro, recordatorios, favoritos y listas.',
    'Foto de perfil, solo si decides subirla.',
    'Estos datos incluyen información relacionada con tu salud (peso, objetivos, ánimo). Los tratamos solo para '
        'darte el servicio y con tu consentimiento al crear la cuenta.',
  ]),
  const SeccionLegal('3. Fotos, textos y voz que envías a la IA', [
    'Cuando escaneas comida, una etiqueta, una carta o mides una porción, la foto se envía a nuestro servidor y '
        'de ahí al servicio de inteligencia artificial Google Gemini para que la analice. Lo mismo ocurre con el '
        'texto de una receta o de lo que dictas, y con los números de un código de barras, que además se '
        'consultan en Open Food Facts.',
    'No guardamos esas fotos en nuestros servidores: solo se guarda el resultado del análisis en tu historial.',
    'La voz la convierte en texto el servicio de reconocimiento de tu teléfono (Google en Android, Apple en '
        'iPhone). Nosotros solo recibimos el texto, no el audio.',
    'Importante: usamos la capa gratuita de Google Gemini. Según las condiciones de Google, el contenido que se '
        'envía a la capa gratuita puede usarse para mejorar sus productos. Por eso, no fotografíes a personas, '
        'documentos ni nada que no quieras compartir.',
  ]),
  const SeccionLegal('4. Para qué usamos tus datos', [
    'Para calcular tus metas, registrar tu diario, mostrarte tu progreso y estadísticas, darte consejos '
        '(como el coach semanal) y reconocer lo que comes.',
    'No vendemos tus datos ni los usamos para publicidad.',
  ]),
  const SeccionLegal('5. Con quién los compartimos', [
    'Supabase: aloja la cuenta, la base de datos y las funciones del servidor (servidores en Estados Unidos).',
    'Google (Gemini): recibe las fotos y textos para analizarlos, como se explica arriba.',
    'Open Food Facts: recibe solo el número del código de barras.',
    'No compartimos tus datos con nadie más, salvo que una ley o una autoridad nos obligue.',
  ]),
  const SeccionLegal('6. Dónde se guardan y cuánto tiempo', [
    'Tus datos se guardan en servidores de Supabase, fuera de tu país. Cada usuario solo puede leer y modificar '
        'sus propios datos, y la comunicación va cifrada.',
    'Los conservamos mientras tengas la cuenta. Si la eliminas, se borran tus datos y tu foto de perfil.',
  ]),
  SeccionLegal('7. Tus derechos', [
    'Puedes acceder a tus datos, corregirlos (desde Perfil › Editar perfil), pedir una copia, pedir que se '
        'eliminen o oponerte a su uso.',
    'Puedes borrar tu cuenta y todos tus datos tú mismo desde Perfil › Eliminar mi cuenta: se eliminan al '
        'momento y no se pueden recuperar. Para cualquier otra gestión, contáctanos. $_contacto',
  ]),
  const SeccionLegal('8. Menores', [
    'La app no está dirigida a menores de 16 años y no recogemos datos de ellos a sabiendas. Si crees que un '
        'menor se ha registrado, avísanos y borraremos la cuenta.',
  ]),
  const SeccionLegal('9. Seguridad', [
    'Aplicamos medidas razonables para proteger tus datos, pero ningún sistema es totalmente seguro. Usa una '
        'contraseña única y no la compartas.',
  ]),
  const SeccionLegal('10. Cambios en esta política', [
    'Si cambiamos esta política de forma importante, te avisaremos en la app. La fecha de la última '
        'actualización aparece arriba.',
  ]),
];
