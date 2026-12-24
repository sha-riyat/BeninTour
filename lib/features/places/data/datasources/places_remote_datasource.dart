import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/place.dart';

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final placesRemoteDataSourceProvider = Provider<PlacesRemoteDataSource>((ref) {
  return PlacesRemoteDataSource(ref.read(firebaseFirestoreProvider));
});

class PlacesRemoteDataSource {
  const PlacesRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  Future<List<Place>> fetchPlaces() async {
    final snapshot = await _firestore
        .collection('places')
        .get()
        .timeout(const Duration(seconds: 8));
    return snapshot.docs
        .map((doc) {
          final data = <String, dynamic>{'id': doc.id, ...doc.data()};
          return Place.fromJson(data);
        })
        .where((p) => p.id.isNotEmpty)
        .toList(growable: false);
  }
}
