import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../core/unidades.dart';
import '../features/coach/chat_logica.dart';
import '../features/entrenador/entrenador_logica.dart';
import '../features/onboarding/plan.dart';
import '../features/plan_comidas/plan_comidas_logica.dart';
import 'auth_service.dart';
import 'datos_repo.dart';

/// Datos de la cuenta que viven en la metadata del usuario: nombre, perfil
/// del onboarding y preferencias.
class CuentaStore extends ChangeNotifier {
  CuentaStore(this._auth, Map<String, dynamic>? metadata, {this.email, DatosRepo? datos})
    : _datos = datos, // ignore: prefer_initializing_formals
      _nombre = (metadata?['nombre'] as String?)?.trim() ?? '',
      _perfil = metadata?['perfil'] is Map<String, dynamic>
          ? PerfilInicial.fromJson(metadata!['perfil'] as Map<String, dynamic>)
          : null,
      _prefs = Map<String, dynamic>.from(metadata?['prefs'] as Map? ?? const {});

  final AuthService _auth;
  final DatosRepo? _datos;
  final Map<String, Object?> _blobs = {};
  String _nombre;
  PerfilInicial? _perfil;
  final Map<String, dynamic> _prefs;

  /// Correo de la cuenta.
  String? email;

  String get nombre => _nombre;

  /// Nulo en cuentas creadas antes del onboarding nuevo.
  PerfilInicial? get perfil => _perfil;

  /// El perfil o, si no hay, los valores por defecto (para calcular un plan).
  PerfilInicial get perfilOPorDefecto => _perfil ?? PerfilInicial();

  bool get oscuro => _prefs['oscuro'] == true;
  bool get recordatorios => _prefs['recordatorios'] != false;
  Unidades get unidades => Unidades.fromJson(_prefs['unidades']);

  /// Avisos ya leídos (ids).
  Set<String> get leidas => {...?(_prefs['leidas'] as List?)?.cast<String>()};

  /// Usar comodín automáticamente en la racha.
  bool get comodinAutomatico => _prefs['comodin_auto'] != false;

  /// Horas de ayuno del plan (14, 16 o 18).
  int get planAyuno => (_prefs['ayuno_plan'] as num?)?.toInt() ?? 16;
  Object? get recordatoriosJson => _prefs['recordatorios_cfg'];

  /// Plan de entrenamiento elegido, o nulo si aún no armó uno.
  ConfigEntreno? get configEntreno =>
      _prefs['entreno_cfg'] == null ? null : ConfigEntreno.fromJson(_prefs['entreno_cfg']);

  void setConfigEntreno(ConfigEntreno cfg) => _setPref('entreno_cfg', cfg.toJson());

  /// Trae los datos voluminosos de la cuenta (rutina de la IA, plan de comidas,
  /// charla con el coach) y pasa a la tabla los que antes iban en la metadata.
  Future<void> cargarDatos() async {
    final repo = _datos;
    if (repo == null) return;
    try {
      _blobs
        ..clear()
        ..addAll(await repo.leerTodo());
    } catch (_) {
      return;
    }
    final vieja = _prefs['entreno_ia'];
    if (vieja != null) {
      if (!_blobs.containsKey('entreno_ia')) await setDato('entreno_ia', vieja);
      _prefs.remove('entreno_ia');
      try {
        await _auth.guardarDatos({'prefs': Map<String, dynamic>.from(_prefs)});
      } on AuthFallo {
        // Se limpiará la próxima vez.
      }
    }
    notifyListeners();
  }

  /// Un dato voluminoso guardado con [setDato].
  Object? dato(String clave) => _blobs[clave];

  /// Guarda un dato voluminoso; si no hay red queda al menos en esta sesión.
  Future<void> setDato(String clave, Object valor) async {
    _blobs[clave] = valor;
    notifyListeners();
    try {
      await _datos?.guardar(clave, valor);
    } catch (_) {
      // Sin conexión: se vuelve a guardar la próxima vez que cambie.
    }
  }

  Future<void> borrarDato(String clave) async {
    _blobs.remove(clave);
    notifyListeners();
    try {
      await _datos?.borrar(clave);
    } catch (_) {}
  }

  /// La rutina que armó la IA, solo si fue para la configuración actual.
  Rutina? get rutinaIA {
    final cfg = configEntreno;
    final guardada = _blobs['entreno_ia'];
    if (cfg == null || guardada is! Map) return null;
    if (ConfigEntreno.fromJson(guardada['cfg']) != cfg) return null;
    return rutinaDesdeJson(cfg, guardada['rutina']);
  }

  void setRutinaIA(Rutina r) => setDato('entreno_ia', {'cfg': r.config.toJson(), 'rutina': rutinaAJson(r)});

  /// Cómo quiere comer la persona (comidas al día, exclusiones, lo que consigue).
  PrefsDieta get prefsDieta => PrefsDieta.fromJson(_prefs['dieta_prefs']);

  /// Guarda las preferencias y olvida los cambios de platos hechos a mano.
  void setPrefsDieta(PrefsDieta p) {
    _setPref('dieta_prefs', p.toJson());
    borrarDato('dieta_cambios');
  }

  /// Los platos que armó la IA, solo si fueron para las preferencias actuales.
  BancoPlatos? get bancoDietaIA {
    final guardado = _blobs['dieta_ia'];
    if (guardado is! Map || PrefsDieta.fromJson(guardado['prefs']) != prefsDieta) return null;
    return bancoDesdeJson(guardado['banco']);
  }

