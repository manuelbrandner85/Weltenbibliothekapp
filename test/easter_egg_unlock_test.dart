import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/easter_egg/geheimnis_stufen.dart';
import 'package:weltenbibliothek/screens/easter_egg/geheimnisse_screen.dart';
import 'package:weltenbibliothek/screens/easter_egg/raetselpfad_screen.dart';
import 'package:weltenbibliothek/screens/easter_egg/sternenkammer_screen.dart';
import 'package:weltenbibliothek/screens/easter_egg/time_capsule_screen.dart';

void main() {
  test('stages rise and the next stage is found', () {
    for (var i = 1; i < geheimnisStufen.length; i++) {
      expect(geheimnisStufen[i].ab, greaterThan(geheimnisStufen[i - 1].ab));
    }
    expect(naechsteStufe(0)!.id, 'fluestern');
    expect(naechsteStufe(500)!.id, 'portal');
    expect(naechsteStufe(20000), isNull);
    expect(fortschrittZurNaechsten(1000), closeTo(0.5, 0.001));
    expect(hueterPunkte, 10000);
  });

  test('each reveal plays once, a big jump plays only the highest', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await naechsteEnthuellung(100), isNull);
    expect((await naechsteEnthuellung(600))!.id, 'fluestern');
    expect(await naechsteEnthuellung(700), isNull);
    expect((await naechsteEnthuellung(6500))!.id, 'archiv');
    expect(await naechsteEnthuellung(6500), isNull);
  });

  test('old single reveal counts as the first two stages', () async {
    SharedPreferences.setMockInitialValues({'easter_egg_auto_unlocked': true});
    expect(await naechsteEnthuellung(2000), isNull);
    expect((await naechsteEnthuellung(3000))!.id, 'karte');
  });

  test('riddles name a real place among their choices', () {
    for (final r in raetselPfad) {
      expect(r.auswahl, contains(r.loesung));
      expect(r.auswahl.toSet().length, 4);
      for (final id in r.auswahl) {
        expect(ortMitId(id), isNotNull, reason: id);
      }
    }
  });

  test('symbol of the day is stable for a day', () {
    final a = symbolDesTagesIndex(DateTime(2026, 12, 19, 8), 500);
    final b = symbolDesTagesIndex(DateTime(2026, 12, 19, 23), 500);
    expect(a, b);
    expect(a, inInclusiveRange(0, 499));
  });

  test('stars keep their place in the sky', () {
    final o = sternOrt('erste_schritte');
    expect(sternOrt('erste_schritte'), o);
    expect(o.dy, lessThan(0.6));
  });

  test('ripe capsules are found', () {
    final stored = [
      '{"id":"a","msg":"x","sealed":"2026-01-01T00:00:00","open":"2026-06-01T00:00:00","opened":false}',
      '{"id":"b","msg":"x","sealed":"2026-01-01T00:00:00","open":"2027-06-01T00:00:00","opened":false}',
      '{"id":"c","msg":"x","sealed":"2026-01-01T00:00:00","open":"2026-02-01T00:00:00","opened":true}',
    ];
    expect(reifeKapseln(stored, DateTime(2026, 12, 19)), ['a']);
  });
}
