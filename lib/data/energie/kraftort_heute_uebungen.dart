// One small exercise on site for each kind of place. Our own simple
// exercises of attention, no old rites are claimed.

class KraftortUebung {
  const KraftortUebung(this.titel, this.schritte, this.rueckblick);

  final String titel;
  final List<String> schritte;

  /// Asked afterwards.
  final String rueckblick;
}

const kraftortUebungen = <String, KraftortUebung>{
  'leyLines': KraftortUebung(
    'Der Linie nachspüren',
    [
      'Stell dich an den Rand des Platzes und schau, was in einer Flucht '
          'liegt: Steine, Hügel, Bäume, ein Kirchturm.',
      'Geh langsam zwanzig Schritte in diese Richtung. Achte bei jedem '
          'Schritt nur auf deine Fußsohlen.',
      'Bleib stehen, schließ kurz die Augen und merk dir, wo es sich am '
          'ruhigsten angefühlt hat.',
    ],
    'Wo standest du am liebsten?',
  ),
  'kraftorte': KraftortUebung(
    'Stehen wie ein Baum',
    [
      'Such dir einen Platz, an dem du sicher stehst. Füße hüftbreit, Knie '
          'locker.',
      'Atme fünf Mal langsam ein und aus. Stell dir beim Ausatmen vor, dass '
          'Wurzeln aus deinen Füßen in den Boden wachsen.',
      'Hör eine Minute lang nur zu. Zähl, wie viele verschiedene Geräusche '
          'du findest.',
    ],
    'Welches Geräusch hast du behalten?',
  ),
  'meditationCenters': KraftortUebung(
    'Drei Minuten Stille',
    [
      'Setz dich hin, wo du niemanden störst. Stell das Handy lautlos.',
      'Leg die Hände in den Schoß und zähl deine Atemzüge von eins bis zehn, '
          'dann wieder von vorn.',
      'Wenn ein Gedanke kommt, fang ruhig wieder bei eins an.',
    ],
    'Was war nach der Stille anders als davor?',
  ),
  'sacredSites': KraftortUebung(
    'Mit Achtung eintreten',
    [
      'Bleib vor dem Eingang oder am Rand kurz stehen. Sag dir leise, warum '
          'du gekommen bist.',
      'Geh hinein und schau zuerst nach oben, dann nach unten. Fass nichts '
          'an, was anderen heilig ist.',
      'Denk an einen Menschen, dem du Gutes wünschst, und bleib bei diesem '
          'Gedanken drei Atemzüge lang.',
    ],
    'An wen hast du gedacht?',
  ),
  'vortexPoints': KraftortUebung(
    'Langsam im Kreis',
    [
      'Such dir ebenen Boden. Dreh dich einmal ganz langsam im Kreis und '
          'bleib in jeder Himmelsrichtung kurz stehen.',
      'Achte darauf, in welche Richtung du am liebsten schaust.',
      'Bleib dort eine Minute stehen und atme ruhig.',
    ],
    'In welche Richtung hat es dich gezogen?',
  ),
  'crystalCaves': KraftortUebung(
    'Dem Dunkel zuhören',
    [
      'Geh nur auf den freigegebenen Wegen und mit der Führung.',
      'Bleib an einer ruhigen Stelle stehen und hör auf das Tropfen.',
      'Atme die kühle Luft ein und stell dir vor, wie lange dieser Stein '
          'schon wächst.',
    ],
    'Wie hat sich die Zeit dort unten angefühlt?',
  ),
  'ancientTemples': KraftortUebung(
    'Ein Bild aus alter Zeit',
    [
      'Setz dich so, dass du den ganzen Ort siehst.',
      'Stell dir vor, wie es hier roch und klang, als der Ort neu war: '
          'Stimmen, Feuer, Tiere.',
      'Öffne die Augen wieder und such ein Detail, das du vorher nicht '
          'bemerkt hast.',
    ],
    'Welches Detail nimmst du mit?',
  ),
};

/// For a place of one's own.
const kraftortUebungEigen = KraftortUebung(
  'Fünf, vier, drei, zwei, eins',
  [
    'Nenn leise fünf Dinge, die du siehst, und vier, die du berühren '
        'kannst.',
    'Hör auf drei Geräusche und achte auf zwei Gerüche.',
    'Zum Schluss ein tiefer Atemzug, ganz langsam.',
  ],
  'Was macht diesen Platz für dich besonders?',
);

KraftortUebung kraftortUebung(String kategorie) =>
    kraftortUebungen[kategorie] ?? kraftortUebungen['kraftorte']!;
