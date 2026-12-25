import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/theme/theme_controller.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
import 'package:benin_tour/features/auth/domain/entities/auth_session.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';
import 'package:benin_tour/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:benin_tour/features/places/domain/entities/benin_department.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import 'package:benin_tour/features/places/presentation/controllers/places_controller.dart';
import 'package:benin_tour/features/places/presentation/widgets/editorial_place_card.dart';
import '../controllers/passport_controller.dart';
import '../widgets/benin_quiz_dialog.dart';
import '../widgets/department_stamp_card.dart';

/// Espace unifié « Carnet » (3ᵉ onglet) :
/// - Enregistrés : galerie de coups de cœur en photos nues
/// - 12 Tampons : album sobre des 12 départements à l'encre Vermillon
/// - Notes : fil personnel façon Zeitgeist / Memox avec lieux cliquables en Vermillon
class PassportPage extends ConsumerStatefulWidget {
  const PassportPage({super.key});

  @override
  ConsumerState<PassportPage> createState() => _PassportPageState();
}

class _PassportPageState extends ConsumerState<PassportPage> {
  int _segment = 0; // 0 = Enregistrés, 1 = 12 Tampons, 2 = Notes

  Future<void> _openPreferencesSheet(BuildContext context) async {
    final palette = context.palette;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      barrierColor: palette.scrim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _CarnetSettingsSheet(),
    );
  }

  Future<void> _editPlaceNote(
    BuildContext context,
    Place place,
    String existing,
  ) async {
    final palette = context.palette;
    final textController = TextEditingController(text: existing);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      barrierColor: palette.scrim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        final kb = MediaQuery.viewInsetsOf(sheetCtx).bottom;
        final safe = MediaQuery.paddingOf(sheetCtx).bottom;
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
                place.name,
                style: Theme.of(sheetCtx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                autofocus: true,
                maxLines: 4,
                minLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Écrire une note personnelle…',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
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
                      if (sheetCtx.mounted) {
                        Navigator.of(sheetCtx).pop();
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
    final session = ref.watch(authControllerProvider);
    final authController = ref.read(authControllerProvider.notifier);
    final allPlaces =
        ref.watch(placesProvider).asData?.value ?? const <Place>[];
    final favIds =
        ref.watch(favoritesControllerProvider).asData?.value ?? const <String>{};
    final passport =
        ref.watch(passportControllerProvider).asData?.value ??
        const PassportState();

    final savedPlaces = allPlaces
        .where((p) => favIds.contains(p.id))
        .toList(growable: false);
    final visitedPlaces = allPlaces
        .where((p) => passport.visitedIds.contains(p.id))
        .toList(growable: false);
    final unlockedDepts = passport.unlockedDepartments(allPlaces);

    final notedEntries = <({Place place, String note})>[];
    for (final place in allPlaces) {
      final note = passport.notes[place.id]?.trim() ?? '';
      if (note.isNotEmpty) {
        notedEntries.add((place: place, note: note));
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            // En-tête sobre : Titre + Avatar / Réglages + Compteurs tabulaires purs
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Carnet',
                          style: AppTheme.headline(context, fontSize: 32),
                        ),
                        PressableScale(
                          pressedScale: 0.90,
                          onTap: () => _openPreferencesSheet(context),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: palette.canvasSubtle,
                              shape: BoxShape.circle,
                            ),
                            clipBehavior: Clip.antiAlias,
                            alignment: Alignment.center,
                            child: session.user?.photoUrl != null
                                ? AppNetworkImage(
                                    imageUrl: session.user!.photoUrl,
                                  )
                                : Icon(
                                    Icons.tune_rounded,
                                    size: 19,
                                    color: palette.ink,
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Compteurs tabulaires épurés séparés par filets (zéro boîte verte/or)
                    Divider(color: palette.hairline, height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: _TabularStat(
                              value: '${savedPlaces.length}',
                              label: 'Enregistrés',
                            ),
                          ),
                          Expanded(
                            child: _TabularStat(
                              value: '${unlockedDepts.length} / 12',
                              label: 'Départements',
                            ),
                          ),
                          Expanded(
                            child: _TabularStat(
                              value: '${visitedPlaces.length}',
                              label: 'Visités',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(color: palette.hairline, height: 1),

                    // Invitation discrète à synchroniser Google si mode invité
                    if (session is AuthGuest) ...<Widget>[
                      const SizedBox(height: 14),
                      PressableScale(
                        enabled: !session.isLoading,
                        onTap: authController.signInWithGoogle,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: palette.canvasSubtle,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.cloud_outlined,
                                size: 18,
                                color: palette.inkSecondary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  session.isLoading
                                      ? 'Connexion à Google…'
                                      : 'Sauvegarder mon carnet avec Google',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: palette.ink),
                                ),
                              ),
                              Text(
                                'Connecter',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: palette.accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    // Ligne culturelle sobre « L'Œil du Bénin »
                    if (allPlaces.length >= 4) ...<Widget>[
                      const SizedBox(height: 12),
                      PressableScale(
                        haptic: PressHaptic.light,
                        onTap: () => showBeninQuizDialog(context, allPlaces),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: palette.canvasSubtle,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: AppNetworkImage(
                                    imageUrl: allPlaces.first.heroImageUrl,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'L’Œil du Bénin',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      passport.quizCorrectCount > 0
                                          ? '${passport.quizCorrectCount} lieux reconnus en photo'
                                          : 'Reconnaître un site du Bénin à partir d’une photo',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                'Jouer →',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: palette.accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),

                    // Sélecteur glissant à 3 segments : Enregistrés · 12 Tampons · Notes
                    _SlidingSegmentedControl(
                      currentIndex: _segment,
                      labels: const <String>[
                        'Enregistrés',
                        '12 Tampons',
                        'Notes',
                      ],
                      onChanged: (idx) => setState(() => _segment = idx),
                    ),
                  ],
                ),
              ),
            ),

            // Segment 0 : Enregistrés (photos nues 2 colonnes)
            if (_segment == 0)
              if (savedPlaces.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _CalmEmptyState(
                    title: 'Aucun lieu enregistré',
                    subtitle:
                        'Touche le repère en haut d’une photo pour garder de côté les étapes qui t’inspirent.',
                    actionLabel: 'Parcourir les lieux',
                    onAction: () => context.go(Routes.explore),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 20,
                          childAspectRatio: 0.67,
                        ),
                    itemCount: savedPlaces.length,
                    itemBuilder: (context, index) => EditorialPlaceCard(
                      place: savedPlaces[index],
                      heroTagPrefix: 'saved',
                      aspectRatio: 0.86,
                    ),
                  ),
                ),

            // Segment 1 : Album des 12 Tampons d'encre + liste sobre des sites visités
            if (_segment == 1) ...<Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.86,
                  ),
                  itemCount: BeninDepartment.values.length,
                  itemBuilder: (context, index) {
                    final dept = BeninDepartment.values[index];
                    final deptPlaces = allPlaces
                        .where((p) => p.department == dept)
                        .toList();
                    final visitedInDept = deptPlaces
                        .where((p) => passport.visitedIds.contains(p.id))
                        .length;
                    return DepartmentStampCard(
                      department: dept,
                      visitedCount: visitedInDept,
                      totalCount: deptPlaces.length,
                      onTap: () {
                        ref
                            .read(exploreFilterProvider.notifier)
                            .setDepartment(dept);
                        context.go(Routes.explore);
                      },
                    );
                  },
                ),
              ),
              if (visitedPlaces.isNotEmpty) ...<Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    child: Text(
                      'Lieux tamponnés',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  sliver: SliverList.separated(
                    itemCount: visitedPlaces.length,
                    separatorBuilder: (_, _) =>
                        Divider(color: palette.hairline, height: 1),
                    itemBuilder: (context, index) {
                      final place = visitedPlaces[index];
                      return PressableScale(
                        pressedScale: 0.985,
                        onTap: () => context.push(
                          Routes.placeDetailPath(place.id),
                          extra: place,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      place.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${place.city} · ${place.department.name}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                place.department.stampCode,
                                style: AppTheme.tabular(
                                  context,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: palette.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ] else
                const SliverToBoxAdapter(child: SizedBox(height: 110)),
            ],

            // Segment 2 : Fil de notes personnelles style Zeitgeist / Memox
            if (_segment == 2)
              if (notedEntries.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _CalmEmptyState(
                    title: 'Aucune note écrite',
                    subtitle:
                        'Ouvre la fiche d’un site pour noter un souvenir, un guide ou une impression personnelle.',
                    actionLabel: 'Explorer les lieux',
                    onAction: () => context.go(Routes.explore),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                  sliver: SliverList.separated(
                    itemCount: notedEntries.length,
                    separatorBuilder: (_, _) =>
                        Divider(color: palette.hairline, height: 1),
                    itemBuilder: (context, index) {
                      final entry = notedEntries[index];
                      final place = entry.place;
                      return PressableScale(
                        pressedScale: 0.988,
                        onTap: () => _editPlaceNote(context, place, entry.note),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              // Colonne gauche : code département tabulaire (esprit Memox)
                              SizedBox(
                                width: 42,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    place.department.stampCode,
                                    style: AppTheme.tabular(
                                      context,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.inkTertiary,
                                    ),
                                  ),
                                ),
                              ),

                              // Colonne centrale : texte libre + @Lieu cliquable en Vermillon
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text.rich(
                                      TextSpan(
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              fontSize: 14.5,
                                              height: 1.5,
                                            ),
                                        children: <InlineSpan>[
                                          TextSpan(
                                            text: place.name,
                                            style: TextStyle(
                                              color: palette.accent,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () => context.push(
                                                Routes.placeDetailPath(
                                                  place.id,
                                                ),
                                                extra: place,
                                              ),
                                          ),
                                          TextSpan(text: ' — ${entry.note}'),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${place.city} · ${place.department.name}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Colonne droite : vignette carrée 54×54 (esprit Memox / Zeitgeist)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 54,
                                  height: 54,
                                  child: AppNetworkImage(
                                    imageUrl: place.heroImageUrl,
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
  }
}

class _TabularStat extends StatelessWidget {
  const _TabularStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: AppTheme.tabular(
            context,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SlidingSegmentedControl extends StatelessWidget {
  const _SlidingSegmentedControl({
    required this.currentIndex,
    required this.labels,
    required this.onChanged,
  });

  final int currentIndex;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final alignX = -1.0 + (2.0 * currentIndex / (labels.length - 1));

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.canvasSubtle,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Stack(
        children: <Widget>[
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment(alignX, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / labels.length,
              heightFactor: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: List<Widget>.generate(labels.length, (idx) {
              final selected = idx == currentIndex;
              return Expanded(
                child: PressableScale(
                  pressedScale: 0.96,
                  onTap: () => onChanged(idx),
                  child: Center(
                    child: Text(
                      labels[idx],
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? palette.ink : palette.inkSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _CalmEmptyState extends StatelessWidget {
  const _CalmEmptyState({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          PressableScale(
            onTap: onAction,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: palette.ink,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                actionLabel,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(color: palette.canvas),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarnetSettingsSheet extends ConsumerWidget {
  const _CarnetSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final session = ref.watch(authControllerProvider);
    final authController = ref.read(authControllerProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomPad + 20),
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
          const SizedBox(height: 18),
          Text(
            session.user?.displayName ?? 'Préférences',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (session.user?.email != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              session.user!.email!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 18),

          // Apparence Clair / Sombre
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Apparence', style: Theme.of(context).textTheme.titleSmall),
              Row(
                children: <Widget>[
                  _ThemeChip(
                    label: 'Clair',
                    selected: themeMode != ThemeMode.dark,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.light),
                  ),
                  const SizedBox(width: 6),
                  _ThemeChip(
                    label: 'Sombre',
                    selected: themeMode == ThemeMode.dark,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.dark),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: palette.hairline, height: 1),

          _SheetNavRow(
            label: 'À propos & crédits',
            onTap: () {
              Navigator.of(context).pop();
              context.push(Routes.about);
            },
          ),
          Divider(color: palette.hairline, height: 1),
          _SheetNavRow(
            label: 'Confidentialité & conditions',
            onTap: () {
              Navigator.of(context).pop();
              context.push(Routes.legal);
            },
          ),

          if (session is AuthAuthenticated) ...<Widget>[
            Divider(color: palette.hairline, height: 1),
            _SheetNavRow(
              label: 'Se déconnecter',
              isDestructive: true,
              onTap: () async {
                Navigator.of(context).pop();
                await authController.signOut();
                if (context.mounted) {
                  context.go(Routes.welcome);
                }
              },
            ),
          ] else ...<Widget>[
            Divider(color: palette.hairline, height: 1),
            _SheetNavRow(
              label: 'Continuer avec Google',
              isAccent: true,
              onTap: () {
                Navigator.of(context).pop();
                authController.signInWithGoogle();
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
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
    );
  }
}

class _SheetNavRow extends StatelessWidget {
  const _SheetNavRow({
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    this.isAccent = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = isDestructive
        ? const Color(0xFFD93829)
        : isAccent
            ? palette.accent
            : palette.ink;

    return PressableScale(
      pressedScale: 0.985,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: color),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: palette.inkTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
