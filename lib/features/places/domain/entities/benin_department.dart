import 'package:material_ui/material_ui.dart';

import 'package:benin_tour/core/utils/string_normalizer.dart';

enum BeninZone {
  south('Sud & Littoral'),
  center('Centre & Collines'),
  north('Nord & Savanes');

  const BeninZone(this.label);
  final String label;
}

/// Les 12 départements officiels de la République du Bénin, avec leur identité
/// culturelle pour le Passeport du Bénin et les filtres géographiques.
enum BeninDepartment {
  littoral(
    name: 'Littoral',
    tagline: 'Cœur économique & Street Art',
    stampCode: 'LIT-01',
    zone: BeninZone.south,
    color: Color(0xFFC45A36),
    icon: Icons.location_city_rounded,
  ),
  atlantique(
    name: 'Atlantique',
    tagline: 'Mémoire, Vodun & Ganvié',
    stampCode: 'ATL-02',
    zone: BeninZone.south,
    color: Color(0xFF1D5C63),
    icon: Icons.sailing_rounded,
  ),
  oueme(
    name: 'Ouémé',
    tagline: 'Capitale royale & Afro-Brésil',
    stampCode: 'OUE-03',
    zone: BeninZone.south,
    color: Color(0xFF8C4A27),
    icon: Icons.account_balance_rounded,
  ),
  plateau(
    name: 'Plateau',
    tagline: 'Royaume Yoruba & Guèlèdè',
    stampCode: 'PLA-04',
    zone: BeninZone.south,
    color: Color(0xFF6B3FA0),
    icon: Icons.theater_comedy_rounded,
  ),
  mono(
    name: 'Mono',
    tagline: 'Riviera Grand-Popo & Lac Ahémé',
    stampCode: 'MON-05',
    zone: BeninZone.south,
    color: Color(0xFF287271),
    icon: Icons.waves_rounded,
  ),
  couffo(
    name: 'Couffo',
    tagline: 'Berceau Adja & Forêts reliques',
    stampCode: 'COU-06',
    zone: BeninZone.south,
    color: Color(0xFF4B7F52),
    icon: Icons.forest_rounded,
  ),
  zou(
    name: 'Zou',
    tagline: 'Palais Royaux du Danhomè',
    stampCode: 'ZOU-07',
    zone: BeninZone.center,
    color: Color(0xFFB83B2A),
    icon: Icons.fort_rounded,
  ),
  collines(
    name: 'Collines',
    tagline: '41 Collines de Dassa & Savalou',
    stampCode: 'COL-08',
    zone: BeninZone.center,
    color: Color(0xFFC98F1E),
    icon: Icons.terrain_rounded,
  ),
  borgou(
    name: 'Borgou',
    tagline: 'Cavaliers de Nikki & Gaani',
    stampCode: 'BOR-09',
    zone: BeninZone.north,
    color: Color(0xFF9E5A1B),
    icon: Icons.festival_rounded,
  ),
  donga(
    name: 'Donga',
    tagline: 'Monts Tanéka & Mont Sokbaro',
    stampCode: 'DON-10',
    zone: BeninZone.north,
    color: Color(0xFF5A6E3A),
    icon: Icons.landscape_rounded,
  ),
  atacora(
    name: 'Atacora',
    tagline: 'Tata Somba, Cascades & Pendjari',
    stampCode: 'ATA-11',
    zone: BeninZone.north,
    color: Color(0xFF173B2E),
    icon: Icons.castle_rounded,
  ),
  alibori(
    name: 'Alibori',
    tagline: 'Parc National du W & Fleuve Niger',
    stampCode: 'ALI-12',
    zone: BeninZone.north,
    color: Color(0xFFD07A22),
    icon: Icons.pets_rounded,
  );

  const BeninDepartment({
    required this.name,
    required this.tagline,
    required this.stampCode,
    required this.zone,
    required this.color,
    required this.icon,
  });

  final String name;
  final String tagline;
  final String stampCode;
  final BeninZone zone;
  final Color color;
  final IconData icon;

  static BeninDepartment fromRaw(String? raw) {
    final n = StringNormalizer.normalize(raw ?? '');
    for (final dept in BeninDepartment.values) {
      if (StringNormalizer.normalize(dept.name) == n) {
        return dept;
      }
    }
    if (n.contains('kouffo')) return BeninDepartment.couffo;
    if (n.contains('atakora')) return BeninDepartment.atacora;
    return BeninDepartment.atlantique;
  }
}
