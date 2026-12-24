import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:benin_tour/core/config/app_constants.dart';
import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/features/passport/presentation/controllers/passport_controller.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import 'package:benin_tour/features/places/domain/entities/place_category.dart';
import 'package:benin_tour/features/places/presentation/controllers/places_controller.dart';

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  final MapController _mapController = MapController();
  late final PageController _cardController = PageController(
    viewportFraction: 0.88,
  );

  PlaceCategory? _selectedCategory;
  int? _selectedIndex;
  bool _syncingFromMarker = false;

  static const LatLng _beninCenter = LatLng(9.15, 2.25);

  void _focusZone(LatLng target, double zoom) {
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = null);
    _mapController.move(target, zoom);
  }

  void _selectPlace(List<Place> visible, int index) {
    HapticFeedback.lightImpact();
    final place = visible[index];
    setState(() => _selectedIndex = index);
    _mapController.move(LatLng(place.latitude, place.longitude), 11.2);
    if (_cardController.hasClients) {
      _syncingFromMarker = true;
      _cardController
          .animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() => _syncingFromMarker = false);
    }
  }

  Future<void> _openDirections(Place place) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    _cardController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allPlaces =
        ref.watch(placesProvider).asData?.value ?? const <Place>[];
    final visitedIds =
        ref.watch(passportControllerProvider).asData?.value.visitedIds ??
        const <String>{};

    final visiblePlaces = _selectedCategory == null
        ? allPlaces
        : allPlaces
            .where((p) => p.category == _selectedCategory)
            .toList(growable: false);

    final activeIdx =
        (_selectedIndex != null && _selectedIndex! < visiblePlaces.length)
            ? _selectedIndex
            : null;

    final markers = List<Marker>.generate(visiblePlaces.length, (index) {
      final place = visiblePlaces[index];
      final isActive = index == activeIdx;
      final isVisited = visitedIds.contains(place.id);
      return Marker(
        point: LatLng(place.latitude, place.longitude),
        width: isActive ? 175 : 40,
        height: isActive ? 42 : 40,
        child: GestureDetector(
          onTap: () => _selectPlace(visiblePlaces, index),
          child: _EditorialMarker(
            place: place,
            isActive: isActive,
            isVisited: isVisited,
          ),
        ),
      );
    });

    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        children: <Widget>[
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _beninCenter,
              initialZoom: 6.5,
              minZoom: 5.5,
              maxZoom: 17.5,
              onTap: (_, _) {
                if (_selectedIndex != null) {
                  setState(() => _selectedIndex = null);
                }
              },
            ),
            children: <Widget>[
              TileLayer(
                urlTemplate: isDark
                    ? AppConstants.darkMapTileUrl
                    : AppConstants.lightMapTileUrl,
                userAgentPackageName: AppConstants.packageName,
                retinaMode: true,
              ),
              MarkerLayer(markers: markers),
            ],
          ),

          // Bandeau flottant supérieur : titre + filtres catégories + raccourcis Sud/Centre/Nord
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: <Widget>[
                      _GlassMapPill(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.map_rounded,
                              size: 16,
                              color: palette.terracotta,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${visiblePlaces.length} SITES AU BÉNIN',
                              style: AppTheme.monoMeta(
                                context,
                                color: palette.ink,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      _ZoneShortcut(
                        label: 'Tout',
                        onTap: () => _focusZone(_beninCenter, 6.5),
                      ),
                      const SizedBox(width: 6),
                      _ZoneShortcut(
                        label: 'Sud',
                        onTap: () => _focusZone(const LatLng(6.48, 2.22), 9.4),
                      ),
                      const SizedBox(width: 6),
                      _ZoneShortcut(
                        label: 'Nord',
                        onTap: () => _focusZone(const LatLng(10.35, 1.90), 7.6),
                      ),
                    ],
                  ),
                ),

                // Filtres catégories flottants
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: <Widget>[
                      _MapCategoryPill(
                        label: 'Tous',
                        icon: Icons.apps_rounded,
                        color: palette.terracotta,
                        selected: _selectedCategory == null,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedCategory = null;
                            _selectedIndex = null;
                          });
                        },
                      ),
                      ...PlaceCategory.values.map(
                        (cat) => _MapCategoryPill(
                          label: cat.label,
                          icon: cat.icon,
                          color: cat.color,
                          selected: _selectedCategory == cat,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _selectedCategory =
                                  _selectedCategory == cat ? null : cat;
                              _selectedIndex = null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Carrousel flottant synchronisé avec la caméra de la carte
          if (activeIdx != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPadding + 92,
              height: 152,
              child: PageView.builder(
                controller: _cardController,
                itemCount: visiblePlaces.length,
                onPageChanged: (page) {
                  if (_syncingFromMarker) return;
                  final place = visiblePlaces[page];
                  HapticFeedback.selectionClick();
                  setState(() => _selectedIndex = page);
                  _mapController.move(
                    LatLng(place.latitude, place.longitude),
                    11.2,
                  );
                },
                itemBuilder: (context, index) {
                  final place = visiblePlaces[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _MapPreviewCard(
                      place: place,
                      isVisited: visitedIds.contains(place.id),
                      onOpenDetail: () => context.push(
                        Routes.placeDetailPath(place.id),
                        extra: place,
                      ),
                      onOpenDirections: () => _openDirections(place),
                    ),
                  );
                },
              ),
            ),

          // Attribution OSM / Carto discrète
          Positioned(
            left: 16,
            bottom: bottomPadding + (activeIdx != null ? 250 : 88),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: palette.surface.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '© OpenStreetMap • CARTO',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialMarker extends StatelessWidget {
  const _EditorialMarker({
    required this.place,
    required this.isActive,
    required this.isVisited,
  });

  final Place place;
  final bool isActive;
  final bool isVisited;

  @override
  Widget build(BuildContext context) {
    final pinColor = isVisited ? const Color(0xFF1F7A53) : place.category.color;

    if (isActive) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF161412),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFE5B34A), width: 1.5),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(place.category.icon, size: 15, color: const Color(0xFFE5B34A)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  place.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFF5F0E6),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: pinColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.2),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Icon(place.category.icon, size: 16, color: Colors.white),
      ),
    );
  }
}

