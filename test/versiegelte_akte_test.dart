// "Die versiegelte Akte": data, weeks, answers, points and the page.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/versiegelt/versiegelte_akte.dart';
import 'package:weltenbibliothek/data/versiegelt/versiegelte_akten.dart';
import 'package:weltenbibliothek/screens/shared/versiegelt/versiegelte_akte_inhalt_screen.dart';
import 'package:weltenbibliothek/screens/shared/versiegelt/versiegelte_akte_screen.dart';
import 'package:weltenbibliothek/services/versiegelte_akte_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('sixteen complete files, four for each world, in turns', () {
    expect(versiegelteAkten, hasLength(greaterThanOrEqualTo(16)));
    const reihe = ['materie', 'energie', 'vorhang', 'ursprung'];
    for (var i = 0; i < versiegelteAkten.length; i++) {
      expect(versiegelteAkten[i].welt, reihe[i % 4]);
    }
    final ids = versiegelteAkten.map((a) => a.id).toSet();
    final zeichen = versiegelteAkten.map((a) => a.zeichen).toSet();
    expect(ids, hasLength(versiegelteAkten.length));
    expect(zeichen, hasLength(versiegelteAkten.length));
    for (final a in versiegelteAkten) {
      for (final t in [
        a.andeutung,
        a.raetsel,
        a.aufloesung,
        a.titel,
        a.zeit,
        a.kurz,
        a.erzaehlt,
        a.belegt,
      ]) {
        expect(t.trim(), isNotEmpty, reason: a.id);
      }
      expect(a.tipps, hasLength(2), reason: a.id);
      expect(a.loesungen, isNotEmpty, reason: a.id);
      expect(a.abschnitte.length, greaterThanOrEqualTo(3), reason: a.id);
      expect(a.originale, isNotEmpty, reason: a.id);
      expect(a.quellen, isNotEmpty, reason: a.id);
      for (final w in a.originale) {
        expect(w.url, startsWith('https://'));
        expect(w.manifest, startsWith('https://'));
        expect(w.satz, isNotEmpty);
      }
      for (final q in a.quellen) {
        expect(q.url, startsWith('https://'));
      }
    }
  });

  test('every picture is there, small enough and names its origin', () {
    for (final a in versiegelteAkten) {
      expect(a.raetselBilder, isNotEmpty, reason: a.id);
      for (final b in [
        ...a.raetselBilder,
        for (final s in a.abschnitte) ...s.bilder,
      ]) {
        final f = File('pages_extra/${b.datei}');
        expect(f.existsSync(), isTrue, reason: b.datei);
        expect(f.lengthSync(), lessThan(210 * 1024), reason: b.datei);
        expect(b.text, isNotEmpty);
        expect(b.herkunft, isNotEmpty);
        expect(b.url, startsWith('https://'));
      }
    }
  });

  test('the sealed cover does not give the answer away', () {
    for (final a in versiegelteAkten) {
      final offen = [
        a.andeutung,
        a.raetsel,
        for (final b in a.raetselBilder) b.text,
      ].map((t) => raetselForm(t)).join(' ');
      for (final l in [a.loesungen.first]) {
        final form = raetselForm(l);
        if (form.length < 4) continue;
        expect(offen, isNot(contains(form)), reason: '${a.id}: $l');
      }
    }
  });

  test('answers are judged kindly but not blindly', () {
    VersiegelteAkte akte(String id) =>
        versiegelteAkten.firstWhere((a) => a.id == id);
    expect(akte('marsschrift').passt(' Lumière! '), isTrue);
    expect(akte('marsschrift').passt('LUMIERE'), isTrue);
    expect(akte('cornflakes').passt('futsches'), isTrue);
    expect(akte('lusitania_medaille').passt('Zwei Tage'), isTrue);
    expect(akte('halsband').passt('de  France'), isTrue);
    expect(akte('oera_linda').passt('Wr-alda'), isTrue);
    expect(akte('mary_toft').passt('Häschen'), isTrue);
    expect(akte('kensington').passt('1326'), isFalse);
    expect(akte('kensington').passt(''), isFalse);
    expect(akte('kensington').passt('?!'), isFalse);
  });

  test('German time decides when a week begins', () {
    // Winter: Monday begins at 23:00 UTC on Sunday.
    expect(VersiegelteWoche(DateTime.utc(2026, 12, 20, 22, 59)).nummer, 0);
    expect(VersiegelteWoche(DateTime.utc(2026, 12, 20, 23)).nummer, 1);
    // Summer: already at 22:00 UTC.
    final vor = VersiegelteWoche(DateTime.utc(2027, 7, 4, 21, 59)).nummer;
    expect(VersiegelteWoche(DateTime.utc(2027, 7, 4, 22)).nummer, vor + 1);
    expect(deutscheZeit(DateTime.utc(2027, 3, 28, 0, 59)).hour, 1);
    expect(deutscheZeit(DateTime.utc(2027, 3, 28, 1)).hour, 3);
    expect(deutscheZeit(DateTime.utc(2027, 10, 31, 0, 59)).hour, 2);
    expect(deutscheZeit(DateTime.utc(2027, 10, 31, 1)).hour, 2);
  });

  test('ISO weeks at the turn of the year', () {
    expect(kalenderwoche(DateTime.utc(2026, 12, 20, 12)), 51);
    expect(kalenderwoche(DateTime.utc(2027, 1, 1, 12)), 53);
    expect(kalenderwoche(DateTime.utc(2027, 1, 4, 12)), 1);
    expect(kalenderwoche(DateTime.utc(2024, 12, 30, 12)), 1);
  });

  test('earlier files stay open and the row starts again', () {
    VersiegelteWoche woche(int n) =>
        VersiegelteWoche(DateTime.utc(2026, 12, 14 + 7 * n, 12));
    final n = versiegelteAkten.length;
    expect(woche(-5).akte.id, versiegelteAkten.first.id);
    expect(woche(0).fruehere, isEmpty);
    expect(woche(3).fruehere.map((a) => a.id),
        [2, 1, 0].map((i) => versiegelteAkten[i].id));
    expect(woche(n - 1).fruehere, hasLength(n - 1));
    expect(woche(n - 1).schonEinmalOffen, isFalse);
    final zweite = woche(n);
    expect(zweite.akte.id, versiegelteAkten.first.id);
    expect(zweite.schonEinmalOffen, isTrue);
    expect(zweite.fruehere, hasLength(n));
    expect(woche(5 * n + 2).fruehere.map((a) => a.id).toSet(), hasLength(n));
  });

  test('a file is solved only once', () async {
    final a = versiegelteAkten.first;
    expect(await VersiegelteAkteService.loesen(a), isTrue);
    expect(await VersiegelteAkteService.loesen(a), isFalse);
    expect(await VersiegelteAkteService.geloest(), {a.id});
  });

  void schmal(WidgetTester tester, {double height = 6000}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(360, height);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  testWidgets('hints, a wrong and the right answer', (tester) async {
    schmal(tester);
    final jetzt = DateTime.utc(2026, 12, 22, 12);
    final akte = VersiegelteWoche(jetzt).akte;
    await tester.pumpWidget(MaterialApp(
        home: VersiegelteAkteScreen(world: WBWorld.energie, jetzt: jetzt)));
    await tester.pumpAndSettle();
    expect(find.text('Akte ${akte.zeichen}'), findsOneWidget);
    expect(find.text(akte.titel), findsNothing);
    expect(find.text('Frühere Akten'), findsOneWidget);
    expect(find.text(versiegelteAkten.first.titel), findsOneWidget);

    await tester.tap(find.text('Einen Tipp zeigen'));
    await tester.pump();
    await tester.tap(find.text('Noch ein Tipp'));
    await tester.pump();
    expect(find.text('Noch ein Tipp'), findsNothing);
    expect(find.textContaining('Tipp 2:'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'falsch');
    await tester.tap(find.text('Siegel brechen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Das passt noch nicht'), findsOneWidget);

    await tester.enterText(find.byType(TextField), akte.loesungen.first);
    await tester.tap(find.text('Siegel brechen'));
    await tester.pumpAndSettle();
    expect(find.text(akte.titel), findsOneWidget);
    expect(find.textContaining('30 Punkte'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('in the second round the file can be read at once',
      (tester) async {
    schmal(tester, height: 9000);
    final jetzt =
        DateTime.utc(2026, 12, 15 + 7 * versiegelteAkten.length, 12);
    await tester.pumpWidget(MaterialApp(
        home: VersiegelteAkteScreen(world: WBWorld.materie, jetzt: jetzt)));
    await tester.pumpAndSettle();
    expect(find.text('Ohne Rätsel lesen'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every opened file fits a narrow phone with large type',
      (tester) async {
    schmal(tester, height: 12000);
    for (final a in versiegelteAkten) {
      await tester.pumpWidget(MaterialApp(
          home: VersiegelteAkteInhaltScreen(
              key: ValueKey(a.id), world: WBWorld.vorhang, akte: a)));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Was belegt ist'), findsOneWidget, reason: a.id);
      expect(find.text('So löst sich das Rätsel'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: a.id);
    }
  });
}
