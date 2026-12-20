// Sky of the past: long-term precession (Vondrak, Capitaine, Wallace 2011)
// against the published check values of the ERFA library, then known facts.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/urhimmel_orte.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/urhimmel_rechnung.dart';

const _thuban = 5291;
const _polaris = 424;

void main() {
  test('poles and matrix agree with the ERFA check values', () {
    final e = eklipticPol(-1500);
    expect(e[0], closeTo(0.4768625676477096525e-3, 1e-12));
    expect(e[1], closeTo(-0.4052259533091875112, 1e-12));
    final p = himmelsPol(-2500);
    expect(p[0], closeTo(-0.3586652560237326659, 1e-12));
    expect(p[1], closeTo(-0.1996978910771128475, 1e-12));
    final m = praezession(1666.666);
    expect(m[0][0], closeTo(0.9967044141159213819, 1e-12));
    expect(m[0][1], closeTo(0.7437801893193210840e-1, 1e-12));
    expect(m[0][2], closeTo(0.3237624409345603401e-1, 1e-12));
    expect(m[2][0], closeTo(-0.3237622482766575399e-1, 1e-12));
    expect(m[2][1], closeTo(-0.1206286039697609008e-2, 1e-12));
    expect(m[2][2], closeTo(0.9994750246704010914, 1e-12));
  });

  test('Thuban was the pole star around 2800 BC, Polaris is today', () {
    expect(naechsterPolstern(-2799).nr, _thuban);
    expect(polAbstand(_thuban, -2794), lessThan(0.2));
    expect(polAbstand(_polaris, -2799), greaterThan(20));
    expect(naechsterPolstern(2026).nr, _polaris);
    expect(polAbstand(_polaris, 2102), closeTo(0.46, 0.03));
    var best = 0.0, abstand = 90.0;
    for (var j = -3500.0; j < -2000; j += 5) {
      final a = polAbstand(_thuban, j);
      if (a < abstand) (abstand, best) = (a, j);
    }
    expect(best, inInclusiveRange(-2850, -2740));
  });

  test('the tilt of the earth was larger in the past', () {
    expect(achsneigung(2000), closeTo(23.439, 0.001));
    expect(achsneigung(-2500), closeTo(23.973, 0.01));
    expect(achsneigung(-4900), closeTo(24.156, 0.01));
  });

  test('the sun of midsummer rises where Stonehenge and Goseck look', () {
    expect(aufgang(51.18, achsneigung(-2499)), closeTo(48.2, 0.7));
    expect(aufgang(51.2, -achsneigung(-4899)), closeTo(129.4, 0.7));
  });

  test('every place has moments with text and sources', () {
    expect(urOrte.map((o) => o.id).toSet(), {
      'stonehenge',
      'gizeh',
      'goseck',
      'nabta_playa',
      'goebekli_tepe',
    });
    for (final o in urOrte) {
      expect(o.augenblicke, isNotEmpty);
      expect(o.quellen, isNotEmpty);
      for (final a in o.augenblicke) {
        expect(a.text, isNotEmpty);
        expect(a.jahr, inInclusiveRange(-9999 - 1000, 2026));
      }
    }
    // Disputed claims are marked as such.
    for (final id in ['gizeh', 'goebekli_tepe']) {
      final o = urOrte.firstWhere((o) => o.id == id);
      expect(o.augenblicke.any((a) => a.stand != UrStand.belegt), isTrue);
    }
  });

  test('star directions stay on the sphere', () {
    for (final s in urhimmelSterne.take(200)) {
      final v = s.richtung(-9999, praezession(-9999));
      expect(
          math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]), closeTo(1, 1e-6));
    }
  });

  test('years are written without a year zero', () {
    expect(jahrText(2026), '2026 n. Chr.');
    expect(jahrText(0), '1 v. Chr.');
    expect(jahrText(-2499), '2500 v. Chr.');
  });
}
