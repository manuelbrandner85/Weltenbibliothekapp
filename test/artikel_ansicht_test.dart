import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/wissen/artikel_beilage.dart';
import 'package:weltenbibliothek/screens/wissen/artikel_verweise.dart';
import 'package:weltenbibliothek/services/unified_knowledge_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/wissen/artikel_text.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('headings and bullets turn into styled text without the signs', () {
    const base = TextStyle(fontSize: 16);
    final spans = artikelSpans('Anfang\n\n## Titel\n- **eins** hier', base);
    final text = TextSpan(children: spans).toPlainText();
    expect(text, 'Anfang\n\nTitel\n•  eins hier');
    final heading = spans.firstWhere((s) => s.toPlainText() == 'Titel\n');
    expect(heading.style!.fontWeight, FontWeight.w700);
  });

  testWidgets('every article fits a narrow phone with large type',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    for (final a in UnifiedKnowledgeService.mitgelieferteArtikel) {
      final world = a.world == 'materie' ? WBWorld.materie : WBWorld.energie;
      await tester.pumpWidget(MaterialApp(
        key: UniqueKey(),
        home: MediaQuery(
          data: const MediaQueryData(
              size: Size(360, 800), textScaler: TextScaler.linear(1.3)),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(children: [
                Text.rich(TextSpan(
                    children: artikelSpans(
                        a.fullContent, const TextStyle(fontSize: 16)))),
                ArtikelAnhang(beilage: beilageFuer(a.id), world: world),
              ]),
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: a.id);
      expect(find.text('Selbst nachlesen'), findsOneWidget, reason: a.id);
      expect(find.textContaining('##'), findsNothing, reason: a.id);
    }
  });
}
