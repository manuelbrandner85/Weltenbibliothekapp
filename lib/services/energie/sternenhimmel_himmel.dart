// The whole sky for one moment and one place, as directions ready to draw.
//
// Stars, colours and figures: Yale Bright Star Catalogue and d3-celestial,
// already in the app for "Der Himmel der Ahnen"; sun, moon and planets from
// sternenhimmel_planeten.dart.

import 'dart:math' as math;

import '../../data/ursprung/vergessen/urhimmel_orte.dart';
import '../../data/ursprung/vergessen/urhimmel_rechnung.dart';
import '../himmel_jetzt.dart';
import '../natal_astrology_service.dart';
import 'sternenhimmel_lage.dart';
import 'sternenhimmel_planeten.dart';

const double _rad = math.pi / 180;

/// A star ready to draw.
class HimmelsStern {
  const HimmelsStern(this.nr, this.richtung, this.groesse, this.farbe);

  final int nr;
  final Richtung richtung;

  /// Magnitude: the smaller, the brighter.
  final double groesse;

  /// ARGB.
  final int farbe;
}

/// Sun, moon or planet.
class HimmelsKoerper {
  const HimmelsKoerper(this.schluessel, this.richtung);

  /// 'sun', 'moon', 'venus' …
  final String schluessel;
  final Richtung richtung;

  String get name => himmelsKoerper[schluessel]!;
  double get hoehe => hoeheAzimut(richtung).$1;
}

class Himmel {
  Himmel._(this.utc, this.breite, this.laenge, this.sterne, this.koerper,
      this._matrix, this._sternzeit);

  factory Himmel(DateTime zeit, double breite, double laenge) {
    final utc = zeit.toUtc();
    final jd = NatalAstrology.julianDayFromUtc(utc);
    final sternzeit = sternzeitGreenwich(jd) + laenge;
    final jahr = 2000 + (jd - 2451545.0) / 365.25;
    final m = praezession(jahr);
    final sterne = [
      for (final s in urhimmelSterne)
        HimmelsStern(
            s.nr,
            _zumOrt(s.richtung(jahr, m), breite, sternzeit),
            s.groesse,
            sternFarbe(s.farbe)),
    ];
    final koerper = <HimmelsKoerper>[];
    alleOrte(utc).forEach((k, o) {
      if (k == 'pluto') return; // far too faint
      final d = _zumOrt(_vektor(o.$1, o.$2), breite, sternzeit);
      koerper.add(HimmelsKoerper(k, k == 'moon' ? _mondParallaxe(d) : d));
    });
    return Himmel._(utc, breite, laenge, sterne, koerper, m, sternzeit);
  }

  final DateTime utc;
  final double breite;
  final double laenge;
  final List<HimmelsStern> sterne;
  final List<HimmelsKoerper> koerper;
  final List<Richtung> _matrix;
  final double _sternzeit;

  late final Map<int, HimmelsStern> sternNr = {
    for (final s in sterne) s.nr: s,
  };

  HimmelsKoerper koerperMit(String schluessel) =>
      koerper.firstWhere((k) => k.schluessel == schluessel);

  /// Height of the sun, for day, dusk and night.
  double get sonnenHoehe => koerperMit('sun').hoehe;

  /// Direction of a point given in galactic coordinates.
  Richtung milchstrasse(double l, double b) {
    final v = galaktisch(l, b);
    return _zumOrt([for (final z in _matrix) punkt(z, v)], breite, _sternzeit);
  }

  /// Middle of a figure, null if it is unknown.
  Richtung? mitte(String kurz) {
    final linien = urhimmelFiguren[kurz];
    if (linien == null) return null;
    final summe = [0.0, 0.0, 0.0];
    for (final nr in {for (final l in linien) ...l}) {
      final s = sternNr[nr];
      if (s == null) continue;
      for (var i = 0; i < 3; i++) {
        summe[i] += s.richtung[i];
      }
    }
    return einheit(summe);
  }

  /// Figures of which most stars stand above the horizon, highest first.
  List<String> sichtbareBilder() {
    final hoehen = <String, double>{};
    for (final kurz in urBildNamen.keys) {
      final linien = urhimmelFiguren[kurz];
      final m = mitte(kurz);
      if (linien == null || m == null) continue;
      final nr = {for (final l in linien) ...l};
      final oben =
          nr.where((n) => (sternNr[n]?.richtung[2] ?? -1) > 0.05).length;
      if (oben >= nr.length * 0.7) hoehen[kurz] = m[2];
    }
    return hoehen.keys.toList()
      ..sort((a, b) => hoehen[b]!.compareTo(hoehen[a]!));
  }
}

Richtung _vektor(double ra, double de) => [
      math.cos(de * _rad) * math.cos(ra * _rad),
      math.cos(de * _rad) * math.sin(ra * _rad),
      math.sin(de * _rad),
    ];

Richtung _zumOrt(Richtung aequator, double breite, double sternzeit) {
  final h = horizont(aequator, breite, sternzeit % 360);
  return richtungAus(h[0], h[1]);
}

/// The moon is so near that it stands up to one degree lower for us than for
/// the middle of the earth.
Richtung _mondParallaxe(Richtung d) {
  final (h, a) = hoeheAzimut(d);
  return richtungAus(h - 0.95 * math.cos(h * _rad), a);
}

/// What a tap on the sky found.
class HimmelsTreffer {
  const HimmelsTreffer.stern(int this.nr)
      : bild = null,
        koerper = null;
  const HimmelsTreffer.bild(String this.bild)
      : nr = null,
        koerper = null;
  const HimmelsTreffer.koerper(String this.koerper)
      : nr = null,
        bild = null;

  final int? nr;
  final String? bild;
  final String? koerper;
}

/// What lies nearest to the direction [d]: first sun, moon and planets, then
/// the named stars, then the figure whose star is closest. [naehe] is the
/// reach of a finger in degrees.
HimmelsTreffer? himmelsTreffer(Himmel h, Richtung d, double naehe) {
  double winkel(Richtung r) =>
      math.acos(punkt(d, r).clamp(-1.0, 1.0)) / _rad;
  String? naechster;
  var bester = naehe * 1.3;
  for (final k in h.koerper) {
    if (k.schluessel == 'neptune' || k.schluessel == 'uranus') continue;
    final w = winkel(k.richtung);
    if (w < bester) {
      bester = w;
      naechster = k.schluessel;
    }
  }
  if (naechster != null) return HimmelsTreffer.koerper(naechster);
  int? stern;
  bester = naehe;
  for (final nr in urSternNamen.keys) {
    final s = h.sternNr[nr];
    if (s == null) continue;
    final w = winkel(s.richtung);
    if (w < bester) {
      bester = w;
      stern = nr;
    }
  }
  if (stern != null) return HimmelsTreffer.stern(stern);
  String? bild;
  bester = math.max(naehe * 1.6, 5);
  for (final kurz in urBildNamen.keys) {
    for (final l in urhimmelFiguren[kurz] ?? const <List<int>>[]) {
      for (final nr in l) {
        final s = h.sternNr[nr];
        if (s == null) continue;
        final w = winkel(s.richtung);
        if (w < bester) {
          bester = w;
          bild = kurz;
        }
      }
    }
    final m = h.mitte(kurz);
    if (m != null && winkel(m) < bester) {
      bester = winkel(m);
      bild = kurz;
    }
  }
  return bild == null ? null : HimmelsTreffer.bild(bild);
}
