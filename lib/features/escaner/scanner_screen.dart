import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/unidades.dart';
import '../../widgets/neu/neu.dart';
import '../buscar/crear_alimento_screen.dart';
import '../onboarding/onboarding_widgets.dart';
import 'detalle_screen.dart';
import 'escaneo.dart';
import 'escaner_scope.dart';
import 'historial_screen.dart';
import 'plato_screen.dart';
import 'porcion_3d_screen.dart';
import 'servicios_escaner.dart';
import 'voz_screen.dart';

/// 12 · Escáner.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, this.resultadoInicial, this.modoInicial = ModoEscaneo.comida});

  /// Para las vistas previas: abre ya con un resultado.
  final ResultadoEscaneo? resultadoInicial;
  final ModoEscaneo modoInicial;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  late final CamaraControl _cam;
  late ModoEscaneo _modo = widget.modoInicial;
  late ResultadoEscaneo? _resultado = widget.resultadoInicial;
  bool _flash = false;
  bool _analizando = false;

  @override
  void initState() {
    super.initState();
    _cam = EscanerScope.of(context).crearCamara()
      ..addListener(_refrescar)
      ..iniciar();
  }

  void _refrescar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _cam
      ..removeListener(_refrescar)
      ..dispose();
    super.dispose();
  }

  Future<void> _analizar(Uint8List? foto) async {
    final scope = EscanerScope.of(context);
    setState(() => _analizando = true);
    try {
      var r = await scope.reconocimiento.reconocer(foto, _modo);
      try {
        r = await scope.escaneos.guardar(r);
      } catch (_) {
        // El historial es secundario: el resultado se muestra igual.
      }
      if (mounted) setState(() => _resultado = r);
    } on ReconocimientoFallo catch (e) {
      if (mounted) avisar(context, e.mensaje);
    } catch (_) {
      if (mounted) avisar(context, 'No pudimos analizar la foto. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _analizando = false);
    }
  }

  Future<void> _disparar() async {
    if (_analizando) return;
    if (_resultado != null) return _ver();
    try {
      final foto = await _cam.capturar();
      if (foto == null && _cam.error != null) {
        if (mounted) avisar(context, _cam.error!);
        return;
      }
      await _analizar(foto);
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo tomar la foto.');
    }
  }

  Future<void> _galeria() async {
    if (_analizando) return;
    final foto = await EscanerScope.of(context).elegirDeGaleria();
    if (foto != null) await _analizar(foto);
  }

  void _ver() {
    final r = _resultado;
    if (r == null) return;
    final Widget destino = switch (r.tipo) {
      TipoEscaneo.plato => PlatoScreen(resultado: r),
      TipoEscaneo.alimento || TipoEscaneo.codigo => DetalleScreen(resultado: r),
      // La etiqueta rellena el formulario de Crear alimento.
      TipoEscaneo.etiqueta => CrearAlimentoScreen(inicial: DatosAlimento.deIngrediente(r.ingredientes.first)),
    };
    Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => destino)).then((_) {
      // Al volver del resultado («Reescanear», «Corregir»), se escanea de nuevo.
      if (mounted) setState(() => _resultado = null);
    });
  }

  void _cambiarModo(ModoEscaneo m) => setState(() {
    _modo = m;
    _resultado = null;
  });

  Future<void> _cambiarFlash() async {
    setState(() => _flash = !_flash);
    if (await _cam.flash(_flash) || !mounted) return;
    setState(() => _flash = false);
    avisar(context, 'Esta cámara no tiene flash.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final top = NeuInsets.top(context);
    final abajo = NeuInsets.bottom(context, 32);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          // Lo que no es visor mide 366 px en el diseño; el visor usa el resto
          // hasta sus 450 px (430 de imagen más el marco).
          final visor = (box.maxHeight - top - abajo - 48 - 56 - 18 - 96 - 22 * 5).clamp(240.0, 450.0);
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, top, 24, abajo),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const NeuBackButton(),
                    Expanded(
                      child: Center(
                        child: Semantics(
                          header: true,
                          child: Text('Escanear comida', style: NeuText.outfit(19, color: c.text)),
                        ),
                      ),
                    ),
                    _BotonFlash(encendido: _flash, onTap: _cambiarFlash),
                  ],
                ),
                const SizedBox(height: 22),
                NeuBox.inset(
                  context,
                  n: 7,
                  radius: 34,
                  height: visor,
                  padding: const EdgeInsets.all(10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: _Visor(
                      cam: _cam,
                      modo: _modo,
                      resultado: _resultado,
                      analizando: _analizando,
                      flash: _flash,
                      onVer: _ver,
                      on3D: () =>
                          Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => const Porcion3DScreen())),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _Modos(
                  modo: _modo,
                  onModo: _cambiarModo,
                  onVoz: () => Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => const VozScreen())),
                ),
                const SizedBox(height: 22),
                Text(
                  _modo.pista,
                  textAlign: TextAlign.center,
                  style: NeuText.sans(14, color: c.textMuted),
                ),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _BotonCuadrado(icono: Ico.image, label: 'Elegir de la galería', onTap: _galeria),
                      _Disparador(label: _resultado == null ? 'Tomar foto' : 'Ver resultado', onTap: _disparar),
                      _BotonCuadrado(
                        icono: Ico.history,
                        label: 'Escaneos recientes',
                        onTap: () =>
                            Navigator.of(context)
                                .push(CupertinoPageRoute<void>(builder: (_) => const HistorialScreen())),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Colores de lo que va encima de la foto (etiquetas y tarjeta).
({Color fondo, Color texto, Color pozo, Color muted}) _sobreFoto(BuildContext context) {
  final oscuro = Theme.of(context).brightness == Brightness.dark;
  final c = context.neu;
  return oscuro
      ? (fondo: const Color(0xE6181E1B), texto: c.text, pozo: const Color(0xFF24412F), muted: c.textMuted)
      : (fondo: const Color(0xFFFFFFFF), texto: c.text, pozo: const Color(0xFFDCEFE2), muted: c.textMuted);
}

class _Visor extends StatelessWidget {
  const _Visor({
    required this.cam,
    required this.modo,
    required this.resultado,
    required this.analizando,
    required this.flash,
    required this.onVer,
    required this.on3D,
  });

  final CamaraControl cam;
  final ModoEscaneo modo;
  final ResultadoEscaneo? resultado;
  final bool analizando;
  final bool flash;
  final VoidCallback onVer;
  final VoidCallback on3D;

  @override
  Widget build(BuildContext context) {
    final sobre = _sobreFoto(context);
    final r = resultado;
    final comida = modo == ModoEscaneo.comida;
    // Las posiciones de ejemplo solo tienen sentido sobre la foto de ejemplo.
    final marcas = r != null && comida && (!r.simulado || r.foto is AssetImage);

    Widget fondo;
    if (r?.foto != null) {
      fondo = FotoConMarcas(
        imagen: r!.foto!,
        marcas: [
          if (marcas)
            for (final i in r.ingredientes)
              if (i.posicion != null)
                (i.posicion!, _Etiqueta(texto: _corto(i.nombre), fondo: sobre.fondo, color: sobre.texto)),
        ],
      );
    } else if (cam.error != null) {
      fondo = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            cam.error!,
            textAlign: TextAlign.center,
            style: NeuText.sans(14, color: const Color(0xFFE6EEE8)),
          ),
        ),
      );
    } else {
      fondo = cam.visor();
    }

    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: Color(0xFF26302A))),
        Positioned.fill(child: fondo),
        if (flash)
          const Positioned.fill(
            child: IgnorePointer(child: ColoredBox(color: Color(0x2EFFFAE1))),
          ),
        // Esquinas del encuadre.
        const Positioned(left: 40, top: 60, child: _Esquina(arriba: true, izquierda: true)),
        const Positioned(right: 40, top: 60, child: _Esquina(arriba: true, izquierda: false)),
        const Positioned(left: 40, bottom: 90, child: _Esquina(arriba: false, izquierda: true)),
        const Positioned(right: 40, bottom: 90, child: _Esquina(arriba: false, izquierda: false)),
        Positioned(
          left: 44,
          right: 44,
          top: 210,
          child: Container(
            height: 2,
            decoration: const BoxDecoration(
              color: Color(0xFF9FD8AE),
              boxShadow: [BoxShadow(color: Color(0xFF9FD8AE), blurRadius: 12)],
            ),
          ),
        ),
        if (comida)
          Positioned(
            top: 14,
            left: 0,
            right: 0,
            child: Center(
              child: Semantics(
                button: true,
                child: GestureDetector(
                  onTap: on3D,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: sobre.fondo.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NeuIcon(Ico.cube, size: 16, color: sobre.texto),
                        const SizedBox(width: 6),
                        Text(
                          'Medir porción',
                          style: NeuText.sans(13, weight: FontWeight.w700, color: sobre.texto),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (analizando || r != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: _TarjetaResultado(resultado: analizando ? null : r, onVer: onVer),
          ),
      ],
    );
  }

  /// «Pechuga de pollo» → «Pollo» para las etiquetas sobre la foto.
  static String _corto(String nombre) {
    const cortos = {
      'Pechuga de pollo': 'Pollo',
      'Huevo cocido': 'Huevo',
      'Tomates cherry': 'Tomate',
      'Brócoli al vapor': 'Brócoli',
      'Champiñones salteados': 'Champiñón',
    };
    return cortos[nombre] ?? nombre.split(' ').first;
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.texto, required this.fondo, required this.color});

  final String texto;
  final Color fondo;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: fondo.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(10)),
    child: Text(
      texto,
      style: NeuText.sans(12, weight: FontWeight.w600, color: color),
    ),
  );
}

