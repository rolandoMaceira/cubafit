import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_info.dart';
import '../../widgets/neu/neu.dart';

/// Pantalla de arranque animada: el emblema nace del centro, el escáner
/// pasa una vez sobre el ícono y el nombre sube suavemente.
///
/// Dura [duracion]; con «reducir movimiento» se muestra ya terminada.
class SplashAnimado extends StatefulWidget {
  const SplashAnimado({super.key, this.duracion = const Duration(milliseconds: 2600)});

  final Duration duracion;

  @override
  State<SplashAnimado> createState() => _SplashAnimadoState();
}

class _SplashAnimadoState extends State<SplashAnimado> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(vsync: this, duration: widget.duracion);
  bool _iniciado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _ctl.value = 1;
    } else {
      _ctl.forward();
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  // Tramo [a, b] de la animación, de 0 a 1 con una curva.
  double _tramo(double a, double b, [Curve curva = Curves.easeOutCubic]) =>
      curva.transform(((_ctl.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Scaffold(
      backgroundColor: c.bg,
      body: Semantics(
        label: kNombreApp,
        child: AnimatedBuilder(
          animation: _ctl,
          builder: (context, _) {
            final exterior = _tramo(0.0, 0.40, Curves.easeOutBack);
            final medio = _tramo(0.12, 0.52, Curves.easeOutBack);
            final centro = _tramo(0.24, 0.64, Curves.elasticOut);
            final icono = _tramo(0.40, 0.62);
            final barrido = _tramo(0.55, 0.85, Curves.easeInOut);
            final nombre = _tramo(0.62, 0.90);
            final lema = _tramo(0.72, 1.0);
            final latido = _ctl.value < 0.7 ? 0.0 : _tramo(0.7, 1.0, Curves.easeOut);

            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 280,
                    height: 280,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Onda que sale del centro al final.
                        Opacity(
                          opacity: (1 - latido) * (latido > 0 ? 0.5 : 0),
                          child: Container(
                            width: 112 + 168 * latido,
                            height: 112 + 168 * latido,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: c.accent, width: 2),
                            ),
                          ),
                        ),
                        Transform.scale(
                          scale: exterior.clamp(0.0, 1.2),
                          child: NeuBox.raised(context, n: 14, width: 260, height: 260, circle: true),
                        ),
                        Transform.scale(
                          scale: medio.clamp(0.0, 1.2),
                          child: NeuBox.inset(context, n: 8, width: 200, height: 200, circle: true),
                        ),
                        Transform.scale(
                          scale: centro.clamp(0.0, 1.25),
                          child: NeuBox(
                            width: 112,
                            height: 112,
                            circle: true,
                            color: c.accent,
                            shadows: Neu.filled(c, darkBlur: 14, lightBlur: 14),
                            clip: true,
                            alignment: Alignment.center,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Opacity(
                                  opacity: icono,
                                  child: Transform.scale(
                                    scale: 0.6 + 0.4 * icono,
                                    child: Transform.rotate(
                                      angle: (1 - icono) * -math.pi / 6,
                                      child: NeuIcon(Ico.scan, size: 52, stroke: 1.6, color: c.onAccent),
                                    ),
                                  ),
                                ),
                                // Línea de escáner que baja y vuelve a subir.
                                if (barrido > 0 && barrido < 1)
                                  Positioned(
                                    top: 112 * (0.5 - 0.5 * math.cos(barrido * 2 * math.pi)).clamp(0.0, 1.0) * 0.8 + 11,
                                    child: Container(
                                      width: 70,
                                      height: 2.5,
                                      decoration: BoxDecoration(
                                        color: c.onAccent.withValues(alpha: 0.9),
                                        borderRadius: BorderRadius.circular(2),
                                        boxShadow: [
                                          BoxShadow(color: c.onAccent.withValues(alpha: 0.6), blurRadius: 8),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  Opacity(
                    opacity: nombre,
                    child: Transform.translate(
                      offset: Offset(0, 16 * (1 - nombre)),
                      child: Text(
                        kNombreApp,
                        style: NeuText.outfit(
                          40,
                          weight: FontWeight.w700,
                          color: c.text,
                        ).copyWith(letterSpacing: -0.5 + 3 * (1 - nombre)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Opacity(
                    opacity: lema,
                    child: Text('Come bien, entrena mejor', style: NeuText.sans(16, color: c.textSoft)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Muestra el splash mientras [iniciar] termina, deja pasar al menos
/// [minimo] para que la animación se vea completa y entonces funde a [construir].
class ArranqueApp extends StatefulWidget {
  const ArranqueApp({
    super.key,
    required this.iniciar,
    required this.construir,
    this.minimo = const Duration(milliseconds: 2600),
  });

  final Future<void> Function() iniciar;
  final WidgetBuilder construir;
  final Duration minimo;

  @override
  State<ArranqueApp> createState() => _ArranqueAppState();
}

class _ArranqueAppState extends State<ArranqueApp> {
  bool _listo = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _arrancar();
  }

  Future<void> _arrancar() async {
    try {
      await (widget.iniciar(), Future<void>.delayed(widget.minimo)).wait;
      if (mounted) setState(() => _listo = true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget hijo;
    if (_listo) {
      hijo = KeyedSubtree(key: const ValueKey('app'), child: widget.construir(context));
    } else {
      hijo = MaterialApp(
        key: const ValueKey('splash'),
        debugShowCheckedModeBanner: false,
        theme: NeuTheme.light,
        darkTheme: NeuTheme.dark,
        home: _error == null
            ? const SplashAnimado()
            : Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No se pudo iniciar la app.\nRevisa tu conexión e inténtalo de nuevo.',
                      textAlign: TextAlign.center,
                      style: NeuText.sans(16),
                    ),
                  ),
                ),
              ),
      );
    }
    return AnimatedSwitcher(duration: const Duration(milliseconds: 450), child: hijo);
  }
}
