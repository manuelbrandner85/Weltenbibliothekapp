// Nine Star Ki and the Kua number (Eight Mansions, Ba Zhai). Both count the
// year from Lichun, about 4 February.

import 'chinesischer_kalender.dart';

/// Number 1..9 of the year star: 2000 has 9, then one less every year.
int jahresstern(int sonnenjahr) => 9 - (sonnenjahr - 2000) % 9;

/// Number 1..9 of the month star. The first solar month of the years with
/// star 1, 4 or 7 has 8, with 2, 5 or 8 it has 2, with 3, 6 or 9 it has 5.
int monatsstern(int yearStar, int solarMonth) {
  const first = [5, 8, 2];
  return (first[yearStar % 3] - 1 - solarMonth) % 9 + 1;
}

class NeunSterne {
  const NeunSterne(this.jahr, this.monat, this.unsicher);
  final int jahr;
  final int monat;

  /// True when the year or month star changes within the uncertainty.
  final bool unsicher;
}

NeunSterne neunSterne(DateTime utc, {required bool zeitBekannt}) {
  int year(DateTime t) => jahresstern(sonnenjahr(t));
  int month(DateTime t) => monatsstern(year(t), sonnenmonat(t));
  final span =
      zeitBekannt ? const Duration(minutes: 20) : const Duration(hours: 12);
  final a = utc.subtract(span);
  final b = utc.add(span);
  return NeunSterne(
      year(utc), month(utc), year(a) != year(b) || month(a) != month(b));
}

/// Kua number from the solar year. There is no 5: it becomes 2 in the
/// calculation for men and 8 in the one for women.
int kuaZahl(int sonnenjahr, {required bool frau}) {
  final star = jahresstern(sonnenjahr);
  if (!frau) return star == 5 ? 2 : star;
  final n = (14 - star) % 9 + 1;
  return n == 5 ? 8 : n;
}

bool ostgruppe(int kua) => const [1, 3, 4, 9].contains(kua);

const himmelsrichtungen = {
  'N': 'Norden',
  'NO': 'Nordosten',
  'O': 'Osten',
  'SO': 'Südosten',
  'S': 'Süden',
  'SW': 'Südwesten',
  'W': 'Westen',
  'NW': 'Nordwesten',
};

/// The four supporting directions per Kua number in the order Sheng Qi,
/// Tian Yi, Yan Nian, Fu Wei.
const kuaRichtungen = <int, List<String>>{
  1: ['SO', 'O', 'S', 'N'],
  2: ['NO', 'W', 'NW', 'SW'],
  3: ['S', 'N', 'SO', 'O'],
  4: ['N', 'S', 'O', 'SO'],
  6: ['W', 'NO', 'SW', 'NW'],
  7: ['NW', 'SW', 'NO', 'W'],
  8: ['SW', 'NW', 'W', 'NO'],
  9: ['O', 'SO', 'N', 'S'],
};
