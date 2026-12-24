import 'package:benin_tour/core/utils/geo_distance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeoDistance', () {
    test('computes realistic Haversine distance between Cotonou and Ouidah', () {
      final km = GeoDistance.kmBetween(
        lat1: 6.34889,
        lng1: 2.4075,
        lat2: 6.359971,
        lng2: 2.085041,
      );
      expect(km, inInclusiveRange(33.0, 38.0));
    });

    test('formats meters and kilometers cleanly', () {
      expect(GeoDistance.formatKm(0.45), '450 m');
      expect(GeoDistance.formatKm(4.25), '4.3 km');
      expect(GeoDistance.formatKm(124.7), '125 km');
    });
  });
}
