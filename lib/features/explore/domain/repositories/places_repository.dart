import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'dart:developer' as developer;

import '../../data/datasources/places_local_data_source.dart';
import '../../data/datasources/places_remote_data_source.dart';
import '../entities/place.dart';

abstract class PlacesRepository {
  Future<List<Place>> getPlaces();
}

final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  return PlacesRepositoryImpl(
    remoteDataSource: ref.read(placesRemoteDataSourceProvider),
    localDataSource: ref.read(placesLocalDataSourceProvider),
  );
});

class PlacesRepositoryImpl implements PlacesRepository {
  PlacesRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final PlacesRemoteDataSource remoteDataSource;
  final PlacesLocalDataSource localDataSource;

  @override
  Future<List<Place>> getPlaces() async {
    try {
      final remotePlaces = await remoteDataSource.fetchPlaces();
      if (remotePlaces.isNotEmpty) {
        return remotePlaces;
      }
    } catch (error, stackTrace) {
      developer.log(
        'Unable to fetch remote places, falling back to bundled data.',
        name: 'PlacesRepository',
        error: error,
        stackTrace: stackTrace,
      );
    }

    return localDataSource.fetchPlaces();
  }
}
