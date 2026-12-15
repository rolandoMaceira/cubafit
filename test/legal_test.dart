// Los textos legales dicen lo que la app hace de verdad con los datos.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/features/legal/legal_screen.dart';
import 'package:nutricion_app/features/legal/legal_texto.dart';

void main() {
  String todo(List<SeccionLegal> l) => l.expand((s) => [s.titulo, ...s.parrafos]).join(' ');

  test('la privacidad avisa de que las fotos van a Google y de la capa gratuita', () {
    final t = todo(politicaDePrivacidad);
    expect(t, contains('Google Gemini'));
    expect(t, contains('capa gratuita'));
    expect(t, contains('Open Food Facts'));
    expect(t, contains('No vendemos tus datos'));
    expect(t, contains('Perfil › Eliminar mi cuenta'));
  });

  test('los términos dicen que no es consejo médico y que la IA se equivoca', () {
    final t = todo(terminosDeUso);
    expect(t, contains('no sustituye el consejo de un médico'));
    expect(t, contains('pueden contener errores'));
  });

  test('sin responsable ni correo no quedan huecos como «Responsable: »', () {
    final t = todo(terminosDeUso) + todo(politicaDePrivacidad);
    expect(t, isNot(contains('Responsable:')));
    expect(t, isNot(contains('Escríbenos a .')));
  });

  testWidgets('la pantalla muestra todos los apartados', (tester) async {
    tester.view.physicalSize = const Size(780, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: NeuTheme.light, home: LegalScreen.terminos()));
    expect(find.text('Términos de uso'), findsOneWidget);
    expect(find.text(terminosDeUso.first.titulo), findsOneWidget);
    // La lista construye los apartados según se baja: el último llega al final.
    await tester.scrollUntilVisible(find.text(terminosDeUso.last.titulo), 400);
    expect(find.text(terminosDeUso.last.titulo), findsOneWidget);
  });
}
