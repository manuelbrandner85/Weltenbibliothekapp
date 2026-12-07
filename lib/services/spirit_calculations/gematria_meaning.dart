// What a gematria value means in plain words, 1 to 9.

import 'gematria_engine.dart';

class NumberMeaning {
  const NumberMeaning(
      this.theme, this.sentence, this.question, this.step, this.past);

  final String theme;
  final String sentence;
  final String question;

  /// Small step for today.
  final String step;

  /// Question about growing up.
  final String past;
}

const _meanings = [
  NumberMeaning(
    'Anfang und Mut',
    'Du gehst gern voran und entscheidest selbst.',
    'Was willst du wirklich selbst entscheiden?',
    'Triff heute eine kleine Entscheidung, die du aufschiebst.',
    'Wann hast du als Kind zum ersten Mal deinen eigenen Kopf durchgesetzt?',
  ),
  NumberMeaning(
    'Nähe und Ausgleich',
    'Du spürst, was andere brauchen, und suchst das Miteinander.',
    'Wo gibst du nach, obwohl du etwas anderes willst?',
    'Frag heute einen Menschen, wie es ihm geht, und hör nur zu.',
    'Bei wem hast du dich als Kind sicher gefühlt?',
  ),
  NumberMeaning(
    'Freude und Ausdruck',
    'Du brauchst Farbe, Worte und Menschen, mit denen du lachen kannst.',
    'Was möchtest du gern zeigen und hältst es noch zurück?',
    'Erzähl heute jemandem von einer Sache, die dich freut.',
    'Was hast du als Kind stundenlang gern gemacht?',
  ),
  NumberMeaning(
    'Ordnung und Ausdauer',
    'Du baust Schritt für Schritt und bleibst dran.',
    'Was gibt dir Halt, und was ist nur noch Gewohnheit?',
    'Nimm dir zehn Minuten für eine Sache, die in Ordnung kommen soll.',
    'Welche Regel von zu Hause hilft dir noch heute?',
  ),
  NumberMeaning(
    'Freiheit und Wandel',
    'Du brauchst Abwechslung und lernst durch Ausprobieren.',
    'Wo fühlst du dich gerade eingeengt?',
    'Mach heute eine gewohnte Sache einmal anders.',
    'Was wolltest du als Kind unbedingt entdecken?',
  ),
  NumberMeaning(
    'Fürsorge und Zuhause',
    'Du kümmerst dich gern und machst es anderen schön.',
    'Wer kümmert sich um dich?',
    'Tu heute etwas Gutes für dich, bevor du anderen hilfst.',
    'Für wen hast du schon als Kind mitgesorgt?',
  ),
  NumberMeaning(
    'Ruhe und Nachdenken',
    'Du willst Dinge verstehen und brauchst Zeit für dich.',
    'Welche Frage beschäftigt dich schon lange?',
    'Setz dich heute zehn Minuten still hin, ohne Handy.',
    'Wohin hast du dich als Kind zurückgezogen?',
  ),
  NumberMeaning(
    'Kraft und Erfolg',
    'Du willst etwas bewegen und übernimmst Verantwortung.',
    'Woran merkst du, dass etwas genug ist?',
    'Schreib ein Ziel auf und mach heute den ersten kleinen Schritt.',
    'Worauf warst du als Kind richtig stolz?',
  ),
  NumberMeaning(
    'Mitgefühl und Loslassen',
    'Du siehst das Ganze und kannst Dinge gut abschließen.',
    'Was darf jetzt zu Ende gehen?',
    'Gib heute eine Sache weg, die du nicht mehr brauchst.',
    'Was fandest du als Kind ungerecht?',
  ),
];

/// Digit sum down to 1 to 9, master numbers too. 0 stays 0.
int gematriaDigit(int n) => n <= 0 ? 0 : (n - 1) % 9 + 1;

/// [n] must be above 0.
NumberMeaning numberMeaning(int n) => _meanings[gematriaDigit(n) - 1];

