import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'diario_store.dart' show soloDia;
import 'models.dart';

/// Una sesión de ayuno. [fin] es nulo mientras dura.
class Ayuno {
  const Ayuno({required this.id, required this.inicio, required this.objetivoH, this.fin});

  final String id;
  final DateTime inicio;
  final DateTime? fin;
  final int objetivoH;

  bool get activo => fin == null;
  Duration duracion(DateTime ahora) => (fin ?? ahora).difference(inicio);

  factory Ayuno.fromRow(Map<String, dynamic> r) => Ayuno(
    id: r['id'] as String,
    inicio: DateTime.parse(r['inicio'] as String).toLocal(),
    fin: r['fin'] == null ? null : DateTime.parse(r['fin'] as String).toLocal(),
    objetivoH: (r['objetivo_h'] as num).toInt(),
  );
}

/// «¿Cómo te sientes?» después de comer.
class RegistroAnimo {
  const RegistroAnimo({
    required this.fecha,
    required this.hambre,
    required this.saciedad,
    this.comida,
    this.estados = const [],
    this.motivos = const [],
    this.nota,
  });

  final DateTime fecha;
  final Comida? comida;

  /// 1 (nada) a 5 (mucha).
  final int hambre;

  /// 1 (con hambre) a 5 (demasiado lleno).
  final int saciedad;
  final List<String> estados;
  final List<String> motivos;
  final String? nota;

  Map<String, dynamic> toRow() => {
    'creado_en': fecha.toUtc().toIso8601String(),
    'comida': comida?.name,
    'hambre': hambre,
    'saciedad': saciedad,
    'estados': estados,
    'motivos': motivos,
    'nota': nota,
  };

  factory RegistroAnimo.fromRow(Map<String, dynamic> r) => RegistroAnimo(
    fecha: DateTime.parse(r['creado_en'] as String).toLocal(),
    comida: r['comida'] == null ? null : Comida.values.byName(r['comida'] as String),
    hambre: (r['hambre'] as num).toInt(),
    saciedad: (r['saciedad'] as num).toInt(),
    estados: [...?(r['estados'] as List?)?.cast<String>()],
    motivos: [...?(r['motivos'] as List?)?.cast<String>()],
    nota: r['nota'] as String?,
  );
}

/// Un reto al que el usuario se unió, con los días marcados.
class RetoUsuario {
  const RetoUsuario({required this.retoId, required this.inicio, this.marcas = const {}});

  final String retoId;
  final DateTime inicio;
  final Set<DateTime> marcas;

  RetoUsuario conMarca(DateTime dia, bool hecho) => RetoUsuario(
    retoId: retoId,
    inicio: inicio,
    marcas: hecho ? {...marcas, soloDia(dia)} : ({...marcas}..remove(soloDia(dia))),
  );
}

