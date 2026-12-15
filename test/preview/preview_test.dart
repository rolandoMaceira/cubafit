// Renderiza cada pantalla a 390 × 844 (@2x) en build/previews/<Nombre>.png
// para compararla con design/referencias/<Nombre>.png.
//
//   flutter test test/preview            (todas)
//   flutter test test/preview --name Main (una)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/neu_theme.dart';
import 'package:nutricion_app/data/demo.dart';
import 'package:nutricion_app/features/auth/iniciar_sesion_screen.dart';
import 'package:nutricion_app/features/auth/recuperar_screen.dart';
import 'package:nutricion_app/features/diario/diario_screen.dart';
import 'package:nutricion_app/features/inicio/inicio_screen.dart';
import 'package:nutricion_app/features/perfil/metas_screen.dart';
import 'package:nutricion_app/features/perfil/perfil_screen.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/features/progreso/peso_screen.dart';
import 'package:nutricion_app/features/progreso/progreso_screen.dart';
import 'package:nutricion_app/features/onboarding/bienvenida_screen.dart';
import 'package:nutricion_app/features/onboarding/crear_cuenta_screen.dart';
import 'package:nutricion_app/features/onboarding/datos_screen.dart';
import 'package:nutricion_app/features/onboarding/objetivo_screen.dart';
import 'package:nutricion_app/features/onboarding/plan.dart';
import 'package:nutricion_app/features/onboarding/plan_screen.dart';
import 'package:nutricion_app/core/unidades.dart';
import 'package:nutricion_app/data/catalogo_repository.dart';
import 'package:nutricion_app/features/calendario/calendario_screen.dart';
import 'package:nutricion_app/features/notificaciones/avisos.dart';
import 'package:nutricion_app/features/notificaciones/notificaciones_screen.dart';
import 'package:nutricion_app/features/perfil/editar_perfil_screen.dart';
import 'package:nutricion_app/features/perfil/unidades_screen.dart';
import 'package:nutricion_app/data/diario_store.dart';
import 'package:nutricion_app/features/buscar/buscar_screen.dart';
import 'package:nutricion_app/features/buscar/crear_alimento_screen.dart';
import 'package:nutricion_app/features/coach/ajuste_metas_screen.dart';
import 'package:nutricion_app/features/coach/coach_logica.dart';
import 'package:nutricion_app/features/coach/coach_screen.dart';
import 'package:nutricion_app/features/escaner/detalle_screen.dart';
import 'package:nutricion_app/features/escaner/escaneo.dart';
import 'package:nutricion_app/features/escaner/escaner_scope.dart';
import 'package:nutricion_app/features/escaner/historial_screen.dart';
import 'package:nutricion_app/features/escaner/ingrediente_screen.dart';
import 'package:nutricion_app/features/escaner/plato_screen.dart';
import 'package:nutricion_app/features/escaner/scanner_screen.dart';
import 'package:nutricion_app/features/escaner/servicios_escaner.dart';
import 'package:nutricion_app/features/entrenador/entrenador_logica.dart';
import 'package:nutricion_app/features/entrenador/entrenador_screen.dart';
import 'package:nutricion_app/features/plan_comidas/plan_comidas_logica.dart';
import 'package:nutricion_app/features/plan_comidas/plan_comidas_screen.dart';
import 'package:nutricion_app/features/coach/chat_coach_screen.dart';
import 'package:nutricion_app/features/coach/chat_logica.dart';
import 'package:nutricion_app/features/entrenador/ejercicio_screen.dart';
import 'package:nutricion_app/features/splash/splash_animado.dart';
import 'package:nutricion_app/widgets/neu/neu_layout.dart';

import '../fakes.dart';

final _platoDemo = EjemplosEscaneo.plato.con(foto: const AssetImage('assets/images/plato.jpg'));

