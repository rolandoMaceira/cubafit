// Las 5 pantallas del diseño que solo necesitaban IA/hardware real (LiDAR,
// voz, cámara de restaurante): la UI y el estado de ejemplo sí son reales.
import 'dart:convert' show base64Decode;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/data/cuenta.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/features/carta/carta_screen.dart';
import 'package:nutricion_app/features/buscar/receta_screen.dart';
import 'package:nutricion_app/features/escaner/antes_despues_screen.dart';
import 'package:nutricion_app/features/escaner/dictado.dart';
import 'package:nutricion_app/features/escaner/escaneo.dart';
import 'package:nutricion_app/features/escaner/escaner_scope.dart';
import 'package:nutricion_app/features/escaner/servicios_escaner.dart';
import 'package:nutricion_app/features/escaner/porcion_3d_screen.dart';
import 'package:nutricion_app/features/escaner/voz_screen.dart';

import 'fakes.dart';

/// Un dictado que «entiende» siempre la misma frase, sin micrófono.
class DictadoFalso implements Dictado {
  @override
  Future<bool> iniciar({required void Function(String texto) alTexto, required void Function() alTerminar}) async {
    alTexto('dos huevos revueltos, una tostada integral y un café con leche');
    return true;
  }

  @override
  Future<void> detener() async {}
}

