// "Übernatürliches": few groups, nothing lost, nothing twice.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/vorhang/raetsel.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_groups.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_screen.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('alle Wege sind da, jeder genau einmal', () {
    final gruppen = unseenGruppen();
    expect(gruppen.length, lessThanOrEqualTo(7));
    final namen = [
      for (final g in gruppen)
        for (final w in g.wege) w.label,
    ];
    expect(namen.toSet(), hasLength(namen.length), reason: '$namen');
    expect(
      namen,
      containsAll([
        'Lexikon der Wesen',
        'Fabelwesen',
        'Wesen im Vergleich',
        'Spukorte',
        'Sagen aus deiner Gegend',
        'Weltkarte',
        'Berühmte Fälle',
        for (final b in raetselBereiche) b.titel,
        'Roswell',
        'Betty und Barney Hill',
        'Area 51',
        'Nahtod',
        'Nahtod-Archiv',
        'Neue Nahtod-Studien',
        'Sind wir mehr?',
        'Aura und Kirlian',
        'Alte Aufnahmen',
        'Echt oder gefälscht?',
        'Filme',
        'Rätselhafte Töne',
        'Gruselgeschichten hören',
        'Geheimakten',
        'Bücher alter Forscher',
        'Spuk-Prüfer',
        'Etwas am Himmel gesehen?',
        'Magnetfeld messen',
        'Energie der Erde heute',
        'Frag das Archiv',
        'Eigene Erlebnisse',
        'Geisterstunde',
        'Schutz und Ruhe',
      ]),
    );
    for (final id in const [
      'bewusstsein_mandela',
      'bewusstsein_tonband',
      'bewusstsein_radiaesthesie',
    ]) {
      expect(namen, contains(aktenThema(id)!.titel), reason: id);
    }
  });

  testWidgets('Überschriften, Auswahl einer Gruppe und zurück', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 9000);
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
            size: Size(360, 9000), textScaler: TextScaler.linear(1.3)),
        child: UnseenScreen(),
      ),
    ));
    await t.pump(const Duration(milliseconds: 400));
    expect(t.takeException(), isNull);
    expect(find.text('Lexikon der Wesen'), findsOneWidget);
    expect(find.text('Spukorte'), findsOneWidget);

    await t.tap(find.widgetWithText(ChoiceChip, 'Wesen und Geister'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Lexikon der Wesen'), findsOneWidget);
    expect(find.text('Spukorte'), findsNothing);

    await t.tap(find.widgetWithText(ChoiceChip, 'Wesen und Geister'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Spukorte'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });
}
