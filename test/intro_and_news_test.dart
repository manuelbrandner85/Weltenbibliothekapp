import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/intro_content.dart';
import 'package:weltenbibliothek/data/neuigkeiten.dart';
import 'package:weltenbibliothek/services/tabbar_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

String hexLine(Map<String, dynamic> entry) {
  final bytes = utf8.encode(jsonEncode(entry));
  return newsLinePrefix +
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

void main() {
  test('the newest news entry is complete', () {
    final n = currentNews;
    expect(n.id, isNotEmpty);
    expect(n.items, isNotEmpty);
    for (final i in n.items) {
      expect(i.what.length, greaterThan(40), reason: i.title);
      expect(i.where, isNotEmpty, reason: i.title);
    }
    expect(n.items.map((i) => i.title).toSet().length, n.items.length);
  });

  test('news travels in the changelog and old lists stay readable', () {
    final entry = (jsonDecode(neuigkeitenJson) as Map)['updates'][0]
        as Map<String, dynamic>;
    final raw = '• feat(x): something\n${hexLine(entry)}';
    final n = newsFromChangelog(raw);
    expect(n?.title, currentNews.title);
    expect(n?.items.length, currentNews.items.length);
    expect(withoutNewsLine(raw), '• feat(x): something');
    expect(newsFromChangelog('• fix: nur alt'), isNull);
    expect(newsFromChangelog('@@zz'), isNull);
  });

  test('nothing is said twice in the tour and the world intros', () {
    final texts = <String>[
      for (final p in tourPages) ...[p.title, p.body],
      for (final c in worldIntros.values) ...[
        c.lead,
        c.mentor,
        for (final h in c.highlights) ...[h.title, h.body],
      ],
    ];
    final seen = <String>{};
    for (final t in texts) {
      expect(seen.add(t.toLowerCase()), isTrue, reason: 'doppelt: $t');
    }
  });

  test('every world has an intro and its tabs match the real bar', () {
    for (final w in [
      WBWorld.materie,
      WBWorld.energie,
      WBWorld.vorhang,
      WBWorld.ursprung
    ]) {
      expect(worldIntros[w], isNotNull, reason: w.name);
      expect(worldIntros[w]!.highlights.length, 3);
    }
    expect(
      worldTabs(worldIntros[WBWorld.energie]!).map((t) => t.$2).toList(),
      TabBarService.energieTabs.map((t) => t.label).toList(),
    );
  });
}
