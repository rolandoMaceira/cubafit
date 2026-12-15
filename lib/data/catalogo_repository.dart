import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

/// Base de alimentos: platos, ingredientes y los que crea el usuario.
abstract interface class Catalogo {
  Future<List<Alimento>> platos();
  Future<List<Alimento>> ingredientes();
  Future<List<Alimento>> propios();

  /// Ids de los platos sin carne, pescado ni embutidos.
  Future<Set<String>> platosVegetarianos();

  /// Guarda un alimento del usuario. Los valores de [por100g] van por 100 g.
  Future<Alimento> crearPropio({
    required String nombre,
    String? marca,
    required double porcionG,
    required Nutrientes por100g,
  });
}

/// Lectura del catálogo nutricional en Supabase. Platos e ingredientes
/// cambian poco, así que se cachean en memoria durante la sesión.
class CatalogoRepository implements Catalogo {
  CatalogoRepository(this._db);

  final SupabaseClient _db;
  Future<List<Alimento>>? _platos;
  Future<List<Alimento>>? _ingredientes;
  Future<List<Alimento>>? _propios;

  @override
  Future<List<Alimento>> platos() => _platos ??=
      _cargar(
        () => _db.from('platos_resumen').select().order('nombre', ascending: true),
        Alimento.fromPlato,
      ).catchError((Object e) {
        _platos = null;
        throw e;
      });

  @override
  Future<List<Alimento>> ingredientes() => _ingredientes ??=
      _cargar(
        () => _db.from('ingredientes').select().order('nombre', ascending: true),
        Alimento.fromIngrediente,
      ).catchError((Object e) {
        _ingredientes = null;
        throw e;
      });

  @override
  Future<List<Alimento>> propios() => _propios ??=
      _cargar(
        () => _db.from('alimentos_propios').select().order('created_at', ascending: false),
        Alimento.fromPropio,
      ).catchError((Object e) {
        _propios = null;
        throw e;
      });

  Future<Set<String>>? _vegetarianos;

  @override
  Future<Set<String>> platosVegetarianos() => _vegetarianos ??=
      () async {
        const carnicos = {'Carnes', 'Pescados', 'Embutidos'};
        final rows = await _db.from('plato_ingredientes').select('plato_id, ingredientes(categoria)');
        final todos = <String>{}, conCarne = <String>{};
        for (final r in rows) {
          final id = r['plato_id'] as String;
          todos.add(id);
          final cat = (r['ingredientes'] as Map?)?['categoria'];
          if (carnicos.contains(cat)) conCarne.add(id);
        }
        return todos.difference(conCarne);
      }().catchError((Object e) {
        _vegetarianos = null;
        throw e;
      });

  @override
  Future<Alimento> crearPropio({
    required String nombre,
    String? marca,
    required double porcionG,
    required Nutrientes por100g,
  }) async {
    final row = await _db
        .from('alimentos_propios')
        .insert({
          'nombre': nombre,
          'marca': marca,
          'porcion_g': porcionG,
          'kcal_100g': por100g.kcal,
          'proteina_100g': por100g.proteina,
          'carb_100g': por100g.carb,
          'grasa_100g': por100g.grasa,
        })
        .select()
        .single();
    // La próxima búsqueda vuelve a pedir la lista con el nuevo alimento.
    _propios = null;
    return Alimento.fromPropio(row);
  }

  Future<List<Alimento>> _cargar(
    Future<List<Map<String, dynamic>>> Function() query,
    Alimento Function(Map<String, dynamic>) map,
  ) async => (await query()).map(map).toList();
}

class CatalogoScope extends InheritedWidget {
  const CatalogoScope({super.key, required this.repo, required super.child});

  final Catalogo repo;

  static Catalogo of(BuildContext context) => context.getInheritedWidgetOfExactType<CatalogoScope>()!.repo;

  @override
  bool updateShouldNotify(CatalogoScope old) => old.repo != repo;
}