/// El historial del diseño (Historial.dc.html): «hoy» es el 25 de septiembre.
final _historialDemo = [
  _platoDemo.con(fecha: DateTime(2026, 9, 25, 13, 10)),
  EjemplosEscaneo.manzana.con(
    foto: const AssetImage('assets/images/manzana.jpg'),
    fecha: DateTime(2026, 9, 25, 10, 45),
  ),
  EjemplosEscaneo.yogur.con(foto: const AssetImage('assets/images/yogur.jpg'), fecha: DateTime(2026, 9, 24, 9)),
  const ResultadoEscaneo(
    tipo: TipoEscaneo.plato,
    nombre: 'Avena con plátano',
    foto: AssetImage('assets/images/avena.jpg'),
    ingredientes: [
      IngredienteDetectado(
        nombre: 'Avena',
        categoria: 'CEREAL',
        gramos: 60,
        por100g: Nutrientes(kcal: 380, proteina: 13, carb: 60, grasa: 7),
      ),
      IngredienteDetectado(
        nombre: 'Plátano',
        categoria: 'FRUTA',
        gramos: 120,
        por100g: Nutrientes(kcal: 93.3, proteina: 1.1, carb: 23, grasa: 0.3),
      ),
    ],
  ).con(fecha: DateTime(2026, 9, 24, 8)),
  const ResultadoEscaneo(
    tipo: TipoEscaneo.codigo,
    nombre: 'Barrita de proteína',
    foto: AssetImage('assets/images/barrita.jpg'),
    ingredientes: [
      IngredienteDetectado(
        nombre: 'Barrita de proteína',
        categoria: 'SNACK',
        gramos: 45,
        por100g: Nutrientes(kcal: 422.2, proteina: 44, carb: 31, grasa: 13),
      ),
    ],
  ).con(fecha: DateTime(2026, 9, 24, 17)),
];

const _fonts = {
  'Outfit': ['Outfit-500', 'Outfit-600', 'Outfit-700'],
  'DMSans': ['DMSans-400', 'DMSans-500', 'DMSans-600'],
};

Future<void> _loadFonts() async {
  for (final e in _fonts.entries) {
    final loader = FontLoader(e.key);
    for (final f in e.value) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }
}

/// Pantalla con la barra de pestañas flotante encima, como en el diseño.
Widget _conTabs(Widget screen, NeuTab tab) => Builder(
  builder: (context) => Stack(
    children: [
      Positioned.fill(child: screen),
      Positioned(
        left: 16,
        right: 16,
        bottom: NeuInsets.tabBarGap(context),
        child: NeuTabBar(current: tab, onSelect: (_) {}, onScan: () {}),
      ),
    ],
  ),
);

