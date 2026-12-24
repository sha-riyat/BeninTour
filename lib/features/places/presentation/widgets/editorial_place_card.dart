import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:benin_tour/features/passport/presentation/controllers/passport_controller.dart';
import '../../domain/entities/place.dart';

/// Carte éditoriale plein cadre avec scrim asymétrique, badge UNESCO/Visité,
/// micro-tag géographique et bouton favori haptique.
class EditorialPlaceCard extends ConsumerWidget {
  const EditorialPlaceCard({
    super.key,
    required this.place,
    this.isLargeHero = false,
    this.heroTagPrefix = 'place',
  });

  final Place place;
  final bool isLargeHero;
  final String heroTagPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isFavorite = ref.watch(
      favoritesControllerProvider.select(
        (v) => v.asData?.value.contains(place.id) ?? false,
      ),
    );
    final isVisited = ref.watch(
      passportControllerProvider.select(
        (v) => v.asData?.value.visitedIds.contains(place.id) ?? false,
      ),
    );

    final radius = isLargeHero ? 26.0 : 22.0;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push(Routes.placeDetailPath(place.id), extra: place);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: palette.hairline.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Hero(
                tag: '${heroTagPrefix}_${place.id}',
                child: AppNetworkImage(
                  imageUrl: place.heroImageUrl,
                  fallbackColor: place.category.color,
                  fallbackIcon: place.category.icon,
                ),
              ),

              // Scrim asymétrique (laisse respirer la lumière en haut)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: <double>[0.0, 0.42, 1.0],
                    colors: <Color>[
                      Color(0x33141311),
                      Color(0x00141311),
                      Color(0xD6141311),
                    ],
                  ),
                ),
              ),

              // Badges haut gauche (UNESCO / Catégorie / Visité)
              Positioned(
                top: 12,
                left: 12,
                right: 54,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    if (place.unesco)
                      _GlassBadge(
                        label: 'UNESCO',
                        accentColor: palette.royalGold,
                        icon: Icons.public_rounded,
                      )
                    else if (isLargeHero)
                      _GlassBadge(
                        label: place.category.singularLabel.toUpperCase(),
                        accentColor: place.category.color,
                      ),
                    if (isVisited)
                      const _GlassBadge(
                        label: 'TAMPONNÉ',
                        accentColor: Color(0xFF2E9A6E),
                        icon: Icons.verified_rounded,
                      ),
                  ],
                ),
              ),

              // Bouton Favori en verre dépoli
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    ref
                        .read(favoritesControllerProvider.notifier)
                        .toggleFavorite(place.id);
                  },
                  child: ClipOval(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isFavorite
                              ? palette.terracotta.withValues(alpha: 0.92)
                              : const Color(0x66161412),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Icon(
                          isFavorite
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Titre éditorial & localisation en bas
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '${place.city.toUpperCase()} • ${place.department.name.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.monoMeta(
                        context,
                        color: const Color(0xFFE5B34A),
                        fontSize: isLargeHero ? 10.5 : 9.5,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      place.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.editorialSerif(
                        context,
                        fontSize: isLargeHero ? 23 : 16.5,
                        color: const Color(0xFFFAF7F2),
                        height: 1.15,
                      ),
                    ),
                    if (isLargeHero) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        place.shortDescription,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFFAF7F2).withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassBadge extends StatelessWidget {
  const _GlassBadge({
    required this.label,
    required this.accentColor,
    this.icon,
  });

  final String label;
  final Color accentColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0x88161412),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.7),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 11, color: accentColor),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: AppTheme.monoMeta(
                  context,
                  color: Colors.white,
                  fontSize: 9.5,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
