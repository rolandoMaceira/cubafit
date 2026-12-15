import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/features/escaner/escaneo.dart';
import 'package:nutricion_app/features/escaner/escaner_scope.dart';
import 'package:nutricion_app/features/escaner/scanner_screen.dart';
import 'package:nutricion_app/features/escaner/servicios_escaner.dart';

import 'fakes.dart';

void main() {
  late RemotoFalso remoto;
  late DiarioStore store;
  late EscaneosEnMemoria historial;

  setUp(() async {
    remoto = RemotoFalso();
    store = DiarioStore(remoto);
    await store.cargar();
    historial = EscaneosEnMemoria();
  });

  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      EscanerScope(
        reconocimiento: const ReconocimientoSimulado(espera: Duration(milliseconds: 10)),
        escaneos: historial,
        crearCamara: CamaraDemo.new,
        elegirDeGaleria: () async => null,
        child: DiarioScope(
          store: store,
          child: MaterialApp(
            theme: NeuTheme.light,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScannerScreen())),
                    child: const Text('Abrir escáner'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir escáner'));
    await tester.pumpAndSettle();
  }

  testWidgets('foto de un plato → quitar un ingrediente → añadir al diario', (tester) async {
    await abrir(tester);
    await tester.tap(find.bySemanticsLabel('Tomar foto'));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('5 ingredientes detectados'), findsOneWidget);
    expect(historial.lista, hasLength(1), reason: 'el escaneo queda en el historial');

    await tester.tap(find.text('Ver'));
    await tester.pumpAndSettle();
    expect(find.text('Tu plato'), findsOneWidget);
    expect(find.textContaining('446', findRichText: true), findsOneWidget);

    // Abrir el brócoli y quitarlo del plato.
    await tester.scrollUntilVisible(find.text('Brócoli al vapor'), 300);
    await tester.tap(find.text('Brócoli al vapor'));
    await tester.pumpAndSettle();
    expect(find.text('Tu plato · 4 de 5'), findsOneWidget);
    await tester.tap(find.text('Quitar'));
    await tester.pumpAndSettle();
    expect(find.text('4 ingredientes detectados'), findsOneWidget);

    // Diez gramos más de pollo.
    await tester.scrollUntilVisible(find.text('150 g'), -300);
    await tester.tap(find.bySemanticsLabel('Sumar gramos').first);
    await tester.pump();
    expect(find.text('160 g'), findsOneWidget);

    await tester.tap(find.textContaining('Añadir a').last);
    await tester.pumpAndSettle();
    expect(find.text('Abrir escáner'), findsOneWidget, reason: 'vuelve a la pantalla principal');
    expect(store.hoy, hasLength(4));
    expect(store.hoy.firstWhere((r) => r.nombre == 'Pechuga de pollo').gramos, 160);
    expect(store.hoy.any((r) => r.nombre == 'Brócoli al vapor'), isFalse);
    expect(find.textContaining('Tu plato se añadió'), findsOneWidget);
  });

  testWidgets('modo código abre la ficha del producto', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Código'));
    await tester.pump();
    expect(find.text('Apunta al código de barras del envase'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Tomar foto'));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('Producto encontrado'), findsOneWidget);
    await tester.tap(find.text('Ver'));
    await tester.pumpAndSettle();
    expect(find.text('Yogur griego natural'), findsOneWidget);
    expect(find.text('Código de barras'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Sumar 10 gramos'));
    await tester.pump();
    await tester.ensureVisible(find.textContaining('Añadir a').last);
    await tester.tap(find.textContaining('Añadir a').last);
    await tester.pumpAndSettle();
    expect(store.hoy.single.gramos, 180);
  });

  testWidgets('el historial muestra lo escaneado', (tester) async {
    await historial.guardar(EjemplosEscaneo.manzana.con(fecha: DateTime.now()));
    await abrir(tester);
    await tester.tap(find.bySemanticsLabel('Escaneos recientes'));
    await tester.pumpAndSettle();
    expect(find.text('Hoy'), findsOneWidget);
    expect(find.text('Manzana roja'), findsOneWidget);
    await tester.tap(find.text('Código').hitTestable().last);
    await tester.pumpAndSettle();
    expect(find.text('Aún no has escaneado nada de este tipo.'), findsOneWidget);
  });

  test('calidad del plato del diseño', () {
    final q = CalidadPlato(EjemplosEscaneo.plato.ingredientes);
    expect(q.puntuacion, 9.8);
    expect(q.etiqueta, 'Muy equilibrado');
    expect(q.chequeos.map((c) => c.$1), [true, true, true, false]);
  });

  test('los escaneos se guardan y se leen igual', () {
    final r = EjemplosEscaneo.plato;
    final fila = {
      'id': 'x',
      'tipo': r.tipo.name,
      'nombre': r.nombre,
      'datos': r.datosJson(),
      'creado_en': '2026-09-25T13:10:00Z',
    };
    final leido = escaneoDesdeFila(fila);
    expect(leido.ingredientes, hasLength(5));
    expect(leido.total.kcal.round(), 446);
    expect(leido.ingredientes[3].posicion, r.ingredientes[3].posicion);
  });
}
