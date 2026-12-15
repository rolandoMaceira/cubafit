import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../data/models.dart';
import '../../widgets/neu/neu.dart';

class PerfilData {
  const PerfilData({
    required this.nombre,
    required this.objetivo,
    required this.pesoKg,
    required this.pesoMetaKg,
    required this.alturaCm,
    required this.metas,
    required this.recordatorios,
    required this.oscuro,
    this.recordatoriosActivos,
    this.unidades = 'Gramos · kg',
    this.avatar,
  });

  final String nombre;

  /// «perder grasa», «mantener mi peso», «ganar músculo».
  final String objetivo;
  final double pesoKg;
  final double pesoMetaKg;
  final int alturaCm;
  final Metas metas;
  final bool recordatorios;
  final bool oscuro;

  /// Cuántos recordatorios inteligentes hay; nulo si aún no existen.
  final int? recordatoriosActivos;
  final String unidades;
  final String? avatar;
}

/// 11 · Perfil.
class PerfilScreen extends StatelessWidget {
  const PerfilScreen({
    super.key,
    required this.data,
    this.onEditar,
    this.onMetas,
    this.onRecordatorios,
    this.onOscuro,
    this.onRecordatoriosInteligentes,
    this.onUnidades,
    this.onCerrarSesion,
    this.onTerminos,
    this.onPrivacidad,
    this.onEliminarCuenta,
  });

  final PerfilData data;
  final VoidCallback? onEditar;
  final VoidCallback? onMetas;
  final ValueChanged<bool>? onRecordatorios;
  final ValueChanged<bool>? onOscuro;
  final VoidCallback? onRecordatoriosInteligentes;
  final VoidCallback? onUnidades;
  final VoidCallback? onCerrarSesion;
  final VoidCallback? onTerminos;
  final VoidCallback? onPrivacidad;
  final VoidCallback? onEliminarCuenta;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final d = data;
    final m = d.metas;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Semantics(
                header: true,
                child: Text('Perfil', style: NeuText.outfit(24, color: c.text)),
              ),
              NeuIconButton(icon: Ico.edit, label: 'Editar perfil', stroke: 1.9, onPressed: onEditar),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(24, 10, 24, NeuInsets.underTabBar(context)),
            children: [
              _Cabecera(nombre: d.nombre, objetivo: d.objetivo, avatar: d.avatar),
              const SizedBox(height: 20),
              _Medidas(peso: d.pesoKg, meta: d.pesoMetaKg, altura: d.alturaCm),
              const SizedBox(height: 20),
              const SectionTitle('Metas diarias'),
              const SizedBox(height: 10),
              NeuCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Column(
                  children: [
                    NeuListRow(
                      title: 'Calorías',
                      value: context.unidades.energia(m.kcal),
                      valueBold: true,
                      leading: ColorDot(c.accent),
                      onTap: onMetas,
                    ),
                    NeuListRow(
                      title: 'Proteína',
                      value: '${m.proteina.round()} g',
                      valueBold: true,
                      leading: ColorDot(c.protein),
                      onTap: onMetas,
                    ),
                    NeuListRow(
                      title: 'Carbohidratos',
                      value: '${m.carb.round()} g',
                      valueBold: true,
                      leading: ColorDot(c.carbs),
                      onTap: onMetas,
                    ),
                    NeuListRow(
                      title: 'Grasas',
                      value: '${m.grasa.round()} g',
                      valueBold: true,
                      leading: ColorDot(c.fat),
                      onTap: onMetas,
                      divider: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionTitle('Preferencias'),
              const SizedBox(height: 10),
              NeuCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Column(
                  children: [
                    NeuListRow(
                      title: 'Recordatorios de comidas',
                      subtitle: 'Aviso si no registras una comida',
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      trailing: NeuSwitch(
                        value: d.recordatorios,
                        label: 'Recordatorios de comidas',
                        onChanged: onRecordatorios ?? (_) {},
                      ),
                    ),
                    NeuListRow(
                      title: 'Modo oscuro',
                      subtitle: 'Tema de la aplicación',
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      trailing: NeuSwitch(value: d.oscuro, label: 'Modo oscuro', onChanged: onOscuro ?? (_) {}),
                    ),
                    NeuListRow(
                      title: 'Recordatorios inteligentes',
                      value: d.recordatoriosActivos == null ? 'Pronto' : '${d.recordatoriosActivos} activos',
                      onTap: onRecordatoriosInteligentes,
                    ),
                    NeuListRow(title: 'Unidades', value: d.unidades, onTap: onUnidades, divider: false),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionTitle('Legal'),
              const SizedBox(height: 10),
              NeuCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Column(
                  children: [
                    NeuListRow(title: 'Términos de uso', onTap: onTerminos),
                    NeuListRow(title: 'Política de privacidad', onTap: onPrivacidad, divider: false),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              NeuButton.secondary(label: 'Cerrar sesión', height: 54, textColor: c.danger, onPressed: onCerrarSesion),
              const SizedBox(height: 4),
              Semantics(
                button: true,
                child: GestureDetector(
                  key: const Key('eliminarCuenta'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onEliminarCuenta,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Text(
                        'Eliminar mi cuenta',
                        style: NeuText.sans(14, weight: FontWeight.w600, color: c.danger),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.nombre, required this.objetivo, required this.avatar});

  final String nombre;
  final String objetivo;
  final String? avatar;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final inicial = nombre.isEmpty ? '?' : nombre.characters.first.toUpperCase();
    return Column(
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
              child: avatar == null
                  ? ColoredBox(
                      color: c.bg,
                      child: Center(
                        child: Text(
                          inicial,
                          style: NeuText.outfit(30, weight: FontWeight.w700, color: c.accent),
                        ),
                      ),
                    )
                  : avatarImagen(avatar!),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(nombre.isEmpty ? 'Tu perfil' : nombre, style: NeuText.outfit(21, color: c.text)),
        const SizedBox(height: 4),
        NeuChip(
          label: 'Objetivo: $objetivo',
          color: c.accent,
          fontSize: 12,
          radius: 10,
          depth: 2,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        ),
      ],
    );
  }
}

class _Medidas extends StatelessWidget {
  const _Medidas({required this.peso, required this.meta, required this.altura});

  final double peso;
  final double meta;
  final int altura;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = context.unidades;
    Widget dato(String valor, String unidad, String label) => Column(
      children: [
        ValueWithUnit(valor, unidad, size: 18, unitSize: 12),
        const SizedBox(height: 2),
        Text(label, style: NeuText.sans(12, color: c.textMuted)),
      ],
    );
    final linea = BorderSide(color: c.divider);
    return NeuCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Row(
        children: [
          Expanded(child: dato(u.valorPeso(peso), u.unidadPeso, 'Peso actual')),
          const SizedBox(width: 4),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(left: linea, right: linea),
              ),
              child: dato(u.valorPeso(meta), u.unidadPeso, 'Peso meta'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(child: dato(u.alturaPartes(altura).$1, u.alturaPartes(altura).$2, 'Altura')),
        ],
      ),
    );
  }
}