final _pantallas = <String, Widget Function()>{
  'NuevoPlanComidas': () => PlanComidasScreen(
    perfil: PerfilInicial(),
    hoy: DateTime(2026, 9, 25),
    prefs: const PrefsDieta(comidasDia: 5, evita: {Evita.cerdo}),
    onPersonalizar: () {},
    onArmarConIA: () {},
    onCambiar: (_, _) {},
    onCoach: () {},
  ),
  'NuevoPersonalizarDieta': () => PersonalizarDietaScreen(
    inicial: const PrefsDieta(comidasDia: 5, evita: {Evita.cerdo, Evita.marisco}),
    onGuardar: (_) {},
  ),
  'NuevoEjercicioSentadilla': () => Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: const EjercicioScreen(
        ejercicio: EjercicioPlan(
          nombre: 'Sentadilla con barra',
          grupo: Grupo.cuadriceps,
          series: 4,
          reps: '8–10',
          descansoSeg: 90,
          nota: 'Baja hasta donde la rodilla no te moleste.',
        ),
      ),
    ),
  ),
  'NuevoEjercicioPress': () => Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: const EjercicioScreen(
        ejercicio: EjercicioPlan(nombre: 'Press de banca con barra', grupo: Grupo.pecho, series: 3, reps: '8–10', descansoSeg: 120),
      ),
    ),
  ),
  'NuevoChatVacio': () => ChatCoachScreen(mensajes: const [], sugerencias: const [], onEnviar: (_) {}),
  'NuevoChat': () => ChatCoachScreen(
    mensajes: [
      MensajeCoach(esUsuario: true, texto: 'Me faltan 60 g de proteína y solo tengo huevos y frijoles. ¿Qué ceno?', hora: DateTime(2026, 9, 25, 19)),
      MensajeCoach(
        esUsuario: false,
        texto:
            'Haz una tortilla de 4 huevos (unos 24 g) con una taza de frijoles negros (unos 15 g) y arroz. Suma una fruta y llegas a unos 45 g; si te sobra hambre, un huevo duro más.',
        hora: DateTime(2026, 9, 25, 19),
      ),
    ],
    sugerencias: const ['¿Y si no tengo arroz?', 'Dame otra idea'],
    onEnviar: (_) {},
    onBorrar: () {},
  ),
  'NuevoEntrenador': () => EntrenadorScreen(
    rutina: generarRutina(const ConfigEntreno(dias: 4, enfoque: EnfoqueEntreno.piernas)),
    hechas: const {0},
    proteinaDia: 140,
    onConfigurar: () {},
    onAbrirSesion: (_) {},
  ),
  'NuevoEntrenoConfig': () => ConfigurarEntrenoScreen(onCrear: (_) {}),
  'NuevoSesion': () => SesionScreen(
    sesion: generarRutina(const ConfigEntreno(meta: MetaEntreno.grasa)).sesiones.first,
    hecha: false,
    onTerminar: () {},
  ),
  'NuevoSplash': () => const SplashAnimado(),
  'Calendario': () => const CalendarioScreen(),
  'Notificaciones': () => NotificacionesScreen(
    hoy: DateTime(2026, 9, 25, 20),
    leidas: const {'racha', 'peso', 'resumen'},
    onLeer: (_) {},
    onAbrir: (_) {},
    avisos: [
      Aviso(
        id: 'cena',
        tipo: TipoAviso.cena,
        fecha: DateTime(2026, 9, 25, 19, 30),
        titulo: 'Es hora de registrar la cena',
        texto: 'Te quedan 760 kcal para llegar a tu meta de hoy.',
        destino: DestinoAviso.cena,
      ),
      Aviso(
        id: 'proteina',
        tipo: TipoAviso.proteina,
        fecha: DateTime(2026, 9, 25, 16, 5),
        titulo: 'Vas al 59% de tu proteína',
        texto: 'Añade una fuente de proteína en la cena para acercarte a 140 g.',
        destino: DestinoAviso.diario,
      ),
      Aviso(
        id: 'racha',
        tipo: TipoAviso.racha,
        fecha: DateTime(2026, 9, 25, 8),
        titulo: '¡12 días seguidos!',
        texto: 'Llevas casi dos semanas registrando todas tus comidas.',
        destino: DestinoAviso.progreso,
      ),
      Aviso(
        id: 'peso',
        tipo: TipoAviso.peso,
        fecha: DateTime(2026, 9, 24, 7, 40),
        titulo: 'Peso registrado: 78.6 kg',
        texto: '0.3 kg menos que el lunes. ¡Sigue así!',
        destino: DestinoAviso.progreso,
      ),
      Aviso(
        id: 'resumen',
        tipo: TipoAviso.resumen,
        fecha: DateTime(2026, 9, 24, 20),
        titulo: 'Tu resumen semanal está listo',
        texto: 'Media de 1,905 kcal y 4 de 5 días dentro de tu meta.',
        destino: DestinoAviso.progreso,
      ),
    ],
  ),
  'EditarPerfil': () => EditarPerfilScreen(
    nombre: 'Rolando',
    email: '',
    perfil: PerfilInicial(pesoMetaKg: 74),
    pesoActualKg: 78.4,
    metas: Demo.metas,
    avatar: Demo.avatar,
    onGuardar: (_, _) async => null,
  ),
  'Unidades': () => UnidadesScreen(unidades: Unidades.metrico, onGuardar: (_) {}),
  'Buscar': () =>
      BuscarScreen(comida: Comida.cena, fecha: DateTime(2026, 9, 25), seleccionInicial: const {'salmon', 'brocoli'}),
  'CrearAlimento': () => const CrearAlimentoScreen(
    inicial: DatosAlimento(
      nombre: 'Tortilla de patata casera',
      porcionG: 150,
      kcal: 290,
      proteina: 10,
      carb: 24,
      grasa: 17,
    ),
  ),
  'Scanner': () => ScannerScreen(resultadoInicial: _platoDemo),
  'Plato': () => PlatoScreen(resultado: _platoDemo, comida: Comida.cena),
  'Ingrediente': () => IngredienteScreen(ingrediente: EjemplosEscaneo.plato.ingredientes[3], numero: 4, total: 5),
  'Detalle': () => DetalleScreen(resultado: EjemplosEscaneo.manzana, comida: Comida.cena),
  'Historial': () => HistorialScreen(hoy: DateTime(2026, 9, 25)),
  'Diario': () => _conTabs(
    DiarioScreen(data: Demo.diario, onDia: (_) {}, onCalendario: () {}, onAgua: (_) {}, onAnadir: (_) {}),
    NeuTab.diario,
  ),
  'Progreso': () => _conTabs(
    ProgresoScreen(data: Demo.progreso, onRango: (_) {}, onCoach: () {}, onRacha: () {}, onPeso: () {}),
    NeuTab.progreso,
  ),
  'Perfil': () => _conTabs(
    PerfilScreen(
      data: Demo.perfil,
      onEditar: () {},
      onMetas: () {},
      onRecordatorios: (_) {},
      onOscuro: (_) {},
      onRecordatoriosInteligentes: () {},
      onUnidades: () {},
      onCerrarSesion: () {},
    ),
    NeuTab.perfil,
  ),
  'Metas': () => MetasDiariasScreen(metas: Demo.metas, recomendadas: Demo.metas, onGuardar: (_) {}),
  'Coach': () => CoachScreen(
    coach: CoachSemana(
      puntuacion: 8,
      saludo: '¡Buena semana, Rolando!',
      resumen: '4 de 5 días en meta y tu proteína mejoró. Hay 2 cosas que te ayudarían a avanzar más.',
      lunes: DateTime(2026, 9, 21),
      insights: const [
        InsightCoach(
          tipo: TipoInsight.findeCalorias,
          titulo: 'Los fines de semana comes ~400 kcal más',
          cuerpo:
              'Sábado y domingo sueles pasar de 2,300 kcal, sobre todo en la cena. '
              'Planificarla con antelación ayuda mucho.',
          accionTexto: 'Planificar la cena del sábado',
        ),
        InsightCoach(
          tipo: TipoInsight.proteinaMejora,
          titulo: 'Tu proteína subió: 128 g de media',
          cuerpo: '14 g más que la semana pasada. Ya estás al 91 % de tu meta.',
        ),
        InsightCoach(
          tipo: TipoInsight.cenaTarde,
          titulo: 'Cenaste tarde 3 días',
          cuerpo: 'Después de las 22:00 comes porciones más grandes. Intenta cenar antes de las 21:30.',
        ),
        InsightCoach(
          tipo: TipoInsight.pesoEstancado,
          titulo: 'Tu peso lleva 3 semanas casi igual',
          cuerpo: 'Has bajado solo 0.2 kg desde el 4 de septiembre. Podemos ajustar tus metas.',
          accionTexto: 'Revisar ajuste de metas',
        ),
      ],
      retos: const [
        RetoCoach(id: 'finde', texto: 'Registrar todas las comidas del fin de semana'),
        RetoCoach(id: 'verdura', texto: 'Añadir verdura en la cena 5 días'),
        RetoCoach(id: 'agua', texto: 'Beber 2 L de agua al día'),
      ],
    ),
    retosHechos: const {'finde'},
    onAlternarReto: (_) {},
    onQueCeno: () {},
    onAjusteMetas: () {},
    onListaCompra: () {},
  ),
  'AjusteMetas': () => AjusteMetasScreen(
    metasActuales: Demo.metas,
    pesos: [
      RegistroPeso(fecha: DateTime(2026, 9, 4), kg: 78.6),
      RegistroPeso(fecha: DateTime(2026, 9, 9), kg: 78.5),
      RegistroPeso(fecha: DateTime(2026, 9, 13), kg: 78.6),
      RegistroPeso(fecha: DateTime(2026, 9, 17), kg: 78.5),
      RegistroPeso(fecha: DateTime(2026, 9, 21), kg: 78.4),
      RegistroPeso(fecha: DateTime(2026, 9, 25), kg: 78.4),
    ],
    kgSemanaEsperado: -0.35,
    diasEnMeta: 12,
    diasConRegistro: 15,
    onAplicar: (_) {},
  ),
  'Peso': () => PesoScreen(
    hoy: DateTime(2026, 9, 25),
    inicialKg: 78.4,
    recientes: [
      RegistroPeso(fecha: DateTime(2026, 9, 24), kg: 78.6),
      RegistroPeso(fecha: DateTime(2026, 9, 21), kg: 78.9),
      RegistroPeso(fecha: DateTime(2026, 9, 18), kg: 79.1),
    ],
    onGuardar: (_, _) {},
  ),
  'MainOscuro': () => _conTabs(
    InicioScreen(
      data: Demo.inicio,
      onNotificaciones: () {},
      onAgua: (_) {},
      onAyuno: () {},
      onVerDiario: () {},
      onQueCeno: () {},
      onAnadirCena: () {},
    ),
    NeuTab.inicio,
  ),
  'Bienvenida': () => const BienvenidaScreen(),
  'Datos': () => DatosScreen(perfil: PerfilInicial()),
  'Objetivo': () => ObjetivoScreen(perfil: PerfilInicial()),
  'Plan': () => PlanScreen(perfil: PerfilInicial(), hoy: DateTime(2026, 9, 25)),
  'CrearCuenta': () => CrearCuentaScreen(perfil: PerfilInicial()),
  'IniciarSesion': () => const IniciarSesionScreen(),
  'Recuperar': () => const RecuperarScreen(),
  'Main': () => _conTabs(
    InicioScreen(
      data: Demo.inicio,
      onNotificaciones: () {},
      onAgua: (_) {},
      onAyuno: () {},
      onVerDiario: () {},
      onQueCeno: () {},
      onAnadirCena: () {},
    ),
    NeuTab.inicio,
  ),
};

