import 'package:benin_tour/features/passport/domain/entities/passport_models.dart';
import 'package:benin_tour/features/places/domain/entities/benin_department.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import 'package:benin_tour/features/places/domain/entities/place_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Passport gamification', () {
    test('ExplorerRank progresses smoothly with XP', () {
      expect(ExplorerRank.forXp(0), ExplorerRank.curieux);
      expect(ExplorerRank.forXp(75), ExplorerRank.voyageur);
      expect(ExplorerRank.forXp(220), ExplorerRank.eclaireur);
      expect(ExplorerRank.forXp(450), ExplorerRank.griot);
      expect(ExplorerRank.forXp(800), ExplorerRank.ambassadeur);
    });

    test('BeninQuizGenerator builds a valid 4-option question', () {
      final sample = List<Place>.generate(
        5,
        (i) => Place(
          id: 'p_$i',
          name: 'Site $i',
          city: 'Ville $i',
          department: BeninDepartment.values[i],
          category: PlaceCategory.monument,
          circuitStage: 'Circuit $i',
          shortDescription: 'Courte description $i.',
          description: 'Description complète $i.',
          activities: 'Visite',
          accessibility: 'Libre',
          latitude: 6.3 + i * 0.1,
          longitude: 2.1 + i * 0.1,
          imageUrls: <String>['https://example.com/$i.jpg'],
        ),
      );

      final q = BeninQuizGenerator.generate(sample, seed: 42);
      expect(q, isNotNull);
      expect(q!.options.length, 4);
      expect(q.correctIndex, inInclusiveRange(0, 3));
    });
  });
}
