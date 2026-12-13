// Look back at one month of the Spirit diary, worked out on the device.

import '../data/tarot_minor_arcana.dart';
import 'spirit_diary.dart';

class MonthReview {
  const MonthReview({
    required this.entries,
    required this.days,
    required this.dreams,
    required this.card,
    required this.cardCount,
    required this.words,
  });

  final int entries;

  /// Days with at least one entry.
  final int days;
  final int dreams;

  /// Card drawn most often, null when no card came up.
  final String? card;
  final int cardCount;

  /// Words the user wrote most often, each at least twice.
  final List<String> words;

  /// One question to think about, taken from what is there.
  String get question {
    if (words.isNotEmpty) {
      return '„${words.first}“ kam oft vor. Was möchtest du dazu als Nächstes '
          'tun?';
    }
    if (card != null) return 'Was verbindest du mit „$card“ in diesem Monat?';
    if (dreams > 0) return 'Welcher Traum ist dir am stärksten geblieben?';
    return 'Was war in diesem Monat dein ruhigster Moment?';
  }
}

const _small = {
  'aber', 'alle', 'alles', 'also', 'auch', 'beim', 'bist', 'dann', 'dass', //
  'dein', 'deine', 'dem', 'den', 'denn', 'der', 'dich', 'dies', 'diese',
  'dieser', 'doch', 'dort', 'durch', 'eine', 'einem', 'einen', 'einer', 'eines',
  'etwas', 'für', 'ganz', 'gegen', 'habe', 'haben', 'hatte', 'heute', 'hier',
  'ich', 'ihre', 'immer', 'jetzt', 'kann', 'kein', 'keine', 'konnte', 'mehr',
  'mein', 'meine', 'meinem', 'meinen', 'meiner', 'mich', 'nach', 'nicht',
  'nichts', 'noch', 'nur', 'oder', 'ohne', 'schon', 'sehr', 'sein', 'seine',
  'sich', 'sind', 'über', 'und', 'uns', 'unter', 'viel', 'viele', 'vom', 'von',
  'vor', 'war', 'waren', 'weil', 'wenn', 'werde', 'werden', 'wieder', 'will',
  'wird', 'wurde', 'würde', 'zum', 'zur', 'zwischen', 'damit', 'dabei',
};

MonthReview monthReview(Iterable<SpiritDiaryEntry> all, DateTime month) {
  final entries = [
    for (final e in all)
      if (e.when.year == month.year && e.when.month == month.month) e,
  ];
  final names = [
    for (final c in tarotMajorArcana) c.name,
    for (final c in tarotMinorArcana) c.name,
  ];
  final cards = <String, int>{};
  final words = <String, int>{};
  for (final e in entries) {
    if (RegExp('tarot|karte', caseSensitive: false).hasMatch(e.tool)) {
      for (final name in names) {
        if (RegExp('(^|[^a-zäöüß])$name(?![a-zäöüß])', caseSensitive: false)
            .hasMatch(TarotCard.currentName(e.text.split('\n').first))) {
          cards[name] = (cards[name] ?? 0) + 1;
        }
      }
    }
    // Only what the user wrote: notes and dreams.
    final own = e.tool == 'Traum' ? '${e.text} ${e.note}' : e.note;
    for (final w in own.split(RegExp(r'[^A-Za-zÄÖÜäöüß]+')).toSet()) {
      if (w.length >= 4 && !_small.contains(w.toLowerCase())) {
        words[w] = (words[w] ?? 0) + 1;
      }
    }
  }
  List<MapEntry<String, int>> top(Map<String, int> m) =>
      m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final card = cards.isEmpty ? null : top(cards).first;
  return MonthReview(
    entries: entries.length,
    days: {for (final e in entries) e.when.day}.length,
    dreams: entries.where((e) => e.tool == 'Traum').length,
    card: card?.key,
    cardCount: card?.value ?? 0,
    words: [
      for (final w in top(words))
        if (w.value > 1) w.key,
    ].take(5).toList(),
  );
}
