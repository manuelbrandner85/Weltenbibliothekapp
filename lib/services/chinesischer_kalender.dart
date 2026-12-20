// Chinese calendar from real new moons and the position of the sun: New
// Year, the animal sign with its element, and the four pillars (Ba Zi).
//
// Rules: the month with the winter solstice is month 11. If thirteen months
// lie between two such months, the first one without a principal solar term
// is the leap month. Days are counted in Chinese time (Beijing local time
// until 1928, UTC+8 since). The pillars follow the sun instead: the year
// starts at 315 degrees (Lichun, about 4 February), the months every 30.

import 'moon_calculator.dart';
import 'sonnenlauf.dart';

const tierzeichen = [
  'Ratte',
  'Büffel',
  'Tiger',
  'Hase',
  'Drache',
  'Schlange',
  'Pferd',
  'Ziege',
  'Affe',
  'Hahn',
  'Hund',
  'Schwein',
];

const fuenfElemente = ['Holz', 'Feuer', 'Erde', 'Metall', 'Wasser'];

const himmelsstaemme = [
  'Jia',
  'Yi',
  'Bing',
  'Ding',
  'Wu',
  'Ji',
  'Geng',
  'Xin',
  'Ren',
  'Gui',
];

const erdzweige = [
  'Zi',
  'Chou',
  'Yin',
  'Mao',
  'Chen',
  'Si',
  'Wu',
  'Wei',
  'Shen',
  'You',
  'Xu',
  'Hai',
];

/// Element of each branch, as index in [fuenfElemente].
const _zweigElement = [4, 2, 0, 0, 2, 1, 1, 2, 3, 3, 2, 4];

/// One pillar: heavenly stem 0..9 and earthly branch 0..11.
class Saeule {
  const Saeule(this.stamm, this.zweig);

  /// From the position 0..59 in the cycle of sixty.
  Saeule.ausZyklus(int n)
      : stamm = n % 10,
        zweig = n % 12;

  final int stamm;
  final int zweig;

  String get element => fuenfElemente[stamm ~/ 2];
  bool get yang => stamm.isEven;
  String get tier => tierzeichen[zweig];
  String get zweigElement => fuenfElemente[_zweigElement[zweig]];

  /// "Wu-Wu".
  String get name => '${himmelsstaemme[stamm]}-${erdzweige[zweig]}';

  /// "Erde-Pferd".
  String get deutsch => '$element-$tier';

  bool gleich(Saeule o) => o.stamm == stamm && o.zweig == zweig;
}

double _chinaOffset(double jd) => jd < 2425611.5 ? 116.4 / 360.0 : 8.0 / 24.0;

/// Day number in China at the UTC moment [utc].
int _chinaTag(DateTime utc) {
  final jd = julianDayFromUtc(utc);
  return (jd + _chinaOffset(jd) + 0.5).floor();
}

/// Dynamical time at the start of the Chinese day [tag].
double _tagesbeginn(int tag) {
  final jd = tag - 0.5;
  final ut = jd - _chinaOffset(jd);
  return ut + deltaTDays(ut);
}

/// Day number of the winter solstice of [year] in China.
int _wintersonnenwende(int year) =>
    _chinaTag(sonneBei(270, DateTime.utc(year, 12, 21)));

/// Day numbers of the new moons around [from] until after [to].
List<int> _neumonde(int from, int to) {
  final out = <int>[];
  var at = datumVonTag(from);
  while (true) {
    final tt = nextMoonPhase(at, 0);
    final jd = julianDayFromUtc(tt);
    final day = _chinaTag(utcFromJulianDay(jd - deltaTDays(jd)));
    out.add(day);
    if (day > to) return out;
    at = tt.add(const Duration(days: 20));
  }
}

/// Date of the Chinese New Year in the calendar year [year] (UTC midnight,
/// only the date counts). Checked for 1900 to 2100.
DateTime chinesischesNeujahr(int year) {
  final ws1 = _wintersonnenwende(year - 1);
  final ws2 = _wintersonnenwende(year);
  final moons = _neumonde(ws1 - 33, ws2);
  // Start of month 11: the last new moon on or before the solstice day.
  var a = 0;
  while (moons[a + 1] <= ws1) {
    a++;
  }
  var b = a;
  while (moons[b + 1] <= ws2) {
    b++;
  }
  if (b - a == 12) return datumVonTag(moons[a + 2]);
  // Thirteen months: find the leap month.
  var leap = 1;
  while (leap < 13) {
    final s = sunEclipticLongitude(_tagesbeginn(moons[a + leap])) ~/ 30;
    final e = sunEclipticLongitude(_tagesbeginn(moons[a + leap + 1])) ~/ 30;
    if (s == e) break;
    leap++;
  }
  return datumVonTag(moons[a + (leap <= 2 ? 3 : 2)]);
}

