import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/fechas.dart';
import '../../data/auth_service.dart';
import '../../data/catalogo_repository.dart';
import '../../data/cuenta.dart';
import '../../data/diario_store.dart';
import '../../data/habitos.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../ayuno/ayuno_logica.dart';
import '../ayuno/ayuno_screen.dart';
import '../buscar/buscar_screen.dart';
import '../calendario/calendario_screen.dart';
import '../carta/carta_screen.dart';
import '../coach/ajuste_metas_logica.dart';
import '../coach/ajuste_metas_screen.dart';
import '../coach/chat_coach_screen.dart';
import '../coach/chat_logica.dart';
import '../coach/coach_screen.dart';
import '../coach/lista_compra_screen.dart';
import '../legal/legal_screen.dart';
import '../notificaciones/avisos.dart';
import '../notificaciones/notificaciones_screen.dart';
import '../perfil/eliminar_cuenta_dialog.dart';
import '../perfil/editar_perfil_screen.dart';
import '../perfil/unidades_screen.dart';
import '../diario/diario_screen.dart';
import '../entrenador/entrenador_logica.dart';
import '../entrenador/entrenador_screen.dart';
import '../escaner/escaner_scope.dart';
import '../escaner/scanner_screen.dart';
import '../escaner/servicios_escaner.dart' show ReconocimientoFallo;
import '../plan_comidas/plan_comidas_screen.dart';
import '../inicio/inicio_screen.dart';
import '../onboarding/onboarding_widgets.dart';
import '../onboarding/plan.dart' show Objetivo;
import '../perfil/metas_screen.dart';
import '../perfil/perfil_screen.dart';
import '../progreso/peso_screen.dart';
import '../progreso/progreso_screen.dart';
import '../que_ceno/ideas.dart';
import '../que_ceno/que_ceno_screen.dart';
import '../racha/racha_logica.dart';
import '../racha/racha_screen.dart';
import '../recordatorios/horarios.dart';
import '../recordatorios/recordatorios_screen.dart';
import '../retos/retos_catalogo.dart';
import '../retos/retos_screen.dart';
import 'vistas.dart';

