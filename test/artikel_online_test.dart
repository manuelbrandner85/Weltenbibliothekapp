// Articles published in the admin area reach the library of their world.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:weltenbibliothek/services/unified_knowledge_service.dart';

import '../test_shots/memory_database.dart';

void main() {
  test('published articles appear, change and disappear again', () async {
    SharedPreferences.setMockInitialValues({});
    SqliteStorageService.instance.database = MemoryDatabase();
    final svc = UnifiedKnowledgeService();
    Map<String, dynamic> row(String id, String title) => {
          'id': id,
          'title': title,
          'content': 'Inhalt über Gladio',
          'excerpt': 'Kurz',
          'category': 'Geschichte',
          'tags': ['NATO'],
          'is_featured': id == 'a',
          'published_at': '2026-12-20T02:52:00Z',
        };

    await svc.applyOnlineArticles('materie', [row('a', 'A'), row('b', 'B')]);
    final a = (await svc.getEntry('artikel_a'))!;
    expect(a.world, 'materie');
    expect(a.description, 'Kurz');
    expect(a.rating, 5);
    expect(a.tags, ['NATO']);
    expect((await svc.search('gladio', world: 'materie')).map((e) => e.id),
        containsAll(['artikel_a', 'artikel_b']));

    // Another world does not touch them, a bookmark keeps working.
    await svc.addFavorite('artikel_a');
    await svc.applyOnlineArticles('energie', []);
    expect(await svc.getEntry('artikel_b'), isNotNull);
    expect((await svc.getFavorites(world: 'materie')).single.id, 'artikel_a');

    // Read counters stay when the text changes; withdrawn ones go.
    await svc.incrementViewCount('artikel_a');
    await svc.applyOnlineArticles('materie', [row('a', 'A neu')]);
    final neu = (await svc.getEntry('artikel_a'))!;
    expect(neu.title, 'A neu');
    expect(neu.viewCount, 1);
    expect(await svc.getEntry('artikel_b'), isNull);

    // Bundled articles stay, and a cut-off list removes nothing.
    await svc.applyOnlineArticles('materie', [], complete: false);
    expect(await svc.getEntry('artikel_a'), isNotNull);
    final bundled = UnifiedKnowledgeService.mitgelieferteArtikel.first;
    expect(await svc.getEntry(bundled.id), isNotNull);
  });
}
