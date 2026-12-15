import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_info.dart';
import 'core/neu_theme.dart';
import 'core/unidades.dart';
import 'data/auth_service.dart';
import 'data/catalogo_repository.dart';
import 'data/cuenta.dart';
import 'data/datos_repo.dart';
import 'data/diario_store.dart';
import 'data/habitos.dart';
import 'data/servicios.dart';
import 'features/escaner/dictado.dart';
import 'features/escaner/escaner_scope.dart';
import 'features/escaner/servicios_escaner.dart';
import 'features/onboarding/bienvenida_screen.dart';
import 'features/shell/app_shell.dart';

class NutriApp extends StatelessWidget {
  const NutriApp({super.key, required this.repo});

  final CatalogoRepository repo;

  @override
  Widget build(BuildContext context) => CatalogoScope(repo: repo, child: const PuertaAuth());
}

/// Muestra el onboarding o la app según haya sesión, y crea un diario y una
/// cuenta nuevos por cada usuario. Quedan por encima de MaterialApp para que
/// las pantallas abiertas en el navegador raíz también puedan leerlos.
class PuertaAuth extends StatefulWidget {
  const PuertaAuth({super.key});

  @override
  State<PuertaAuth> createState() => _PuertaAuthState();
}

class _PuertaAuthState extends State<PuertaAuth> {
  final _client = Supabase.instance.client;
  late final _auth = SupabaseAuthService(_client);
  late final _escaneos = SupabaseEscaneosRepo(_client);
  late final _reconocimiento = ReconocimientoRemoto(_client);
  late final StreamSubscription<AuthState> _sub;
  String? _userId;
  DiarioStore? _store;
  CuentaStore? _cuenta;
  HabitosStore? _habitos;

  @override
  void initState() {
    super.initState();
    _cambiarUsuario(_client.auth.currentSession?.user);
    _sub = _client.auth.onAuthStateChange.listen((estado) {
      final user = estado.session?.user;
      if (user?.id != _userId) setState(() => _cambiarUsuario(user));
    });
  }

  void _cambiarUsuario(User? user) {
    final store = _store, cuenta = _cuenta, habitos = _habitos;
    // Se liberan después del frame, cuando ya nadie los escucha.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      store?.dispose();
      cuenta?.dispose();
      habitos?.dispose();
    });
    _userId = user?.id;
    _store = user == null ? null : (DiarioStore(SupabaseDiarioRemoto(_client, user.id))..cargar());
    _cuenta = user == null
        ? null
        : (CuentaStore(_auth, user.userMetadata, email: user.email, datos: SupabaseDatosRepo(_client))..cargarDatos());
    _habitos = user == null ? null : (HabitosStore(SupabaseHabitosRemoto(_client))..cargar());
  }

  @override
  void dispose() {
    _sub.cancel();
    _store?.dispose();
    _cuenta?.dispose();
    _habitos?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = _store, cuenta = _cuenta, habitos = _habitos;
    if (store == null || cuenta == null || habitos == null) {
      return Servicios(
        auth: _auth,
        child: MaterialApp(
          key: const ValueKey('entrada'),
          title: kNombreApp,
          debugShowCheckedModeBanner: false,
          theme: NeuTheme.light,
          home: const BienvenidaScreen(),
        ),
      );
    }
    return Servicios(
      auth: _auth,
      child: EscanerScope(
        reconocimiento: _reconocimiento,
        escaneos: _escaneos,
        crearCamara: CamaraReal.new,
        elegirDeGaleria: elegirFotoDeGaleria,
        crearDictado: DictadoDispositivo.new,
        child: CuentaScope(
          cuenta: cuenta,
          child: DiarioScope(
            store: store,
            child: HabitosScope(
              store: habitos,
              child: ListenableBuilder(
              listenable: cuenta,
              builder: (context, _) => MaterialApp(
                key: ValueKey(_userId),
                title: kNombreApp,
                debugShowCheckedModeBanner: false,
                theme: NeuTheme.light,
                darkTheme: NeuTheme.dark,
                themeMode: cuenta.oscuro ? ThemeMode.dark : ThemeMode.light,
                builder: (context, child) => UnidadesScope(unidades: cuenta.unidades, child: child!),
                home: const AppShell(),
              ),
            ),
            ),
          ),
        ),
      ),
    );
  }
}
