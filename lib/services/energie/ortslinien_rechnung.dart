// Lines on the world map where a planet stood on the horizon or on the
// meridian at the moment of birth, after the method Astro*Carto*Graphy of Jim
// Lewis (https://en.wikipedia.org/wiki/Jim_Lewis_(astrologer)).

import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../himmel_jetzt.dart';
import '../natal_astrology_service.dart';
import 'sternenhimmel_planeten.dart';

const double _rad = math.pi / 180;
const double _erdradius = 6371.0088;

/// Farthest line that is told about for a place, in kilometres. Chosen for
/// this app, there is no fixed rule.
const double ortslinienNah = 800;

/// What the planet did there at the birth.
enum Achse {
  mc('MC', 'stand am höchsten'),
  ic('IC', 'stand am tiefsten, unter der Erde'),
  ac('AC', 'ging gerade auf'),
  dc('DC', 'ging gerade unter');

  const Achse(this.kurz, this.text);
  final String kurz;
  final String text;
}

class Ortslinie {
  const Ortslinie(this.planet, this.achse, this.teile);

  /// 'sun' … 'pluto'.
  final String planet;
  final Achse achse;

  /// Pieces of the line as (latitude, longitude); a piece ends at the edge of
  /// the map.
  final List<List<(double, double)>> teile;

  String get name => '${himmelsKoerper[planet]} ${achse.kurz}';
  String get id => '$planet.${achse.name}';
}

double _lng(double x) => (x + 540) % 360 - 180;

/// All 40 lines for the moment [utc].
List<Ortslinie> ortslinien(DateTime utc) {
  final jd = NatalAstrology.julianDayFromUtc(utc);
  final sternzeit = sternzeitGreenwich(jd);
  final linien = <Ortslinie>[];
  alleOrte(utc).forEach((planet, ort) {
    final (ra, de) = ort;
    final mc = _lng(ra - sternzeit);
    for (final (achse, lng) in [
      (Achse.mc, mc),
      (Achse.ic, _lng(mc + 180)),
    ]) {
      linien.add(Ortslinie(planet, achse, [
        [for (var b = -80.0; b <= 80; b += 2) (b, lng)],
      ]));
    }
    // Nearer to the pole the planet neither rises nor sets on that day.
    final grenze = math.min(80.0, 89.999 - de.abs());
    final auf = <(double, double)>[];
    final unter = <(double, double)>[];
    for (var b = -grenze;; b = math.min(b + 1, grenze)) {
      final cosH = -math.tan(b * _rad) * math.tan(de * _rad);
      final h = math.acos(cosH.clamp(-1.0, 1.0)) / _rad;
      auf.add((b, _lng(mc - h)));
      unter.add((b, _lng(mc + h)));
      if (b >= grenze) break;
    }
    linien
      ..add(Ortslinie(planet, Achse.ac, _teilen(auf)))
      ..add(Ortslinie(planet, Achse.dc, _teilen(unter)));
  });
  return linien;
}

/// Cuts the line where it leaves the map on one side and comes in on the
/// other.
List<List<(double, double)>> _teilen(List<(double, double)> punkte) {
  final teile = <List<(double, double)>>[];
  var teil = <(double, double)>[punkte.first];
  for (var i = 1; i < punkte.length; i++) {
    final (b0, l0) = punkte[i - 1];
    final (b1, l1) = punkte[i];
    if ((l1 - l0).abs() > 180) {
      final rand = l0 > 0 ? 180.0 : -180.0;
      final weit = l1 + (l0 > 0 ? 360 : -360) - l0;
      final b = weit == 0 ? b0 : b0 + (b1 - b0) * (rand - l0) / weit;
      teil.add((b, rand));
      teile.add(teil);
      teil = [(b, -rand)];
    }
    teil.add((b1, l1));
  }
  teile.add(teil);
  return teile;
}

