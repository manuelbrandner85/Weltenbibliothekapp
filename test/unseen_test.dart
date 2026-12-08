import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/unseen.dart';
import 'package:weltenbibliothek/data/unseen_world.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_people_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_world_screen.dart';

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

  test('questions find fitting entries, unknown words find none', () {
    expect(askUnseen('Was ist eine Banshee?').first.title, 'Banshee');
    expect(askUnseen('Warum kommt der Rattenfänger?').first.title,
        'Rattenfänger von Hameln');
    expect(askUnseen('Quantencomputer'), isEmpty);
  });

  test('ghost hour is on Friday at ten', () {
    // Tuesday, Friday before, during and after the talk.
    expect(nextGhostHour(DateTime(2026, 12, 8)), DateTime(2026, 12, 11, 22));
    expect(
        nextGhostHour(DateTime(2026, 12, 11, 9)), DateTime(2026, 12, 11, 22));
    expect(nextGhostHour(DateTime(2026, 12, 11, 22, 30)),
        DateTime(2026, 12, 11, 22));
    expect(nextGhostHour(DateTime(2026, 12, 11, 23, 30)),
        DateTime(2026, 12, 18, 22));
  });

  test('reads the newest Kp value in both formats of NOAA', () {
    expect(
        latestKp([
          {'time_tag': 'a', 'Kp': 1.0},
          {'time_tag': 'b', 'Kp': 4.33},
        ]),
        4.33);
    expect(
        latestKp([
          ['time_tag', 'Kp'],
          ['b', '2.67'],
        ]),
        2.67);
  });

  test('beings in the comparison lie on the map', () {
    for (final g in sameBeings) {
      for (final b in g.beings) {
        expect(b.$2, inInclusiveRange(-90, 90), reason: b.$1);
        expect(b.$3, inInclusiveRange(-180, 180), reason: b.$1);
      }
    }
  });
}