/// Las cuatro pestañas con la barra flotante y el botón de escanear.
/// Las pantallas internas se abren a pantalla completa (sin la barra),
/// como en el diseño.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  NeuTab _tab = NeuTab.inicio;
  DateTime? _diaDiario;
  RangoProgreso _rango = RangoProgreso.semana;

  StreamSubscription<String>? _errores;
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    // Si la app pasa la noche abierta, al volver empieza el día nuevo.
    _ciclo = AppLifecycleListener(onResume: () => DiarioScope.read(context).refrescarSiCambioElDia());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _errores ??= DiarioScope.read(context).errores.listen((msg) {
      if (mounted) avisar(context, msg);
    });
  }

  @override
  void dispose() {
    _errores?.cancel();
    _ciclo.dispose();
    super.dispose();
  }

  Future<T?> _abrir<T>(Widget pantalla) =>
      Navigator.of(context).push<T>(CupertinoPageRoute<T>(builder: (_) => pantalla));


  void _escanear() => _abrir<void>(const ScannerScreen());

  void _buscar(Comida comida) => _abrir<void>(BuscarScreen(comida: comida));

  Future<void> _eliminar(ItemDiario item) async {
    final store = DiarioScope.read(context);
    final borrado = await store.eliminar(item.id!);
    if (borrado == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${borrado.nombre} eliminado'),
          action: SnackBarAction(label: 'Deshacer', onPressed: () => store.agregar(borrado)),
        ),
      );
  }

  void _abrirMetas() {
    final store = DiarioScope.read(context);
    final cuenta = CuentaScope.read(context);
    _abrir<void>(
      MetasDiariasScreen(
        metas: store.metas,
        recomendadas: cuenta.perfilOPorDefecto.plan.metas,
        onGuardar: store.actualizarMetas,
      ),
    );
  }

  void _abrirPeso() {
    final store = DiarioScope.read(context);
    final cuenta = CuentaScope.read(context);
    _abrir<void>(
      PesoScreen(
        hoy: store.dia,
        inicialKg: pesoActual(store, cuenta),
        recientes: store.pesos.where((p) => p.fecha.isBefore(store.dia)).toList().reversed.toList(),
        onGuardar: (kg, nota) => store.registrarPeso(kg, nota: nota),
      ),
    );
  }

  Future<void> _abrirCalendario() async {
    final dia = await _abrir<DateTime>(CalendarioScreen(seleccionInicial: _diaDiario));
    if (dia != null && mounted) {
      setState(() {
        _diaDiario = dia;
        _tab = NeuTab.diario;
      });
    }
  }

  void _abrirNotificaciones() => _abrir<void>(
    // Se reconstruye con la cuenta para que «leído» se vea al instante.
    Builder(
      builder: (context) {
        final store = DiarioScope.of(context);
        final cuenta = CuentaScope.of(context);
        final ahora = DateTime.now();
        return NotificacionesScreen(
          avisos: generarAvisos(
            historial: store.historial,
            pesos: store.pesos,
            metas: store.metas,
            ahora: ahora,
            unidades: cuenta.unidades,
          ),
          leidas: cuenta.leidas,
          hoy: ahora,
          onLeer: cuenta.marcarLeidas,
          onAbrir: (a) {
            Navigator.of(context).pop();
            switch (a.destino) {
              case DestinoAviso.cena:
                _buscar(Comida.cena);
              case DestinoAviso.diario:
                setState(() {
                  _diaDiario = null;
                  _tab = NeuTab.diario;
                });
              case DestinoAviso.progreso:
                setState(() => _tab = NeuTab.progreso);
            }
          },
        );
      },
    ),
  );

  void _abrirEditarPerfil() {
    final store = DiarioScope.read(context);
    final cuenta = CuentaScope.read(context);
    _abrir<void>(
      Builder(
        builder: (ctx) => EditarPerfilScreen(
          avatar: CuentaScope.of(ctx).avatarUrl,
          nombre: cuenta.nombre,
          email: cuenta.email ?? '',
          perfil: cuenta.perfilOPorDefecto,
          pesoActualKg: pesoActual(store, cuenta),
          metas: store.metas,
          onFoto: () => _cambiarFoto(cuenta),
          onGuardar: (cambios, nuevasMetas) async {
            try {
              await cuenta.guardarPerfil(nombre: cambios.nombre, perfil: cambios.perfil);
              if (cambios.pesoCambiado) await store.registrarPeso(cambios.perfil.pesoKg);
              if (nuevasMetas != null) store.actualizarMetas(nuevasMetas);
              if (cambios.email != (cuenta.email ?? '')) {
                await cuenta.cambiarCorreo(cambios.email);
                if (mounted) avisar(context, 'Te enviamos un enlace a ${cambios.email} para confirmar el cambio.');
              }
              return null;
            } on AuthFallo catch (e) {
              return e.mensaje;
            }
          },
        ),
      ),
    );
  }

  Future<void> _cambiarFoto(CuentaStore cuenta) async {
    try {
      final foto = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (foto == null) return;
      await cuenta.cambiarAvatar(await foto.readAsBytes());
      if (mounted) avisar(context, 'Foto actualizada.');
    } on AuthFallo catch (e) {
      if (mounted) avisar(context, e.mensaje);
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo abrir la galería.');
    }
  }

  void _abrirCoach() => _abrir<void>(
    Builder(
      builder: (context) {
        final coach = coachDesde(DiarioScope.of(context), CuentaScope.of(context));
        final cuenta = CuentaScope.of(context);
        final prefijo = 'reto:${claveFecha(coach.lunes)}:';
        return CoachScreen(
          coach: coach,
          retosHechos: {
            for (final r in coach.retos)
              if (cuenta.marcados.contains('$prefijo${r.id}')) r.id,
          },
          onAlternarReto: (id) => cuenta.alternarMarcado('$prefijo$id'),
          onQueCeno: _abrirQueCeno,
          onAjusteMetas: _abrirAjusteMetas,
          onListaCompra: () => _abrir<void>(ListaCompraScreen(semana: coach.lunes)),
          onPlanComidas: _abrirPlanComidas,
          onEntrenador: _abrirEntrenador,
          onChat: _abrirChatCoach,
        );
      },
    ),
  );

  void _abrirChatCoach() => _abrir<void>(const _ChatCoachRoute());

  void _abrirPlanComidas() => _abrir<void>(_PlanComidasRoute(abrir: _abrir, onCoach: _abrirChatCoach));

  /// Si aún no hay rutina se pide primero el cuestionario; después queda guardada.
  void _abrirEntrenador() {
    final cuenta = CuentaScope.read(context);
    if (cuenta.configEntreno == null) {
      _abrir<void>(
        ConfigurarEntrenoScreen(
          onCrear: (cfg) {
            cuenta.setConfigEntreno(cfg);
            // Tras crearla se enseña la rutina, en vez de volver a donde estaba.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _abrirRutina();
            });
          },
        ),
      );
    } else {
      _abrirRutina();
    }
  }

  void _abrirRutina() => _abrir<void>(_EntrenadorRoute(abrir: _abrir));

  void _abrirQueCeno() => _abrir<void>(_QueCenoRoute(onCarta: _abrirCarta, onAnadir: _anadirIdeaCena));

  void _abrirCarta() => _abrir<void>(CartaEntradaScreen(queda: quedaDelDia(DiarioScope.read(context)), comida: Comida.cena));

  void _anadirIdeaCena(IdeaCena idea) {
    final store = DiarioScope.read(context);
    final ahora = DateTime.now();
    for (final c in idea.componentes) {
      store.agregar(
        Registro(
          id: const Uuid().v4(),
          alimentoId: c.alimentoId,
          nombre: c.nombre,
          gramos: c.gramos,
          nutrientes: c.nutrientes,
          fecha: ahora,
          comida: Comida.cena,
        ),
      );
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${idea.nombre} se añadió a la cena.')));
  }

  void _abrirRacha() => _abrir<void>(
    Builder(
      builder: (context) {
        final store = DiarioScope.of(context);
        final cuenta = CuentaScope.of(context);
        return RachaScreen(
          racha: RachaFlexible(store.historial, hoy: store.dia, automatico: cuenta.comodinAutomatico),
          automatico: cuenta.comodinAutomatico,
          onAutomatico: cuenta.setComodinAutomatico,
          onRetos: _abrirRetos,
        );
      },
    ),
  );

  void _abrirRetos() => _abrir<void>(
    Builder(
      builder: (context) {
        final store = DiarioScope.of(context);
        final habitos = HabitosScope.of(context);
        return RetosScreen(
          hoy: store.dia,
          misRetos: habitos.retos,
          insignias: calcularInsignias(
            historial: store.historial,
            pesos: store.pesos,
            retos: habitos.retos,
            vasosHoy: store.vasosHoy,
            hoy: store.dia,
          ),
          onUnirse: habitos.unirse,
          onSalir: habitos.salir,
          onMarcarHoy: habitos.marcarHoy,
        );
      },
    ),
  );

  void _abrirAyuno() => _abrir<void>(
    Builder(
      builder: (context) {
        final habitos = HabitosScope.of(context);
        final cuenta = CuentaScope.of(context);
        return AyunoScreen(
          estado: EstadoAyuno(habitos.ayunos, ahora: DateTime.now(), planHoras: cuenta.planAyuno),
          onPlan: cuenta.setPlanAyuno,
          onEmpezar: () => habitos.empezarAyuno(cuenta.planAyuno),
          onTerminar: habitos.terminarAyuno,
        );
      },
    ),
  );

  void _abrirAjusteMetas() {
    final store = DiarioScope.read(context);
    final cuenta = CuentaScope.read(context);
    final perfil = cuenta.perfilOPorDefecto;
    final desde21 = soloDia(store.dia).subtract(const Duration(days: 21));
    final pesos = store.pesos.where((p) => !p.fecha.isBefore(desde21)).toList()
      ..sort((a, b) => a.fecha.compareTo(b.fecha));
    final dias = diasEnMetaUltimos(historial: store.historial, metas: store.metas, hoy: store.dia);
    final kgSemana = switch (perfil.objetivo) {
      Objetivo.perder => -perfil.ritmo.kgSemana,
      Objetivo.ganar => 0.25,
      Objetivo.mantener => 0.0,
    };
    _abrir<void>(
      AjusteMetasScreen(
        metasActuales: store.metas,
        pesos: pesos,
        kgSemanaEsperado: kgSemana,
        diasEnMeta: dias.enMeta,
        diasConRegistro: dias.conRegistro,
        onAplicar: (m) {
          store.actualizarMetas(m);
          Navigator.of(context).popUntil((r) => r.isFirst);
          setState(() => _tab = NeuTab.progreso);
        },
      ),
    );
  }

  void _abrirUnidades() {
    final cuenta = CuentaScope.read(context);
    _abrir<void>(UnidadesScreen(unidades: cuenta.unidades, onGuardar: cuenta.setUnidades));
  }

  void _abrirRecordatorios() {
    final store = DiarioScope.read(context);
    _abrir<void>(
      Builder(
        builder: (context) {
          final cuenta = CuentaScope.of(context);
          return RecordatoriosScreen(
            config: ConfigRecordatorios.fromJson(cuenta.recordatoriosJson),
            horario: HorarioHabitual(store.historial, hoy: store.dia),
            onCambiar: (cfg) => cuenta.setRecordatoriosJson(cfg.toJson()),
          );
        },
      ),
    );
  }

  Future<void> _eliminarCuenta() async {
    final cuenta = CuentaScope.read(context);
    if (!await confirmarEliminarCuenta(context) || !mounted) return;
    try {
      // Al borrarse la sesión, la app vuelve sola a la bienvenida.
      await cuenta.eliminarCuenta();
    } on AuthFallo catch (e) {
      if (mounted) avisar(context, e.mensaje);
    }
  }

  Future<void> _cerrarSesion() async {
    await DiarioScope.read(context).guardarPendiente();
    if (!mounted) return;
    try {
      await CuentaScope.read(context).cerrarSesion();
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo cerrar la sesión. Revisa tu conexión.');
    }
  }

  Widget _pagina(DiarioStore store, CuentaStore cuenta) => switch (_tab) {
    NeuTab.inicio => InicioScreen(
      data: inicioDesde(store, cuenta, habitos: HabitosScope.of(context)),
      onNotificaciones: _abrirNotificaciones,
      onAgua: store.cambiarAgua,
      onVerDiario: () => setState(() => _tab = NeuTab.diario),
      onQueCeno: _abrirQueCeno,
      onAnadirCena: _escanear,
      onAyuno: _abrirAyuno,
      onPlanComidas: _abrirPlanComidas,
      onEntrenador: _abrirEntrenador,
      onChat: _abrirChatCoach,
    ),
    NeuTab.diario => DiarioScreen(
      data: diarioDesde(store, _diaDiario ?? store.dia),
      onDia: (d) => setState(() => _diaDiario = d),
      onCalendario: _abrirCalendario,
      onAgua: store.cambiarAgua,
      onAnadir: _buscar,
      onEliminar: _eliminar,
    ),
    NeuTab.progreso => ProgresoScreen(
      data: progresoDesde(store, cuenta, _rango),
      onRango: (r) => setState(() => _rango = r),
      onCoach: _abrirCoach,
      onRacha: _abrirRacha,
      onPeso: _abrirPeso,
    ),
    NeuTab.perfil => PerfilScreen(
      data: perfilDesde(store, cuenta),
      onEditar: _abrirEditarPerfil,
      onMetas: _abrirMetas,
      onRecordatorios: cuenta.setRecordatorios,
      onOscuro: cuenta.setOscuro,
      onRecordatoriosInteligentes: _abrirRecordatorios,
      onUnidades: _abrirUnidades,
      onCerrarSesion: _cerrarSesion,
      onTerminos: () => _abrir<void>(LegalScreen.terminos()),
      onPrivacidad: () => _abrir<void>(LegalScreen.privacidad()),
      onEliminarCuenta: _eliminarCuenta,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final store = DiarioScope.of(context);
    final cuenta = CuentaScope.of(context);
    final Widget cuerpo;
    if (store.listo) {
      cuerpo = _pagina(store, cuenta);
    } else if (store.errorCarga != null && !store.cargando) {
      cuerpo = _ErrorCarga(onReintentar: store.cargar);
    } else {
      cuerpo = Center(child: CircularProgressIndicator(color: context.neu.accent));
    }

    return PopScope(
      canPop: _tab == NeuTab.inicio,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = NeuTab.inicio);
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: KeyedSubtree(key: ValueKey(_tab), child: cuerpo),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: NeuInsets.tabBarGap(context),
              child: NeuTabBar(
                current: _tab,
                onSelect: (t) => setState(() {
                  // Al volver a Diario desde otra pestaña, se abre en hoy.
                  if (t == NeuTab.diario && _tab != NeuTab.diario) _diaDiario = null;
                  _tab = t;
                }),
                onScan: _escanear,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCarga extends StatelessWidget {
  const _ErrorCarga({required this.onReintentar});

  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No pudimos cargar tu diario',
              textAlign: TextAlign.center,
              style: NeuText.outfit(19, color: c.text),
            ),
            const SizedBox(height: 8),
            Text(
              'Revisa tu conexión e inténtalo de nuevo.',
              textAlign: TextAlign.center,
              style: NeuText.sans(14, color: c.textMuted),
            ),
            const SizedBox(height: 20),
            NeuButton(label: 'Reintentar', onPressed: onReintentar),
          ],
        ),
      ),
    );
  }
}

