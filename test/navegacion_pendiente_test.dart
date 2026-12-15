// QueCeno (26), Ánimo (42), Racha (27)/Retos (40) y Ayuno (43) estaban
// construidas pero sin enganchar a ninguna navegación real; esto prueba que
// ya llegan a donde deben.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/core/unidades.dart';
import 'package:nutricion_app/data/catalogo_repository.dart';
import 'package:nutricion_app/data/cuenta.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/data/habitos.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/data/servicios.dart';
import 'package:nutricion_app/features/escaner/escaner_scope.dart';
import 'package:nutricion_app/features/escaner/escaneo.dart';
import 'package:nutricion_app/features/escaner/plato_screen.dart';
import 'package:nutricion_app/features/escaner/servicios_escaner.dart';
import 'package:nutricion_app/features/shell/app_shell.dart';

import 'fakes.dart';

/// Levanta el AppShell completo (todos los scopes reales) para probar
/// navegación de verdad, no una pantalla aislada.
Future<(AuthFalso, CuentaStore)> _abrirShell(
  WidgetTester tester, {
  required RemotoFalso remoto,
  required HabitosFalso habitosRemoto,
}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  final store = DiarioStore(remoto);
  await store.cargar();
  final auth = AuthFalso();
  final cuenta = CuentaStore(auth, null);
  final habitos = HabitosStore(habitosRemoto);
  await habitos.cargar();

  await tester.pumpWidget(
    Servicios(
      auth: auth,
      child: CuentaScope(
        cuenta: cuenta,
        child: DiarioScope(
          store: store,
          child: CatalogoScope(
            repo: CatalogoFalso(),
            child: HabitosScope(
              store: habitos,
              child: MaterialApp(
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
  return (auth, cuenta);
}

Future<void> _pestana(WidgetTester tester, String nombre) async {
  await tester.tap(find.bySemanticsLabel(nombre).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Inicio: «¿Qué ceno?» abre con ideas reales y añade la elegida a la cena', (tester) async {
    final remoto = RemotoFalso();
    await _abrirShell(tester, remoto: remoto, habitosRemoto: HabitosFalso());

    await tester.scrollUntilVisible(find.textContaining('¿Qué ceno?'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('¿Qué ceno?'));
    await tester.pumpAndSettle();
    expect(find.text('¿Qué ceno?'), findsOneWidget, reason: 'el título de la pantalla, no solo el enlace');
    expect(find.text('Moros y cristianos'), findsOneWidget, reason: 'el único plato de la base en CatalogoFalso');

    await tester.tap(find.text('Moros y cristianos'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Añadir a la cena'));
    await tester.pumpAndSettle();

    expect(find.text('¿Qué ceno?'), findsNothing, reason: 'vuelve a Inicio');
    expect(remoto.registros.any((r) => r.nombre == 'Moros y cristianos' && r.comida == Comida.cena), isTrue);
  });

  testWidgets('Plato: «¿Cómo te sientes?» abre Ánimo y lo guarda en hábitos', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final remoto = RemotoFalso();
    final store = DiarioStore(remoto);
    await store.cargar();
    final habitosRemoto = HabitosFalso();
    final habitos = HabitosStore(habitosRemoto);
    await habitos.cargar();

    await tester.pumpWidget(
      EscanerScope(
        reconocimiento: const ReconocimientoSimulado(),
        escaneos: EscaneosEnMemoria(),
        crearCamara: CamaraDemo.new,
        elegirDeGaleria: () async => null,
        child: DiarioScope(
          store: store,
          child: HabitosScope(
            store: habitos,
            child: MaterialApp(
              theme: NeuTheme.light,
              home: PlatoScreen(resultado: EjemplosEscaneo.plato, comida: Comida.cena),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('¿Cómo te sientes?'), 300);
    await tester.tap(find.text('¿Cómo te sientes?'));
    await tester.pumpAndSettle();
    expect(find.text('Guardar'), findsOneWidget);

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(habitosRemoto.animosGuardados, hasLength(1));
    expect(habitosRemoto.animosGuardados.single.comida, Comida.cena);
    expect(find.text('Tu plato'), findsOneWidget, reason: 'vuelve al plato');
  });

  testWidgets('Progreso: la racha abre con datos reales y de ahí se llega a Retos', (tester) async {
    final hoy = DateTime.now();
    final remoto = RemotoFalso()..registros.add(registroDePrueba('1', fecha: hoy));
    await _abrirShell(tester, remoto: remoto, habitosRemoto: HabitosFalso());

    await _pestana(tester, 'Progreso');
    await tester.tap(find.textContaining('Racha registrando comidas'));
    await tester.pumpAndSettle();
    expect(find.text('Tu racha'), findsOneWidget);

    await tester.scrollUntilVisible(find.textContaining('Ver retos e insignias'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Ver retos e insignias'));
    await tester.pumpAndSettle();
    expect(find.text('Retos e insignias'), findsOneWidget);
  });

  testWidgets('Inicio: el ayuno abre y empezarlo lo guarda en hábitos', (tester) async {
    final habitosRemoto = HabitosFalso();
    await _abrirShell(tester, remoto: RemotoFalso(), habitosRemoto: habitosRemoto);

    await tester.scrollUntilVisible(find.text('Empieza tu primer ayuno'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Empieza tu primer ayuno'));
    await tester.pumpAndSettle();
    expect(find.text('Ayuno intermitente'), findsOneWidget);

    await tester.tap(find.text('Empezar ayuno ahora'));
    await tester.pumpAndSettle();
    expect(habitosRemoto.ayunosGuardados, hasLength(1));
  });

  testWidgets('Perfil: Recordatorios inteligentes abre y cambiar el modo se guarda', (tester) async {
    final (auth, _) = await _abrirShell(tester, remoto: RemotoFalso(), habitosRemoto: HabitosFalso());

    await _pestana(tester, 'Perfil');
    await tester.scrollUntilVisible(find.text('Recordatorios inteligentes'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recordatorios inteligentes'));
    await tester.pumpAndSettle();
    expect(find.text('Recordatorios'), findsOneWidget);

    await tester.tap(find.text('Horas fijas'));
    await tester.pumpAndSettle();
    expect((auth.datos['prefs'] as Map)['recordatorios_cfg']['inteligente'], isFalse);
  });
}