void main() {
  late RemotoFalso remoto;
  late DiarioStore store;

  setUp(() async {
    remoto = RemotoFalso();
    store = DiarioStore(remoto);
    await store.cargar();
  });

  Future<void> abrir(
    WidgetTester tester,
    Widget screen, {
    CuentaStore? cuenta,
    Dictado Function() dictado = sinDictado,
  }) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    Widget child = EscanerScope(
      reconocimiento: const ReconocimientoSimulado(espera: Duration.zero),
      escaneos: EscaneosEnMemoria(),
      crearCamara: CamaraDemo.new,
      elegirDeGaleria: () async => null,
      crearDictado: dictado,
      child: DiarioScope(
        store: store,
        child: MaterialApp(
          theme: NeuTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
                  child: const Text('Abrir'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (cuenta != null) child = CuentaScope(cuenta: cuenta, child: child);
    await tester.pumpWidget(child);
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('Porción: dos fotos y el tamaño del plato dan los gramos, que pasan al plato', (tester) async {
    // Un PNG de 1×1 píxel: la foto «hecha» con la cámara.
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
    );
    await abrir(tester, Porcion3DScreen(tomarFoto: () async => png));
    expect(find.text('Medir porciones'), findsOneWidget);
    expect(find.textContaining('Haz una foto del plato desde arriba'), findsOneWidget);

    await tester.tap(find.text('Foto desde arriba'));
    await tester.pumpAndSettle();
    expect(find.text('Foto 2 de 2 · de lado (opcional)'), findsOneWidget);
    await tester.tap(find.text('Foto de lado'));
    await tester.pumpAndSettle();
    expect(find.text('Fotos listas'), findsOneWidget);

    await tester.tap(find.byKey(const Key('plato_30')));
    await tester.pump();
    await tester.tap(find.text('Medir porciones'));
    await tester.pumpAndSettle();
    expect(find.text('Medición lista'), findsOneWidget);
    // El brócoli: 118 g y 380 cm³ en la medición de ejemplo.
    expect(find.text('118 g'), findsOneWidget);
    expect(find.text('380 cm³'), findsOneWidget);

    await tester.tap(find.text('Usar estas porciones'));
    await tester.pumpAndSettle();
    expect(find.text('5 ingredientes detectados'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Brócoli al vapor'), 300);
    expect(find.text('118 g'), findsOneWidget, reason: 'el gramaje estimado pasa al plato');
  });

  testWidgets('Voz: dictar la comida, corregir una cantidad y añadirla a la cena', (tester) async {
    await abrir(tester, const VozScreen(), dictado: DictadoFalso.new);
    expect(find.text('Alimentos detectados'), findsNothing, reason: 'aún no se ha dicho nada');

    await tester.tap(find.byKey(const Key('vozMic')));
    await tester.pump();
    expect(find.text('Escuchando… toca para terminar'), findsOneWidget);
    final campo = tester.widget<EditableText>(
      find.descendant(of: find.byKey(const Key('vozTexto')), matching: find.byType(EditableText)),
    );
    expect(campo.controller.text, contains('dos huevos revueltos'), reason: 'se ve lo que se va entendiendo');
    expect(find.text('Alimentos detectados'), findsNothing, reason: 'se oculta mientras escucha');

    await tester.tap(find.byKey(const Key('vozMic')));
    await tester.pumpAndSettle();
    expect(find.text('Alimentos detectados'), findsOneWidget);
    expect(find.text('179'), findsOneWidget);
    expect(find.textContaining('2 unidades · 120 g'), findsOneWidget);

    // Corregir la tostada: 32 → 64 g suma sus calorías otra vez (79 → 158).
    await tester.tap(find.byKey(const Key('vozItem_1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), '64');
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(find.text('158'), findsOneWidget);

    await tester.tap(find.textContaining('Añadir a'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget, reason: 'vuelve a la pantalla anterior');
    expect(store.hoy, hasLength(3));
    expect(store.hoy.fold(0.0, (a, r) => a + r.nutrientes.kcal), closeTo(179 + 158 + 65, 0.6));
  });

  testWidgets('Voz: sin micrófono se avisa y se puede escribir lo que se comió', (tester) async {
    await abrir(tester, const VozScreen());
    await tester.tap(find.byKey(const Key('vozMic')));
    await tester.pumpAndSettle();
    expect(find.textContaining('No pudimos usar el micrófono'), findsOneWidget);
    expect(find.text('Toca el micrófono y di lo que comiste'), findsOneWidget, reason: 'deja de escuchar');

    await tester.enterText(find.byKey(const Key('vozTexto')), 'dos huevos y un café');
    await tester.pump();
    await tester.tap(find.byKey(const Key('vozCalcular')));
    await tester.pumpAndSettle();
    expect(find.text('Alimentos detectados'), findsOneWidget);
  });

  testWidgets('Antes/Después: ajustar cuánto comiste y guardarlo descuenta lo que sobró', (tester) async {
    await abrir(tester, AntesDespuesScreen(servido: EjemplosEscaneo.plato.ingredientes, comida: Comida.cena));
    expect(find.text('150 de 150 g · 248 kcal'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('menos_0')));
    await tester.pump();
    expect(find.text('135 de 150 g · 223 kcal'), findsOneWidget);

    await tester.tap(find.textContaining('Guardar lo que comí'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget);
    expect(store.hoy, hasLength(5));
    expect(store.hoy.firstWhere((r) => r.nombre == 'Pechuga de pollo').gramos, 135);
  });

  testWidgets('Carta: solo se ven los platos que encajan y pedir uno lo registra', (tester) async {
    await abrir(tester, const CartaScreen(queda: Nutrientes(kcal: 600, proteina: 50), comida: Comida.cena));
    // «Pasta carbonara» sale en la foto de la carta (siempre completa) pero no en la
    // lista de abajo, filtrada a lo que encaja.
    expect(find.text('Salmón a la plancha con verduras'), findsNWidgets(2));
    expect(find.text('Pasta carbonara'), findsOneWidget);

    await tester.tap(find.text('Toda la carta'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('Valores estimados'), 300);
    expect(
      find.textContaining('980 kcal'),
      findsOneWidget,
      reason: 'ahora la tarjeta completa de Pasta carbonara aparece en la lista de abajo',
    );
    expect(find.text('Se pasa'), findsWidgets);

    await tester.scrollUntilVisible(find.text('Solo lo que encaja'), -300);
    await tester.tap(find.text('Salmón a la plancha con verduras').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Pedir y registrar'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget);
    expect(store.hoy.single.nombre, 'Salmón a la plancha con verduras');
  });

  testWidgets('Receta: cambiar las raciones, añadir a la compra y comer una ración', (tester) async {
    final cuenta = CuentaStore(AuthFalso(), null);
    await abrir(
      tester,
      const RecetaScreen(comida: Comida.cena, nombre: 'Lentejas con verduras', ingredientes: recetaEjemplo),
      cuenta: cuenta,
    );
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('masRaciones')));
    await tester.pump();
    expect(find.text('5'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Añadir ingredientes a la lista de la compra'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Añadir ingredientes a la lista de la compra'));
    await tester.pump();
    expect(cuenta.compraExtra, contains('Lentejas pardinas'));
    expect(cuenta.compraExtra, hasLength(6));

    await tester.tap(find.text('Comer 1 ración'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget);
    expect(store.hoy.single.nombre, 'Lentejas con verduras');
  });

  testWidgets('Receta: empieza vacía, se escribe con IA, se corrigen gramos y se quita un ingrediente', (tester) async {
    await abrir(tester, const RecetaScreen(comida: Comida.cena));
    expect(find.textContaining('Aún no hay ingredientes'), findsOneWidget);

    await tester.tap(find.byKey(const Key('describir')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('textoReceta')), '300 g de lentejas, tomate, zanahoria');
    await tester.pump();
    await tester.tap(find.byKey(const Key('calcularReceta')));
    await tester.pumpAndSettle();
    // El nombre sale de la IA y aparecen los 6 ingredientes del ejemplo.
    expect(find.text('Lentejas con verduras'), findsOneWidget);
    expect(find.text('Lentejas pardinas'), findsOneWidget);
    expect(find.text('Total 1,'), findsNothing);

    // Corregir los gramos de las lentejas: 300 → 250 g.
    await tester.tap(find.byKey(const Key('gramos_0')));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), '250');
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(find.text('250 g'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quitar_0')));
    await tester.pump();
    expect(find.text('Lentejas pardinas'), findsNothing);
  });
}
