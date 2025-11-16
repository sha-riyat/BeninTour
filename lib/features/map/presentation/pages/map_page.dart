import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong.dart';

import 'package:benin_tour/core/utils/geo_utils.dart';
import 'package:benin_tour/features/explore/domain/entities/place.dart';
import 'package:benin_tour/features/explore/presentation/controllers/explore_controller.dart';
import 'package:benin_tour/features/explore/presentation/widgets/place_card.dart';

class MapPage extends HookConsumerWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exploreState = ref.watch(exploreControllerProvider);
    final places = exploreState.allPlaces;
    final selectedPlace = useState<Place?>(null);

    final markers = places
        .map((place) => _resolveLatLng(place))
        .whereType<_PlaceLocation>()
        .map(
          (_PlaceLocation location) => Marker(
            width: 48,
            height: 48,
            point: location.latLng,
            child: GestureDetector(
              onTap: () => selectedPlace.value = location.place,
              child: _PlacePin(place: location.place),
            ),
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Carte')),
      body: Stack(
        children: <Widget>[
          FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(9.3, 2.3),
              initialZoom: 6.2,
              interactionOptions: InteractionOptions(
                flags:
                    InteractiveFlag.pinchZoom |
                    InteractiveFlag.drag |
                    InteractiveFlag.doubleTapZoom,
              ),
            ),
            children: <Widget>[
              TileLayer(
                urlTemplate:
                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const <String>['a', 'b', 'c'],
                userAgentPackageName: 'com.benintour.app',
                tileBuilder: (context, child, tile) => ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.transparent,
                    BlendMode.srcOver,
                  ),
                  child: child,
                ),
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          if (selectedPlace.value != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Material(
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    height: 280,
                    child: PlaceCard(place: selectedPlace.value!),
                  ),
                ),
              ),
            ),
          if (selectedPlace.value != null)
            Positioned(
              bottom: 24,
              right: 24,
              child: FloatingActionButton.extended(
                onPressed: () => selectedPlace.value = null,
                icon: const Icon(Icons.close),
                label: const Text('Fermer'),
              ),
            ),
          const Positioned(
            left: 16,
            bottom: 16,
            child: Text(
              '© OpenStreetMap contributors',
              style: TextStyle(
                color: Colors.white,
                shadows: <Shadow>[Shadow(color: Colors.black, blurRadius: 4)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlacePin extends StatelessWidget {
  const _PlacePin({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final rawCategory = place.category;
    final category = rawCategory.toLowerCase().trim();

    IconData icon;
    Color color;

    // 1) Mapping sur les catégories "officielles" de l'app (Explorer)
    switch (category) {
      case 'monument':
        icon = Icons.account_balance;
        color = Colors.blueGrey;
        break;
      case 'musée':
      case 'musee':
        icon = Icons.museum;
        color = Colors.deepPurple;
        break;
      case 'site naturel':
      case 'nature':
        icon = Icons.park;
        color = Colors.green;
        break;
      case 'plage':
      case 'littoral':
        icon = Icons.beach_access;
        color = Colors.orangeAccent;
        break;
      case 'parc/zoo':
        icon = Icons.park;
        color = Colors.green;
        break;
      case 'culture':
        icon = Icons.theater_comedy;
        color = Colors.pinkAccent;
        break;
      case 'patrimoine':
        icon = Icons.auto_awesome;
        color = Colors.indigo;
        break;
      case 'marché/artisanat':
        icon = Icons.storefront;
        color = Colors.brown;
        break;
      case 'spirituel':
        icon = Icons.forest;
        color = Colors.teal;
        break;
      case 'autre':
        icon = Icons.location_on;
        color = Colors.redAccent;
        break;
      default:
        // 2) Fallback heuristique pour les anciens enregistrements
        final c = category;
        if (c.contains('musée') || c.contains('musee')) {
          icon = Icons.museum;
          color = Colors.deepPurple;
        } else if (c.contains('plage') ||
            c.contains('côte') ||
            c.contains('cote') ||
            c.contains('littoral')) {
          icon = Icons.beach_access;
          color = Colors.orangeAccent;
        } else if (c.contains('parc') ||
            c.contains('zoo') ||
            c.contains('réserve') ||
            c.contains('reserve')) {
          icon = Icons.park;
          color = Colors.green;
        } else if (c.contains('temple') ||
            c.contains('forêt') ||
            c.contains('foret') ||
            c.contains('sacré') ||
            c.contains('sacre')) {
          icon = Icons.forest;
          color = Colors.teal;
        } else if (c.contains('marché') ||
            c.contains('marche') ||
            c.contains('village')) {
          icon = Icons.storefront;
          color = Colors.brown;
        } else if (c.contains('monument') ||
            c.contains('place') ||
            c.contains('palais')) {
          icon = Icons.account_balance;
          color = Colors.blueGrey;
        } else {
          icon = Icons.location_on;
          color = Colors.redAccent;
        }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _PlaceLocation {
  const _PlaceLocation(this.place, this.latLng);

  final Place place;
  final LatLng latLng;
}

_PlaceLocation? _resolveLatLng(Place place) {
  // On privilégie les coordonnées explicites du lieu si elles sont présentes
  if (place.latitude != null && place.longitude != null) {
    return _PlaceLocation(place, LatLng(place.latitude!, place.longitude!));
  }

  // Fallback : coordonnées approximatives par région
  final coords = GeoUtils.coordinatesForRegion(place.region);
  if (coords == null) return null;
  return _PlaceLocation(place, LatLng(coords.lat, coords.lng));
}