/// Carga los platos de la base (para las ideas de cena) antes de mostrar
/// QueCenoScreen; lo mismo que hace ListaCompraScreen con su propio catálogo.
class _QueCenoRoute extends StatefulWidget {
  const _QueCenoRoute({required this.onCarta, required this.onAnadir});

  final VoidCallback onCarta;
  final ValueChanged<IdeaCena> onAnadir;

  @override
  State<_QueCenoRoute> createState() => _QueCenoRouteState();
}

class _QueCenoRouteState extends State<_QueCenoRoute> {
  late final Future<(List<Alimento>, Set<String>)> _datos = _cargar();

  Future<(List<Alimento>, Set<String>)> _cargar() async {
    final cat = CatalogoScope.of(context);
    return (cat.platos(), cat.platosVegetarianos()).wait;
  }

  @override
  Widget build(BuildContext context) {
    final store = DiarioScope.of(context);
    final queda = quedaDelDia(store);
    return FutureBuilder(
      future: _datos,
      builder: (context, snap) {
        if (!snap.hasData) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator(color: context.neu.accent)),
          );
        }
        final (platos, vegetarianos) = snap.data!;
        return QueCenoScreen(
          queda: queda,
          ideas: ideasCena(
            platos: platos,
            historial: store.historial,
            queda: queda,
            ahora: DateTime.now(),
            vegetarianos: vegetarianos,
          ),
          onAnadir: widget.onAnadir,
          onCarta: widget.onCarta,
        );
      },
    );
  }
}

