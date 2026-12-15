import 'package:flutter/material.dart';

import 'escaneo.dart';
import 'ficha_alimento.dart';

/// 14 · Detalle de un ingrediente del plato. Devuelve el ingrediente con
/// los gramos cambiados, o con 0 g si se quita.
class IngredienteScreen extends StatelessWidget {
  const IngredienteScreen({super.key, required this.ingrediente, required this.numero, required this.total});

  final IngredienteDetectado ingrediente;
  final int numero;
  final int total;

  @override
  Widget build(BuildContext context) => FichaAlimento(
    titulo: 'Ingrediente',
    subtitulo: 'Tu plato · $numero de $total',
    backLabel: 'Volver al plato',
    ingrediente: ingrediente,
    segundoChip: 'Ingrediente $numero',
    descripcion: 'Detectado en tu plato',
    secundario: 'Quitar',
    principal: 'Guardar cambios',
    onSecundario: (i) => Navigator.of(context).pop(i.conGramos(0)),
    onPrincipal: (i) => Navigator.of(context).pop(i),
  );
}
