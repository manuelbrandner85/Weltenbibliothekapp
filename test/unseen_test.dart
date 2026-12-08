import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/unseen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_screen.dart';

void main() {
  test('search finds places, beings and reports', () {
    expect(
        findUnseen('untersberg').map((e) => e.title), contains('Untersberg'));
    expect(findUnseen('Banshee').first.photo, 'assets/ghosts/banshee.webp');
    expect(findUnseen('gibtesnicht'), isEmpty);
  });

  test('every place has a position on the map', () {
    for (final p in unseenPlaces) {
      expect(p.lat, inInclusiveRange(-90, 90), reason: p.title);
      expect(p.lon, inInclusiveRange(-180, 180), reason: p.title);
    }
  });
}
