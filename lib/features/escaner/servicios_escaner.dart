import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/models.dart' show Metas;
import '../coach/chat_logica.dart';
import '../entrenador/entrenador_logica.dart';
import '../onboarding/plan.dart' show Objetivo;
import '../plan_comidas/plan_comidas_logica.dart';
import 'escaneo.dart';

/// Reconoce la comida de una foto.
abstract interface class ReconocimientoService {
  /// [foto] es nula si no hay cámara (vistas previas).
  Future<ResultadoEscaneo> reconocer(Uint8List? foto, ModoEscaneo modo);

  /// Lee los platos de la foto de una carta de restaurante.
  Future<List<PlatoCarta>> leerCarta(Uint8List foto);

  /// Interpreta una receta escrita en lenguaje natural ("300 g de lentejas, 2 tomates…")
  /// y calcula los gramos y los nutrientes de cada ingrediente.
  Future<ResultadoEscaneo> interpretarReceta(String texto);

  /// Interpreta lo que el usuario dictó que comió («dos huevos y un café con leche»).
  Future<ResultadoEscaneo> interpretarDictado(String texto);

  /// Estima el volumen y los gramos de cada alimento a partir de una o dos
  /// fotos del plato (de arriba y de lado) y del diámetro del plato como escala.
  Future<ResultadoEscaneo> medirPorcion(List<Uint8List> fotos, {double platoCm = 26});

  /// Pide a la IA una rutina personalizada para [config].
  Future<Rutina> armarRutina(ConfigEntreno config, {double? pesoKg, int? edad, String? sexo});

  /// Responde al último mensaje de [historial] como entrenador y nutricionista.
  /// [contexto] resume lo que se sabe de la persona.
  Future<RespuestaCoach> conversarCoach(List<MensajeCoach> historial, String contexto);

  /// Pide a la IA los platos de la dieta de esta persona.
  Future<BancoPlatos> armarDieta(Metas metas, Objetivo objetivo, PrefsDieta prefs);
}

/// Devuelve los resultados de ejemplo del diseño mientras no hay IA. Usa la
/// foto tomada para que se vea lo que el usuario fotografió.
class ReconocimientoSimulado implements ReconocimientoService {
  const ReconocimientoSimulado({this.espera = const Duration(milliseconds: 900)});

  final Duration espera;

  @override
  Future<ResultadoEscaneo> reconocer(Uint8List? foto, ModoEscaneo modo) async {
    await Future<void>.delayed(espera);
    final base = switch (modo) {
      ModoEscaneo.comida => EjemplosEscaneo.plato,
      ModoEscaneo.codigo => EjemplosEscaneo.yogur,
      ModoEscaneo.etiqueta => EjemplosEscaneo.etiqueta,
    };
    final ImageProvider? imagen = foto != null
        ? MemoryImage(foto)
        : (modo == ModoEscaneo.comida ? const AssetImage('assets/images/plato.jpg') : null);
    return base.con(foto: imagen, fecha: DateTime.now());
  }

  @override
  Future<Rutina> armarRutina(ConfigEntreno config, {double? pesoKg, int? edad, String? sexo}) async {
    await Future<void>.delayed(espera);
    return generarRutina(config);
  }

  @override
  Future<RespuestaCoach> conversarCoach(List<MensajeCoach> historial, String contexto) async {
    await Future<void>.delayed(espera);
    final ultima = historial.lastWhere((m) => m.esUsuario, orElse: () => historial.last);
    return respuestaDeEjemplo(ultima.texto);
  }

  @override
  Future<BancoPlatos> armarDieta(Metas metas, Objetivo objetivo, PrefsDieta prefs) async {
    await Future<void>.delayed(espera);
    return bancoLocal(prefs);
  }

  @override
  Future<List<PlatoCarta>> leerCarta(Uint8List foto) async {
    await Future<void>.delayed(espera);
    return cartaEjemplo;
  }

  @override
  Future<ResultadoEscaneo> interpretarReceta(String texto) async {
    await Future<void>.delayed(espera);
    return const ResultadoEscaneo(tipo: TipoEscaneo.plato, nombre: 'Lentejas con verduras', ingredientes: recetaEjemplo);
  }

