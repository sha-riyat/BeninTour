import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/config/app_constants.dart';
import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/theme/theme_controller.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/benin_pattern_painter.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';
import 'package:benin_tour/features/passport/presentation/controllers/passport_controller.dart';
import 'package:benin_tour/features/passport/presentation/widgets/benin_quiz_dialog.dart';
import '../../domain/entities/benin_department.dart';
import '../../domain/entities/place_category.dart';
import '../controllers/places_controller.dart';
import '../widgets/editorial_place_card.dart';
import '../widgets/surprise_me_dialog.dart';

class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final placesAsync = ref.watch(placesProvider);
    final filter = ref.watch(exploreFilterProvider);
    final filterController = ref.read(exploreFilterProvider.notifier);
    final filteredPlaces = ref.watch(filteredPlacesProvider);
    final featuredPlaces = ref.watch(featuredPlacesProvider);
    final circuits = ref.watch(circuitsProvider);
    final passport = ref.watch(passportControllerProvider).asData?.value;
    final authUser = ref.watch(authControllerProvider).user;

    final greeting =
        AppConstants.beninGreetings[DateTime.now().day %
            AppConstants.beninGreetings.length];

    return Scaffold(
      body: RefreshIndicator(
        color: palette.terracotta,
        onRefresh: () => ref.read(placesProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: <Widget>[
            // En-tête éditorial chaleureux
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '${greeting.greeting.toUpperCase()} (${greeting.language.toUpperCase()})${authUser != null ? ' • ${authUser.firstName.toUpperCase()}' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.monoMeta(
                                context,
                                color: palette.terracotta,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                          // Pastille XP / Passeport cliquable
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              context.go(Routes.passport);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: palette.forest,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.workspace_premium_rounded,
                                    size: 14,
                                    color: palette.royalGold,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${passport?.totalXp ?? 0} XP',
                                    style: AppTheme.monoMeta(
                                      context,
                                      color: const Color(0xFFF5F0E6),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Changer de thème',
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              ref.read(themeModeProvider.notifier).toggleDark();
                            },
                            icon: Icon(
                              Theme.of(context).brightness == Brightness.dark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      RichText(
                        text: TextSpan(
                          style: AppTheme.editorialSerif(context, fontSize: 31),
                          children: <TextSpan>[
                            const TextSpan(text: 'Explorez les '),
                            TextSpan(
                              text: 'trésors',
                              style: AppTheme.editorialSerif(
                                context,
                                fontSize: 31,
                                fontStyle: FontStyle.italic,
                                color: palette.terracotta,
                              ),
                            ),
                            const TextSpan(text: '\ndu Bénin'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Recherche normalisée + bouton Département
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: filterController.setQuery,
                              decoration: InputDecoration(
                                hintText:
                                    'Ouidah, Ganvié, Pendjari, Tata Somba…',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: palette.inkMuted,
                                ),
                                suffixIcon: filter.query.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          filterController.setQuery('');
                                        },
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () => _showDepartmentPicker(
                              context,
                              filter.department,
                            ),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              height: 50,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: filter.department != null
                                    ? palette.terracotta
                                    : palette.surfaceVariant,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: filter.department != null
                                      ? palette.terracotta
                                      : palette.hairline,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.tune_rounded,
                                    size: 19,
                                    color: filter.department != null
                                        ? Colors.white
                                        : palette.ink,
                                  ),
                                  if (filter.department != null) ...<Widget>[
                                    const SizedBox(width: 6),
                                    Text(
                                      filter.department!.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                    ),
                                  ],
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

            // Filtres Vibes / Catégories + UNESCO
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: <Widget>[
                    _VibeChip(
                      label: 'Tout',
                      icon: Icons.apps_rounded,
                      selected: !filter.hasActiveFilters,
                      onTap: () {
                        _searchController.clear();
                        filterController.resetAll();
                      },
                    ),
                    _VibeChip(
                      label: 'UNESCO',
                      icon: Icons.public_rounded,
                      selected: filter.onlyUnesco,
                      accentColor: palette.royalGold,
                      onTap: filterController.toggleUnesco,
                    ),
                    ...PlaceCategory.values.map(
                      (cat) => _VibeChip(
                        label: cat.label,
                        icon: cat.icon,
                        selected: filter.category == cat,
                        accentColor: cat.color,
                        onTap: () => filterController.toggleCategory(cat),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Contenu principal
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
                      child: Text('Impossible de charger les sites : $err'),
                    ),
                  ),
                ),
              ],
              data: (allPlaces) {
                final slivers = <Widget>[];

                // Quand aucun filtre actif : expérience Magazine Éditorial + Fun
                if (!filter.hasActiveFilters) {
                  // 1. Carousel « À la une » (ratio portrait éditorial)
                  slivers.add(
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'SÉLECTION DE LA RÉDACTION',
                                  style: AppTheme.monoMeta(context),
                                ),
                                Text(
                                  '${allPlaces.length} LIEUX • 12 DÉPARTEMENTS',
                                  style: AppTheme.monoMeta(
                                    context,
                                    color: palette.terracotta,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 310,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              itemCount: featuredPlaces.take(10).length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (context, index) {
                                final place = featuredPlaces[index];
                                return SizedBox(
                                  width: 245,
                                  child: EditorialPlaceCard(
                                    place: place,
                                    isLargeHero: true,
                                    heroTagPrefix: 'featured',
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  // 2. Module Fun & Rétention : Roulette « Surprends-moi » + Quiz Culturel
                  slivers.add(
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 6),
                        child: _PlayfulDiscoveryBanner(
                          onSurpriseMe: () =>
                              showSurpriseMeDialog(context, allPlaces),
                          onPlayQuiz: () =>
                              showBeninQuizDialog(context, allPlaces),
                        ),
                      ),
                    ),
                  );

                  // 3. Circuits du Bénin numérotés (style LOCALLENS)
                  slivers.add(
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                            child: Text(
                              'CIRCUITS & ROUTES DU BÉNIN',
                              style: AppTheme.monoMeta(context),
                            ),
                          ),
                          SizedBox(
                            height: 112,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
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
                                return _CircuitTile(
                                  indexLabel: numLabel,
                                  title: circuit.name,
                                  count: circuit.places.length,
                                  coverUrl: circuit.coverUrl,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    filterController.setCircuitStage(
                                      circuit.name,
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // En-tête de la grille + chip actif si circuit sélectionné
                slivers.add(
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const BeninEditorialDivider(),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  filter.circuitStage != null
                                      ? 'Circuit : ${filter.circuitStage}'
                                      : filter.department != null
                                          ? 'Département : ${filter.department!.name}'
                                          : 'Tous les sites à découvrir',
                                  style: AppTheme.editorialSerif(
                                    context,
                                    fontSize: 22,
                                  ),
                                ),
                              ),
                              Text(
                                '${filteredPlaces.length} RÉSULTATS',
                                style: AppTheme.monoMeta(
                                  context,
                                  color: palette.terracotta,
                                ),
                              ),
                            ],
                          ),
                          if (filter.hasActiveFilters) ...<Widget>[
                            const SizedBox(height: 8),
                            ActionChip(
                              avatar: const Icon(
                                Icons.refresh_rounded,
                                size: 16,
                              ),
                              label: const Text('Réinitialiser les filtres'),
                              onPressed: () {
                                _searchController.clear();
                                filterController.resetAll();
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );

                // Grille 2 colonnes ou État vide
                if (filteredPlaces.isEmpty) {
                  slivers.add(
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 36, 32, 120),
                        child: Column(
                          children: <Widget>[
                            Icon(
                              Icons.explore_off_rounded,
                              size: 48,
                              color: palette.inkMuted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Aucun lieu trouvé pour ce filtre',
                              style: Theme.of(context).textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Essaie un autre département, une autre ambiance ou lance la roulette Surprends-moi !',
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } else {
                  slivers.add(
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 118),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              childAspectRatio: 0.74,
                            ),
                        itemCount: filteredPlaces.length,
                        itemBuilder: (context, index) {
                          return EditorialPlaceCard(
                            place: filteredPlaces[index],
                            heroTagPrefix: 'grid',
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

  Future<void> _showDepartmentPicker(
    BuildContext context,
    BeninDepartment? selected,
  ) async {
    final palette = context.palette;
    final filterController = ref.read(exploreFilterProvider.notifier);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.hairline,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Les 12 départements',
                      style: AppTheme.editorialSerif(context, fontSize: 22),
                    ),
                    if (selected != null)
                      TextButton(
                        onPressed: () {
                          filterController.setDepartment(null);
                          Navigator.of(context).pop();
                        },
                        child: const Text('Tout afficher'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: BeninDepartment.values.map((dept) {
                    final active = dept == selected;
                    return InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        filterController.setDepartment(dept);
                        Navigator.of(context).pop();
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: active ? dept.color : palette.surfaceVariant,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active ? dept.color : palette.hairline,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              dept.icon,
                              size: 16,
                              color: active ? Colors.white : dept.color,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              dept.name,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    fontSize: 13,
                                    color: active ? Colors.white : palette.ink,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VibeChip extends StatelessWidget {
  const _VibeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.accentColor,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final activeColor = accentColor ?? palette.terracotta;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? activeColor : palette.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? activeColor : palette.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : activeColor,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 13,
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

class _PlayfulDiscoveryBanner extends StatelessWidget {
  const _PlayfulDiscoveryBanner({
    required this.onSurpriseMe,
    required this.onPlayQuiz,
  });

  final VoidCallback onSurpriseMe;
  final VoidCallback onPlayQuiz;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.forest,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: BeninGeometricPatternPainter(
                color: const Color(0xFFE5B34A).withValues(alpha: 0.11),
                cellSize: 30,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'JEU & DÉCOUVERTE',
                  style: AppTheme.monoMeta(
                    context,
                    color: const Color(0xFFE5B34A),
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Envie d’imprévu ou d’un défi ?',
                  style: AppTheme.editorialSerif(
                    context,
                    fontSize: 21,
                    color: const Color(0xFFF5F0E6),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFE5B34A),
                          foregroundColor: const Color(0xFF161412),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: onSurpriseMe,
                        icon: const Icon(Icons.casino_rounded, size: 18),
                        label: const Text('Surprends-moi'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFF5F0E6),
                          side: BorderSide(
                            color: const Color(0xFFF5F0E6)
                                .withValues(alpha: 0.35),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: onPlayQuiz,
                        icon: const Icon(Icons.quiz_rounded, size: 18),
                        label: const Text('Quiz +15 XP'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircuitTile extends StatelessWidget {
  const _CircuitTile({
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
    final palette = context.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 245,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.hairline),
        ),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 78,
                height: double.infinity,
                child: AppNetworkImage(imageUrl: coverUrl),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    'ROUTE $indexLabel',
                    style: AppTheme.monoMeta(
                      context,
                      color: palette.terracotta,
                      fontSize: 9.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$count étapes',
                    style: Theme.of(context).textTheme.bodySmall,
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
