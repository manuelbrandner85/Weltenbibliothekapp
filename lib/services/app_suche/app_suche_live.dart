// Live talks in the app search: planned dates (topic, world, time) and the
// subtitles a room leader chose to share.

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/live/live_transcript_screen.dart';
import '../live_room.dart' show liveRoomLabel, worldNames;
import '../live_schedule_service.dart' show startsInText;
import '../live_transcript.dart';
import '../world_today.dart' show dayAndTime;
import 'app_suche.dart';
import 'app_suche_quellen.dart' show mitWelt, suchSeite;

String _s(Object? v) => v?.toString() ?? '';

/// Hit for one planned talk; opens the chat of its world with the live head.
SuchTreffer liveTerminTreffer(
  Map<String, dynamic> r,
  DateTime now, {
  required Widget Function(String welt) chat,
}) {
  final welt = _s(r['world']);
  final when = DateTime.tryParse(_s(r['starts_at']))?.toLocal() ?? now;
  return SuchTreffer(
    id: 'termin:${_s(r['id'])}',
    titel: _s(r['topic']),
    untertitel: mitWelt(
      welt,
      'Live im ${liveRoomLabel(welt)}, ${dayAndTime(when, now)} '
      '(${startsInText(when, now)})',
    ),
    welt: welt,
    worte: '${worldNames[welt] ?? ''} live ${_s(r['name'])}',
    oeffnen: suchSeite(() => chat(welt)),
  );
}

/// Hit for shared subtitles, with the part around the searched word.
SuchTreffer liveUntertitelTreffer(SharedTranscript t, String q) => SuchTreffer(
      id: 'untertitel:${t.id}',
      titel: t.title,
      untertitel: mitWelt(
        t.world,
        'Untertitel, ${dayAndTime(t.when)}: ${_auszug(t.body, q)}',
      ),
      welt: t.world,
      worte: t.body,
      oeffnen: suchSeite(() => LiveTranscriptScreen(transcript: t)),
    );

String _auszug(String text, String q) {
  final glatt = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  final wort = q.trim().split(RegExp(r'\s+')).first.toLowerCase();
  final i = wort.isEmpty ? -1 : glatt.toLowerCase().indexOf(wort);
  final von = i < 30 ? 0 : i - 30;
  final bis = (von + 80).clamp(0, glatt.length);
  return '${von > 0 ? '… ' : ''}${glatt.substring(von, bis)}'
      '${bis < glatt.length ? ' …' : ''}';
}

/// Asks the server. Dates must work; subtitles are skipped when their
/// table is not there yet.
Future<List<SuchTreffer>> liveSuche(
  String like,
  String q, {
  required Widget Function(String welt) chat,
}) async {
  if (like.isEmpty) return const [];
  final db = Supabase.instance.client;
  final now = DateTime.now();
  final from = now.toUtc().subtract(const Duration(hours: 1));
  final termine = await db
      .from('live_schedules')
      .select('id,world,topic,starts_at,name')
      .ilike('topic', like)
      .gte('starts_at', from.toIso8601String())
      .order('starts_at')
      .limit(10);
  var geteilt = const <SharedTranscript>[];
  try {
    final me = db.auth.currentUser?.id;
    final rows = await db
        .from('live_transcripts')
        .select('id,world,title,body,name,created_by,created_at')
        .or('title.ilike.$like,body.ilike.$like')
        .order('created_at', ascending: false)
        .limit(10);
    geteilt = [
      for (final r in rows)
        SharedTranscript.fromRow(Map<String, dynamic>.from(r), me),
    ];
  } catch (e) {
    debugPrint('live subtitles search: $e');
  }
  return [
    for (final r in termine)
      liveTerminTreffer(Map<String, dynamic>.from(r), now, chat: chat),
    for (final t in geteilt) liveUntertitelTreffer(t, q),
  ];
}
