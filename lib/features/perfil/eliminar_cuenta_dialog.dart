import 'package:flutter/material.dart';

import '../../widgets/neu/neu.dart';

/// La palabra que hay que escribir para confirmar el borrado.
const kPalabraEliminar = 'ELIMINAR';

/// Pregunta si de verdad se quiere borrar la cuenta. Como no hay vuelta
/// atrás, pide escribir [kPalabraEliminar]. Devuelve verdadero si se confirma.
Future<bool> confirmarEliminarCuenta(BuildContext context) async {
  final ok = await showDialog<bool>(context: context, builder: (_) => const _DialogoEliminar());
  return ok ?? false;
}

class _DialogoEliminar extends StatefulWidget {
  const _DialogoEliminar();

  @override
  State<_DialogoEliminar> createState() => _DialogoEliminarState();
}

class _DialogoEliminarState extends State<_DialogoEliminar> {
  final _texto = TextEditingController();

  bool get _listo => _texto.text.trim().toUpperCase() == kPalabraEliminar;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return AlertDialog(
      backgroundColor: c.bg,
      title: Text('¿Eliminar tu cuenta?', style: NeuText.outfit(19, color: c.text)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Se borrarán para siempre tu cuenta, tu diario, tus pesos, tus metas, tus alimentos y recetas, tu '
              'historial y tu foto. No se puede deshacer.',
              style: NeuText.sans(14, color: c.textSoft, height: 1.45),
            ),
            const SizedBox(height: 14),
            Text('Escribe $kPalabraEliminar para confirmar:', style: NeuText.sans(13, color: c.textMuted)),
            const SizedBox(height: 8),
            NeuTextField(
              key: const Key('confirmarEliminar'),
              controller: _texto,
              hint: kPalabraEliminar,
              autofocus: true,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Cancelar', style: NeuText.sans(14, weight: FontWeight.w600, color: c.textMuted)),
        ),
        TextButton(
          key: const Key('botonEliminar'),
          onPressed: _listo ? () => Navigator.of(context).pop(true) : null,
          child: Text(
            'Eliminar',
            style: NeuText.sans(14, weight: FontWeight.w700, color: _listo ? c.danger : c.textMuted),
          ),
        ),
      ],
    );
  }
}
