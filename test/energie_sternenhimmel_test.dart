import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/energie/sternenhimmel_sagen.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/urhimmel_orte.dart';
import 'package:weltenbibliothek/services/energie/sternenhimmel_himmel.dart';
import 'package:weltenbibliothek/services/energie/sternenhimmel_lage.dart';
import 'package:weltenbibliothek/services/energie/sternenhimmel_planeten.dart';

double _winkel(Richtung a, Richtung b) =>
    math.acos(punkt(a, b).clamp(-1.0, 1.0)) * 180 / math.pi;

/// Angle between two places on the equator, in degrees.
double _abstand((double, double) a, (double, double) b) {
  const r = math.pi / 180;
  Richtung v((double, double) p) => [
        math.cos(p.$2 * r) * math.cos(p.$1 * r),
        math.cos(p.$2 * r) * math.sin(p.$1 * r),
        math.sin(p.$2 * r),
      ];
  return _winkel(v(a), v(b));
}

void main() {
  test('sun, moon and planets match JPL Horizons', () {
    // Apparent places of date from https://ssd.jpl.nasa.gov/horizons/
    const soll = {
      'sun': (269.59144, -23.43689),
      'moon': (49.78688, 23.60205),
      'mercury': (262.67474, -24.09659),
      'venus': (221.98053, -12.86870),
      'mars': (160.86357, 11.24151),
      'jupiter': (149.43450, 13.37676),
      'saturn': (8.36327, 0.88783),
      'uranus': (60.62002, 20.54873),
      'neptune': (2.04992, -0.62068),
      'pluto': (307.46880, -23.37178),
    };
    final ist = alleOrte(DateTime.utc(2026, 12, 21, 12));
    expect(ist.keys.toSet(), soll.keys.toSet());
    soll.forEach((k, v) {
      expect(_abstand(ist[k]!, v), lessThan(0.35), reason: k);
    });

    const geburt = {
      'sun': (83.62726, 23.31281),
      'moon': (345.55778, -2.75840),
      'mars': (10.94164, 2.54824),
      'saturn': (295.89721, -21.19074),
      'pluto': (227.49973, -1.25237),
    };
    final damals = alleOrte(DateTime.utc(1990, 6, 15, 12, 30));
    geburt.forEach((k, v) {
      expect(_abstand(damals[k]!, v), lessThan(0.35), reason: k);
    });
  });

  test('stars stand where they belong', () {
    final h = Himmel(DateTime.utc(2026, 12, 21, 22), 52.52, 13.405);
    // The pole star: due north, as high as the latitude.
    final (hoehe, azimut) = hoeheAzimut(h.sternNr[424]!.richtung);
    expect(hoehe, closeTo(52.5, 0.8));
    expect(azimut < 2 || azimut > 358, isTrue);
    // Orion stands in the south before midnight in December. Its middle lies
    // about 6 degrees north of the equator, so 37.5 + 6 degrees high here.
    final orion = hoeheAzimut(h.mitte('Ori')!);
    expect(orion.$1, closeTo(43.5, 2));
    expect(orion.$2, closeTo(170, 30));
    expect(h.sichtbareBilder(), contains('Ori'));
    expect(h.sichtbareBilder(), isNot(contains('Cru')));
    expect(h.sonnenHoehe, lessThan(-40));
  });

  test('galactic centre and pole', () {
    // J2000: centre 266.405, -28.936; north pole 192.859, 27.128.
    (double, double) ort(Richtung v) => (
          math.atan2(v[1], v[0]) * 180 / math.pi % 360,
          math.asin(v[2]) * 180 / math.pi,
        );
    expect(_abstand(ort(galaktisch(0, 0)), (266.405, -28.936)), lessThan(0.01));
    expect(_abstand(ort(galaktisch(0, 90)), (192.859, 27.128)), lessThan(0.01));
  });

  test('magnetic declination matches the test values of NOAA', () {
    expect(missweisung(80, 0, 2025), closeTo(1.28, 0.02));
    expect(missweisung(0, 120, 2025), closeTo(-0.16, 0.02));
    expect(missweisung(-80, 240, 2025), closeTo(68.78, 0.02));
    expect(missweisung(80, 0, 2027.5), closeTo(2.59, 0.02));
    expect(missweisung(-80, 240, 2027.5), closeTo(68.49, 0.02));
  });

  group('attitude of the phone', () {
    // Field in Germany: north and steeply down. ENU.
    const feld = [0.0, 20.0, -44.0];

    /// What the sensors show for a phone with these axes at the place.
    Blick? aus(Richtung x, Richtung y, Richtung z) => blickAusSensoren([
          for (final a in [x, y, z]) 9.81 * a[2],
        ], [
          for (final a in [x, y, z]) punkt(a, feld),
        ]);

    test('upright, back of the phone to the north', () {
      final b = aus([1, 0, 0], [0, 0, 1], [0, -1, 0])!;
      expect(_winkel(b.vorn, richtungAus(0, 0)), lessThan(0.01));
      expect(_winkel(b.oben, [0, 0, 1]), lessThan(0.01));
      expect(_winkel(b.rechts, [1, 0, 0]), lessThan(0.01));
    });

    test('flat on the table looks at the ground', () {
      final b = aus([1, 0, 0], [0, 1, 0], [0, 0, 1])!;
      expect(b.vorn[2], closeTo(-1, 1e-6));
    });

    test('tilted to the south-east sky', () {
      final soll = Blick.nach(40, 135);
      final b = aus(soll.rechts, soll.oben, [for (final v in soll.vorn) -v])!;
      final (h, a) = hoeheAzimut(b.vorn);
      expect(h, closeTo(40, 0.01));
      expect(a, closeTo(135, 0.01));
      expect(hoeheAzimut(b.gedreht(5).vorn).$2, closeTo(140, 0.01));
    });

    test('no answer without gravity', () {
      expect(blickAusSensoren([0, 0, 0], [1, 2, 3]), isNull);
      expect(blickAusSensoren([0, 0, 9.8], [0, 0, -40]), isNull);
    });

    test('smoothing calms trembling and follows a turn', () {
      final g = Glaetter();
      final zufall = math.Random(1);
      Richtung wert = [0, 0, 9.8];
      for (var i = 0; i < 200; i++) {
        wert = g.dazu([
          0.4 * (zufall.nextDouble() - 0.5),
          0.4 * (zufall.nextDouble() - 0.5),
          9.8,
        ]);
      }
      expect(_winkel(einheit(wert)!, [0, 0, 1]), lessThan(0.5));
      for (var i = 0; i < 60; i++) {
        wert = g.dazu([9.8, 0, 0]);
      }
      expect(_winkel(einheit(wert)!, [1, 0, 0]), lessThan(3));
    });
  });

  test('picture and tap are each the other way round', () {
    final f = Bildflaeche(Blick.nach(35, 200), 390, 800, 70);
    for (final (h, a) in [(35.0, 200.0), (50.0, 215.0), (5.0, 180.0)]) {
      final d = richtungAus(h, a);
      final (x, y) = f.ort(d)!;
      expect(_winkel(f.richtung(x, y), d), lessThan(1e-4));
    }
    final (x, y) = f.ort(richtungAus(35, 200))!;
    expect(x, closeTo(195, 1e-6));
    expect(y, closeTo(400, 1e-6));
    expect(f.ort(richtungAus(-35, 20)), isNull);
    // West lies to the right when looking south.
    expect(f.ort(richtungAus(35, 210))!.$1, greaterThan(195));
  });

  test('a tap finds planets, stars and figures', () {
    final h = Himmel(DateTime.utc(2026, 12, 21, 22), 52.52, 13.405);
    expect(
        himmelsTreffer(h, h.koerperMit('moon').richtung, 3)!.koerper, 'moon');
    expect(himmelsTreffer(h, h.sternNr[2491]!.richtung, 2)!.nr, 2491);
    expect(himmelsTreffer(h, h.mitte('Ori')!, 2)!.bild, 'Ori');
  });

  test('star colours run from blue to red', () {
    int rot(int c) => c >> 16 & 255;
    int blau(int c) => c & 255;
    final heiss = sternFarbe(-0.25);
    final kuehl = sternFarbe(1.8);
    expect(blau(heiss), greaterThan(rot(heiss)));
    expect(rot(kuehl), greaterThan(blau(kuehl) + 80));
    // A star like the sun is nearly white.
    final sonne = sternFarbe(0.65);
    expect(rot(sonne) - blau(sonne), lessThan(40));
  });

  test('the air dims the stars at the horizon', () {
    expect(luftDurchlass(90), closeTo(1, 0.01));
    expect(luftDurchlass(5), lessThan(0.3));
    expect(luftDurchlass(-3), 0);
  });

  test('every figure and named star has a text, sources are https', () {
    expect(sternenhimmelSagen.keys.toSet(), urBildNamen.keys.toSet());
    expect(sternenhimmelSterne.keys.toSet(), urSternNamen.keys.toSet());
    expect(sternenhimmelQuelleUrl, startsWith('https://'));
    for (final s in sternenhimmelSagen.values) {
      expect(s.text.length, greaterThan(60));
      expect(s.url ?? 'https://', startsWith('https://'));
      expect(s.url == null, s.quelle == null);
    }
    expect(
        File('pages_extra/energie/sternenhimmel/milchstrasse.webp')
            .existsSync(),
        isTrue);
  });
}
