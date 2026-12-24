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
import 'package:benin_tour/core/utils/geo_distance.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/benin_pattern_painter.dart';
import 'package:benin_tour/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:benin_tour/features/passport/presentation/controllers/passport_controller.dart';
import '../../domain/entities/place.dart';
import '../controllers/places_controller.dart';

class PlaceDetailPage extends ConsumerStatefulWidget {
  const PlaceDetailPage({
    super.key,
    required this.placeId,
    this.initialPlace,
  });

  final String placeId;
  final Place? initialPlace;

  @override
  ConsumerState<PlaceDetailPage> createState() => _PlaceDetailPageState();
}

class _PlaceDetailPageState extends ConsumerState<PlaceDetailPage> {
  int _galleryIndex = 0;
  int _activeTab = 0;
  final TextEditingController _noteController = TextEditingController();
  bool _noteInitialized = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _openGoogleMaps(Place place) async {
    HapticFeedback.lightImpact();
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _toggleCheckIn(Place place) async {
    HapticFeedback.heavyImpact();
    final added = await ref
        .read(passportControllerProvider.notifier)
        .toggleVisited(place.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? 'Tampon ${place.department.stampCode} validé ! +25 XP ajoutés à ton Passeport.'
              : 'Visite retirée de ton Passeport.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final placesAsync = ref.watch(placesProvider);
    final place = widget.initialPlace ?? ref.watch(placeByIdProvider(widget.placeId));

    if (place == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: placesAsync.isLoading
              ? const CircularProgressIndicator()
              : const Text('Site introuvable dans le catalogue.'),
        ),
      );
    }

    final isFavorite = ref.watch(
      favoritesControllerProvider.select(
        (v) => v.asData?.value.contains(place.id) ?? false,
      ),
    );
    final passportState = ref.watch(passportControllerProvider).asData?.value;
    final isVisited = passportState?.visitedIds.contains(place.id) ?? false;
    final savedNote = passportState?.notes[place.id] ?? '';
    if (!_noteInitialized && passportState != null) {
      _noteController.text = savedNote;
      _noteInitialized = true;
    }

    final nearby = ref.watch(nearbyPlacesProvider(place));
    final images = place.imageUrls;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          // Hero Parallax Plein Écran
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            stretch: true,
            backgroundColor: palette.canvas,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: _GlassCircleButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => context.pop(),
              ),
            ),
            actions: <Widget>[
              _GlassCircleButton(
                icon: isFavorite
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                activeColor: isFavorite ? palette.terracotta : null,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  ref
                      .read(favoritesControllerProvider.notifier)
                      .toggleFavorite(place.id);
                },
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (images.isEmpty)
                    AppNetworkImage(
                      imageUrl: null,
                      fallbackColor: place.category.color,
                      fallbackIcon: place.category.icon,
                    )
                  else
                    PageView.builder(
                      itemCount: images.length,
                      onPageChanged: (idx) =>
                          setState(() => _galleryIndex = idx),
                      itemBuilder: (context, index) {
                        final img = AppNetworkImage(
                          imageUrl: images[index],
                          fallbackColor: place.category.color,
                          fallbackIcon: place.category.icon,
                        );
                        return index == 0
                            ? Hero(tag: 'grid_${place.id}', child: img)
                            : img;
                      },
                    ),
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: <double>[0.0, 0.45, 1.0],
                          colors: <Color>[
                            Color(0x6612110F),
                            Colors.transparent,
                            Color(0xAA12110F),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Indicateurs galerie + attribution discrète
                  if (images.length > 1)
                    Positioned(
                      bottom: 36,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(images.length, (i) {
                          final active = i == _galleryIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 4,
                            width: active ? 24 : 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFFE5B34A)
                                  : Colors.white.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        }),
                      ),
                    ),
                  // Coins arrondis remontants (effet feuille éditoriale chevauchante)
                  Positioned(
                    bottom: -1,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 24,
                      decoration: BoxDecoration(
                        color: palette.canvas,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Contenu éditorial
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Micro-étiquettes géographiques & UNESCO
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        '${place.city.toUpperCase()} • ${place.department.name.toUpperCase()}',
                        style: AppTheme.monoMeta(
                          context,
                          color: palette.terracotta,
                          fontSize: 11,
                        ),
                      ),
                      if (place.unesco)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: palette.royalGold.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: palette.royalGold),
                          ),
                          child: Text(
                            'UNESCO',
                            style: AppTheme.monoMeta(
                              context,
                              color: palette.royalGold,
                              fontSize: 9.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Titre Display Serif
                  Text(
                    place.name,
                    style: AppTheme.editorialSerif(context, fontSize: 30),
                  ),
                  const SizedBox(height: 16),

                  // Actions rapides : Check-in Passeport (+25 XP) + Itinéraire GPS
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: isVisited
                                ? const Color(0xFF1F7A53)
                                : palette.forest,
                            foregroundColor: const Color(0xFFF5F0E6),
                          ),
                          onPressed: () => _toggleCheckIn(place),
                          icon: Icon(
                            isVisited
                                ? Icons.verified_rounded
                                : Icons.approval_rounded,
                            size: 18,
                          ),
                          label: Text(
                            isVisited
                                ? 'Lieu tamponné ✓'
                                : 'J’y suis allé (+25 XP)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => _openGoogleMaps(place),
                        icon: const Icon(Icons.directions_rounded, size: 18),
                        label: const Text('Y aller'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Bandeau muséal à 3 colonnes séparées par filets 1 px (inspiration Monument/WANDER)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: palette.hairline),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: _SpecCell(
                              label: 'CATÉGORIE',
                              value: place.category.singularLabel,
                            ),
                          ),
                          VerticalDivider(color: palette.hairline, width: 16),
                          Expanded(
                            child: _SpecCell(
                              label: 'SAISON IDÉALE',
                              value: place.bestTimeToVisit,
                            ),
                          ),
                          VerticalDivider(color: palette.hairline, width: 16),
                          Expanded(
                            child: _SpecCell(
                              label: 'TAMPON',
                              value: place.department.stampCode,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Onglets pilules éditoriaux
                  Row(
                    children: <Widget>[
                      _PillTab(
                        label: 'Récit',
                        selected: _activeTab == 0,
                        onTap: () => setState(() => _activeTab = 0),
                      ),
                      const SizedBox(width: 8),
                      _PillTab(
                        label: 'Pratique',
                        selected: _activeTab == 1,
                        onTap: () => setState(() => _activeTab = 1),
                      ),
                      const SizedBox(width: 8),
                      _PillTab(
                        label: 'Carte & Notes',
                        selected: _activeTab == 2,
                        onTap: () => setState(() => _activeTab = 2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Contenu selon l'onglet
                  if (_activeTab == 0) ...<Widget>[
                    Text(
                      place.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.surfaceVariant,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.route_rounded,
                            color: palette.terracotta,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Circuit conseillé : ${place.circuitStage}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (_activeTab == 1) ...<Widget>[
                    _EditorialInfoBlock(
                      title: 'Activités sur place',
                      icon: Icons.local_activity_outlined,
                      content: place.activities.isEmpty
                          ? 'Visite libre, découverte culturelle et photographie.'
                          : place.activities,
                    ),
                    const SizedBox(height: 16),
                    _EditorialInfoBlock(
                      title: 'Accès & conseils',
                      icon: Icons.directions_car_outlined,
                      content: place.accessibility.isEmpty
                          ? 'Renseignez-vous auprès d’un guide local agréé.'
                          : place.accessibility,
                    ),
                  ] else ...<Widget>[
                    // Mini-carte FlutterMap 8 conforme (avec userAgentPackageName)
                    SizedBox(
                      height: 210,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(
                              place.latitude,
                              place.longitude,
                            ),
                            initialZoom: 12.5,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none,
                            ),
                          ),
                          children: <Widget>[
                            TileLayer(
                              urlTemplate:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppConstants.darkMapTileUrl
                                  : AppConstants.lightMapTileUrl,
                              userAgentPackageName: AppConstants.packageName,
                              retinaMode: true,
                            ),
                            MarkerLayer(
                              markers: <Marker>[
                                Marker(
                                  point: LatLng(
                                    place.latitude,
                                    place.longitude,
                                  ),
                                  width: 44,
                                  height: 44,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: palette.terracotta,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.5,
                                      ),
                                    ),
                                    child: Icon(
                                      place.category.icon,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'GPS : ${place.latitude.toStringAsFixed(5)}° N, ${place.longitude.toStringAsFixed(5)}° E',
                      style: AppTheme.monoMeta(context, fontSize: 10.5),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'MON CARNET PERSONNEL',
                      style: AppTheme.monoMeta(context),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _noteController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText:
                            'Note un souvenir, un guide local ou un bon plan…',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(color: palette.hairline),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await ref
                              .read(passportControllerProvider.notifier)
                              .saveNote(place.id, _noteController.text);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Note enregistrée dans ton carnet.'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_note_rounded, size: 18),
                        label: const Text('Enregistrer la note'),
                      ),
                    ),
                  ],

                  // Attribution Wikimedia discrète
                  if (place.imageAttributions.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 22),
                    Text(
                      'Photo : ${place.imageAttributions.first.file} (${place.imageAttributions.first.license})',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                      ),
                    ),
                  ],

                  // Boucle de découverte : À découvrir à proximité (Haversine)
                  if (nearby.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 26),
                    const BeninEditorialDivider(),
                    const SizedBox(height: 18),
                    Text(
                      'À DÉCOUVRIR À PROXIMITÉ',
                      style: AppTheme.monoMeta(context),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 162,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: nearby.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final item = nearby[index];
                          return GestureDetector(
                            onTap: () => context.push(
                              Routes.placeDetailPath(item.place.id),
                              extra: item.place,
                            ),
                            child: Container(
                              width: 175,
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: palette.hairline),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  SizedBox(
                                    height: 92,
                                    width: double.infinity,
                                    child: AppNetworkImage(
                                      imageUrl: item.place.heroImageUrl,
                                      fallbackColor: item.place.category.color,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          GeoDistance.formatKm(item.distanceKm),
                                          style: AppTheme.monoMeta(
                                            context,
                                            color: palette.terracotta,
                                            fontSize: 9.5,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.place.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleSmall?.copyWith(
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({
    required this.icon,
    required this.onTap,
    this.activeColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: activeColor ?? const Color(0x77161412),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.28),
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecCell extends StatelessWidget {
  const _SpecCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTheme.monoMeta(context, fontSize: 9)),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 12.5),
        ),
      ],
    );
  }
}

class _PillTab extends StatelessWidget {
  const _PillTab({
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
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? palette.ink : palette.surfaceVariant,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 12.5,
            color: selected ? palette.canvas : palette.ink,
          ),
        ),
      ),
    );
  }
}

class _EditorialInfoBlock extends StatelessWidget {
  const _EditorialInfoBlock({
    required this.title,
    required this.icon,
    required this.content,
  });

  final String title;
  final IconData icon;
  final String content;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18, color: palette.terracotta),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 8),
          Text(content, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
