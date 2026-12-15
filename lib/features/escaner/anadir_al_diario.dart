import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../data/diario_store.dart';
import '../../data/models.dart';
import '../onboarding/onboarding_widgets.dart';
import 'escaneo.dart';

/// «Añadir a la cena», «Añadir al desayuno»…
String anadirA(Comida c) => switch (c) {
  Comida.desayuno => 'Añadir al desayuno',
  Comida.almuerzo => 'Añadir al almuerzo',
  Comida.merienda => 'Añadir a los snacks',
  Comida.cena => 'Añadir a la cena',
};

String _destino(Comida c) => switch (c) {
  Comida.desayuno => 'al desayuno',
  Comida.almuerzo => 'al almuerzo',
  Comida.merienda => 'a los snacks',
  Comida.cena => 'a la cena',
};

/// Guarda cada ingrediente como un registro del diario, vuelve a la pantalla
/// principal y avisa.
Future<void> anadirAlDiario(
  BuildContext context,
  List<IngredienteDetectado> ingredientes, {
  String? nombre,
  Comida? comida,
  String alimentoId = 'escaner',
  List<String>? ids,
}) async {
  final store = DiarioScope.read(context);
  final ahora = DateTime.now();
  comida ??= Comida.segunHora(ahora);
  final navegador = Navigator.of(context);
  final mensajero = ScaffoldMessenger.of(context);
  for (final (k, i) in ingredientes.indexed) {
    if (i.gramos <= 0) continue;
    // No se espera al servidor: el diario se actualiza al instante y, si
    // falla, el propio store lo revierte y avisa.
    store.agregar(
      Registro(
        id: const Uuid().v4(),
        alimentoId: ids?[k] ?? alimentoId,
        nombre: i.nombre,
        gramos: i.gramos,
        nutrientes: i.nutrientes,
        fecha: ahora,
        comida: comida,
      ),
    );
  }
  navegador.popUntil((r) => r.isFirst);
  final que = nombre ?? (ingredientes.length == 1 ? ingredientes.first.nombre : 'Tu plato');
  mensajero
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$que se añadió ${_destino(comida)}.')));
}

void pronto(BuildContext context, String que) => avisar(context, '$que llega pronto.');
