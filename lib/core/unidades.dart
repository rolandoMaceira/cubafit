import 'package:flutter/widgets.dart';

import 'fechas.dart';

/// Cómo se muestran las cantidades. Los datos se guardan siempre en
/// gramos, kcal, kg, cm y ml; esto solo cambia la presentación.
@immutable
class Unidades {
  const Unidades({
    this.onzas = false,
    this.kilojulios = false,
    this.libras = false,
    this.pies = false,
    this.onzasLiquidas = false,
  });

  static const metrico = Unidades();

  final bool onzas;
  final bool kilojulios;
  final bool libras;
  final bool pies;
  final bool onzasLiquidas;

  static String _d1(double v) => v.toStringAsFixed(1);

  // Comida.
  String get unidadComida => onzas ? 'oz' : 'g';
  String valorComida(double g) => onzas ? _d1(g / 28.3495) : miles(g);
  String comida(double g) => '${valorComida(g)} $unidadComida';

  // Energía.
  String get unidadEnergia => kilojulios ? 'kJ' : 'kcal';
  String valorEnergia(double kcal) => miles(kilojulios ? kcal * 4.184 : kcal);
  String energia(double kcal) => '${valorEnergia(kcal)} $unidadEnergia';

  // Peso corporal.
  String get unidadPeso => libras ? 'lb' : 'kg';
  String valorPeso(double kg) => _d1(libras ? kg * 2.20462 : kg);
  String peso(double kg) => '${valorPeso(kg)} $unidadPeso';

  /// Paso del selector de peso (0.1 kg o 0.2 lb, redondeado a 0.1 kg).
  double get pasoPesoKg => 0.1;

  // Altura.
  String altura(int cm) {
    if (!pies) return '$cm cm';
    final pulgadas = (cm / 2.54).round();
    return '${pulgadas ~/ 12} ft ${pulgadas % 12} in';
  }

  (String valor, String unidad) alturaPartes(int cm) {
    if (!pies) return ('$cm', 'cm');
    final pulgadas = (cm / 2.54).round();
    return ('${pulgadas ~/ 12}′${pulgadas % 12}″', 'ft');
  }

  // Líquidos.
  String liquido(double ml) => onzasLiquidas ? '${_d1(ml / 29.5735)} fl oz' : '${miles(ml)} ml';

  /// Agua en litros («1.25») o en fl oz.
  (String valor, String unidad) agua(double litros) {
    if (onzasLiquidas) return ((litros * 1000 / 29.5735).round().toString(), 'fl oz');
    final s = litros.toStringAsFixed(2);
    return (s.endsWith('0') ? s.substring(0, s.length - 1) : s, 'L');
  }

  Unidades copyWith({bool? onzas, bool? kilojulios, bool? libras, bool? pies, bool? onzasLiquidas}) => Unidades(
    onzas: onzas ?? this.onzas,
    kilojulios: kilojulios ?? this.kilojulios,
    libras: libras ?? this.libras,
    pies: pies ?? this.pies,
    onzasLiquidas: onzasLiquidas ?? this.onzasLiquidas,
  );

  bool get esMetrico => !onzas && !kilojulios && !libras && !pies && !onzasLiquidas;

  /// «Gramos · kg» para el perfil.
  String get resumen => '${onzas ? 'Onzas' : 'Gramos'} · ${libras ? 'lb' : 'kg'}';

  Map<String, dynamic> toJson() => {
    'onzas': onzas,
    'kj': kilojulios,
    'libras': libras,
    'pies': pies,
    'fl_oz': onzasLiquidas,
  };

  factory Unidades.fromJson(Object? j) {
    if (j is! Map) return metrico;
    return Unidades(
      onzas: j['onzas'] == true,
      kilojulios: j['kj'] == true,
      libras: j['libras'] == true,
      pies: j['pies'] == true,
      onzasLiquidas: j['fl_oz'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Unidades &&
      other.onzas == onzas &&
      other.kilojulios == kilojulios &&
      other.libras == libras &&
      other.pies == pies &&
      other.onzasLiquidas == onzasLiquidas;

  @override
  int get hashCode => Object.hash(onzas, kilojulios, libras, pies, onzasLiquidas);
}

class UnidadesScope extends InheritedWidget {
  const UnidadesScope({super.key, required this.unidades, required super.child});

  final Unidades unidades;

  @override
  bool updateShouldNotify(UnidadesScope old) => old.unidades != unidades;
}

extension UnidadesX on BuildContext {
  /// Unidades del usuario (métricas si no hay ninguna configurada).
  Unidades get unidades => dependOnInheritedWidgetOfExactType<UnidadesScope>()?.unidades ?? Unidades.metrico;
}
