import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/theme/theme_controller.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
import '../../domain/entities/place_category.dart';
import '../controllers/places_controller.dart';
import '../widgets/editorial_place_card.dart';
import '../widgets/surprise_me_dialog.dart';

class ExplorePage extends ConsumerWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final placesAsync = ref.watch(placesProvider);
    final filter = ref.watch(exploreFilterProvider);
    final filterController = ref.read(exploreFilterProvider.notifier);
    final filteredPlaces = ref.watch(filteredPlacesProvider);
    final featuredPlaces = ref.watch(featuredPlacesProvider);
    final circuits = ref.watch(circuitsProvider);

    return Scaffold(
      body: RefreshIndicator(
        color: palette.accent,
        backgroundColor: palette.surface,
        onRefresh: () => ref.read(placesProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: <Widget>[
            // Barre maître unique : « Mi kwabô. » aligné pile au centre optique des 2 icônes 38×38
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: AppTheme.headline(
                              context,
                              fontSize: 27,
                              height: 1.05,
                            ),
                            children: <InlineSpan>[
                              const TextSpan(text: 'Mi kwabô'),
                              TextSpan(
                                text: '.',
                                style: TextStyle(color: palette.accent),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _QuietCircleIconButton(
                        tooltip: 'Découverte au hasard',
                        icon: Icons.style_outlined,
                        onTap: () {
                          final all = placesAsync.asData?.value;
                          if (all != null && all.isNotEmpty) {
                            showSurpriseMeDialog(context, all);
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      _QuietCircleIconButton(
                        tooltip: 'Changer de thème',
                        icon: Theme.of(context).brightness == Brightness.dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        onTap: () =>
                            ref.read(themeModeProvider.notifier).toggleDark(),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Segments monochromes sobres à soulignement Vermillon (zéro pilules multicolores)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: <Widget>[
                        _UnderlineSegment(
                          label: 'Tout',
                          selected:
                              filter.category == null && !filter.onlyUnesco,
                          onTap: () {
                            if (filter.onlyUnesco) {
                              filterController.toggleUnesco();
                            }
                            filterController.toggleCategory(null);
                          },
                        ),
                        _UnderlineSegment(
                          label: 'UNESCO',
                          selected: filter.onlyUnesco,
                          onTap: filterController.toggleUnesco,
                        ),
                        ...PlaceCategory.values.map(
                              (cat) => _UnderlineSegment(
                                label: cat.label,
                                selected:
                                    !filter.onlyUnesco &&
                                    filter.category == cat,
                                onTap: () {
                                  if (filter.onlyUnesco) {
                                    filterController.toggleUnesco();
                                  }
                                  filterController.toggleCategory(cat);
                                },
                              ),
                            ),
                      ],
                    ),
                  ),
                  Divider(color: palette.hairline, height: 1),
                ],
              ),
            ),

            // Pastille de filtre contextuel si département / circuit / requête Spotlight actif
            if (filter.department != null ||
                filter.circuitStage != null ||
                filter.query.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      if (filter.department != null)
                        _ActiveFilterPill(
                          label: filter.department!.name,
                          onClear: () => filterController.setDepartment(null),
                        ),
                      if (filter.circuitStage != null)
                        _ActiveFilterPill(
                          label: filter.circuitStage!,
                          onClear: () => filterController.setCircuitStage(null),
                        ),
                      if (filter.query.isNotEmpty)
                        _ActiveFilterPill(
                          label: '« ${filter.query} »',
                          onClear: () => filterController.setQuery(''),
                        ),
                      PressableScale(
                        onTap: filterController.resetAll,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Text(
                            'Tout afficher',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: palette.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Corps principal de la galerie
            ...placesAsync.when(
              loading: () => <Widget>[
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (err, _) => <Widget>[
                SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Impossible de charger le catalogue : $err'),
                    ),
                  ),
                ),
              ],
              data: (allPlaces) {
                final slivers = <Widget>[];

                if (!filter.hasActiveFilters && allPlaces.isNotEmpty) {
                  final spotlightPool = featuredPlaces.isNotEmpty
                      ? featuredPlaces
                      : allPlaces;
                  final heroPlace =
                      spotlightPool[DateTime.now().day % spotlightPool.length];
                  final unescoPlaces = allPlaces
                      .where((p) => p.unesco && p.id != heroPlace.id)
                      .toList(growable: false);

                  // 1. Grand focus 4:5 plein cadre
                  slivers.add(
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                        child: HeroSpotlightCard(place: heroPlace),
                      ),
                    ),
                  );

                  // 2. Rail horizontal « Patrimoine UNESCO » (photos nues sur blanc)
                  if (unescoPlaces.isNotEmpty) {
                    slivers.add(
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _SectionHeader(
                              title: 'Patrimoine mondial UNESCO',
                              trailingCount: '${unescoPlaces.length + 1}',
                              onTrailingTap: filterController.toggleUnesco,
                            ),
                            SizedBox(
                              height: 232,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                itemCount: unescoPlaces.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 14),
                                itemBuilder: (context, index) {
                                  return SizedBox(
                                    width: 196,
                                    child: EditorialPlaceCard(
                                      place: unescoPlaces[index],
                                      heroTagPrefix: 'unesco',
                                      aspectRatio: 1.08,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // 3. Rail « Routes & circuits » numérotés 01–06 en chiffres tabulaires
                  if (circuits.isNotEmpty) {
                    slivers.add(
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const _SectionHeader(title: 'Routes & circuits'),
                            SizedBox(
                              height: 132,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                itemCount: circuits.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, index) {
                                  final circuit = circuits[index];
                                  final numLabel = (index + 1)
                                      .toString()
                                      .padLeft(2, '0');
                                  return _RouteCard(
                                    indexLabel: numLabel,
                                    title: circuit.name,
                                    count: circuit.places.length,
                                    coverUrl: circuit.coverUrl,
                                    onTap: () => filterController
                                        .setCircuitStage(circuit.name),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                }

                // En-tête de la galerie principale
                slivers.add(
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: filter.circuitStage != null
                          ? filter.circuitStage!
                          : filter.department != null
                              ? filter.department!.name
                              : filter.onlyUnesco
                                  ? 'Sites classés UNESCO'
                                  : filter.category != null
                                      ? filter.category!.label
                                      : 'À travers les 12 départements',
                      trailingCount: '${filteredPlaces.length}',
                    ),
                  ),
                );

                if (filteredPlaces.isEmpty) {
                  slivers.add(
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 36, 32, 130),
                        child: Column(
                          children: <Widget>[
                            Text(
                              'Aucun lieu dans cette sélection',
                              style: Theme.of(context).textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Essaie un autre filtre ou ouvre la loupe Spotlight en bas à droite.',
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: filterController.resetAll,
                              child: const Text('Réinitialiser'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } else {
                  slivers.add(
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 20,
                              childAspectRatio: 0.67,
                            ),
                        itemCount: filteredPlaces.length,
                        itemBuilder: (context, index) {
                          return EditorialPlaceCard(
                            place: filteredPlaces[index],
                            heroTagPrefix: 'grid',
                            aspectRatio: 0.86,
                          );
                        },
                      ),
                    ),
                  );
                }

                return slivers;
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _QuietCircleIconButton extends StatelessWidget {
  const _QuietCircleIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: tooltip,
      child: PressableScale(
        pressedScale: 0.90,
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: palette.canvasSubtle,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 19, color: palette.ink),
        ),
      ),
    );
  }
}

class _UnderlineSegment extends StatelessWidget {
  const _UnderlineSegment({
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
      padding: const EdgeInsets.only(right: 22),
      child: PressableScale(
        pressedScale: 0.95,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? palette.ink
                      : palette.ink.withValues(alpha: 0.45),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 2,
              width: selected ? 20 : 0,
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveFilterPill extends StatelessWidget {
  const _ActiveFilterPill({
    required this.label,
    required this.onClear,
  });

  final String label;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PressableScale(
      onTap: onClear,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: palette.canvasSubtle,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.close_rounded, size: 14, color: palette.inkSecondary),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.trailingCount,
    this.onTrailingTap,
  });

  final String title;
  final String? trailingCount;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (onTrailingTap != null)
            PressableScale(
              onTap: onTrailingTap,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: palette.canvasSubtle,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: palette.ink,
                ),
              ),
            )
          else if (trailingCount != null)
            Text(
              trailingCount!,
              style: AppTheme.tabular(
                context,
                fontSize: 13.5,
                color: palette.inkTertiary,
              ),
            ),
        ],
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.indexLabel,
    required this.title,
    required this.count,
    required this.coverUrl,
    required this.onTap,
  });

  final String indexLabel;
  final String title;
  final int count;
  final String? coverUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.965,
      onTap: onTap,
      child: SizedBox(
        width: 224,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              AppNetworkImage(imageUrl: coverUrl),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0x3808090C),
                      Color(0xCC08090C),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 11,
                left: 13,
                child: Text(
                  indexLabel,
                  style: AppTheme.tabular(
                    context,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ),
              Positioned(
                left: 13,
                right: 13,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$count étapes',
                      style: AppTheme.tabular(
                        context,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