/// Way over the surface of the earth in kilometres.
double entfernungKm(double b0, double l0, double b1, double l1) {
  final s = math.pow(math.sin((b1 - b0) * _rad / 2), 2) +
      math.cos(b0 * _rad) *
          math.cos(b1 * _rad) *
          math.pow(math.sin((l1 - l0) * _rad / 2), 2);
  return 2 * _erdradius * math.asin(math.sqrt(s.clamp(0.0, 1.0)));
}

/// Shortest way from a place to the line in kilometres.
double abstandKm(Ortslinie linie, double breite, double laenge) {
  var bester = double.infinity;
  final c = math.cos(breite * _rad);
  for (final teil in linie.teile) {
    for (var i = 1; i < teil.length; i++) {
      final (b0, l0) = teil[i - 1];
      final (b1, l1) = teil[i];
      final x0 = _lng(l0 - laenge) * c;
      final x1 = x0 + (l1 - l0) * c;
      final y0 = b0 - breite;
      final y1 = b1 - breite;
      final dx = x1 - x0;
      final dy = y1 - y0;
      final q = dx * dx + dy * dy;
      final t = q == 0 ? 0.0 : (-(x0 * dx + y0 * dy) / q).clamp(0.0, 1.0);
      final km = entfernungKm(
          breite, laenge, b0 + t * (b1 - b0), l0 + t * (l1 - l0));
      if (km < bester) bester = km;
    }
  }
  return bester;
}

class NaheLinie {
  const NaheLinie(this.linie, this.km);
  final Ortslinie linie;
  final double km;
}

/// The lines around a place, nearest first.
List<NaheLinie> naheLinien(
    List<Ortslinie> linien, double breite, double laenge,
    {double bis = ortslinienNah}) {
  final nah = [
    for (final l in linien) NaheLinie(l, abstandKm(l, breite, laenge)),
  ]..sort((a, b) => a.km.compareTo(b.km));
  return [
    for (final n in nah)
      if (n.km <= bis) n,
  ];
}

/// "gleich hier", "etwa 120 km entfernt".
String entfernungText(double km) {
  if (km < 25) return 'genau hier';
  final r = km < 100 ? (km / 5).round() * 5 : (km / 10).round() * 10;
  return 'etwa $r km entfernt';
}

/// A place the person wants to look at again.
class LinienOrt {
  const LinienOrt(this.name, this.lat, this.lng);

  final String name;
  final double lat;
  final double lng;
}

/// Own places, only on the phone.
class OrtslinienSpeicher {
  OrtslinienSpeicher._();

  static const _schluessel = 'energie_ortslinien_orte_v1';

  static Future<List<LinienOrt>> laden() async {
    final p = await SharedPreferences.getInstance();
    return lesen(p.getString(_schluessel));
  }

  static List<LinienOrt> lesen(String? roh) {
    if (roh == null) return [];
    try {
      final liste = jsonDecode(roh);
      if (liste is! List) return [];
      final orte = <LinienOrt>[];
      for (final j in liste) {
        if (j is! Map) continue;
        final lat = j['lat'];
        final lng = j['lng'];
        if (lat is! num || lng is! num) continue;
        orte.add(LinienOrt('${j['name']}', lat.toDouble(), lng.toDouble()));
      }
      return orte;
    } on FormatException {
      return [];
    }
  }

  static Future<List<LinienOrt>> dazu(LinienOrt o) async {
    final alle = [
      for (final a in await laden())
        if (a.name != o.name) a,
      o,
    ];
    await _schreiben(alle);
    return alle;
  }

  static Future<List<LinienOrt>> weg(LinienOrt o) async {
    final alle = [
      for (final a in await laden())
        if (a.name != o.name) a,
    ];
    await _schreiben(alle);
    return alle;
  }

  static Future<void> _schreiben(List<LinienOrt> alle) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _schluessel,
        jsonEncode([
          for (final o in alle) {'name': o.name, 'lat': o.lat, 'lng': o.lng},
        ]));
  }
}
