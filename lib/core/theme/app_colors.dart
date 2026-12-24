import 'package:material_ui/material_ui.dart';

/// Palette éditoriale « Papier Lin, Terre d'Abomey & Or Royal » (Light & Dark).
/// Conçue pour sortir du Material générique tout en célébrant l'identité du Bénin.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceVariant,
    required this.hairline,
    required this.ink,
    required this.inkMuted,
    required this.terracotta,
    required this.forest,
    required this.royalGold,
    required this.lagoon,
    required this.dockBackground,
    required this.dockForeground,
  });

  /// Fond papier lin (clair) ou obsidienne (sombre).
  final Color canvas;

  /// Cartes éditoriales & feuilles modales.
  final Color surface;

  /// Surface douce pour inputs, chips inactifs et bento secondaires.
  final Color surfaceVariant;

  /// Filets architecturaux 1 px.
  final Color hairline;

  /// Encre primaire (jamais noir pur clinique).
  final Color ink;

  /// Métadonnées, sous-titres et légendes.
  final Color inkMuted;

  /// Accent identitaire : terre rouge d'Abomey & Tata Somba.
  final Color terracotta;

  /// Accent nature & royauté : forêt de la Pendjari.
  final Color forest;

  /// Accent récompenses, UNESCO & tampons du Passeport.
  final Color royalGold;

  /// Accent littoral, Ganvié & Lac Ahémé.
  final Color lagoon;

  /// Fond de la pilule de navigation flottante.
  final Color dockBackground;

  /// Couleur d'icône/texte sur la pilule flottante.
  final Color dockForeground;

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFF5F0E6), // Papier lin chaud
    surface: Color(0xFFFAF7F2), // Ivoire d'édition
    surfaceVariant: Color(0xFFECE4D6), // Sable doux
    hairline: Color(0xFFDED4C3), // Filet pierre chaude
    ink: Color(0xFF161412), // Obsidienne chaude
    inkMuted: Color(0xFF6B655D), // Pierre grisée
    terracotta: Color(0xFFC45A36), // Terre cuite d'Abomey
    forest: Color(0xFF173B2E), // Vert forêt Pendjari
    royalGold: Color(0xFFC98F1E), // Or royal Danhomè
    lagoon: Color(0xFF1D5C63), // Bleu lagune Ganvié
    dockBackground: Color(0xEE161412), // Verre obsidienne
    dockForeground: Color(0xFFF5F0E6),
  );

  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF12110F), // Nuit d'obsidienne
    surface: Color(0xFF1C1A17), // Charbon chaud
    surfaceVariant: Color(0xFF27241F), // Pierre sombre
    hairline: Color(0xFF332F29), // Filet subtil
    ink: Color(0xFFF3EDE2), // Sable ivoire
    inkMuted: Color(0xFFA79F93), // Gris chaud
    terracotta: Color(0xFFE07A54), // Terracotta lumineuse
    forest: Color(0xFF2E7D5E), // Émeraude nocturne
    royalGold: Color(0xFFE5B34A), // Ambre royal
    lagoon: Color(0xFF4296A0), // Lagune clair
    dockBackground: Color(0xEE221F1B), // Verre sombre élevé
    dockForeground: Color(0xFFF3EDE2),
  );

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceVariant,
    Color? hairline,
    Color? ink,
    Color? inkMuted,
    Color? terracotta,
    Color? forest,
    Color? royalGold,
    Color? lagoon,
    Color? dockBackground,
    Color? dockForeground,
  }) {
    return AppPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      hairline: hairline ?? this.hairline,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      terracotta: terracotta ?? this.terracotta,
      forest: forest ?? this.forest,
      royalGold: royalGold ?? this.royalGold,
      lagoon: lagoon ?? this.lagoon,
      dockBackground: dockBackground ?? this.dockBackground,
      dockForeground: dockForeground ?? this.dockForeground,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      forest: Color.lerp(forest, other.forest, t)!,
      royalGold: Color.lerp(royalGold, other.royalGold, t)!,
      lagoon: Color.lerp(lagoon, other.lagoon, t)!,
      dockBackground: Color.lerp(dockBackground, other.dockBackground, t)!,
      dockForeground: Color.lerp(dockForeground, other.dockForeground, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
