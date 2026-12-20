// Day sign of the Maya: the 260-day count (Tzolkin) and the Long Count, with
// the usual GMT correlation 584283 (21 December 2012 = 13.0.0.0.0, 4 Ahau).

import 'sonnenlauf.dart';

const mayaKorrelation = 584283;

const mayaTage = [
  'Imix',
  'Ik',
  'Akbal',
  'Kan',
  'Chicchan',
  'Cimi',
  'Manik',
  'Lamat',
  'Muluc',
  'Oc',
  'Chuen',
  'Eb',
  'Ben',
  'Ix',
  'Men',
  'Cib',
  'Caban',
  'Etznab',
  'Cauac',
  'Ahau',
];

class MayaTag {
  const MayaTag(this.zahl, this.zeichen, this.langeZaehlung);

  /// 1..13.
  final int zahl;

  /// Index 0..19 in [mayaTage].
  final int zeichen;

  /// "12.18.16.2.6".
  final String langeZaehlung;

  String get name => '$zahl ${mayaTage[zeichen]}';
}

MayaTag mayaTag(DateTime date) {
  final n = julianischerTag(date) - mayaKorrelation;
  final parts = [
    n ~/ 144000,
    n ~/ 7200 % 20,
    n ~/ 360 % 20,
    n ~/ 20 % 18,
    n % 20,
  ];
  return MayaTag((n + 3) % 13 + 1, (n + 19) % 20, parts.join('.'));
}

/// Next day from [from] on (that day included) with the same number and sign.
DateTime naechsterMayaTag(DateTime birth, DateTime from) {
  final b = julianischerTag(birth);
  final f = julianischerTag(from);
  return datumVonTag(f + (b - f) % 260);
}
