import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/gestures.dart';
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
import 'package:benin_tour/core/utils/geo_distance.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/benin_map_tile_layer.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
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

class _PlaceDetailPageState extends ConsumerState<PlaceDetailPage>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  int _galleryIndex = 0;
  double _headerProgress = 0.0;
  bool _showStampBurst = false;

  late final AnimationController _stampController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final p = ((_scrollController.offset - 220) / 80).clamp(0.0, 1.0);
    if ((p - _headerProgress).abs() > 0.02) {
      setState(() => _headerProgress = p);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _stampController.dispose();
    super.dispose();
  }

  Future<void> _openGoogleMaps(Place place) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _toggleStamp(Place place) async {
    final added = await ref
        .read(passportControllerProvider.notifier)
        .toggleVisited(place.id);
    if (!mounted) return;

    if (added) {
      HapticFeedback.heavyImpact();
      setState(() => _showStampBurst = true);
      await _stampController.forward(from: 0);
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (mounted) {
        setState(() => _showStampBurst = false);
      }
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _openNoteComposer(Place place, String currentNote) async {
    final palette = context.palette;
    final textController = TextEditingController(text: currentNote);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      barrierColor: palette.scrim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final kb = MediaQuery.viewInsetsOf(sheetContext).bottom;
        final safe = MediaQuery.paddingOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, kb + safe + 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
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
              const SizedBox(height: 16),
              Text(
                'Note personnelle',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 2),
              Text(
                place.name,
                style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                  color: palette.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: textController,
                autofocus: true,
                maxLines: 4,
                minLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Un souvenir, un guide local, une impression…',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(
                      'Annuler',
                      style: TextStyle(color: palette.inkSecondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      await ref
                          .read(passportControllerProvider.notifier)
                          .saveNote(place.id, textController.text);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: const Text('Enregistrer'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final placesAsync = ref.watch(placesProvider);
    final place =
        widget.initialPlace ?? ref.watch(placeByIdProvider(widget.placeId));

    if (place == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: placesAsync.isLoading
              ? const CircularProgressIndicator()
              : const Text('Lieu introuvable.'),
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

    final nearby = ref.watch(nearbyPlacesProvider(place));
    final images = place.imageUrls;
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Lecture continue fluide sans onglets cachés
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: <Widget>[
              // Galerie plein bord + compteur sobre « 1 / 3 »
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 375,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      if (images.isEmpty)
                        AppNetworkImage(
                          imageUrl: null,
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
                              fallbackIcon: place.category.icon,
                            );
                            return index == 0
                                ? Hero(tag: 'grid_${place.id}', child: img)
                                : img;
                          },
                        ),

                      // Léger voile supérieur pour garantir la lisibilité des boutons ronds
                      const IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: <double>[0.0, 0.32, 1.0],
                              colors: <Color>[
                                Color(0x55000000),
                                Color(0x00000000),
                                Color(0x22000000),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Compteur tabulaire discret façon Airbnb (« 1 / 3 »)
                      if (images.length > 1)
                        Positioned(
                          right: 18,
                          bottom: 18,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.62),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${_galleryIndex + 1} / ${images.length}',
                              style: AppTheme.tabular(
                                context,
                                fontSize: 11.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Contenu éditorial aéré sur fond blanc / obsidienne
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 22, 20, bottomPad + 112),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Titre principal + sceau d'encre si tamponné
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              place.name,
                              style: AppTheme.headline(context, fontSize: 27),
                            ),
                          ),
                          if (isVisited) ...<Widget>[
                            const SizedBox(width: 12),
                            Transform.rotate(
                              angle: -0.08,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.accentSoft,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: palette.accent,
                                    width: 1.2,
                                  ),
                                ),
                                child: Text(
                                  place.department.stampCode,
                                  style: AppTheme.tabular(
                                    context,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: palette.accent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Localisation avec département cliquable en Vermillon (style Memox / Zeitgeist)
                      Text.rich(
                        TextSpan(
                          style: Theme.of(context).textTheme.bodyMedium,
                          children: <InlineSpan>[
                            TextSpan(text: '${place.city} · '),
                            TextSpan(
                              text: place.department.name,
                              style: TextStyle(
                                color: palette.accent,
                                fontWeight: FontWeight.w600,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  HapticFeedback.selectionClick();
                                  ref
                                      .read(exploreFilterProvider.notifier)
                                      .setDepartment(place.department);
                                  context.go(Routes.explore);
                                },
                            ),
                            if (place.unesco)
                              const TextSpan(text: ' · Patrimoine UNESCO'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Faits clés séparés uniquement par de fins filets 0.75px (zéro boîte encadrée)
                      Divider(color: palette.hairline, height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: _BareFactColumn(
                                label: 'Catégorie',
                                value: place.category.singularLabel,
                              ),
                            ),
                            Expanded(
                              child: _BareFactColumn(
                                label: 'Période idéale',
                                value: place.bestTimeToVisit,
                              ),
                            ),
                            Expanded(
                              child: _BareFactColumn(
                                label: 'Tampon',
                                value: place.department.stampCode,
                                isTabular: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(color: palette.hairline, height: 1),
                      const SizedBox(height: 22),

                      // Récit continu + lien hypertexte de route en Vermillon
                      Text(
                        place.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 14),
                      PressableScale(
                        onTap: () {
                          ref
                              .read(exploreFilterProvider.notifier)
                              .setCircuitStage(place.circuitStage);
                          context.go(Routes.explore);
                        },
                        child: Text.rich(
                          TextSpan(
                            style: Theme.of(context).textTheme.bodyMedium,
                            children: <InlineSpan>[
                              const TextSpan(text: 'Étape du circuit '),
                              TextSpan(
                                text: '${place.circuitStage} →',
                                style: TextStyle(
                                  color: palette.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Repères pratiques épurés (sans cartes dans des cartes)
                      Divider(color: palette.hairline, height: 1),
                      const SizedBox(height: 20),
                      Text(
                        'Repères pratiques',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      _PracticalRow(
                        icon: Icons.compass_calibration_outlined,
                        title: 'Sur place',
                        body: place.activities.isEmpty
                            ? 'Visite libre, découverte culturelle et photographie.'
                            : place.activities,
                      ),
                      const SizedBox(height: 14),
                      _PracticalRow(
                        icon: Icons.route_outlined,
                        title: 'Accès & conseil',
                        body: place.accessibility.isEmpty
                            ? 'Accessible par la route ; guide local recommandé.'
                            : place.accessibility,
                      ),
                      const SizedBox(height: 24),

                      // Note personnelle en 1 tap (style Zeitgeist)
                      Divider(color: palette.hairline, height: 1),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            'Mon carnet',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          PressableScale(
                            onTap: () => _openNoteComposer(place, savedNote),
                            child: Text(
                              savedNote.isEmpty ? 'Ajouter une note' : 'Modifier',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: palette.accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      PressableScale(
                        pressedScale: 0.985,
                        onTap: () => _openNoteComposer(place, savedNote),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: palette.canvasSubtle,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            savedNote.isEmpty
                                ? 'Noter un souvenir, un contact ou une impression sur ${place.name}…'
                                : savedNote,
                            style: savedNote.isEmpty
                                ? Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: palette.inkTertiary)
                                : Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(fontSize: 14.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),

                      // Mini-carte nette
                      Divider(color: palette.hairline, height: 1),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            'Localisation',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${place.latitude.toStringAsFixed(4)}° N, ${place.longitude.toStringAsFixed(4)}° E',
                            style: AppTheme.tabular(
                              context,
                              fontSize: 12,
                              color: palette.inkTertiary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PressableScale(
                        pressedScale: 0.985,
                        onTap: () => _openGoogleMaps(place),
                        child: SizedBox(
                          height: 190,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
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
                                const BeninMapTileLayer(),
                                MarkerLayer(
                                  markers: <Marker>[
                                    Marker(
                                      point: LatLng(
                                        place.latitude,
                                        place.longitude,
                                      ),
                                      width: 34,
                                      height: 34,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: palette.accent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2.5,
                                          ),
                                          boxShadow: const <BoxShadow>[
                                            BoxShadow(
                                              color: Color(0x33000000),
                                              blurRadius: 8,
                                              offset: Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Rail photos nues « À deux pas » (distance Haversine tabulaire)
                      if (nearby.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 28),
                        Divider(color: palette.hairline, height: 1),
                        const SizedBox(height: 20),
                        Text(
                          'À deux pas',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 174,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: nearby.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final item = nearby[index];
                              return PressableScale(
                                pressedScale: 0.97,
                                onTap: () => context.push(
                                  Routes.placeDetailPath(item.place.id),
                                  extra: item.place,
                                ),
                                child: SizedBox(
                                  width: 158,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: SizedBox(
                                          height: 112,
                                          width: 158,
                                          child: AppNetworkImage(
                                            imageUrl: item.place.heroImageUrl,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        item.place.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.place.city} · ${GeoDistance.formatKm(item.distanceKm)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.tabular(
                                          context,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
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

                      if (place.imageAttributions.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 22),
                        Text(
                          'Crédit photo : ${place.imageAttributions.first.file} (${place.imageAttributions.first.license})',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Barre supérieure qui passe progressivement en verre dépoli au scroll
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 20 * _headerProgress,
                  sigmaY: 20 * _headerProgress,
                ),
                child: Container(
                  padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 10),
                  decoration: BoxDecoration(
                    color: palette.glassFill.withValues(
                      alpha: 0.92 * _headerProgress,
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: palette.hairline.withValues(
                          alpha: _headerProgress,
                        ),
                        width: 0.75,
                      ),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      _AdaptiveHeaderButton(
                        icon: Icons.arrow_back_rounded,
                        progress: _headerProgress,
                        onTap: () => context.pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Opacity(
                          opacity: _headerProgress,
                          child: Text(
                            place.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _AdaptiveHeaderButton(
                        icon: isFavorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        isAccent: isFavorite,
                        progress: _headerProgress,
                        haptic: PressHaptic.medium,
                        onTap: () {
                          ref
                              .read(favoritesControllerProvider.notifier)
                              .toggleFavorite(place.id);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Impression physique du tampon Vermillon au centre lors de la validation
          if (_showStampBurst)
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: AnimatedBuilder(
                    animation: _stampController,
                    builder: (context, child) {
                      final t = Curves.easeOutBack.transform(
                        _stampController.value.clamp(0.0, 1.0),
                      );
                      final scale = 1.65 - (0.65 * t);
                      final opacity = (_stampController.value < 0.15)
                          ? (_stampController.value / 0.15)
                          : 1.0;
                      return Opacity(
                        opacity: opacity.clamp(0.0, 1.0),
                        child: Transform.rotate(
                          angle: -math.pi / 16,
                          child: Transform.scale(scale: scale, child: child),
                        ),
                      );
                    },
                    child: Container(
                      width: 148,
                      height: 148,
                      decoration: BoxDecoration(
                        color: palette.surface.withValues(alpha: 0.94),
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.accent, width: 3),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: palette.accent.withValues(alpha: 0.25),
                            blurRadius: 28,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.accent.withValues(alpha: 0.55),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              place.department.stampCode,
                              style: AppTheme.tabular(
                                context,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: palette.accent,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              place.department.name,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: palette.accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Barre basse fixe en verre dépoli : Tamponner · Itinéraire
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPad + 12),
                  decoration: BoxDecoration(
                    color: palette.glassFill,
                    border: Border(
                      top: BorderSide(color: palette.glassBorder, width: 0.75),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: PressableScale(
                          haptic: PressHaptic.medium,
                          onTap: () => _toggleStamp(place),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            height: 50,
                            decoration: BoxDecoration(
                              color: isVisited
                                  ? palette.accentSoft
                                  : palette.accent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(
                                  isVisited
                                      ? Icons.check_rounded
                                      : Icons.approval_rounded,
                                  size: 18,
                                  color: isVisited
                                      ? palette.accent
                                      : Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isVisited
                                      ? 'Tamponné · ${place.department.stampCode}'
                                      : 'Tamponner la visite',
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        color: isVisited
                                            ? palette.accent
                                            : Colors.white,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      PressableScale(
                        haptic: PressHaptic.light,
                        onTap: () => _openGoogleMaps(place),
                        child: Container(
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            color: palette.canvasSubtle,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.near_me_outlined,
                                size: 17,
                                color: palette.ink,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Itinéraire',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdaptiveHeaderButton extends StatelessWidget {
  const _AdaptiveHeaderButton({
    required this.icon,
    required this.progress,
    required this.onTap,
    this.isAccent = false,
    this.haptic = PressHaptic.selection,
  });

  final IconData icon;
  final double progress;
  final VoidCallback onTap;
  final bool isAccent;
  final PressHaptic haptic;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bg = isAccent
        ? palette.accent
        : Color.lerp(
            Colors.black.withValues(alpha: 0.38),
            palette.canvasSubtle,
            progress,
          )!;
    final fg = isAccent
        ? Colors.white
        : Color.lerp(Colors.white, palette.ink, progress)!;

    return PressableScale(
      pressedScale: 0.88,
      haptic: haptic,
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Icon(icon, size: 19, color: fg),
      ),
    );
  }
}

class _BareFactColumn extends StatelessWidget {
  const _BareFactColumn({
    required this.label,
    required this.value,
    this.isTabular = false,
  });

  final String label;
  final String value;
  final bool isTabular;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: palette.inkTertiary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: isTabular
                ? AppTheme.tabular(
                    context,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  )
                : Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

class _PracticalRow extends StatelessWidget {
  const _PracticalRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 19, color: palette.inkSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 3),
              Text(body, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
