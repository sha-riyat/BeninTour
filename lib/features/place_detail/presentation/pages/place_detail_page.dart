import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong.dart';

import 'package:benin_tour/features/explore/domain/entities/place.dart';
import 'package:benin_tour/features/explore/presentation/controllers/explore_controller.dart';
import 'package:benin_tour/features/favorites/presentation/controllers/favorites_controller.dart';

class PlaceDetailPage extends HookConsumerWidget {
  const PlaceDetailPage({super.key, required this.placeId, this.place});

  final String placeId;
  final Object? place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exploreState = ref.watch(exploreControllerProvider);
    final favorites = ref.watch(favoritesControllerProvider);
    final favoritesController = ref.read(favoritesControllerProvider.notifier);

    final resolvedPlace = place is Place
        ? place as Place
        : exploreState.allPlaces.firstWhereOrNull((p) => p.id == placeId);

    if (resolvedPlace == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isFavorite = favorites.maybeWhen(
      data: (ids) => ids.contains(resolvedPlace.id),
      orElse: () => false,
    );

    final latLng =
        resolvedPlace.latitude != null && resolvedPlace.longitude != null
        ? LatLng(resolvedPlace.latitude!, resolvedPlace.longitude!)
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(resolvedPlace.name)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => favoritesController.toggleFavorite(resolvedPlace.id),
        child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _HeaderCarousel(place: resolvedPlace),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    resolvedPlace.region,
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    resolvedPlace.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  _InfoBlock(
                    title: 'Activités',
                    content: resolvedPlace.activities,
                  ),
                  const SizedBox(height: 16),
                  _InfoBlock(
                    title: 'Accessibilité',
                    content: resolvedPlace.accessibility,
                  ),
                  const SizedBox(height: 24),
                  if (latLng != null)
                    SizedBox(
                      height: 220,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: latLng,
                            initialZoom: 12,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none,
                            ),
                          ),
                          children: <Widget>[
                            TileLayer(
                              urlTemplate:
                                  'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                              subdomains: const <String>['a', 'b', 'c'],
                            ),
                            MarkerLayer(
                              markers: <Marker>[
                                Marker(
                                  point: latLng,
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_on,
                                    color: Colors.redAccent,
                                    size: 40,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCarousel extends StatelessWidget {
  const _HeaderCarousel({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final images = place.images.isEmpty ? <String>[] : place.images;
    return SizedBox(
      height: 320,
      child: PageView.builder(
        itemCount: images.isEmpty ? 1 : images.length,
        itemBuilder: (context, index) {
          if (images.isEmpty) {
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF0A9396), Color(0xFF94D2BD)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            );
          }

          final image = images[index];
          final isAsset = image.startsWith('assets/');
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              isAsset
                  ? Image.asset(image, fit: BoxFit.cover)
                  : Image.network(image, fit: BoxFit.cover),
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
                left: 24,
                right: 24,
                bottom: 32,
                child: Text(
                  place.name,
                  style: Theme.of(
                    context,
                  ).textTheme.displayMedium?.copyWith(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          content.isEmpty ? 'Informations à venir.' : content,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
