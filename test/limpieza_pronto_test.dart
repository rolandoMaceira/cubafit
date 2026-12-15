// Los botones sueltos que decían "llega pronto" (guardar como receta,
// añadir ingredientes al plato, favoritos, compartir la lista) ya hacen
// algo real.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/data/catalogo_repository.dart';
import 'package:nutricion_app/data/cuenta.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/features/buscar/buscar_screen.dart';
import 'package:nutricion_app/features/coach/lista_compra_screen.dart';
import 'package:nutricion_app/features/escaner/escaneo.dart';
import 'package:nutricion_app/features/escaner/plato_screen.dart';
import 'package:nutricion_app/features/recordatorios/horarios.dart';

import 'fakes.dart';

void main() {
  pruebasAvatarYSilencio();
  Future<void> abrirConCatalogo(WidgetTester tester, Widget home, {CatalogoFalso? catalogo, CuentaStore? cuenta}) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final store = DiarioStore(RemotoFalso());
    await store.cargar();
    Widget child = CatalogoScope(
      repo: catalogo ?? CatalogoFalso(),
      child: DiarioScope(store: store, child: MaterialApp(theme: NeuTheme.light, home: home)),
    );
    if (cuenta != null) child = CuentaScope(cuenta: cuenta, child: child);
    await tester.pumpWidget(child);
    await tester.pumpAndSettle();
  }

  testWidgets('Plato: guardar como receta la añade al catálogo propio', (tester) async {
    final catalogo = CatalogoFalso();
    await abrirConCatalogo(
      tester,
      PlatoScreen(resultado: EjemplosEscaneo.plato, comida: Comida.cena),
      catalogo: catalogo,
    );

    await tester.tap(find.bySemanticsLabel('Guardar como receta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mi receta de prueba');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(catalogo.creados, hasLength(1));
    expect(catalogo.creados.single.nombre, 'Mi receta de prueba');
    expect(catalogo.creados.single.fuente, 'Receta propia');
  });

  testWidgets('Plato: añadir un ingrediente del catálogo lo suma al plato', (tester) async {
    await abrirConCatalogo(tester, PlatoScreen(resultado: EjemplosEscaneo.plato, comida: Comida.cena));
    expect(find.text('5 ingredientes detectados'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Añadir'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir'));
    await tester.pumpAndSettle();
    expect(find.text('Añadir ingrediente'), findsOneWidget);

    await tester.tap(find.text('Salmón a la plancha'));
    await tester.pumpAndSettle();

    expect(find.text('6 ingredientes detectados'), findsOneWidget);
  });

  testWidgets('Buscar: marcar un favorito lo deja ver luego en el chip Favoritos', (tester) async {
    final cuenta = CuentaStore(AuthFalso(), null);
    await abrirConCatalogo(tester, BuscarScreen(comida: Comida.cena), cuenta: cuenta);

    await tester.enterText(find.byType(TextField), 'salmon');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salmón a la plancha'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Guardar en favoritos'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Guardar en favoritos'));
    await tester.pump();
    expect(find.bySemanticsLabel('Quitar de favoritos'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Volver a la búsqueda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoritos'));
    await tester.pumpAndSettle();

    expect(find.text('Salmón a la plancha'), findsOneWidget);
    expect(cuenta.favoritos, contains('salmon'));
  });

  testWidgets('Lista de la compra: compartir copia el contenido al portapapeles', (tester) async {
    String? copiado;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copiado = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    final cuenta = CuentaStore(AuthFalso(), null);
    cuenta.anadirCompraExtra('Pañuelos de papel');
    await abrirConCatalogo(tester, ListaCompraScreen(semana: DateTime(2026, 9, 21)), cuenta: cuenta);

    await tester.tap(find.bySemanticsLabel('Compartir lista'));
    await tester.pumpAndSettle();

    expect(copiado, contains('Lista de la compra'));
    expect(copiado, contains('Pañuelos de papel'));
  });
}

void pruebasAvatarYSilencio() {
  test('cambiarAvatar guarda la URL en las preferencias', () async {
    final auth = AuthFalso();
    final cuenta = CuentaStore(auth, null);
    expect(cuenta.avatarUrl, isNull);
    await cuenta.cambiarAvatar(Uint8List.fromList([1, 2, 3]));
    expect(cuenta.avatarUrl, 'https://ejemplo.test/avatar.jpg?v=1');
    expect((auth.datos['prefs'] as Map)['avatar_url'], cuenta.avatarUrl);
  });

  test('el horario de «no molestar» sobrevive al JSON', () {
    final cfg = const ConfigRecordatorios().con(silencioDesde: 23 * 60, silencioHasta: 6 * 60 + 30);
    final de = ConfigRecordatorios.fromJson(cfg.toJson());
    expect((de.silencioDesde, de.silencioHasta), (23 * 60, 6 * 60 + 30));
    expect(ConfigRecordatorios.fromJson(null).silencioDesde, 22 * 60 + 30);
  });
}
