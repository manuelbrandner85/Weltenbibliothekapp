// Shared calculations of the star and moon tools: German grammar for the
// signs, the real constellations for the gardening calendar (Maria Thun),
// the two house methods of the year, where a planet stands today, the
// aspects of a birth chart, the change days of the biorhythm and the
// personal step from today's transits.

import '../jahresherrscher.dart';
import '../jahreshoroskop.dart';
import '../natal_astrology_service.dart';
import '../personal_transits.dart';
import '../spirit_pair.dart' show biorhythmWave;

// ── Grammar ──────────────────────────────────────────────────────────────

const _imZeichen = [
  'im Widder',
  'im Stier',
  'in den Zwillingen',
  'im Krebs',
  'im Löwen',
  'in der Jungfrau',
  'in der Waage',
  'im Skorpion',
  'im Schützen',
  'im Steinbock',
  'im Wassermann',
  'in den Fischen',
];

/// "in der Waage", "im Löwen" for the sign 0..11 (Aries first).
String imZeichen(int zeichen) => _imZeichen[zeichen % 12];

/// The same from a name like "Waage" or "Waage ♎". Unknown names get "in".
String imZeichenName(String name) {
  final i = kZodiacSigns.indexOf(name.trim().split(' ').first);
  return i < 0 ? 'in $name' : _imZeichen[i];
}

// ── Real constellations (Maria Thun) ─────────────────────────────────────

/// Lahiri ayanamsa on 1 January 2000 in degrees.
const double ayanamsaJ2000 = 23.853;

/// Precession: the stars move 50.29 arc seconds a year against the signs.
const double praezessionProJahr = 50.29 / 3600;

/// Distance of the signs from the stars at [utc], in degrees (about 24.2 in
/// 2026).
double ayanamsa(DateTime utc) {
  final jahre =
      (NatalAstrology.julianDayFromUtc(utc.toUtc()) - 2451545.0) / 365.25;
  return ayanamsaJ2000 + jahre * praezessionProJahr;
}

/// Longitude against the stars: tropical minus ayanamsa, 0..360.
double siderischeLaenge(double tropisch, DateTime utc) =>
    (tropisch - ayanamsa(utc)) % 360;

/// Where the moon's path enters each constellation, Aries first, as
/// tropical longitude of the year 2000 (IAU borders of 1930, which follow the
/// stars). The stretch of Ophiuchus is split in half between Scorpio and
/// Sagittarius, because Maria Thun counts twelve constellations.
const thunGrenzenJ2000 = [
  28.7, // Widder
  53.4, // Stier
  90.1, // Zwillinge
  118.3, // Krebs
  138.2, // Löwe
  174.2, // Jungfrau
  217.8, // Waage
  241.1, // Skorpion
  257.0, // Schütze (Mitte des Schlangenträgers)
  299.7, // Steinbock
  327.9, // Wassermann
  351.6, // Fische
];

/// Constellation 0..11 for a longitude against the stars.
int sternbildIndex(double siderisch) {
  final l = (siderisch + ayanamsaJ2000) % 360;
  var index = 11; // Pisces reaches over 0 degrees.
  for (var i = 0; i < 12; i++) {
    if (l >= thunGrenzenJ2000[i]) index = i;
  }
  return index;
}

const thunTypen = ['Frucht-Tag', 'Wurzel-Tag', 'Blüten-Tag', 'Blatt-Tag'];
const thunElemente = ['Wärme', 'Erde', 'Licht', 'Wasser'];

class ThunTag {
  const ThunTag({
    required this.tropisch,
    required this.siderisch,
    required this.ayanamsa,
    required this.sternbild,
  });

  final double tropisch;
  final double siderisch;
  final double ayanamsa;

  /// 0..11, Aries first.
  final int sternbild;

  /// Sign of the same longitude, for the comparison.
  int get zeichen => (tropisch ~/ 30) % 12;
  String get sternbildName => kZodiacSigns[sternbild];
  String get typ => thunTypen[sternbild % 4];
  String get element => thunElemente[sternbild % 4];
  bool get andersAlsZeichen => sternbild != zeichen;

