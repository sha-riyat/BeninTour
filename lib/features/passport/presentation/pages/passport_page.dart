import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/theme/theme_controller.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/benin_pattern_painter.dart';
import 'package:benin_tour/features/auth/domain/entities/auth_session.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';
import 'package:benin_tour/features/places/domain/entities/benin_department.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import 'package:benin_tour/features/places/presentation/controllers/places_controller.dart';
import '../../domain/entities/passport_models.dart';
import '../controllers/passport_controller.dart';
import '../widgets/benin_quiz_dialog.dart';
import '../widgets/department_stamp_card.dart';

/// Hub Passeport du Bénin : Gamification (12 timbres de départements, 5 quêtes,
/// cadran de rang, quiz culturel) + compte Google + préférences.
class PassportPage extends ConsumerWidget {
  const PassportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final session = ref.watch(authControllerProvider);
    final authController = ref.read(authControllerProvider.notifier);
    final allPlaces =
        ref.watch(placesProvider).asData?.value ?? const <Place>[];
    final passport =
        ref.watch(passportControllerProvider).asData?.value ??
        const PassportState();
    final themeMode = ref.watch(themeModeProvider);

    final rank = passport.rank;
    final nextRank = rank.nextRank;
    final unlockedDepts = passport.unlockedDepartments(allPlaces);
    final quests = buildCulturalQuests(
      allPlaces: allPlaces,
      visitedIds: passport.visitedIds,
    );

    final double rankProgress = nextRank == null
        ? 1.0
        : ((passport.totalXp - rank.minXp) / (nextRank.minXp - rank.minXp))
            .clamp(0.0, 1.0);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'PASSEPORT DU VOYAGEUR',
                      style: AppTheme.monoMeta(
                        context,
                        color: palette.terracotta,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Mon Bénin',
                      style: AppTheme.editorialSerif(context, fontSize: 30),
                    ),
                    const SizedBox(height: 16),

                    // Carte Passeport sculpturale (Vert Forêt + Or Royal + Motif Abomey)
                    _BeninPassportHeroCard(
                      session: session,
                      rank: rank,
                      nextRank: nextRank,
                      totalXp: passport.totalXp,
                      rankProgress: rankProgress,
                      visitedCount: passport.visitedIds.length,
                      totalPlacesCount: allPlaces.length,
                      unlockedDeptsCount: unlockedDepts.length,
                      streakDays: passport.streakDays,
                      onSignInGoogle: authController.signInWithGoogle,
                    ),
                    const SizedBox(height: 18),

                    // Cadran de progression des 5 rangs (inspiration Level 5 Ranger)
                    _RankDialBar(currentRank: rank),
                    const SizedBox(height: 22),

