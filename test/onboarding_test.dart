import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/data/auth_service.dart';
import 'package:nutricion_app/data/servicios.dart';
import 'package:nutricion_app/features/onboarding/bienvenida_screen.dart';
import 'package:nutricion_app/features/onboarding/onboarding_widgets.dart' show NeuBackButton, NeuCheckbox;
import 'package:nutricion_app/features/onboarding/crear_cuenta_screen.dart';
import 'package:nutricion_app/features/onboarding/plan.dart';

import 'fakes.dart';

Widget _app(AuthService auth) => Servicios(
  auth: auth,
  child: MaterialApp(theme: NeuTheme.light, home: const BienvenidaScreen()),
);

void main() {
  group('Plan (Mifflin-St Jeor)', () {
    test('reproduce los números del diseño', () {
      final plan = PerfilInicial().plan;
      expect(plan.reposo.round(), 1733);
      expect(plan.gasto.round(), 2383);
      expect(plan.ajuste, -400);
      expect(plan.metas.kcal, 2000);
      expect(plan.metas.proteina, 140);
      expect(plan.metas.grasa, 65);
      expect(plan.metas.carb, 215);
      expect(plan.pesoMeta, 74.0);
      expect(epocaDelMes(plan.llegada(DateTime(2026, 9, 25))), 'finales de diciembre');
    });

    test('mujer, mantener y ganar', () {
      final mujer = PerfilInicial(sexo: Sexo.mujer, objetivo: Objetivo.mantener).plan;
      expect(mujer.reposo.round(), 1733 - 166);
      expect(mujer.ajuste, 0);
      expect(mujer.pesoMeta, 78.4);
      expect(mujer.semanas, 0);

      final ganar = PerfilInicial(objetivo: Objetivo.ganar).plan;
      expect(ganar.ajuste, 300);
      expect(ganar.metas.kcal, 2700);
      expect(ganar.pesoMeta, greaterThan(78.4));
    });

    test('seguridad de la contraseña', () {
      expect(seguridadContrasena(''), 0);
      expect(seguridadContrasena('abcdefgh'), 1);
      expect(seguridadContrasena('Abcdefgh1'), 3);
      expect(seguridadContrasena('Abcdefgh1!'), 4);
    });
  });

  testWidgets('en un teléfono pequeño las pantallas hacen scroll sin desbordarse', (tester) async {
    tester.view.physicalSize = const Size(640, 1120);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(AuthFalso()));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Ya tengo una cuenta'));
    await tester.tap(find.text('Ya tengo una cuenta'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('flujo completo: de Bienvenida a crear la cuenta', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final auth = AuthFalso();
    await tester.pumpWidget(_app(auth));
    expect(tester.takeException(), isNull, reason: 'paso 0');

    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    expect(find.text('Cuéntanos de ti'), findsOneWidget);

    await tester.tap(find.text('Mujer'));
    await tester.tap(find.bySemanticsLabel('Sumar un año'));
    await tester.pumpAndSettle();
    expect(find.textContaining('31'), findsOneWidget);

    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mantener mi peso'));
    await tester.pumpAndSettle();
    expect(find.text('Ritmo'), findsNothing, reason: 'el ritmo solo aplica al perder grasa');

    await tester.tap(find.text('Calcular mi plan'));
    await tester.pumpAndSettle();
    expect(find.text('Tu plan está listo'), findsOneWidget);
    expect(find.text('Mantener mi peso · actividad ligera'), findsOneWidget);

    await tester.tap(find.text('Guardar mi plan'));
    await tester.pumpAndSettle();

    // Los enlaces del texto de aceptación abren los textos legales.
    await tester.ensureVisible(find.textContaining('Acepto los'));
    await tester.tapOnText(find.textRange.ofSubstring('términos'));
    await tester.pumpAndSettle();
    expect(find.text('Términos de uso'), findsOneWidget);
    expect(find.text('2. No es consejo médico'), findsOneWidget);
    await tester.tap(find.byType(NeuBackButton));
    await tester.pumpAndSettle();

    // Sin aceptar los términos no se envía nada.
    await tester.enterText(find.byType(TextField).at(0), 'Rolando');
    await tester.enterText(find.byType(TextField).at(1), 'rolando@correo.com');
    await tester.enterText(find.byType(TextField).at(2), 'Secreta123');
    await tester.ensureVisible(find.text('Crear cuenta'));
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();
    expect(auth.perfil, isNull);
    expect(find.textContaining('acepta los términos'), findsOneWidget);

    await tester.ensureVisible(find.byType(NeuCheckbox));
    await tester.tap(find.byType(NeuCheckbox));
    await tester.ensureVisible(find.text('Crear cuenta'));
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();
    expect(auth.nombre, 'Rolando');
    expect(auth.email, 'rolando@correo.com');
    expect(auth.perfil!.sexo, Sexo.mujer);
    expect(auth.perfil!.edad, 31);
    expect(auth.perfil!.objetivo, Objetivo.mantener);
  });
}
