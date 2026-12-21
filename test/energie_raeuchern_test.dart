import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/raeuchern_bilder.dart';
import 'package:weltenbibliothek/data/energie/raeuchern_daten.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/raeuchern_ritual_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/raeuchern_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/raeuchern_stoff_screen.dart';
import 'package:weltenbibliothek/services/energie/raeuchern_ablage.dart';

Future<void> _zeig(WidgetTester tester, Widget seite) async {
  const hoehe = 9000.0;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, hoehe);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, hoehe),
        textScaler: TextScaler.linear(1.3),
      ),
      child: seite,
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(tester.takeException(), isNull);
}

Future<void> _tipp(WidgetTester tester, Finder ziel) async {
  await tester.tap(ziel);
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(tester.takeException(), isNull);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('mindestens 25 Stoffe mit Foto, Text und Quelle', () {
    expect(raeucherStoffe.length, greaterThanOrEqualTo(25));
    expect(raeucherStoffe.map((s) => s.id).toSet(),
        hasLength(raeucherStoffe.length));
    for (final s in raeucherStoffe) {
      final b = raeucherBild(s);
      expect(b, isNotNull, reason: s.id);
      expect(File('pages_extra/${b!.datei}').existsSync(), isTrue,
          reason: s.id);
      expect(b.herkunft, matches(RegExp('CC|gemeinfrei|Public domain')),
          reason: s.id);
      expect(s.fuer, isNotEmpty, reason: s.id);
      expect(s.quellen, isNotEmpty, reason: s.id);
      for (final q in s.quellen) {
        expect(q.url, startsWith('https://'), reason: s.id);
      }
      if (s.pflanze != null) {
        expect(raeucherPflanze(s), isNotNull, reason: s.id);
      }
    }
  });

  test('nur Harze brauchen Kohle', () {
    for (final s in raeucherStoffe) {
      expect(s.kohle, s.art == RaeucherArt.harz, reason: s.id);
    }
  });

  test('für jede Absicht gibt es eine Mischung, mit und ohne Kohle', () {
    for (final a in Absicht.values) {
      for (final kohle in [true, false]) {
        final m = mischeFuer(a, kohle: kohle);
        expect(m.length, inInclusiveRange(2, 3), reason: a.label);
        for (final t in m) {
          expect(t.stoff.fuer, contains(a));
          if (!kohle) expect(t.stoff.kohle, isFalse);
          expect(t.stoff.id, isNot('weisser_salbei'));
        }
      }
    }
  });

  test('der Vorrat kommt zuerst', () {
    final m = mischeFuer(Absicht.klaeren, vorrat: {'mastix', 'rosmarin'});
    expect(m.first.stoff.id, 'mastix');
    expect(m[1].stoff.id, 'rosmarin');
  });

  test('das Ritual lüftet und löscht am Ende, Kohle nur bei Harz', () {
    for (final kohle in [true, false]) {
      final r = raeucherRitual(
          Absicht.dank, mischeFuer(Absicht.dank, kohle: kohle));
      expect(r.any((s) => s.titel == 'Kohle anzünden'), kohle);
      expect(r[r.length - 2].titel, 'Weit lüften');
      expect(r.last.titel, 'Glut löschen');
    }
  });

  test('Vorrat und Mischungen bleiben', () async {
    expect(await RaeuchernAblage.setVorrat({'salbei', 'gibtsnicht'}), isTrue);
    expect(await RaeuchernAblage.vorrat(), {'salbei'});
    final m = GemerkteMischung(DateTime(2026, 12, 21), Absicht.ruhe,
        mischeFuer(Absicht.ruhe));
    expect(await RaeuchernAblage.merke(m), isTrue);
    final alle = await RaeuchernAblage.mischungen();
    expect(alle.single.absicht, Absicht.ruhe);
    expect({for (final t in alle.single.teile) t.stoff.id},
        {for (final t in m.teile) t.stoff.id});
    expect(await RaeuchernAblage.loesche(alle.single), isTrue);
    expect(await RaeuchernAblage.mischungen(), isEmpty);
  });

  test('Fotos und Quellen im Wissen', () {
    for (final b in raeuchernBilder.values) {
      expect(File('pages_extra/${b.datei}').existsSync(), isTrue,
          reason: b.datei);
    }
    for (final k in raeucherWissen) {
      expect(k.quellen, isNotEmpty, reason: k.titel);
      if (k.bild != null) expect(raeuchernBilder, contains(k.bild));
    }
  });

  for (var i = 0; i < 4; i++) {
    testWidgets('Reiter $i passt auf ein schmales Handy',
        (t) => _zeig(t, RaeuchernScreen(reiter: i)));
  }

  testWidgets('das Ritual öffnet erst nach der Sicherheitsprüfung',
      (t) async {
    await _zeig(
        t,
        RaeucherRitualScreen(
            absicht: Absicht.klaeren,
            mischung: mischeFuer(Absicht.klaeren)));
    await _tipp(t, find.text('Ritual öffnen'));
    expect(find.text('Starten'), findsNothing);
    for (final p in raeucherPruefung) {
      await _tipp(t, find.text(p));
    }
    await _tipp(t, find.text('Ritual öffnen'));
    expect(find.text('Starten'), findsOneWidget);
  });

  testWidgets('ein Stoff kommt in den Vorrat', (t) async {
    await _zeig(t, RaeucherStoffScreen(stoff: raeucherStoff('salbei')));
    await _tipp(t, find.text('Habe ich zu Hause'));
    expect(await RaeuchernAblage.vorrat(), {'salbei'});
  });
}