  void setBancoDietaIA(BancoPlatos b) {
    setDato('dieta_ia', {'prefs': prefsDieta.toJson(), 'banco': bancoAJson(b)});
    borrarDato('dieta_cambios');
  }

  /// Platos cambiados a mano en el plan: «día:puesto» → desplazamiento.
  Map<String, int> get cambiosDieta {
    final g = _blobs['dieta_cambios'];
    if (g is! Map) return const {};
    return {
      for (final e in g.entries)
        if (e.key is String && e.value is num) e.key as String: (e.value as num).toInt(),
    };
  }

  void cambiarPlatoDieta(String clave) =>
      setDato('dieta_cambios', {...cambiosDieta, clave: (cambiosDieta[clave] ?? 0) + 1});

  /// La charla con el coach (se guarda en la cuenta, no en el teléfono).
  List<MensajeCoach> get charlaCoach => historialDesdeJson(_blobs['coach_chat']);

  void guardarCharlaCoach(List<MensajeCoach> h) => setDato('coach_chat', historialAJson(h));

  void borrarCharlaCoach() => borrarDato('coach_chat');

  void setComodinAutomatico(bool v) => _setPref('comodin_auto', v);
  void setPlanAyuno(int horas) => _setPref('ayuno_plan', horas);
  void setRecordatoriosJson(Map<String, dynamic> cfg) => _setPref('recordatorios_cfg', cfg);

  void setOscuro(bool v) => _setPref('oscuro', v);
  void setRecordatorios(bool v) => _setPref('recordatorios', v);
  void setUnidades(Unidades u) => _setPref('unidades', u.toJson());

  /// Marca avisos como leídos; se guardan solo los más recientes.
  void marcarLeidas(Iterable<String> ids) {
    final todas = [...leidas, ...ids.where((i) => !leidas.contains(i))];
    _setPref('leidas', todas.length > 40 ? todas.sublist(todas.length - 40) : todas);
  }

  /// Casillas marcadas (retos del coach, lista de la compra): los ids ya
  /// llevan la semana dentro, así que no hace falta limpiarlos.
  Set<String> get marcados => {...?(_prefs['marcados'] as List?)?.cast<String>()};

  void alternarMarcado(String id) {
    final s = {...marcados};
    if (!s.remove(id)) s.add(id);
    final todas = s.toList();
    _setPref('marcados', todas.length > 200 ? todas.sublist(todas.length - 200) : todas);
  }

  /// Ids de alimentos marcados como favoritos (platos e ingredientes del
  /// catálogo; los escaneados no tienen un id estable para guardar).
  Set<String> get favoritos => {...?(_prefs['favoritos'] as List?)?.cast<String>()};

  void alternarFavorito(String alimentoId) {
    final s = {...favoritos};
    if (!s.remove(alimentoId)) s.add(alimentoId);
    _setPref('favoritos', s.toList());
  }

  /// Artículos que el usuario añadió a mano a la lista de la compra.
  List<String> get compraExtra => [...?(_prefs['compra_extra'] as List?)?.cast<String>()];

  void anadirCompraExtra(String texto) => _setPref('compra_extra', [...compraExtra, texto]);

  void quitarCompraExtra(String texto) => _setPref('compra_extra', compraExtra.where((t) => t != texto).toList());

  Future<void> _setPref(String clave, Object valor) async {
    final antes = _prefs[clave];
    _prefs[clave] = valor;
    notifyListeners();
    try {
      await _auth.guardarDatos({'prefs': Map<String, dynamic>.from(_prefs)});
    } on AuthFallo {
      // Si no se pudo guardar, la preferencia vuelve a como estaba.
      _prefs[clave] = antes;
      notifyListeners();
    }
  }

  /// Guarda nombre y perfil. Lanza [AuthFallo] si no se pudo.
  Future<void> guardarPerfil({required String nombre, required PerfilInicial perfil}) async {
    await _auth.guardarDatos({'nombre': nombre, 'perfil': perfil.toJson()});
    _nombre = nombre;
    _perfil = perfil;
    notifyListeners();
  }

  /// URL de la foto de perfil, o nulo si no ha subido ninguna.
  String? get avatarUrl => _prefs['avatar_url'] as String?;

  /// Sube la foto y la guarda en las preferencias. Lanza [AuthFallo] si no se pudo.
  Future<void> cambiarAvatar(Uint8List jpeg) async {
    final url = await _auth.subirAvatar(jpeg);
    await _auth.guardarDatos({
      'prefs': {..._prefs, 'avatar_url': url},
    });
    _prefs['avatar_url'] = url;
    notifyListeners();
  }

  /// Pide cambiar el correo; Supabase manda un enlace para confirmarlo.
  Future<void> cambiarCorreo(String nuevo) => _auth.cambiarCorreo(nuevo);

  Future<void> cerrarSesion() => _auth.cerrarSesion();

  /// Borra la cuenta y todos sus datos. Lanza [AuthFallo] si no se pudo.
  Future<void> eliminarCuenta() => _auth.eliminarCuenta();
}

class CuentaScope extends InheritedNotifier<CuentaStore> {
  const CuentaScope({super.key, required CuentaStore cuenta, required super.child}) : super(notifier: cuenta);

  static CuentaStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<CuentaScope>()!.notifier!;

  static CuentaStore read(BuildContext context) => context.getInheritedWidgetOfExactType<CuentaScope>()!.notifier!;
}
