import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_katalog.dart';
import 'package:weltenbibliothek/data/akten/akten_modell.dart';
import 'package:weltenbibliothek/data/lehre/lehre_katalog.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/geheimlehren.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/meister.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/modell.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/mysterien.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/nahtod.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/rv_akten.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/rv_ziele.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/traumbilder.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/nahtod_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/traumwissen_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/grosse_fragen_screen.dart';
import 'package:weltenbibliothek/screens/wissen/artikel_verweise.dart';
import 'package:weltenbibliothek/services/rv_blindversuch.dart';

void _bild(AktenBild b) {
  final f = File('pages_extra/${b.datei}');
  expect(f.existsSync(), isTrue, reason: b.datei);
  expect(f.lengthSync(), lessThan(260 * 1024), reason: b.datei);
  expect(b.text.trim(), isNotEmpty, reason: b.datei);
  expect(b.herkunft, matches(RegExp('CC|gemeinfrei')), reason: b.datei);
  expect(b.url, matches(RegExp(r'^https://(commons\.wikimedia|archive)\.org/')),
      reason: b.datei);
}

void _fund(Fund f) {
  expect(f.id, matches(RegExp(r'^[A-Za-z0-9._-]+$')));
  expect(f.seite, greaterThanOrEqualTo(0));
  expect(f.titel, isNotEmpty);
  expect(f.werk().start, f.seite);
  expect(f.werk().manifest, startsWith('https://iiif.archive.org/iiif/3/'));
}

void _quellen(List<AktenQuelle> l) {
  expect(l, isNotEmpty);
  for (final q in l) {
    expect(q.name, isNotEmpty);
    expect(q.url, startsWith('https://'));
  }
}

