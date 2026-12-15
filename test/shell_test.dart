import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/core/unidades.dart';
import 'package:nutricion_app/data/cuenta.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/data/habitos.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/data/servicios.dart';
import 'package:nutricion_app/features/onboarding/plan.dart';
import 'package:nutricion_app/features/shell/app_shell.dart';
import 'package:nutricion_app/features/shell/vistas.dart';

import 'fakes.dart';

void main() {
  late RemotoFalso remoto;
  late AuthFalso auth;
  late DiarioStore store;
  late CuentaStore cuenta;
  late HabitosStore habitos;
  final hoy = soloDia(DateTime.now());

  setUp(() {
    remoto = RemotoFalso()
      ..registros.add(
        registroDePrueba(
          '1',
          comida: Comida.desayuno,
          nombre: 'Avena',
          kcal: 420,
          fecha: hoy.add(const Duration(hours: 8)),
        ),
      );
    auth = AuthFalso();
    store = DiarioStore(remoto);
    cuenta = CuentaStore(auth, {'nombre': 'Rolando', 'perfil': PerfilInicial().toJson()}, email: 'rolando@correo.com');
    habitos = HabitosStore(HabitosFalso());
  });

  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await store.cargar();
    await habitos.cargar();
    await tester.pumpWidget(
      Servicios(
        auth: auth,
        child: CuentaScope(
          cuenta: cuenta,
          child: DiarioScope(
            store: store,
            child: HabitosScope(
              store: habitos,
              child: ListenableBuilder(
                listenable: cuenta,
                builder: (context, _) => MaterialApp(
                  theme: NeuTheme.light,
                  builder: (context, child) => UnidadesScope(unidades: cuenta.unidades, child: child!),
                  home: const AppShell(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pestana(WidgetTester tester, String nombre) async {
    await tester.tap(find.bySemanticsLabel(nombre).last);
    await tester.pumpAndSettle();
  }

  testWidgets('Inicio muestra el día real y guarda el agua una sola vez', (tester) async {
    await abrir(tester);
    expect(find.text('Hola, Rolando'), findsOneWidget);
    expect(find.text('1,580'), findsOneWidget, reason: '2,000 − 420 kcal restantes');

    await tester.tap(find.bySemanticsLabel('Añadir un vaso de 250 ml'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Añadir un vaso de 250 ml'));
    await tester.pump(const Duration(seconds: 1));
    expect(remoto.aguaGuardada[hoy], 2);
    expect(remoto.guardadosDeAgua, 1);
  });

  testWidgets('Diario muestra las cuatro comidas', (tester) async {
    await abrir(tester);
    await pestana(tester, 'Diario');
    expect(find.text('Avena'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Cena'), 200);
    expect(find.text('Sin registrar'), findsNWidgets(3));
  });

  testWidgets('Metas diarias guarda en el servidor', (tester) async {
    await abrir(tester);
    await pestana(tester, 'Perfil');
    await tester.tap(find.text('Calorías'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Sumar 50 kcal'));
    await tester.pump();
    await tester.tap(find.text('Guardar metas'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(remoto.guardadas?.kcal, 2050);
    expect(find.text('2,050 kcal'), findsOneWidget);
  });

  testWidgets('Perfil abre los términos y la política de privacidad', (tester) async {
    await abrir(tester);
    await pestana(tester, 'Perfil');
    await tester.scrollUntilVisible(find.text('Cerrar sesión'), 300);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Política de privacidad'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Última actualización'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('3. Fotos, textos y voz que envías a la IA'), 300);
    expect(find.text('3. Fotos, textos y voz que envías a la IA'), findsOneWidget);
  });

  testWidgets('Modo oscuro se guarda en la cuenta', (tester) async {
    await abrir(tester);
    await pestana(tester, 'Perfil');
    // Más abajo del interruptor, para que no quede bajo la barra flotante.
    await tester.scrollUntilVisible(find.text('Cerrar sesión'), 300);
    await tester.tap(find.bySemanticsLabel('Modo oscuro'));
    await tester.pumpAndSettle();
    expect(cuenta.oscuro, isTrue);
    expect((auth.datos['prefs'] as Map)['oscuro'], isTrue);
  });

  testWidgets('Registrar peso desde Progreso', (tester) async {
    await abrir(tester);
    await pestana(tester, 'Progreso');
    await tester.scrollUntilVisible(find.text('Registrar peso de hoy'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrar peso de hoy'));
    await tester.pumpAndSettle();
    expect(find.text('Tu primer registro'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Sumar 0.1 kg'));
    await tester.pump();
    await tester.tap(find.text('Guardar peso'));
    await tester.pumpAndSettle();
    expect(remoto.pesosGuardados.single.kg, 78.5);
    expect(find.text('Progreso'), findsOneWidget);
  });

  testWidgets('Editar perfil propone metas nuevas y las guarda', (tester) async {
    await abrir(tester);
    await pestana(tester, 'Perfil');
    await tester.tap(find.bySemanticsLabel('Editar perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ganar músculo'));
    await tester.pump();
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text('¿Actualizamos tus metas?'), findsOneWidget);
    await tester.tap(find.text('Usar estas metas'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect((auth.datos['perfil'] as Map)['objetivo'], 'ganar');
    expect(cuenta.perfil!.objetivo, Objetivo.ganar);
    expect(remoto.guardadas?.kcal, 2700);
    expect(find.text('Objetivo: ganar músculo'), findsOneWidget);
  });

  testWidgets('Unidades cambia cómo se ve el peso', (tester) async {
    await abrir(tester);
    await pestana(tester, 'Perfil');
    await tester.scrollUntilVisible(find.text('Cerrar sesión'), 300);
    await tester.tap(find.text('Unidades'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Libras (lb)'));
    await tester.tap(find.text('Libras (lb)'));
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(cuenta.unidades.libras, isTrue);
    await tester.scrollUntilVisible(find.text('Peso actual'), -300);
    expect(find.textContaining('172.8', findRichText: true), findsOneWidget);
  });

  testWidgets('Cerrar sesión', (tester) async {
    await abrir(tester);
    await pestana(tester, 'Perfil');
    await tester.scrollUntilVisible(find.text('Cerrar sesión'), 300);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(auth.sesionCerrada, isTrue);
  });

  testWidgets('Eliminar cuenta: pide escribir ELIMINAR y solo entonces borra', (tester) async {
    await abrir(tester);
    await pestana(tester, 'Perfil');
    await tester.scrollUntilVisible(find.text('Cerrar sesión'), 300);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();

    // Cancelar no borra nada.
    await tester.tap(find.byKey(const Key('eliminarCuenta')));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar tu cuenta?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(auth.cuentaEliminada, isFalse);

    // Sin escribir la palabra, el botón no hace nada.
    await tester.tap(find.byKey(const Key('eliminarCuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('botonEliminar')));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar tu cuenta?'), findsOneWidget, reason: 'sigue abierto');
    expect(auth.cuentaEliminada, isFalse);

    await tester.enterText(find.byKey(const Key('confirmarEliminar')), 'eliminar');
    await tester.pump();
    await tester.tap(find.byKey(const Key('botonEliminar')));
    await tester.pumpAndSettle();
    expect(auth.cuentaEliminada, isTrue);
  });

  test('resumen de nombres para Inicio', () {
    expect(resumirNombres(['Arroz']), 'Arroz');
    expect(resumirNombres(['Arroz', 'Pollo']), 'Arroz y Pollo');
    expect(resumirNombres(['Arroz', 'Pollo', 'Ensalada']), 'Arroz, Pollo y Ensalada');
    expect(resumirNombres(['A', 'B', 'C', 'D', 'A']), 'A, B y 2 más');
  });
}
