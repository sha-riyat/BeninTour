import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/place.dart';

final placesLocalDataSourceProvider = Provider<PlacesLocalDataSource>((ref) {
  return const PlacesLocalDataSource();
});

class PlacesLocalDataSource {
  const PlacesLocalDataSource({
    this.assetPath = 'assets/data/benin_places_v2.json',
  });

  final String assetPath;

  Future<List<Place>> loadPlaces() async {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Place.fromJson)
        .where((p) => p.id.isNotEmpty)
        .toList(growable: false);
  }
}
