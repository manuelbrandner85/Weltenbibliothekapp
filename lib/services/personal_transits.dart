// Personal horoscope: what the moving planets do to the own birth chart today.

import '../data/transit_interpretations.dart';
import '../models/energie_profile.dart';
import 'moon_calculator.dart' show julianDayFromUtc, utcFromJulianDay;
import 'natal_astrology_service.dart';
import 'timezone_helper.dart';

/// How a moving planet is judged: weight, orb in degrees, days between samples.
class _Mover {
  const _Mover(this.weight, this.orb, this.step, this.theme);
  final double weight;
  final double orb;
  final double step;

  /// Plural, start of a sentence.
  final String theme;
}

const _movers = {
  'sun': _Mover(4, 2, 1, 'Licht und Aufmerksamkeit'),
  'moon': _Mover(1, 3, 0.1, 'Stimmungen und Gefühle'),
  'mercury': _Mover(3, 2, 1, 'Gespräche und Gedanken'),
  'venus': _Mover(3, 2, 1, 'Nähe und Freude am Schönen'),
  'mars': _Mover(5, 2, 1, 'Mut und Ungeduld'),
  'jupiter': _Mover(8, 1.5, 3, 'Vertrauen und Wachstum'),
  'saturn': _Mover(9, 1.5, 3, 'Ordnung und Geduld'),
  'uranus': _Mover(10, 1, 6, 'Wandel und neue Ideen'),
  'neptune': _Mover(10, 1, 6, 'Fantasie und Feingefühl'),
  'pluto': _Mover(10, 1, 6, 'Tiefe und Veränderung'),
};

/// A point of the birth chart. [name] and [area] are in the accusative.
class _Point {
  const _Point(this.weight, this.name, this.area, this.easy, this.hard);
  final double weight;
  final String name;
  final String area;

  /// Small step for a supporting and for a demanding influence.
  final String easy;
  final String hard;
}

const _points = {
  'sun': _Point(
    1,
    'deine Sonne',
    'dein Selbstbild und deine Lebenskraft',
    'Tu heute eine Sache, bei der du dich ganz wie du selbst fühlst.',
    'Sag heute eine Sache ab, die dir gerade zu viel ist.',
  ),
  'moon': _Point(
    1,
    'deinen Mond',
    'deine Gefühle und deinen Wunsch nach Geborgenheit',
    'Koch dir heute etwas, das du schon als Kind gern gegessen hast.',
    'Schreib in einem Satz auf, wie du dich gerade fühlst.',
  ),
  'ascendant': _Point(
    1,
    'deinen Aszendenten',
    'dein Auftreten und deine Wirkung auf andere',
    'Zieh heute etwas an, in dem du dich richtig wohlfühlst.',
    'Atme heute einmal ruhig aus, bevor du zu anderen Menschen gehst.',
  ),
  'mercury': _Point(
    0.8,
    'deinen Merkur',
    'dein Denken und deine Worte',
    'Ruf heute jemanden an, mit dem du gern redest.',
    'Lies deine nächste wichtige Nachricht noch einmal durch, bevor du sie abschickst.',
  ),
  'venus': _Point(
    0.8,
    'deine Venus',
    'deine Beziehungen und deinen Geschmack',
    'Mach heute jemandem ein ehrliches Kompliment.',
    'Frag heute einen Menschen, der dir wichtig ist: Was brauchst du gerade von mir?',
  ),
  'mars': _Point(
    0.8,
    'deinen Mars',
    'deine Tatkraft und deinen Willen',
    'Fang heute mit der Aufgabe an, die du am längsten aufschiebst. Zehn Minuten reichen.',
    'Geh zehn Minuten spazieren, bevor du auf etwas antwortest, das dich ärgert.',
  ),
  'jupiter': _Point(
    0.6,
    'deinen Jupiter',
    'deine Zuversicht und deine Ziele',
    'Schreib ein Ziel auf und dazu den kleinsten ersten Schritt.',
    'Such dir heute eine einzige Sache aus und lass den Rest bis morgen liegen.',
  ),
  'saturn': _Point(
    0.6,
    'deinen Saturn',
    'deine Pflichten und deine Grenzen',
    'Räum heute eine Schublade oder einen Ordner auf.',
    'Erledige heute eine kleine Pflicht ganz und mach danach eine Pause.',
  ),
  'uranus': _Point(
    0.35,
    'deinen Uranus',
    'deinen Wunsch nach Freiheit',
    'Geh heute einen Weg, den du sonst nie gehst.',
    'Mach heute eine kleine Gewohnheit anders, nur für diesen Tag.',
  ),
  'neptune': _Point(
    0.35,
    'deinen Neptun',
    'deine Träume und dein Mitgefühl',
    'Hör heute ein Lied mit geschlossenen Augen, ohne nebenbei etwas zu tun.',
    'Leg heute Abend das Handy eine halbe Stunde früher weg.',
  ),
  'pluto': _Point(
    0.35,
    'deinen Pluto',
    'deine Kraft zum Loslassen und Neuanfangen',
    'Gib heute eine Sache weg, die du nicht mehr brauchst.',
    'Schreib auf, was du gerade nicht ändern kannst. Dann leg den Zettel weg.',
  ),
};

