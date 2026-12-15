import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/motion.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/data/estadisticas.dart';
import 'package:nutricion_app/data/models.dart';

import 'fakes.dart';

void main() {
  group('Nutrientes', () {
    const arroz = Nutrientes(kcal: 130, proteina: 2.7, carb: 28.2, grasa: 0.3, fibra: 0.4);

    test('escala por gramos desde valores por 100 g', () {
      final n = arroz.paraGramos(400);
      expect(n.kcal, closeTo(520, 1e-9));
      expect(n.carb, closeTo(112.8, 1e-9));
    });

    test('Moros y Cristianos coincide con el Excel', () {
      // Composicion de PLA01 de la hoja Composicion_Platos.
      final total =
          arroz.paraGramos(400) +
          const Nutrientes(kcal: 132, proteina: 8.9, carb: 23.7, grasa: 0.5, fibra: 8.7).paraGramos(300) +
          const Nutrientes(kcal: 884, grasa: 100).paraGramos(20) +
          const Nutrientes(kcal: 40, proteina: 1.1, carb: 9.3, grasa: 0.1, fibra: 1.7).paraGramos(30) +
          const Nutrientes(kcal: 149, proteina: 6.4, carb: 33, grasa: 0.5, fibra: 2.1).paraGramos(5);
      expect(total.kcal, closeTo(1112.25, 0.01));
      expect(total.proteina, closeTo(38.15, 0.01));
    });

    test('reparto energetico suma 1', () {
      final r = arroz.reparto;
      expect(r.proteina + r.carb + r.grasa, closeTo(1, 1e-9));
    });
  });

  group('Comida', () {
    test('se elige por la hora del dia', () {
      expect(Comida.segunHora(DateTime(2026, 1, 1, 8)), Comida.desayuno);
      expect(Comida.segunHora(DateTime(2026, 1, 1, 13)), Comida.almuerzo);
      expect(Comida.segunHora(DateTime(2026, 1, 1, 17)), Comida.merienda);
      expect(Comida.segunHora(DateTime(2026, 1, 1, 21)), Comida.cena);
    });
  });

  group('Movimiento', () {
    test('resorte critico llega al destino sin pasarse', () {
      final sim = SpringSimulation(Springs.ui, 0, 1, 0);
      var maximo = 0.0;
      for (var t = 0.0; t < 1; t += 0.005) {
        maximo = sim.x(t) > maximo ? sim.x(t) : maximo;
      }
      expect(maximo, lessThanOrEqualTo(1.0001));
      expect(sim.x(1), closeTo(1, 1e-3));
    });

    test('resorte de impulso rebota un poco', () {
      final sim = SpringSimulation(Springs.momentum, 0, 1, 0);
      var maximo = 0.0;
      for (var t = 0.0; t < 1; t += 0.005) {
        maximo = sim.x(t) > maximo ? sim.x(t) : maximo;
      }
      expect(maximo, greaterThan(1.001));
    });

    test('rubber band nunca supera la dimension', () {
      expect(rubberBand(10000, 300), lessThan(300));
      expect(rubberBand(-50, 300), isNegative);
    });

    test('proyeccion de impulso sigue el signo de la velocidad', () {
      expect(projectMomentum(1000), greaterThan(0));
      expect(projectMomentum(-1000), lessThan(0));
    });
  });

  group('DiarioStore', () {
    late RemotoFalso remoto;
    late DiarioStore store;

    setUp(() async {
      remoto = RemotoFalso();
      store = DiarioStore(remoto);
    });

    test('carga solo los registros de hoy', () async {
      remoto.registros
        ..add(registroDePrueba('ayer', fecha: DateTime.now().subtract(const Duration(days: 1))))
        ..add(registroDePrueba('hoy'));
      await store.cargar();
      expect(store.listo, isTrue);
      expect(store.hoy.map((r) => r.id), ['hoy']);
    });

    test('agrega y elimina en el servidor', () async {
      await store.cargar();
      await store.agregar(registroDePrueba('1'));
      expect(store.totalHoy.kcal, 280);
      expect(remoto.registros, hasLength(1));

      final borrado = await store.eliminar('1');
      expect(borrado?.id, '1');
      expect(store.totalHoy.kcal, 0);
      expect(remoto.registros, isEmpty);
    });

    test('sin conexion revierte el cambio y avisa', () async {
      await store.cargar();
      await store.agregar(registroDePrueba('1'));
      remoto.falla = true;
      final avisos = <String>[];
      final sub = store.errores.listen(avisos.add);

      await store.agregar(registroDePrueba('2'));
      expect(store.hoy.map((r) => r.id), ['1']);

      expect(await store.eliminar('1'), isNull);
      expect(store.hoy.map((r) => r.id), ['1']);

      await Future<void>.delayed(Duration.zero);
      expect(avisos, hasLength(2));
      await sub.cancel();
    });

    test('error al cargar se expone para reintentar', () async {
      remoto.falla = true;
      await store.cargar();
      expect(store.listo, isFalse);
      expect(store.errorCarga, isNotNull);

      remoto.falla = false;
      await store.cargar();
      expect(store.listo, isTrue);
      expect(store.errorCarga, isNull);
    });

    test('agrupa varios cambios de metas en un solo guardado', () async {
      await store.cargar();
      store
        ..actualizarMetas(store.metas.copyWith(kcal: 2050))
        ..actualizarMetas(store.metas.copyWith(kcal: 2100))
        ..actualizarMetas(store.metas.copyWith(kcal: 2150));
      expect(store.metas.kcal, 2150);
      expect(remoto.guardadosDeMetas, 0);

      await store.guardarPendiente();
      expect(remoto.guardadosDeMetas, 1);
      expect(remoto.guardadas?.kcal, 2150);
    });

    test('el agua se carga, se agrupa al guardar y no baja de cero', () async {
      remoto.aguaGuardada[soloDia(DateTime.now())] = 3;
      await store.cargar();
      expect(store.vasosHoy, 3);
      store
        ..cambiarAgua(4)
        ..cambiarAgua(5)
        ..cambiarAgua(-2);
      expect(store.vasosHoy, 0);
      await store.guardarPendiente();
      expect(remoto.guardadosDeAgua, 1);
      expect(remoto.aguaGuardada[soloDia(DateTime.now())], 0);
    });

    test('el peso de hoy sustituye al anterior del mismo día', () async {
      await store.cargar();
      await store.registrarPeso(78.6);
      await store.registrarPeso(78.4, nota: 'en ayunas');
      expect(store.pesos, hasLength(1));
      expect(store.pesos.single.kg, 78.4);
      expect(remoto.pesosGuardados.single.nota, 'en ayunas');
    });

    test('guarda el historial y muestra cualquier día', () async {
      final ayer = DateTime.now().subtract(const Duration(days: 1));
      remoto.registros
        ..add(registroDePrueba('ayer', fecha: ayer))
        ..add(registroDePrueba('hoy'));
      await store.cargar();
      expect(store.historial, hasLength(2));
      expect(store.registrosDe(ayer).map((r) => r.id), ['ayer']);
    });
  });

  group('Estadisticas', () {
    // Semana del diseño: lunes 21 a viernes 25 de septiembre de 2026.
    final hoy = DateTime(2026, 9, 25);
    final kcal = <double>[1850, 2100, 1720, 1950, 1240];
    final historial = [
      for (final (i, k) in kcal.indexed) registroDePrueba('d$i', fecha: DateTime(2026, 9, 21 + i, 13), kcal: k),
      // Días anteriores seguidos para la racha (del 14 al 20).
      for (var d = 14; d <= 20; d++) registroDePrueba('r$d', fecha: DateTime(2026, 9, d, 13)),
    ];
    final e = Estadisticas(historial, hoy: hoy, metas: const Metas());

    test('reproduce los números del diseño', () {
      expect(e.semana.first, DateTime(2026, 9, 21));
      expect(e.semana.last, DateTime(2026, 9, 27));
      // La media no cuenta hoy, que va a medias: (1850+2100+1720+1950)/4.
      expect(e.mediaSemana.kcal, 1905);
      expect(e.diasEnMeta, (enMeta: 4, conRegistro: 5));
      expect(e.racha, 12);
    });

    test('la racha sigue viva si hoy aún no hay registros', () {
      final sinHoy = Estadisticas(historial.where((r) => r.id != 'd4').toList(), hoy: hoy, metas: const Metas());
      expect(sinHoy.racha, 11);
    });

    test('cambio de peso', () {
      expect(
        cambioDePeso([RegistroPeso(fecha: DateTime(2026, 8, 26), kg: 80), RegistroPeso(fecha: hoy, kg: 78.4)]),
        closeTo(-1.6, 1e-9),
      );
      expect(cambioDePeso([RegistroPeso(fecha: hoy, kg: 78.4)]), isNull);
    });
  });
}