/// Pantalla del entrenador con la IA: si aún no hay una rutina personalizada
/// para la configuración actual, la pide sola; mientras llega se muestra la
/// estándar, y si falla se avisa y se queda con ella.
class _EntrenadorRoute extends StatefulWidget {
  const _EntrenadorRoute({required this.abrir});

  final Future<void> Function(Widget) abrir;

  @override
  State<_EntrenadorRoute> createState() => _EntrenadorRouteState();
}

class _EntrenadorRouteState extends State<_EntrenadorRoute> {
  bool _generando = false;
  ConfigEntreno? _intentada;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cuenta = CuentaScope.of(context);
    final cfg = cuenta.configEntreno;
    // Un intento automático por configuración: si falla, queda el botón.
    if (cfg != null && cuenta.rutinaIA == null && _intentada != cfg && !_generando) {
      _intentada = cfg;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _personalizar();
      });
    }
  }

  Future<void> _personalizar() async {
    if (_generando) return;
    final cuenta = CuentaScope.read(context);
    final cfg = cuenta.configEntreno;
    if (cfg == null) return;
    final perfil = cuenta.perfil;
    final servicio = EscanerScope.of(context).reconocimiento;
    final peso = DiarioScope.read(context).pesos.lastOrNull?.kg ?? perfil?.pesoKg;
    setState(() => _generando = true);
    try {
      final rutina = await servicio.armarRutina(
        cfg,
        pesoKg: peso,
        edad: perfil?.edad,
        sexo: perfil?.sexo.etiqueta.toLowerCase(),
      );
      cuenta.setRutinaIA(rutina);
    } on ReconocimientoFallo catch (e) {
      if (mounted) avisar(context, '${e.mensaje} Te dejamos la rutina estándar.');
    } finally {
      if (mounted) setState(() => _generando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuenta = CuentaScope.of(context);
    final store = DiarioScope.of(context);
    final lunes = soloDia(store.dia).subtract(Duration(days: store.dia.weekday - 1));
    final prefijo = 'entreno:${claveFecha(lunes)}:';
    final cfg = cuenta.configEntreno ?? const ConfigEntreno();
    final rutina = cuenta.rutinaIA ?? generarRutina(cfg);
    return EntrenadorScreen(
      rutina: rutina,
      generando: _generando,
      onPersonalizar: _personalizar,
      hechas: {
        for (var i = 0; i < rutina.sesiones.length; i++)
          if (cuenta.marcados.contains('$prefijo$i')) i,
      },
      proteinaDia: store.metas.proteina,
      onConfigurar: () => widget.abrir(ConfigurarEntrenoScreen(inicial: cfg, onCrear: cuenta.setConfigEntreno)),
      onAbrirSesion: (s) => widget.abrir(
        SesionScreen(
          sesion: s,
          hecha: cuenta.marcados.contains('$prefijo${s.indice}'),
          onTerminar: () => cuenta.alternarMarcado('$prefijo${s.indice}'),
        ),
      ),
    );
  }
}

/// Plan de comidas: guarda las preferencias, pide a la IA los platos y deja
/// cambiar un plato por otro.
class _PlanComidasRoute extends StatefulWidget {
  const _PlanComidasRoute({required this.abrir, required this.onCoach});

  final Future<void> Function(Widget) abrir;
  final VoidCallback onCoach;

  @override
  State<_PlanComidasRoute> createState() => _PlanComidasRouteState();
}

class _PlanComidasRouteState extends State<_PlanComidasRoute> {
  bool _generando = false;

  Future<void> _armarConIA() async {
    if (_generando) return;
    final cuenta = CuentaScope.read(context);
    final perfil = cuenta.perfilOPorDefecto;
    final servicio = EscanerScope.of(context).reconocimiento;
    setState(() => _generando = true);
    try {
      final banco = await servicio.armarDieta(perfil.plan.metas, perfil.objetivo, cuenta.prefsDieta);
      cuenta.setBancoDietaIA(banco);
    } on ReconocimientoFallo catch (e) {
      if (mounted) avisar(context, e.mensaje);
    } finally {
      if (mounted) setState(() => _generando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuenta = CuentaScope.of(context);
    return PlanComidasScreen(
      perfil: cuenta.perfilOPorDefecto,
      prefs: cuenta.prefsDieta,
      banco: cuenta.bancoDietaIA,
      cambios: cuenta.cambiosDieta,
      generando: _generando,
      onPersonalizar: () => widget.abrir(PersonalizarDietaScreen(inicial: cuenta.prefsDieta, onGuardar: cuenta.setPrefsDieta)),
      onArmarConIA: _armarConIA,
      onCambiar: (dia, puesto) => cuenta.cambiarPlatoDieta('$dia:$puesto'),
      onCoach: widget.onCoach,
    );
  }
}

/// La charla con el coach: manda la pregunta con lo que se sabe de la persona
/// y guarda el historial en la cuenta.
class _ChatCoachRoute extends StatefulWidget {
  const _ChatCoachRoute();

  @override
  State<_ChatCoachRoute> createState() => _ChatCoachRouteState();
}

class _ChatCoachRouteState extends State<_ChatCoachRoute> {
  List<MensajeCoach>? _mensajes;
  List<String> _sugerencias = const [];
  bool _escribiendo = false;
  String? _error;

  List<MensajeCoach> get _lista => _mensajes ??= [...CuentaScope.read(context).charlaCoach];

  String _contexto() {
    final cuenta = CuentaScope.read(context);
    final store = DiarioScope.read(context);
    final lunes = soloDia(store.dia).subtract(Duration(days: store.dia.weekday - 1));
    final prefijo = 'entreno:${claveFecha(lunes)}:';
    final cfg = cuenta.configEntreno;
    return contextoParaCoach(
      nombre: cuenta.nombre,
      perfil: cuenta.perfilOPorDefecto,
      metas: store.metas,
      hoy: store.totalHoy,
      registrosHoy: store.hoy,
      vasosHoy: store.vasosHoy,
      pesoActualKg: store.pesos.lastOrNull?.kg,
      entreno: cfg,
      sesionesHechas: cfg == null ? 0 : [for (var i = 0; i < cfg.dias; i++) if (cuenta.marcados.contains('$prefijo$i')) i].length,
      dieta: cuenta.prefsDieta,
    );
  }

  Future<void> _enviar(String texto) async {
    if (_escribiendo) return;
    final cuenta = CuentaScope.read(context);
    final servicio = EscanerScope.of(context).reconocimiento;
    final contexto = _contexto();
    final lista = _lista;
    setState(() {
      lista.add(MensajeCoach(esUsuario: true, texto: texto, hora: DateTime.now()));
      _sugerencias = const [];
      _error = null;
      _escribiendo = true;
    });
    try {
      final r = await servicio.conversarCoach(lista, contexto);
      if (!mounted) return;
      setState(() {
        lista.add(MensajeCoach(esUsuario: false, texto: r.texto, hora: DateTime.now()));
        _sugerencias = r.sugerencias;
      });
    } on ReconocimientoFallo catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } finally {
      cuenta.guardarCharlaCoach(lista);
      if (mounted) setState(() => _escribiendo = false);
    }
  }

  void _borrar() {
    CuentaScope.read(context).borrarCharlaCoach();
    setState(() {
      _mensajes = [];
      _sugerencias = const [];
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) => ChatCoachScreen(
    mensajes: _lista,
    sugerencias: _sugerencias,
    escribiendo: _escribiendo,
    error: _error,
    onEnviar: _enviar,
    onBorrar: _borrar,
  );
}