class _Aspect {
  const _Aspect(this.key, this.name, this.verb, this.after, this.more);
  final String key;
  final String name;

  /// "Saturn [verb] deine Sonne [after]."
  final String verb;
  final String after;
  final String more;
}

const _aspects = {
  0: _Aspect('conj', 'Konjunktion', 'trifft', '',
      'Das Thema steht jetzt im Vordergrund. Schau, was neu beginnen will.'),
  60: _Aspect('sextile', 'Sextil', 'unterstützt', '',
      'Es kommt nicht von allein, aber ein kleiner Schritt reicht.'),
  90: _Aspect('square', 'Quadrat', 'fordert', ' heraus',
      'Das kann anstrengend sein. Nimm dir Zeit, dann siehst du, was du ändern kannst.'),
  120: _Aspect('trine', 'Trigon', 'stärkt', '',
      'Vieles geht leichter als sonst. Nutze es für etwas, das dir wichtig ist.'),
  180: _Aspect('opp', 'Opposition', 'spiegelt', '',
      'Oft kommt das Thema über andere Menschen zu dir. Hör zu und bleib dabei bei dir.'),
};

const _pluralVerb = {
  0: 'berühren',
  60: 'unterstützen',
  90: 'fordern',
  120: 'stärken',
  180: 'spiegeln',
};

const _months = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', //
  'August', 'September', 'Oktober', 'November', 'Dezember',
];

class PersonalTransit {
  const PersonalTransit({
    required this.planet,
    required this.point,
    required this.angle,
    required this.strongest,
    required this.until,
  });

  /// Moving planet and point of the birth chart, keys as in [kPlanetNames]
  /// plus 'ascendant'.
  final String planet;
  final String point;

  /// 0, 60, 90, 120 or 180 degrees.
  final int angle;

  /// Local time of the exact angle (or the closest approach).
  final DateTime strongest;

  /// Local time at which the influence ends.
  final DateTime until;

  String get aspectName => _aspects[angle]!.name;

  bool get demanding =>
      angle == 90 ||
      angle == 180 ||
      (angle == 0 &&
          const {'mars', 'saturn', 'uranus', 'pluto'}.contains(planet));

  String get title {
    final a = _aspects[angle]!;
    final who = switch (planet) {
      'sun' => 'Die Sonne',
      'moon' => 'Der Mond',
      _ => kPlanetLabels[planet]!,
    };
    return '$who ${a.verb} ${_points[point]!.name}${a.after}';
  }

  String get text {
    final a = _aspects[angle]!;
    final ready = transitInterpretations['$planet-${a.key}-$point'];
    if (ready != null) return ready.body;
    return '${_movers[planet]!.theme} ${_pluralVerb[angle]} gerade '
        '${_points[point]!.area}${a.after}. ${a.more}';
  }

  String get step => demanding ? _points[point]!.hard : _points[point]!.easy;

  /// "Am stärksten am 12. Dezember, spürbar bis 3. Januar 2027."
  String when(DateTime now) {
    int day(DateTime d) =>
        DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch;
    String date(DateTime d) => '${d.day}. ${_months[d.month - 1]}'
        '${d.year == now.year ? '' : ' ${d.year}'}';
    final today = day(now);
    final peak = day(strongest) == today
        ? 'Heute am stärksten'
        : day(strongest) > today
            ? 'Am stärksten am ${date(strongest)}'
            : 'War am ${date(strongest)} am stärksten';
    final end = day(until) <= today ? 'nur noch heute' : 'bis ${date(until)}';
    return '$peak, spürbar $end.';
  }
}

/// Difference of two angles, -180 to 180 degrees.
double _turn(double from, double to) => (to - from + 540) % 360 - 180;

/// Last moment between [a] and [b] at which [holds] is still true.
double _lastMoment(double a, double b, bool Function(double) holds) {
  for (var i = 0; i < 14; i++) {
    final middle = (a + b) / 2;
    if (holds(middle)) {
      a = middle;
    } else {
      b = middle;
    }
  }
  return a;
}

class _Hit {
  const _Hit(this.planet, this.point, this.angle, this.target, this.score);
  final String planet;
  final String point;
  final int angle;

  /// Longitude at which the angle is exact.
  final double target;
  final double score;
}

