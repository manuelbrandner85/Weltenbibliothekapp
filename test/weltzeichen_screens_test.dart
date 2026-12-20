import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/energie/jahreshoroskop_screen.dart';
import 'package:weltenbibliothek/screens/energie/stunden_tage_screens.dart';
import 'package:weltenbibliothek/screens/energie/weltzeichen_screens.dart';
import 'package:weltenbibliothek/screens/energie/zahlen_screens.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/widgets/energie/geburt_seite.dart';

final _voll = GeburtDaten(
  istIch: true,
  geschlecht: 'female',
  person: SpiritPerson(
    id: 'me',
    firstName: 'Maria',
    birthDate: DateTime(1990, 6, 15),
    hour: 12,
    minute: 30,
    place: 'Berlin',
    latitude: 52.52,
    longitude: 13.405,
  ),
);

/// Only a date, on the day of Lichun.
final _knapp = GeburtDaten(
  istIch: false,
  person: SpiritPerson(
    id: 'x',
    firstName: 'Tom',
    birthDate: DateTime(2000, 2, 4),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final now = DateTime(2026, 12, 20, 15);

  Future<void> show(WidgetTester tester, Widget screen) async {
    // Small phone with large letters.
    tester.view.physicalSize = const Size(360, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.4)),
        child: child!,
      ),
      home: screen,
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('Das heißt für dich'), findsWidgets);
    expect(find.text('Das kannst du heute tun'), findsWidgets);
  }

  Finder has(String text) => find.textContaining(text, findRichText: true);

  for (final d in [_voll, _knapp]) {
    final wer = d.zeitBekannt ? 'with time' : 'date only';
    testWidgets('China, $wer', (tester) async {
      await show(tester, ChinesischScreen(daten: d));
      expect(has(d.zeitBekannt ? 'Metall-Pferd' : 'Erde-Hase'), findsWidgets);
      expect(has('fehlt die Geburtszeit'),
          d.zeitBekannt ? findsNothing : findsOneWidget);
    });
    testWidgets('Maya and tree, $wer', (tester) async {
      await show(tester, MayaKeltenScreen(daten: d, jetzt: now));
      expect(has(d.zeitBekannt ? 'Erle' : 'Pappel'), findsWidgets);
    });
    testWidgets('India, $wer', (tester) async {
      await show(tester, VedischScreen(daten: d, jetzt: now));
      expect(
          has('Zeit von Merkur'), d.zeitBekannt ? findsWidgets : findsNothing);
    });
    testWidgets('Feng Shui, $wer', (tester) async {
      await show(tester, FengShuiScreen(daten: d));
      expect(has('Kua-Zahl 8'), d.zeitBekannt ? findsWidgets : findsNothing);
      await tester.tap(find.text('Für Männer'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(has('Kua-Zahl'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
    testWidgets('year, $wer', (tester) async {
      await show(tester, JahreshoroskopScreen(daten: d, jetzt: now));
      expect(has('12. Haus'), d.zeitBekannt ? findsWidgets : findsNothing);
    });
    testWidgets('Lo Shu, $wer', (tester) async {
      await show(tester, LoShuScreen(daten: d));
    });
  }

  testWidgets('names side by side', (tester) async {
    await show(
        tester, const NamenVergleichScreen(namen: ['Maria Muster', 'Mia']));
    await tester.tap(find.text('Noch ein Name'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TextField), findsNWidgets(3));
    await tester.enterText(find.byType(TextField).last, 'Anna');
    await tester.pump(const Duration(milliseconds: 300));
    expect(has('„Anna“ klingt'), findsWidgets);
    await tester.tap(find.byTooltip('Namen entfernen').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TextField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('planetary hours', (tester) async {
    await show(tester, PlanetenstundenScreen(jetzt: now));
    expect(has('Gerade läuft'), findsWidgets);
    expect(has('Mitte Deutschlands'), findsWidgets);
  });

  testWidgets('good day changes with the plan', (tester) async {
    await show(tester, GuterTagScreen(jetzt: now, lat: 52.5, lng: 13.4));
    expect(has('Mitte Deutschlands'), findsNothing);
    await tester.tap(find.text('Ruhe und Erholung'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(has('Für „Ruhe und Erholung“'), findsWidgets);
  });
}
