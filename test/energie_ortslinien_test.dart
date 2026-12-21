import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/ortslinien_texte.dart';
import 'package:weltenbibliothek/services/energie/ortslinien_rechnung.dart';
import 'package:weltenbibliothek/services/energie/sternenhimmel_planeten.dart';
import 'package:weltenbibliothek/services/himmel_jetzt.dart';
import 'package:weltenbibliothek/services/natal_astrology_service.dart';

/// Longitude of the line at latitude [breite].
double _lngBei(Ortslinie l, double breite) {
  for (final t in l.teile) {
    for (var i = 1; i < t.length; i++) {
      final (b0, l0) = t[i - 1];
      final (b1, l1) = t[i];
      if (breite >= b0 && breite <= b1 && b1 > b0) {
        return l0 + (l1 - l0) * (breite - b0) / (b1 - b0);
      }
    }
  }
  fail('Keine Stelle bei $breite');
}

void main() {
  final utc = DateTime.utc(1990, 6, 15, 12, 30);
  final linien = ortslinien(utc);
  Ortslinie linie(String id) => linien.firstWhere((l) => l.id == id);

  test('forty lines, each with a text', () {
    expect(linien.length, 40);
    expect({for (final l in linien) l.id}, ortslinienTexte.keys.toSet());
    for (final w in ortslinienWuensche) {
      for (final id in w.linien) {
        expect(ortslinienTexte, contains(id));
      }
    }
    for (final u in ortslinienQuellen.values) {
      expect(u, startsWith('https://'));
    }
  });

  test('known places, worked out from JPL Horizons', () {
    // Right ascension and declination of Horizons for this minute, sidereal
    // time of Greenwich after Meeus.
    const soll = {
      'sun': [-7.4, -131.6, 116.79, -80.59, 65.79],
      'venus': [-44.13, -155.4, 67.14, -123.37, 35.11],
      'jupiter': [16.24, -106.79, 139.26, -57.47, 89.95],
      'saturn': [-155.13, 145.24, -95.5, 99.79, -50.05],
    };
    soll.forEach((planet, w) {
      final ist = [
        _lngBei(linie('$planet.mc'), 10),
        _lngBei(linie('$planet.ac'), 52.52),
        _lngBei(linie('$planet.dc'), 52.52),
        _lngBei(linie('$planet.ac'), -33.87),
        _lngBei(linie('$planet.dc'), -33.87),
      ];
      for (var i = 0; i < w.length; i++) {
        expect(ist[i], closeTo(w[i], 0.6), reason: '$planet, $i');
      }
    });
  });

  test('on the lines the planets really stand on horizon and meridian', () {
    final jd = NatalAstrology.julianDayFromUtc(utc);
    final orte = alleOrte(utc);
    for (final planet in himmelsKoerper.keys) {
      final (ra, de) = orte[planet]!;
      for (final breite in [-41.0, 0.0, 33.0, 52.0]) {
        (double, double) stand(Achse a) => hoeheRichtung(
            ra, de, breite, _lngBei(linie('$planet.${a.name}'), breite), jd);
        expect(stand(Achse.mc).$1, closeTo(90 - (breite - de).abs(), 0.05));
        expect(stand(Achse.ic).$1, closeTo((breite + de).abs() - 90, 0.05));
        final auf = stand(Achse.ac);
        final unter = stand(Achse.dc);
        expect(auf.$1, closeTo(0, 0.1), reason: planet);
        expect(auf.$2, inInclusiveRange(1, 179), reason: planet);
        expect(unter.$1, closeTo(0, 0.1), reason: planet);
        expect(unter.$2, inInclusiveRange(181, 359), reason: planet);
      }
    }
  });

  test('no piece jumps over the edge of the map', () {
    for (final l in linien) {
      for (final t in l.teile) {
        for (var i = 1; i < t.length; i++) {
          expect((t[i].$2 - t[i - 1].$2).abs(), lessThan(180), reason: l.id);
          expect(t[i].$2.abs(), lessThanOrEqualTo(180));
        }
      }
    }
  });

  test('distances', () {
    expect(entfernungKm(52.52, 13.405, 48.137, 11.575), closeTo(504, 3));
    expect(entfernungKm(0, 179.5, 0, -179.5), closeTo(111.2, 0.2));
    const meridian = Ortslinie('sun', Achse.mc, [
      [(-80.0, 10.0), (80.0, 10.0)],
    ]);
    expect(abstandKm(meridian, 0, 11), closeTo(111.2, 0.5));
    expect(abstandKm(meridian, 60, 11), closeTo(55.6, 0.5));
    const rand = Ortslinie('sun', Achse.mc, [
      [(-80.0, 179.5), (80.0, 179.5)],
    ]);
    expect(abstandKm(rand, 0, -179.5), closeTo(111.2, 0.5));

    final mc = linie('venus.mc');
    final nah = naheLinien(linien, 10, _lngBei(mc, 10));
    expect(nah.first.linie.id, 'venus.mc');
    expect(nah.first.km, lessThan(1));
    for (var i = 1; i < nah.length; i++) {
      expect(nah[i].km, greaterThanOrEqualTo(nah[i - 1].km));
      expect(nah[i].km, lessThanOrEqualTo(ortslinienNah));
    }
  });

  test('words for a distance', () {
    expect(entfernungText(8), 'genau hier');
    expect(entfernungText(62), 'etwa 60 km entfernt');
    expect(entfernungText(438), 'etwa 440 km entfernt');
  });

  test('cities are complete and unique', () {
    expect({for (final s in ortslinienStaedte) s.name}.length,
        ortslinienStaedte.length);
    for (final s in ortslinienStaedte) {
      expect(s.lat.abs(), lessThan(70));
      expect(s.lng.abs(), lessThanOrEqualTo(180));
    }
  });

  test('own places stay on the phone', () async {
    SharedPreferences.setMockInitialValues({});
    await OrtslinienSpeicher.dazu(const LinienOrt('Kreta', 35.2, 24.9));
    await OrtslinienSpeicher.dazu(const LinienOrt('Oslo', 59.9, 10.75));
    await OrtslinienSpeicher.dazu(const LinienOrt('Kreta', 35.3, 24.9));
    var alle = await OrtslinienSpeicher.laden();
    expect([for (final o in alle) o.name], ['Oslo', 'Kreta']);
    alle = await OrtslinienSpeicher.weg(alle.first);
    expect(alle.single.lat, 35.3);
    expect(OrtslinienSpeicher.lesen('kaputt'), isEmpty);
    expect(OrtslinienSpeicher.lesen('[1,{"name":"x"}]'), isEmpty);
  });
}
