import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'data/catalogo_repository.dart';
import 'features/splash/splash_animado.dart';

/// Se inyectan con `--dart-define-from-file=env.json`.
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (_supabaseUrl.isEmpty || _supabaseKey.isEmpty) {
    runApp(const _FaltaConfig());
    return;
  }

  // El splash animado se ve mientras Supabase arranca; la sesion se guarda
  // en el dispositivo: no hay que entrar cada vez.
  runApp(
    ArranqueApp(
      iniciar: () => Supabase.initialize(url: _supabaseUrl, publishableKey: _supabaseKey),
      construir: (_) => NutriApp(repo: CatalogoRepository(Supabase.instance.client)),
    ),
  );
}

class _FaltaConfig extends StatelessWidget {
  const _FaltaConfig();

  @override
  Widget build(BuildContext context) => const MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Falta la configuración de Supabase.\n'
            'Ejecuta: flutter run --dart-define-from-file=env.json',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
