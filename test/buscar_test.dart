import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/data/catalogo_repository.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/features/buscar/buscar_screen.dart';

import 'fakes.dart';

void main() {
  late DiarioStore store;
  late CatalogoFalso catalogo;

  setUp(() async {
    store = DiarioStore(RemotoFalso());
    await store.cargar();
    catalogo = CatalogoFalso();
  });

  Future<void> abrir(WidgetTester tester, Comida comida) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CatalogoScope(
        repo: catalogo,
        child: DiarioScope(
          store: store,
          child: MaterialApp(
            theme: NeuTheme.light,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BuscarScreen(comida: comida))),
                  child: const Text('Abrir'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('sin historial sugiere platos y busca sin tildes', (tester) async {
    await abrir(tester, Comida.desayuno);
    expect(find.text('Añadir a Desayuno'), findsOneWidget);
    expect(find.text('Platos cubanos'), findsOneWidget);
    expect(find.text('Moros y cristianos'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'salmon');
    await tester.pump();
    expect(find.text('Resultados'), findsOneWidget);
    expect(find.text('Salmón a la plancha'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();
    expect(find.text('No encontramos “xyz”'), findsOneWidget);
  });

  testWidgets('marca dos alimentos y los añade a la comida elegida', (tester) async {
    await abrir(tester, Comida.cena);
    // La selección se conserva entre búsquedas.
    await tester.enterText(find.byType(TextField), 'manzana');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Añadir Manzana'));
    await tester.enterText(find.byType(TextField), 'platano');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Añadir Plátano'));
    await tester.pump();
    expect(find.text('2 alimentos seleccionados'), findsOneWidget);
    expect(find.text('200 kcal'), findsOneWidget);

    await tester.tap(find.text('Añadir a Cena').last);
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget);
    expect(store.hoy.map((r) => r.alimentoId), ['manzana', 'platano']);
    expect(store.hoy.every((r) => r.comida == Comida.cena), isTrue);
    expect(store.hoy.first.gramos, 182);
  });

  testWidgets('crear un alimento lo guarda y lo deja marcado', (tester) async {
    await abrir(tester, Comida.almuerzo);
    await tester.enterText(find.byType(TextField), 'Tortilla');
    await tester.pump();
    await tester.tap(find.text('Crear alimento'));
    await tester.pumpAndSettle();

    final campos = find.byType(TextField);
    expect(tester.widget<TextField>(campos.at(0)).controller!.text, 'Tortilla', reason: 'usa lo que buscaste');
    await tester.enterText(campos.at(2), '150');
    await tester.enterText(campos.at(3), '290');
    await tester.enterText(campos.at(4), '10');
    await tester.enterText(campos.at(5), '24');
    await tester.enterText(campos.at(6), '17');
    await tester.pump();
    expect(find.textContaining('Coincide con las calorías', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Guardar alimento'));
    await tester.pumpAndSettle();
    final creado = catalogo.creados.single;
    expect(creado.nombre, 'Tortilla');
    expect(creado.porcionTipicaG, 150);
    expect(creado.por100g.kcal, closeTo(193.3, 0.1), reason: 'se guarda por 100 g');
    expect(find.text('1 alimento seleccionado'), findsOneWidget);
    expect(find.text('Mis alimentos'), findsWidgets);
  });
}