  /// Plain words for the way of calculation.
  String get rechenweg {
    String g(double v) => v.toStringAsFixed(1).replaceAll('.', ',');
    return 'Der Mond steht im Tierkreis bei ${g(tropisch)}°, also '
        '${imZeichen(zeichen)}. Die Tierkreiszeichen sind aber gegen die '
        'Sterne verschoben, heute um ${g(ayanamsa)}° (Ayanamsa nach Lahiri, '
        'jedes Jahr 50 Bogensekunden mehr). ${g(tropisch)}° minus '
        '${g(ayanamsa)}° ergibt ${g(siderisch)}° vor den Sternen. Dort liegt '
        'das Sternbild $sternbildName. Die Sternbilder sind verschieden groß; '
        'wir nehmen ihre Grenzen am Himmel (IAU) und teilen den '
        'Schlangenträger zwischen Skorpion und Schütze. Maria Thuns eigene '
        'Grenzen weichen um wenige Grad ab. An Grenztagen kann ihr Kalender '
        'darum einen anderen Tagestyp zeigen.';
  }
}

/// Day type after Maria Thun from the tropical moon longitude at [utc].
ThunTag thunTag(double tropischeMondlaenge, DateTime utc) {
  final a = ayanamsa(utc);
  final s = (tropischeMondlaenge - a) % 360;
  return ThunTag(
    tropisch: tropischeMondlaenge % 360,
    siderisch: s,
    ayanamsa: a,
    sternbild: sternbildIndex(s),
  );
}

// ── The year: two house methods ──────────────────────────────────────────

class JahrHaeuser {
  const JahrHaeuser({
    required this.sonnenhaus,
    required this.profektion,
    required this.alter,
  });

  /// House of the sun in the yearly horoscope (solar return). Null without
  /// birth time or birth place: then we do not name a house.
  final int? sonnenhaus;

  /// Active house of the lord of the year. It only counts the years of life.
  final int profektion;
  final int alter;

  bool get gleich => sonnenhaus == profektion;

  /// One clear text that explains both houses together.
  String get vergleich {
    final s = sonnenhaus;
    if (s == null) {
      return 'Für das Haus der Sonne in deinem Jahreshoroskop fehlt deine '
          'Geburtszeit oder dein Geburtsort. Darum nennen wir dafür kein Haus. '
          'Das Haus des Jahresherrschers braucht beides nicht: Es zählt nur deine '
          'Lebensjahre und kommt auf das $profektion. Haus.';
    }
    if (s == profektion) {
      return 'Beide alten Wege zeigen auf dasselbe Haus, das $s. Das Thema '
          'ist in diesem Jahr besonders deutlich.';
    }
    return 'Das Jahreshoroskop zeigt, wo die Sonne in deinem neuen Jahr steht: '
        'im $s. Haus. Der Jahresherrscher zählt nur deine Lebensjahre und '
        'kommt auf das $profektion. Haus. Das sind zwei verschiedene alte '
        'Wege, die sich nicht widersprechen: Der eine zeigt, wo in diesem Jahr '
        'Licht ist, der andere, welches Thema an der Reihe ist.';
  }
}

/// Both houses for the year of life that runs at [jetzt].
JahrHaeuser jahrHaeuser({
  required DateTime geburtstag,
  required DateTime geburtUtc,
  required DateTime jetzt,
  required bool zeitBekannt,
  double? latitude,
  double? longitude,
}) {
  final start = laufendeRueckkehr(geburtUtc, jetzt);
  final h = jahreshoroskop(
    moment: start,
    zeitBekannt: zeitBekannt,
    latitude: latitude,
    longitude: longitude,
  );
  final alter = lebensalter(geburtstag, jetzt);
  return JahrHaeuser(
    sonnenhaus: h.sonnenhaus,
    profektion: Profektionsjahr(geburtstag, alter).haus,
    alter: alter,
  );
}

// ── Where a planet stands today ──────────────────────────────────────────

/// Keys of [jahresherrscherNamen] for the planet calculation.
const jahresherrscherSchluessel = [
  'sun',
  'moon',
  'mercury',
  'venus',
  'mars',
  'jupiter',
  'saturn',
];

class HimmelsStand {
  const HimmelsStand({
    required this.laenge,
    required this.ruecklaeufig,
  });

  final double laenge;

  /// Seen from the earth the planet moves backwards (sun and moon never).
  final bool ruecklaeufig;

