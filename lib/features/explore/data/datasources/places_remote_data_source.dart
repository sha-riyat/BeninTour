import 'package:benin_tour/features/explore/data/mappers/place_enricher.dart';
import 'package:benin_tour/features/explore/domain/entities/place.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final placesRemoteDataSourceProvider = Provider<PlacesRemoteDataSource>((ref) {
  final firestore = ref.read(firebaseFirestoreProvider);
  return PlacesRemoteDataSource(firestore);
});

class PlacesRemoteDataSource {
  const PlacesRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  Future<List<Place>> fetchPlaces() async {
    final snapshot = await _firestore.collection('places').get();
    return snapshot.docs
        .map(_docToPlace)
        .map(enrichPlace)
        .toList(growable: false);
  }

  Place _docToPlace(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final enrichedData = <String, dynamic>{'id': doc.id, ...data};
    return Place.fromJson(enrichedData);
  }
}
