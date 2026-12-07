import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/human_design_service.dart';
import 'package:weltenbibliothek/services/natal_astrology_service.dart';

void main() {
  group('gate wheel constants', () {
    test('wheel contains each of the 64 gates exactly once', () {
      expect(kGateWheel.length, 64);
      expect(kGateWheel.toSet(), {for (var g = 1; g <= 64; g++) g});
    });

    test('every gate is mapped to a center', () {
      for (var g = 1; g <= 64; g++) {
        expect(kGateToCenter.containsKey(g), isTrue, reason: 'gate $g');
      }
    });

    test('every channel joins two gates of two different centers', () {
      for (final ch in kChannels) {
        expect(ch.length, 2);
        final c1 = kGateToCenter[ch[0]];
        final c2 = kGateToCenter[ch[1]];
        expect(c1, isNotNull, reason: '$ch');
        expect(c2, isNotNull, reason: '$ch');
        expect(c1, isNot(c2), reason: '$ch');
      }
    });
  });

  group('longitudeToGate / longitudeToLine', () {
    test('gate 41 line 1 starts at 2 deg Aquarius (302 deg)', () {
      expect(HumanDesign.longitudeToGate(302.0), 41);
      expect(HumanDesign.longitudeToLine(302.0), 1);
      expect(HumanDesign.longitudeToGate(302.0 + 5.625 - 1e-6), 41);
      expect(HumanDesign.longitudeToLine(302.0 + 5.625 - 1e-6), 6);
      expect(HumanDesign.longitudeToGate(302.0 + 5.625), 19);
    });

    test('0 deg Aries lies in gate 25 (Rave mandala)', () {
      expect(HumanDesign.longitudeToGate(0.0), 25);
    });

    test('just below 302 deg is the last wheel gate (60)', () {
      expect(HumanDesign.longitudeToGate(301.999), 60);
      expect(HumanDesign.longitudeToLine(301.999), 6);
    });

    test('~10 deg Capricorn (J2000 Sun) falls into gate 38', () {
      expect(HumanDesign.longitudeToGate(280.46), 38);
    });

    test('negative and >360 longitudes wrap around', () {
      expect(
          HumanDesign.longitudeToGate(-58.0), HumanDesign.longitudeToGate(302));
      expect(
        HumanDesign.longitudeToGate(360.0 + 100.0),
        HumanDesign.longitudeToGate(100.0),
      );
    });

    test('lines are always 1..6 and step every 0.9375 deg', () {
      for (var lon = 0.0; lon < 360.0; lon += 0.37) {
        expect(HumanDesign.longitudeToLine(lon), inInclusiveRange(1, 6));
        expect(HumanDesign.longitudeToGate(lon), inInclusiveRange(1, 64));
      }
      expect(HumanDesign.longitudeToLine(302.0 + 0.9375 * 2.5), 3);
    });
  });

  group('compute()', () {
    final birth = DateTime.utc(2000, 1, 1, 12);
    final hd = HumanDesign.compute(birthDateUtc: birth);

    test('13 personality and 13 design activations', () {
      expect(hd.personality.length, 13);
      expect(hd.design.length, 13);
      expect(hd.personality.map((a) => a.body).toList(), kHdBodies);
    });

    test('design Sun is 88 deg of solar arc before the birth Sun', () {
      final pSun = hd.personality.firstWhere((a) => a.body == 'sun');
      final dSun = hd.design.firstWhere((a) => a.body == 'sun');
      final arc = (pSun.longitude - dSun.longitude) % 360.0;
      expect(arc, closeTo(88.0, 0.001));
      final jdBirth = NatalAstrology.julianDayFromUtc(birth);
      final days = jdBirth - (hd.computation['jd_design'] as double);
      // 88 deg of solar arc takes roughly 86-92 days depending on season.
      expect(days, inInclusiveRange(85.0, 93.0));
    });

    test('personality Earth is opposite the personality Sun', () {
      final sun = hd.personality.firstWhere((a) => a.body == 'sun');
      final earth = hd.personality.firstWhere((a) => a.body == 'earth');
      expect((earth.longitude - sun.longitude) % 360.0, closeTo(180, 1e-9));
    });

    test('J2000 personality Sun is gate 38 line 1, profile p/d format', () {
      final sun = hd.personality.firstWhere((a) => a.body == 'sun');
      expect(sun.gate, 38);
      expect(sun.line, 1);
      expect(hd.profile, matches(RegExp(r'^[1-6]/[1-6]$')));
      expect(hd.profile.startsWith('${sun.line}/'), isTrue);
    });

    test('defined channels only use defined gates; centers follow', () {
      for (final ch in hd.definedChannels) {
        expect(hd.definedGates, containsAll(ch));
        expect(hd.definedCenters, contains(kGateToCenter[ch[0]]));
        expect(hd.definedCenters, contains(kGateToCenter[ch[1]]));
      }
    });

    test('type/strategy/authority are consistent', () {
      const strategies = {
        'manifestor': 'inform',
        'generator': 'respond',
        'manifesting_generator': 'respond',
        'projector': 'wait_invitation',
        'reflector': 'wait_lunar',
      };
      for (final d in [
        DateTime.utc(1970, 5, 5, 5),
        DateTime.utc(1985, 3, 15, 14, 30),
        DateTime.utc(2000, 1, 1, 12),
        DateTime.utc(2012, 12, 21, 11, 11),
      ]) {
        final r = HumanDesign.compute(birthDateUtc: d);
        expect(strategies.keys, contains(r.type), reason: '$d');
        expect(r.strategy, strategies[r.type], reason: '$d');
        final sacral = r.definedCenters.contains('sacral');
        if (r.type == 'generator' || r.type == 'manifesting_generator') {
          expect(sacral, isTrue, reason: '$d');
        } else {
          expect(sacral, isFalse, reason: '$d');
        }
        if (r.type == 'reflector') {
          expect(r.definedCenters, isEmpty);
          expect(r.authority, 'lunar');
        }
        if (r.definedCenters.contains('solar_plexus')) {
          expect(r.authority, 'emotional', reason: '$d');
        }
      }
    });
  });
}
