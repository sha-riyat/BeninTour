import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:benin_tour/core/utils/geo_distance.dart';
import 'package:benin_tour/core/utils/string_normalizer.dart';
import '../../data/repositories/places_repository_impl.dart';
import '../../domain/entities/benin_department.dart';
import '../../domain/entities/place.dart';
import '../../domain/entities/place_category.dart';

/// Source unique de vérité des 101+ sites du Bénin (Offline-First + sync Firestore).
final placesProvider = AsyncNotifierProvider<PlacesNotifier, List<Place>>(
  PlacesNotifier.new,
);

class PlacesNotifier extends AsyncNotifier<List<Place>> {
  @override
  Future<List<Place>> build() async {
    final repo = ref.read(placesRepositoryProvider);
    final local = await repo.getLocalPlaces();
    // Synchronisation silencieuse Firestore après affichage instantané
    _syncRemoteInBackground(local);
    return local;
  }

  Future<void> _syncRemoteInBackground(List<Place> local) async {
    final repo = ref.read(placesRepositoryProvider);
    final merged = await repo.fetchAndMergeRemotePlaces(local);
    if (!ref.mounted) return;
    if (merged.length != local.length) {
      state = AsyncData<List<Place>>(merged);
    }
  }

  Future<void> refresh() async {
    final repo = ref.read(placesRepositoryProvider);
    final local = await repo.getLocalPlaces();
    final merged = await repo.fetchAndMergeRemotePlaces(local);
    if (!ref.mounted) return;
    state = AsyncData<List<Place>>(merged);
  }
}

/// État des filtres de l'écran Explorer.
final exploreFilterProvider =
    NotifierProvider<ExploreFilterController, PlaceFilter>(
      ExploreFilterController.new,
    );

class ExploreFilterController extends Notifier<PlaceFilter> {
  @override
  PlaceFilter build() => const PlaceFilter();

  void setQuery(String query) => state = state.copyWith(query: query);

  void toggleCategory(PlaceCategory? category) {
    if (category == null || state.category == category) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(category: category);
    }
  }

  void setDepartment(BeninDepartment? department) {
    if (department == null || state.department == department) {
      state = state.copyWith(clearDepartment: true);
    } else {
      state = state.copyWith(department: department);
    }
  }

  void setCircuitStage(String? stage) {
    if (stage == null || state.circuitStage == stage) {
      state = state.copyWith(clearCircuitStage: true);
    } else {
      state = state.copyWith(circuitStage: stage);
    }
  }

  void toggleUnesco() => state = state.copyWith(onlyUnesco: !state.onlyUnesco);

  void resetAll() => state = const PlaceFilter();
}

/// Liste filtrée calculée de façon réactive.
final filteredPlacesProvider = Provider<List<Place>>((ref) {
  final places = ref.watch(placesProvider).asData?.value ?? const <Place>[];
  final filter = ref.watch(exploreFilterProvider);
  final normalizedQuery = StringNormalizer.normalize(filter.query);

  return places.where((place) {
    if (filter.category != null && place.category != filter.category) {
      return false;
    }
    if (filter.department != null && place.department != filter.department) {
      return false;
    }
    if (filter.circuitStage != null &&
        place.circuitStage != filter.circuitStage) {
      return false;
    }
    if (filter.onlyUnesco && !place.unesco) {
      return false;
    }
    if (normalizedQuery.isNotEmpty &&
        !place.searchableText.contains(normalizedQuery)) {
      return false;
    }
    return true;
  }).toList(growable: false);
});

/// Sélection éditoriale « À la une ».
final featuredPlacesProvider = Provider<List<Place>>((ref) {
  final places = ref.watch(placesProvider).asData?.value ?? const <Place>[];
  return places.where((p) => p.isFeatured).toList(growable: false);
});

/// Circuits touristiques du Bénin groupés automatiquement.
final circuitsProvider =
    Provider<List<({String name, List<Place> places, String? coverUrl})>>((
      ref,
    ) {
      final places = ref.watch(placesProvider).asData?.value ?? const <Place>[];
      final grouped = <String, List<Place>>{};
      for (final place in places) {
        grouped.putIfAbsent(place.circuitStage, () => <Place>[]).add(place);
      }
      return grouped.entries
          .map(
            (e) => (
              name: e.key,
              places: e.value,
              coverUrl: e.value
                  .firstWhereOrNull((p) => p.heroImageUrl != null)
                  ?.heroImageUrl,
            ),
          )
          .toList(growable: false);
    });

/// Résolution d'un site par ID (compatible deep-link).
final placeByIdProvider = Provider.family<Place?, String>((ref, id) {
  final places = ref.watch(placesProvider).asData?.value ?? const <Place>[];
  return places.firstWhereOrNull((p) => p.id == id);
});

/// 4 sites les plus proches d'un lieu donné (boucle de découverte continue).
final nearbyPlacesProvider =
    Provider.family<List<({Place place, double distanceKm})>, Place>((
      ref,
      origin,
    ) {
      final places = ref.watch(placesProvider).asData?.value ?? const <Place>[];
      final scored = places
          .where((p) => p.id != origin.id)
          .map(
            (p) => (
              place: p,
              distanceKm: GeoDistance.kmBetween(
                lat1: origin.latitude,
                lng1: origin.longitude,
                lat2: p.latitude,
                lng2: p.longitude,
              ),
            ),
          )
          .toList()
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      return scored.take(4).toList(growable: false);
    });
