import 'package:benin_tour/core/utils/string_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StringNormalizer', () {
    test('normalizes French diacritics and Unicode hyphens', () {
      expect(StringNormalizer.normalize('Grand\u2011Popo'), 'grand popo');
      expect(StringNormalizer.normalize('Kétou – Dassa'), 'ketou dassa');
      expect(StringNormalizer.normalize('Possotomè'), 'possotome');
      expect(StringNormalizer.normalize('Musée d’Histoire'), 'musee d histoire');
    });
  });
}
