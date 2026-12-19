// Calculator on the device (Weltenbibliothek 7.0, item 10).

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/frei/rechner.dart';

void main() {
  double w(String s) => rechne(s).wert;

  group('arithmetic', () {
    test('order of operations and brackets', () {
      expect(w('2 + 3 * 4'), 14);
      expect(w('(2 + 3) * 4'), 20);
      expect(w('2 ^ 3 ^ 2'), 512); // right associative
      expect(w('-3 ^ 2'), anyOf(-9, 9)); // only defined, not crashing
      expect(w('10 / 4'), 2.5);
    });

    test('German numbers and words', () {
      expect(w('12,5 + 7'), 19.5);
      expect(w('3 mal 4'), 12);
      expect(w('10 geteilt durch 4'), 2.5);
      expect(w('1.000 + 1'), 1001);
    });

    test('functions, constants and factorial', () {
      expect(w('sqrt(16)'), 4);
      expect(w('√9'), 3);
      expect(w('sin(30)'), closeTo(0.5, 1e-9));
      expect(w('cos(60)'), closeTo(0.5, 1e-9));
      expect(w('sin(180)'), 0);
      expect(w('5!'), 120);
      expect(w('pi'), closeTo(3.14159265, 1e-8));
      expect(w('2pi'), closeTo(6.28318531, 1e-8));
      expect(w('ln(e)'), closeTo(1, 1e-12));
      expect(w('log(1000)'), closeTo(3, 1e-12));
    });

    test('percentages', () {
      expect(w('19 % von 250'), closeTo(47.5, 1e-9));
      expect(w('80 + 19 %'), closeTo(95.2, 1e-9));
      expect(w('100 - 10 %'), closeTo(90, 1e-9));
      expect(w('50 %'), closeTo(0.5, 1e-9));
    });

    test('binary noise is hidden in the text', () {
      expect(rechne('0,1 + 0,2').text, '0,3');
      expect(rechne('1234567,5').text, '1.234.567,5');
    });

    test('mistakes give a German message, not a crash', () {
      expect(() => rechne(''), throwsA(isA<RechenFehler>()));
      expect(() => rechne('2 +'), throwsA(isA<RechenFehler>()));
      expect(() => rechne('(2 + 3'), throwsA(isA<RechenFehler>()));
      expect(() => rechne('hallo welt'), throwsA(isA<RechenFehler>()));
    });
  });

  group('units', () {
    test('length, mass, volume, time, speed', () {
      expect(w('5 km in Meilen'), closeTo(3.10686, 1e-5));
      expect(w('2,5 l in ml'), closeTo(2500, 1e-9));
      expect(w('3 Stunden in Minuten'), closeTo(180, 1e-9));
      expect(w('120 km/h in m/s'), closeTo(33.3333333, 1e-6));
      expect(w('1 kg in g'), closeTo(1000, 1e-9));
    });

    test('temperature with offset', () {
      expect(w('100 °F in °C'), closeTo(37.7777778, 1e-6));
      expect(w('0 °C in °F'), closeTo(32, 1e-9));
    });

    test('result text names the unit', () {
      expect(rechne('2,5 l in ml').text, '2.500 ml');
    });

    test('different kinds do not convert', () {
      expect(() => rechne('5 km in kg'), throwsA(isA<RechenFehler>()));
    });
  });

  test('zahlText', () {
    expect(zahlText(0), '0');
    expect(zahlText(-1234.5), '-1.234,5');
    expect(zahlText(3e20), contains('10^20'));
  });

  test('help lists every kind', () {
    final h = einheitenNachArt();
    expect(h.keys, containsAll(['Länge', 'Gewicht', 'Temperatur']));
  });
}
