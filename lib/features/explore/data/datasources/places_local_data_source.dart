import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:benin_tour/features/explore/data/mappers/place_enricher.dart';
import '../../domain/entities/place.dart';

final placesLocalDataSourceProvider = Provider<PlacesLocalDataSource>((ref) {
  return const PlacesLocalDataSource();
});

class PlacesLocalDataSource {
  const PlacesLocalDataSource({
    this.assetPath = 'assets/data/benin_tourism_data_with_coords.json',
  });

  final String assetPath;

  Future<List<Place>> fetchPlaces() async {
    final raw = await rootBundle.loadString(assetPath);
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map(
          (dynamic e) => Place.fromJson(
            Map<String, dynamic>.from(e as Map<String, dynamic>),
          ),
        )
        .map(enrichPlace)
        .toList();
  }
}
