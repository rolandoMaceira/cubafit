import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../core/unidades.dart';
import '../../widgets/neu/neu.dart';

/// Una comida del día tal como se resume en Inicio.
class ComidaResumen {
  const ComidaResumen({
    required this.titulo,
    required this.detalle,
    required this.gramos,
    required this.kcal,
    this.imagen,
  });

  final String titulo;
  final String detalle;
  final double gramos;
  final double kcal;

  /// Foto de la comida; sin ella se muestra un ícono.
  final String? imagen;
}

/// Lo que muestra la pantalla de Inicio.
class InicioData {
  const InicioData({
    required this.nombre,
    required this.fecha,
    required this.metaKcal,
    required this.kcal,
    required this.gramos,
    required this.proteina,
    required this.carb,
    required this.grasa,
    required this.metaProteina,
    required this.metaCarb,
    required this.metaGrasa,
    required this.vasosAgua,
    required this.metaAguaL,
    required this.comidas,
    required this.cenaRegistrada,
    this.ayuno,
    this.avatar,
  });

  final String nombre;
  final DateTime fecha;
  final double metaKcal;
  final double kcal;
  final double gramos;
  final double proteina;
  final double carb;
  final double grasa;
  final double metaProteina;
  final double metaCarb;
  final double metaGrasa;

  /// Vasos de 250 ml.
  final int vasosAgua;
  final double metaAguaL;

  /// Texto de estado del ayuno: «Ventana abierta · quedan 2 h 15». Nulo
  /// si el usuario no sigue un ayuno (la tarjeta no aparece).
  final String? ayuno;
  final List<ComidaResumen> comidas;
  final bool cenaRegistrada;
  final String? avatar;

  double get restantes => (metaKcal - kcal).clamp(0, double.infinity);
}

class InicioScreen extends StatelessWidget {
  const InicioScreen({
    super.key,
    required this.data,
    this.onNotificaciones,
    this.onAgua,
    this.onAyuno,
    this.onVerDiario,
    this.onQueCeno,
    this.onAnadirCena,
    this.onPlanComidas,
    this.onEntrenador,
    this.onChat,
  });

  final InicioData data;
  final VoidCallback? onNotificaciones;

  /// Recibe el nuevo número de vasos.
  final ValueChanged<int>? onAgua;
  final VoidCallback? onAyuno;
  final VoidCallback? onVerDiario;
  final VoidCallback? onQueCeno;
  final VoidCallback? onAnadirCena;
  final VoidCallback? onPlanComidas;
  final VoidCallback? onEntrenador;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final d = data;
    return ListView(
      padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, NeuInsets.underTabBar(context)),
      children: [
        _Saludo(nombre: d.nombre, fecha: d.fecha, avatar: d.avatar, onNotificaciones: onNotificaciones),
        const SizedBox(height: 22),
        _Calorias(data: d),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: MacroBar(label: 'Proteína', value: d.proteina, goal: d.metaProteina, color: c.protein),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: MacroBar(label: 'Carbos', value: d.carb, goal: d.metaCarb, color: c.carbs),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: MacroBar(label: 'Grasas', value: d.grasa, goal: d.metaGrasa, color: c.fat),
            ),
          ],
        ),
        const SizedBox(height: 22),
        AguaCard(vasos: d.vasosAgua, metaL: d.metaAguaL, onChanged: onAgua),
        const SizedBox(height: 22),
        if (d.ayuno != null) ...[
          NeuCard(
            radius: 22,
            padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
            onTap: onAyuno,
            child: Row(
              children: [
                NeuIconWell(icon: Ico.timer, color: c.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ayuno 16:8', style: NeuText.sans(13, color: c.textMuted)),
                      const SizedBox(height: 1),
                      Text(d.ayuno!, style: NeuText.outfit(16, color: c.text)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                NeuIcon(Ico.chevron, size: 16, color: c.textMuted, stroke: 2.2),
              ],
            ),
          ),
          const SizedBox(height: 22),
        ],
        if (onPlanComidas != null || onEntrenador != null) ...[
          Row(
            children: [
              if (onPlanComidas != null)
                Expanded(
                  child: _Atajo(icono: Ico.menu, titulo: 'Plan de comidas', pista: 'Tu menú sugerido', onTap: onPlanComidas!),
                ),
              if (onPlanComidas != null && onEntrenador != null) const SizedBox(width: 14),
              if (onEntrenador != null)
                Expanded(
                  child: _Atajo(
                    icono: Ico.path('M6.5 6.5v11M17.5 6.5v11M3.5 9v6M20.5 9v6M6.5 12h11'),
                    titulo: 'Entrenador',
                    pista: 'Tu rutina del gym',
                    onTap: onEntrenador!,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
        ],
        if (onChat != null) ...[
          _Atajo(icono: Ico.smile, titulo: 'Habla con tu coach', pista: 'Dudas de comida y entreno, con respuesta al momento', onTap: onChat!),
          const SizedBox(height: 22),
        ],
        SectionTitle(
          'Comidas de hoy',
          size: 18,
          action: onVerDiario == null ? null : NeuLink('Ver diario', onTap: onVerDiario!),
        ),
        const SizedBox(height: 14),
        for (final comida in d.comidas) ...[_FilaComida(comida: comida), const SizedBox(height: 14)],
        if (!d.cenaRegistrada) _CenaVacia(onQueCeno: onQueCeno, onAnadir: onAnadirCena),
      ],
    );
  }
}

class _Atajo extends StatelessWidget {
  const _Atajo({required this.icono, required this.titulo, required this.pista, required this.onTap});

  final String icono;
  final String titulo;
  final String pista;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeuIconWell(icon: icono, color: c.accent),
          const SizedBox(height: 10),
          Text(titulo, style: NeuText.sans(14, weight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 1),
          Text(pista, style: NeuText.sans(12, color: c.textMuted)),
        ],
      ),
    );
  }
}

