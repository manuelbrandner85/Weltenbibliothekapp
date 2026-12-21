import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/geistversuche.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/geistversuche_akte_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/geistversuche_gedanken_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/geistversuche_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/geistversuche_zufall_screen.dart';
import 'package:weltenbibliothek/services/energie/geistversuche_speicher.dart';
import 'package:weltenbibliothek/services/rv_blindversuch.dart';

ZufallsLauf _lauf(bool hoch, List<int> reihen) =>
    ZufallsLauf(wann: DateTime(2026, 12, 21), hoch: hoch, reihen: reihen);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('thirteen complete files, each in one part of the overview', () {
    expect(geistVersuche.length, 13);
    expect(geistVersuche.map((v) => v.id).toSet().length, 13);
    expect([for (final t in GvTeil.values) ...t.versuche], geistVersuche);
    for (final v in geistVersuche) {
      expect(v.erzaehlung.length, greaterThanOrEqualTo(3), reason: v.id);
      expect(v.stationen, isNotEmpty, reason: v.id);
      expect(v.dokumente, isNotEmpty, reason: v.id);
      expect(v.offen, isNotEmpty, reason: v.id);
      expect(v.uebungen, isNotEmpty, reason: v.id);
      for (final t in [v.andere, v.offiziell, v.heisst, v.tun]) {
        expect(t.trim(), isNotEmpty, reason: v.id);
      }
      for (final q in v.quellen) {
        expect(q.url, startsWith('https://'), reason: v.id);
      }
      for (final d in v.dokumente) {
        expect(d.url, startsWith('https://'), reason: d.titel);
        // A foreign quote never stands without its translation.
        expect(d.zitat.isEmpty, d.deutsch.isEmpty, reason: d.titel);
      }
      final bilder = [
        v.bild,
        for (final d in v.dokumente)
          if (d.bild != null) d.bild!,
      ];
      for (final b in bilder) {
        final datei = File('pages_extra/${b.datei}');
        expect(datei.existsSync(), isTrue, reason: b.datei);
        expect(datei.lengthSync(), lessThan(260 * 1024), reason: b.datei);
        expect(b.herkunft.trim(), isNotEmpty, reason: b.datei);
      }
    }
    expect(geistVersuchMitId('mars')!.jahr, 1984);
    expect(geistVersuchMitId('gibtesnicht'), isNull);
  });

  test('time line runs forward and keeps every event', () {
    final linie = geistZeitlinie();
    expect(linie.length,
        geistVersuche.fold<int>(0, (n, v) => n + v.stationen.length));
    for (var i = 1; i < linie.length; i++) {
      expect(linie[i].station.jahr,
          greaterThanOrEqualTo(linie[i - 1].station.jahr));
    }
  });

  test('coins are counted in the wished direction', () {
    final hoch = _lauf(true, [110, 95]);
    expect(hoch.treffer, 205);
    expect(hoch.verlauf, [0, 10, 5]);
    expect(hoch.fertig, isFalse);
    final tief = _lauf(false, [110, 95]);
    expect(tief.treffer, 195);
    expect(tief.verlauf, [0, -10, -5]);

    final b = ZufallsBilanz.aus([hoch, tief]);
    expect(b.muenzen, 800);
    expect(b.treffer, 400);
    expect(b.z, 0);
    expect(b.glueck, closeTo(0.5, 1e-6));
    expect(const ZufallsBilanz(0, 0).prozent, 50);
    // 10000 coins, 5098 hits: z = 1.96, one-sided 2.5 percent.
    const weit = ZufallsBilanz(10000, 5098);
    expect(weit.z, closeTo(1.96, 1e-9));
    expect(weit.glueck, closeTo(0.025, 1e-4));
    expect(const ZufallsBilanz(10000, 4902).glueck, closeTo(0.975, 1e-4));
  });

  test('the machine itself has no favourite', () {
    final zufall = Random(5);
    var einsen = 0;
    for (var i = 0; i < 1000; i++) {
      final r = gvReihe(zufall);
      expect(r, inInclusiveRange(0, gvMuenzen));
      einsen += r;
    }
    expect(einsen / (1000 * gvMuenzen), closeTo(0.5, 0.005));
  });

  test('runs and rounds are kept, an empty run is not', () async {
    await GeistSpeicher.merkeLauf(_lauf(true, const []));
    expect(await GeistSpeicher.laeufe(), isEmpty);
    await GeistSpeicher.merkeLauf(_lauf(false, const [90, 101]));
    final l = (await GeistSpeicher.laeufe()).single;
    expect(l.hoch, isFalse);
    expect(l.reihen, [90, 101]);

    await GeistSpeicher.merkeRunde(GedankenRunde(
        wann: DateTime(2026, 12, 21), ziel: 'z01', wahl: 'z01'));
    await GeistSpeicher.merkeRunde(GedankenRunde(
        wann: DateTime(2026, 12, 21), ziel: 'z02', wahl: 'z01'));
    final b = gedankenBilanz(await GeistSpeicher.runden());
    expect(b.anzahl, 2);
    expect(b.treffer, 1);
  });

  testWidgets('a whole run of chance is played and saved', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(400, 3000);
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
        home: ZufallScreen(
            zufall: Random(1), takt: const Duration(seconds: 1))));
    await t.pump();
    await t.tap(find.text('Viele Einsen'));
    await t.pump();
    await t.tap(find.text('Lauf beginnen'));
    await t.pump();
    expect(find.text('Wünsch dir Einsen'), findsOneWidget);
    for (var i = 0; i < gvReihen; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await t.pump();
    await t.pump();
    expect(find.text('Noch ein Lauf'), findsOneWidget);
    final alle = await GeistSpeicher.laeufe();
    expect(alle.single.fertig, isTrue);
  });

  testWidgets('leaving a run early still counts it', (t) async {
    await t.pumpWidget(MaterialApp(
        home: ZufallScreen(
            zufall: Random(1), takt: const Duration(seconds: 1))));
    await t.pump();
    await t.ensureVisible(find.text('Viele Nullen'));
    await t.tap(find.text('Viele Nullen'));
    await t.pump();
    await t.ensureVisible(find.text('Lauf beginnen'));
    await t.pump();
    await t.tap(find.text('Lauf beginnen'));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await t.pump();
    final alle = await GeistSpeicher.laeufe();
    expect(alle.single.reihen.length, 2);
  });

  testWidgets('a picture goes from one person to the other', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(400, 3000);
    addTearDown(t.view.reset);
    final runde = RvRunde.neu(Random(4));
    await t.pumpWidget(MaterialApp(
        home: GedankenScreen(neueRunde: () => runde, sekunden: 3)));
    await t.pump();
    await t.tap(find.text('Ich bin der Sender'));
    await t.pump();
    expect(find.text(runde.zielBild.text), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    // The target is out of sight before the phone changes hands.
    expect(find.text(runde.zielBild.text), findsNothing);
    await t.tap(find.text('Vier Bilder zeigen'));
    await t.pump();
    for (final z in runde.bilder) {
      expect(find.text(z.text), findsOneWidget);
    }
    await t.tap(find.text(runde.zielBild.text));
    await t.pump();
    await t.pump();
    expect(find.text('Getroffen.'), findsOneWidget);
    expect((await GeistSpeicher.runden()).single.treffer, isTrue);
  });

  testWidgets('every page fits a narrow phone with large letters', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 16000);
    addTearDown(t.view.reset);
    Future<void> zeige(Widget seite) async {
      await t.pumpWidget(MaterialApp(
        key: UniqueKey(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: seite,
      ));
      await t.pump(const Duration(milliseconds: 400));
      expect(t.takeException(), isNull);
    }

    await zeige(const GeistversucheScreen());
    await zeige(const ZufallScreen());
    for (final s in GedankenSchritt.values) {
      await zeige(
          GedankenScreen(schritt: s, neueRunde: () => RvRunde.neu(Random(2))));
    }
    for (final v in geistVersuche) {
      await zeige(GeistAkteScreen(versuch: v));
      expect(find.text(v.titel), findsWidgets);
    }
  });
}
