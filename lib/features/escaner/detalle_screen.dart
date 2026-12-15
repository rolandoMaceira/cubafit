import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/models.dart';
import 'anadir_al_diario.dart';
import 'escaneo.dart';
import 'ficha_alimento.dart';

/// 15 · Resultado de un solo alimento (foto con uno solo o código de barras).
class DetalleScreen extends StatelessWidget {
  const DetalleScreen({super.key, required this.resultado, this.comida});

  final ResultadoEscaneo resultado;
  final Comida? comida;

  @override
  Widget build(BuildContext context) {
    final r = resultado;
    final comida = this.comida ?? Comida.segunHora(DateTime.now());
    return FichaAlimento(
      compacta: true,
      titulo: 'Resultado',
      backLabel: 'Volver al escáner',
      ingrediente: r.ingredientes.first,
      segundoChip: r.tipo == TipoEscaneo.codigo ? 'Código de barras' : '${((r.confianza ?? 1) * 100).round()}% match',
      descripcion: r.descripcion ?? context.unidades.comida(r.ingredientes.first.gramos),
      calidad: r.calidad,
      secundario: 'Corregir',
      principal: anadirA(comida),
      onSecundario: (_) => Navigator.of(context).maybePop(),
      onPrincipal: (i) => anadirAlDiario(context, [i]),
    );
  }
}
