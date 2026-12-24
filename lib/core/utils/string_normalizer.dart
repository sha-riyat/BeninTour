/// Normalise les chaînes françaises et béninoises (accents, tirets Unicode U+2011/U+2013,
/// apostrophes typographiques) pour une recherche tolérante et fiable.
class StringNormalizer {
  const StringNormalizer._();

  static const Map<String, String> _diacritics = <String, String>{
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'ç': 'c',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ñ': 'n',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ý': 'y',
    'ÿ': 'y',
    'œ': 'oe',
    'æ': 'ae',
    'ɔ': 'o',
    'ɛ': 'e',
    'ɖ': 'd',
  };

  static final RegExp _punctuationPattern = RegExp(
    r"[\u2010\u2011\u2012\u2013\u2014\u2015\u00A0\u2018\u2019'\-_]+",
  );
  static final RegExp _multiSpacePattern = RegExp(r'\s+');

  static String normalize(String input) {
    final lower = input.toLowerCase();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_diacritics[ch] ?? ch);
    }
    return buffer
        .toString()
        .replaceAll(_punctuationPattern, ' ')
        .replaceAll(_multiSpacePattern, ' ')
        .trim();
  }
}
