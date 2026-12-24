import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:benin_tour/features/places/domain/entities/benin_department.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import 'package:benin_tour/features/places/domain/entities/place_category.dart';

/// Rangs d'explorateur du Passeport du Bénin (rétention & fierté culturelle).
enum ExplorerRank {
  curieux(
    level: 1,
    title: 'Curieux',
    subtitle: 'Tes premiers pas sur la terre du Bénin',
    minXp: 0,
  ),
  voyageur(
    level: 2,
    title: 'Voyageur',
    subtitle: 'Tu arpentes les pistes du Sud au Nord',
    minXp: 75,
  ),
  eclaireur(
    level: 3,
    title: 'Éclaireur',
    subtitle: 'Les secrets des 12 départements se révèlent',
    minXp: 200,
  ),
  griot(
    level: 4,
    title: 'Griot Conteur',
    subtitle: 'Gardien des récits royaux et des traditions',
    minXp: 420,
  ),
  ambassadeur(
    level: 5,
    title: 'Ambassadeur du Bénin',
    subtitle: 'Maître explorateur du patrimoine béninois',
    minXp: 750,
  );

  const ExplorerRank({
    required this.level,
    required this.title,
    required this.subtitle,
    required this.minXp,
  });

  final int level;
  final String title;
  final String subtitle;
  final int minXp;

  static ExplorerRank forXp(int xp) {
    ExplorerRank result = ExplorerRank.curieux;
    for (final rank in ExplorerRank.values) {
      if (xp >= rank.minXp) result = rank;
    }
    return result;
  }

  ExplorerRank? get nextRank {
    final idx = ExplorerRank.values.indexOf(this);
    if (idx + 1 >= ExplorerRank.values.length) return null;
    return ExplorerRank.values[idx + 1];
  }
}

@immutable
class CulturalQuest {
  const CulturalQuest({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.targetCount,
    required this.completedCount,
    required this.xpReward,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int targetCount;
  final int completedCount;
  final int xpReward;

  double get progress =>
      targetCount == 0 ? 0 : (completedCount / targetCount).clamp(0.0, 1.0);
  bool get isCompleted => completedCount >= targetCount;
}

@immutable
class QuizQuestion {
  const QuizQuestion({
    required this.place,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.funFact,
  });

  final Place place;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String funFact;
}

/// Génère dynamiquement des questions ludiques à partir des 101 vrais sites du Bénin.
class BeninQuizGenerator {
  const BeninQuizGenerator._();

  static QuizQuestion? generate(List<Place> places, {int? seed}) {
    final eligible = places.where((p) => p.heroImageUrl != null).toList();
    if (eligible.length < 4) return null;

    final rng = math.Random(seed ?? DateTime.now().microsecondsSinceEpoch);
    final target = eligible[rng.nextInt(eligible.length)];
    final askDepartment = rng.nextBool();

    if (askDepartment) {
      final wrongDepts = BeninDepartment.values
          .where((d) => d != target.department)
          .toList()
        ..shuffle(rng);
      final options = <String>[
        target.department.name,
        ...wrongDepts.take(3).map((d) => d.name),
      ]..shuffle(rng);
      return QuizQuestion(
        place: target,
        prompt: 'Dans quel département du Bénin se trouve « ${target.name} » ?',
        options: options,
        correctIndex: options.indexOf(target.department.name),
        funFact:
            '${target.name} se situe à ${target.city} (${target.department.name}). ${target.shortDescription}',
      );
    }

    final wrongPlaces = eligible
        .where((p) => p.id != target.id && p.city != target.city)
        .toList()
      ..shuffle(rng);
    final options = <String>[
      target.city,
      ...wrongPlaces.take(3).map((p) => p.city),
    ]..shuffle(rng);
    return QuizQuestion(
      place: target,
      prompt: 'À quelle ville associe-t-on ce trésor béninois ?',
      options: options,
      correctIndex: options.indexOf(target.city),
      funFact:
          'Bravo ! C’est ${target.name}, situé à ${target.city} (${target.department.name}). ${target.shortDescription}',
    );
  }
}

/// Calcule les 5 quêtes culturelles phares à partir de la liste des lieux visités.
List<CulturalQuest> buildCulturalQuests({
  required List<Place> allPlaces,
  required Set<String> visitedIds,
}) {
  final visitedPlaces =
      allPlaces.where((p) => visitedIds.contains(p.id)).toList();

  final unescoVisited = visitedPlaces.where((p) => p.unesco).length;
  final vodunVisited =
      visitedPlaces.where((p) => p.category == PlaceCategory.spiritual).length;
  final museumsVisited =
      visitedPlaces.where((p) => p.category == PlaceCategory.museum).length;
  final northVisited = visitedPlaces
      .where((p) => p.department.zone == BeninZone.north)
      .length;
  final coastVisited = visitedPlaces
      .where(
        (p) =>
            p.category == PlaceCategory.beach ||
            p.department == BeninDepartment.mono ||
            p.id == 'ganvie_village_lacustre',
      )
      .length;

  return <CulturalQuest>[
    CulturalQuest(
      id: 'unesco_guardian',
      title: 'Gardien des Trésors UNESCO',
      subtitle: 'Visite 3 sites classés (Abomey, Pendjari, Parc W, Koutammakou)',
      icon: Icons.public_rounded,
      color: const Color(0xFFC98F1E),
      targetCount: 3,
      completedCount: unescoVisited,
      xpReward: 100,
    ),
    CulturalQuest(
      id: 'vodun_mysteries',
      title: 'Sur les Pistes du Vodun',
      subtitle: 'Explore 3 hauts lieux spirituels (Ouidah, Dankoli, Kétou…)',
      icon: Icons.temple_hindu_rounded,
      color: const Color(0xFF2B3A67),
      targetCount: 3,
      completedCount: vodunVisited,
      xpReward: 75,
    ),
    CulturalQuest(
      id: 'royal_museums',
      title: 'Mémoire des Royaumes',
      subtitle: 'Découvre 4 musées du Bénin (Honmè, Abomey, Zinsou, MIV…)',
      icon: Icons.museum_rounded,
      color: const Color(0xFF7B435B),
      targetCount: 4,
      completedCount: museumsVisited,
      xpReward: 90,
    ),
    CulturalQuest(
      id: 'north_expedition',
      title: 'Expédition Grand Nord',
      subtitle: 'Tamponne 3 sites dans l’Atacora, le Borgou, la Donga ou l’Alibori',
      icon: Icons.pets_rounded,
      color: const Color(0xFF173B2E),
      targetCount: 3,
      completedCount: northVisited,
      xpReward: 120,
    ),
    CulturalQuest(
      id: 'lagoon_escape',
      title: 'Échappée Plages & Lagunes',
      subtitle: 'Découvre 3 sites du littoral (Ganvié, Grand-Popo, Bouche du Roy…)',
      icon: Icons.sailing_rounded,
      color: const Color(0xFF1D5C63),
      targetCount: 3,
      completedCount: coastVisited,
      xpReward: 75,
    ),
  ];
}