void _einmalig(Iterable<String> ids) =>
    expect(ids.toSet(), hasLength(ids.length));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('secret teachings: every line has its page and an explanation', () {
    _einmalig(geheimschriften.map((s) => s.id));
    expect(geheimschriften.length, greaterThanOrEqualTo(8));
    for (final s in geheimschriften) {
      _bild(s.bild);
      _fund(s.fund);
      _quellen(s.quellen);
      expect(s.zeilen.length, greaterThanOrEqualTo(4), reason: s.id);
      for (final z in s.zeilen) {
        expect(z.original, isNotEmpty);
        expect(z.einfach.length, greaterThan(20), reason: z.original);
        expect(s.erklaerungen[z.seite], contains(z.original));
      }
      expect('${s.titel} ${s.wer}', isNot(contains('Böhme')));
    }
    _fund(tabulaDruck);
    _fund(silesiusDruck);
  });

  test('mysteries: sources and silence are kept apart at every station', () {
    expect(mysterienWege.map((w) => w.id), ['eleusis', 'mithras', 'isis']);
    for (final w in mysterienWege) {
      _quellen(w.quellen);
      expect(w.stationen.length, greaterThanOrEqualTo(6));
      for (final s in w.stationen) {
        _bild(s.bild);
        _fund(s.fund);
        for (final t in [s.gang, s.belegt, s.offen]) {
          expect(t.length, greaterThan(40), reason: s.titel);
        }
      }
      for (final ziel in w.weiter.values) {
        final teile = ziel.split(':');
        expect(
            teile[0] == 'frage'
                ? grosseFrage(teile[1]) != null
                : akteMitId(teile[1]) != null,
            isTrue,
            reason: ziel);
      }
    }
  });

  test('masters: at least twelve, each with own words and a scan', () {
    _einmalig(meister.map((m) => m.id));
    expect(meister.length, greaterThanOrEqualTo(12));
    for (final m in meister) {
      _bild(m.bild);
      _quellen(m.quellen);
      expect(m.worte, isNotEmpty);
      expect([meisterChristen, meisterSufis, meisterIndien], contains(m.woher));
      for (final w in m.worte) {
        _fund(w.fund);
        expect(w.original, isNotEmpty);
        expect(w.deutsch, isNotEmpty);
      }
    }
  });

  test('near death: features, both sides and the help text', () {
    _einmalig(nahtodBerichte.map((b) => b.id));
    for (final b in nahtodBerichte) {
      _quellen(b.quellen);
      if (b.bild != null) _bild(b.bild!);
      if (b.fund != null) _fund(b.fund!);
      expect(b.zurVorsicht, isNotEmpty);
      expect(b.merkmale, isNotEmpty);
      expect(nahtodMerkmale.keys, containsAll(b.merkmale.keys));
      if (b.weiter.startsWith('lehre:')) {
        expect(alleLehren.map((l) => l.id), contains(b.weiter.substring(6)));
      }
    }
    for (final k in nahtodMerkmale.keys) {
      expect(nahtodMit({k}), isNotEmpty, reason: k);
    }
    expect(nahtodMit({'ruhe', 'rueckblick'}).map((b) => b.id),
        containsAll(['beaufort', 'heim_1892']));
    expect(nahtodErklaerungen.map((e) => e.seite).toSet(),
        {nahtodSeiteGehirn, nahtodSeiteMehr});
    expect(nahtodHilfe.known, contains('0800 111 0 111'));
  });

  group('dream books', () {
    test('every reading names book and page', () {
      _einmalig(traumBilder.map((b) => b.id));
      for (final q in traumQuellen) {
        if (q.bild != null) _bild(q.bild!);
        expect(traumBilder.any((b) => b.deutungen.any((d) => d.quelle == q)),
            isTrue,
            reason: q.name);
      }
      for (final b in traumBilder) {
        expect(b.deutungen, isNotEmpty, reason: b.id);
        for (final d in b.deutungen) {
          _fund(d.quelle.fund(d.seite));
          expect(d.text, isNotEmpty);
        }
      }
    });

    test('a picture is found by each of its own words', () {
      for (final b in traumBilder) {
        for (final w in b.worte) {
          expect(traumBilderIn('Ich sah $w.').map((x) => x.id), contains(b.id),
              reason: w);
        }
      }
    });

    test('a whole dream finds its pictures and nothing else', () {
      List<String> ids(String t) => [for (final b in traumBilderIn(t)) b.id];
      expect(
          ids('Ich stand am Meer, eine Schlange kam und mir fielen die Zähne '
              'aus.'),
          containsAll(['meer', 'schlange', 'zahn']));
      expect(ids('Ich saß am Tisch und las.'), isEmpty);
    });
  });

  group('blind test', () {
    test('the pool is large, pictures exist with author and licence', () {
      _einmalig(rvZiele.map((z) => z.id));
      expect(rvZiele.length, greaterThanOrEqualTo(40));
      expect(rvZiele.map((z) => z.art).toSet().length, greaterThan(rvAuswahl));
      for (final z in rvZiele) {
        final f = File('pages_extra/${z.datei}');
        expect(f.existsSync(), isTrue, reason: z.datei);
        expect(f.lengthSync(), lessThan(260 * 1024));
        expect(z.herkunft, matches(RegExp('CC|gemeinfrei')), reason: z.id);
        expect(z.url, startsWith('https://commons.wikimedia.org/'));
      }
      for (final a in rvAkten) {
        _fund(a.fund);
        expect(a.erklaerungen, isNotEmpty);
      }
    });

    test('four different motifs, the target among them, place by chance', () {
      final r = Random(7);
      final plaetze = List.filled(rvAuswahl, 0);
      for (var i = 0; i < 2000; i++) {
        final runde = RvRunde.neu(r);
        expect(runde.bilder.map((b) => b.art).toSet(), hasLength(rvAuswahl));
        plaetze[runde.ziel]++;
      }
      for (final n in plaetze) {
        expect(n, inInclusiveRange(420, 580));
      }
    });

    test('the seal fits only the sealed target', () {
      final runde = RvRunde.neu(Random(3));
      expect(runde.siegel, hasLength(64));
      expect(RvRunde.passt(runde.klartext, runde.siegel), isTrue);
      final anders = RvRunde(
          bilder: runde.bilder,
          ziel: (runde.ziel + 1) % rvAuswahl,
          salz: runde.salz);
      expect(RvRunde.passt(anders.klartext, runde.siegel), isFalse);
    });

    test('chance is the exact binomial tail', () {
      expect(const RvStatistik(1, 1).zufall, closeTo(0.25, 1e-9));
      expect(const RvStatistik(2, 1).zufall, closeTo(0.4375, 1e-9));
      expect(const RvStatistik(4, 4).zufall, closeTo(0.00390625, 1e-9));
      expect(const RvStatistik(20, 5).zufall, closeTo(0.5852, 1e-3));
      expect(const RvStatistik(20, 10).zufall, closeTo(0.01386, 1e-4));
      expect(const RvStatistik(3000, 750).zufall, closeTo(0.5, 0.02));
      expect(const RvStatistik(5, 0).zufall, 1);
    });

    test('the words stay honest', () {
      expect(const RvStatistik(0, 0).erklaerung, contains('einen von vier'));
      expect(const RvStatistik(5, 5).erklaerung, contains('noch nichts'));
      expect(const RvStatistik(40, 10).erklaerung, contains('Zufalls'));
      expect(const RvStatistik(40, 20).erklaerung, contains('Ein Beweis ist'));
    });

    test('rounds are kept, left rounds are counted, all can be deleted',
        () async {
      const s = RvSpeicher();
      await s.merkeAufgedeckt();
      await s.merkeAufgedeckt();
      var v = await s.speichere(RvDurchgang(
          wann: DateTime(2026), ziel: 'z01', wahl: 'z01', notiz: 'rund'));
      expect(v.durchgaenge.single.treffer, isTrue);
      expect(v.durchgaenge.single.notiz, 'rund');
      expect(RvStatistik.aus(v).abgebrochen, 1);
      await s.loesche();
      v = await s.lade();
      expect(v.durchgaenge, isEmpty);
      expect(v.aufgedeckt, 0);
    });
  });
}
