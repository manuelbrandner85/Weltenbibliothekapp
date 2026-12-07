/// Gemeinsame Buchstaben-Normalisierung für Numerologie und Gematria.
library;

const Map<String, String> _folds = {
  'ẞ': 'SS',
  'ß': 'SS',
  'Æ': 'AE',
  'Œ': 'OE',
  'Þ': 'TH',
  'Ĳ': 'IJ',
};

/// Buchstaben mit Zeichen darüber, darunter oder hindurch, je Grundbuchstabe.
const Map<String, String> _accents = {
  'A': 'ÄÀÁÂÃÅĀĂĄǍẠẢẤẦẨẪẬẮẰẲẴẶ',
  'B': 'Ḃ',
  'C': 'ÇĆĈĊČ',
  'D': 'ĎĐÐḌ',
  'E': 'ÈÉÊËĒĔĖĘĚẸẺẼẾỀỂỄỆƏ',
  'G': 'ĜĞĠĢǦ',
  'H': 'ĤĦḤ',
  'I': 'ÌÍÎÏĨĪĬĮİıǏỈỊ',
  'J': 'Ĵ',
  'K': 'Ķ',
  'L': 'ĹĻĽĿŁ',
  'M': 'Ṁ',
  'N': 'ÑŃŅŇ',
  'O': 'ÖÒÓÔÕØŌŎŐƠǑỌỎỐỒỔỖỘỚỜỞỠỢ',
  'R': 'ŔŖŘ',
  'S': 'ŚŜŞŠȘṢ',
  'T': 'ŢŤŦȚṬ',
  'U': 'ÜÙÚÛŨŪŬŮŰŲƯǓỤỦỨỪỬỮỰ',
  'W': 'ŴẀẂẄ',
  'Y': 'ÝŶŸỲỴỶỸ',
  'Z': 'ŹŻŽ',
};

final Map<String, String> _allFolds = {
  ..._folds,
  for (final e in _accents.entries)
    for (final ch in e.value.split('')) ch: e.key,
};

/// Großschreibung und Umlaute/Akzente auf den Grundbuchstaben zurückgeführt
/// (Ä wird A, ß wird SS, Ł wird L), damit kein Buchstabe still wegfällt.
/// Andere Zeichen und andere Schriften bleiben unverändert.
String normalizeLetters(String input) {
  final sb = StringBuffer();
  for (final ch in input.toUpperCase().split('')) {
    final code = ch.codeUnitAt(0);
    if (code >= 0x300 && code <= 0x36F) continue; // lose Akzentzeichen
    sb.write(_allFolds[ch] ?? ch);
  }
  return sb.toString();
}
