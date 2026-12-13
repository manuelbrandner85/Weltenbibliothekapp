import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_modell.dart';
import 'package:weltenbibliothek/data/crystal_library.dart';
import 'package:weltenbibliothek/data/enneagramm.dart';
import 'package:weltenbibliothek/data/freud_stellen.dart';
import 'package:weltenbibliothek/data/goetter_bilder.dart';
import 'package:weltenbibliothek/data/goetter_wissen.dart';
import 'package:weltenbibliothek/data/handlinien.dart';
import 'package:weltenbibliothek/data/krafttier_bilder.dart';
import 'package:weltenbibliothek/data/krafttiere.dart';
import 'package:weltenbibliothek/data/kristall_bilder.dart';
import 'package:weltenbibliothek/data/runen_bilder.dart';
import 'package:weltenbibliothek/data/runen_gedicht.dart';
import 'package:weltenbibliothek/data/spirit_tables.dart';
import 'package:weltenbibliothek/data/spirit_ueberlieferung.dart';
import 'package:weltenbibliothek/data/tarot_original.dart';
import 'package:weltenbibliothek/screens/energie/astral_journal_screen.dart';
import 'package:weltenbibliothek/screens/energie/enneagramm_screen.dart';
import 'package:weltenbibliothek/screens/energie/goetter_stammbaum_screen.dart';
import 'package:weltenbibliothek/screens/energie/handlinien_screen.dart';
import 'package:weltenbibliothek/screens/energie/ikigai_screen.dart';
import 'package:weltenbibliothek/screens/energie/krafttiere_screen.dart';
import 'package:weltenbibliothek/screens/energie/merkaba_screen.dart';
import 'package:weltenbibliothek/screens/energie/runen_schatz_screen.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tool_info.dart';
import 'package:weltenbibliothek/services/iging_text.dart';
import 'package:weltenbibliothek/services/selbst_ergebnisse.dart';
import 'package:weltenbibliothek/services/spirit_day.dart';
import 'package:weltenbibliothek/widgets/energie/herkunft_karte.dart';

