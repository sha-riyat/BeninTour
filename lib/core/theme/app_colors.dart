import 'package:material_ui/material_ui.dart';

/// Système de surfaces « Galerie Pure & Vermillon Latérite » (Règle du 95 / 5).
/// 95 % de toile neutre (blanc pur / craie froide en clair, obsidienne en sombre)
/// pour laisser respirer la photographie, et 1 seul accent franc (#E54826).
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.canvas,
    required this.canvasSubtle,
    required this.surface,
    required this.surfaceElevated,
    required this.hairline,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.accent,
    required this.accentSoft,
    required this.glassFill,
    required this.glassBorder,
    required this.scrim,
  });

  /// Toile principale (95 % de l'écran).
  final Color canvas;

  /// Surface secondaire subtile (inputs Spotlight, capsules passives, slots vides).
  final Color canvasSubtle;

  /// Feuilles modales & panneaux glissants.
  final Color surface;

  /// Cartes flottantes ou menus surélevés.
  final Color surfaceElevated;

  /// Filet structurel ultra-fin (0.5–1 px).
  final Color hairline;

  /// Encre primaire haute lisibilité.
  final Color ink;

  /// Métadonnées secondaires (2ᵉ ligne sous photo : Ville · Catégorie).
  final Color inkSecondary;

  /// Placeholders, compteurs discrets et éléments inactifs.
  final Color inkTertiary;

  /// Accent signature unique (« 1 Accent = 1 Rôle ») : Vermillon Latérite vif.
  final Color accent;

  /// Lavis très léger d'encre vermillon (tampons validés, surbrillance douce).
  final Color accentSoft;

  /// Remplissage translucide des capsules en verre dépoli.
  final Color glassFill;

  /// Bordure spéculaire fine des capsules en verre dépoli.
  final Color glassBorder;

  /// Voile sombre derrière les modales.
  final Color scrim;

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFFFFFFF),
    canvasSubtle: Color(0xFFF5F6F8),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    hairline: Color(0xFFECEEF2),
    ink: Color(0xFF0F1115),
    inkSecondary: Color(0xFF5C6270),
    inkTertiary: Color(0xFF949BA8),
    accent: Color(0xFFE54826),
    accentSoft: Color(0xFFFFF1EE),
    glassFill: Color(0xDBFFFFFF),
    glassBorder: Color(0x160F1115),
    scrim: Color(0x660A0C10),
  );

  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF0A0C0F),
    canvasSubtle: Color(0xFF14171D),
    surface: Color(0xFF111318),
    surfaceElevated: Color(0xFF181B22),
    hairline: Color(0xFF222630),
    ink: Color(0xFFF5F6F8),
    inkSecondary: Color(0xFF9AA1B0),
    inkTertiary: Color(0xFF626978),
    accent: Color(0xFFF05A38),
    accentSoft: Color(0xFF2A1612),
    glassFill: Color(0xCF161920),
    glassBorder: Color(0x1FFFFFFF),
    scrim: Color(0x99000000),
  );

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? canvasSubtle,
    Color? surface,
    Color? surfaceElevated,
    Color? hairline,
    Color? ink,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? accent,
    Color? accentSoft,
    Color? glassFill,
    Color? glassBorder,
    Color? scrim,
  }) {
    return AppPalette(
      canvas: canvas ?? this.canvas,
      canvasSubtle: canvasSubtle ?? this.canvasSubtle,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      hairline: hairline ?? this.hairline,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkTertiary: inkTertiary ?? this.inkTertiary,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      canvasSubtle: Color.lerp(canvasSubtle, other.canvasSubtle, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
