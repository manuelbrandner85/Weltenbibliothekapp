import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/materie_knowledge_data.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:weltenbibliothek/services/unified_knowledge_service.dart';

import '../test_shots/memory_database.dart';

void main() {
  test('the summaries leave a device that already stored them', () async {
    SharedPreferences.setMockInitialValues({
      'wissen_favs_v1': ['ene_book_002', 'mat_002'],
      'wissen_views_mat_book_001': 4,
      'wissen_views_mat_001': 2,
    });
    final db = SqliteStorageService.instance..database = MemoryDatabase();
    final vorlage = materieKnowledgeDatabase.first.toJson();
    Future<void> eintrag(String id, String welt) =>
        db.put('knowledge_entries', id, {...vorlage, 'id': id, 'world': welt});

    await eintrag('mat_001', 'materie');
    await eintrag('mat_002', 'materie');
    // Looks similar, but is an entry of its own.
    await eintrag('mat_book_club', 'materie');
    for (final (id, welt) in [
      ('mat_book_001', 'materie'),
      ('ene_book_002', 'energie'),
      ('vor_book_003', 'vorhang'),
      ('urs_book_015', 'ursprung'),
    ]) {
      await eintrag(id, welt);
      await db.put('knowledge_favorites', id,
          {'knowledge_id': id, 'added_at': '2026-01-01T00:00:00.000'});
      await db.put('reading_progress', id, {'knowledge_id': id});
    }
    await db.put('knowledge_favorites', 'mat_001',
        {'knowledge_id': 'mat_001', 'added_at': '2026-01-02T00:00:00.000'});
    await db.put('knowledge_notes', 'mat_book_001', {'content': 'Meine Notiz'});

    final service = UnifiedKnowledgeService();
    await service.init();

    final ids = (await service.getAllEntries()).map((e) => e.id).toList();
    expect(ids, containsAll(['mat_001', 'mat_002', 'mat_book_club']));
    expect(ids.where((id) => id.contains('_book_')), ['mat_book_club']);
    expect(
      (await service.getFavorites()).map((e) => e.id),
      unorderedEquals(['mat_001', 'mat_002']),
    );
    expect(
      await db.getKeys('knowledge_favorites'),
      unorderedEquals(['mat_001', 'mat_002']),
    );
    expect(await db.getKeys('reading_progress'), isEmpty);
    // What somebody wrote is not ours to delete.
    expect(await db.getKeys('knowledge_notes'), ['mat_book_001']);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('wissen_views_mat_book_001'), isFalse);
    expect(prefs.getInt('wissen_views_mat_001'), 2);
  });
}
