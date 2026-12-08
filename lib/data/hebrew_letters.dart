// The 22 Hebrew letters: name, what it stands for, and the same in short.

import '../services/spirit_calculations/gematria_engine.dart';

const Map<String, (String, String, String)> hebrewLetterTexts = {
  'א': (
    'Alef',
    'Das Wort heißt Ochse. Der Buchstabe steht für Kraft und Anfang.',
    'Kraft und Anfang',
  ),
  'ב': (
    'Bet',
    'Das Wort heißt Haus. Der Buchstabe steht für Schutz.',
    'Schutz und Zuhause',
  ),
  'ג': (
    'Gimel',
    'Das Wort wird meist als Kamel gelesen. Der Buchstabe steht für Geben und lange Wege.',
    'Geben und Ausdauer',
  ),
  'ד': (
    'Dalet',
    'Das Wort heißt Tür. Der Buchstabe steht für neue Wege.',
    'eine offene Tür',
  ),
  'ה': (
    'He',
    'Der Laut ist ein Ausatmen. Der Buchstabe steht für Atem und Leben.',
    'Atem und Leben',
  ),
  'ו': (
    'Waw',
    'Das Wort heißt Haken. Der Buchstabe bedeutet auch „und“ und steht für Verbindung.',
    'Verbindung',
  ),
  'ז': (
    'Sajin',
    'Das Wort heißt Waffe. Der Buchstabe steht für klare Entscheidungen.',
    'klare Entscheidungen',
  ),
  'ח': (
    'Chet',
    'Das Wort wird meist als Zaun gelesen. Der Buchstabe steht für einen geschützten Ort.',
    'einen geschützten Ort',
  ),
  'ט': (
    'Tet',
    'Woher der Name kommt, ist nicht sicher. In der Überlieferung steht der Buchstabe für das Gute.',
    'das Gute',
  ),
  'י': (
    'Jod',
    'Das Wort kommt von Hand. Es ist der kleinste Buchstabe und steht für kleine Taten.',
    'kleine Taten',
  ),
  'כ': (
    'Kaf',
    'Das Wort heißt Handfläche. Der Buchstabe steht für Halten und Empfangen.',
    'Halten und Empfangen',
  ),
  'ל': (
    'Lamed',
    'Das Wort hängt mit Lernen zusammen. Der Buchstabe steht für Lernen und Lehren.',
    'Lernen und Lehren',
  ),
  'מ': (
    'Mem',
    'Das Wort kommt von Wasser. Der Buchstabe steht für Gefühl und Tiefe.',
    'Gefühl und Tiefe',
  ),
  'נ': (
    'Nun',
    'Das Wort heißt Fisch. Der Buchstabe steht für Beweglichkeit.',
    'Beweglichkeit',
  ),
  'ס': (
    'Samech',
    'Der Name wird mit Stützen verbunden. Der Buchstabe steht für Halt.',
    'Halt',
  ),
  'ע': (
    'Ajin',
    'Das Wort heißt Auge. Der Buchstabe steht für genaues Hinsehen.',
    'genaues Hinsehen',
  ),
  'פ': (
    'Pe',
    'Das Wort heißt Mund. Der Buchstabe steht für Sprache.',
    'Sprache',
  ),
  'צ': (
    'Zade',
    'Der Name wird oft als Angelhaken gelesen. Der Buchstabe steht für Gerechtigkeit.',
    'Gerechtigkeit',
  ),
  'ק': (
    'Kof',
    'Der Name wird als Affe oder Hinterkopf gelesen. Der Buchstabe steht für das Heilige.',
    'das, was dir heilig ist',
  ),
  'ר': (
    'Resch',
    'Das Wort heißt Kopf. Der Buchstabe steht für Denken und Beginnen.',
    'Denken und Beginnen',
  ),
  'ש': (
    'Schin',
    'Das Wort heißt Zahn. Der Buchstabe steht für Feuer und Wandel.',
    'Feuer und Wandel',
  ),
  'ת': (
    'Taw',
    'Das Wort heißt Zeichen. Es ist der letzte Buchstabe und steht für Vollendung.',
    'ein gutes Ende',
  ),
};

/// A first name read letter by letter. Empty if it has no letters we know.
List<(String, String)> nameSaga(String firstName) {
  final letters = GematriaEngine.hebrewLetters(firstName);
  if (letters.isEmpty) return const [];
  final seen = <String>{};
  final first = hebrewLetterTexts[letters.first.$2]!;
  final last = hebrewLetterTexts[letters.last.$2]!;
  return [
    for (final (latin, hebrew) in letters)
      if (seen.add('$latin$hebrew'))
        (
          latin == hebrew
              ? '${hebrewLetterTexts[hebrew]!.$1}, Wert '
                  '${GematriaEngine.hebrewLetterValue(hebrew)}'
              : '$latin wird zu ${hebrewLetterTexts[hebrew]!.$1}, Wert '
                  '${GematriaEngine.hebrewLetterValue(hebrew)}',
          hebrewLetterTexts[hebrew]!.$2,
        ),
    (
      'Zusammen gelesen',
      first.$1 == last.$1
          ? 'Dein Name beginnt und endet mit demselben Buchstaben. Er steht '
              'für ${first.$3}.'
          : 'Am Anfang deines Namens steht ${first.$1} für ${first.$3}. Am '
              'Ende steht ${last.$1} für ${last.$3}. Beides gehört zu dir.',
    ),
  ];
}
