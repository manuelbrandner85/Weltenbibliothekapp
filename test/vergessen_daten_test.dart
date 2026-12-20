// Data of "Vergessenes Wissen" and "Versunkene Zeiten": complete, with
// sources, and every picture and recording really there.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/buecher/buch_katalog.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/fund.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/kuesten.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/raetsel_geraete.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/sprachen.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/tafeln.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/verbotene_buecher.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/verlorene_bibliotheken.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/versunkene_orte.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/verworfene_entdeckungen.dart';

void _da(String pfad) =>
    expect(File('pages_extra/$pfad').existsSync(), isTrue, reason: pfad);

void _https(String url) {
  final u = Uri.tryParse(url);
  expect(u?.scheme, 'https', reason: url);
  expect(u?.host, isNotEmpty, reason: url);
}

void _bild(FundBild b) {
  _da(b.pfad);
  expect(b.text, isNotEmpty);
  expect(b.urheber, isNotEmpty, reason: b.datei);
  expect(b.lizenz, matches(RegExp('^(CC|gemeinfrei|Public domain)')),
      reason: b.datei);
  _https(b.url);
}

void main() {
  final alle = {
    'verboten': verboteneBuecher,
    'bibliotheken': verloreneBibliotheken,
    'geraete': raetselGeraete,
    'entdeckungen': verworfeneEntdeckungen,
    'orte': versunkeneOrte,
  };

  for (final e in alle.entries) {
    test('${e.key}: complete, unique and with sources', () {
      expect(e.value.map((f) => f.id).toSet(), hasLength(e.value.length));
      for (final f in e.value) {
        expect(f.titel, isNotEmpty, reason: f.id);
        expect(f.zeit, isNotEmpty, reason: f.id);
        expect(f.kurz, isNotEmpty, reason: f.id);
        expect(f.abschnitte, isNotEmpty, reason: f.id);
        expect(f.quellen, isNotEmpty, reason: f.id);
        f.bilder.forEach(_bild);
        for (final q in f.quellen) {
          _https(q.url);
        }
        for (final o in f.originale) {
          _https(o.url);
          _https(o.manifest);
        }
        for (final b in f.buecher) {
          expect(buchMitId(b), isNotNull, reason: '${f.id}: $b');
        }
        final d = f.drehung;
        if (d != null) {
          for (var i = 0; i < d.bilder; i++) {
            _da(d.pfad(i));
          }
        }
      }
    });
  }

  test('every forbidden book can be read', () {
    for (final f in verboteneBuecher) {
      expect(f.originale.length + f.buecher.length, greaterThan(0),
          reason: f.id);
    }
  });

  test('every device shows more than one explanation', () {
    for (final f in raetselGeraete) {
      expect(f.deutungen.length, greaterThan(1), reason: f.id);
      for (final d in f.deutungen) {
        expect(
            [d.titel, d.dafuer, d.dagegen, d.stand], everyElement(isNotEmpty),
            reason: f.id);
      }
    }
  });

  test('the guessing game has both kinds and known ids', () {
    final ids = verworfeneEntdeckungen.map((f) => f.id).toSet();
    expect(ids.containsAll(bestaetigt), isTrue);
    expect(bestaetigt.length, greaterThanOrEqualTo(5));
    expect(ids.length - bestaetigt.length, greaterThanOrEqualTo(5));
  });

  test('every sunken place has its maps', () {
    expect(kuestenKarten.keys.toSet(), versunkeneOrte.map((f) => f.id).toSet());
    for (final k in kuestenKarten.values) {
      expect(k.start, inInclusiveRange(0, kuestenStaende.length - 1));
      for (var i = 0; i < kuestenStaende.length; i++) {
        _da(k.pfad(i));
      }
    }
    // From the ice age to today the sea only rose.
    for (var i = 1; i < kuestenStaende.length; i++) {
      expect(kuestenStaende[i].vorJahren,
          lessThan(kuestenStaende[i - 1].vorJahren));
      expect(kuestenStaende[i].meter, greaterThan(kuestenStaende[i - 1].meter));
    }
  });

  test('tablets: at least six, every word with sound and meaning', () {
    expect(keilschriftTafeln.length, greaterThanOrEqualTo(6));
    expect(keilschriftTafeln.map((t) => t.id).toSet(),
        hasLength(keilschriftTafeln.length));
    for (final t in keilschriftTafeln) {
      _bild(t.bild);
      _https(t.quelle.url);
      expect(t.gesamt, isNotEmpty);
      expect(t.worte.toSet(), hasLength(t.worte.length), reason: t.id);
      for (final z in t.zeilen) {
        expect(z.deutsch, isNotEmpty);
        expect(z.worte, isNotEmpty);
      }
      for (final w in t.worte) {
        expect([w.umschrift, w.laut, w.bedeutung], everyElement(isNotEmpty));
        for (final f in w.felder) {
          expect(f.links, inInclusiveRange(0, f.rechts));
          expect(f.oben, inInclusiveRange(0, f.unten));
          expect(f.rechts, lessThanOrEqualTo(1));
          expect(f.unten, lessThanOrEqualTo(1));
        }
      }
    }
  });

  test('languages: at least twelve, each with recording and licence', () {
    expect(sterbendeSprachen.length, greaterThanOrEqualTo(12));
    expect(sterbendeSprachen.map((s) => s.id).toSet(),
        hasLength(sterbendeSprachen.length));
    for (final s in sterbendeSprachen) {
      _da(s.ton);
      expect([
        s.name,
        s.ort,
        s.sprecher,
        s.text,
        s.tonText,
        s.urheber
      ], everyElement(isNotEmpty), reason: s.id);
      expect(s.wort.isEmpty, s.bedeutung.isEmpty, reason: s.id);
      expect(s.lizenz, matches(RegExp('^(CC BY|CC0|gemeinfrei)')));
      [s.tonQuelle, s.wiki, s.glottolog].forEach(_https);
    }
  });
}
