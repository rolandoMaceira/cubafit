import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/fechas.dart';
import '../../core/unidades.dart';
import '../../data/diario_store.dart' show soloDia;
import '../../widgets/neu/neu.dart';
import '../onboarding/onboarding_widgets.dart';
import 'detalle_screen.dart';
import 'escaneo.dart';
import 'escaner_scope.dart';
import 'plato_screen.dart';

enum _Filtro { todos, camara, codigo }

/// 16 · Escaneos recientes.
class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key, this.hoy});

  /// Para agrupar por «Hoy» y «Ayer» (por defecto, la fecha actual).
  final DateTime? hoy;

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  _Filtro _filtro = _Filtro.todos;
  late final Future<List<ResultadoEscaneo>> _carga = EscanerScope.of(context).escaneos.recientes();

  static const _plato = 'M3 12h18a9 9 0 0 1-18 0Z';
  static const _codigo = 'M4 6v12M8 6v12M12 6v12M15 6v12M20 6v12';
  static const _fruta = 'M12 7c-1.5-2-5-2-6 1.5S7 20 12 18c5 2 7-6 6-9.5S13.5 5 12 7ZM12 7c0-2 1-3 2.5-3.5';

  bool _pasa(ResultadoEscaneo r) => switch (_filtro) {
    _Filtro.todos => true,
    _Filtro.camara => r.tipo == TipoEscaneo.plato || r.tipo == TipoEscaneo.alimento,
    _Filtro.codigo => r.tipo == TipoEscaneo.codigo || r.tipo == TipoEscaneo.etiqueta,
  };

  String _grupo(DateTime f) {
    final hoy = soloDia(widget.hoy ?? DateTime.now());
    final dias = hoy.difference(soloDia(f)).inDays;
    if (dias == 0) return 'Hoy';
    if (dias == 1) return 'Ayer';
    return fechaCorta(f);
  }

  String _meta(ResultadoEscaneo r) {
    final hoy = soloDia(widget.hoy ?? DateTime.now());
    final f = r.fecha;
    final hora = f != null && soloDia(f) == hoy ? ' · ${f.hour}:${f.minute.toString().padLeft(2, '0')}' : '';
    final g = context.unidades.comida(r.gramos);
    return switch (r.tipo) {
      TipoEscaneo.plato => '${r.ingredientes.length} ingredientes · $g$hora',
      TipoEscaneo.alimento => '$g$hora',
      TipoEscaneo.codigo => 'Código de barras · $g',
      TipoEscaneo.etiqueta => 'Etiqueta · $g',
    };
  }

  void _abrir(ResultadoEscaneo r) {
    final Widget? destino = switch (r.tipo) {
      TipoEscaneo.plato => PlatoScreen(resultado: r),
      TipoEscaneo.alimento || TipoEscaneo.codigo => DetalleScreen(resultado: r),
      TipoEscaneo.etiqueta => null,
    };
    if (destino == null) return avisar(context, 'Crear el alimento desde la etiqueta llega pronto.');
    Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => destino));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, NeuInsets.top(context), 24, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    const NeuBackButton(label: 'Volver al escáner'),
                    Expanded(
                      child: Center(
                        child: Semantics(
                          header: true,
                          child: Text('Escaneos recientes', style: NeuText.outfit(19, color: c.text)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 16),
                NeuSegmented<_Filtro>(
                  options: _Filtro.values,
                  selected: _filtro,
                  height: 40,
                  fontSize: 14,
                  labelOf: (f) => switch (f) {
                    _Filtro.todos => 'Todos',
                    _Filtro.camara => 'Cámara',
                    _Filtro.codigo => 'Código',
                  },
                  onChanged: (f) => setState(() => _filtro = f),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<ResultadoEscaneo>>(
              future: _carga,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return Center(child: CircularProgressIndicator(color: c.accent));
                }
                if (snap.hasError) {
                  return _Vacio('No pudimos cargar tus escaneos. Revisa tu conexión.');
                }
                final lista = snap.data!.where(_pasa).toList();
                if (lista.isEmpty) return const _Vacio('Aún no has escaneado nada de este tipo.');
                final hijos = <Widget>[];
                String? grupo;
                for (final r in lista) {
                  final g = _grupo(r.fecha ?? DateTime.now());
                  if (g != grupo) {
                    grupo = g;
                    hijos.add(
                      Padding(
                        padding: EdgeInsets.only(top: hijos.isEmpty ? 6 : 18, bottom: 12),
                        child: Text(
                          g,
                          style: NeuText.sans(13, weight: FontWeight.w600, color: c.textMuted),
                        ),
                      ),
                    );
                  } else {
                    hijos.add(const SizedBox(height: 12));
                  }
                  hijos.add(_Fila(resultado: r, meta: _meta(r), icono: _icono(r), onTap: () => _abrir(r)));
                }
                return ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: hijos);
              },
            ),
          ),
        ],
      ),
    );
  }

  (String, Color) _icono(ResultadoEscaneo r) {
    final c = context.neu;
    return switch (r.tipo) {
      TipoEscaneo.plato => (_plato, c.accent),
      TipoEscaneo.alimento => (_fruta, c.protein),
      TipoEscaneo.codigo || TipoEscaneo.etiqueta => (_codigo, c.fat),
    };
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
    children: [
      NeuCard(
        inset: true,
        depth: 5,
        radius: 22,
        padding: const EdgeInsets.all(24),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: NeuText.sans(14, color: context.neu.textMuted),
        ),
      ),
    ],
  );
}

class _Fila extends StatelessWidget {
  const _Fila({required this.resultado, required this.meta, required this.icono, required this.onTap});

  final ResultadoEscaneo resultado;
  final String meta;
  final (String, Color) icono;
  final VoidCallback onTap;

  static const _tipos = {
    TipoEscaneo.plato: 'Plato',
    TipoEscaneo.alimento: 'Alimento',
    TipoEscaneo.codigo: 'Código',
    TipoEscaneo.etiqueta: 'Etiqueta',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final r = resultado;
    return NeuCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
      child: Row(
        children: [
          NeuBox(
            width: 60,
            height: 60,
            radius: 16,
            clip: true,
            color: r.foto == null ? c.bg : const Color(0xFFFFFFFF),
            insetShadows: Neu.inset(c, 3),
            alignment: Alignment.center,
            child: r.foto == null
                ? NeuIcon(Ico.path(icono.$1), size: 24, stroke: 1.9, color: icono.$2)
                : Image(image: r.foto!, fit: BoxFit.cover, width: 60, height: 60, excludeFromSemantics: true),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.nombre,
                  style: NeuText.sans(15, weight: FontWeight.w600, color: c.text),
                ),
                const SizedBox(height: 3),
                Text(meta, style: NeuText.sans(12, color: c.textMuted)),
                const SizedBox(height: 3),
                NeuChip(
                  label: _tipos[r.tipo]!,
                  color: c.textSoft,
                  fontSize: 11,
                  radius: 8,
                  depth: 2,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(context.unidades.energia(r.total.kcal), style: NeuText.outfit(15, color: c.text)),
        ],
      ),
    );
  }
}