                    // Bouton Quiz Culturel rapide
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.terracotta,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        onPressed: () =>
                            showBeninQuizDialog(context, allPlaces),
                        icon: const Icon(Icons.quiz_rounded, size: 20),
                        label: Text(
                          'Quiz Culturel (${passport.quizCorrectCount} réussis) • +15 XP',
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Grille des 12 Timbres postaux dentelés
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'LES 12 TAMPONS DU BÉNIN',
                          style: AppTheme.monoMeta(context),
                        ),
                        Text(
                          '${unlockedDepts.length} / 12',
                          style: AppTheme.monoMeta(
                            context,
                            color: palette.royalGold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.82,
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
                    const SizedBox(height: 26),

                    // Quêtes Culturelles
                    Text(
                      'QUÊTES & DÉFIS CULTURELS',
                      style: AppTheme.monoMeta(context),
                    ),
                    const SizedBox(height: 12),
                    ...quests.map((q) => _QuestTile(quest: q)),

                    const SizedBox(height: 20),
                    const BeninEditorialDivider(),
                    const SizedBox(height: 18),

                    // Préférences & Mentions légales (100 % câblées)
                    Text('PRÉFÉRENCES & INFOS', style: AppTheme.monoMeta(context)),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: palette.hairline),
                      ),
                      child: Column(
                        children: <Widget>[
                          ListTile(
                            leading: const Icon(Icons.palette_outlined),
                            title: const Text('Apparence'),
                            subtitle: Text(switch (themeMode) {
                              ThemeMode.dark => 'Nuit d’obsidienne (Sombre)',
                              ThemeMode.system => 'Automatique (Système)',
                              ThemeMode.light => 'Papier lin (Clair)',
                            }),
                            trailing: SegmentedButton<ThemeMode>(
                              showSelectedIcon: false,
                              segments: const <ButtonSegment<ThemeMode>>[
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.light,
                                  icon: Icon(Icons.light_mode_outlined, size: 16),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.dark,
                                  icon: Icon(Icons.dark_mode_outlined, size: 16),
                                ),
                              ],
                              selected: <ThemeMode>{
                                themeMode == ThemeMode.dark
                                    ? ThemeMode.dark
                                    : ThemeMode.light,
                              },
                              onSelectionChanged: (sel) {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(themeModeProvider.notifier)
                                    .setThemeMode(sel.first);
                              },
                            ),
                          ),
                          Divider(color: palette.hairline),
                          ListTile(
                            leading: const Icon(Icons.info_outline_rounded),
                            title: const Text('À propos & Crédits'),
                            subtitle: const Text(
                              'Benin Tour v2 • Contributeurs & contact',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.push(Routes.about),
                          ),
                          Divider(color: palette.hairline),
                          ListTile(
                            leading: const Icon(Icons.shield_outlined),
                            title: const Text(
                              'Confidentialité & Conditions',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.push(Routes.legal),
                          ),
                          if (session is AuthAuthenticated) ...<Widget>[
                            Divider(color: palette.hairline),
                            ListTile(
                              leading: const Icon(
                                Icons.logout_rounded,
                                color: Color(0xFFC63D2F),
                              ),
                              title: const Text(
                                'Se déconnecter',
                                style: TextStyle(color: Color(0xFFC63D2F)),
                              ),
                              onTap: () async {
                                await authController.signOut();
                                if (!context.mounted) return;
                                context.go(Routes.welcome);
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BeninPassportHeroCard extends StatelessWidget {
  const _BeninPassportHeroCard({
    required this.session,
    required this.rank,
    required this.nextRank,
    required this.totalXp,
    required this.rankProgress,
    required this.visitedCount,
    required this.totalPlacesCount,
    required this.unlockedDeptsCount,
    required this.streakDays,
    required this.onSignInGoogle,
  });

  final AuthSession session;
  final ExplorerRank rank;
  final ExplorerRank? nextRank;
  final int totalXp;
  final double rankProgress;
  final int visitedCount;
  final int totalPlacesCount;
  final int unlockedDeptsCount;
  final int streakDays;
  final VoidCallback onSignInGoogle;

  @override
  Widget build(BuildContext context) {
    final user = session.user;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF173B2E),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0xFFE5B34A).withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: BeninGeometricPatternPainter(
                color: const Color(0xFFE5B34A).withValues(alpha: 0.12),
                cellSize: 32,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    ClipOval(
                      child: SizedBox(
                        width: 54,
                        height: 54,
                        child: user?.photoUrl != null
                            ? AppNetworkImage(imageUrl: user!.photoUrl)
                            : Container(
                                color: const Color(0xFFE5B34A),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: Color(0xFF161412),
                                  size: 28,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'RÉPUBLIQUE DU BÉNIN • PASSEPORT',
                            style: AppTheme.monoMeta(
                              context,
                              color: const Color(0xFFE5B34A),
                              fontSize: 9.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.displayName ?? 'Explorateur Invité',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.editorialSerif(
                              context,
                              fontSize: 21,
                              color: const Color(0xFFF5F0E6),
                            ),
                          ),
                          Text(
                            'Niveau ${rank.level} • ${rank.title}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: const Color(0xFFF5F0E6)
                                      .withValues(alpha: 0.8),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 3 statistiques séparées par filets 1 px
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _HeroStat(
                          value: '$visitedCount/$totalPlacesCount',
                          label: 'SITES',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 28,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      Expanded(
                        child: _HeroStat(
                          value: '$unlockedDeptsCount/12',
                          label: 'TAMPONS',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 28,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      Expanded(
                        child: _HeroStat(
                          value: '${streakDays}j 🔥',
                          label: 'SÉRIE',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Barre XP vers le rang suivant
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      '$totalXp XP',
                      style: AppTheme.monoMeta(
                        context,
                        color: const Color(0xFFE5B34A),
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      nextRank != null
                          ? 'Prochain rang : ${nextRank!.title} (${nextRank!.minXp} XP)'
                          : 'Rang maximal atteint ★',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFF5F0E6).withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: rankProgress,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFE5B34A),
                    ),
                  ),
                ),

                // Si Invité : incitation douce à connecter Google pour synchroniser
                if (session is AuthGuest) ...<Widget>[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF5F0E6),
                        foregroundColor: const Color(0xFF161412),
                      ),
                      onPressed: session.isLoading ? null : onSignInGoogle,
                      icon: const Icon(Icons.cloud_done_outlined, size: 18),
                      label: Text(
                        session.isLoading
                            ? 'Connexion Google…'
                            : 'Connecter Google pour sauvegarder',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: AppTheme.editorialSerif(
            context,
            fontSize: 20,
            color: const Color(0xFFF5F0E6),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTheme.monoMeta(
            context,
            color: const Color(0xFFE5B34A),
            fontSize: 9.5,
          ),
        ),
      ],
    );
  }
}

class _RankDialBar extends StatelessWidget {
  const _RankDialBar({required this.currentRank});

  final ExplorerRank currentRank;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: ExplorerRank.values.map((r) {
        final reached = r.level <= currentRank.level;
        final isCurrent = r == currentRank;
        return Expanded(
          child: Column(
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                width: isCurrent ? 34 : 26,
                height: isCurrent ? 34 : 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? palette.terracotta
                      : reached
                          ? palette.royalGold
                          : palette.surfaceVariant,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: reached ? Colors.transparent : palette.hairline,
                  ),
                ),
                child: Text(
                  '${r.level}',
                  style: AppTheme.monoMeta(
                    context,
                    fontSize: isCurrent ? 12 : 10.5,
                    color: reached ? Colors.white : palette.inkMuted,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                r.title.split(' ').first,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10.5,
                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                  color: isCurrent ? palette.ink : palette.inkMuted,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _QuestTile extends StatelessWidget {
  const _QuestTile({required this.quest});

  final CulturalQuest quest;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: quest.isCompleted ? const Color(0xFF1F7A53) : palette.hairline,
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: quest.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(quest.icon, color: quest.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        quest.title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      quest.isCompleted
                          ? 'TERMINÉE ✓'
                          : '${quest.completedCount}/${quest.targetCount}',
                      style: AppTheme.monoMeta(
                        context,
                        color: quest.isCompleted
                            ? const Color(0xFF1F7A53)
                            : palette.terracotta,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  quest.subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: quest.progress,
                    minHeight: 5,
                    backgroundColor: palette.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(quest.color),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
