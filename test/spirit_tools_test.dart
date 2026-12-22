import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tool_info.dart';
import 'package:weltenbibliothek/services/daily_mantra_service.dart';
import 'package:weltenbibliothek/services/spirit_day.dart';
import 'package:weltenbibliothek/services/spirit_today.dart';

void main() {
  test('every Spirit tool is reachable and explained', () {
    final titles = RegExp("^ +'title': '([^']+)'", multiLine: true)
        .allMatches(File('lib/screens/energie/spirit_tab_modern.dart')
            .readAsStringSync())
        .map((m) => m[1]!)
        .toSet();
    expect(kSpiritToolInfo.keys.toSet(), titles);
    final reached = {
      for (final t in titles)
        if (kSpiritToolInfo[t]!.leader == null) ...spiritToolGroup(t),
    };
    expect(reached, titles);
    for (final t in titles) {
      final group = spiritToolGroup(t);
      expect(group, contains(t));
      if (group.length > 1) {
        expect(kSpiritToolInfo[t]!.tab, isNotNull, reason: t);
      }
    }
  });

  test('old titles of merged or renamed tools lead to a tool', () {
    for (final e in kMovedSpiritTools.entries) {
      expect(kSpiritToolInfo, isNot(contains(e.key)), reason: e.key);
      expect(kSpiritToolInfo, contains(e.value), reason: e.key);
      expect(spiritToolZiel(e.key), e.value);
    }
    expect(spiritToolZiel('Tarot'), 'Tarot');
    // Words of the old tools still find the new one.
    expect(searchSpiritTools('merkaba'), contains('Heilige Geometrie'));
    expect(searchSpiritTools('geburtsstein'), contains('Kristalle'));
    expect(searchSpiritTools('klartraum'), contains('Traumdeutung'));
    expect(searchSpiritTools('epigenetik'), contains('Fortschritt'));
    expect(searchSpiritTools('schumann'),
        contains('Erdmagnetfeld heute (Kp-Index)'));
    expect(spiritToolGroup('Beschwerden-Liste'),
        ['Körperreise', 'Beschwerden-Liste']);
  });

  test('search understands everyday words and umlauts', () {
    expect(searchSpiritTools('Liebe'), contains('Ihr zwei'));
    expect(searchSpiritTools('schlaf'), contains('Traumdeutung'));
    expect(searchSpiritTools('Mond').first, startsWith('Mond'));
    expect(searchSpiritTools('goetter'), contains('Götter-Orakel'));
    expect(searchSpiritTools('karten lexikon'), ['Tarot-Lexikon']);
    expect(searchSpiritTools('  '), isEmpty);
    expect(searchSpiritTools('xyzq'), isEmpty);
  });

  test('today has no empty line, with and without a profile', () {
    // Full moon on 24 December 2026, 01:28 UTC.
    final now = DateTime.utc(2026, 12, 24, 2);
    final profile = EnergieProfile(
      username: 'test',
      firstName: 'Maria',
      lastName: 'Muster',
      birthDate: DateTime(1990, 5, 17),
      birthPlace: 'Berlin',
    );
    final plain = spiritToday(now);
    final full = spiritToday(now, profile: profile, card: 'Der Magier');
    expect(plain.map((l) => l.label), ['Mond', 'Himmel', 'Tageskarte']);
    expect(full, hasLength(5));
    expect(full.last.text, 'Der Magier');
    expect(plain.first.text, startsWith('Vollmond im Zeichen Krebs'));
    for (final l in [...plain, ...full]) {
      expect(kSpiritToolInfo, contains(l.tool));
    }
    for (var i = 0; i < 365; i++) {
      final day = spiritToday(now.add(Duration(days: i)), profile: profile);
      expect(day, hasLength(5));
      expect(day.every((l) => l.text.length > 5), isTrue);
    }
  });

  test('every tarot card gives a step and a question', () {
    expect(tarotDeck, hasLength(78));
    expect(tarotDeck.map((c) => c.name).toSet(), hasLength(78));
    for (final c in tarotDeck) {
      expect(c.step, allOf(endsWith('.'), isNot(contains('{}'))));
      expect(c.question.trim(), endsWith('?'));
    }
    expect(spiritDaySteps, hasLength(spiritDayTexts.length));
  });

  test('the mantra stays the same all day', () {
    expect(mantraOfTheDay(DateTime(2026, 12, 7, 23)),
        mantraOfTheDay(DateTime(2026, 12, 7)));
  });
}
