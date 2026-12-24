import 'package:material_ui/material_ui.dart';

/// Catégories officielles des sites touristiques du Bénin (source unique de vérité).
enum PlaceCategory {
  monument(
    slug: 'monument',
    label: 'Monuments',
    singularLabel: 'Monument',
    vibeLabel: 'Mémoire & Statues',
    icon: Icons.account_balance_rounded,
    color: Color(0xFFC45A36), // Terre cuite d'Abomey
  ),
  museum(
    slug: 'museum',
    label: 'Musées',
    singularLabel: 'Musée',
    vibeLabel: 'Arts & Trésors',
    icon: Icons.museum_rounded,
    color: Color(0xFF7B435B), // Prune royale
  ),
  heritage(
    slug: 'heritage',
    label: 'Patrimoine',
    singularLabel: 'Patrimoine',
    vibeLabel: 'Royaumes & Artisanat',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFFC98F1E), // Or royal Danhomè
  ),
  spiritual(
    slug: 'spiritual',
    label: 'Vodun & Foi',
    singularLabel: 'Spirituel',
    vibeLabel: 'Mystères & Sacré',
    icon: Icons.temple_hindu_rounded,
    color: Color(0xFF2B3A67), // Indigo profond
  ),
  nature(
    slug: 'nature',
    label: 'Nature',
    singularLabel: 'Site naturel',
    vibeLabel: 'Cascades & Collines',
    icon: Icons.terrain_rounded,
    color: Color(0xFF1F6347), // Vert forêt
  ),
  park(
    slug: 'park',
    label: 'Parcs & Safaris',
    singularLabel: 'Parc & Faune',
    vibeLabel: 'Savane & Faune',
    icon: Icons.pets_rounded,
    color: Color(0xFF3E6B2C), // Olive savane
  ),
  beach(
    slug: 'beach',
    label: 'Plages',
    singularLabel: 'Plage & Littoral',
    vibeLabel: 'Océan & Lagunes',
    icon: Icons.beach_access_rounded,
    color: Color(0xFF1D5C63), // Bleu lagune
  );

  const PlaceCategory({
    required this.slug,
    required this.label,
    required this.singularLabel,
    required this.vibeLabel,
    required this.icon,
    required this.color,
  });

  final String slug;
  final String label;
  final String singularLabel;
  final String vibeLabel;
  final IconData icon;
  final Color color;

  static PlaceCategory fromRaw(String? raw) {
    final normalized = (raw ?? '').toLowerCase().trim();
    for (final value in PlaceCategory.values) {
      if (value.slug == normalized ||
          value.label.toLowerCase() == normalized ||
          value.singularLabel.toLowerCase() == normalized) {
        return value;
      }
    }
    if (normalized.contains('mus')) return PlaceCategory.museum;
    if (normalized.contains('plage') || normalized.contains('littoral')) {
      return PlaceCategory.beach;
    }
    if (normalized.contains('parc') ||
        normalized.contains('safari') ||
        normalized.contains('zoo')) {
      return PlaceCategory.park;
    }
    if (normalized.contains('natur') || normalized.contains('chute')) {
      return PlaceCategory.nature;
    }
    if (normalized.contains('vod') ||
        normalized.contains('spirit') ||
        normalized.contains('cult')) {
      return PlaceCategory.spiritual;
    }
    if (normalized.contains('monument') || normalized.contains('statue')) {
      return PlaceCategory.monument;
    }
    return PlaceCategory.heritage;
  }
}
