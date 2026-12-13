// Card and number of the day: one source for the whole app.

import 'dart:math';

import '../data/tarot_major_arcana_22.dart';
import '../data/tarot_minor_arcana.dart';
import '../models/app_data.dart';
import '../models/energie_profile.dart';
import 'spirit_calculations/numerology_engine.dart';
import 'storage_service.dart';

/// Meaning and step for the personal day 1 to 9.
const spiritDayTexts = [
  'Guter Tag, um etwas zu beginnen.',
  'Guter Tag für Gespräche und Nähe.',
  'Guter Tag, um kreativ zu sein.',
  'Guter Tag zum Ordnen und Planen.',
  'Guter Tag für etwas Neues.',
  'Guter Tag für Familie und Zuhause.',
  'Guter Tag für Stille und Nachdenken.',
  'Guter Tag für Arbeit und Geld.',
  'Guter Tag, um etwas abzuschließen.',
];

const spiritDaySteps = [
  'Fang eine Sache an, die du schon länger vorhast. Zehn Minuten reichen.',
  'Melde dich bei einem Menschen, an den du oft denkst.',
  'Mach etwas mit den Händen: malen, kochen, schreiben oder singen.',
  'Räum eine Schublade oder eine offene Aufgabe auf.',
  'Geh heute einen anderen Weg als sonst.',
  'Tu zu Hause etwas, worüber sich jemand freut. Das darfst auch du sein.',
  'Nimm dir zehn Minuten ohne Handy und ohne Gespräch.',
  'Erledige die Geld- oder Arbeitssache, die du vor dir herschiebst.',
  'Bring eine angefangene Sache zu Ende oder gib sie bewusst auf.',
];

/// Personal day 1 to 9, or null without a birth date.
int? spiritDayNumber(EnergieProfile? profile, DateTime now) {
  final p = profile?.forCalculation;
  if (p == null) return null;
  final n = NumerologyEngine.calculatePersonalDay(p.birthDate, now);
  return n >= 1 && n <= 9 ? n : null;
}

const _majorSteps = [
  'Tu etwas zum ersten Mal, auch wenn es nur eine Kleinigkeit ist.',
  'Leg eine Absicht fest und beginne sofort mit dem ersten Schritt.',
  'Setz dich fünf Minuten still hin und hör auf dein erstes Gefühl.',
  'Gönn deinem Körper etwas Gutes: frisches Essen, Wärme oder Natur.',
  'Triff eine Entscheidung, die du aufgeschoben hast.',
  'Frag einen Menschen um Rat, dem du vertraust.',
  'Sag jemandem, was er dir bedeutet.',
  'Wähle ein Ziel für heute und lass alles andere liegen.',
  'Antworte heute einmal sanft, wo du sonst hart wärst.',
  'Verbring eine halbe Stunde allein und ohne Bildschirm.',
  'Schreib auf, was sich gerade von selbst verändert.',
  'Klär eine Sache, die sich ungerecht anfühlt, in einem ruhigen Gespräch.',
  'Betrachte ein Problem bewusst aus der Sicht eines anderen.',
  'Gib eine Sache weg, die du nicht mehr brauchst.',
  'Mach heute von einer Sache weniger und von einer anderen mehr.',
  'Verzichte bis morgen auf eine Gewohnheit, die dich festhält.',
  'Schreib auf, was nach einem Umbruch in deinem Leben besser wurde.',
  'Schreib einen Wunsch auf und einen kleinen Schritt dorthin.',
  'Schreib zu einer Sorge auf, was du sicher weißt und was du nur vermutest.',
  'Geh zehn Minuten ins Tageslicht und nimm jemanden mit.',
  'Verzeih dir einen Fehler und schreib auf, was du daraus gelernt hast.',
  'Feiere etwas, das du geschafft hast, mit einer kleinen Belohnung.',
];

const _rankSteps = [
  'Beginne {} heute mit einem ganz kleinen ersten Schritt.',
  'Schreib {} zwei Möglichkeiten auf und wähle eine.',
  'Bitte {} einen Menschen dazu.',
  'Mach {} heute bewusst eine Pause.',
  'Sag {} ehrlich, was dich stört, und zwar ruhig.',
  'Nimm {} Hilfe an oder biete sie an.',
  'Entscheide, was dir {} wirklich wichtig ist. Streich den Rest.',
  'Mach {} den nächsten Schritt, ohne alles zu planen.',
  'Schreib {} auf, was du schon geschafft hast.',
  'Gib {} eine Last ab, die nicht deine ist.',
  'Stell {} eine neugierige Frage.',
  'Handle {} zügig, aber schlaf vor großen Schritten eine Nacht darüber.',
  'Sei {} heute so freundlich zu dir wie zu einem guten Freund.',
  'Übernimm {} die Verantwortung und sag klar, was gilt.',
];

const _areas = {
  TarotSuit.wands: 'bei einem Vorhaben',
  TarotSuit.cups: 'in einer Beziehung',
  TarotSuit.swords: 'bei einer offenen Frage',
  TarotSuit.pentacles: 'bei Geld, Arbeit oder Zuhause',
};

const _suitQuestions = {
  TarotSuit.wands: 'Wofür brennst du gerade wirklich?',
  TarotSuit.cups: 'Welches Gefühl möchte heute gesehen werden?',
  TarotSuit.swords: 'Welcher Gedanke kehrt immer wieder, und stimmt er?',
  TarotSuit.pentacles: 'Was gibt dir im Alltag festen Boden?',
};

extension TarotCardAdvice on TarotCard {
  /// One small thing to do.
  String get step => suit == TarotSuit.major
      ? _majorSteps[index]
      : _rankSteps[index - 1].replaceFirst('{}', _areas[suit]!);

  String get question => suit == TarotSuit.major
      ? tarotMajorArcana22[index].reflection.replaceAll(' — ', ', ')
      : _suitQuestions[suit]!;
}

List<TarotCard> get tarotDeck => [...tarotMajorArcana, ...tarotMinorArcana];

/// Today's card, or null if it has not been drawn yet.
TarotCard? spiritDayCard([DateTime? at]) {
  final now = at ?? DateTime.now();
  final List<TarotReading> readings;
  try {
    readings = StorageService().getAllTarotReadings();
  } catch (_) {
    // The storage is not open yet.
    return null;
  }
  for (final r in readings) {
    final t = r.timestamp;
    if (r.spreadType != 'single' ||
        t.year != now.year ||
        t.month != now.month ||
        t.day != now.day) {
      continue;
    }
    for (final c in tarotDeck) {
      // Older entries say only "Das Rad".
      final name = TarotCard.currentName(r.cardName);
      if (c.name == name || c.name.startsWith('$name ')) return c;
    }
  }
  return null;
}

/// Draws the card of the day. A second call on the same day returns it again.
Future<TarotCard> drawSpiritDayCard() async {
  final drawn = spiritDayCard();
  if (drawn != null) return drawn;
  final now = DateTime.now();
  final deck = tarotDeck;
  final card = deck[Random().nextInt(deck.length)];
  await StorageService().saveTarotReading(TarotReading(
    id: 'day_${now.year}-${now.month}-${now.day}',
    timestamp: now,
    cardName: card.name,
    cardSymbol: card.emoji,
    cardMeaning: card.meaning,
  ));
  return card;
}
