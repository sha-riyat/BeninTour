import '../entities/place.dart';

abstract interface class PlacesRepository {
  Future<List<Place>> getLocalPlaces();
  Future<List<Place>> fetchAndMergeRemotePlaces(List<Place> localSeed);
}