PersonalTransit _measure(_Hit hit, double jd, double orb) {
  final step = _movers[hit.planet]!.step;
  double off(double t) =>
      _turn(hit.target, NatalAstrology.longitudesAtJd(t)[hit.planet]!);

  final start = off(jd);
  var closest = jd;
  var least = start.abs();
  double? exact;

  double walk(int direction) {
    var t = jd;
    var o = start;
    for (var i = 0; i < 400; i++) {
      final next = t + direction * step;
      final n = off(next);
      if (exact == null && o * n <= 0 && (o - n).abs() < 90) {
        exact = _lastMoment(t, next, (x) => off(x) * n <= 0);
      }
      if (n.abs() > orb) {
        return _lastMoment(t, next, (x) => off(x).abs() <= orb);
      }
      if (n.abs() < least) {
        least = n.abs();
        closest = next;
      }
      t = next;
      o = n;
    }
    return t;
  }

  // Forward first: an exact moment that is still ahead counts more.
  final until = walk(1);
  if (exact == null) walk(-1);
  return PersonalTransit(
    planet: hit.planet,
    point: hit.point,
    angle: hit.angle,
    strongest: utcFromJulianDay(exact ?? closest).toLocal(),
    until: utcFromJulianDay(until).toLocal(),
  );
}

/// The three strongest influences of the day, never fewer. Without a birth
/// time the moon and the ascendant of the birth chart are left out.
List<PersonalTransit> personalTransits({
  required DateTime birthUtc,
  required bool timeKnown,
  double? latitude,
  double? longitude,
  required DateTime now,
}) {
  final chart = NatalAstrology.compute(
    birthDateUtc: birthUtc,
    latitude: latitude,
    longitude: longitude,
  );
  final natal = {
    for (final e in chart.planets.entries)
      if (timeKnown || e.key != 'moon') e.key: e.value.longitude,
    if (timeKnown && chart.ascendant != null)
      'ascendant': chart.ascendant!.longitude,
  };
  // Noon, so the list stays the same all day.
  final jd = julianDayFromUtc(DateTime(now.year, now.month, now.day, 12));
  final sky = NatalAstrology.longitudesAtJd(jd);

  // On a quiet day wider angles count too.
  for (var wider = 1;; wider++) {
    final hits = <_Hit>[];
    _movers.forEach((planet, mover) {
      natal.forEach((point, at) {
        for (final angle in _aspects.keys) {
          for (final target in {at + angle, at - angle}) {
            final off = _turn(target, sky[planet]!).abs();
            final orb = mover.orb * wider;
            if (off > orb) continue;
            hits.add(_Hit(
              planet,
              point,
              angle,
              target,
              mover.weight *
                  _points[point]!.weight *
                  (angle == 60 ? 0.8 : 1) *
                  (1 - 0.7 * off / orb),
            ));
          }
        }
      });
    });
    hits.sort((a, b) => b.score.compareTo(a.score));
    final best = <_Hit>[];
    for (final h in hits) {
      if (best.length < 3 &&
          best.every((b) => b.planet != h.planet && b.point != h.point)) {
        best.add(h);
      }
    }
    if (best.length == 3) {
      return [
        for (final h in best) _measure(h, jd, _movers[h.planet]!.orb * wider),
      ];
    }
  }
}

bool birthTimeKnown(EnergieProfile p) =>
    !p.birthTimeUnknown && (p.birthTime?.contains(':') ?? false);

/// Birth date and time as on the clock at the birth place, noon without time.
DateTime birthLocal(EnergieProfile p) {
  final parts = birthTimeKnown(p) ? p.birthTime!.split(':') : const ['12', '0'];
  final d = p.birthDate;
  return DateTime(d.year, d.month, d.day, int.tryParse(parts[0]) ?? 12,
      int.tryParse(parts[1]) ?? 0);
}

/// Null without a birth date.
List<PersonalTransit>? transitsForProfile(
    EnergieProfile? profile, DateTime now) {
  final p = profile?.forCalculation;
  if (p == null) return null;
  return personalTransits(
    birthUtc: TimezoneHelper.birthMomentUtc(
      local: birthLocal(p),
      latitude: p.birthLatitude,
      longitude: p.birthLongitude,
      storedOffsetHours: p.timezoneOffsetHours,
    ),
    timeKnown: birthTimeKnown(p),
    latitude: p.birthLatitude,
    longitude: p.birthLongitude,
    now: now,
  );
}

/// Text of the result card below the three influences.
String transitMeaning(List<PersonalTransit> list) {
  final hard = list.where((t) => t.demanding).length;
  final mood = switch (hard) {
    0 => 'Alle drei Einflüsse stärken dich gerade.',
    1 => 'Zwei Einflüsse stärken dich, einer fordert dich heraus.',
    2 => 'Zwei Einflüsse fordern dich heraus, einer stärkt dich.',
    _ => 'Heute ist einiges in Bewegung. Geh es ruhig an.',
  };
  return '$mood Am wichtigsten ist: ${list.first.title}. '
      'Nimm es als Anregung, nicht als Vorhersage.';
}

bool transitsDemanding(List<PersonalTransit> list) =>
    list.where((t) => t.demanding).length > 1;

String transitStep(List<PersonalTransit> list) => transitsDemanding(list)
    ? 'Halte dir heute eine Viertelstunde ohne Termine und ohne Handy frei.'
    : 'Such dir eine Sache aus, die dir wichtig ist, und gib ihr heute eine feste Uhrzeit.';
