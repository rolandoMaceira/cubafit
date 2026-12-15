import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import 'dictado.dart';
import 'servicios_escaner.dart';

/// Servicios del escáner. En la app usan la cámara y Supabase; en las
/// vistas previas y los tests, versiones de mentira.
class EscanerScope extends InheritedWidget {
  const EscanerScope({
    super.key,
    required this.reconocimiento,
    required this.escaneos,
    required this.crearCamara,
    required this.elegirDeGaleria,
    this.crearDictado = sinDictado,
    required super.child,
  });

  final ReconocimientoService reconocimiento;
  final EscaneosRepo escaneos;
  final CamaraControl Function() crearCamara;

  /// Devuelve la foto elegida o nulo si el usuario cancela.
  final Future<Uint8List?> Function() elegirDeGaleria;

  /// El dictado por voz; por defecto no hay y la pantalla ofrece escribir.
  final Dictado Function() crearDictado;

  static EscanerScope of(BuildContext context) => context.getInheritedWidgetOfExactType<EscanerScope>()!;

  @override
  bool updateShouldNotify(EscanerScope old) => false;
}

Future<Uint8List?> elegirFotoDeGaleria() async {
  final foto = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
  return foto?.readAsBytes();
}
