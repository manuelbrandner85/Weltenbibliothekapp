// What the stored dreams have in common, counted on the device.

const dreamMoods = {
  'neutral': 'Neutral',
  'freude': 'Freude',
  'angst': 'Angst',
  'traurig': 'Traurig',
  'wut': 'Wut',
  'ekstatisch': 'Ekstatisch',
};

const _weekdays = [
  'Montag',
  'Dienstag',
  'Mittwoch',
  'Donnerstag',
  'Freitag',
  'Samstag',
  'Sonntag',
];

class DreamPatterns {
  /// [rows] are entries of `dream_journal_v2`.
  DreamPatterns(this.rows) {
    for (final r in rows) {
      for (final tag in {...?(r['symbol_tags'] as List?)}) {
        _count(symbols, '$tag');
      }
      _count(moods, '${r['mood'] ?? 'neutral'}');
      final day = DateTime.tryParse('${r['dream_date'] ?? r['created_at']}');
      if (day != null) _count(weekdays, _weekdays[day.toLocal().weekday - 1]);
      if (r['lucid'] == true) lucid++;
    }
    symbols = _sorted(symbols);
    moods = _sorted(moods);
    weekdays = _sorted(weekdays);
  }

  final List<Map<String, dynamic>> rows;

  /// How many dreams have the symbol, mood or weekday, most frequent first.
  Map<String, int> symbols = {};
  Map<String, int> moods = {};
  Map<String, int> weekdays = {};
  int lucid = 0;

  static void _count(Map<String, int> map, String key) =>
      map[key] = (map[key] ?? 0) + 1;

  static Map<String, int> _sorted(Map<String, int> map) => Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));

  /// The symbol seen most often, or null if none came back.
  String? get mainSymbol => symbols.isNotEmpty && symbols.values.first > 1
      ? symbols.keys.first
      : null;

  /// Mood that was noted more often than every other one.
  String? get mainMood => _leader(moods);

  static String? _leader(Map<String, int> map) {
    final counts = map.values.toList();
    if (counts.isEmpty || counts.first < 2) return null;
    if (counts.length > 1 && counts[1] == counts.first) return null;
    return map.keys.first;
  }

  /// The summary in whole sentences. [nameOf] gives a symbol's shown name.
  List<String> sentences(String Function(String key) nameOf) {
    final total = rows.length;
    final back = [
      for (final e in symbols.entries.where((e) => e.value > 1).take(3))
        '${nameOf(e.key)} (${e.value} Mal)',
    ];
    final mood = mainMood;
    final day = total < 4 ? null : _leader(weekdays);
    // The mood of the dreams with the main symbol, if it is a clear one.
    final symbol = mainSymbol;
    final symbolMood = symbol == null
        ? null
        : _moodOf([
            for (final r in rows)
              if ((r['symbol_tags'] as List?)?.contains(symbol) ?? false) r,
          ]);
    return [
      total == 1
          ? 'Du hast bisher einen Traum aufgeschrieben.'
          : 'Du hast $total Träume aufgeschrieben.',
      if (back.isNotEmpty)
        'Das kam öfter vor: ${back.join(', ')}.'
      else if (total > 1)
        'Noch kam kein Symbol zweimal vor.',
      if (mood != null)
        'Das häufigste Gefühl beim Aufwachen war „${dreamMoods[mood] ?? mood}“ '
            '(${moods[mood]} von $total).',
      if (symbolMood != null && symbolMood != mood)
        'Bei Träumen mit „${nameOf(symbol!)}“ war es meist '
            '„${dreamMoods[symbolMood] ?? symbolMood}“.',
      if (day != null)
        'Die meisten Träume stehen unter einem $day (${weekdays[day]} von $total).',
      if (lucid == 1)
        'Einmal wusstest du im Traum, dass du träumst.'
      else if (lucid > 1)
        'In $lucid Träumen wusstest du, dass du träumst.',
    ];
  }

  static String? _moodOf(List<Map<String, dynamic>> rows) {
    final count = <String, int>{};
    for (final r in rows) {
      _count(count, '${r['mood'] ?? 'neutral'}');
    }
    return _leader(_sorted(count));
  }
}

/// One small step that fits the feeling after waking up.
String dreamStep(String? mood) => switch (mood) {
      'angst' =>
        'Schreib den Traum mit einem guten Ende neu. Drei Sätze reichen.',
      'traurig' => 'Ruf heute jemanden an, der dir guttut.',
      'wut' =>
        'Geh zehn Minuten zügig spazieren. Sag dir danach in einem Satz, '
            'was dich geärgert hat.',
      'freude' ||
      'ekstatisch' =>
        'Nimm ein Bild aus dem Traum mit in den Tag. Mal es auf oder erzähl es '
            'jemandem.',
      _ => 'Leg dir Stift und Papier ans Bett. Schreib morgen früh den ersten '
          'Gedanken auf, bevor du aufstehst.',
    };