/// El diario del diseño: «hoy» es el viernes 25 de septiembre de 2026.
/// Septiembre como en Calendario.dc.html y los «recientes» de Buscar.
Future<DiarioStore> _storeDemo(WidgetTester tester) async {
  final remoto = RemotoFalso();
  const porEncima = {6: 2240.0, 13: 2310.0, 22: 2100.0};
  for (var d = 1; d <= 24; d++) {
    if (d == 8) continue; // Sin registro.
    remoto.registros.add(
      Registro(
        id: 'sep$d',
        alimentoId: 'historico',
        nombre: 'Día $d',
        gramos: 900,
        nutrientes: Nutrientes(kcal: porEncima[d] ?? 1700 + ((d + 7) * 137) % 280),
        fecha: DateTime(2026, 9, d, 13),
        comida: Comida.almuerzo,
      ),
    );
  }
  // Hoy: 1,240 kcal repartidas en los recientes de Buscar (el último, primero).
  for (final (i, id) in ['manzana', 'yogur', 'arroz', 'pollo', 'brocoli', 'salmon'].indexed) {
    remoto.registros.add(
      Registro(
        id: 'r$i',
        alimentoId: id,
        nombre: id,
        gramos: 100,
        nutrientes: Nutrientes(kcal: i == 0 ? 240 : 200),
        fecha: DateTime(2026, 9, 25, 8 + i),
        comida: Comida.almuerzo,
      ),
    );
  }
  final store = DiarioStore(remoto, reloj: () => DateTime(2026, 9, 25, 20));
  await tester.runAsync(store.cargar);
  return store;
}

