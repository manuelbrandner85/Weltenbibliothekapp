import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/lenormand.dart';
import 'package:weltenbibliothek/services/energie/lenormand_legung.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('36 complete cards, each with its original picture', () {
    expect(lenormandKarten.length, 36);
    expect(lenormandKarten.map((k) => k.blatt).toSet().length, 36);
    expect(lenormandKarten.map((k) => k.name).toSet().length, 36);
    for (var i = 0; i < 36; i++) {
      final k = lenormandKarten[i];
      expect(k.nr, i + 1);
      for (final t in [k.kern, k.text, k.nomen, k.dazu, k.haus, k.heute]) {
        expect(t.trim(), isNotEmpty, reason: k.name);
      }
      expect(k.dazu.endsWith('.'), isTrue, reason: k.name);
      expect(k.nomen.endsWith('.'), isFalse, reason: k.name);
      final datei = k.bild.replaceFirst('pages:', 'pages_extra/');
      expect(File(datei).existsSync(), isTrue, reason: datei);
    }
  });

  test('sources are https', () {
    for (final s in lenormandGeschichte) {
      expect(s.url, startsWith('https://'));
    }
    for (final u in lenormandQuellen.values) {
      expect(u, startsWith('https://'));
    }
    expect(lenormandBildquelle, startsWith('https://commons.wikimedia.org/'));
  });

  test('a pair names the topic first', () {
    expect(lenormandPaar(27, 24), 'Eine Nachricht. Es ist viel Liebe dabei.');
    expect(lenormandPaar(24, 27), isNot(lenormandPaar(27, 24)));
  });

  test('shuffling keeps every card once', () {
    final m = lenormandMischen(Random(3));
    expect(m.toSet().length, 36);
    expect(m, isNot([for (var i = 1; i <= 36; i++) i]));
  });

  test('places of the big table', () {
    expect(TafelPlatz.von(0).spalte, 0);
    expect(TafelPlatz.von(31).spalte, 7);
    expect(TafelPlatz.von(31).reihe, 3);
    expect(TafelPlatz.von(32).spalte, 2);
    expect(TafelPlatz.von(35).spalte, 5);
    expect(TafelPlatz.von(35).reihe, 4);
  });

  test('distance and direction from the own card', () {
    expect(TafelLage.von(9, 9).naehe, TafelNaehe.selbst);
    expect(TafelLage.von(9, 9).richtung, '');
    final rechtsOben = TafelLage.von(9, 2);
    expect(rechtsOben.schritte, 1);
    expect(rechtsOben.richtung, 'rechts über dir');
    expect(TafelLage.von(9, 8).richtung, 'links von dir');
    expect(TafelLage.von(9, 25).richtung, 'unter dir');
    expect(TafelLage.von(9, 25).naehe, TafelNaehe.mittel);
    expect(TafelLage.von(0, 7).naehe, TafelNaehe.fern);
    // From the last row up to the middle of the fourth.
    expect(TafelLage.von(32, 26).richtung, 'über dir');
  });

  test('every spread has a reading', () {
    for (final a in LenormandArt.values) {
      for (var i = 0; i < 20; i++) {
        final l = LenormandLegung.neu(a, zufall: Random(i), person: 28);
        expect(l.karten.length, a.anzahl);
        expect(l.deutung.length, greaterThan(40));
      }
    }
  });

  test('journal: save, change, read, delete', () async {
    final jetzt = DateTime(2026, 12, 21, 9);
    final a = LenormandLegung.neu(LenormandArt.tag,
        jetzt: jetzt, frage: ' Was hilft? ');
    expect(a.frage, 'Was hilft?');
    await LenormandTagebuch.sichere(a);
    await LenormandTagebuch.sichere(a.mitNotiz('Gut so'));
    final alle = await LenormandTagebuch.alle();
    expect(alle.length, 1);
    expect(alle.single.notiz, 'Gut so');
    expect(alle.single.karten, a.karten);
    expect(alle.single.am, jetzt);
    expect(
        (await LenormandTagebuch.heute(DateTime(2026, 12, 21, 23)))?.id, a.id);
    expect(await LenormandTagebuch.heute(DateTime(2026, 12, 22)), isNull);
    await LenormandTagebuch.loesche(a.id);
    expect(await LenormandTagebuch.alle(), isEmpty);
  });

  test('damaged entries do not break the journal', () async {
    final gut = LenormandLegung.neu(LenormandArt.drei);
    SharedPreferences.setMockInitialValues({
      LenormandTagebuch.schluessel: jsonEncode([
        {
          'id': 'x',
          'am': '2026-01-01',
          'art': 'drei',
          'karten': [1, 1, 99]
        },
        gut.toJson(),
      ]),
    });
    final alle = await LenormandTagebuch.alle();
    expect(alle.map((l) => l.id), [gut.id]);
  });
}
