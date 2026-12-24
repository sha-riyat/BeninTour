/// Constantes globales et identité culturelle de Benin Tour (Android v2).
class AppConstants {
  const AppConstants._();

  static const String appName = 'Benin Tour';
  static const String appVersion = '2.0.0';
  static const String packageName = 'com.benintour.app';
  static const String contactEmail = 'sewaganse@gmail.com';
  static const String repoUrl = 'https://github.com/sha-riyat/BeninTour';

  /// User-Agent conforme aux politiques OpenStreetMap & Wikimedia Commons.
  static const String httpUserAgent =
      'BeninTourAndroid/2.0 ($packageName; contact: $contactEmail)';

  static const Map<String, String> imageHeaders = <String, String>{
    'User-Agent': httpUserAgent,
  };

  /// Tuiles cartographiques épurées (CartoDB Voyager / Dark Matter + OSM fallback).
  static const String lightMapTileUrl =
      'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png';
  static const String darkMapTileUrl =
      'https://basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png';
  static const String osmFallbackTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Salutations authentiques en langues nationales du Bénin.
  static const List<({String greeting, String language, String meaning})>
  beninGreetings = <({String greeting, String language, String meaning})>[
    (greeting: 'Mi kwabô', language: 'Fon', meaning: 'Bienvenue'),
    (greeting: 'E kaabo', language: 'Yoruba', meaning: 'Bienvenue'),
    (greeting: 'Sia', language: 'Baatonum', meaning: 'Bonne arrivée'),
    (greeting: 'Woezɔn', language: 'Mina', meaning: 'Bienvenue'),
    (greeting: 'Mɔ̀rɔ́', language: 'Ditammari', meaning: 'Bonjour'),
  ];
}