Future<void> _capturar(WidgetTester tester, String nombre, Widget screen, {bool dark = false}) async {
  final key = GlobalKey();
  final store = await _storeDemo(tester);
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: EscanerScope(
        reconocimiento: const ReconocimientoSimulado(),
        escaneos: EscaneosEnMemoria(_historialDemo),
        crearCamara: CamaraDemo.new,
        elegirDeGaleria: () async => null,
        child: CatalogoScope(
          repo: CatalogoFalso(),
          child: DiarioScope(
            store: store,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? NeuTheme.dark : NeuTheme.light,
              home: Scaffold(body: screen),
            ),
          ),
        ),
      ),
    ),
  );
  // Imágenes y SVG se decodifican fuera del reloj falso del test.
  final ctx = key.currentContext!;
  await tester.runAsync(() async {
    for (final a in Directory('assets/images').listSync().whereType<File>()) {
      if (!ctx.mounted) break;
      await precacheImage(AssetImage('assets/images/${a.uri.pathSegments.last}'), ctx);
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final out = File('build/previews/$nombre.png')..createSync(recursive: true);
    await out.writeAsBytes(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadFonts);

  for (final e in _pantallas.entries) {
    testWidgets(e.key, (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      // flutter_test pinta las sombras sin desenfoque salvo que se pida,
      // y exige dejar la variable como estaba al acabar.
      debugDisableShadows = false;
      try {
        await _capturar(tester, e.key, e.value(), dark: e.key.endsWith('Oscuro'));
      } finally {
        debugDisableShadows = true;
      }
    });
  }
}
