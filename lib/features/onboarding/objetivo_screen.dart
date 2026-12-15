import 'package:flutter/cupertino.dart';

import '../../widgets/neu/neu.dart';
import 'onboarding_widgets.dart';
import 'plan.dart';
import 'plan_screen.dart';

/// 3 · Objetivo y actividad (onboarding 2/4).
class ObjetivoScreen extends StatefulWidget {
  const ObjetivoScreen({super.key, required this.perfil});

  final PerfilInicial perfil;

  @override
  State<ObjetivoScreen> createState() => _ObjetivoScreenState();
}

class _ObjetivoScreenState extends State<ObjetivoScreen> {
  PerfilInicial get p => widget.perfil;

  @override
  Widget build(BuildContext context) {
    return PasoScaffold(
      gap: 18,
      header: const [
        PasoProgreso(paso: 2),
        TituloPaso('¿Qué quieres lograr?', 'Puedes cambiarlo cuando quieras desde tu perfil.'),
      ],
      bottom: NeuBottomBar(
        child: NeuButton(
          label: 'Calcular mi plan',
          onPressed: () => Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => PlanScreen(perfil: p))),
        ),
      ),
      children: [
        Column(
          children: [
            for (final (i, o) in Objetivo.values.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              _OpcionObjetivo(objetivo: o, on: o == p.objetivo, onTap: () => setState(() => p.objetivo = o)),
            ],
          ],
        ),
        if (p.objetivo == Objetivo.perder)
          Campo(
            label: 'Ritmo',
            child: NeuSegmented<Ritmo>(
              options: Ritmo.values,
              selected: p.ritmo,
              labelOf: (r) => r.etiqueta,
              hintOf: (r) => r.pista,
              height: 54,
              onChanged: (r) => setState(() => p.ritmo = r),
            ),
          ),
        Campo(
          label: 'Nivel de actividad',
          child: Column(
            children: [
              for (var fila = 0; fila < 2; fila++) ...[
                if (fila > 0) const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var col = 0; col < 2; col++) ...[
                        if (col > 0) const SizedBox(width: 10),
                        Expanded(child: _opcionActividad(Actividad.values[fila * 2 + col])),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _opcionActividad(Actividad a) {
    final c = context.neu;
    final on = a == p.actividad;
    return _Seleccionable(
      on: on,
      radius: 16,
      raisedDepth: 4,
      padding: const EdgeInsets.all(12),
      onTap: () => setState(() => p.actividad = a),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            a.etiqueta,
            style: NeuText.sans(14, weight: FontWeight.w600, color: on ? c.accent : c.text),
          ),
          const SizedBox(height: 2),
          Text(a.pista, style: NeuText.sans(12, color: c.textMuted)),
        ],
      ),
    );
  }
}

/// Opción de una lista: hundida si está elegida, elevada si no.
class _Seleccionable extends StatelessWidget {
  const _Seleccionable({
    required this.on,
    required this.onTap,
    required this.child,
    required this.radius,
    required this.padding,
    this.raisedDepth = 5,
  });

  final bool on;
  final VoidCallback onTap;
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double raisedDepth;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: NeuBox(
          radius: radius,
          padding: padding,
          color: c.bg,
          shadows: on ? null : Neu.raised(c, raisedDepth),
          insetShadows: on ? Neu.inset(c, 4) : null,
          child: child,
        ),
      ),
    );
  }
}

class _OpcionObjetivo extends StatelessWidget {
  const _OpcionObjetivo({required this.objetivo, required this.on, required this.onTap});

  final Objetivo objetivo;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return _Seleccionable(
      on: on,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          NeuIconWell(
            icon: Ico.path(objetivo.icono),
            color: on ? c.accent : c.textMuted,
            size: 44,
            radius: 14,
            raised: on,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  objetivo.etiqueta,
                  style: NeuText.sans(16, weight: FontWeight.w600, color: c.text),
                ),
                const SizedBox(height: 2),
                Text(objetivo.pista, style: NeuText.sans(13, color: c.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          NeuBox.inset(
            context,
            n: 2,
            width: 24,
            height: 24,
            circle: true,
            alignment: Alignment.center,
            child: on ? ColorDot(c.accent, size: 12) : null,
          ),
        ],
      ),
    );
  }
}
