import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Système typographique mono-famille (Plus Jakarta Sans embarquée hors-ligne)
/// à contraste de graisse net, casse naturelle et chiffres tabulaires.
class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'PlusJakartaSans';

  static ThemeData get light => _buildTheme(Brightness.light, AppPalette.light);
  static ThemeData get dark => _buildTheme(Brightness.dark, AppPalette.dark);

  /// Chiffres tabulaires alignés pour compteurs (1 / 4), distances (14 km) et index (01).
  static TextStyle tabular(
    BuildContext context, {
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double letterSpacing = -0.2,
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
      color: color ?? context.palette.inkSecondary,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  /// Titre d'écran ou de section serré à haute précision produit.
  static TextStyle headline(
    BuildContext context, {
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double height = 1.12,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing ?? -(fontSize * 0.028),
      color: color ?? context.palette.ink,
    );
  }

  static ThemeData _buildTheme(Brightness brightness, AppPalette palette) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: Colors.white,
      secondary: palette.ink,
      onSecondary: palette.canvas,
      tertiary: palette.accent,
      onTertiary: Colors.white,
      error: const Color(0xFFD93829),
      onError: Colors.white,
      surface: palette.surface,
      onSurface: palette.ink,
      surfaceContainerHighest: palette.canvasSubtle,
      outline: palette.hairline,
    );

    const textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
        height: 1.08,
      ),
      displayMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.85,
        height: 1.12,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.55,
        height: 1.18,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.45,
        height: 1.22,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 1.28,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.18,
        height: 1.28,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15.5,
        fontWeight: FontWeight.w400,
        height: 1.60,
        letterSpacing: -0.1,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.48,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
      ),
    );

    final resolvedTextTheme = textTheme.apply(
      bodyColor: palette.ink,
      displayColor: palette.ink,
    ).copyWith(
      bodyMedium: textTheme.bodyMedium?.copyWith(color: palette.inkSecondary),
      bodySmall: textTheme.bodySmall?.copyWith(color: palette.inkSecondary),
      labelSmall: textTheme.labelSmall?.copyWith(color: palette.inkTertiary),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.canvas,
      textTheme: resolvedTextTheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: palette.ink,
        titleTextStyle: resolvedTextTheme.titleMedium,
        centerTitle: false,
      ),
      dividerTheme: DividerThemeData(
        color: palette.hairline,
        thickness: 0.75,
        space: 0.75,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.canvasSubtle,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.accent, width: 1.2),
        ),
        hintStyle: TextStyle(
          fontFamily: fontFamily,
          color: palette.inkTertiary,
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          side: BorderSide(color: palette.hairline, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.15,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.ink,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: palette.canvas,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
