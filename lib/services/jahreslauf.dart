// Calendar of the Raunächte and of the eight festivals of the year.
// The solar dates come from the same formula as the moon calendar.

import '../data/jahresfeste.dart';
import '../data/raunaechte.dart';
import 'moon_calculator.dart';

/// Moment (UTC) at which the sun reaches [grad] on the ecliptic in [jahr].
/// Good to about a quarter of an hour.
DateTime sonnenpunkt(int jahr, int grad) {
  // 315 degrees lies in February, before the spring equinox.
  final ab = grad > 280 ? grad - 360 : grad;
  var jd =
      julianDayFromUtc(DateTime.utc(jahr, 3, 20, 12)) + ab / 360 * 365.2422;
  for (var i = 0; i < 12; i++) {
    final rest = (grad - sunEclipticLongitude(jd) + 540) % 360 - 180;
    jd += rest * 365.2422 / 360;
    if (rest.abs() < 1e-7) break;
  }
  return utcFromJulianDay(jd);
}

/// The day on which a festival is kept, as a local date.
DateTime festtag(Jahresfest fest, int jahr) {
  final tag = fest.tag;
  if (tag != null) return DateTime(jahr, fest.monat!, tag);
  final t = sonnenpunkt(jahr, fest.grad).toLocal();
  return DateTime(t.year, t.month, t.day);
}

/// The eight festivals from today on, each with its next day.
List<FestTermin> kommendeFeste(DateTime jetzt) {
  final heute = DateTime(jetzt.year, jetzt.month, jetzt.day);
  final liste = [
    for (final f in jahresfeste)
      for (final jahr in [jetzt.year, jetzt.year + 1])
        FestTermin(f, festtag(f, jahr)),
  ]..sort((a, b) => a.tag.compareTo(b.tag));
  return liste.where((t) => !t.tag.isBefore(heute)).take(8).toList();
}

class FestTermin {
  const FestTermin(this.fest, this.tag);
  final Jahresfest fest;
  final DateTime tag;
}

/// One of the twelve nights of a season.
class Raunacht {
  const Raunacht(this.nummer, this.abend, this.nacht, this.monat);

  /// 1 to 12.
  final int nummer;

  /// Local date of the evening on which the night begins.
  final DateTime abend;
  final Kalendernacht nacht;
  final Losmonat monat;

  DateTime get morgen => DateTime(abend.year, abend.month, abend.day + 1);
}

/// A season belongs to the year in which it begins.
List<Raunacht> raunaechte(RaunachtZaehlung zaehlung, int jahr) => [
      for (var i = 0; i < 12; i++)
        _nacht(i, DateTime(jahr, 12, zaehlung.ersterAbend + i)),
    ];

Raunacht _nacht(int i, DateTime abend) => Raunacht(
      i + 1,
      abend,
      kalendernaechte
          .firstWhere((n) => n.monat == abend.month && n.tag == abend.day),
      losmonate[i],
    );

/// The season to show: the running one until 6 January, then the next.
int raunachtJahr(DateTime jetzt) =>
    jetzt.month == 1 && jetzt.day <= 6 ? jetzt.year - 1 : jetzt.year;

/// The night that is running now. A night counts from noon to noon, so that
/// a dream can be written down the next morning.
Raunacht? raunachtJetzt(RaunachtZaehlung zaehlung, DateTime jetzt) {
  final v = jetzt.hour < 12
      ? DateTime(jetzt.year, jetzt.month, jetzt.day - 1)
      : DateTime(jetzt.year, jetzt.month, jetzt.day);
  for (final n in raunaechte(zaehlung, raunachtJahr(jetzt))) {
    if (n.abend == v) return n;
  }
  return null;
}

/// Whole days between two local dates, safe across a clock change.
int tageBis(DateTime von, DateTime bis) =>
    DateTime.utc(bis.year, bis.month, bis.day)
        .difference(DateTime.utc(von.year, von.month, von.day))
        .inDays;

const monatsnamen = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', //
  'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember',
];

String tagText(DateTime d) => '${d.day}. ${monatsnamen[d.month - 1]}';

/// For example "24. auf den 25. Dezember" or "31. Dezember auf den 1. Januar".
String nachtText(Raunacht n) => n.abend.month == n.morgen.month
    ? '${n.abend.day}. auf den ${tagText(n.morgen)}'
    : '${tagText(n.abend)} auf den ${tagText(n.morgen)}';

/// Clock time rounded to a quarter of an hour, the accuracy of the formula.
String ungefaehreUhrzeit(DateTime utc) {
  final t = utc.toLocal();
  final r =
      DateTime(t.year, t.month, t.day, t.hour, (t.minute / 15).round() * 15);
  return '${r.hour}:${r.minute.toString().padLeft(2, '0')} Uhr';
}
