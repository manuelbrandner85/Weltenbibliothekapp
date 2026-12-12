import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/buecher/buch_katalog.dart';
import 'package:weltenbibliothek/screens/wissen/buecher/leser.dart';
import 'package:weltenbibliothek/screens/wissen/buecher/leser_blaetter.dart';
import 'package:weltenbibliothek/screens/wissen/buecher/regal.dart';
import 'package:weltenbibliothek/services/buecher_service.dart';

const _satz = 'Es war im Herbst des Jahres, als der Wanderer das alte Haus am '
    'Rande des Waldes fand, und niemand wusste, wer dort gewohnt hatte. ';

BuchKapitel _kapitel(String titel, int start) {
  final bloecke = [
    for (var i = 0; i < 8; i++) BuchBlock('p', (_satz * 3).trim()),
  ];
  return BuchKapitel(
    titel: titel,
    ebene: 1,
    bloecke: bloecke,
    start: start,
    zeichen: bloecke.fold(0, (n, b) => n + b.text.length + 1),
  );
}

BuchInhalt _inhalt() {
  final erstes = _kapitel('Der Weg', 0);
  final zweites = _kapitel('Das Haus', erstes.zeichen);
  return BuchInhalt(
    id: 'darwin_arten',
    titel: 'Beispiel',
    zeichen: erstes.zeichen + zweites.zeichen,
    kapitel: [erstes, zweites],
  );
}

/// No network, no files.
class _Dienst extends BuecherService {
  bool netz = true;

  @override
  Future<BuchInhalt> laden(String id) async =>
      netz ? _inhalt() : throw BuchFehler.keinNetz;

  @override
  Future<Set<String>> aufDemHandy() async => {};

  @override
  Future<bool> istAufDemHandy(String id) async => false;

  @override
  Future<Uint8List?> bild(String pfad) async => null;

  @override
  Future<ui.Image?> papier() async => null;
}

void main() {
  late _Dienst dienst;
  final buch = buchMitId('darwin_arten')!;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    BuecherService.instance = dienst = _Dienst();
  });

  Future<void> warte(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  Future<void> zeige(WidgetTester tester, Widget seite) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: seite));
    await warte(tester);
  }

  Finder seite(int n) => find.textContaining(RegExp('^$n von [0-9]+'));

  testWidgets('turns pages, keeps the place, jumps by the contents',
      (tester) async {
    await zeige(tester, Leser(buch));
    await tester.ensureVisible(find.text('Zum Anfang'));
    await tester.tap(find.text('Zum Anfang'));
    await warte(tester);
    expect(seite(1), findsOneWidget);

    await tester.tapAt(const Offset(345, 400));
    await warte(tester);
    expect(seite(2), findsOneWidget);
    final stand = await dienst.stand(buch.id);
    expect(stand!.stelle.kapitel, 0);
    expect(stand.stelle.zeichen, greaterThan(0));

    await tester.tapAt(const Offset(15, 400));
    await warte(tester);
    expect(seite(1), findsOneWidget);

    await tester.drag(find.byType(Leser), const Offset(-250, 0));
    await warte(tester);
    expect(seite(2), findsOneWidget);

    await tester.tapAt(const Offset(180, 400));
    await warte(tester);
    await tester.tap(find.text('Inhalt'));
    await warte(tester);
    await tester.tap(find.text('Das Haus'));
    await warte(tester);
    expect((await dienst.stand(buch.id))!.stelle, const BuchStelle(1, 0));
    expect(seite(1), findsOneWidget);
  });

  testWidgets('opens where it was closed', (tester) async {
    await dienst.merkeStand(buch.id, const BuchStelle(1, 1500), 0.8);
    await zeige(tester, Leser(buch));
    expect(seite(1), findsNothing);
    expect(find.text('Das Haus'), findsOneWidget);
  });

  testWidgets('a failed download says so and can be repeated', (tester) async {
    dienst.netz = false;
    await zeige(tester, Leser(buch));
    expect(find.text(BuchFehler.keinNetz.meldung), findsOneWidget);
    dienst.netz = true;
    await tester.tap(find.text('Erneut versuchen'));
    await warte(tester);
    expect(find.text('Zum Anfang'), findsOneWidget);
  });

  testWidgets('shelf and list show the books of the world', (tester) async {
    await zeige(
      tester,
      const Scaffold(
        body: SingleChildScrollView(child: BuecherBereich(welt: 'materie')),
      ),
    );
    final erstes = buecherDerWelt('materie').first;
    expect(
      find.bySemanticsLabel('${erstes.titel}, ${erstes.autor}'),
      findsOneWidget,
    );
    await tester.tap(find.text('Liste'));
    await warte(tester);
    expect(find.text('${erstes.autor}, ${erstes.jahr}'), findsOneWidget);
  });

  test('search finds words in any case, with their exact place', () async {
    final inhalt = _inhalt();
    final funde = (await sucheImBuch(inhalt, 'WANDERER'))!;
    expect(funde, hasLength(48));
    final f = funde.last;
    final ganz =
        inhalt.kapitel[f.kapitel].bloecke.map((b) => b.text).join('\n');
    expect(ganz.substring(f.start, f.ende), 'Wanderer');
    expect(f.wort, 'Wanderer');
    expect(await sucheImBuch(inhalt, 'x'), isEmpty);
    expect(await sucheImBuch(inhalt, 'wanderer', hoechstens: 5), hasLength(5));
  });
}
