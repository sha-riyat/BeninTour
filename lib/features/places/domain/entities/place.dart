import 'package:flutter/foundation.dart';

import 'package:benin_tour/core/utils/string_normalizer.dart';
import 'benin_department.dart';
import 'place_category.dart';

@immutable
class ImageAttribution {
  const ImageAttribution({
    required this.file,
    this.year = '',
    this.license = 'Wikimedia Commons',
  });

  final String file;
  final String year;
  final String license;

  factory ImageAttribution.fromJson(Map<String, dynamic> json) {
    return ImageAttribution(
      file: (json['file'] as String?) ?? '',
      year: (json['year'] as String?) ?? '',
      license: (json['license'] as String?) ?? 'Wikimedia Commons',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'file': file,
    'year': year,
    'license': license,
  };
}

@immutable
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.city,
    required this.department,
    required this.category,
    required this.circuitStage,
    required this.shortDescription,
    required this.description,
    required this.activities,
    required this.accessibility,
    required this.latitude,
    required this.longitude,
    this.imageUrls = const <String>[],
    this.imageAttributions = const <ImageAttribution>[],
    this.isFeatured = false,
    this.unesco = false,
    this.bestTimeToVisit = "Toute l'année",
  });

  final String id;
  final String name;
  final String city;
  final BeninDepartment department;
  final PlaceCategory category;
  final String circuitStage;
  final String shortDescription;
  final String description;
  final String activities;
  final String accessibility;
  final double latitude;
  final double longitude;
  final List<String> imageUrls;
  final List<ImageAttribution> imageAttributions;
  final bool isFeatured;
  final bool unesco;
  final String bestTimeToVisit;

  String? get heroImageUrl => imageUrls.isNotEmpty ? imageUrls.first : null;

  String get rarityLabel {
    if (unesco) return 'PATRIMOINE UNESCO';
    if (isFeatured) return 'TRÉSOR ROYAL';
    return 'PÉPITE LOCALE';
  }

  String get searchableText => StringNormalizer.normalize(
    '$name $city ${department.name} ${category.label} $circuitStage $shortDescription',
  );

  factory Place.fromJson(Map<String, dynamic> json) {
    final rawImages = (json['imageUrls'] ?? json['images']) as List<dynamic>?;
    final imageUrls = rawImages
            ?.whereType<String>()
            .where((u) => u.trim().isNotEmpty)
            .toList(growable: false) ??
        const <String>[];

    final rawAttribs = json['imageAttributions'] as List<dynamic>?;
    final attributions = rawAttribs
            ?.whereType<Map<String, dynamic>>()
            .map(ImageAttribution.fromJson)
            .toList(growable: false) ??
        const <ImageAttribution>[];

    final description = (json['description'] as String?)?.trim() ?? '';
    final rawShort = (json['shortDescription'] as String?)?.trim() ?? '';

    return Place(
      id: (json['id'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? 'Lieu du Bénin',
      city: (json['city'] as String?)?.trim() ?? 'Bénin',
      department: BeninDepartment.fromRaw(
        (json['department'] ?? json['region']) as String?,
      ),
      category: PlaceCategory.fromRaw(json['category'] as String?),
      circuitStage: (json['circuitStage'] as String?)?.trim() ??
          (json['region'] as String?)?.trim() ??
          'Découverte du Bénin',
      shortDescription: rawShort.isNotEmpty
          ? rawShort
          : _fallbackShortDescription(description),
      description: description,
      activities: (json['activities'] as String?)?.trim() ?? '',
      accessibility: (json['accessibility'] as String?)?.trim() ?? '',
      latitude: ((json['latitude'] as num?) ?? 9.3).toDouble(),
      longitude: ((json['longitude'] as num?) ?? 2.3).toDouble(),
      imageUrls: imageUrls,
      imageAttributions: attributions,
      isFeatured: (json['isFeatured'] ?? json['isHighlighted']) == true,
      unesco: json['unesco'] == true,
      bestTimeToVisit:
          (json['bestTimeToVisit'] as String?)?.trim().isNotEmpty == true
              ? (json['bestTimeToVisit'] as String).trim()
              : "Toute l'année",
    );
  }

  static String _fallbackShortDescription(String description) {
    if (description.isEmpty) {
      return 'Découvrez ce site emblématique du Bénin.';
    }
    final dot = description.indexOf('.');
    if (dot > 0 && dot < 135) {
      return description.substring(0, dot + 1);
    }
    return description.length > 135
        ? '${description.substring(0, 132)}…'
        : description;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Place && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

@immutable
class PlaceFilter {
  const PlaceFilter({
    this.query = '',
    this.category,
    this.department,
    this.circuitStage,
    this.onlyUnesco = false,
  });

  final String query;
  final PlaceCategory? category;
  final BeninDepartment? department;
  final String? circuitStage;
  final bool onlyUnesco;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      category != null ||
      department != null ||
      circuitStage != null ||
      onlyUnesco;

  PlaceFilter copyWith({
    String? query,
    PlaceCategory? category,
    bool clearCategory = false,
    BeninDepartment? department,
    bool clearDepartment = false,
    String? circuitStage,
    bool clearCircuitStage = false,
    bool? onlyUnesco,
  }) {
    return PlaceFilter(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      department: clearDepartment ? null : (department ?? this.department),
      circuitStage:
          clearCircuitStage ? null : (circuitStage ?? this.circuitStage),
      onlyUnesco: onlyUnesco ?? this.onlyUnesco,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaceFilter &&
          other.query == query &&
          other.category == category &&
          other.department == department &&
          other.circuitStage == circuitStage &&
          other.onlyUnesco == onlyUnesco);

  @override
  int get hashCode =>
      Object.hash(query, category, department, circuitStage, onlyUnesco);
}
