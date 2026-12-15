import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

/// Persistencia remota del diario de un usuario.
abstract interface class DiarioRemoto {
  Future<List<Registro>> registrosEntre(DateTime desde, DateTime hasta);
  Future<void> insertar(Registro r);
  Future<void> borrar(String id);
  Future<Metas?> metas();
  Future<void> guardarMetas(Metas m);

  /// Vasos de agua de un día (0 si no hay nada guardado).
  Future<int> agua(DateTime dia);
  Future<void> guardarAgua(DateTime dia, int vasos);

  /// Pesos desde [desde], del más antiguo al más reciente.
  Future<List<RegistroPeso>> pesos(DateTime desde);
  Future<void> guardarPeso(RegistroPeso p);
}

String _fecha(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class SupabaseDiarioRemoto implements DiarioRemoto {
  SupabaseDiarioRemoto(this._db, this._userId);

  final SupabaseClient _db;
  final String _userId;

  @override
  Future<List<Registro>> registrosEntre(DateTime desde, DateTime hasta) async {
    final rows = await _db
        .from('registros')
        .select()
        .gte('consumido_en', desde.toUtc().toIso8601String())
        .lt('consumido_en', hasta.toUtc().toIso8601String())
        .order('consumido_en', ascending: true);
    return rows.map(Registro.fromRow).toList();
  }

  @override
  Future<void> insertar(Registro r) => _db.from('registros').insert(r.toRow());

  @override
  Future<void> borrar(String id) => _db.from('registros').delete().eq('id', id);

  @override
  Future<Metas?> metas() async {
    final row = await _db.from('metas').select().maybeSingle();
    if (row != null) return Metas.fromRow(row);
    // Cuenta recién confirmada: el plan del onboarding quedó en la metadata.
    final plan = _db.auth.currentUser?.userMetadata?['metas'];
    if (plan is! Map<String, dynamic>) return null;
    final metas = Metas.fromRow(plan);
    await guardarMetas(metas);
    return metas;
  }

  @override
  Future<void> guardarMetas(Metas m) => _db.from('metas').upsert({...m.toRow(), 'user_id': _userId});

  @override
  Future<int> agua(DateTime dia) async {
    final row = await _db.from('agua_diaria').select('vasos').eq('fecha', _fecha(dia)).maybeSingle();
    return (row?['vasos'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<void> guardarAgua(DateTime dia, int vasos) => _db.from('agua_diaria').upsert({
    'user_id': _userId,
    'fecha': _fecha(dia),
    'vasos': vasos,
    'updated_at': DateTime.now().toUtc().toIso8601String(),
  });

  @override
  Future<List<RegistroPeso>> pesos(DateTime desde) async {
    final rows = await _db
        .from('pesos')
        .select('fecha, kg, nota')
        .gte('fecha', _fecha(desde))
        .order('fecha', ascending: true);
    return rows.map(RegistroPeso.fromRow).toList();
  }

  @override
  Future<void> guardarPeso(RegistroPeso p) =>
      _db.from('pesos').upsert({'user_id': _userId, 'fecha': _fecha(p.fecha), 'kg': p.kg, 'nota': p.nota});
}

DateTime soloDia(DateTime t) => DateTime(t.year, t.month, t.day);

/// Diario, agua, pesos y metas del usuario, guardados en la nube.
///
/// Guarda el último año de registros para poder mostrar cualquier día,
/// la semana, la racha y los promedios sin volver a pedirlos. Los cambios
/// se aplican al instante en pantalla y luego se envían al servidor; si el
/// envío falla se revierten y se publica un aviso en [errores].
class DiarioStore extends ChangeNotifier {
  DiarioStore(this._remoto, {DateTime Function()? reloj}) : _reloj = reloj ?? DateTime.now;

  final DiarioRemoto _remoto;
  final DateTime Function() _reloj;
  final _errores = StreamController<String>.broadcast();

  static const diasDeHistorial = 365;

  List<Registro> _historial = [];
  List<RegistroPeso> _pesos = [];
  Metas _metas = const Metas();
  int _vasos = 0;
  DateTime? _dia;
  bool _cargando = false;
  Object? _errorCarga;
  Timer? _metasPendientes;
  Timer? _aguaPendiente;

  Stream<String> get errores => _errores.stream;
  bool get cargando => _cargando;

  /// Ya se cargó el día al menos una vez.
  bool get listo => _dia != null;
  Object? get errorCarga => _errorCarga;
  Metas get metas => _metas;

  /// Inicio del día actual.
  DateTime get dia => _dia ?? soloDia(_reloj());

  /// Registros del último año, del más antiguo al más reciente.
  List<Registro> get historial => List.unmodifiable(_historial);
  List<Registro> get hoy => registrosDe(dia);

  List<Registro> registrosDe(DateTime d) {
    final inicio = soloDia(d);
    final fin = inicio.add(const Duration(days: 1));
    return _historial.where((r) => !r.fecha.isBefore(inicio) && r.fecha.isBefore(fin)).toList();
  }

  Nutrientes get totalHoy => hoy.fold(Nutrientes.cero, (acc, r) => acc + r.nutrientes);

  /// Vasos de agua de hoy.
  int get vasosHoy => _vasos;

  /// Pesos del último año, del más antiguo al más reciente.
  List<RegistroPeso> get pesos => List.unmodifiable(_pesos);

  Future<void> cargar() async {
    _cargando = true;
    _errorCarga = null;
    notifyListeners();
    final dia = soloDia(_reloj());
    final desde = dia.subtract(const Duration(days: diasDeHistorial));
    try {
      final (registros, metas, vasos, pesos) = await (
        _remoto.registrosEntre(desde, dia.add(const Duration(days: 1))),
        _remoto.metas(),
        _remoto.agua(dia),
        _remoto.pesos(desde),
      ).wait;
      _historial = registros..sort((a, b) => a.fecha.compareTo(b.fecha));
      _metas = metas ?? const Metas();
      _vasos = vasos;
      _pesos = pesos;
      _dia = dia;
    } catch (e) {
      _errorCarga = e is ParallelWaitError ? e.errors : e;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Al volver a la app: si ya es otro día, empieza un diario nuevo.
  Future<void> refrescarSiCambioElDia() async {
    if (_dia != soloDia(_reloj())) await cargar();
  }

  Future<void> agregar(Registro r) async {
    _historial = [..._historial, r]..sort((a, b) => a.fecha.compareTo(b.fecha));
    notifyListeners();
    try {
      await _remoto.insertar(r);
    } catch (_) {
      _historial = _historial.where((x) => x.id != r.id).toList();
      notifyListeners();
      _errores.add('No se pudo guardar ${r.nombre}. Revisa tu conexión.');
    }
  }

  /// Devuelve el registro eliminado para poder deshacer.
  Future<Registro?> eliminar(String id) async {
    final i = _historial.indexWhere((r) => r.id == id);
    if (i < 0) return null;
    final r = _historial[i];
    _historial = [..._historial]..removeAt(i);
    notifyListeners();
    try {
      await _remoto.borrar(id);
      return r;
    } catch (_) {
      _historial = [..._historial]..insert(i, r);
      notifyListeners();
      _errores.add('No se pudo eliminar ${r.nombre}. Revisa tu conexión.');
      return null;
    }
  }

  /// Las metas se ajustan con toques rápidos (+/-): la pantalla se
  /// actualiza en cada toque y el guardado se agrupa en uno solo.
  void actualizarMetas(Metas m) {
    _metas = m;
    notifyListeners();
    _metasPendientes?.cancel();
    _metasPendientes = Timer(const Duration(milliseconds: 700), _guardarMetas);
  }

  Future<void> _guardarMetas() async {
    _metasPendientes = null;
    try {
      await _remoto.guardarMetas(_metas);
    } catch (_) {
      _errores.add('No se pudieron guardar tus metas. Revisa tu conexión.');
    }
  }

  /// Igual que las metas: cada toque se ve al instante y se guarda una vez.
  void cambiarAgua(int vasos) {
    _vasos = vasos.clamp(0, 20);
    notifyListeners();
    _aguaPendiente?.cancel();
    _aguaPendiente = Timer(const Duration(milliseconds: 700), _guardarAgua);
  }

  Future<void> _guardarAgua() async {
    _aguaPendiente = null;
    try {
      await _remoto.guardarAgua(dia, _vasos);
    } catch (_) {
      _errores.add('No se pudo guardar el agua. Revisa tu conexión.');
    }
  }

  /// Guarda el peso de hoy (sustituye al de hoy si ya había uno).
  Future<void> registrarPeso(double kg, {String? nota}) async {
    final anterior = _pesos;
    final nuevo = RegistroPeso(fecha: dia, kg: kg, nota: nota);
    _pesos = [..._pesos.where((p) => soloDia(p.fecha) != dia), nuevo];
    notifyListeners();
    try {
      await _remoto.guardarPeso(nuevo);
    } catch (_) {
      _pesos = anterior;
      notifyListeners();
      _errores.add('No se pudo guardar tu peso. Revisa tu conexión.');
    }
  }

  /// Envía lo que quede pendiente (antes de cerrar sesión).
  Future<void> guardarPendiente() async {
    final metas = _metasPendientes, agua = _aguaPendiente;
    metas?.cancel();
    agua?.cancel();
    await Future.wait([if (metas != null) _guardarMetas(), if (agua != null) _guardarAgua()]);
  }

  @override
  void dispose() {
    _metasPendientes?.cancel();
    _aguaPendiente?.cancel();
    _errores.close();
    super.dispose();
  }
}

class DiarioScope extends InheritedNotifier<DiarioStore> {
  const DiarioScope({super.key, required DiarioStore store, required super.child}) : super(notifier: store);

  static DiarioStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<DiarioScope>()!.notifier!;

  /// Acceso sin suscribirse a cambios (para callbacks).
  static DiarioStore read(BuildContext context) => context.getInheritedWidgetOfExactType<DiarioScope>()!.notifier!;
}
