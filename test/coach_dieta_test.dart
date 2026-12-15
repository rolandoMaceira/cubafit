import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/core/unidades.dart';
import 'package:nutricion_app/data/cuenta.dart';
import 'package:nutricion_app/data/datos_repo.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/data/habitos.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/data/servicios.dart';
import 'package:nutricion_app/features/coach/chat_coach_screen.dart';
import 'package:nutricion_app/features/coach/chat_logica.dart';
import 'package:nutricion_app/features/entrenador/ejercicio_screen.dart';
import 'package:nutricion_app/features/entrenador/entrenador_logica.dart';
import 'package:nutricion_app/features/entrenador/entrenador_screen.dart';
import 'package:nutricion_app/features/entrenador/figura_ejercicio.dart';
import 'package:nutricion_app/features/entrenador/guia_ejercicio.dart';
import 'package:nutricion_app/features/escaner/escaner_scope.dart';
import 'package:nutricion_app/features/escaner/servicios_escaner.dart';
import 'package:nutricion_app/features/onboarding/plan.dart';
import 'package:nutricion_app/features/plan_comidas/plan_comidas_logica.dart';
import 'package:nutricion_app/features/plan_comidas/plan_comidas_screen.dart';
import 'package:nutricion_app/features/shell/app_shell.dart';

import 'fakes.dart';

Widget _app(Widget home) => MaterialApp(theme: NeuTheme.light, home: home);