String _fecha(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

abstract interface class HabitosRemoto {
  Future<List<Ayuno>> ayunos(DateTime desde);
  Future<Ayuno> empezarAyuno(DateTime inicio, int objetivoH);
  Future<void> terminarAyuno(String id, DateTime fin);
  Future<void> guardarAnimo(RegistroAnimo a);
  Future<List<RegistroAnimo>> animos(DateTime desde);
  Future<List<RetoUsuario>> retos();
  Future<void> guardarReto(RetoUsuario r);
  Future<void> borrarReto(String retoId);
}

class SupabaseHabitosRemoto implements HabitosRemoto {
  SupabaseHabitosRemoto(this._db);

  final SupabaseClient _db;

  @override
  Future<List<Ayuno>> ayunos(DateTime desde) async {
    final rows = await _db
        .from('ayunos')
        .select()
        .gte('inicio', desde.toUtc().toIso8601String())
        .order('inicio', ascending: true);
    return rows.map(Ayuno.fromRow).toList();
  }

  @override
  Future<Ayuno> empezarAyuno(DateTime inicio, int objetivoH) async {
    final row = await _db
        .from('ayunos')
        .insert({'inicio': inicio.toUtc().toIso8601String(), 'objetivo_h': objetivoH})
        .select()
        .single();
    return Ayuno.fromRow(row);
  }

  @override
  Future<void> terminarAyuno(String id, DateTime fin) =>
      _db.from('ayunos').update({'fin': fin.toUtc().toIso8601String()}).eq('id', id);

  @override
  Future<void> guardarAnimo(RegistroAnimo a) => _db.from('animo').insert(a.toRow());

  @override
  Future<List<RegistroAnimo>> animos(DateTime desde) async {
    final rows = await _db
        .from('animo')
        .select()
        .gte('creado_en', desde.toUtc().toIso8601String())
        .order('creado_en', ascending: true);
    return rows.map(RegistroAnimo.fromRow).toList();
  }

  @override
  Future<List<RetoUsuario>> retos() async {
    final rows = await _db.from('retos_usuario').select();
    return [
      for (final r in rows)
        RetoUsuario(
          retoId: r['reto_id'] as String,
          inicio: DateTime.parse(r['inicio'] as String),
          marcas: {for (final m in (r['marcas'] as List? ?? const [])) DateTime.parse(m as String)},
        ),
    ];
  }

  @override
  Future<void> guardarReto(RetoUsuario r) => _db.from('retos_usuario').upsert({
    'reto_id': r.retoId,
    'inicio': _fecha(r.inicio),
    'marcas': [for (final m in r.marcas) _fecha(m)],
  });

  @override
  Future<void> borrarReto(String retoId) => _db.from('retos_usuario').delete().eq('reto_id', retoId);
}

/// Ayunos, ánimo y retos. Como el diario, aplica los cambios al instante y
/// los revierte si el servidor falla.
class HabitosStore extends ChangeNotifier {
  HabitosStore(this._remoto, {DateTime Function()? reloj}) : _reloj = reloj ?? DateTime.now;

  final HabitosRemoto _remoto;
  final DateTime Function() _reloj;
  final _errores = StreamController<String>.broadcast();

  List<Ayuno> _ayunos = [];
  List<RegistroAnimo> _animos = [];
  List<RetoUsuario> _retos = [];
  bool _listo = false;

  Stream<String> get errores => _errores.stream;
  bool get listo => _listo;
  List<Ayuno> get ayunos => List.unmodifiable(_ayunos);
  List<RegistroAnimo> get animos => List.unmodifiable(_animos);
  List<RetoUsuario> get retos => List.unmodifiable(_retos);
  Ayuno? get ayunoActivo => _ayunos.where((a) => a.activo).lastOrNull;

  /// Último ayuno terminado (marca el inicio de la ventana de comida).
  Ayuno? get ultimoTerminado => _ayunos.where((a) => !a.activo).lastOrNull;

  Future<void> cargar() async {
    final desde = soloDia(_reloj()).subtract(const Duration(days: 60));
    try {
      final (a, m, r) = await (_remoto.ayunos(desde), _remoto.animos(desde), _remoto.retos()).wait;
      _ayunos = a;
      _animos = m;
      _retos = r;
      _listo = true;
    } catch (_) {
      // Sin hábitos cargados la app sigue funcionando; se reintenta al volver.
    }
    notifyListeners();
  }

  Future<void> empezarAyuno(int objetivoH) async {
    final ahora = _reloj();
    try {
      final a = await _remoto.empezarAyuno(ahora, objetivoH);
      _ayunos = [..._ayunos, a];
      notifyListeners();
    } catch (_) {
      _errores.add('No se pudo empezar el ayuno. Revisa tu conexión.');
    }
  }

  Future<void> terminarAyuno() async {
    final activo = ayunoActivo;
    if (activo == null) return;
    final fin = _reloj();
    final antes = _ayunos;
    _ayunos = [
      for (final a in _ayunos)
        a.id == activo.id ? Ayuno(id: a.id, inicio: a.inicio, objetivoH: a.objetivoH, fin: fin) : a,
    ];
    notifyListeners();
    try {
      await _remoto.terminarAyuno(activo.id, fin);
    } catch (_) {
      _ayunos = antes;
      notifyListeners();
      _errores.add('No se pudo terminar el ayuno. Revisa tu conexión.');
    }
  }

  Future<bool> guardarAnimo(RegistroAnimo a) async {
    _animos = [..._animos, a];
    notifyListeners();
    try {
      await _remoto.guardarAnimo(a);
      return true;
    } catch (_) {
      _animos = _animos.where((x) => !identical(x, a)).toList();
      notifyListeners();
      _errores.add('No se pudo guardar cómo te sientes. Revisa tu conexión.');
      return false;
    }
  }

  RetoUsuario? reto(String id) => _retos.where((r) => r.retoId == id).firstOrNull;

  Future<void> unirse(String retoId) =>
      _cambiarReto(RetoUsuario(retoId: retoId, inicio: soloDia(_reloj())), guardar: true);

  Future<void> salir(String retoId) async {
    final antes = _retos;
    _retos = _retos.where((r) => r.retoId != retoId).toList();
    notifyListeners();
    try {
      await _remoto.borrarReto(retoId);
    } catch (_) {
      _retos = antes;
      notifyListeners();
      _errores.add('No se pudo salir del reto. Revisa tu conexión.');
    }
  }

  Future<void> marcarHoy(String retoId, bool hecho) async {
    final r = reto(retoId);
    if (r == null) return;
    await _cambiarReto(r.conMarca(_reloj(), hecho), guardar: true);
  }

  Future<void> _cambiarReto(RetoUsuario nuevo, {required bool guardar}) async {
    final antes = _retos;
    _retos = [..._retos.where((r) => r.retoId != nuevo.retoId), nuevo];
    notifyListeners();
    try {
      await _remoto.guardarReto(nuevo);
    } catch (_) {
      _retos = antes;
      notifyListeners();
      _errores.add('No se pudo guardar el reto. Revisa tu conexión.');
    }
  }

  @override
  void dispose() {
    _errores.close();
    super.dispose();
  }
}

class HabitosScope extends InheritedNotifier<HabitosStore> {
  const HabitosScope({super.key, required HabitosStore store, required super.child}) : super(notifier: store);

  static HabitosStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<HabitosScope>()!.notifier!;

  static HabitosStore? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HabitosScope>()?.notifier;

  static HabitosStore read(BuildContext context) => context.getInheritedWidgetOfExactType<HabitosScope>()!.notifier!;
}
