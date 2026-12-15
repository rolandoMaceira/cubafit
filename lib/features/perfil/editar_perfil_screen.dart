import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/unidades.dart';
import '../../data/auth_service.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import '../onboarding/plan.dart';

/// Lo que se guarda al salir de Editar perfil.
class CambiosPerfil {
  const CambiosPerfil({required this.nombre, required this.email, required this.perfil, required this.pesoCambiado});

  final String nombre;
  final String email;
  final PerfilInicial perfil;

  /// El peso actual cambió: hay que registrarlo como peso de hoy.
  final bool pesoCambiado;
}

/// 22 · Editar perfil.
class EditarPerfilScreen extends StatefulWidget {
  const EditarPerfilScreen({
    super.key,
    required this.nombre,
    required this.email,
    required this.perfil,
    required this.pesoActualKg,
    required this.metas,
    required this.onGuardar,
    this.avatar,
    this.onFoto,
  });

  final String nombre;
  final String email;
  final PerfilInicial perfil;
  final double pesoActualKg;

  /// Metas actuales, para proponer las nuevas si cambian los datos.
  final Metas metas;

  /// Guarda y devuelve un mensaje de error, o nulo si todo fue bien.
  final Future<String?> Function(CambiosPerfil cambios, Metas? nuevasMetas) onGuardar;
  final String? avatar;
  final VoidCallback? onFoto;

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  late final _nombre = TextEditingController(text: widget.nombre);
  late final _email = TextEditingController(text: widget.email);
  late final PerfilInicial _p = widget.perfil.copia()
    ..pesoKg = widget.pesoActualKg
    ..pesoMetaKg = widget.perfil.plan.pesoMeta;
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    super.dispose();
  }

  int _d(double kg) => (kg * 10).round();

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    final email = _email.text.trim();
    if (nombre.isEmpty) return avisar(context, 'Escribe tu nombre.');
    if (!correoValido(email)) return avisar(context, 'Escribe un correo válido.');

    // Si cambian los datos que usa el plan, se proponen metas nuevas.
    final antes = widget.perfil.copia()..pesoKg = widget.pesoActualKg;
    final cambiaPlan =
        antes.objetivo != _p.objetivo ||
        antes.edad != _p.edad ||
        antes.alturaCm != _p.alturaCm ||
        _d(antes.pesoKg) != _d(_p.pesoKg);
    Metas? nuevas;
    final propuesta = _p.plan.metas;
    if (cambiaPlan && propuesta.kcal != widget.metas.kcal) {
      nuevas = await _proponerMetas(propuesta);
      if (!mounted) return;
    }

    setState(() => _guardando = true);
    final error = await widget.onGuardar(
      CambiosPerfil(nombre: nombre, email: email, perfil: _p, pesoCambiado: _d(antes.pesoKg) != _d(_p.pesoKg)),
      nuevas,
    );
    if (!mounted) return;
    setState(() => _guardando = false);
    if (error != null) {
      HapticFeedback.heavyImpact();
      return avisar(context, error);
    }
    Navigator.of(context).maybePop();
  }

  Future<Metas?> _proponerMetas(Metas m) => showDialog<Metas?>(
    context: context,
    builder: (context) {
      final c = context.neu;
      return Dialog(
        backgroundColor: c.bg,
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('¿Actualizamos tus metas?', style: NeuText.outfit(19, color: c.text)),
              const SizedBox(height: 8),
              Text(
                'Con tus nuevos datos te proponemos ${context.unidades.energia(m.kcal)} al día · '
                'P ${m.proteina.round()} g · C ${m.carb.round()} g · G ${m.grasa.round()} g.',
                style: NeuText.sans(14, color: c.textMuted, height: 1.45),
              ),
              const SizedBox(height: 20),
              NeuButton(
                label: 'Usar estas metas',
                height: 52,
                fontSize: 15,
                onPressed: () => Navigator.pop(context, m),
              ),
              const SizedBox(height: 12),
              NeuButton.secondary(label: 'Mantener las actuales', onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = context.unidades;
    final (alturaV, alturaU) = u.alturaPartes(_p.alturaCm);
    final meta = _p.pesoMetaKg ?? _p.plan.pesoMeta;
    final inicial = _nombre.text.trim().isEmpty ? '?' : _nombre.text.trim().characters.first.toUpperCase();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 12),
            child: Row(
              children: [
                const NeuBackButton(label: 'Volver al perfil'),
                Expanded(
                  child: Center(
                    child: Semantics(
                      header: true,
                      child: Text('Editar perfil', style: NeuText.outfit(19, color: c.text)),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                Center(
                  child: SizedBox(
                    width: 108,
                    height: 108,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        NeuBox.raised(
                          context,
                          n: 8,
                          width: 104,
                          height: 104,
                          circle: true,
                          alignment: Alignment.center,
                          child: NeuBox.inset(
                            context,
                            n: 4,
                            width: 86,
                            height: 86,
                            circle: true,
                            padding: const EdgeInsets.all(4),
                            child: ClipOval(
                              child: widget.avatar == null
                                  ? ColoredBox(
                                      color: c.bg,
                                      child: Center(
                                        child: Text(
                                          inicial,
                                          style: NeuText.outfit(30, weight: FontWeight.w700, color: c.accent),
                                        ),
                                      ),
                                    )
                                  : avatarImagen(widget.avatar!),
                            ),
                          ),
                        ),
                        Positioned(
                          right: -4,
                          bottom: 0,
                          child: NeuIconButton(
                            icon: Ico.camera,
                            label: 'Cambiar foto',
                            size: 40,
                            iconSize: 18,
                            depth: 3,
                            fill: c.accent,
                            color: c.onAccent,
                            filledShadow: true,
                            onPressed: widget.onFoto,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                NeuTextField(
                  label: 'Nombre',
                  controller: _nombre,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                NeuTextField(
                  label: 'Correo electrónico',
                  controller: _email,
                  hint: 'tu@correo.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                Campo(
                  label: 'Objetivo',
                  child: NeuSegmented<Objetivo>(
                    options: Objetivo.values,
                    selected: _p.objetivo,
                    height: 44,
                    fontSize: 13,
                    labelOf: (o) => switch (o) {
                      Objetivo.perder => 'Perder grasa',
                      Objetivo.mantener => 'Mantener',
                      Objetivo.ganar => 'Ganar músculo',
                    },
                    onChanged: (o) => setState(() => _p.objetivo = o),
                  ),
                ),
                const SizedBox(height: 20),
                const SectionTitle('Datos corporales'),
                const SizedBox(height: 16),
                _Fila(
                  label: 'Edad',
                  valor: '${_p.edad}',
                  unidad: 'años',
                  lessLabel: 'Restar un año',
                  moreLabel: 'Sumar un año',
                  onLess: _p.edad > 14 ? () => setState(() => _p.edad--) : null,
                  onMore: _p.edad < 100 ? () => setState(() => _p.edad++) : null,
                ),
                const SizedBox(height: 16),
                _Fila(
                  label: 'Altura',
                  valor: alturaV,
                  unidad: alturaU,
                  lessLabel: 'Restar un centímetro',
                  moreLabel: 'Sumar un centímetro',
                  onLess: _p.alturaCm > 120 ? () => setState(() => _p.alturaCm--) : null,
                  onMore: _p.alturaCm < 230 ? () => setState(() => _p.alturaCm++) : null,
                ),
                const SizedBox(height: 16),
                _Fila(
                  label: 'Peso actual',
                  valor: u.valorPeso(_p.pesoKg),
                  unidad: u.unidadPeso,
                  lessLabel: 'Restar 0.1 kg',
                  moreLabel: 'Sumar 0.1 kg',
                  onLess: _p.pesoKg > 30 ? () => setState(() => _p.pesoKg = (_d(_p.pesoKg) - 1) / 10) : null,
                  onMore: _p.pesoKg < 300 ? () => setState(() => _p.pesoKg = (_d(_p.pesoKg) + 1) / 10) : null,
                ),
                const SizedBox(height: 16),
                _Fila(
                  label: 'Peso meta',
                  valor: u.valorPeso(meta),
                  unidad: u.unidadPeso,
                  lessLabel: 'Restar 0.1 kg a la meta',
                  moreLabel: 'Sumar 0.1 kg a la meta',
                  onLess: meta > 30 ? () => setState(() => _p.pesoMetaKg = (_d(meta) - 1) / 10) : null,
                  onMore: meta < 300 ? () => setState(() => _p.pesoMetaKg = (_d(meta) + 1) / 10) : null,
                ),
                const SizedBox(height: 16),
                Text(
                  'Si cambias estos datos, te propondremos nuevas metas diarias.',
                  style: NeuText.sans(12, color: c.textMuted, height: 1.45),
                ),
              ],
            ),
          ),
          NeuBottomBar(
            padding: EdgeInsets.fromLTRB(24, 14, 24, NeuInsets.bottom(context, 22)),
            child: NeuButton(
              label: 'Guardar cambios',
              height: 56,
              radius: 18,
              fontSize: 15,
              loading: _guardando,
              onPressed: _guardar,
            ),
          ),
        ],
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.label,
    required this.valor,
    required this.unidad,
    required this.lessLabel,
    required this.moreLabel,
    required this.onLess,
    required this.onMore,
  });

  final String label;
  final String valor;
  final String unidad;
  final String lessLabel;
  final String moreLabel;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: '$label: $valor $unidad',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: NeuText.sans(12, color: c.textMuted)),
                  const SizedBox(height: 1),
                  ValueWithUnit(valor, unidad, size: 20),
                ],
              ),
            ),
          ),
          NeuStepper(
            onLess: onLess,
            onMore: onMore,
            lessLabel: lessLabel,
            moreLabel: moreLabel,
            size: 42,
            gap: 10,
            iconSize: 16,
          ),
        ],
      ),
    );
  }
}