class Tierjahr {
  const Tierjahr({
    required this.saeule,
    required this.beginn,
    required this.ende,
  });

  /// Pillar of the lunar year: animal and element.
  final Saeule saeule;

  /// First and last day of that Chinese year.
  final DateTime beginn;
  final DateTime ende;
}

Saeule _jahr(int year) => Saeule((year - 4) % 10, (year - 4) % 12);

/// Animal year of a birth date. Counts from the real New Year, not from
/// 1 January.
Tierjahr tierjahr(DateTime birthDate) {
  final day = DateTime.utc(birthDate.year, birthDate.month, birthDate.day);
  var year = day.year;
  var start = chinesischesNeujahr(year);
  if (day.isBefore(start)) {
    year--;
    start = chinesischesNeujahr(year);
  }
  return Tierjahr(
    saeule: _jahr(year),
    beginn: start,
    ende: chinesischesNeujahr(year + 1).subtract(const Duration(days: 1)),
  );
}

/// Year that counts for the pillars, Nine Star Ki and Feng Shui: it changes
/// when the sun reaches 315 degrees.
int sonnenjahr(DateTime utc) {
  final lon = _sonne(utc);
  return utc.month <= 2 && lon > 180 && lon < 315 ? utc.year - 1 : utc.year;
}

double _sonne(DateTime utc) {
  final jd = julianDayFromUtc(utc);
  return sunEclipticLongitude(jd + deltaTDays(jd));
}

/// Solar month 0..11, where 0 starts at 315 degrees (month of the tiger).
int sonnenmonat(DateTime utc) => ((_sonne(utc) - 315.0) % 360.0) ~/ 30;

Saeule jahressaeule(DateTime utc) => _jahr(sonnenjahr(utc));

Saeule monatssaeule(DateTime utc) {
  final month = sonnenmonat(utc);
  return Saeule(
      (jahressaeule(utc).stamm * 2 + 2 + month) % 10, (month + 2) % 12);
}

/// Sexagenary day of a calendar date; the day starts at midnight.
Saeule tagessaeule(DateTime local) =>
    Saeule.ausZyklus((julianischerTag(local) + 49) % 60);

/// Double hour of the local time. From 23:00 the stem of the next day
/// already counts.
Saeule stundensaeule(DateTime local) {
  final branch = ((local.hour + 1) ~/ 2) % 12;
  final day = tagessaeule(local).stamm + (local.hour == 23 ? 1 : 0);
  return Saeule((day * 2 + branch) % 10, branch);
}

class VierSaeulen {
  const VierSaeulen({
    required this.jahr,
    required this.monat,
    required this.tag,
    required this.stunde,
    required this.jahrAndere,
    required this.monatAndere,
    required this.stundeNachSonne,
  });

  final Saeule jahr;
  final Saeule monat;
  final Saeule tag;

  /// Null without a birth time.
  final Saeule? stunde;

  /// The other pillar that is possible because the sun changed its section
  /// on the birthday (no birth time) or within 20 minutes of the birth.
  final Saeule? jahrAndere;
  final Saeule? monatAndere;

  /// Hour pillar by mean sun time at the birth place, only when it differs
  /// from the clock.
  final Saeule? stundeNachSonne;

  List<Saeule> get alle => [
        jahr,
        monat,
        tag,
        if (stunde != null) stunde!,
      ];

  /// How often each element occurs in stems and branches.
  Map<String, int> get elemente {
    final out = {for (final e in fuenfElemente) e: 0};
    for (final s in alle) {
      out[s.element] = out[s.element]! + 1;
      out[s.zweigElement] = out[s.zweigElement]! + 1;
    }
    return out;
  }
}

/// [local] is the clock at the birth place (noon if unknown), [utc] the same
/// moment.
VierSaeulen vierSaeulen({
  required DateTime local,
  required DateTime utc,
  required bool zeitBekannt,
  double? longitude,
}) {
  final span =
      zeitBekannt ? const Duration(minutes: 20) : const Duration(hours: 12);
  final year = jahressaeule(utc);
  final month = monatssaeule(utc);
  Saeule? other(Saeule now, Saeule Function(DateTime) of) {
    for (final t in [utc.subtract(span), utc.add(span)]) {
      final s = of(t);
      if (!s.gleich(now)) return s;
    }
    return null;
  }

  final hour = zeitBekannt ? stundensaeule(local) : null;
  Saeule? bySun;
  if (hour != null && longitude != null) {
    final s = stundensaeule(
        utc.add(Duration(milliseconds: (longitude * 240000).round())));
    if (!s.gleich(hour)) bySun = s;
  }
  return VierSaeulen(
    jahr: year,
    monat: month,
    tag: tagessaeule(local),
    stunde: hour,
    jahrAndere: other(year, jahressaeule),
    monatAndere: other(month, monatssaeule),
    stundeNachSonne: bySun,
  );
}
