import '../../data/diario_store.dart' show soloDia;
import '../../data/habitos.dart';
import '../../data/models.dart';
import '../racha/racha_logica.dart';

/// Un reto disponible. Se cumple marcando cada día.
class Reto {
  const Reto({
    required this.id,
    required this.nombre,
    required this.dias,
    required this.descripcion,
    required this.icono,
  });

  final String id;
  final String nombre;
  final int dias;

  /// Segunda línea en la lista («7 días · sin bebidas azucaradas»).
  final String descripcion;
  final String icono;
}

const retosDisponibles = [
  Reto(
    id: 'verdura',
    nombre: '7 días con 5 raciones de verdura',
    dias: 7,
    descripcion: '7 días · frutas y verduras',
    icono: 'M7 20c-2-3-2-7 1-10s7-3 9-6c1 5 0 9-3 12s-5 4-7 4ZM7 20l5-5',
  ),
  Reto(
    id: 'refrescos',
    nombre: 'Semana sin refrescos',
    dias: 7,
    descripcion: '7 días · sin bebidas azucaradas',
    icono: 'M8 2h8l-1 20H9ZM8 7h8',
  ),
  Reto(
    id: 'agua',
    nombre: '2 L de agua 5 días',
    dias: 5,
    descripcion: '5 días · 8 vasos al día',
    icono: 'M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11Z',
  ),
  Reto(
    id: 'proteina',
    nombre: 'Proteína en cada comida',
    dias: 7,
    descripcion: '7 días · recomendado para ti',
    icono: 'M4 20V10M10 20V4M16 20v-7M22 20H2',
  ),
  Reto(
    id: 'finde',
    nombre: 'Registrar el fin de semana',
    dias: 2,
    descripcion: '2 días · sábado y domingo',
    icono: 'M3 4h18v16H3ZM3 10h18M9 4v16',
  ),
];

Reto? retoPorId(String id) => retosDisponibles.where((r) => r.id == id).firstOrNull;

extension RetoUsuarioX on RetoUsuario {
  DateTime get fin => DateTime(inicio.year, inicio.month, inicio.day + (retoPorId(retoId)?.dias ?? 7) - 1);
  bool completado() => marcas.length >= (retoPorId(retoId)?.dias ?? 7);
  bool enCurso(DateTime hoy) => !completado() && !soloDia(hoy).isAfter(fin);
}

/// Insignias que se ganan con el uso real de la app.
class Insignia {
  const Insignia(this.nombre, this.icono, this.color, this.ganada);

  final String nombre;
  final String icono;

  /// Clave de color: accent, carbs, fat, water, protein.
  final String color;
  final bool ganada;
}

List<Insignia> calcularInsignias({
  required List<Registro> historial,
  required List<RegistroPeso> pesos,
  required List<RetoUsuario> retos,
  required int vasosHoy,
  required DateTime hoy,
}) {
  final dias = {for (final r in historial) soloDia(r.fecha)};
  final racha = RachaFlexible(historial, hoy: hoy).dias;
  final escaneados = historial.where((r) => r.alimentoId == 'escaner').length;
  final propios = historial.where((r) => r.alimentoId.startsWith('propio:')).map((r) => r.alimentoId).toSet().length;
  final madrugadas = {
    for (final r in historial)
      if (r.comida == Comida.desayuno && r.fecha.hour < 8) soloDia(r.fecha),
  }.length;
  final kgPerdidos = pesos.length < 2 ? 0.0 : pesos.first.kg - pesos.last.kg;
  final verde = retos.any((r) => r.retoId == 'verdura' && r.completado());

  const llama = 'M12 2c1 4 5 6 5 11a5 5 0 0 1-10 0c0-2 1-3.5 2-4.5 0 2 1 3 2 3 0-4-1-6 1-9.5Z';
  return [
    Insignia('Primera semana', 'M20 6 9 17l-5-5', 'accent', dias.length >= 7),
    Insignia('Racha de 10 días', llama, 'carbs', racha >= 10),
    Insignia(
      'Escáner experto',
      'M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2',
      'fat',
      escaneados >= 10,
    ),
    Insignia('Hidratado', 'M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11Z', 'water', vasosHoy >= 10),
    Insignia('Racha de 2 semanas', llama, 'carbs', racha >= 14),
    Insignia('Chef casero', 'M6 13h12l-1 7H7ZM4 13h16M9 13V9a3 3 0 0 1 6 0v4', 'accent', propios >= 3),
    Insignia('Verde 7 días', 'M7 20c-2-3-2-7 1-10s7-3 9-6c1 5 0 9-3 12s-5 4-7 4Z', 'accent', verde),
    Insignia(
      'Madrugador',
      'M12 3v2M5 12H3M21 12h-2M6 6l1.5 1.5M18 6l-1.5 1.5M8 12a4 4 0 0 1 8 0',
      'carbs',
      madrugadas >= 7,
    ),
    Insignia('−5 kg', 'M12 5v14M6 13l6 6 6-6', 'protein', kgPerdidos >= 5),
  ];
}
