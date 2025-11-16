import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/config/app_config.dart';
import '../../domain/entities/place.dart';
import '../../../../core/routing/app_router.dart';

class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(Routes.placeDetailPath(place.id), extra: place),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConfig.defaultRadius),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppConfig.defaultRadius),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              _PlaceImage(place: place),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[Colors.transparent, Colors.black54],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      place.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      place.shortDescription.isNotEmpty
                          ? place.shortDescription
                          : 'Découvrez ce lieu emblématique',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

class _PlaceImage extends StatelessWidget {
  const _PlaceImage({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final hero = place.images.isNotEmpty ? place.images.first : null;
    if (hero == null) {
      return Container(color: AppConfig.primaryColor.withValues(alpha: 0.1));
    }
    final isAsset = hero.startsWith('assets/');
    if (isAsset) {
      return Image.asset(hero, fit: BoxFit.cover);
    }
    return CachedNetworkImage(
      imageUrl: hero,
      fit: BoxFit.cover,
      placeholder: (_, __) =>
          Container(color: AppConfig.primaryColor.withValues(alpha: 0.08)),
      errorWidget: (_, __, ___) =>
          Container(color: AppConfig.primaryColor.withValues(alpha: 0.08)),
    );
  }
}
