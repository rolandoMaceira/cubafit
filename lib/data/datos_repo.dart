import 'package:supabase_flutter/supabase_flutter.dart';

/// Datos voluminosos de la cuenta (rutina de la IA, plan de comidas, charla
/// con el coach). No van en la metadata del usuario porque esa viaja dentro
/// del token de sesión.
abstract interface class DatosRepo {
  Future<Map<String, Object?>> leerTodo();
  Future<void> guardar(String clave, Object valor);
  Future<void> borrar(String clave);
}

class SupabaseDatosRepo implements DatosRepo {
  SupabaseDatosRepo(this._db);

  final SupabaseClient _db;

  @override
  Future<Map<String, Object?>> leerTodo() async {
    final filas = await _db.from('datos_usuario').select('clave, valor');
    return {for (final f in filas) f['clave'] as String: f['valor']};
  }

  @override
  Future<void> guardar(String clave, Object valor) async {
    await _db.from('datos_usuario').upsert({
      'clave': clave,
      'valor': valor,
      'actualizado_en': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id,clave');
  }

  @override
  Future<void> borrar(String clave) async {
    await _db.from('datos_usuario').delete().eq('clave', clave);
  }
}

/// En memoria (tests y vistas previas).
class DatosEnMemoria implements DatosRepo {
  DatosEnMemoria([Map<String, Object?>? iniciales]) : datos = {...?iniciales};

  final Map<String, Object?> datos;

  @override
  Future<Map<String, Object?>> leerTodo() async => {...datos};

  @override
  Future<void> guardar(String clave, Object valor) async => datos[clave] = valor;

  @override
  Future<void> borrar(String clave) async => datos.remove(clave);
}