class _Esquina extends StatelessWidget {
  const _Esquina({required this.arriba, required this.izquierda});

  final bool arriba;
  final bool izquierda;

  @override
  Widget build(BuildContext context) {
    const lado = BorderSide(color: Color(0xFFFFFFFF), width: 4);
    const r = Radius.circular(18);
    return IgnorePointer(
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          border: Border(
            top: arriba ? lado : BorderSide.none,
            bottom: arriba ? BorderSide.none : lado,
            left: izquierda ? lado : BorderSide.none,
            right: izquierda ? BorderSide.none : lado,
          ),
          borderRadius: BorderRadius.only(
            topLeft: arriba && izquierda ? r : Radius.zero,
            topRight: arriba && !izquierda ? r : Radius.zero,
            bottomLeft: !arriba && izquierda ? r : Radius.zero,
            bottomRight: !arriba && !izquierda ? r : Radius.zero,
          ),
        ),
      ),
    );
  }
}

class _TarjetaResultado extends StatelessWidget {
  const _TarjetaResultado({required this.resultado, required this.onVer});

  /// Nulo mientras se analiza.
  final ResultadoEscaneo? resultado;
  final VoidCallback onVer;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    final sobre = _sobreFoto(context);
    final r = resultado;
    final (titulo, sub) = r == null
        ? ('Analizando…', 'Buscando alimentos en la foto')
        : switch (r.tipo) {
            TipoEscaneo.plato => (
              '${r.ingredientes.length} ingredientes detectados',
              'Plato completo · ~${context.unidades.comida(r.gramos)} estimados',
            ),
            TipoEscaneo.alimento => ('Alimento detectado', '${r.nombre} · ${context.unidades.comida(r.gramos)}'),
            TipoEscaneo.codigo => ('Producto encontrado', 'Código leído · abre su ficha nutricional'),
            TipoEscaneo.etiqueta => ('Tabla nutricional leída', 'Revisa los datos y guárdalo como alimento'),
          };
    // Con una foto propia y el reconocimiento de ejemplo, se avisa.
    final ejemplo = r != null && r.simulado && r.foto is MemoryImage;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: sobre.fondo, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: sobre.pozo, borderRadius: BorderRadius.circular(12)),
            alignment: Alignment.center,
            child: r == null
                ? SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2.2, color: c.accent))
                : NeuIcon(Ico.check, size: 18, stroke: 2.2, color: c.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: NeuText.sans(14, weight: FontWeight.w600, color: sobre.texto),
                ),
                const SizedBox(height: 1),
                Text(
                  ejemplo ? 'Datos de ejemplo: la IA de reconocimiento llega pronto' : sub,
                  style: NeuText.sans(12, color: sobre.muted),
                ),
              ],
            ),
          ),
          if (r != null) ...[
            const SizedBox(width: 12),
            NeuLink('Ver', onTap: onVer, padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8)),
          ],
        ],
      ),
    );
  }
}