void _pruefe(AktenBild b) {
  final datei = File('pages_extra/${b.datei}');
  expect(datei.existsSync(), isTrue, reason: b.datei);
  expect(datei.lengthSync(), lessThan(260 * 1024), reason: b.datei);
  expect(b.herkunft, matches(RegExp('CC|gemeinfrei|frei')), reason: b.datei);
  expect(b.url, startsWith('https://commons.wikimedia.org/'), reason: b.datei);
  expect(b.text.trim(), isNotEmpty, reason: b.datei);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('jedes Bild ist da und nennt Urheber und Lizenz', () {
    final bilder = [
      ...kristallBilder.values,
      ...krafttierBilder.values,
      ...goetterBilder.values,
      ...echteBinderunen,
      runenGedichtBild,
      odinAmBaumBild,
      for (final l in herkunftBilder.values) ...l,
      for (final c in tarotDeck) c.original,
    ];
    expect(bilder.length, greaterThan(220));
    bilder.forEach(_pruefe);
  });

  test('jeder Stein ist einmal da und hat sein Foto', () {
    final namen = crystalLibrary.map((c) => c.name).toList();
    expect(namen.toSet(), hasLength(namen.length));
    // No free photo of this stone was found, it keeps the drawn one.
    expect(namen.toSet().difference(kristallBilder.keys.toSet()),
        {'Picasso-Marmor'});
    expect(namen, containsAll(kristallBilder.keys));
  });

  test('I Ging: 64 Zeichen, und nur die gefallenen Linien', () {
    final zeichen = parseIGing(File(igingAsset).readAsStringSync());
    expect(zeichen, hasLength(64));
    for (final (i, z) in zeichen.indexed) {
      expect(z.urteil.trim(), isNotEmpty, reason: '${i + 1}');
      expect(z.bild.trim(), isNotEmpty, reason: '${i + 1}');
      expect(z.linien, hasLength(i < 2 ? 7 : 6), reason: '${i + 1}');
    }
    expect(zeichen[2].gefallene([7, 8, 7, 8, 7, 8]), isEmpty);
    expect(
        zeichen[2].gefallene([6, 8, 7, 8, 9, 8]).map((l) => l.stelle), [0, 4]);
    expect(zeichen[0].gefallene([9, 9, 9, 9, 9, 9]).single.stelle, isNull);
    expect(zeichen[2].gefallene([9, 6, 9, 6, 9, 6]), hasLength(6));
  });

  test('Tarot: jede der 78 Karten hat Bildtext und sechs Deutungen', () {
    expect(tarotDeutungen, hasLength(78));
    for (final c in tarotDeck) {
      final d = c.deutung;
      for (final t in [
        d.bild,
        for (final r in [d.aufrecht, d.umgekehrt]) ...[
          r.liebe,
          r.arbeit,
          r.rat
        ],
      ]) {
        expect(t.trim(), isNotEmpty, reason: c.name);
      }
    }
  });

  test('24 Runen haben ihren Vers', () {
    expect(runenVerse, hasLength(24));
    expect(runenVerse.values.map((v) => v.liebe).toSet(), hasLength(24));
  });

  test('der Stammbaum passt zusammen', () {
    for (final e in goetterBaum.entries) {
      expect(goetterFamilien, contains(e.value.familie), reason: e.key);
      for (final p in [...e.value.eltern, ...e.value.partner]) {
        expect(goetterBaum, contains(p), reason: '${e.key}: $p');
      }
      for (final p in e.value.partner) {
        expect(goetterBaum[p]!.partner, contains(e.key),
            reason: '${e.key}: $p');
      }
      expect(e.value.eltern, isNot(contains(e.key)));
      expect(goetterWissen.containsKey(e.key) || e.value.wer.isNotEmpty, isTrue,
          reason: e.key);
    }
    for (final g in goetterBilder.keys) {
      expect(goetterWissen, contains(g));
    }
  });

  test('80 Traumsymbole, die Stellen bei Freud gehören dazu', () {
    final symbole = [
      for (final s in spiritTableFallback('dream_symbols')) s['symbol_key']
    ];
    expect(symbole.length, greaterThanOrEqualTo(80));
    expect(symbole.toSet(), hasLength(symbole.length));
    for (final k in freudStellen.keys) {
      expect(symbole, contains(k));
    }
  });

  test('Krafttiere sind eindeutig und lassen sich suchen', () {
    expect(krafttiere.length, greaterThanOrEqualTo(60));
    expect(krafttiere.map((t) => t.name).toSet(), hasLength(krafttiere.length));
    expect(krafttiereMit('').length, krafttiere.length);
    expect(krafttiereMit('adler').first.name, 'Adler');
    expect(krafttiereMit('xyzq'), isEmpty);
    for (final t in krafttiere) {
      expect(t.naturUrl, startsWith('https://'));
      expect(t.sageUrl, startsWith('https://'));
      expect(t.frage, endsWith('?'));
    }
  });

  test('Enneagramm zählt richtig', () {
    expect(enneagrammTypen, hasLength(9));
    expect({for (var i = 0; i < 36; i++) enneagrammAussage(i)}, hasLength(36));
    // Type 4 clearly first, its neighbour 5 ahead of 3.
    final e = enneagrammAuswerten({
      for (var i = 0; i < 36; i++)
        i: switch (i % 9) { 3 => 3, 4 => 2, 2 => 1, _ => 0 }
    }, DateTime(2026, 12, 13));
    expect(e.typ, 4);
    expect(e.fluegel, 5);
    expect(e.gleichauf, [4]);
    // Type 9 and type 1 are neighbours.
    final rund = enneagrammAuswerten({
      for (var i = 0; i < 36; i++) i: switch (i % 9) { 8 => 3, 0 => 2, _ => 0 }
    }, DateTime(2026, 12, 13));
    expect((rund.typ, rund.fluegel), (9, 1));
  });

  test('Ergebnisse bleiben auf dem Handy', () async {
    await speichereSelbst(handlinienSchluessel, {'herz': 'x'});
    expect((await ladeSelbst(handlinienSchluessel))!.werte, {'herz': 'x'});
    expect(await ladeSelbst(ikigaiSchluessel), isNull);
    expect(SelbstNotiz.lesen('kaputt'), isNull);
    await speichereEnneagramm(
        EnneagrammErgebnis(2, 3, const [2, 7], DateTime(2026)));
    final e = (await ladeEnneagramm())!;
    expect((e.typ, e.fluegel), (2, 3));
    expect(e.gleichauf, [2, 7]);
  });

  test('vier Handlinien mit Deutung und Frage', () {
    expect(handlinien.map((l) => l.id), ['herz', 'kopf', 'leben', 'schicksal']);
    for (final l in handlinien) {
      expect(l.merkmale.length, greaterThanOrEqualTo(3));
      expect(l.frage, endsWith('?'));
    }
  });

  test('die Herkunft passt zu den Werkzeugen', () {
    for (final e in werkzeugHerkunft.entries) {
      expect(kSpiritToolInfo, contains(e.key));
      if (e.value != 'geometrie') {
        expect(ueberlieferungen, contains(e.value), reason: e.key);
      }
    }
    for (final k in herkunftBilder.keys) {
      expect(werkzeugHerkunft.values, contains(k));
    }
    for (final u in ueberlieferungen.values) {
      expect(u.url, startsWith('https://'));
      expect(u.herkunft.trim(), isNotEmpty);
    }
  });

  for (final schrift in [1.0, 1.3]) {
    testWidgets('jede neue Seite passt auf 360 Punkte, Schrift $schrift',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 4000);
      addTearDown(tester.view.reset);
      Future<void> zeige(Widget seite) async {
        await tester.pumpWidget(MaterialApp(
          key: UniqueKey(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(schrift)),
            child: child!,
          ),
          home: seite,
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '$seite');
      }

      await zeige(const HandlinienScreen());
      await tester.tap(find.text(handlinien.first.merkmale.first.form));
      await tester.pump();
      expect(
          find.text(handlinien.first.merkmale.first.deutung), findsOneWidget);
      await zeige(const EnneagrammScreen());
      expect(find.text(enneagrammAussage(0)), findsOneWidget);
      await zeige(const IkigaiScreen());
      await zeige(const KrafttiereScreen());
      await zeige(const MerkabaScreen());
      await zeige(const RunenSchatzScreen());
      for (final start in ['Zeus', 'Thor', 'Horus']) {
        await zeige(GoetterStammbaumScreen(start: start));
      }
      await zeige(const AstralJournalScreen());
      expect(find.text('Deine Einträge'), findsOneWidget);
      for (final k in ueberlieferungen.keys) {
        await zeige(
            Scaffold(body: SingleChildScrollView(child: HerkunftKarte(k))));
      }
    });
  }
}
