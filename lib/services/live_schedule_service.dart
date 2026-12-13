// Dates for live talks, visible to all members (table live_schedules, v144).

import 'package:supabase_flutter/supabase_flutter.dart';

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
        .select('id,topic,starts_at,created_by,name')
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
          by: '${r['name']}',
          mine: me != null && r['created_by'] == me,
        ),
    ];
  }

  Future<void> add(String world, String topic, DateTime when) =>
      _db.from('live_schedules').insert({
        'world': world,
        'topic': topic,
        'starts_at': when.toUtc().toIso8601String(),
      });

  Future<void> remove(String id) =>
      _db.from('live_schedules').delete().eq('id', id);
}

/// Countdown text for a coming talk, rounded to whole minutes.
/// Talks that began less than an hour ago say "Beginnt jetzt".
String startsInText(DateTime when, DateTime now) {
  final diff = when.difference(now);
  if (diff.inSeconds <= 0) return 'Beginnt jetzt';
  // Round up so that 30 seconds still read as one minute.
  final minutes = (diff.inSeconds + 59) ~/ 60;
  if (minutes < 60) return 'Beginnt in $minutes Min.';
  final hours = minutes ~/ 60;
  if (hours < 24) {
    final rest = minutes % 60;
    return rest == 0
        ? 'Beginnt in $hours Std.'
        : 'Beginnt in $hours Std. $rest Min.';
  }
  final days = hours ~/ 24;
  return days == 1 ? 'Beginnt in 1 Tag' : 'Beginnt in $days Tagen';
}
