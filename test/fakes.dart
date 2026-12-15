import 'dart:typed_data';

import 'package:nutricion_app/data/auth_service.dart';
import 'package:nutricion_app/data/catalogo_repository.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/data/habitos.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/features/onboarding/plan.dart';

/// Servidor en memoria; con [falla] simula que no hay conexión.
class RemotoFalso implements DiarioRemoto {
  final registros = <Registro>[];
  Metas? guardadas;
  int guardadosDeMetas = 0;
  bool falla = false;

  final aguaGuardada = <DateTime, int>{};
  int guardadosDeAgua = 0;
  final pesosGuardados = <RegistroPeso>[];

  Future<void> _red() async {
    if (falla) throw Exception('sin conexion');
  }

  @override
  Future<List<Registro>> registrosEntre(DateTime desde, DateTime hasta) async {
    await _red();
    return registros.where((r) => !r.fecha.isBefore(desde) && r.fecha.isBefore(hasta)).toList();
  }

  @override
  Future<void> insertar(Registro r) async {
    await _red();
    registros.add(r);
  }

  @override
  Future<void> borrar(String id) async {
    await _red();
    registros.removeWhere((r) => r.id == id);
  }

  @override
  Future<Metas?> metas() async {
    await _red();
    return guardadas;
  }

  @override
  Future<void> guardarMetas(Metas m) async {
    await _red();
    guardadas = m;
    guardadosDeMetas++;
  }

  @override
  Future<int> agua(DateTime dia) async {
    await _red();
    return aguaGuardada[dia] ?? 0;
  }

  @override
  Future<void> guardarAgua(DateTime dia, int vasos) async {
    await _red();
    aguaGuardada[dia] = vasos;
    guardadosDeAgua++;
  }

  @override
  Future<List<RegistroPeso>> pesos(DateTime desde) async {
    await _red();
    return pesosGuardados.where((p) => !p.fecha.isBefore(desde)).toList();
  }

  @override
  Future<void> guardarPeso(RegistroPeso p) async {
    await _red();
    pesosGuardados
      ..removeWhere((x) => x.fecha == p.fecha)
      ..add(p);
  }
}

Registro registroDePrueba(
  String id, {
  DateTime? fecha,
  double kcal = 280,
  Comida comida = Comida.almuerzo,
  String nombre = 'Moros y Cristianos',
}) => Registro(
  id: id,
  alimentoId: 'PLA01',
  nombre: nombre,
  gramos: 190,
  nutrientes: Nutrientes(kcal: kcal, proteina: 9.6),
  fecha: fecha ?? DateTime.now(),
  comida: comida,
);

class AuthFalso implements AuthService {
  PerfilInicial? perfil;
  String? email;
  String? nombre;
  ResultadoRegistro resultado = ResultadoRegistro.dentro;
  final datos = <String, dynamic>{};
  bool sesionCerrada = false;

  @override
  Future<ResultadoRegistro> crearCuenta({
    required String nombre,
    required String email,
    required String password,
    required PerfilInicial perfil,
  }) async {
    this.nombre = nombre;
    this.email = email;
    this.perfil = perfil;
    return resultado;
  }

  @override
  Future<void> iniciarSesion(String email, String password) async {}

  @override
  Future<void> recuperarContrasena(String email) async {}

  @override
  Future<void> cerrarSesion() async => sesionCerrada = true;

  @override
  Future<void> guardarDatos(Map<String, dynamic> datos) async => this.datos.addAll(datos);

  @override
  Future<String> subirAvatar(Uint8List jpeg) async => 'https://ejemplo.test/avatar.jpg?v=1';

  bool cuentaEliminada = false;

  @override
  Future<void> eliminarCuenta() async => cuentaEliminada = true;

  String? correoNuevo;

  @override
  Future<void> cambiarCorreo(String email) async => correoNuevo = email;
}

/// Hábitos en memoria.
class HabitosFalso implements HabitosRemoto {
  final ayunosGuardados = <Ayuno>[];
  final animosGuardados = <RegistroAnimo>[];
  final retosGuardados = <String, RetoUsuario>{};
  int _n = 0;