  @override
  Future<ResultadoEscaneo> interpretarDictado(String texto) async {
    await Future<void>.delayed(espera);
    return const ResultadoEscaneo(tipo: TipoEscaneo.plato, nombre: 'Lo que dictaste', ingredientes: dictadoEjemplo);
  }

  @override
  Future<ResultadoEscaneo> medirPorcion(List<Uint8List> fotos, {double platoCm = 26}) async {
    await Future<void>.delayed(espera);
    return porcionEjemplo;
  }
}

/// El reconocimiento falló con un motivo que el usuario puede entender.
class ReconocimientoFallo implements Exception {
  const ReconocimientoFallo(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Reconocimiento real: la foto va a la función `reconocer` de Supabase, que
/// usa Gemini (capa gratuita) para comida y etiquetas, y Open Food Facts para
/// códigos de barras. La clave de la IA nunca sale del servidor.
class ReconocimientoRemoto implements ReconocimientoService {
  ReconocimientoRemoto(this._db);

  final SupabaseClient _db;

  Future<Map<String, dynamic>> _invocar(
    String modo, {
    Uint8List? foto,
    String? texto,
    List<Uint8List>? fotos,
    double? platoCm,
    List<Map<String, String>>? mensajes,
  }) async {
    try {
      final r = await _db.functions.invoke(
        'reconocer',
        body: {
          'modo': modo,
          if (foto != null) 'imagen': base64Encode(foto),
          'texto': ?texto,
          if (fotos != null) 'imagenes': [for (final f in fotos) base64Encode(f)],
          'plato_cm': ?platoCm,
          'mensajes': ?mensajes,
        },
      );
      return (r.data as Map).cast<String, dynamic>();
    } on FunctionException catch (e) {
      final d = e.details;
      final msg = d is Map ? d['error'] as String? : null;
      throw ReconocimientoFallo(msg ?? 'No pudimos analizar la foto. Inténtalo de nuevo.');
    } catch (_) {
      throw const ReconocimientoFallo('Sin conexión. Revisa tu internet e inténtalo de nuevo.');
    }
  }

  @override
  Future<ResultadoEscaneo> reconocer(Uint8List? foto, ModoEscaneo modo) async {
    if (foto == null) throw const ReconocimientoFallo('No se pudo tomar la foto. Inténtalo de nuevo.');
    return resultadoDesdeIA(await _invocar(modo.name, foto: foto), foto: MemoryImage(foto));
  }

  @override
  Future<Rutina> armarRutina(ConfigEntreno config, {double? pesoKg, int? edad, String? sexo}) async {
    final j = await _invocar('entrenador', texto: descripcionParaIA(config, pesoKg: pesoKg, edad: edad, sexo: sexo));
    final rutina = rutinaDesdeJson(config, j);
    if (rutina == null) throw const ReconocimientoFallo('No pudimos armar la rutina. Inténtalo de nuevo.');
    return rutina;
  }

  @override
  Future<RespuestaCoach> conversarCoach(List<MensajeCoach> historial, String contexto) async {
    final recientes = historial.length > maxMensajesParaIA ? historial.sublist(historial.length - maxMensajesParaIA) : historial;
    final j = await _invocar(
      'coach',
      texto: contexto,
      mensajes: [
        for (final m in recientes) {'rol': m.esUsuario ? 'usuario' : 'coach', 'texto': m.texto},
      ],
    );
    final texto = j['respuesta'];
    if (texto is! String || texto.trim().isEmpty) {
      throw const ReconocimientoFallo('El coach no pudo responder ahora. Inténtalo de nuevo.');
    }
    return RespuestaCoach(
      texto.trim(),
      sugerencias: [
        for (final t in (j['sugerencias'] as List? ?? const []))
          if (t is String && t.trim().isNotEmpty) t.trim(),
      ],
    );
  }

  @override
  Future<BancoPlatos> armarDieta(Metas metas, Objetivo objetivo, PrefsDieta prefs) async {
    final j = await _invocar('dieta', texto: descripcionDietaParaIA(metas, objetivo, prefs));
    final banco = bancoDesdeJson(j);
    if (banco == null) throw const ReconocimientoFallo('No pudimos armar la dieta. Inténtalo de nuevo.');
    return banco;
  }

  @override
  Future<List<PlatoCarta>> leerCarta(Uint8List foto) async {
    final j = await _invocar('carta', foto: foto);
    final platos = [for (final p in (j['platos'] as List? ?? const [])) PlatoCarta.fromJson((p as Map).cast())];
    if (platos.isEmpty) throw const ReconocimientoFallo('No pudimos leer la carta. Inténtalo con más luz.');
    return platos;
  }

  @override
  Future<ResultadoEscaneo> interpretarReceta(String texto) async =>
      resultadoDesdeIA(await _invocar('receta', texto: texto));

  @override
  Future<ResultadoEscaneo> interpretarDictado(String texto) async =>
      resultadoDesdeIA(await _invocar('dictado', texto: texto));

  @override
  Future<ResultadoEscaneo> medirPorcion(List<Uint8List> fotos, {double platoCm = 26}) async => resultadoDesdeIA(
    await _invocar('porcion', fotos: fotos, platoCm: platoCm),
    foto: MemoryImage(fotos.first),
  );
}

/// Convierte la respuesta de la función `reconocer` en un resultado.
ResultadoEscaneo resultadoDesdeIA(Map<String, dynamic> j, {ImageProvider? foto}) {
  final ingredientes = [
    for (final i in (j['ingredientes'] as List? ?? const [])) IngredienteDetectado.fromJson((i as Map).cast()),
  ];
  if (ingredientes.isEmpty) throw const ReconocimientoFallo('No pudimos reconocer nada en la foto.');
  return ResultadoEscaneo(
    tipo: TipoEscaneo.values.byName(j['tipo'] as String),
    nombre: j['nombre'] as String,
    ingredientes: ingredientes,
    descripcion: j['descripcion'] as String?,
    confianza: (j['confianza'] as num?)?.toDouble(),
    calidad: j['calidad'] is Map ? Calidad.fromJson((j['calidad'] as Map).cast()) : null,
    foto: foto,
    fecha: DateTime.now(),
  );
}

/// Historial de escaneos del usuario.
abstract interface class EscaneosRepo {
  Future<ResultadoEscaneo> guardar(ResultadoEscaneo r);
  Future<List<ResultadoEscaneo>> recientes({int limite = 50});
}

class SupabaseEscaneosRepo implements EscaneosRepo {
  SupabaseEscaneosRepo(this._db);

  final SupabaseClient _db;

  @override
  Future<ResultadoEscaneo> guardar(ResultadoEscaneo r) async {
    final row = await _db
        .from('escaneos')
        .insert({
          'tipo': r.tipo.name,
          'nombre': r.nombre,
          'kcal': r.total.kcal,
          'gramos': r.gramos,
          'datos': r.datosJson(),
        })
        .select('id, creado_en')
        .single();
    return r.con(id: row['id'] as String, fecha: DateTime.parse(row['creado_en'] as String).toLocal());
  }

  @override
  Future<List<ResultadoEscaneo>> recientes({int limite = 50}) async {
    final rows = await _db.from('escaneos').select().order('creado_en', ascending: false).limit(limite);
    return rows.map(escaneoDesdeFila).toList();
  }
}

ResultadoEscaneo escaneoDesdeFila(Map<String, dynamic> r) {
  final datos = (r['datos'] as Map?)?.cast<String, dynamic>() ?? const {};
  final ingredientes = [
    for (final i in (datos['ingredientes'] as List? ?? const [])) IngredienteDetectado.fromJson((i as Map).cast()),
  ];
  // Los resultados de ejemplo muestran su foto de ejemplo en el historial.
  final ejemplo = r['tipo'] == 'plato' && datos['simulado'] == true;
  return ResultadoEscaneo(
    id: r['id'] as String?,
    tipo: TipoEscaneo.values.byName(r['tipo'] as String),
    nombre: r['nombre'] as String,
    ingredientes: ingredientes,
    descripcion: datos['descripcion'] as String?,
    confianza: (datos['confianza'] as num?)?.toDouble(),
    calidad: datos['calidad'] is Map ? Calidad.fromJson((datos['calidad'] as Map).cast()) : null,
    simulado: datos['simulado'] == true,
    foto: ejemplo
        ? const AssetImage('assets/images/plato.jpg')
        : (ingredientes.length == 1 && ingredientes.first.imagen != null
              ? AssetImage(ingredientes.first.imagen!)
              : null),
    fecha: DateTime.parse(r['creado_en'] as String).toLocal(),
  );
}

/// Historial en memoria (vistas previas y tests).
class EscaneosEnMemoria implements EscaneosRepo {
  EscaneosEnMemoria([List<ResultadoEscaneo>? iniciales]) : lista = [...?iniciales];

  final List<ResultadoEscaneo> lista;

  @override
  Future<ResultadoEscaneo> guardar(ResultadoEscaneo r) async {
    final guardado = r.con(id: 'e${lista.length}', fecha: r.fecha ?? DateTime.now());
    lista.insert(0, guardado);
    return guardado;
  }

  @override
  Future<List<ResultadoEscaneo>> recientes({int limite = 50}) async => lista.take(limite).toList();
}

/// Lo que el escáner necesita de la cámara.
abstract class CamaraControl extends ChangeNotifier {
  bool get lista;

  /// Mensaje si no se pudo abrir (sin permiso, sin cámara…).
  String? get error;
  Future<void> iniciar();
  Widget visor();

  /// Falso si la cámara no tiene flash.
  Future<bool> flash(bool encendido);
  Future<Uint8List?> capturar();
}

/// Cámara trasera del teléfono.
class CamaraReal extends CamaraControl {
  CameraController? _c;
  String? _error;

  @override
  bool get lista => _c?.value.isInitialized ?? false;

  @override
  String? get error => _error;

  @override
  Future<void> iniciar() async {
    try {
      final camaras = await availableCameras();
      if (camaras.isEmpty) {
        _error = 'No encontramos una cámara en este dispositivo.';
        notifyListeners();
        return;
      }
      final trasera = camaras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => camaras.first,
      );
      final c = CameraController(trasera, ResolutionPreset.high, enableAudio: false);
      await c.initialize();
      _c = c;
    } on CameraException catch (e) {
      _error = e.code.contains('Denied') || e.code.contains('denied')
          ? 'Permite el acceso a la cámara en los ajustes para escanear.'
          : 'No se pudo abrir la cámara.';
    }
    notifyListeners();
  }

  @override
  Widget visor() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return const SizedBox.expand();
    // La vista previa llega en horizontal: se gira y se recorta para cubrir.
    final size = c.value.previewSize!;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: size.height, height: size.width, child: CameraPreview(c)),
      ),
    );
  }

  @override
  Future<bool> flash(bool encendido) async {
    try {
      await _c?.setFlashMode(encendido ? FlashMode.torch : FlashMode.off);
      return true;
    } on CameraException {
      // Cámaras sin linterna (webcams, algunos teléfonos).
      return false;
    }
  }

  @override
  Future<Uint8List?> capturar() async {
    final c = _c;
    if (c == null || !c.value.isInitialized || c.value.isTakingPicture) return null;
    final foto = await c.takePicture();
    return foto.readAsBytes();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }
}

/// Cámara de mentira que muestra una foto fija (vistas previas y tests).
class CamaraDemo extends CamaraControl {
  CamaraDemo([this.imagen = 'assets/images/plato.jpg']);

  final String imagen;

  @override
  bool get lista => true;

  @override
  String? get error => null;

  @override
  Future<void> iniciar() async {}

  @override
  Widget visor() => Image.asset(imagen, fit: BoxFit.cover, width: double.infinity, height: double.infinity);

  @override
  Future<bool> flash(bool encendido) async => true;

  @override
  Future<Uint8List?> capturar() async => null;
}
