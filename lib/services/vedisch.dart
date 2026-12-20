// Sidereal moon: lunar mansion (Nakshatra) and the periods of life of the
// Vimshottari count. Ayanamsa after Lahiri, the official one in India.

import 'moon_calculator.dart';
import 'sonnenlauf.dart';

/// Mean Lahiri ayanamsa in degrees: 23.857 at J2000, growing with the
/// precession of 50.3 arc seconds a year.
double lahiriAyanamsa(double jd) {
  final t = (jd - 2451545.0) / 36525.0;
  return 23.85709 + 1.3969713 * t + 0.0003086 * t * t;
}

/// Moon against the fixed stars in degrees.
double siderischerMond(DateTime utc) {
  final jd = julianDayFromUtc(utc);
  return (moonEclipticLongitude(jd + deltaTDays(jd)) - lahiriAyanamsa(jd)) %
      360.0;
}

const nakshatraGroesse = 360.0 / 27;

/// Nakshatra 0..26, 0 = Ashwini.
int nakshatra(double siderealLon) => siderealLon ~/ nakshatraGroesse % 27;

/// Nakshatras the moon passes on the birthday, one or two, or the single one
/// with a birth time. A moon closer than 0.1 degrees to a border gives both.
List<int> moeglicheNakshatras(DateTime utc, {required bool zeitBekannt}) {
  if (zeitBekannt) {
    final lon = siderischerMond(utc);
    return {
      nakshatra(lon),
      nakshatra((lon - 0.1) % 360),
      nakshatra((lon + 0.1) % 360),
    }.toList();
  }
  return {
    for (var h = -12; h <= 12; h++)
      nakshatra(siderischerMond(utc.add(Duration(hours: h)))),
  }.toList();
}

/// The nine rulers in the order of the periods and their years, 120 in all.
const dashaHerrscher = [
  'Ketu',
  'Venus',
  'Sonne',
  'Mond',
  'Mars',
  'Rahu',
  'Jupiter',
  'Saturn',
  'Merkur',
];
const dashaJahre = [7, 20, 6, 10, 7, 18, 16, 19, 17];

class Lebensphase {
  const Lebensphase(this.herrscher, this.von, this.bis);

  /// Index in [dashaHerrscher].
  final int herrscher;
  final DateTime von;
  final DateTime bis;

  String get name => dashaHerrscher[herrscher];

  bool enthaelt(DateTime t) => !t.isBefore(von) && t.isBefore(bis);
}

Duration _jahre(double years) =>
    Duration(minutes: (years * 365.25 * 1440).round());

/// The nine main periods from birth. The first one started before birth: the
/// way of the moon through its mansion says how much of it was already over.
/// Its start is given as the birth.
List<Lebensphase> lebensphasen(DateTime birthUtc) {
  final lon = siderischerMond(birthUtc);
  final first = nakshatra(lon) % 9;
  final done = lon % nakshatraGroesse / nakshatraGroesse;
  final out = <Lebensphase>[];
  var from = birthUtc;
  var to = birthUtc.add(_jahre(dashaJahre[first] * (1 - done)));
  out.add(Lebensphase(first, from, to));
  for (var i = 1; i < 9; i++) {
    final r = (first + i) % 9;
    from = to;
    to = from.add(_jahre(dashaJahre[r].toDouble()));
    out.add(Lebensphase(r, from, to));
  }
  return out;
}

/// The nine parts of a main period. They start with its own ruler and take
/// the same share as in the 120 years.
List<Lebensphase> teilphasen(Lebensphase phase) {
  final years = dashaJahre[phase.herrscher];
  var from = phase.bis.subtract(_jahre(years.toDouble()));
  final out = <Lebensphase>[];
  for (var i = 0; i < 9; i++) {
    final r = (phase.herrscher + i) % 9;
    final to = from.add(_jahre(years * dashaJahre[r] / 120.0));
    if (to.isAfter(phase.von)) {
      out.add(Lebensphase(r, from.isBefore(phase.von) ? phase.von : from, to));
    }
    from = to;
  }
  return out;
}

/// Rulers that are possible at [now] when only the birthday is known.
List<String> moeglicheHerrscher(DateTime noonUtc, DateTime now) {
  final out = <String>{};
  for (var h = -12; h <= 12; h++) {
    for (final p in lebensphasen(noonUtc.add(Duration(hours: h)))) {
      if (p.enthaelt(now)) out.add(p.name);
    }
  }
  return out.toList();
}
