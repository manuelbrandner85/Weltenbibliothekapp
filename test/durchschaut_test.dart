import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/everyday_tricks.dart';
import 'package:weltenbibliothek/data/vorhang/bilder_luegen.dart';
import 'package:weltenbibliothek/screens/vorhang/bilder_luegen_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/manipulation_detector_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/quellen_muster_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/see_through_screen.dart';

Future<void> _zeige(WidgetTester t, Widget seite) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 9000);
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    key: UniqueKey(),
    home: MediaQuery(
      data: const MediaQueryData(
          size: Size(360, 9000), textScaler: TextScaler.linear(1.3)),
      child: seite,
    ),
  ));
  await t.pump(const Duration(milliseconds: 400));
  expect(t.takeException(), isNull);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('30 Szenen, jede Antwort hat eine Folge', () {
    expect(trickScenes, hasLength(30));
    expect(trickScenes.map((s) => s.title).toSet(), hasLength(30));
    for (final s in trickScenes) {
      expect(s.choices, hasLength(3), reason: s.title);
      expect(s.folgen.keys.toSet(), s.choices.toSet(), reason: s.title);
      expect(s.choices.every(tricks.containsKey), isTrue, reason: s.title);
      expect(s.ki == null, s.picture.isNotEmpty, reason: s.title);
    }
    for (final t in tricks.values) {
      expect(t.answers, hasLength(3), reason: t.name);
    }
  });

  test('Bildpaare haben Stellen im Bild und https-Quellen', () {
    expect(bildPaare.map((p) => p.id).toSet(), hasLength(bildPaare.length));
    for (final p in bildPaare) {
      expect(p.stellen, isNotEmpty);
      for (final s in p.stellen) {
        expect(s.links >= 0 && s.links < s.rechts && s.rechts <= 1, isTrue);
        expect(s.oben >= 0 && s.oben < s.unten && s.unten <= 1, isTrue);
      }
      for (final u in [
        p.vorher.url,
        p.nachher.url,
        ...p.quellen.map((q) => q.url)
      ]) {
        expect(Uri.parse(u).scheme, 'https', reason: u);
      }
    }
  });

  testWidgets('eine falsche Wahl zeigt alle drei Folgen', (t) async {
    await _zeige(t, const SeeThroughScreen());
    final s = trickScenes.first;
    await t.tap(find.text(tricks[s.wrong.first]!.name));
    await t.pump();
    for (final f in s.folgen.values) {
      expect(find.textContaining(f, findRichText: true), findsOneWidget);
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('im Foto antippen findet die veränderte Stelle', (t) async {
    final p = bildPaare.first;
    await _zeige(
        t, Scaffold(body: SingleChildScrollView(child: BildPaarKarte(p))));
    final bild = t.getRect(find.byType(GestureDetector).first);
    await t.tapAt(bild.topLeft + const Offset(6, 6));
    await t.pump();
    expect(find.textContaining('Hier hat sich nichts'), findsOneWidget);
    final s = p.stellen.first;
    await t.tapAt(bild.topLeft +
        Offset(bild.width * (s.links + s.rechts) / 2,
            bild.height * (s.oben + s.unten) / 2));
    await t.pump();
    expect(find.text('Gefunden.'), findsOneWidget);
    expect(find.text(p.loesung), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('ganze Seiten auf 360 px', (t) async {
    await _zeige(t, const BilderLuegenScreen());
    await _zeige(
        t,
        const ManipulationDetectorScreen(
            initialText: 'Hallo Mama, das ist meine neue Nummer. Kannst du '
                'mir das auslegen?'));
    expect(find.textContaining('116 116'), findsWidgets);
    await _zeige(t, const QuellenMusterScreen(initialListe: []));
    expect(find.textContaining('Dieses Beispiel ist erfunden'), findsOneWidget);
  });
}
