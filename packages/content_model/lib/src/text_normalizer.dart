const Map<String, String> _diacriticMap = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
};

/// Normalizes text for accent-insensitive and case-insensitive search (RF-MAG-002).
String normalizeForSearch(String input) {
  final lower = input.trim().toLowerCase();
  final buffer = StringBuffer();
  var lastWasSpace = false;

  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    final mapped = _diacriticMap[ch] ?? ch;
    final isSpace = mapped == ' ' || mapped == '\t' || mapped == '\n';
    if (isSpace) {
      if (!lastWasSpace) {
        buffer.write(' ');
        lastWasSpace = true;
      }
    } else {
      buffer.write(mapped);
      lastWasSpace = false;
    }
  }
  return buffer.toString().trim();
}