  @override
  Future<List<Ayuno>> ayunos(DateTime desde) async => ayunosGuardados.where((a) => !a.inicio.isBefore(desde)).toList();

  @override
  Future<Ayuno> empezarAyuno(DateTime inicio, int objetivoH) async {
    final a = Ayuno(id: 'a${_n++}', inicio: inicio, objetivoH: objetivoH);
    ayunosGuardados.add(a);
    return a;
  }

  @override
  Future<void> terminarAyuno(String id, DateTime fin) async {
    final i = ayunosGuardados.indexWhere((a) => a.id == id);
    final a = ayunosGuardados[i];
    ayunosGuardados[i] = Ayuno(id: a.id, inicio: a.inicio, objetivoH: a.objetivoH, fin: fin);
  }

  @override
  Future<void> guardarAnimo(RegistroAnimo a) async => animosGuardados.add(a);

  @override
  Future<List<RegistroAnimo>> animos(DateTime desde) async => [...animosGuardados];

  @override
  Future<List<RetoUsuario>> retos() async => [...retosGuardados.values];

  @override
  Future<void> guardarReto(RetoUsuario r) async => retosGuardados[r.retoId] = r;

  @override
  Future<void> borrarReto(String retoId) async => retosGuardados.remove(retoId);
}

/// Alimento con los valores de una porción (como en Buscar.dc.html).
Alimento alimentoDePorcion(
  String id,
  String nombre,
  String cat,
  double g,
  double kcal,
  double p,
  double c,
  double f, {
  TipoAlimento tipo = TipoAlimento.ingrediente,
}) {
  final x = 100 / g;
  return Alimento(
    id: id,
    nombre: nombre,
    categoria: cat,
    tipo: tipo,
    porcionTipicaG: g,
    por100g: Nutrientes(kcal: kcal * x, proteina: p * x, carb: c * x, grasa: f * x),
  );
}

/// La base de ejemplo del diseño.
class CatalogoFalso implements Catalogo {
  final lista = <Alimento>[
    alimentoDePorcion('salmon', 'Salmón a la plancha', 'Pescados', 150, 309, 33, 0, 19),
    alimentoDePorcion('brocoli', 'Brócoli al vapor', 'Vegetales', 120, 42, 2.9, 8.6, 0.5),
    alimentoDePorcion('pollo', 'Pechuga de pollo', 'Carnes', 150, 248, 47, 0, 5.4),
    alimentoDePorcion('arroz', 'Arroz blanco cocido', 'Granos', 180, 234, 4.9, 50, 0.5),
    alimentoDePorcion('yogur', 'Yogur griego natural', 'Lacteos', 170, 100, 17, 6.1, 0.7),
    alimentoDePorcion('manzana', 'Manzana', 'Frutas', 182, 95, 0.5, 25, 0.3),
    alimentoDePorcion('platano', 'Plátano', 'Frutas', 118, 105, 1.3, 27, 0.4),
    alimentoDePorcion('almendras', 'Almendras', 'Frutos secos', 19, 110, 4, 4.1, 9.5),
    alimentoDePorcion('moros', 'Moros y cristianos', 'Plato', 250, 350, 9, 60, 7, tipo: TipoAlimento.plato),
  ];
  final creados = <Alimento>[];

  @override
  Future<List<Alimento>> platos() async => lista.where((a) => a.tipo == TipoAlimento.plato).toList();

  @override
  Future<List<Alimento>> ingredientes() async => lista.where((a) => a.tipo == TipoAlimento.ingrediente).toList();

  @override
  Future<List<Alimento>> propios() async => [...creados];

  @override
  Future<Set<String>> platosVegetarianos() async => const {};

  @override
  Future<Alimento> crearPropio({
    required String nombre,
    String? marca,
    required double porcionG,
    required Nutrientes por100g,
  }) async {
    final a = Alimento(
      id: 'propio:${creados.length}',
      nombre: nombre,
      categoria: 'Propio',
      tipo: TipoAlimento.propio,
      fuente: marca,
      porcionTipicaG: porcionG,
      por100g: por100g,
    );
    creados.add(a);
    return a;
  }
}
