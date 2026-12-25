import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
import 'package:benin_tour/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:benin_tour/features/passport/presentation/controllers/passport_controller.dart';
import '../../domain/entities/place.dart';

/// Carte photo nue sur fond blanc / obsidienne (esprit Airbnb / Apple Maps Guides) :
/// - Zéro boîte englobante, zéro bordure, zéro ombre parasite
/// - Max 1 pastille dépolie sobre uniquement pour les sites UNESCO
/// - Exactement 2 lignes nettes sous l'image (Titre gras + Ville · Catégorie)
class EditorialPlaceCard extends ConsumerWidget {
  const EditorialPlaceCard({
    super.key,
    required this.place,
    this.heroTagPrefix = 'place',
    this.aspectRatio = 0.86,
    this.borderRadius = 18,
  });

  final Place place;
  final String heroTagPrefix;
  final double aspectRatio;
  final double borderRadius;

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

    return PressableScale(
      pressedScale: 0.97,
      onTap: () => context.push(
        Routes.placeDetailPath(place.id),
        extra: place,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AspectRatio(
            aspectRatio: aspectRatio,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Hero(
                    tag: '${heroTagPrefix}_${place.id}',
                    child: AppNetworkImage(
                      imageUrl: place.heroImageUrl,
                      fallbackIcon: place.category.icon,
                    ),
                  ),

                  // Unique pastille sobre uniquement pour les joyaux UNESCO
                  if (place.unesco)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'UNESCO',
                          style: TextStyle(
                            color: Color(0xFF0F1115),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                    ),

                  // Bouton Enregistrer tactile discret
                  Positioned(
                    top: 8,
                    right: 8,
                    child: PressableScale(
                      pressedScale: 0.80,
                      haptic: PressHaptic.medium,
                      onTap: () {
                        ref
                            .read(favoritesControllerProvider.notifier)
                            .toggleFavorite(place.id);
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isFavorite
                              ? palette.accent
                              : Colors.black.withValues(alpha: 0.34),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          isFavorite
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 16.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Ligne 1 : Titre net + discret point d'encre Vermillon si déjà tamponné
          Row(
            children: <Widget>[
              if (isVisited) ...<Widget>[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: palette.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
              ],
              Expanded(
                child: Text(
                  place.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontSize: 14.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),

          // Ligne 2 : Métadonnées calmes
          Text(
            '${place.city} · ${place.category.singularLabel}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Grand focus photographique 4:5 en tête de galerie sur « Découvrir ».
class HeroSpotlightCard extends ConsumerWidget {
  const HeroSpotlightCard({
    super.key,
    required this.place,
  });

  final Place place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isFavorite = ref.watch(
      favoritesControllerProvider.select(
        (v) => v.asData?.value.contains(place.id) ?? false,
      ),
    );

    return PressableScale(
      pressedScale: 0.978,
      onTap: () => context.push(
        Routes.placeDetailPath(place.id),
        extra: place,
      ),
      child: AspectRatio(
        aspectRatio: 1.04,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Hero(
                tag: 'hero_${place.id}',
                child: AppNetworkImage(
                  imageUrl: place.heroImageUrl,
                  fallbackIcon: place.category.icon,
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: <double>[0.0, 0.54, 1.0],
                    colors: <Color>[
                      Color(0x00000000),
                      Color(0x00000000),
                      Color(0xD808090C),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5.5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    place.unesco ? 'Patrimoine UNESCO' : 'Incontournable',
                    style: const TextStyle(
                      color: Color(0xFF0F1115),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.15,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: PressableScale(
                  pressedScale: 0.82,
                  haptic: PressHaptic.medium,
                  onTap: () {
                    ref
                        .read(favoritesControllerProvider.notifier)
                        .toggleFavorite(place.id);
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isFavorite
                          ? palette.accent
                          : Colors.black.withValues(alpha: 0.36),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      isFavorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 19,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      place.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.headline(
                        context,
                        fontSize: 25,
                        color: Colors.white,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${place.city} · ${place.department.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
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
