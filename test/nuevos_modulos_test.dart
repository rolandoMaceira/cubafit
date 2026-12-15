import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/features/entrenador/entrenador_logica.dart';
import 'package:nutricion_app/features/entrenador/entrenador_screen.dart';
import 'package:nutricion_app/features/onboarding/plan.dart';
import 'package:nutricion_app/features/plan_comidas/plan_comidas_logica.dart';
import 'package:nutricion_app/features/plan_comidas/plan_comidas_screen.dart';
import 'package:nutricion_app/features/splash/splash_animado.dart';

Widget _app(Widget home) => MaterialApp(theme: NeuTheme.light, home: home);

void main() {
  group('Plan de comidas', () {
    test('cada día ronda las calorías de la meta y no repite platos seguidos', () {
      final plan = planDeComidas(PerfilInicial());
      expect(plan.dias, hasLength(7));
      for (final d in plan.dias) {
        expect(d.comidas, hasLength(4));
        expect(d.kcal, closeTo(plan.metas.kcal, plan.metas.kcal * 0.08));
      }
      final almuerzos = plan.dias.map((d) => d.comidas[1].nombre).toList();
      for (var i = 1; i < almuerzos.length; i++) {
        expect(almuerzos[i], isNot(almuerzos[i - 1]));
      }
    });

    test('ganar músculo come más que perder grasa', () {
      final perder = planDeComidas(PerfilInicial(objetivo: Objetivo.perder)).dias.first.kcal;
      final ganar = planDeComidas(PerfilInicial(objetivo: Objetivo.ganar)).dias.first.kcal;
      expect(ganar, greaterThan(perder));
    });

    test('hitos: terminan en el peso meta y bajan al perder', () {
      final perfil = PerfilInicial();
      final hitos = hitosDePeso(perfil);
      expect(hitos.last.kg, perfil.plan.pesoMeta);
      expect(hitos.last.semana, perfil.plan.semanas.ceil());
      expect(hitos.map((h) => h.kg).toList(), orderedEquals(hitos.map((h) => h.kg).toList()..sort((a, b) => b.compareTo(a))));
    });

    test('mantener no tiene hitos', () {
      expect(hitosDePeso(PerfilInicial(objetivo: Objetivo.mantener)), isEmpty);
    });

    testWidgets('la pantalla muestra el camino y cambia de día', (tester) async {
      await tester.pumpWidget(_app(PlanComidasScreen(perfil: PerfilInicial(), hoy: DateTime(2026, 9, 25))));
      expect(find.text('Tu plan de comidas'), findsOneWidget);
      expect(find.text('78.4 → 74.0 kg'), findsOneWidget);
      expect(find.text('Un día de comidas'), findsOneWidget);
      await tester.tap(find.text('Día 2'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('Entrenador', () {
    test('genera tantas sesiones como días, cada una con ejercicios', () {
      for (final dias in [2, 3, 4, 5, 6]) {
        final r = generarRutina(ConfigEntreno(dias: dias));
        expect(r.sesiones, hasLength(dias));
        expect(r.sesiones.map((s) => s.diaSemana).toSet(), hasLength(dias));
        for (final s in r.sesiones) {
          expect(s.ejercicios, isNotEmpty);
        }
      }
    });

    test('quemar grasa: descansos cortos y cardio; fuerza: pocas reps y descanso largo', () {
      final grasa = generarRutina(const ConfigEntreno(meta: MetaEntreno.grasa));
      expect(grasa.sesiones.every((s) => s.cardio != null), isTrue);
      expect(grasa.sesiones.first.ejercicios.every((e) => e.descansoSeg <= 45), isTrue);

      final fuerza = generarRutina(const ConfigEntreno(meta: MetaEntreno.fuerza, nivel: NivelEntreno.intermedio));
      final primero = fuerza.sesiones.first.ejercicios.first;
      expect(primero.reps, '3–5');
      expect(primero.descansoSeg, greaterThanOrEqualTo(150));
      expect(fuerza.sesiones.every((s) => s.cardio == null), isTrue);
    });

    test('el enfoque añade series a esa zona', () {
      const base = ConfigEntreno(dias: 4, nivel: NivelEntreno.intermedio);
      int seriesDe(ConfigEntreno c, Grupo g) =>
          generarRutina(c).sesiones.expand((s) => s.ejercicios).where((e) => e.grupo == g).fold(0, (a, e) => a + e.series);
      expect(
        seriesDe(base.copyWith(enfoque: EnfoqueEntreno.piernas), Grupo.gluteos),
        greaterThan(seriesDe(base, Grupo.gluteos)),
      );
    });

    test('más tiempo por sesión, más ejercicios', () {
      int n(int min) => generarRutina(ConfigEntreno(minutos: min)).sesiones.first.ejercicios.length;
      expect(n(75), greaterThan(n(45)));
    });

    test('la misma configuración da la misma rutina y viaja por JSON', () {
      const cfg = ConfigEntreno(dias: 5, meta: MetaEntreno.fuerza, enfoque: EnfoqueEntreno.brazos, minutos: 75);
      expect(ConfigEntreno.fromJson(cfg.toJson()), cfg);
      final a = generarRutina(cfg).sesiones.map((s) => s.ejercicios.map((e) => e.nombre).join()).join();
      final b = generarRutina(ConfigEntreno.fromJson(cfg.toJson())).sesiones.map((s) => s.ejercicios.map((e) => e.nombre).join()).join();
      expect(a, b);
      expect(ConfigEntreno.fromJson('basura'), const ConfigEntreno());
      expect(ConfigEntreno.fromJson({'dias': 99}).dias, 6);
    });

    test('lee la rutina que devuelve la IA y la guarda en el mismo formato', () {
      const cfg = ConfigEntreno(dias: 2, notas: 'me duele el hombro');
      final json = {
        'titulo': 'Cuerpo completo sin hombro',
        'sesiones': [
          {
            'nombre': 'Full A',
            'cardio': '10 min bici',
            'ejercicios': [
              {'nombre': 'Prensa', 'grupo': 'cuadriceps', 'series': 4, 'reps': '8-10', 'descanso_seg': 90, 'nota': 'Pies altos'},
              {'nombre': 'Algo raro', 'grupo': 'inventado', 'series': 99, 'reps': 12, 'descanso_seg': 5},
            ],
          },
          {'nombre': 'vacía', 'ejercicios': []},
          {'nombre': 'Full B', 'ejercicios': [{'nombre': 'Remo', 'grupo': 'espalda', 'series': 3, 'reps': '10', 'descanso_seg': 60}]},
        ],
        'consejos': ['Evita el press militar', 7],
      };
      final r = rutinaDesdeJson(cfg, json)!;
      expect(r.esIA, isTrue);
      expect(r.nombreSplit, 'Cuerpo completo sin hombro');
      expect(r.sesiones.map((s) => s.nombre), ['Full A', 'Full B']);
      expect(r.sesiones.first.cardio, '10 min bici');
      expect(r.sesiones.first.ejercicios[0].nota, 'Pies altos');
      expect(r.sesiones.first.ejercicios[1].grupo, Grupo.core);
      expect(r.sesiones.first.ejercicios[1].series, 8);
      expect(r.sesiones.first.ejercicios[1].descansoSeg, 20);
      expect(r.consejos, ['Evita el press militar']);
      final otra = rutinaDesdeJson(cfg, rutinaAJson(r))!;
      expect(otra.sesiones.map((s) => s.titulo), r.sesiones.map((s) => s.titulo));
      expect(rutinaDesdeJson(cfg, {'sesiones': []}), isNull);
      expect(rutinaDesdeJson(cfg, 'basura'), isNull);
    });

    test('las notas viajan a la IA y cambian la configuración', () {
      const cfg = ConfigEntreno(notas: 'solo tengo mancuernas');
      expect(descripcionParaIA(cfg, pesoKg: 80, edad: 30), contains('solo tengo mancuernas'));
      expect(cfg, isNot(const ConfigEntreno()));
      expect(ConfigEntreno.fromJson(cfg.toJson()).notas, 'solo tengo mancuernas');
    });

    test('dos sesiones del mismo tipo no son idénticas', () {
      final r = generarRutina(const ConfigEntreno(dias: 4));
      String firma(SesionPlan s) => s.ejercicios.map((e) => e.nombre).join('|');
      expect(firma(r.sesiones[0]), isNot(firma(r.sesiones[2])));
    });

    testWidgets('el cuestionario devuelve lo elegido', (tester) async {
      ConfigEntreno? creada;
      await tester.pumpWidget(_app(ConfigurarEntrenoScreen(onCrear: (c) => creada = c)));
      await tester.tap(find.text('5'));
      await tester.tap(find.text('Quemar grasa'));
      await tester.pump();
      await tester.tap(find.text('Crear mi rutina'));
      await tester.pump();
      expect(creada?.dias, 5);
      expect(creada?.meta, MetaEntreno.grasa);
    });

    testWidgets('la rutina muestra la semana y abre una sesión', (tester) async {
      SesionPlan? abierta;
      await tester.pumpWidget(
        _app(
          EntrenadorScreen(
            rutina: generarRutina(const ConfigEntreno(dias: 3)),
            hechas: const {0},
            proteinaDia: 140,
            onConfigurar: () {},
            onAbrirSesion: (s) => abierta = s,
          ),
        ),
      );
      expect(find.text('1/3'), findsOneWidget);
      expect(find.textContaining('Día 2'), findsOneWidget);
      await tester.tap(find.textContaining('Día 2'));
      expect(abierta?.indice, 1);
    });

    testWidgets('terminar una sesión avisa y vuelve', (tester) async {
      var hecho = false;
      final s = generarRutina(const ConfigEntreno()).sesiones.first;
      await tester.pumpWidget(_app(Builder(builder: (ctx) => Scaffold(body: TextButton(
        onPressed: () => Navigator.of(ctx).push(MaterialPageRoute<void>(
          builder: (_) => SesionScreen(sesion: s, hecha: false, onTerminar: () => hecho = true),
        )),
        child: const Text('abrir'),
      )))));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terminar entrenamiento'));
      await tester.pumpAndSettle();
      expect(hecho, isTrue);
      expect(find.text('abrir'), findsOneWidget);
    });
  });

  group('Splash animado', () {
    testWidgets('anima, muestra el nombre y entrega la app al terminar', (tester) async {
      var iniciada = false;
      await tester.pumpWidget(
        ArranqueApp(
          iniciar: () async => iniciada = true,
          construir: (_) => const MaterialApp(home: Text('LA APP')),
          minimo: const Duration(milliseconds: 2800),
        ),
      );
      expect(find.byType(SplashAnimado), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2700));
      expect(find.text('Cuba Fit'), findsOneWidget);
      expect(find.text('LA APP'), findsNothing);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(iniciada, isTrue);
      expect(find.text('LA APP'), findsOneWidget);
    });
  });
}
