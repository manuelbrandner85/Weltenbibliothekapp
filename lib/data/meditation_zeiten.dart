// How long each step of a meditation lasts, and the steps of a personal
// meditation built from your own intention. Works offline.

/// Seconds of each of [anzahl] steps in [gesamt] seconds. Arriving and
/// closing stay short (about a tenth, 30 seconds to 2 minutes); the steps
/// in between share the rest. The sum is always exactly [gesamt].
List<int> meditationsSchrittZeiten(int gesamt, int anzahl) {
  if (anzahl <= 0) return const [];
  if (anzahl == 1) return [gesamt];
  int rand(int x) => (x ~/ 5 * 5).clamp(30, 120).toInt();
  final kurz = rand(gesamt ~/ 10);
  if (anzahl == 2 || gesamt < kurz * 2 + 30 * (anzahl - 2)) {
    // Too short for a frame: equal steps.
    final je = gesamt ~/ anzahl;
    return [
      for (var i = 0; i < anzahl; i++)
        i == anzahl - 1 ? gesamt - je * (anzahl - 1) : je,
    ];
  }
  final mitte = anzahl - 2;
  final rest = gesamt - 2 * kurz;
  final je = rest ~/ mitte ~/ 5 * 5;
  final zeiten = [kurz, for (var i = 0; i < mitte; i++) je, kurz];
  // What is left over goes to the first step of the middle.
  zeiten[1] += gesamt - zeiten.fold<int>(0, (a, b) => a + b);
  return zeiten;
}

/// Index of the step that is running after [vergangen] seconds.
int schrittBei(List<int> zeiten, int vergangen) {
  var summe = 0;
  for (var i = 0; i < zeiten.length; i++) {
    summe += zeiten[i];
    if (vergangen < summe) return i;
  }
  return zeiten.isEmpty ? 0 : zeiten.length - 1;
}

/// Seconds from the start to the beginning of step [i].
int schrittBeginn(List<int> zeiten, int i) {
  var summe = 0;
  for (var k = 0; k < i && k < zeiten.length; k++) {
    summe += zeiten[k];
  }
  return summe;
}

/// Steps of a personal meditation. Your intention opens and closes it.
List<String> persoenlicheSchritte(String absicht, String atem) {
  final a = absicht.trim();
  final takt = _atemText(atem);
  return [
    'Setz dich bequem hin und schließ sanft die Augen. Spür, wo dein Körper '
        'aufliegt.',
    if (a.isNotEmpty)
      'Sprich innerlich deine Absicht: „$a“. Lass den Satz einen Moment '
          'nachklingen.',
    'Folge deinem Atem$takt. Du musst nichts erreichen.',
    if (a.isNotEmpty)
      'Wenn dein Geist wandert, nimm es freundlich wahr und kehr zu deiner '
          'Absicht zurück: „$a“.'
    else
      'Wenn dein Geist wandert, nimm es freundlich wahr und kehr zum Atem '
          'zurück.',
    if (a.isNotEmpty)
      'Stell dir vor, wie es sich anfühlt, wenn deine Absicht schon wahr ist. '
          'Wo spürst du das im Körper?',
    'Ruhe in der Stille. Du bist angekommen.',
    if (a.isNotEmpty)
      'Sag deine Absicht ein letztes Mal: „$a“. Dann öffne langsam die '
          'Augen.'
    else
      'Beweg Finger und Zehen und öffne langsam die Augen.',
  ];
}

String _atemText(String muster) {
  final t = muster.split('-').map(int.tryParse).toList();
  if (t.length < 3 || t.any((x) => x == null) || t.every((x) => x == 0)) {
    return '';
  }
  final teile = <String>[
    '${t[0]} Sekunden ein',
    if (t[1]! > 0) '${t[1]} halten',
    '${t[2]} aus',
    if (t.length > 3 && t[3]! > 0) '${t[3]} Pause',
  ];
  return ' im Takt ${teile.join(', ')}';
}
