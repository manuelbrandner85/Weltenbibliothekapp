// Dates for live talks, visible to all members (table live_schedules, v144).

import 'package:supabase_flutter/supabase_flutter.dart';

import 'shared_answers.dart';

class LiveSchedule {
  const LiveSchedule({
    required this.id,
    required this.when,
    required this.topic,
    required this.by,
    required this.mine,
  });

  final String id;
  final DateTime when;
  final String topic;
  final String by;
  final bool mine;

  /// Topic of the people who are coming.
  String get answers => 'live:$id';
}

class LiveScheduleService {
  LiveScheduleService._();
  static final LiveScheduleService instance = LiveScheduleService._();

  SupabaseClient get _db => Supabase.instance.client;

  /// Coming dates of a world. A talk stays listed for an hour after its start.
  Future<List<LiveSchedule>> next(String world) async {
    final from = DateTime.now().toUtc().subtract(const Duration(hours: 1));
    final rows = await _db
        .from('live_schedules')
        .select('id,topic,starts_at,created_by,created_name')
        .eq('world', world)
        .gte('starts_at', from.toIso8601String())
        .order('starts_at')
        .limit(10);
    final me = _db.auth.currentUser?.id;
    return [
      for (final r in rows)
        LiveSchedule(
          id: '${r['id']}',
          when: DateTime.parse('${r['starts_at']}').toLocal(),
          topic: '${r['topic']}',
          by: '${r['created_name']}',
          mine: me != null && r['created_by'] == me,
        ),
    ];
  }

  Future<void> add(String world, String topic, DateTime when) =>
      _db.from('live_schedules').insert({
        'world': world,
        'topic': topic,
        'starts_at': when.toUtc().toIso8601String(),
        'created_name': memberName(),
      });

  Future<void> remove(String id) =>
      _db.from('live_schedules').delete().eq('id', id);
}
