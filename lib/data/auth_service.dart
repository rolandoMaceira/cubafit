import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/onboarding/plan.dart';

/// Error de autenticación con un mensaje listo para mostrar.
class AuthFallo implements Exception {
  const AuthFallo(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

enum ResultadoRegistro {
  /// Ya hay sesión: se entra directo a la app.
  dentro,

  /// El proyecto pide confirmar el correo antes de entrar.
  confirmarCorreo,
}

abstract interface class AuthService {
  Future<void> iniciarSesion(String email, String password);

  /// Crea la cuenta guardando el nombre, el perfil y el plan del onboarding.
  Future<ResultadoRegistro> crearCuenta({
    required String nombre,
    required String email,
    required String password,
    required PerfilInicial perfil,
  });

  Future<void> recuperarContrasena(String email);

  Future<void> cerrarSesion();

  /// Mezcla [datos] en la metadata del usuario (nombre, perfil, preferencias).
  Future<void> guardarDatos(Map<String, dynamic> datos);

  /// Pide cambiar el correo (el usuario lo confirma desde su bandeja).
  Future<void> cambiarCorreo(String email);

  /// Sube la foto de perfil (JPEG) y devuelve su URL pública.
  Future<String> subirAvatar(Uint8List jpeg);

  /// Borra para siempre la cuenta y todos sus datos, y cierra la sesión.
  Future<void> eliminarCuenta();
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  Future<void> iniciarSesion(String email, String password) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<ResultadoRegistro> crearCuenta({
    required String nombre,
    required String email,
    required String password,
    required PerfilInicial perfil,
  }) => _guard(() async {
    final metas = perfil.plan.metas;
    // El perfil y el plan viajan en la metadata del usuario: así se guardan
    // aunque haya que confirmar el correo antes de tener sesión.
    final res = await _auth.signUp(
      email: email,
      password: password,
      data: {'nombre': nombre, 'perfil': perfil.toJson(), 'metas': metas.toRow()},
    );
    if (res.session == null) return ResultadoRegistro.confirmarCorreo;
    await _client.from('metas').upsert({...metas.toRow(), 'user_id': res.user!.id});
    return ResultadoRegistro.dentro;
  });

  @override
  Future<void> recuperarContrasena(String email) => _guard(() => _auth.resetPasswordForEmail(email));

  @override
  Future<void> cerrarSesion() => _guard(() => _auth.signOut());

  @override
  Future<void> cambiarCorreo(String email) => _guard(() => _auth.updateUser(UserAttributes(email: email)));

  @override
  Future<void> guardarDatos(Map<String, dynamic> datos) => _guard(() => _auth.updateUser(UserAttributes(data: datos)));

  @override
  Future<String> subirAvatar(Uint8List jpeg) async {
    final uid = _auth.currentUser?.id;
    if (uid == null) throw const AuthFallo('Tu sesión caducó. Vuelve a iniciar sesión.');
    final ruta = '$uid/avatar.jpg';
    try {
      final bucket = _client.storage.from('avatares');
      await bucket.uploadBinary(ruta, jpeg, fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true));
      // La ruta es siempre la misma: la marca de tiempo evita ver la foto vieja en caché.
      return '${bucket.getPublicUrl(ruta)}?v=${DateTime.now().millisecondsSinceEpoch}';
    } catch (_) {
      throw const AuthFallo('No se pudo subir la foto. Revisa tu conexión.');
    }
  }

  @override
  Future<void> eliminarCuenta() async {
    try {
      await _client.functions.invoke('eliminar-cuenta', body: {'confirmar': true});
    } on FunctionException catch (e) {
      final d = e.details;
      throw AuthFallo(d is Map && d['error'] is String ? d['error'] as String : 'No pudimos eliminar la cuenta. Inténtalo de nuevo.');
    } catch (_) {
      throw const AuthFallo('Sin conexión. Revisa tu internet e inténtalo de nuevo.');
    }
    // El usuario ya no existe en el servidor: solo queda limpiar la sesión de este teléfono.
    try {
      await _auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      // Da igual si falla: la cuenta ya está borrada.
    }
  }

  static Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on AuthException catch (e) {
      throw AuthFallo(_mensaje(e));
    } on PostgrestException {
      throw const AuthFallo('Tu cuenta se creó, pero no pudimos guardar tus metas. Revísalas en tu perfil.');
    } catch (_) {
      throw const AuthFallo('Sin conexión. Revisa tu internet e inténtalo de nuevo.');
    }
  }

  static String _mensaje(AuthException e) => switch (e.code) {
    'invalid_credentials' => 'Correo o contraseña incorrectos.',
    'email_not_confirmed' => 'Aún no confirmas tu correo. Revisa tu bandeja de entrada.',
    'user_already_exists' || 'email_exists' => 'Ya existe una cuenta con ese correo. Inicia sesión con ella.',
    'weak_password' => 'Esa contraseña es muy débil. Prueba con una más larga.',
    'over_email_send_rate_limit' || 'over_request_rate_limit' => 'Demasiados intentos. Espera un momento.',
    'email_address_invalid' => 'Ese correo no es válido.',
    _ =>
      e is AuthRetryableFetchException
          ? 'Sin conexión. Revisa tu internet e inténtalo de nuevo.'
          : 'No se pudo completar. ${e.message}',
  };
}

bool correoValido(String email) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
