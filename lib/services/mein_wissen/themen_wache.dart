// "Intelligente Themenbeobachtung": follow a topic inside the library itself.
// Uses the table research_watches (v154) with kind 'bibliothek' (v200). The
// worker cron checks new passages of the library memory at most every six
// hours and sends at most three watch messages a day. A member sees and
// deletes only their own rows (RLS).

import 'package:supabase_flutter/supabase_flutter.dart';

import '../wissen_service.dart';

class ThemenWache {
  const ThemenWache(this.id, this.thema, this.seit, this.zuletzt);
  final String id;
  final String thema;
  final DateTime seit;
  final DateTime? zuletzt;
}

/// Storage of the library watches; tests use another one.
abstract class ThemenWachenSpeicher {
  bool get angemeldet;
  Future<List<ThemenWache>> alle();
  Future<void> neu(String thema);
  Future<void> entferne(String id);

  /// What the library holds on the topic right now.
  Future<List<WissenTreffer>> funde(String thema);
}

class ThemenWachen implements ThemenWachenSpeicher {
  ThemenWachen._();
  static final ThemenWachen instance = ThemenWachen._();

  SupabaseClient get _db => Supabase.instance.client;

  @override
  bool get angemeldet {
    try {
      return _db.auth.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<ThemenWache>> alle() async {
    final rows = await _db
        .from('research_watches')
        .select('id,topic,last_hit_at,created_at')
        .eq('kind', 'bibliothek')
        .order('created_at', ascending: false);
    return [
      for (final r in rows)
        ThemenWache(
          '${r['id']}',
          '${r['topic']}',
          DateTime.parse('${r['created_at']}').toLocal(),
          r['last_hit_at'] == null
              ? null
              : DateTime.parse('${r['last_hit_at']}').toLocal(),
        ),
    ];
  }

  @override
  Future<void> neu(String thema) => _db
      .from('research_watches')
      .insert({'topic': thema.trim(), 'kind': 'bibliothek'});

  @override
  Future<void> entferne(String id) =>
      _db.from('research_watches').delete().eq('id', id);

  @override
  Future<List<WissenTreffer>> funde(String thema) async =>
      (await WissenService.instance.suche(thema, anzahl: 8)).treffer;
}
