import 'package:flutter/widgets.dart';

/// Foto de perfil a pantalla completa de su contenedor: una URL (la que sube
/// el usuario) o un asset (las pantallas de muestra).
Widget avatarImagen(String ruta, {Widget? sinImagen}) {
  const alineacion = Alignment(0, -0.4);
  if (ruta.startsWith('http')) {
    return Image.network(
      ruta,
      fit: BoxFit.cover,
      alignment: alineacion,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: 'Foto de perfil',
      errorBuilder: (_, _, _) => sinImagen ?? const SizedBox.shrink(),
    );
  }
  return Image.asset(
    ruta,
    fit: BoxFit.cover,
    alignment: alineacion,
    width: double.infinity,
    height: double.infinity,
    semanticLabel: 'Foto de perfil',
  );
}
