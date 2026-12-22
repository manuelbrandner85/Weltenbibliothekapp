// The new Spirit pages on a small phone with large letters.

import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/energie/buchorakel_screen.dart';
import 'package:weltenbibliothek/screens/energie/jahresherrscher_screen.dart';
import 'package:weltenbibliothek/screens/energie/neumond_wuensche_screen.dart';
import 'package:weltenbibliothek/screens/energie/spirit_people_screen.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tool_info.dart';
import 'package:weltenbibliothek/screens/energie/tarot_geburtskarte_screen.dart';
import 'package:weltenbibliothek/services/buecher_service.dart';
import 'package:weltenbibliothek/services/neumond_wuensche.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:weltenbibliothek/widgets/energie/fuer_wen.dart';
import 'package:weltenbibliothek/widgets/energie/geburt_seite.dart';

import '../test_shots/memory_database.dart';

GeburtDaten _person(DateTime birth, {bool full = false}) => GeburtDaten(
      istIch: full,
      person: SpiritPerson(
        id: full ? 'me' : 'x',
        firstName: full ? 'Maria' : 'Tom',
        birthDate: birth,
        hour: full ? 12 : null,
        minute: full ? 30 : null,
        place: full ? 'Berlin' : '',
        latitude: full ? 52.52 : null,
        longitude: full ? 13.405 : null,
      ),
    );

const _satz = 'Der Weg beginnt dort, wo der Wanderer stehen bleibt und sich '
    'fragt, wohin ihn seine Schritte eigentlich tragen sollen.';

class _Dienst extends BuecherService {
  bool netz = true;

  @override
  Future<BuchInhalt> laden(String id) async {
    if (!netz) throw BuchFehler.keinNetz;
    return BuchInhalt.fromJson({
      'id': id,
      'title': 'Beispiel',
      'chapters': [
        {
          'title': 'Vom Weg',
          'blocks': [
            {'t': 'p', 'x': _satz},
          ],
        },
      ],
    });
  }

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
  setUpAll(() => SqliteStorageService.instance.database = MemoryDatabase());
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final now = DateTime(2026, 12, 20, 15);

  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(360, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: screen,
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  }

  Finder has(String text) => find.textContaining(text, findRichText: true);

  testWidgets('lord of the year with time and place', (tester) async {
    await show(
        tester,
        JahresherrscherScreen(
            daten: _person(DateTime(1990, 6, 15), full: true), jetzt: now));
    // 36 years old: first house again; Virgo rises, so Mercury rules.
    expect(has('1. Haus'), findsWidgets);
    expect(find.text('Merkur'), findsWidgets);
    expect(has('15. Juni 2026'), findsWidgets);
    expect(has('(jetzt)'), findsOneWidget);
    expect(has('Das heißt für dich'), findsWidgets);
  });

  testWidgets('lord of the year without a time shows only the house',
      (tester) async {
    await show(
        tester,
        JahresherrscherScreen(
            daten: _person(DateTime(2000, 2, 4)), jetzt: now));
    expect(has('3. Haus'), findsWidgets);
    expect(has('ohne Geburtszeit und Geburtsort nicht sagen'), findsOneWidget);
    expect(find.text('Dein Jahresherrscher'), findsNothing);
  });

  for (final e in {
    DateTime(1990, 6, 15): ['4 Der Herrscher'],
    DateTime(1982, 1, 1): ['22 Der Narr', '4 Der Herrscher'],
    DateTime(1988, 1, 1): ['19 ', '10 ', '1 Der Magier'],
  }.entries) {
    testWidgets('birth cards of ${e.key.year}', (tester) async {
      await show(tester, TarotGeburtskarteScreen(daten: _person(e.key)));
      for (final card in e.value) {
        expect(has(card), findsWidgets, reason: card);
      }
      expect(has('Das kannst du heute tun'), findsWidgets);
      expect(has('steht die 22 für ihn'),
          e.key.year == 1982 ? findsOneWidget : findsNothing);
      expect(has('Drei Karten sind selten'),
          e.key.year == 1988 ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('book oracle draws, fails kindly and tries again',
      (tester) async {
    final dienst = _Dienst();
    BuecherService.instance = dienst;
    addTearDown(() => BuecherService.instance = BuecherService());
    await show(tester, BuchorakelScreen(zufall: Random(3)));

    dienst.netz = false;
    await tester.tap(find.text('Buch aufschlagen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(has('prüfe deine Internetverbindung'), findsOneWidget);
    expect(has('Exception'), findsNothing);

    dienst.netz = true;
    await tester.tap(find.text('Buch aufschlagen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(find.text(_satz), findsOneWidget);
    expect(find.text('Vom Weg'), findsOneWidget);
    expect(find.text('Im Buch weiterlesen'), findsOneWidget);
    expect(find.text('Noch einmal aufschlagen'), findsOneWidget);

    await tester.tap(find.text('Ins Tagebuch'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(has('Aus: '), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wish is kept, looked back at and deleted', (tester) async {
    await NeumondWuensche.neu('Mehr Zeit für mich',
        jetzt: DateTime(2026, 11, 9, 12));
    await show(tester, NeumondWuenscheScreen(jetzt: now));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Zeit zum Zurückschauen'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Neue Freunde');
    await tester.tap(find.text('Wunsch aufheben'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect((await NeumondWuensche.alle()).first.text, 'Neue Freunde');
    expect(find.text('Neue Freunde'), findsOneWidget);

    await tester.tap(find.text('Zurückschauen'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Er hat sich erfüllt'));
    await tester.pump();
    await tester.tap(find.text('Speichern'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect((await NeumondWuensche.alle()).last.stand, WunschStand.erfuellt);
    expect(find.text('Frühere Wünsche'), findsOneWidget);

    await tester.tap(find.byTooltip('Wunsch löschen').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Löschen'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect((await NeumondWuensche.alle()).single.text, 'Neue Freunde');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('one picker for every calculation', (tester) async {
    await SpiritPeople.save(SpiritPerson(
        id: 't',
        firstName: 'Tom',
        lastName: 'Beispiel',
        birthDate: DateTime(2000, 2, 4)));
    addTearDown(() => SpiritPeople.delete('t'));
    SpiritPerson? chosen;
    await show(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (_, set) => FuerWen(
            person: chosen,
            onGewaehlt: (p) => set(() => chosen = p),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SpiritPersonButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(has('bleiben auf diesem Gerät'), findsOneWidget);
    await tester.tap(find.text('Tom Beispiel'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(chosen?.id, 't');
    expect(has('Für Tom Beispiel'), findsOneWidget);
    await tester.tap(find.text('Zurück zu mir'));
    await tester.pump();
    expect(chosen, isNull);
    expect(tester.takeException(), isNull);
  });

  test('the search of the Spirit tab knows the new tools', () {
    expect(searchSpiritTools('wunsch'), contains('Neumond-Wünsche'));
    // The lord of the year is now a tab of the year horoscope.
    expect(searchSpiritTools('profektion'), ['Jahreshoroskop']);
    expect(searchSpiritTools('seelenkarte'), ['Tarot-Geburtskarte']);
    expect(searchSpiritTools('bibliomantie'), ['Buchorakel']);
  });
}
