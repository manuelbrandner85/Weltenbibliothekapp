import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/einschlafreisen_katalog.dart';
import 'package:weltenbibliothek/services/energie/einschlafreisen_stand.dart';
import 'package:weltenbibliothek/services/energie/einschlafreisen_stimme.dart';

void main() {
  test('eight long stories in paragraphs a voice can read at once', () {
    expect(einschlafGeschichten.length, greaterThanOrEqualTo(8));
    expect(einschlafGeschichten.map((g) => g.id).toSet().length,
        einschlafGeschichten.length);
    for (final g in einschlafGeschichten) {
      expect(g.text.trim().length, greaterThanOrEqualTo(9000), reason: g.id);
      expect(g.vorlage.url, startsWith('https://'));
      expect(g.minuten, inInclusiveRange(10, 25), reason: g.id);
      for (final a in g.absaetze) {
        expect(a.trim(), a);
        expect(a.length, inInclusiveRange(60, 600), reason: a);
      }
    }
  });

  test('the sound fades over the last minute', () {
    expect(schlafAnteil(null), 1);
    expect(schlafAnteil(900), 1);
    expect(schlafAnteil(60), 1);
    expect(schlafAnteil(30), 0.5);
    expect(schlafAnteil(0), 0);
  });

  test('bookmark is kept in the middle and gone at the end', () async {
    SharedPreferences.setMockInitialValues({});
    var s = await EinschlafStand.laden();
    expect(s.zuletzt, isNull);

    s = s.bei('holle', 7, 27);
    expect(await s.speichern(), isTrue);
    s = await EinschlafStand.laden();
    expect(s.zuletzt, 'holle');
    expect(s.stelle('holle'), 7);
    expect(s.stelle('insel'), 0);

    // Another story in between does not lose the first bookmark.
    s = s.bei('insel', 3, 26).bei('insel', 26, 26);
    expect(s.zuletzt, isNull);
    expect(s.stelle('insel'), 0);
    expect(s.stelle('holle'), 7);
  });

  test('damaged bookmark starts anew', () async {
    SharedPreferences.setMockInitialValues(
        {'einschlafreisen_stand_v1': 'kaputt'});
    expect((await EinschlafStand.laden()).stellen, isEmpty);
  });

  test('reading time grows with the text', () {
    expect(leseSekunden('x' * 130), 11);
    expect(leseSekunden(''), 1);
  });
}
