import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/features/passport/presentation/controllers/passport_controller.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import 'package:benin_tour/features/places/presentation/controllers/places_controller.dart';
import 'package:benin_tour/features/places/presentation/widgets/editorial_place_card.dart';
import '../controllers/favorites_controller.dart';

class FavoritesPage extends ConsumerStatefulWidget {
  const FavoritesPage({super.key});

  @override
  ConsumerState<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends ConsumerState<FavoritesPage> {
  int _segment = 0; // 0 = Sauvegardés, 1 = Visités

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final allPlaces =
        ref.watch(placesProvider).asData?.value ?? const <Place>[];
    final favIds =
        ref.watch(favoritesControllerProvider).asData?.value ?? const <String>{};
    final visitedIds =
        ref.watch(passportControllerProvider).asData?.value.visitedIds ??
        const <String>{};

    final savedPlaces = allPlaces
        .where((p) => favIds.contains(p.id))
        .toList(growable: false);
    final visitedPlaces = allPlaces
        .where((p) => visitedIds.contains(p.id))
        .toList(growable: false);

    final shown = _segment == 0 ? savedPlaces : visitedPlaces;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'MON CARNET DE VOYAGE',
                      style: AppTheme.monoMeta(
                        context,
                        color: palette.terracotta,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Favoris & Étapes',
                      style: AppTheme.editorialSerif(context, fontSize: 30),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _SegmentButton(
                            label: 'À voir (${savedPlaces.length})',
                            selected: _segment == 0,
                            onTap: () => setState(() => _segment = 0),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SegmentButton(
                            label: 'Visités (${visitedPlaces.length})',
                            selected: _segment == 1,
                            onTap: () => setState(() => _segment = 1),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (shown.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 120),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        _segment == 0
                            ? Icons.bookmark_border_rounded
                            : Icons.approval_rounded,
                        size: 52,
                        color: palette.inkMuted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _segment == 0
                            ? 'Aucun lieu sauvegardé'
                            : 'Aucun tampon encore validé',
                        style: AppTheme.editorialSerif(context, fontSize: 22),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _segment == 0
                            ? 'Enregistre tes coups de cœur sur Explorer ou sur la Carte pour préparer ton voyage au Bénin.'
                            : 'Ouvre un site déjà visité et appuie sur « J’y suis allé » pour tamponner ton Passeport !',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => context.go(Routes.explore),
                        child: const Text('Explorer le Bénin'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.74,
                  ),
                  itemCount: shown.length,
                  itemBuilder: (context, index) => EditorialPlaceCard(
                    place: shown[index],
                    heroTagPrefix: _segment == 0 ? 'fav' : 'vis',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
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
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? palette.ink : palette.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? palette.ink : palette.hairline),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 13,
            color: selected ? palette.canvas : palette.ink,
          ),
        ),
      ),
    );
  }
}
