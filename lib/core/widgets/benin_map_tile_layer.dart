import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import 'package:benin_tour/core/config/app_constants.dart';

/// Couche cartographique OpenStreetMap calibrée (sans clé API ni watermark) :
/// - Mode clair : désaturation douce éditoriale pour faire ressortir les pins
/// - Mode sombre : inversion nocturne ardoise sobre et lisible
class BeninMapTileLayer extends StatelessWidget {
  const BeninMapTileLayer({super.key});

  // Désaturation douce (saturation ~0.42 + léger éclaircissement)
  static const ColorFilter _editorialLightFilter = ColorFilter.matrix(<double>[
    0.66, 0.28, 0.06, 0, 8,
    0.16, 0.76, 0.08, 0, 8,
    0.14, 0.28, 0.58, 0, 10,
    0, 0, 0, 1, 0,
  ]);

  // Matrice nuit obsidienne (inversion + désaturation bleutée)
  static const ColorFilter _obsidianDarkFilter = ColorFilter.matrix(<double>[
    -0.55, -0.35, -0.10, 0, 232,
    -0.25, -0.62, -0.13, 0, 236,
    -0.20, -0.35, -0.45, 0, 245,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ColorFiltered(
      colorFilter: isDark ? _obsidianDarkFilter : _editorialLightFilter,
      child: TileLayer(
        urlTemplate: AppConstants.osmTileUrl,
        userAgentPackageName: AppConstants.packageName,
      ),
    );
  }
}
