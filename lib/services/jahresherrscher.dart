// Annual profection: with every birthday the next house is active, and the
// planet that rules its sign is the lord of the year. Whole signs counted
// from the ascendant, the seven classical rulers.

/// Index into [jahresherrscherNamen] by sign, Aries first.
const zeichenHerrscher = [4, 3, 2, 1, 0, 2, 3, 4, 5, 6, 6, 5];

const jahresherrscherNamen = [
  'Sonne',
  'Mond',
  'Merkur',
  'Venus',
  'Mars',
  'Jupiter',
  'Saturn',
];

/// Birthday in [year]. 29 February falls on 1 March in common years, as in
/// German law.
DateTime geburtstagIm(DateTime birth, int year) =>
    DateTime(year, birth.month, birth.day);

/// Completed years of life on the day of [now], never below 0.
int lebensalter(DateTime birth, DateTime now) {
  final had = !DateTime(now.year, now.month, now.day)
      .isBefore(geburtstagIm(birth, now.year));
  final age = now.year - birth.year - (had ? 0 : 1);
  return age < 0 ? 0 : age;
}

class Profektionsjahr {
  Profektionsjahr(DateTime birth, this.alter, {int? aszendent})
      : haus = alter % 12 + 1,
        beginn = geburtstagIm(birth, birth.year + alter),
        ende = geburtstagIm(birth, birth.year + alter + 1),
        zeichen = aszendent == null ? null : (aszendent + alter) % 12;

  /// Age at the birthday that starts the year.
  final int alter;

  /// Active house, 1 to 12.
  final int haus;
  final DateTime beginn;

  /// The next birthday, when the following house takes over.
  final DateTime ende;

  /// Sign 0..11 on that house, null without an ascendant.
  final int? zeichen;

  /// Index into [jahresherrscherNamen], null without an ascendant.
  int? get herrscher => zeichen == null ? null : zeichenHerrscher[zeichen!];
}

/// Twelve years around [alter]: the two before it and those that follow.
List<Profektionsjahr> profektionsjahre(DateTime birth, int alter,
    {int? aszendent}) {
  final from = alter < 2 ? 0 : alter - 2;
  return [
    for (var a = from; a < from + 12; a++)
      Profektionsjahr(birth, a, aszendent: aszendent),
  ];
}
