import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/utils/string_normalizer.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
import '../../domain/entities/benin_department.dart';
import '../../domain/entities/place.dart';
import '../controllers/places_controller.dart';
import 'surprise_me_dialog.dart';

/// Feuille Spotlight déclenchée par le bouton rond détaché à droite (style Zeitgeist) :
/// recherche instantanée insensible aux accents, accès aux 12 départements et tirage en éventail.
Future<void> showSpotlightSearchSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.palette.scrim,
    builder: (_) => const _SpotlightSearchSheet(),
  );
}

class _SpotlightSearchSheet extends ConsumerStatefulWidget {
  const _SpotlightSearchSheet();

  @override
  ConsumerState<_SpotlightSearchSheet> createState() =>
      _SpotlightSearchSheetState();
}

class _SpotlightSearchSheetState extends ConsumerState<_SpotlightSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    final existing = ref.read(exploreFilterProvider).query;
    if (existing.isNotEmpty) {
      _controller.text = existing;
      _query = existing;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final allPlaces =
        ref.watch(placesProvider).asData?.value ?? const <Place>[];
    final currentFilter = ref.watch(exploreFilterProvider);
    final normalized = StringNormalizer.normalize(_query);

    final results = normalized.isEmpty
        ? allPlaces.where((p) => p.isFeatured || p.unesco).take(12).toList()
        : allPlaces
            .where((p) => p.searchableText.contains(normalized))
            .toList(growable: false);

    return FractionallySizedBox(
      heightFactor: 0.90,
      child: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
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
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: (v) => setState(() => _query = v),
                      onSubmitted: (v) {
                        ref
                            .read(exploreFilterProvider.notifier)
                            .setQuery(v.trim());
                        Navigator.of(context).pop();
                        context.go(Routes.explore);
                      },
                      decoration: InputDecoration(
                        hintText: 'Lieu, ville, département, circuit…',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: palette.inkSecondary,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.cancel_rounded,
                                  size: 18,
                                  color: palette.inkTertiary,
                                ),
                                onPressed: () {
                                  _controller.clear();
                                  setState(() => _query = '');
                                  ref
                                      .read(exploreFilterProvider.notifier)
                                      .setQuery('');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  PressableScale(
                    onTap: () => Navigator.of(context).pop(),
                    child: Text(
                      'Fermer',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: palette.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
                children: <Widget>[
                  if (normalized.isEmpty) ...<Widget>[
                    // Action tactile : Tirage en éventail « Surprends-moi »
                    PressableScale(
                      haptic: PressHaptic.light,
                      onTap: () {
                        Navigator.of(context).pop();
                        showSurpriseMeDialog(context, allPlaces);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: palette.canvasSubtle,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: palette.accentSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.style_rounded,
                                size: 20,
                                color: palette.accent,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Surprends-moi',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    'Tirer une carte au hasard parmi les ${allPlaces.length} lieux',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: palette.inkTertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Sélection sobre d'un département
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Par département',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        if (currentFilter.department != null)
                          PressableScale(
                            onTap: () {
                              ref
                                  .read(exploreFilterProvider.notifier)
                                  .setDepartment(null);
                              Navigator.of(context).pop();
                              context.go(Routes.explore);
                            },
                            child: Text(
                              'Réinitialiser',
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: BeninDepartment.values.map((dept) {
                        final count = allPlaces
                            .where((p) => p.department == dept)
                            .length;
                        final active = currentFilter.department == dept;
                        return PressableScale(
                          onTap: () {
                            ref
                                .read(exploreFilterProvider.notifier)
                                .setDepartment(dept);
                            Navigator.of(context).pop();
                            context.go(Routes.explore);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? palette.accent
                                  : palette.canvasSubtle,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  dept.name,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: active
                                            ? Colors.white
                                            : palette.ink,
                                      ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '$count',
                                  style: AppTheme.tabular(
                                    context,
                                    fontSize: 11.5,
                                    color: active
                                        ? Colors.white.withValues(alpha: 0.82)
                                        : palette.inkTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        normalized.isEmpty ? 'Suggestions' : 'Résultats',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (normalized.isNotEmpty)
                        Text(
                          '${results.length}',
                          style: AppTheme.tabular(context, fontSize: 12.5),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  if (results.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 36),
                      child: Column(
                        children: <Widget>[
                          Text(
                            'Aucun lieu ne correspond à « $_query »',
                            style: Theme.of(context).textTheme.titleSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Essaie une ville (Ouidah, Ganvié, Natitingou) ou un département.',
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    ...List<Widget>.generate(results.length, (index) {
                      final place = results[index];
                      return Column(
                        children: <Widget>[
                          PressableScale(
                            pressedScale: 0.985,
                            onTap: () {
                              Navigator.of(context).pop();
                              context.push(
                                Routes.placeDetailPath(place.id),
                                extra: place,
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: <Widget>[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 52,
                                      height: 52,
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
                                        Text(
                                          place.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: <Widget>[
                                            Flexible(
                                              child: Text(
                                                '${place.city} · ${place.department.name}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.bodySmall,
                                              ),
                                            ),
                                            if (place.unesco) ...<Widget>[
                                              Text(
                                                ' · ',
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.bodySmall,
                                              ),
                                              Text(
                                                'UNESCO',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: palette.accent,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: palette.inkTertiary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (index < results.length - 1)
                            Divider(color: palette.hairline, height: 1),
                        ],
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
