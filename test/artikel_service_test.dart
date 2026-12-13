import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:weltenbibliothek/services/unified_knowledge_service.dart';

import '../test_shots/memory_database.dart';

void main() {
  test('better articles reach a phone that stored the old ones', () async {
    SharedPreferences.setMockInitialValues({});
    final db = SqliteStorageService.instance..database = MemoryDatabase();
    final bundled = UnifiedKnowledgeService.mitgelieferteArtikel;
    final fresh = bundled.firstWhere((e) => e.id == 'ene_015');

    // What an earlier version of the app left behind.
    await db.put('knowledge_entries', 'ene_015', {
      ...fresh.toJson(),
      'title': 'Yoga Nidra - Der yogische Schlaf',
      'full_content': '1 Stunde Yoga Nidra = 4 Stunden Schlaf',
      'reading_time_minutes': 15,
      'view_count': 7,
    });
    await db.put('knowledge_entries', 'eigener_1', {
      ...fresh.toJson(),
      'id': 'eigener_1',
      'title': 'Mein eigener Artikel',
    });
    await db.put('knowledge_favorites', 'ene_015',
        {'knowledge_id': 'ene_015', 'added_at': '2026-01-02T00:00:00.000'});
    await db.put('knowledge_notes', 'ene_015', {
      'id': 'notiz_1',
      'knowledge_id': 'ene_015',
      'content': 'Meine Notiz',
      'created_at': '2026-01-02T00:00:00.000',
      'updated_at': '2026-01-02T00:00:00.000',
    });
    await db.put('reading_progress', 'ene_015', {
      'knowledge_id': 'ene_015',
      'is_read': true,
      'progress_percent': 100,
      'last_accessed_at': '2026-01-02T00:00:00.000',
    });

    final service = UnifiedKnowledgeService();
    await service.init();

    final updated = (await service.getEntry('ene_015'))!;
    expect(updated.title, fresh.title);
    expect(updated.fullContent, fresh.fullContent);
    expect(updated.readingTimeMinutes, fresh.readingTimeMinutes);
    expect(updated.viewCount, 7);

    expect(await service.isFavorite('ene_015'), isTrue);
    expect((await service.getNote('ene_015'))!.content, 'Meine Notiz');
    final progress = (await service.getProgress('ene_015'))!;
    expect(progress.isRead, isTrue);
    expect(progress.progressPercent, 100);

    expect(
        (await service.getEntry('eigener_1'))!.title, 'Mein eigener Artikel');
    expect(await service.getAllEntries(), hasLength(bundled.length + 1));

    // The next starts find nothing left to do, also after an article was read.
    expect(await service.syncBundledArticles(), 0);
    await service.incrementViewCount('ene_015');
    expect(await service.syncBundledArticles(), 0);
    expect((await service.getEntry('ene_015'))!.viewCount, 8);
  });
}
