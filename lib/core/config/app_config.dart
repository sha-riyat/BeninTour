import 'package:flutter/material.dart';

class AppConfig {
  const AppConfig._();

  static const String appName = 'Benin Tour';
  static const Color primaryColor = Color(0xFF00A86B);
  static const Color accentColor = Color(0xFF00C17C);
  static const Color backgroundDark = Color(0xFF031217);
  static const Color backgroundLight = Color(0xFFF7F9FC);
  static const Color searchFieldColor = Color(0xFFE0F5E9);
  static const Color glassBorderColor = Color(0x66FFFFFF);
  static const double defaultRadius = 28;

  static const List<String> placeCategories = <String>[
    'Tous',
    'Monument',
    'Musée',
    'Site naturel',
    'Culture',
    'Patrimoine',
    'Autre',
  ];

  static const Map<String, String> placeImageOverrides = <String, String>{
    'ganvie_village_lacustre':
        'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1100&q=80',
    'place_de_l_amazone':
        'https://images.unsplash.com/photo-1489515217757-5fd1be406fef?auto=format&fit=crop&w=1100&q=80',
    'musee_histoire_abomey':
        'https://images.unsplash.com/photo-1503264116251-35a269479413?auto=format&fit=crop&w=1100&q=80',
    'parc_national_pendjari':
        'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=1100&q=80',
    'route_des_peches':
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1100&q=80',
    'cathedrale_notre_dame_porto_novo':
        'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1100&q=80',
    'palais_royal_savalou':
        'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1100&q=80',
    'temple_des_pythons':
        'https://images.unsplash.com/photo-1489515217757-5fd1be406fef?auto=format&fit=crop&w=1100&q=80',
  };

  static const Map<String, String> categoryImageOverrides = <String, String>{
    'monument':
        'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1100&q=80',
    'musée':
        'https://images.unsplash.com/photo-1505843759037-8553b6ddfb7a?auto=format&fit=crop&w=1100&q=80',
    'musee':
        'https://images.unsplash.com/photo-1505843759037-8553b6ddfb7a?auto=format&fit=crop&w=1100&q=80',
    'site naturel':
        'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=1100&q=80',
    'culture':
        'https://images.unsplash.com/photo-1469478725884-ffcf76c83a71?auto=format&fit=crop&w=1100&q=80',
    'patrimoine':
        'https://images.unsplash.com/photo-1470770903676-69b98201ea1c?auto=format&fit=crop&w=1100&q=80',
    'autre':
        'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=1100&q=80',
  };

  static String? heroImageForPlace(String placeId) {
    return placeImageOverrides[placeId];
  }

  static String? heroImageForCategory(String category) {
    return categoryImageOverrides[category.toLowerCase()];
  }
}
