import 'package:flutter/widgets.dart';

import 'auth_service.dart';

/// Servicios de la app accesibles desde cualquier pantalla. Se sustituyen
/// por versiones falsas en las vistas previas y los tests.
class Servicios extends InheritedWidget {
  const Servicios({super.key, required this.auth, required super.child});

  final AuthService auth;

  static Servicios of(BuildContext context) => context.getInheritedWidgetOfExactType<Servicios>()!;

  @override
  bool updateShouldNotify(Servicios old) => old.auth != auth;
}