  int get zeichen => (laenge ~/ 30) % 12;
  double get grad => laenge % 30;
}

/// Position of [planet] (key as in [kPlanetNames]) at [utc].
HimmelsStand himmelsStand(String planet, DateTime utc) {
  final jd = NatalAstrology.julianDayFromUtc(utc.toUtc());
  final jetzt = NatalAstrology.longitudesAtJd(jd)[planet] ?? 0;
  final gestern = NatalAstrology.longitudesAtJd(jd - 1)[planet] ?? jetzt;
  final weg = (jetzt - gestern + 540) % 360 - 180;
  return HimmelsStand(
    laenge: jetzt,
    ruecklaeufig: weg < 0 && planet != 'sun' && planet != 'moon',
  );
}

// ── Aspects of a birth chart ─────────────────────────────────────────────

class AspektArt {
  const AspektArt(this.name, this.winkel, this.orbis, this.erklaerung);
  final String name;
  final int winkel;

  /// Largest allowed distance from the exact angle, in degrees.
  final double orbis;

  /// Plain words for the term, for the word sheet.
  final String erklaerung;
}

/// Same angles and orbs as the lines in the wheel. The first match counts.
const aspektArten = [
  AspektArt(
      'Konjunktion',
      0,
      8,
      'Zwei Planeten stehen fast am selben Ort im Tierkreis. Ihre Kräfte '
          'mischen sich und wirken zusammen.'),
  AspektArt(
      'Opposition',
      180,
      8,
      'Zwei Planeten stehen sich genau gegenüber, einen halben Kreis '
          'auseinander. Wie bei einem Seil, an dem zwei Seiten ziehen: Es '
          'braucht einen Ausgleich.'),
  AspektArt(
      'Trigon',
      120,
      6,
      'Zwei Planeten stehen ein Drittel des Kreises auseinander. Das gilt als '
          'leichter, fließender Winkel: Die beiden Kräfte helfen einander.'),
  AspektArt(
      'Quadrat',
      90,
      6,
      'Zwei Planeten stehen ein Viertel des Kreises auseinander. Das gilt als '
          'Reibung: Beide wollen Verschiedenes. Daraus kann Antrieb werden.'),
  AspektArt(
      'Sextil',
      60,
      4,
      'Zwei Planeten stehen ein Sechstel des Kreises auseinander. Das gilt '
          'als freundliche Chance, die du aktiv nutzen kannst.'),
];

const orbisErklaerung = 'Der Orbis ist der Abstand zum genauen Winkel. Je '
    'kleiner er ist, desto stärker gilt der Aspekt.';

const _themen = {
  'sun': 'dein Wesenskern',
  'moon': 'deine Gefühle',
  'mercury': 'dein Denken und Reden',
  'venus': 'deine Liebe und Freude am Schönen',
  'mars': 'dein Mut und deine Tatkraft',
  'jupiter': 'dein Vertrauen und Wachstum',
  'saturn': 'deine Ordnung und Geduld',
  'uranus': 'dein Wunsch nach Freiheit und Wandel',
  'neptune': 'deine Fantasie und dein Feingefühl',
  'pluto': 'deine Tiefe und Kraft zur Verwandlung',
};

const _themenDativ = {
  'sun': 'deinem Wesenskern',
  'moon': 'deinen Gefühlen',
  'mercury': 'deinem Denken und Reden',
  'venus': 'deiner Liebe und Freude am Schönen',
  'mars': 'deinem Mut und deiner Tatkraft',
  'jupiter': 'deinem Vertrauen und Wachstum',
  'saturn': 'deiner Ordnung und Geduld',
  'uranus': 'deinem Wunsch nach Freiheit und Wandel',
  'neptune': 'deiner Fantasie und deinem Feingefühl',
  'pluto': 'deiner Tiefe und Kraft zur Verwandlung',
};

