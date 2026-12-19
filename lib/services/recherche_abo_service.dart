// "Beobachten" and "Passende Gesprächspartner" (tables research_watches and
// research_interests, migration v154). A member sees and deletes only their
// own rows; the worker cron sends a push when something new appears.

import 'package:supabase_flutter/supabase_flutter.dart';

class RtWatch {
  const RtWatch({
    required this.id,
    required this.topic,
    required this.person,
    required this.since,
    required this.lastHit,
  });

  final String id;
  final String topic;
  final bool person;
  final DateTime since;
  final DateTime? lastHit;
}

class RtPartner {
  const RtPartner(this.name, this.shared);
  final String name;
  final List<String> shared;
}

class RtInterests {
  const RtInterests(this.optedIn, this.topics);
  final bool optedIn;
  final List<String> topics;
}

/// Storage for watches and matching; the screens take another one in tests.
abstract class RechercheAboStore {
  bool get signedIn;
  Future<List<RtWatch>> watches();
  Future<void> addWatch(String topic, {required bool person});
  Future<void> removeWatch(String id);
  Future<RtInterests> interests();

  /// Switching off deletes the stored topics.
  Future<void> setInterests(bool optedIn, List<String> topics);
  Future<List<RtPartner>> partners();
}

class RechercheAboService implements RechercheAboStore {
  RechercheAboService._();
  static final RechercheAboService instance = RechercheAboService._();

  SupabaseClient get _db => Supabase.instance.client;

  @override
  bool get signedIn {
    try {
      return _db.auth.currentUser != null;
    } catch (_) {
      return false; // Supabase not started (tests, first frames)
    }
  }

  @override
  Future<List<RtWatch>> watches() async {
    final rows = await _db
        .from('research_watches')
        .select('id,kind,topic,last_hit_at,created_at')
        // Library watches (v200) have their own screen in "Mein Wissen".
        .neq('kind', 'bibliothek')
        .order('created_at', ascending: false);
    return [
      for (final r in rows)
        RtWatch(
          id: '${r['id']}',
          topic: '${r['topic']}',
          person: r['kind'] == 'person',
          since: DateTime.parse('${r['created_at']}').toLocal(),
          lastHit: r['last_hit_at'] == null
              ? null
              : DateTime.parse('${r['last_hit_at']}').toLocal(),
        ),
    ];
  }

  @override
  Future<void> addWatch(String topic, {required bool person}) => _db
      .from('research_watches')
      .insert({'topic': topic.trim(), 'kind': person ? 'person' : 'thema'});

  @override
  Future<void> removeWatch(String id) =>
      _db.from('research_watches').delete().eq('id', id);

  @override
  Future<RtInterests> interests() async {
    final me = _db.auth.currentUser?.id;
    if (me == null) return const RtInterests(false, []);
    final row = await _db
        .from('research_interests')
        .select('topics,opted_in')
        .eq('user_id', me)
        .maybeSingle();
    if (row == null) return const RtInterests(false, []);
    return RtInterests(row['opted_in'] == true,
        [for (final t in (row['topics'] as List? ?? const [])) '$t']);
  }

  @override
  Future<void> setInterests(bool optedIn, List<String> topics) async {
    final me = _db.auth.currentUser?.id;
    if (me == null) return;
    if (!optedIn) {
      await _db.from('research_interests').delete().eq('user_id', me);
      return;
    }
    await _db.from('research_interests').upsert({
      'user_id': me,
      'opted_in': true,
      'topics': rtCleanTopics(topics),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<List<RtPartner>> partners() async {
    final rows = await _db.rpc('research_partners') as List;
    return [
      for (final r in rows.whereType<Map>())
        RtPartner('${r['username']}',
            [for (final t in (r['shared'] as List? ?? const [])) '$t']),
    ];
  }
}

/// At most ten distinct topics, trimmed, without empty ones.
List<String> rtCleanTopics(List<String> topics) {
  final seen = <String>{};
  final out = <String>[];
  for (final t in topics) {
    final v = t.trim();
    if (v.length < 3 || v.length > 60 || !seen.add(v.toLowerCase())) continue;
    out.add(v);
    if (out.length == 10) break;
  }
  return out;
}
