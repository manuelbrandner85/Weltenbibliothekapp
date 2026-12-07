/// Themen der Recherche, gespeichert im gemeinsamen Verlauf.
library;

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../services/search_history_service.dart';

class KbHistoryService {
  static const _oldKey = 'kb_search_history';

  /// Lädt den Verlauf und übernimmt einmalig die frühere eigene Liste.
  static Future<void> load() async {
    await SearchHistoryService.init();
    final prefs = await SharedPreferences.getInstance();
    final old = prefs.getStringList(_oldKey);
    if (old == null) return;
    await prefs.remove(_oldKey);
    for (final topic in old.reversed) {
      if (!SearchHistoryService.hasQuery(topic)) {
        await SearchHistoryService.addSearch(query: topic);
      }
    }
  }

  static Future<List<String>> getHistory({int limit = 5}) async {
    await load();
    return [
      for (final e in SearchHistoryService.getRecentHistory(limit: limit))
        e.query,
    ];
  }

  static Future<void> addTopic(String topic) async {
    await load();
    await SearchHistoryService.addSearch(query: topic);
  }
}
