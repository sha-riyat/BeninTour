// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PlaceImpl _$$PlaceImplFromJson(Map<String, dynamic> json) => _$PlaceImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  region: json['region'] as String,
  description: json['description'] as String,
  activities: json['activities'] as String? ?? '',
  accessibility: json['accessibility'] as String? ?? '',
  city: json['city'] as String? ?? '',
  shortDescription: json['shortDescription'] as String? ?? '',
  category: json['category'] as String? ?? 'Autre',
  images:
      (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  isHighlighted: json['isHighlighted'] as bool? ?? false,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
);

Map<String, dynamic> _$$PlaceImplToJson(_$PlaceImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'region': instance.region,
      'description': instance.description,
      'activities': instance.activities,
      'accessibility': instance.accessibility,
      'city': instance.city,
      'shortDescription': instance.shortDescription,
      'category': instance.category,
      'images': instance.images,
      'isHighlighted': instance.isHighlighted,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };
