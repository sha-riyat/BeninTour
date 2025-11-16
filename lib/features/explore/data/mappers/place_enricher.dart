import 'package:benin_tour/core/config/app_config.dart';
import 'package:benin_tour/core/utils/geo_utils.dart';

import '../../domain/entities/place.dart';

Place enrichPlace(Place place) {
  final coords = GeoUtils.coordinatesForRegion(place.region);
  final inferredCategory = _inferCategory(place);
  final cleanedShortDescription = place.shortDescription.isNotEmpty
      ? place.shortDescription
      : _buildShortDescription(place.description);
  final heroImage =
      AppConfig.heroImageForPlace(place.id) ??
      AppConfig.heroImageForCategory(inferredCategory);
  final images = place.images.isNotEmpty
      ? place.images
      : heroImage != null
      ? <String>[heroImage]
      : const <String>[];

  return place.copyWith(
    category: inferredCategory,
    latitude: place.latitude ?? coords?.lat,
    longitude: place.longitude ?? coords?.lng,
    shortDescription: cleanedShortDescription,
    images: images,
  );
}

String _inferCategory(Place place) {
  final id = place.id.toLowerCase();
  if (id.contains('musee')) return 'Musée';
  if (id.contains('place') || id.contains('statue')) return 'Monument';
  if (id.contains('route') || id.contains('chutes') || id.contains('chute')) {
    return 'Site naturel';
  }
  if (id.contains('temple') || id.contains('foret') || id.contains('vodoun')) {
    return 'Culture';
  }
  if (id.contains('atelier') ||
      id.contains('centre') ||
      id.contains('marche')) {
    return 'Patrimoine';
  }
  return 'Autre';
}

String _buildShortDescription(String description) {
  final trimmed = description.trim();
  if (trimmed.isEmpty) return 'Découvrez ce lieu incontournable du Bénin';
  final stop = trimmed.indexOf('.') + 1;
  if (stop > 0 && stop <= 140) {
    return trimmed.substring(0, stop).trim();
  }
  return trimmed.length > 140 ? '${trimmed.substring(0, 137)}…' : trimmed;
}