void _grande(WidgetTester tester, {double alto = 3200}) {
  tester.view.physicalSize = Size(800, alto);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

final _banco4 = {
  'platos': [
    for (final (tipo, nombre, g) in [
      ('desayuno', 'Tortilla con pan', 100),
      ('almuerzo', 'Arroz con pollo', 250),
      ('merienda', 'Yogur con fruta', 150),
      ('cena', 'Huevos con viandas', 220),
    ])
      {
        'tipo': tipo,
        'nombre': nombre,
        'preparacion': 'Todo a la plancha.',
        'ingredientes': [
          {'nombre': 'Base $nombre', 'gramos': g, 'kcal': 150, 'proteina': 9, 'carb': 20, 'grasa': 4},
          {'nombre': 'Extra $nombre', 'gramos': 80, 'kcal': 90, 'proteina': 3, 'carb': 12, 'grasa': 3},
        ],
      },
  ],
  'consejos': ['Come despacio.'],
};

void main() {
  group('Guías de ejercicio', () {
    test('cada ejercicio del catálogo tiene guía y todas las figuras caben en el recuadro', () {
      final nombres = <String, Grupo>{};
      for (final dias in [2, 4, 6]) {
        for (final meta in MetaEntreno.values) {
          for (final s in generarRutina(ConfigEntreno(dias: dias, meta: meta, minutos: 75)).sesiones) {
            for (final e in s.ejercicios) {
              nombres[e.nombre] = e.grupo;
            }
          }
        }
      }
      expect(nombres.length, greaterThan(25));
      for (final e in nombres.entries) {
        expect(guias, contains(guiaPara(e.key, e.value).id), reason: e.key);
      }

      final fallos = <String>[];
      for (final g in guias.values) {
        for (final avance in [0.0, 0.25, 0.5, 0.75, 1.0]) {
          final pose = Pose.mezcla(g.escena.inicio, g.escena.fin, avance);
          final esq = Esqueleto(pose, g.escena.tobillo);
          final puntos = {
            'cadera': esq.cadera,
            'rodilla': esq.rodilla,
            'tobillo': esq.tobillo,
            'punta': esq.punta,
            'hombro': esq.hombro,
            'cabeza': esq.cabeza,
            'codo': esq.codo,
            'muñeca': esq.muneca,
          };
          for (final e in puntos.entries) {
            final p = e.value;
            if (!p.dx.isFinite || !p.dy.isFinite || p.dx < -0.3 || p.dx > 1.3 || p.dy < -0.4) {
              fallos.add('${g.id} ${e.key} fuera de la escena en $avance: $p');
            }
          }
          // El cuerpo no atraviesa el suelo.
          for (final e in {'cadera': esq.cadera, 'rodilla': esq.rodilla, 'tobillo': esq.tobillo, 'punta': esq.punta}.entries) {
            if (e.value.dy > 0.95) fallos.add('${g.id} ${e.key} bajo el suelo en $avance: ${e.value.dy}');
          }
        }
        if (g.pasos.length < 3 || g.errores.isEmpty) fallos.add('${g.id} sin explicación suficiente');
      }
      expect(fallos, isEmpty);
    });

    test('reconoce el movimiento por el nombre y, si no, por el grupo', () {
      String id(String n, [Grupo g = Grupo.core]) => guiaPara(n, g).id;
      expect(id('Press de banca con barra'), 'press_pecho');
      expect(id('Press inclinado con mancuernas'), 'press_inclinado');
      expect(id('Sentadilla búlgara'), 'zancada');
      expect(id('Peso muerto rumano'), 'bisagra');
      expect(id('Curl femoral tumbado'), 'curl_femoral');
      expect(id('Extensión en polea (pushdown)'), 'pushdown');
      expect(id('Extensión sobre la cabeza'), 'triceps_cabeza');
      expect(id('Elevación de piernas colgado'), 'elevacion_piernas');
      expect(id('Remo en polea baja'), 'remo_polea');
      expect(id('Curl martillo'), 'curl');
      expect(id('Ejercicio inventado', Grupo.pecho), 'press_pecho');
      expect(id('Ejercicio inventado', Grupo.gluteos), 'hip_thrust');
    });

    testWidgets('la pantalla explica el ejercicio, se pausa y abre un vídeo', (tester) async {
      Uri? abierto;
      await tester.pumpWidget(
        _app(
          EjercicioScreen(
            ejercicio: const EjercicioPlan(
              nombre: 'Sentadilla con barra',
              grupo: Grupo.cuadriceps,
              series: 4,
              reps: '8–10',
              descansoSeg: 90,
              nota: 'Cuida la rodilla izquierda',
            ),
            abrirEnlace: (u) async {
              abierto = u;
              return true;
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Sentadilla con barra'), findsOneWidget);
      expect(find.byType(FiguraEjercicio), findsOneWidget);
      expect(find.text('4 series × 8–10 reps'), findsOneWidget);
      expect(find.textContaining('Cuida la rodilla izquierda'), findsOneWidget);
      expect(find.text('Cómo se hace'), findsOneWidget);
      expect(find.textContaining('Toca para pausar'), findsOneWidget);

      await tester.tap(find.textContaining('Toca para pausar'));
      await tester.pump();
      expect(find.text('Toca para reanudar'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Ver un vídeo del ejercicio'), 300, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Ver un vídeo del ejercicio'));
      await tester.pump();
      expect(abierto?.host, 'www.youtube.com');
      expect(abierto?.queryParameters['search_query'], contains('Sentadilla con barra'));
    });

    testWidgets('tocar un ejercicio de la sesión abre su guía; la casilla solo lo marca', (tester) async {
      _grande(tester, alto: 1800);
      final sesion = generarRutina(const ConfigEntreno()).sesiones.first;
      await tester.pumpWidget(_app(SesionScreen(sesion: sesion, hecha: false, onTerminar: () {})));
      await tester.pump();
      expect(find.text('Ver cómo se hace ›'), findsWidgets);

      await tester.tap(find.textContaining('1. '));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Cómo se hace'), findsOneWidget);
    });
  });

  group('Dieta personalizable', () {
    test('lo que no comes no aparece en ningún plato del plan', () {
      const p = PrefsDieta(evita: {Evita.cerdo, Evita.marisco, Evita.huevo}, disponibilidad: Disponibilidad.variada);
      final plan = planDeComidas(PerfilInicial(), prefs: p);
      for (final d in plan.dias) {
        for (final c in d.comidas) {
          final todo = '${c.nombre} ${c.componentes.map((x) => x.nombre).join(' ')}'.toLowerCase();
          expect(todo, isNot(contains('cerdo')), reason: c.nombre);
          expect(todo, isNot(contains('camarones')), reason: c.nombre);
          expect(todo, isNot(contains('huevo')), reason: c.nombre);
        }
      }
    });

    test('vegetariana: nada de carne ni pescado', () {
      final plan = planDeComidas(PerfilInicial(), prefs: const PrefsDieta(alimentacion: Alimentacion.vegetariana));
      const prohibidos = ['pollo', 'res ', 'cerdo', 'pescado', 'atún', 'camarones', 'picadillo', 'ropa vieja', 'fricasé'];
      for (final d in plan.dias) {
        for (final c in d.comidas) {
          final todo = '${c.nombre} ${c.componentes.map((x) => x.nombre).join(' ')}'.toLowerCase();
          for (final x in prohibidos) {
            expect(todo, isNot(contains(x)), reason: '${c.nombre} contiene $x');
          }
        }
      }
    });

    test('«lo básico» deja fuera lo difícil de conseguir; «de todo» lo permite', () {
      Set<String> nombres(PrefsDieta p) => {
        for (final d in planDeComidas(PerfilInicial(), prefs: p).dias)
          for (final c in d.comidas) ...c.componentes.map((x) => x.nombre),
      };
      final basico = nombres(const PrefsDieta());
      for (final raro in ['Yogur griego natural', 'Atún al natural', 'Camarones', 'Avena en hojuelas', 'Mantequilla de maní']) {
        expect(basico, isNot(contains(raro)));
      }
      final variado = nombres(const PrefsDieta(disponibilidad: Disponibilidad.variada));
      expect(variado.contains('Yogur griego natural') || variado.contains('Avena en hojuelas'), isTrue);
    });

    test('3 y 5 comidas al día reparten las calorías, y las dos meriendas no se repiten', () {
      for (final n in [3, 4, 5]) {
        final plan = planDeComidas(PerfilInicial(), prefs: PrefsDieta(comidasDia: n));
        for (final d in plan.dias) {
          expect(d.comidas, hasLength(n));
          expect(d.kcal, closeTo(plan.metas.kcal, plan.metas.kcal * 0.1), reason: '$n comidas, día ${d.numero}');
        }
      }
      final cinco = planDeComidas(PerfilInicial(), prefs: const PrefsDieta(comidasDia: 5));
      for (final d in cinco.dias) {
        final meriendas = d.comidas.where((c) => c.comida == Comida.merienda).toList();
        expect(meriendas, hasLength(2));
        expect(meriendas[0].nombre, isNot(meriendas[1].nombre));
        expect(meriendas.map((m) => m.etiqueta), ['Media mañana', 'Merienda']);
      }
    });

    test('cambiar un plato solo toca ese hueco', () {
      final base = planDeComidas(PerfilInicial());
      final cambiado = planDeComidas(PerfilInicial(), cambios: const {'1:1': 1});
      expect(cambiado.dias[0].comidas[1].nombre, isNot(base.dias[0].comidas[1].nombre));
      expect(cambiado.dias[0].comidas[0].nombre, base.dias[0].comidas[0].nombre);
      expect(cambiado.dias[1].comidas[1].nombre, base.dias[1].comidas[1].nombre);
    });

    test('con exclusiones imposibles avisa y aun así arma el plan', () {
      const p = PrefsDieta(
        alimentacion: Alimentacion.vegetariana,
        evita: {Evita.huevo, Evita.lacteos, Evita.gluten, Evita.frutosSecos, Evita.legumbres},
      );
      final plan = planDeComidas(PerfilInicial(), prefs: p);
      expect(plan.avisos, isNotEmpty);
      expect(plan.dias, hasLength(7));
      expect(plan.dias.every((d) => d.comidas.length == 4), isTrue);
    });

    test('las preferencias viajan por JSON y lo raro vuelve a lo normal', () {
      const p = PrefsDieta(
        comidasDia: 5,
        alimentacion: Alimentacion.pescetariana,
        evita: {Evita.res, Evita.lacteos},
        disponibilidad: Disponibilidad.variada,
        notas: 'no tengo horno',
      );
      expect(PrefsDieta.fromJson(p.toJson()), p);
      expect(PrefsDieta.fromJson('basura'), const PrefsDieta());
      expect(PrefsDieta.fromJson({'comidas': 99}).comidasDia, 5);
      expect(PrefsDieta.fromJson({'evita': ['res', 'nada']}).evita, {Evita.res});
      expect(p.copyWith(notas: 'otra'), isNot(p));
    });

    test('la descripción para la IA incluye lo que cuenta la persona', () {
      const p = PrefsDieta(evita: {Evita.cerdo}, notas: 'soy alérgico al maní');
      final t = descripcionDietaParaIA(const Metas(kcal: 1900, proteina: 140), Objetivo.perder, p);
      expect(t, contains('1900 kcal'));
      expect(t, contains('cerdo'));
      expect(t, contains('soy alérgico al maní'));
      expect(t, contains('básico'));
    });

    test('un banco de platos de la IA se convierte en un plan que cumple las calorías', () {
      final banco = bancoDesdeJson(_banco4)!;
      expect(banco.esIA, isTrue);
      expect(banco.consejos, ['Come despacio.']);
      final plan = planDeComidas(PerfilInicial(), banco: banco);
      expect(plan.esIA, isTrue);
      expect(plan.consejos.first, 'Come despacio.');
      for (final d in plan.dias) {
        expect(d.comidas.map((c) => c.nombre), ['Tortilla con pan', 'Arroz con pollo', 'Yogur con fruta', 'Huevos con viandas']);
        expect(d.kcal, closeTo(plan.metas.kcal, plan.metas.kcal * 0.1));
      }
      expect(plan.dias.first.comidas.first.preparacion, 'Todo a la plancha.');
      final otra = bancoDesdeJson(bancoAJson(banco))!;
      expect(otra.porTipo.map((k, v) => MapEntry(k, v.length)), banco.porTipo.map((k, v) => MapEntry(k, v.length)));
    });

    test('un banco con pocos tipos de comida sigue dando un plan completo', () {
      final solo = {
        'platos': [
          for (var i = 0; i < 4; i++)
            {
              'tipo': 'almuerzo',
              'nombre': 'Plato $i',
              'ingredientes': [
                {'nombre': 'A$i', 'gramos': 200, 'kcal': 150, 'proteina': 9, 'carb': 20, 'grasa': 4},
                {'nombre': 'B$i', 'gramos': 100, 'kcal': 90, 'proteina': 3, 'carb': 12, 'grasa': 3},
              ],
            },
        ],
      };
      final plan = planDeComidas(PerfilInicial(), banco: bancoDesdeJson(solo));
      expect(plan.dias.every((d) => d.comidas.length == 4), isTrue);
    });

    test('lo que devuelve la IA mal formado se descarta', () {
      expect(bancoDesdeJson('basura'), isNull);
      expect(bancoDesdeJson({'platos': []}), isNull);
      expect(
        bancoDesdeJson({
          'platos': [
            for (var i = 0; i < 5; i++)
              {
                'tipo': 'cena',
                'nombre': 'Solo uno $i',
                'ingredientes': [
                  {'nombre': 'X', 'gramos': 100, 'kcal': 100, 'proteina': 1, 'carb': 1, 'grasa': 1},
                ],
              },
          ],
        }),
        isNull,
      );
    });

    test('medidas caseras', () {
      expect(medidaCasera('Huevo', 100), '2 huevos');
      expect(medidaCasera('Huevo', 50), '1 huevo');
      expect(medidaCasera('Arroz blanco', 160), '1 taza');
      expect(medidaCasera('Arroz blanco', 240), '1½ tazas');
      expect(medidaCasera('Maní', 25), 'un buen puñado');
      expect(medidaCasera('Yuca hervida', 150), isNull);
      expect(medidaCasera('Clara de huevo', 100), isNull);
    });

    testWidgets('el plan enseña 5 comidas, pide la IA y cambia un plato', (tester) async {
      _grande(tester);
      var ia = 0;
      var personalizar = 0;
      (int, int)? cambio;
      await tester.pumpWidget(
        _app(
          PlanComidasScreen(
            perfil: PerfilInicial(),
            hoy: DateTime(2026, 9, 25),
            prefs: const PrefsDieta(comidasDia: 5),
            onArmarConIA: () => ia++,
            onPersonalizar: () => personalizar++,
            onCambiar: (d, p) => cambio = (d, p),
          ),
        ),
      );
      expect(find.text('MEDIA MAÑANA'), findsOneWidget);
      expect(find.text('MERIENDA'), findsOneWidget);
      expect(find.textContaining('5 comidas'), findsOneWidget);
      expect(find.text('Cambiar'), findsNWidgets(5));

      await tester.tap(find.text('Armar con IA'));
      await tester.tap(find.text('Personalizar'));
      await tester.tap(find.text('Cambiar').at(1));
      expect(ia, 1);
      expect(personalizar, 1);
      expect(cambio, (1, 1));
    });

    testWidgets('mientras la IA trabaja avisa y no deja repetir la petición', (tester) async {
      _grande(tester);
      var ia = 0;
      await tester.pumpWidget(
        _app(PlanComidasScreen(perfil: PerfilInicial(), generando: true, onArmarConIA: () => ia++, onPersonalizar: () {})),
      );
      await tester.pump();
      expect(find.textContaining('La IA está pensando'), findsOneWidget);
      await tester.tap(find.text('Personalizar'));
      expect(ia, 0);
    });

    testWidgets('personalizar devuelve lo elegido', (tester) async {
      _grande(tester);
      PrefsDieta? guardadas;
      await tester.pumpWidget(_app(PersonalizarDietaScreen(inicial: const PrefsDieta(), onGuardar: (p) => guardadas = p)));
      await tester.tap(find.text('5'));
      await tester.tap(find.text('Vegetariana'));
      await tester.tap(find.text('Cerdo'));
      await tester.tap(find.text('De todo').last);
      await tester.enterText(find.byType(TextField), 'no tengo horno');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(guardadas?.comidasDia, 5);
      expect(guardadas?.alimentacion, Alimentacion.vegetariana);
      expect(guardadas?.evita, {Evita.cerdo});
      expect(guardadas?.disponibilidad, Disponibilidad.variada);
      expect(guardadas?.notas, 'no tengo horno');
    });
  });

  group('Coach: charla', () {
    test('la charla viaja por JSON y solo guarda los últimos mensajes', () {
      final h = [
        for (var i = 0; i < 70; i++)
          MensajeCoach(esUsuario: i.isEven, texto: 'm$i', hora: DateTime(2026, 10, 15, 8, i % 60)),
      ];
      final json = historialAJson(h);
      expect(json, hasLength(maxMensajesGuardados));
      final de = historialDesdeJson(json);
      expect(de.first.texto, 'm10');
      expect(de.last.texto, 'm69');
      expect(de.last.esUsuario, isFalse);
      expect(historialDesdeJson('basura'), isEmpty);
      expect(historialDesdeJson([1, {'t': 3}, {'t': 'ok', 'u': true, 'h': 5}]).map((m) => m.texto), ['ok']);
    });

    test('el contexto resume metas, lo comido hoy, el entreno y la dieta', () {
      final t = contextoParaCoach(
        nombre: 'Rolando',
        perfil: PerfilInicial(),
        metas: const Metas(kcal: 1900, proteina: 140),
        hoy: const Nutrientes(kcal: 800, proteina: 40),
        registrosHoy: [registroDePrueba('1', comida: Comida.desayuno, nombre: 'Avena', kcal: 420)],
        vasosHoy: 3,
        pesoActualKg: 78.0,
        entreno: const ConfigEntreno(notas: 'me duele la rodilla'),
        sesionesHechas: 2,
        dieta: const PrefsDieta(evita: {Evita.cerdo}),
      );
      expect(t, contains('Rolando'));
      expect(t, contains('1900 kcal'));
      expect(t, contains('800 kcal'));
      expect(t, contains('Avena (420 kcal)'));
      expect(t, contains('3 vasos'));
      expect(t, contains('me duele la rodilla'));
      expect(t, contains('2 sesiones'));
      expect(t, contains('no come cerdo'));
    });

    test('la versión de ejemplo siempre responde algo', () async {
      final r = await const ReconocimientoSimulado(espera: Duration.zero).conversarCoach([
        MensajeCoach(esUsuario: true, texto: '¿Cómo subo la proteína?', hora: DateTime(2026)),
      ], '');
      expect(r.texto, contains('proteína'));
      expect(r.sugerencias, isNotEmpty);
      final d = await const ReconocimientoSimulado(espera: Duration.zero).armarDieta(
        const Metas(),
        Objetivo.perder,
        const PrefsDieta(evita: {Evita.cerdo}),
      );
      expect(d.de(Comida.almuerzo), isNotEmpty);
    });

    testWidgets('la charla vacía ofrece preguntas y las manda', (tester) async {
      String? enviado;
      await tester.pumpWidget(_app(ChatCoachScreen(mensajes: const [], sugerencias: const [], onEnviar: (t) => enviado = t)));
      expect(find.text('¿En qué te ayudo?'), findsOneWidget);
      await tester.tap(find.text(preguntasIniciales[1]));
      expect(enviado, preguntasIniciales[1]);
    });

    testWidgets('muestra las burbujas, las respuestas rápidas y el «escribiendo»', (tester) async {
      final enviados = <String>[];
      final mensajes = [
        MensajeCoach(esUsuario: true, texto: 'Hola coach', hora: DateTime(2026)),
        MensajeCoach(esUsuario: false, texto: 'Hola, ¿cómo te ayudo?', hora: DateTime(2026)),
      ];
      await tester.pumpWidget(
        _app(ChatCoachScreen(mensajes: mensajes, sugerencias: const ['Dame una idea'], onEnviar: enviados.add, onBorrar: () {})),
      );
      expect(find.text('Hola coach'), findsOneWidget);
      expect(find.text('Hola, ¿cómo te ayudo?'), findsOneWidget);
      await tester.tap(find.text('Dame una idea'));
      expect(enviados, ['Dame una idea']);

      await tester.enterText(find.byType(TextField), '  ¿Qué ceno?  ');
      await tester.tap(find.bySemanticsLabel('Enviar'));
      expect(enviados, ['Dame una idea', '¿Qué ceno?']);

      await tester.pumpWidget(
        _app(ChatCoachScreen(mensajes: mensajes, sugerencias: const ['Dame una idea'], escribiendo: true, onEnviar: enviados.add)),
      );
      await tester.pump();
      expect(find.text('Tu coach está escribiendo…'), findsOneWidget);
      expect(find.text('Dame una idea'), findsNothing, reason: 'mientras escribe no se ofrecen respuestas rápidas');
      await tester.enterText(find.byType(TextField), 'otra');
      await tester.tap(find.bySemanticsLabel('Enviar'));
      expect(enviados, hasLength(2), reason: 'no se manda otra pregunta mientras responde');
    });
  });

  group('Datos de la cuenta', () {
    test('la rutina de la IA va a la tabla de datos y se recupera en otra sesión', () async {
      final repo = DatosEnMemoria();
      final auth = AuthFalso();
      const cfg = ConfigEntreno(dias: 3);
      final a = CuentaStore(auth, {'prefs': {'entreno_cfg': cfg.toJson()}}, datos: repo);
      a.setRutinaIA(generarRutina(cfg));
      await Future<void>.delayed(Duration.zero);
      expect(repo.datos, contains('entreno_ia'));
      expect(auth.datos.toString(), isNot(contains('entreno_ia')), reason: 'no va a la metadata del token');

      final b = CuentaStore(auth, {'prefs': {'entreno_cfg': cfg.toJson()}}, datos: repo);
      expect(b.rutinaIA, isNull, reason: 'aún no se cargaron los datos');
      await b.cargarDatos();
      expect(b.rutinaIA?.sesiones, hasLength(3));
    });

    test('lo guardado antes en la metadata se pasa a la tabla y se limpia', () async {
      final repo = DatosEnMemoria();
      final auth = AuthFalso();
      const cfg = ConfigEntreno(dias: 2);
      final vieja = {'cfg': cfg.toJson(), 'rutina': rutinaAJson(generarRutina(cfg))};
      final c = CuentaStore(auth, {'prefs': {'entreno_cfg': cfg.toJson(), 'entreno_ia': vieja}}, datos: repo);
      await c.cargarDatos();
      expect(repo.datos, contains('entreno_ia'));
      expect(c.rutinaIA?.sesiones, hasLength(2));
      expect((auth.datos['prefs'] as Map).containsKey('entreno_ia'), isFalse);
    });

    test('preferencias de dieta, platos de la IA y charla se guardan', () async {
      final repo = DatosEnMemoria();
      final c = CuentaStore(AuthFalso(), null, datos: repo);
      expect(c.prefsDieta, const PrefsDieta());
      c.setPrefsDieta(const PrefsDieta(comidasDia: 3));
      expect(c.prefsDieta.comidasDia, 3);

      expect(c.bancoDietaIA, isNull);
      c.setBancoDietaIA(bancoDesdeJson(_banco4)!);
      expect(c.bancoDietaIA, isNotNull);
      c.setPrefsDieta(const PrefsDieta(comidasDia: 5));
      expect(c.bancoDietaIA, isNull, reason: 'los platos eran para otras preferencias');

      c.cambiarPlatoDieta('2:1');
      c.cambiarPlatoDieta('2:1');
      expect(c.cambiosDieta, {'2:1': 2});
      c.setPrefsDieta(const PrefsDieta(comidasDia: 4));
      await Future<void>.delayed(Duration.zero);
      expect(c.cambiosDieta, isEmpty);

      c.guardarCharlaCoach([MensajeCoach(esUsuario: true, texto: 'hola', hora: DateTime(2026))]);
      expect(c.charlaCoach.single.texto, 'hola');
      c.borrarCharlaCoach();
      expect(c.charlaCoach, isEmpty);
    });
  });

  group('Chat dentro de la app', () {
    testWidgets('desde Inicio se abre la charla, se pregunta y la respuesta se guarda', (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final auth = AuthFalso();
      final store = DiarioStore(RemotoFalso());
      final cuenta = CuentaStore(auth, {'nombre': 'Rolando', 'perfil': PerfilInicial().toJson()});
      final habitos = HabitosStore(HabitosFalso());
      await store.cargar();
      await habitos.cargar();
      await tester.pumpWidget(
        Servicios(
          auth: auth,
          child: EscanerScope(
            reconocimiento: const ReconocimientoSimulado(espera: Duration.zero),
            escaneos: EscaneosEnMemoria(),
            crearCamara: CamaraDemo.new,
            elegirDeGaleria: () async => null,
            child: CuentaScope(
              cuenta: cuenta,
              child: DiarioScope(
                store: store,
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

      await tester.ensureVisible(find.text('Habla con tu coach'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Habla con tu coach'));
      await tester.pumpAndSettle();
      expect(find.text('¿En qué te ayudo?'), findsOneWidget);

      await tester.tap(find.text('¿Qué como en la cena para llegar a mi proteína?'));
      await tester.pumpAndSettle();
      expect(find.text('¿Qué como en la cena para llegar a mi proteína?'), findsOneWidget);
      expect(find.textContaining('Para subir la proteína'), findsOneWidget);
      expect(cuenta.charlaCoach.map((m) => m.esUsuario), [true, false]);
    });
  });
}
