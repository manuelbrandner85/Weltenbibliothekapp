import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/moon_calculator.dart';

int _zeichen(double laenge) => laenge % 360 ~/ 30;

void main() {
  test('the eclipse of 20 March 2034 is still in Pisces, before the equinox',
      () {
    // NASA: greatest eclipse 10:19 TD; the equinox follows in the afternoon.
    final s = calculateMoonSnapshot(DateTime.utc(2034, 3, 20, 10, 19));
    expect(_zeichen(s.sunLongitude), 11);
  });

  test('a solar eclipse has Sun and Moon in the same sign', () {
    final s = calculateMoonSnapshot(DateTime.utc(2033, 3, 30, 18, 3));
    expect(_zeichen(s.sunLongitude), 0); // Widder
    expect(_zeichen(s.moonLongitude), _zeichen(s.sunLongitude));
  });

  test('a lunar eclipse has the Moon opposite the Sun', () {
    final s = calculateMoonSnapshot(DateTime.utc(2032, 10, 18, 19, 4));
    expect(_zeichen(s.sunLongitude), 6); // Waage
    expect(_zeichen(s.moonLongitude), 0); // Widder
  });
}
