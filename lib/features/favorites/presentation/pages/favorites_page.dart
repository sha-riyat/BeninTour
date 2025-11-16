import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:benin_tour/features/explore/presentation/controllers/explore_controller.dart';
import 'package:benin_tour/features/explore/presentation/widgets/place_card.dart';
import '../controllers/favorites_controller.dart';

class FavoritesPage extends HookConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesControllerProvider);
    final exploreState = ref.watch(exploreControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favoris')),
      body: favorites.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
        data: (ids) {
          final places = exploreState.allPlaces
              .where((place) => ids.contains(place.id))
              .toList();
          if (places.isEmpty) {
            return const _EmptyFavorites();
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: places.length,
            separatorBuilder: (_, __) => const SizedBox(height: 20),
            itemBuilder: (context, index) {
              final place = places[index];
              return SizedBox(height: 260, child: PlaceCard(place: place));
            },
          );
        },
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.favorite_border, size: 64, color: Colors.black26),
          const SizedBox(height: 12),
          Text(
            'Votre liste est vide',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Explorez les lieux et appuyez sur le cœur pour les ajouter ici.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