const _words = [
  'Abend', 'Abenteuer', 'Achtsamkeit', 'Anfang', 'Antwort', 'Atem', 'Aufbruch',
  'Augenblick', 'Balance', 'Baum', 'Berg', 'Blume', 'Brot', 'Bruder', 'Brücke',
  'Buch', 'Dank', 'Dankbarkeit', 'Ehrlichkeit', 'Engel', 'Erde', 'Erinnerung',
  'Familie', 'Farbe', 'Feuer', 'Fluss', 'Frage', 'Freiheit', 'Freude', 'Freund',
  'Freundschaft', 'Frieden', 'Frühling', 'Garten', 'Geborgenheit', 'Geduld',
  'Gefühl', 'Geheimnis', 'Geist', 'Gelassenheit', 'Gemeinschaft',
  'Gerechtigkeit', 'Geschenk', 'Gleichgewicht', 'Glück', 'Hand', 'Harmonie',
  'Haus', 'Heimat', 'Herbst', 'Herz', 'Himmel', 'Hoffnung', 'Insel', 'Kind',
  'Klarheit', 'Klang', 'Kraft', 'Kreativität', 'Kreis', 'Lachen', 'Leben',
  'Lebensfreude', 'Licht', 'Liebe', 'Lied', 'Luft', 'Meer', 'Mensch',
  'Menschlichkeit', 'Mitgefühl', 'Mond', 'Morgen', 'Musik', 'Mut', 'Mutter',
  'Nacht', 'Nähe', 'Natur', 'Neugier', 'Ordnung', 'Quelle', 'Regen', 'Reise',
  'Rose', 'Ruhe', 'Schatten', 'Schatz', 'Schwester', 'Schönheit', 'See',
  'Seele', 'Segen', 'Selbstvertrauen', 'Sommer', 'Sonne', 'Sonnenaufgang',
  'Spiegel', 'Spiel', 'Sprache', 'Stein', 'Stern', 'Sternenhimmel', 'Stille',
  'Stimme', 'Tanz', 'Tag', 'Tiefe', 'Traum', 'Treue', 'Tür', 'Unendlichkeit',
  'Ursprung', 'Vater', 'Verbundenheit', 'Vergebung', 'Verständnis',
  'Vertrauen', 'Wachstum', 'Wahrheit', 'Wald', 'Wandel', 'Wasser', 'Weg',
  'Weisheit', 'Welt', 'Wind', 'Winter', 'Wunder', 'Wurzel', 'Zeit', 'Ziel',
  'Zufriedenheit', 'Zuhause', 'Zukunft', 'Zuversicht', //
];

final Map<String, int> _wordValues = {
  for (final w in _words) w: GematriaEngine.calculateLatinSimple(w),
};

/// Up to four words with exactly this Latin value.
List<String> sameValueWords(int value) => [
      for (final e in _wordValues.entries)
        if (e.value == value) e.key,
    ].take(4).toList();

/// One sentence with words of the same value, else of the same base number.
String wordMatchText(int value) {
  final same = sameValueWords(value);
  if (same.isNotEmpty) {
    return 'Denselben Wert $value ${same.length == 1 ? 'hat' : 'haben'}: '
        '${same.join(', ')}.';
  }
  final digit = gematriaDigit(value);
  final close = [
    for (final e in _wordValues.entries)
      if (gematriaDigit(e.value) == digit) e,
  ]..sort((a, b) =>
      (a.value - value).abs().compareTo((b.value - value).abs()));
  return 'Kein Wort aus unserer Liste hat genau den Wert $value. '
      'Dieselbe Grundzahl $digit haben: '
      '${close.take(3).map((e) => e.key).join(', ')}.';
}

/// Two names next to each other. Counts, no score.
class NamePair {
  NamePair(String a, String b)
      : valueA = GematriaEngine.calculateLatinSimple(a),
        valueB = GematriaEngine.calculateLatinSimple(b),
        letters = (GematriaEngine.calculateLetterFrequency(a)
            .keys
            .toSet()
            .intersection(
                GematriaEngine.calculateLetterFrequency(b).keys.toSet())
            .toList()
          ..sort());

  final int valueA;
  final int valueB;

  /// Letters both names have.
  final List<String> letters;

  /// False if a name has no Latin letters.
  bool get valid => valueA > 0 && valueB > 0;

  int get difference => (valueA - valueB).abs();

  String get differenceText => difference == 0
      ? 'Zwischen den Namen liegt kein Unterschied.'
      : 'Zwischen den Namen liegen $difference. Die Grundzahl davon ist '
          '${gematriaDigit(difference)}: ${numberMeaning(difference).theme}. '
          'In der Gematria ist das euer Thema zum Lernen.';

  String get meaning {
    final a = gematriaDigit(valueA);
    final b = gematriaDigit(valueB);
    if (valueA == valueB) {
      return 'Beide Namen haben den Wert $valueA. In der Gematria gelten '
          'Namen mit gleichem Wert als verwandt. Euer Thema ist '
          '${numberMeaning(a).theme}.';
    }
    if (a == b) {
      return 'Beide Namen führen zur Grundzahl $a. Euch verbindet das Thema '
          '${numberMeaning(a).theme}.';
    }
    return 'Der erste Name führt zur $a, ${numberMeaning(a).theme}. '
        'Der zweite führt zur $b, ${numberMeaning(b).theme}. '
        'Das könnt ihr voneinander lernen.';
  }
}