class _MapPreviewCard extends StatelessWidget {
  const _MapPreviewCard({
    required this.place,
    required this.isVisited,
    required this.onOpenDetail,
    required this.onOpenDirections,
  });

  final Place place;
  final bool isVisited;
  final VoidCallback onOpenDetail;
  final VoidCallback onOpenDirections;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GestureDetector(
      onTap: onOpenDetail,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.hairline),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x28000000),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: 112,
                height: double.infinity,
                child: AppNetworkImage(
                  imageUrl: place.heroImageUrl,
                  fallbackColor: place.category.color,
                  fallbackIcon: place.category.icon,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '${place.city.toUpperCase()} • ${place.department.name.toUpperCase()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.monoMeta(
                                context,
                                color: palette.terracotta,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                          if (isVisited)
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: Color(0xFF1F7A53),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.editorialSerif(
                          context,
                          fontSize: 17,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            minimumSize: const Size(0, 36),
                          ),
                          onPressed: onOpenDetail,
                          child: const Text('Explorer'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: 'Itinéraire GPS',
                        onPressed: onOpenDirections,
                        icon: const Icon(Icons.directions_rounded, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassMapPill extends StatelessWidget {
  const _GlassMapPill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.hairline),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _ZoneShortcut extends StatelessWidget {
  const _ZoneShortcut({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: palette.dockBackground,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTheme.monoMeta(
            context,
            color: palette.dockForeground,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

class _MapCategoryPill extends StatelessWidget {
  const _MapCategoryPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? color : palette.surface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? color : palette.hairline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 15, color: selected ? Colors.white : color),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 12,
                  color: selected ? Colors.white : palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
