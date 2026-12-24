import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/place.dart';
import '../../domain/repositories/places_repository.dart';
import '../datasources/places_local_datasource.dart';
import '../datasources/places_remote_datasource.dart';

final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  return PlacesRepositoryImpl(
    localDataSource: ref.read(placesLocalDataSourceProvider),
    remoteDataSource: ref.read(placesRemoteDataSourceProvider),
  );
});

/// Stratégie Offline-First :
/// 1. Le catalogue local de 101 sites vérifiés s'affiche instantanément (< 30 ms).
/// 2. Firestore rafraîchit en arrière-plan et fusionne les nouveautés/mises à jour
///    sans jamais écraser les photos ou coordonnées valides par des valeurs vides.
class PlacesRepositoryImpl implements PlacesRepository {
  const PlacesRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  final PlacesLocalDataSource localDataSource;
  final PlacesRemoteDataSource remoteDataSource;

  @override
  Future<List<Place>> getLocalPlaces() => localDataSource.loadPlaces();

  @override
  Future<List<Place>> fetchAndMergeRemotePlaces(List<Place> localSeed) async {
    try {
      final remote = await remoteDataSource.fetchPlaces();
      if (remote.isEmpty) return localSeed;

      final mergedById = <String, Place>{
        for (final place in localSeed) place.id: place,
      };

      for (final r in remote) {
        final existing = mergedById[r.id];
        if (existing == null) {
          mergedById[r.id] = r;
        } else {
          // Préserve les images locales vérifiées si le document distant n'en a pas
          mergedById[r.id] = Place(
            id: r.id,
            name: r.name.isNotEmpty ? r.name : existing.name,
            city: r.city != 'Bénin' ? r.city : existing.city,
            department: r.department,
            category: r.category,
            circuitStage: r.circuitStage.isNotEmpty
                ? r.circuitStage
                : existing.circuitStage,
            shortDescription: r.shortDescription.isNotEmpty
                ? r.shortDescription
                : existing.shortDescription,
            description:
                r.description.isNotEmpty ? r.description : existing.description,
            activities:
                r.activities.isNotEmpty ? r.activities : existing.activities,
            accessibility: r.accessibility.isNotEmpty
                ? r.accessibility
                : existing.accessibility,
            latitude: r.latitude != 9.3 ? r.latitude : existing.latitude,
            longitude: r.longitude != 2.3 ? r.longitude : existing.longitude,
            imageUrls:
                r.imageUrls.isNotEmpty ? r.imageUrls : existing.imageUrls,
            imageAttributions: r.imageAttributions.isNotEmpty
                ? r.imageAttributions
                : existing.imageAttributions,
            isFeatured: r.isFeatured || existing.isFeatured,
            unesco: r.unesco || existing.unesco,
            bestTimeToVisit: r.bestTimeToVisit,
          );
        }
      }
      return mergedById.values.toList(growable: false);
    } catch (error, stackTrace) {
      developer.log(
        'Firestore indisponible, utilisation du catalogue hors-ligne (101 sites).',
        name: 'PlacesRepository',
        error: error,
        stackTrace: stackTrace,
      );
      return localSeed;
    }
  }
}