class _BotonFlash extends StatelessWidget {
  const _BotonFlash({required this.encendido, required this.onTap});

  final bool encendido;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      toggled: encendido,
      label: 'Flash',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: NeuBox(
          width: 48,
          height: 48,
          circle: true,
          color: encendido ? c.carbs : c.bg,
          shadows: encendido ? null : Neu.raised(c, 5),
          insetShadows: encendido ? const [NeuShadow(3, 3, 6, Color(0x2E000000))] : null,
          alignment: Alignment.center,
          child: NeuIcon(
            Ico.flash,
            size: 20,
            stroke: 1.9,
            color: encendido ? const Color(0xFFFFFFFF) : c.text,
            fill: encendido ? const Color(0xFFFFFFFF) : null,
          ),
        ),
      ),
    );
  }
}

class _Modos extends StatelessWidget {
  const _Modos({required this.modo, required this.onModo, required this.onVoz});

  final ModoEscaneo modo;
  final ValueChanged<ModoEscaneo> onModo;
  final VoidCallback onVoz;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    Widget opcion(ModoEscaneo m) {
      final on = m == modo;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onModo(m),
            child: NeuBox(
              height: 44,
              radius: 15,
              color: on ? c.bg : const Color(0x00000000),
              shadows: on ? Neu.raised(c, 4) : const [],
              alignment: Alignment.center,
              child: Text(
                m.nombre,
                style: NeuText.sans(
                  14,
                  weight: on ? FontWeight.w600 : FontWeight.w500,
                  color: on ? c.accent : c.textMuted,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return NeuBox.inset(
      context,
      n: 4,
      radius: 20,
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          for (final m in ModoEscaneo.values) ...[opcion(m), const SizedBox(width: 6)],
          Expanded(
            child: Semantics(
              button: true,
              label: 'Voz',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onVoz,
                child: SizedBox(
                  height: 44,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      NeuIcon(Ico.mic, size: 14, stroke: 2.2, color: c.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        'Voz',
                        style: NeuText.sans(14, weight: FontWeight.w500, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonCuadrado extends StatelessWidget {
  const _BotonCuadrado({required this.icono, required this.label, required this.onTap});

  final String icono;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      child: NeuBox.raised(
        context,
        n: 5,
        width: 56,
        height: 56,
        radius: 18,
        alignment: Alignment.center,
        child: NeuIcon(icono, size: 22, stroke: 1.8, color: context.neu.text),
      ),
    ),
  );
}

class _Disparador extends StatelessWidget {
  const _Disparador({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.neu;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: NeuBox.raised(
          context,
          n: 9,
          width: 96,
          height: 96,
          circle: true,
          alignment: Alignment.center,
          child: NeuBox.inset(
            context,
            n: 4,
            width: 70,
            height: 70,
            circle: true,
            alignment: Alignment.center,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );
  }
}
