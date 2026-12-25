import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/benin_map_tile_layer.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
import 'package:benin_tour/features/passport/presentation/controllers/passport_controller.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import 'package:benin_tour/features/places/domain/entities/place_category.dart';
import 'package:benin_tour/features/places/presentation/controllers/places_controller.dart';

/// Carte plein écran + Feuille blanche glissante à 3 paliers synchronisée (esprit Flighty / Airbnb).
class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  final MapController _mapController = MapController();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  PlaceCategory? _selectedCategory;
  bool _onlyUnesco = false;
  String? _selectedPlaceId;
  int _activeRegion = 0; // 0=Tout, 1=Sud, 2=Centre, 3=Nord

  static const LatLng _beninCenter = LatLng(9.15, 2.25);

  void _focusZone(int regionIndex, LatLng target, double zoom) {
    HapticFeedback.selectionClick();
    setState(() {
      _activeRegion = regionIndex;
      _selectedPlaceId = null;
    });
    _mapController.move(target, zoom);
  }

  void _selectPlace(Place place, {bool expandSheetToMid = false}) {
    HapticFeedback.lightImpact();
    setState(() => _selectedPlaceId = place.id);
    // Décale légèrement le centre vers le bas pour garder le pin visible au-dessus de la feuille
    _mapController.move(LatLng(place.latitude - 0.06, place.longitude), 11.4);
    if (expandSheetToMid && _sheetController.isAttached) {
      if (_sheetController.size < 0.36) {
        _sheetController.animateTo(
          0.46,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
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
    _sheetController.dispose();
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

    final visiblePlaces = allPlaces.where((p) {
      if (_onlyUnesco && !p.unesco) return false;
      if (_selectedCategory != null && p.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList(growable: false);

    Place? selectedPlace;
    if (_selectedPlaceId != null) {
      for (final p in visiblePlaces) {
        if (p.id == _selectedPlaceId) {
          selectedPlace = p;
          break;
        }
      }
    }

    final markers = visiblePlaces.map((place) {
      final isSelected = place.id == selectedPlace?.id;
      final isVisited = visitedIds.contains(place.id);
      return Marker(
        point: LatLng(place.latitude, place.longitude),
        width: isSelected ? 190 : 34,
        height: isSelected ? 42 : 34,
        child: GestureDetector(
          onTap: () => _selectPlace(place, expandSheetToMid: true),
          child: _MinimalMapPin(
            key: ValueKey<String>('pin_${place.id}_$isSelected'),
            place: place,
            isSelected: isSelected,
            isVisited: isVisited,
          ),
        ),
      );
    }).toList(growable: false);

    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Carte plein bord
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _beninCenter,
              initialZoom: 6.5,
              minZoom: 5.5,
              maxZoom: 17.5,
              onTap: (_, _) {
                if (_selectedPlaceId != null) {
                  setState(() => _selectedPlaceId = null);
                }
              },
            ),
            children: <Widget>[
              const BeninMapTileLayer(),
              MarkerLayer(markers: markers),
            ],
          ),

          // Capsule flottante supérieure sobre : cadrage rapide Tout · Sud · Centre · Nord
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: palette.glassFill,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: palette.glassBorder,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _RegionTab(
                            label: 'Tout',
                            selected: _activeRegion == 0,
                            onTap: () => _focusZone(0, _beninCenter, 6.5),
                          ),
                          _RegionTab(
                            label: 'Sud',
                            selected: _activeRegion == 1,
                            onTap: () =>
                                _focusZone(1, const LatLng(6.48, 2.22), 9.3),
                          ),
                          _RegionTab(
                            label: 'Centre',
                            selected: _activeRegion == 2,
                            onTap: () =>
                                _focusZone(2, const LatLng(7.75, 2.10), 8.2),
                          ),
                          _RegionTab(
                            label: 'Nord',
                            selected: _activeRegion == 3,
                            onTap: () =>
                                _focusZone(3, const LatLng(10.40, 1.88), 7.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Feuille blanche glissante à 3 paliers (Aperçu 0.24 · Split 0.50 · Liste 0.88)
          DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: 0.36,
            minChildSize: 0.22,
            maxChildSize: 0.88,
            snap: true,
            snapSizes: const <double>[0.22, 0.50, 0.88],
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.45 : 0.10,
                      ),
                      blurRadius: 28,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  child: CustomScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    slivers: <Widget>[
                      // Poignée + En-tête + Filtres sobres
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const SizedBox(height: 10),
                            Center(
                              child: Container(
                                width: 36,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: palette.hairline,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    'Explorer la carte',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  Text(
                                    '${visiblePlaces.length} lieux',
                                    style: AppTheme.tabular(
                                      context,
                                      fontSize: 13,
                                      color: palette.inkSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                              child: Row(
                                children: <Widget>[
                                  _SheetFilterPill(
                                    label: 'Tous',
                                    selected:
                                        !_onlyUnesco &&
                                        _selectedCategory == null,
                                    onTap: () => setState(() {
                                      _onlyUnesco = false;
                                      _selectedCategory = null;
                                    }),
                                  ),
                                  _SheetFilterPill(
                                    label: 'UNESCO',
                                    selected: _onlyUnesco,
                                    onTap: () => setState(() {
                                      _onlyUnesco = !_onlyUnesco;
                                      _selectedCategory = null;
                                    }),
                                  ),
                                  ...PlaceCategory.values.map(
                                        (cat) => _SheetFilterPill(
                                          label: cat.label,
                                          selected:
                                              !_onlyUnesco &&
                                              _selectedCategory == cat,
                                          onTap: () => setState(() {
                                            _onlyUnesco = false;
                                            _selectedCategory =
                                                _selectedCategory == cat
                                                ? null
                                                : cat;
                                          }),
                                        ),
                                      ),
                                ],
                              ),
                            ),
                            Divider(color: palette.hairline, height: 1),
                          ],
                        ),
                      ),

                      // Fiche active mise en avant si un marqueur est sélectionné
                      if (selectedPlace != null)
                        SliverToBoxAdapter(
                          child: _SelectedPlaceBanner(
                            place: selectedPlace,
                            isVisited: visitedIds.contains(selectedPlace.id),
                            onClose: () =>
                                setState(() => _selectedPlaceId = null),
                            onOpenDetail: () => context.push(
                              Routes.placeDetailPath(selectedPlace!.id),
                              extra: selectedPlace,
                            ),
                            onDirections: () => _openDirections(selectedPlace!),
                          ),
                        ),

                      // Liste synchronisée façon Flighty (filets 0.75px, zéro boîtes)
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          4,
                          20,
                          bottomPad + 104,
                        ),
                        sliver: SliverList.separated(
                          itemCount: visiblePlaces.length,
                          separatorBuilder: (_, _) =>
                              Divider(color: palette.hairline, height: 1),
                          itemBuilder: (context, index) {
                            final place = visiblePlaces[index];
                            final isSelected = place.id == selectedPlace?.id;
                            final isVisited = visitedIds.contains(place.id);
                            return PressableScale(
                              pressedScale: 0.985,
                              onTap: () => _selectPlace(place),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(11),
                                      child: SizedBox(
                                        width: 48,
                                        height: 48,
                                        child: AppNetworkImage(
                                          imageUrl: place.heroImageUrl,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            children: <Widget>[
                                              if (isVisited) ...<Widget>[
                                                Container(
                                                  width: 6,
                                                  height: 6,
                                                  decoration: BoxDecoration(
                                                    color: palette.accent,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                              ],
                                              Expanded(
                                                child: Text(
                                                  place.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        color: isSelected
                                                            ? palette.accent
                                                            : palette.ink,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${place.city} · ${place.department.name} · ${place.category.singularLabel}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    PressableScale(
                                      pressedScale: 0.88,
                                      onTap: () => context.push(
                                        Routes.placeDetailPath(place.id),
                                        extra: place,
                                      ),
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: palette.canvasSubtle,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 16,
                                          color: palette.ink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MinimalMapPin extends StatelessWidget {
  const _MinimalMapPin({
    super.key,
    required this.place,
    required this.isSelected,
    required this.isVisited,
  });

  final Place place;
  final bool isSelected;
  final bool isVisited;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (isSelected) {
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.72, end: 1.0),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white, width: 1.8),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x42000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              place.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.15,
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: isVisited ? palette.accent : palette.ink,
          shape: BoxShape.circle,
          border: Border.all(color: palette.surface, width: 2.4),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x2E000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            color: isVisited ? Colors.white : palette.surface,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _RegionTab extends StatelessWidget {
  const _RegionTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? palette.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? palette.canvas : palette.ink,
          ),
        ),
      ),
    );
  }
}

class _SheetFilterPill extends StatelessWidget {
  const _SheetFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: PressableScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
          decoration: BoxDecoration(
            color: selected ? palette.ink : palette.canvasSubtle,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: selected ? palette.canvas : palette.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedPlaceBanner extends StatelessWidget {
  const _SelectedPlaceBanner({
    required this.place,
    required this.isVisited,
    required this.onClose,
    required this.onOpenDetail,
    required this.onDirections,
  });

  final Place place;
  final bool isVisited;
  final VoidCallback onClose;
  final VoidCallback onOpenDetail;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.canvasSubtle,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 66,
                  height: 66,
                  child: AppNetworkImage(imageUrl: place.heroImageUrl),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${place.city} · ${place.department.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (isVisited) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        'Tamponné · ${place.department.stampCode}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PressableScale(
                onTap: onClose,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: palette.inkTertiary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: PressableScale(
                  onTap: onOpenDetail,
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Voir la fiche',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PressableScale(
                onTap: onDirections,
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.near_me_outlined,
                        size: 15,
                        color: palette.ink,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Y aller',
                        style: Theme.of(
                          context,
                        ).textTheme.titleSmall?.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
