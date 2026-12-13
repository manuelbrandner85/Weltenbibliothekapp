import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/lehre/lehre_katalog.dart';
import 'package:weltenbibliothek/data/lehre/lehre_vorhang_meinung.dart';
import 'package:weltenbibliothek/data/lehre/lehre_wege.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/verweis_zeile.dart';
import 'package:weltenbibliothek/screens/shared/lehre_screens.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('jeder Weg aus einer Lehre führt zu etwas', () {
    final ids = {for (final l in alleLehren) l.id};
    lehreWege.forEach((id, wege) {
      expect(ids, contains(id));
      for (final w in wege) {
        expect(verweisGibtEs(w), isTrue, reason: '$id: ${w.quelle}/${w.id}');
      }
    });
  });

  test('vom Buch geht es zurück zur Lehre', () {
    expect(lehrenZumBuch('freud_massen').map((v) => v.id),
        containsAll(['freud_massen_ich', 'le_bon_massen']));
    expect(lehrenZumBuch('kein_buch'), isEmpty);
  });

  test('Quellen sind verlinkt, der Titel zählt richtig', () {
    for (final l in alleLehren) {
      if (l.sourceUrl == null) continue;
      expect(Uri.parse(l.sourceUrl!).scheme, 'https', reason: l.id);
      expect(l.source, isNotNull, reason: l.id);
    }
    expect(
        alleLehren.singleWhere((l) => l.id == 'hebel_ueberzeugung').title,
        contains('sieben'));
  });

  testWidgets('die neuen Lehren passen auf 360 px', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 3000);
    addTearDown(t.view.reset);
    for (final l in lehrenVorhangMeinung) {
      await t.pumpWidget(MaterialApp(
        key: UniqueKey(),
        home: MediaQuery(
          data: const MediaQueryData(
              size: Size(360, 3000), textScaler: TextScaler.linear(1.3)),
          child: LehreScreen(world: WBWorld.vorhang, lehre: l),
        ),
      ));
      await t.pump(const Duration(milliseconds: 400));
      expect(t.takeException(), isNull, reason: l.id);
      expect(find.text(l.lessons.first.title), findsOneWidget);
    }
  });
}
