import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/iching_kingwen_64.dart';
import 'package:weltenbibliothek/data/sephira_texts.dart';
import 'package:weltenbibliothek/services/learning_module_service.dart';
import 'package:weltenbibliothek/widgets/lesson_series_screen.dart';

void main() {
  final module = LearningModuleService.instance.modules;

  test('alle 308 Lektionen haben Text, Übung und Frage', () {
    final alle = [for (final m in module) ...m.entries];
    expect(alle, hasLength(308));
    for (final e in alle) {
      expect(e.meaning.split(RegExp(r'\s+')).length, greaterThan(50),
          reason: e.code);
      expect(e.uebung, isNotNull, reason: e.code);
      expect(e.uebung!.length, greaterThan(80), reason: e.code);
      expect(e.reflection, endsWith('?'), reason: e.code);
      for (final t in [e.title, e.subtitle, e.meaning, e.uebung!]) {
        expect(t, isNot(matches('[—–→]')), reason: e.code);
      }
    }
    expect(alle.map((e) => e.uebung).toSet(), hasLength(308));
    expect({for (final m in module) m.title}, hasLength(17));
  });

  test('das Orakel findet Name, chinesischen Namen und Zeichen', () {
    for (final h in ichingKingWen64) {
      final p = h.subtitle.split(' · ');
      expect(p, hasLength(3), reason: h.code);
      expect(p.last, contains('/'), reason: h.code);
    }
  });

  test('jede Sephira hat einen Pfad', () {
    for (final s in sephiraTexts) {
      expect(kabbalahPathOfTheDay(s.name, DateTime(2026, 12, 13)).code,
          startsWith('p'));
    }
  });

  testWidgets('eine Lektion zeigt die Übung', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 2400);
    addTearDown(tester.view.reset);
    final m = module.first;
    await tester.pumpWidget(MaterialApp(
      home: LessonSeriesScreen(
        title: m.title,
        emoji: m.emoji,
        accent: m.accent,
        storageKey: m.storageKey,
        entries: m.entries,
        tradition: m.description,
      ),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.tap(find.text(m.entries.first.title).first);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text(m.entries.first.uebung!), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