String _gross(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

class GeburtsAspekt {
  const GeburtsAspekt({
    required this.a,
    required this.b,
    required this.art,
    required this.orbis,
    required this.unsicher,
  });

  /// Planet keys as in [kPlanetNames].
  final String a;
  final String b;
  final AspektArt art;
  final double orbis;

  /// Without a birth time the moon can stand several degrees elsewhere.
  final bool unsicher;

  String get titel =>
      '${kPlanetLabels[a] ?? a} – ${art.name} – ${kPlanetLabels[b] ?? b}';

  String get bedeutung {
    final x = _themen[a] ?? a;
    final y = _themen[b] ?? b;
    return switch (art.winkel) {
      0 => '${_gross(x)} und $y wirken bei dir eng zusammen.',
      120 => '${_gross(x)} und $y helfen einander leicht.',
      60 => '${_gross(x)} und $y unterstützen sich, wenn du etwas dafür tust.',
      90 => 'Zwischen ${_themenDativ[a] ?? a} und ${_themenDativ[b] ?? b} '
          'gibt es Reibung. Daraus kann Antrieb werden.',
      _ => '${_gross(x)} und $y ziehen in verschiedene Richtungen. Es tut dir '
          'gut, beiden Raum zu geben.',
    };
  }
}

/// Angle between two longitudes, 0..180.
double winkelAbstand(double a, double b) {
  final d = (a - b).abs() % 360;
  return d > 180 ? 360 - d : d;
}

/// The aspect between two longitudes, or null. Same order as the wheel.
AspektArt? aspektZwischen(double a, double b) {
  final d = winkelAbstand(a, b);
  for (final art in aspektArten) {
    if ((d - art.winkel).abs() < art.orbis) return art;
  }
  return null;
}

/// All aspects between the planets, the closest first.
List<GeburtsAspekt> geburtsAspekte(Map<String, PlanetPosition> planeten,
    {bool zeitBekannt = true}) {
  final keys = planeten.keys.toList();
  final out = <GeburtsAspekt>[];
  for (var i = 0; i < keys.length; i++) {
    for (var j = i + 1; j < keys.length; j++) {
      final la = planeten[keys[i]]!.longitude;
      final lb = planeten[keys[j]]!.longitude;
      final art = aspektZwischen(la, lb);
      if (art == null) continue;
      out.add(GeburtsAspekt(
        a: keys[i],
        b: keys[j],
        art: art,
        orbis: (winkelAbstand(la, lb) - art.winkel).abs(),
        unsicher: !zeitBekannt && (keys[i] == 'moon' || keys[j] == 'moon'),
      ));
    }
  }
  out.sort((x, y) => x.orbis.compareTo(y.orbis));
  return out;
}

// ── Biorhythm change days ────────────────────────────────────────────────

class Wechseltag {
  const Wechseltag(this.tag, this.perioden);

  /// Calendar day (local midnight).
  final DateTime tag;

  /// Lengths of the waves that change on this day: 23, 28 or 33.
  final List<int> perioden;

  bool get doppelt => perioden.length > 1;
}

/// Days within [tage] after [von] on which a wave crosses the middle line,
/// between stark and ruhig. Several waves on one day come together.
List<Wechseltag> wechseltage(DateTime geburt, DateTime von,
    {int tage = 30, List<int> perioden = const [23, 28, 33]}) {
  // Side of the middle line: 1 above, -1 below, 0 exactly on it. A day
  // exactly on the line is the change day itself (e.g. day 14 of 28).
  int seite(double v) => v.abs() < 1e-9 ? 0 : (v > 0 ? 1 : -1);
  final out = <Wechseltag>[];
  for (var d = 1; d <= tage; d++) {
    final tag = DateTime(von.year, von.month, von.day + d);
    final davor = DateTime(von.year, von.month, von.day + d - 1);
    final wechsel = <int>[];
    for (final p in perioden) {
      final jetzt = seite(biorhythmWave(geburt, p, tag));
      final vorher = seite(biorhythmWave(geburt, p, davor));
      if (jetzt == 0 || (vorher != 0 && vorher != jetzt)) wechsel.add(p);
    }
    if (wechsel.isNotEmpty) out.add(Wechseltag(tag, wechsel));
  }
  return out;
}

// ── Personal step from today's transits ──────────────────────────────────

/// The step that belongs to the strongest transit to the own birth chart, or
/// null without transits.
String? transitSchritt(List<PersonalTransit> list) {
  if (list.isEmpty) return null;
  final t = list.first;
  return 'Heute gilt für dich: ${t.title}. ${t.step}';
}
