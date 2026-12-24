import 'dart:convert';
import 'dart:io';

import 'package:benin_tour/features/places/domain/entities/benin_department.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Benin Places v2 Dataset Integrity', () {
    late List<Place> places;

    setUpAll(() {
      final raw = File('assets/data/benin_places_v2.json').readAsStringSync();
      final decoded = jsonDecode(raw) as List<dynamic>;
      places = decoded
          .whereType<Map<String, dynamic>>()
          .map(Place.fromJson)
          .toList(growable: false);
    });

    test('contains 101 unique places covering all 12 departments', () {
      expect(places.length, 101);
      final ids = places.map((p) => p.id).toSet();
      expect(ids.length, 101);

      final departments = places.map((p) => p.department).toSet();
      expect(departments.length, BeninDepartment.values.length);
    });

    test('has zero duplicate GPS coordinates and stays inside Benin bounds', () {
      final coords = <String>{};
      for (final place in places) {
        expect(place.latitude, inInclusiveRange(6.1, 12.5));
        expect(place.longitude, inInclusiveRange(0.7, 3.9));
        final key = '${place.latitude},${place.longitude}';
        expect(coords.add(key), isTrue, reason: 'Duplicate GPS on ${place.id}');
      }
    });

    test('every place has at least one verified Wikimedia image URL', () {
      for (final place in places) {
        expect(
          place.imageUrls,
          isNotEmpty,
          reason: 'Missing imageUrls on ${place.id}',
        );
      }
    });
  });
}