class _Saludo extends StatelessWidget {
  const _Saludo({required this.nombre, required this.fecha, required this.avatar, required this.onNotificaciones});

  final String nombre;
  final DateTime fecha;
  final String? avatar;
  final VoidCallback? onNotificaciones;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Row(
      children: [
        NeuBox.raised(
          context,
          n: 5,
          width: 50,
          height: 50,
          circle: true,
          padding: const EdgeInsets.all(3),
          child: ClipOval(
            child: avatar == null
                ? ColoredBox(
                    color: c.divider,
                    child: Center(child: NeuIcon(Ico.user, size: 22, color: c.textMuted)),
                  )
                : avatarImagen(avatar!),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fechaLarga(fecha), style: NeuText.sans(13, color: c.textMuted)),
              const SizedBox(height: 2),
              Text('Hola, $nombre', style: NeuText.outfit(21, color: c.text)),
            ],
          ),
        ),
        const SizedBox(width: 14),
        NeuIconButton(icon: Ico.bell, label: 'Notificaciones', stroke: 1.8, onPressed: onNotificaciones),
      ],
    );
  }
}

class _Calorias extends StatelessWidget {
  const _Calorias({required this.data});

  final InicioData data;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final d = data;
    final u = context.unidades;
    Widget dato(String label, String value, String unit, [Color? color]) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: NeuText.sans(12, color: c.textMuted)),
        const SizedBox(height: 2),
        ValueWithUnit(value, unit, color: color),
      ],
    );
    return Semantics(
      label: '${miles(d.restantes)} kilocalorías restantes de ${miles(d.metaKcal)}',
      child: NeuCard(
        radius: 28,
        depth: 9,
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            NeuBox.inset(
              context,
              n: 6,
              width: 158,
              height: 158,
              circle: true,
              child: ProgressRing(
                value: d.metaKcal == 0 ? 0 : d.kcal / d.metaKcal,
                size: 158,
                radius: 62,
                stroke: 12,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      u.valorEnergia(d.restantes),
                      style: NeuText.outfit(32, weight: FontWeight.w700, color: c.text, height: 1),
                    ),
                    const SizedBox(height: 4),
                    Text('${u.unidadEnergia} restantes', style: NeuText.sans(12, color: c.textMuted)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  dato('Meta diaria', u.valorEnergia(d.metaKcal), u.unidadEnergia),
                  const SizedBox(height: 14),
                  dato('Consumidas', u.valorEnergia(d.kcal), u.unidadEnergia, c.accent),
                  const SizedBox(height: 14),
                  dato(u.onzas ? 'Cantidad hoy' : 'Gramos hoy', u.valorComida(d.gramos), u.unidadComida),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de agua con vasos de 250 ml. También se usa en Diario.
class AguaCard extends StatelessWidget {
  const AguaCard({super.key, required this.vasos, required this.metaL, this.onChanged, this.totalVasos = 10});

  final int vasos;
  final double metaL;
  final ValueChanged<int>? onChanged;
  final int totalVasos;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final u = context.unidades;
    final (actual, unidad) = u.agua(vasos * 0.25);
    final (meta, _) = u.agua(metaL);
    return NeuCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              NeuIconWell(icon: Ico.drop, color: c.water),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Agua', style: NeuText.sans(13, color: c.textMuted)),
                    const SizedBox(height: 1),
                    Semantics(
                      label: '$actual de $meta ${unidad == 'L' ? 'litros' : 'onzas líquidas'}',
                      excludeSemantics: true,
                      child: ValueWithUnit(actual, '/ $meta $unidad', size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              NeuIconButton(
                icon: Ico.minus,
                label: 'Quitar un vaso',
                size: 40,
                iconSize: 16,
                depth: 4,
                stroke: 2.4,
                onPressed: onChanged == null || vasos == 0 ? null : () => onChanged!(vasos - 1),
              ),
              const SizedBox(width: 12),
              NeuIconButton(
                icon: Ico.plus,
                label: 'Añadir un vaso de 250 ml',
                size: 40,
                iconSize: 16,
                depth: 4,
                stroke: 2.4,
                fill: c.water,
                color: c.onWater,
                onPressed: onChanged == null || vasos >= totalVasos ? null : () => onChanged!(vasos + 1),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < totalVasos; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(child: _Vaso(lleno: i < vasos)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Vaso extends StatelessWidget {
  const _Vaso({required this.lleno});

  final bool lleno;

  static const _forma = BorderRadius.only(
    topLeft: Radius.circular(6),
    topRight: Radius.circular(6),
    bottomLeft: Radius.circular(8),
    bottomRight: Radius.circular(8),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return lleno
        ? NeuBox(height: 22, borderRadius: _forma, color: c.waterLight)
        : NeuBox(height: 22, borderRadius: _forma, color: c.bg, insetShadows: Neu.inset(c, 2));
  }
}

class _FilaComida extends StatelessWidget {
  const _FilaComida({required this.comida});

  final ComidaResumen comida;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          if (comida.imagen != null)
            FoodThumb(comida.imagen!, semanticLabel: comida.detalle)
          else
            NeuIconWell(icon: Ico.basket, color: c.accent, size: 48, radius: 14, iconSize: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comida.titulo,
                  style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                ),
                const SizedBox(height: 2),
                Text(
                  '${comida.detalle} · ${context.unidades.comida(comida.gramos)}',
                  style: NeuText.sans(13, color: c.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          ValueWithUnit(
            context.unidades.valorEnergia(comida.kcal),
            context.unidades.unidadEnergia,
            size: 16,
            unitSize: 12,
          ),
        ],
      ),
    );
  }
}

class _CenaVacia extends StatelessWidget {
  const _CenaVacia({required this.onQueCeno, required this.onAnadir});

  final VoidCallback? onQueCeno;
  final VoidCallback? onAnadir;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return NeuCard(
      inset: true,
      depth: 4,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          NeuIconWell(icon: Ico.moon, color: c.fat, size: 44, radius: 14, iconSize: 22, stroke: 1.8),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cena',
                  style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                ),
                const SizedBox(height: 2),
                NeuLink('¿Qué ceno? Ver ideas ›', fontSize: 13, onTap: onQueCeno ?? () {}),
              ],
            ),
          ),
          NeuIconButton(
            icon: Ico.plus,
            label: 'Añadir cena',
            size: 40,
            iconSize: 18,
            depth: 4,
            stroke: 2.2,
            color: c.accent,
            onPressed: onAnadir,
          ),
        ],
      ),
    );
  }
}
