import 'package:flutter/material.dart';

import '../../core/neu_theme.dart';
import 'neu_controls.dart';

/// Pide una cantidad en gramos; nulo si se cancela o no es un número válido.
Future<double?> pedirGramos(
  BuildContext context, {
  required String titulo,
  required double inicial,
  double maximo = 9999,
}) {
  final ctl = TextEditingController(text: inicial.round().toString());
  double? leer(String t) {
    final v = double.tryParse(t.trim().replaceAll(',', '.'));
    return v == null || v <= 0 ? null : v.clamp(1, maximo).toDouble();
  }

  return showDialog<double>(
    context: context,
    builder: (ctx) {
      final c = ctx.neu;
      return AlertDialog(
        backgroundColor: c.bg,
        title: Text(titulo, style: NeuText.outfit(18, color: c.text)),
        content: NeuTextField(
          controller: ctl,
          hint: 'Gramos',
          keyboardType: TextInputType.number,
          autofocus: true,
          onSubmitted: (t) => Navigator.of(ctx).pop(leer(t)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancelar', style: NeuText.sans(14, weight: FontWeight.w600, color: c.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(leer(ctl.text)),
            child: Text('Aceptar', style: NeuText.sans(14, weight: FontWeight.w600, color: c.accent)),
          ),
        ],
      );
    },
  );
}
