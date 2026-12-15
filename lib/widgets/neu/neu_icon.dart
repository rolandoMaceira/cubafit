import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Íconos de trazo del diseño (lienzo de 24 × 24), copiados tal cual de
/// design/pantallas. Cada valor es el contenido del `<svg>`.
abstract final class Ico {
  static const back = '<path d="M15 18l-6-6 6-6"/>';
  static const chevron = '<path d="m9 18 6-6-6-6"/>';
  static const plus = '<path d="M12 5v14M5 12h14"/>';
  static const minus = '<path d="M5 12h14"/>';
  static const check = '<path d="M20 6 9 17l-5-5"/>';
  static const checkDouble = '<path d="M2 12.5 6.5 17 15 8.5M11 16l1 1 10-10"/>';
  static const scan =
      '<path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/>'
      '<circle cx="12" cy="12" r="3.5"/>';
  static const scanFrame =
      '<path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/>';
  static const home = '<path d="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1Z"/>';
  static const diary = '<rect x="4" y="3" width="16" height="18" rx="2"/><path d="M8 8h8M8 12h8M8 16h5"/>';
  static const form = '<rect x="4" y="3" width="16" height="18" rx="2"/><path d="M8 8h8M8 12h8M8 16h4"/>';
  static const chart = '<path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/>';
  static const user = '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>';
  static const drop = '<path d="M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11Z"/>';
  static const moon = '<path d="M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5Z"/>';
  static const history = '<path d="M3 12a9 9 0 1 0 3-6.7L3 8"/><path d="M3 3v5h5M12 7v5l3 2"/>';
  static const undo = '<path d="M3 12a9 9 0 1 0 3-6.7L3 8M3 3v5h5"/>';
  static const refresh = '<path d="M21 12a9 9 0 1 1-3-6.7L21 8"/><path d="M21 3v5h-5"/>';
  static const mic = '<rect x="9" y="2" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v4"/>';
  static const micStand =
      '<rect x="9" y="2" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v4M8 22h8"/>';
  static const flash = '<path d="M13 2 4 14h7l-1 8 9-12h-7Z"/>';
  static const bell = '<path d="M6 8a6 6 0 1 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/>';
  static const cube = '<path d="M12 2 3 7v10l9 5 9-5V7Z"/><path d="m3 7 9 5 9-5M12 12v10"/>';
  static const sun =
      '<path d="M12 3v3M12 18v3M3 12h3M18 12h3M6 6l2 2M16 16l2 2M6 18l2-2M16 8l2-2"/><circle cx="12" cy="12" r="3"/>';
  static const flame = '<path d="M12 2c1 4 5 6 5 11a5 5 0 0 1-10 0c0-2 1-3.5 2-4.5 0 2 1 3 2 3 0-4-1-6 1-9.5Z"/>';
  static const shield = '<path d="M12 3 5 6v5c0 4.5 3 8 7 10 4-2 7-5.5 7-10V6Z"/>';
  static const menu = '<path d="M4 4h12a2 2 0 0 1 2 2v14H6a2 2 0 0 1-2-2ZM8 8h6M8 12h6M8 16h4"/>';
  static const eye = '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/>';
  static const heart = '<path d="M19.5 12.6 12 20l-7.5-7.4A5 5 0 1 1 12 6a5 5 0 1 1 7.5 6.6Z"/>';
  static const camera =
      '<path d="M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3Z"/>'
      '<circle cx="12" cy="13" r="3.5"/>';
  static const bookmark = '<path d="M19 21l-7-4-7 4V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2Z"/>';
  static const image =
      '<rect x="3" y="3" width="18" height="18" rx="3"/><circle cx="9" cy="9" r="2"/><path d="m21 15-5-5L5 21"/>';
  static const search = '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>';
  static const checkCircle = '<circle cx="12" cy="12" r="9"/><path d="m8 12 3 3 5-6"/>';
  static const lock = '<rect x="4" y="10" width="16" height="11" rx="2"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/>';
  static const mail = '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/>';
  static const leaf = '<path d="M7 20c-2-3-2-7 1-10s7-3 9-6c1 5 0 9-3 12s-5 4-7 4ZM7 20l5-5"/>';
  static const timer = '<circle cx="12" cy="13" r="8"/><path d="M12 9v4l2.5 2M9 2h6"/>';
  static const share = '<path d="M12 3v12M7 8l5-5 5 5M5 14v5a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-5"/>';
  static const alert = '<path d="M12 7v6M12 17v.5"/>';
  static const basket = '<path d="M6 13h12l-1 7H7ZM4 13h16M9 13V9a3 3 0 0 1 6 0v4"/>';
  static const cart =
      '<path d="M6 6h15l-1.5 9h-12ZM6 6 5 3H2M9 20a1 1 0 1 0 0-2 1 1 0 0 0 0 2ZM18 20a1 1 0 1 0 0-2 1 1 0 0 0 0 2Z"/>';
  static const calendar = '<rect x="3" y="4" width="18" height="17" rx="2"/><path d="M8 2v4M16 2v4M3 10h18"/>';
  static const flag = '<path d="M4 21V4M4 4h12l-2 4 2 4H4"/>';
  static const smile = '<circle cx="12" cy="12" r="9"/><path d="M8 14s1.5 2 4 2 4-2 4-2M9 9h.01M15 9h.01"/>';
  static const send = '<path d="M22 2 11 13M22 2l-7 20-4-9-9-4Z"/>';
  static const edit = '<path d="M4 20h4L19 9l-4-4L4 16Z"/><path d="m13.5 6.5 4 4"/>';

  /// Íconos que los scripts del diseño generan como un solo `d`.
  static String path(String d) => '<path d="$d"/>';
}

/// Dibuja un [Ico] con trazo redondeado del color indicado.
class NeuIcon extends StatelessWidget {
  const NeuIcon(this.markup, {super.key, this.size = 20, this.color, this.stroke = 2, this.fill, this.semanticLabel});

  final String markup;
  final double size;

  /// Por defecto, el color del texto que lo rodea.
  final Color? color;
  final double stroke;
  final Color? fill;
  final String? semanticLabel;

  static String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000);
    final fillAttr = fill == null ? 'none' : _hex(fill!);
    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="$fillAttr" '
        'stroke="${_hex(c)}" stroke-opacity="${c.a}" stroke-width="$stroke" '
        'stroke-linecap="round" stroke-linejoin="round">$markup</svg>';
    return SvgPicture.string(
      svg,
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
