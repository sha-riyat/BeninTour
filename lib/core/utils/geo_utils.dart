class GeoUtils {
  const GeoUtils._();

  static ({double lat, double lng})? coordinatesForRegion(String region) {
    final normalized = region.toLowerCase();
    return _regionCoordinates.entries
        .firstWhere(
          (entry) => normalized.contains(entry.key),
          orElse: () => const MapEntry<String, ({double lat, double lng})>(
            'default',
            (lat: 9.3, lng: 2.3),
          ),
        )
        .value;
  }
}

const Map<String, ({double lat, double lng})> _regionCoordinates =
    <String, ({double lat, double lng})>{
      'cotonou': (lat: 6.3703, lng: 2.3912),
      'porto': (lat: 6.4969, lng: 2.6283),
      'calavi': (lat: 6.4485, lng: 2.3557),
      'ouidah': (lat: 6.3631, lng: 2.0852),
      'abomey': (lat: 7.1829, lng: 1.9912),
      'possotomè': (lat: 6.4158, lng: 1.8855),
      'savalou': (lat: 7.9281, lng: 1.9756),
      'ketou': (lat: 7.3620, lng: 2.5995),
      'dassa': (lat: 7.7455, lng: 2.1836),
      'parakou': (lat: 9.3372, lng: 2.6303),
      'natitingou': (lat: 10.3041, lng: 1.3796),
      'pendjari': (lat: 10.7163, lng: 1.5110),
      'grand-popo': (lat: 6.2783, lng: 1.8227),
      'possotome': (lat: 6.4158, lng: 1.8855),
      'default': (lat: 9.3, lng: 2.3),
    };
