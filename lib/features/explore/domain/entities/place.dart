import 'package:freezed_annotation/freezed_annotation.dart';

part 'place.freezed.dart';
part 'place.g.dart';

@freezed
class Place with _$Place {
  const factory Place({
    required String id,
    required String name,
    required String region,
    required String description,
    @Default('') String activities,
    @Default('') String accessibility,
    @Default('') String city,
    @Default('') String shortDescription,
    @Default('Autre') String category,
    @Default(<String>[]) List<String> images,
    @Default(false) bool isHighlighted,
    double? latitude,
    double? longitude,
  }) = _Place;

  factory Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);
}
