import 'package:flutter/material.dart';

/// Tokens del diseño neumórfico (design/HANDOFF.md). Todas las superficies
/// son del mismo color que el fondo: el relieve lo dan solo las sombras.
@immutable
class NeuColors extends ThemeExtension<NeuColors> {
  const NeuColors({
    required this.bg,
    required this.shadowDark,
    required this.shadowLight,
    required this.shadowDarkStrong,
    required this.text,
    required this.textMuted,
    required this.textSoft,
    required this.divider,
    required this.accent,
    required this.onAccent,
    required this.accentHover,
    required this.protein,
    required this.carbs,
    required this.carbsText,
    required this.fat,
    required this.water,
    required this.onWater,
    required this.waterLight,
    required this.danger,
    required this.today,
  });

  final Color bg;

  /// Sombra abajo-derecha.
  final Color shadowDark;

  /// Sombra arriba-izquierda.
  final Color shadowLight;

  /// Sombra de los botones rellenos de color.
  final Color shadowDarkStrong;
  final Color text;
  final Color textMuted;
  final Color textSoft;

  /// Separadores y pistas de anillos y barras.
  final Color divider;
  final Color accent;
  final Color onAccent;
  final Color accentHover;
  final Color protein;
  final Color carbs;

  /// Carbohidratos cuando van como texto (el amarillo no da contraste).
  final Color carbsText;
  final Color fat;
  final Color water;

  /// Ícono sobre un botón relleno de [water].
  final Color onWater;
  final Color waterLight;
  final Color danger;

  /// Día actual en las gráficas.
  final Color today;

  Color get track => divider;

  static const light = NeuColors(
    bg: Color(0xFFE7EDE8),
    shadowDark: Color(0xFFC3CDC5),
    shadowLight: Color(0xFFFFFFFF),
    shadowDarkStrong: Color(0xFFB7C2BA),
    text: Color(0xFF1D2A22),
    textMuted: Color(0xFF56645B),
    textSoft: Color(0xFF3F4C44),
    divider: Color(0xFFD5DDD7),
    accent: Color(0xFF2F7D4F),
    onAccent: Color(0xFFFFFFFF),
    accentHover: Color(0xFF24613D),
    protein: Color(0xFFD9674A),
    carbs: Color(0xFFE4A53A),
    carbsText: Color(0xFFB7862A),
    fat: Color(0xFF4F7FC4),
    water: Color(0xFF3E6FB0),
    onWater: Color(0xFFFFFFFF),
    waterLight: Color(0xFF6E9BD6),
    danger: Color(0xFFB4432A),
    today: Color(0xFF8DC39F),
  );

  static const dark = NeuColors(
    bg: Color(0xFF1E2521),
    shadowDark: Color(0xFF131815),
    shadowLight: Color(0xFF2A342E),
    shadowDarkStrong: Color(0xFF101412),
    text: Color(0xFFE6EEE8),
    textMuted: Color(0xFF9FB0A5),
    textSoft: Color(0xFFC3D0C7),
    divider: Color(0xFF2E3832),
    accent: Color(0xFF57B97B),
    onAccent: Color(0xFF0E1811),
    accentHover: Color(0xFF7CCB98),
    // En oscuro los macros conservan sus colores (MainOscuro.dc.html); los
    // tonos más claros son para cuando van como texto.
    protein: Color(0xFFD9674A),
    carbs: Color(0xFFE4A53A),
    carbsText: Color(0xFFE4B25A),
    fat: Color(0xFF4F7FC4),
    water: Color(0xFF7FA8E0),
    onWater: Color(0xFF0E1811),
    waterLight: Color(0xFF6E9BD6),
    danger: Color(0xFFE8836B),
    today: Color(0xFF7CCB98),
  );

  @override
  NeuColors copyWith() => this;

  @override
  NeuColors lerp(NeuColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return NeuColors(
      bg: l(bg, other.bg),
      shadowDark: l(shadowDark, other.shadowDark),
      shadowLight: l(shadowLight, other.shadowLight),
      shadowDarkStrong: l(shadowDarkStrong, other.shadowDarkStrong),
      text: l(text, other.text),
      textMuted: l(textMuted, other.textMuted),
      textSoft: l(textSoft, other.textSoft),
      divider: l(divider, other.divider),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      accentHover: l(accentHover, other.accentHover),
      protein: l(protein, other.protein),
      carbs: l(carbs, other.carbs),
      carbsText: l(carbsText, other.carbsText),
      fat: l(fat, other.fat),
      water: l(water, other.water),
      onWater: l(onWater, other.onWater),
      waterLight: l(waterLight, other.waterLight),
      danger: l(danger, other.danger),
      today: l(today, other.today),
    );
  }
}

extension NeuColorsX on BuildContext {
  NeuColors get neu => Theme.of(this).extension<NeuColors>()!;
}

/// Outfit para títulos y cifras; DM Sans para el texto.
abstract final class NeuText {
  static const outfitFamily = 'Outfit';
  static const sansFamily = 'DMSans';

  static TextStyle outfit(double size, {FontWeight weight = FontWeight.w600, Color? color, double? height}) =>
      TextStyle(fontFamily: outfitFamily, fontSize: size, fontWeight: weight, color: color, height: height);

  static TextStyle sans(double size, {FontWeight weight = FontWeight.w400, Color? color, double? height}) =>
      TextStyle(fontFamily: sansFamily, fontSize: size, fontWeight: weight, color: color, height: height);
}

/// Una sombra al estilo CSS: `dx dy blur color`, elevada o hundida.
@immutable
class NeuShadow {
  const NeuShadow(this.dx, this.dy, this.blur, this.color);

  final double dx;
  final double dy;
  final double blur;
  final Color color;

  /// Sigma de desenfoque equivalente al `blur` de CSS.
  double get sigma => blur / 2;

  /// [BoxShadow] cuyo desenfoque real coincide con el de CSS
  /// (Flutter convierte el radio a sigma con otra fórmula).
  BoxShadow toBoxShadow() =>
      BoxShadow(offset: Offset(dx, dy), blurRadius: sigma <= 0.5 ? 0 : (sigma - 0.5) / 0.57735, color: color);
}

/// Recetas de sombras del diseño.
abstract final class Neu {
  /// Relieve simétrico: `n n 2n oscuro, -n -n 2n claro`.
  static List<NeuShadow> raised(NeuColors c, double n, {double? blur}) => [
    NeuShadow(n, n, blur ?? 2 * n, c.shadowDark),
    NeuShadow(-n, -n, blur ?? 2 * n, c.shadowLight),
  ];

  /// Hundido: la misma receta con `inset`.
  static List<NeuShadow> inset(NeuColors c, double n, {double? blur}) => raised(c, n, blur: blur);

  /// Botones rellenos de color: `n n 14 fuerte, -n -n 12 claro`.
  static List<NeuShadow> filled(NeuColors c, {double n = 6, double darkBlur = 14, double lightBlur = 12}) => [
    NeuShadow(n, n, darkBlur, c.shadowDarkStrong),
    NeuShadow(-n, -n, lightBlur, c.shadowLight),
  ];
}

abstract final class NeuTheme {
  static ThemeData light = _build(Brightness.light, NeuColors.light);
  static ThemeData dark = _build(Brightness.dark, NeuColors.dark);

  /// Material 3 trae alturas de línea y tracking propios que se heredarían
  /// en todos los textos; el diseño usa los de la fuente (como CSS `normal`).
  static TextTheme _plainText(TextTheme t, Color color) {
    TextStyle? plain(TextStyle? s) => s == null
        ? null
        : TextStyle(
            fontFamily: NeuText.sansFamily,
            fontSize: s.fontSize,
            fontWeight: s.fontWeight,
            color: color,
            letterSpacing: 0,
          );
    return TextTheme(
      displayLarge: plain(t.displayLarge),
      displayMedium: plain(t.displayMedium),
      displaySmall: plain(t.displaySmall),
      headlineLarge: plain(t.headlineLarge),
      headlineMedium: plain(t.headlineMedium),
      headlineSmall: plain(t.headlineSmall),
      titleLarge: plain(t.titleLarge),
      titleMedium: plain(t.titleMedium),
      titleSmall: plain(t.titleSmall),
      bodyLarge: plain(t.bodyLarge),
      bodyMedium: plain(t.bodyMedium),
      bodySmall: plain(t.bodySmall),
      labelLarge: plain(t.labelLarge),
      labelMedium: plain(t.labelMedium),
      labelSmall: plain(t.labelSmall),
    );
  }

  static ThemeData _build(Brightness b, NeuColors c) {
    // La geometría de Material 2018 no fija alturas de línea; la de 2021
    // (M3) pondría 1.43 debajo de todos los textos.
    final typography = Typography.material2018();
    final base = ThemeData(brightness: b, fontFamily: NeuText.sansFamily, typography: typography);
    return ThemeData(
      brightness: b,
      typography: typography,
      fontFamily: NeuText.sansFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.accent,
        brightness: b,
        primary: c.accent,
        onPrimary: c.onAccent,
        surface: c.bg,
        onSurface: c.text,
        error: c.danger,
      ),
      scaffoldBackgroundColor: c.bg,
      extensions: [c],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: _plainText(base.textTheme, c.text),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent.withValues(alpha: 0.25),
        selectionHandleColor: c.accent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.text,
        contentTextStyle: NeuText.sans(14, color: c.bg),
        actionTextColor: c.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
