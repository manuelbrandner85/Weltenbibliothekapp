// "Rückblick auf das Live": after a scheduled live talk, a short summary with
// themes, open questions and the sources people shared. Made only from the
// world chat during the live (text members wrote themselves), never from sound.
//
// Entry point: [LiveRueckblickLink], placed under the live overview
// (LiveCard) in the world chats. It shows up for six hours after a scheduled
// live started (table live_schedules); the chat itself is emptied every six
// hours by the cron.

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/recherche_tief_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'rt_staerke.dart';

/// A live that started within the last six hours.
class RtLiveSession {
  const RtLiveSession(this.topic, this.start);
  final String topic;
  final DateTime start;
}

Future<RtLiveSession?> rtRecentLive(String world) async {
  final now = DateTime.now().toUtc();
  final rows = await Supabase.instance.client
      .from('live_schedules')
      .select('topic,starts_at')
      .eq('world', world)
      .gte(
          'starts_at', now.subtract(const Duration(hours: 6)).toIso8601String())
      .lte('starts_at', now.toIso8601String())
      .order('starts_at', ascending: false)
      .limit(1);
  if (rows.isEmpty) return null;
  return RtLiveSession('${rows.first['topic']}',
      DateTime.parse('${rows.first['starts_at']}').toLocal());
}

/// Chat lines of the world room since the live started.
Future<List<RtChatLine>> rtLiveChat(String world, DateTime since) async {
  final rows = await Supabase.instance.client
      .from('chat_messages')
      .select('content,message,username,created_at,is_deleted')
      .eq('room_id', '$world-allgemein')
      .gte('created_at', since.toUtc().toIso8601String())
      .order('created_at')
      .limit(400);
  return [
    for (final r in rows)
      if (r['is_deleted'] != true)
        RtChatLine(
          '${r['username'] ?? ''}',
          '${r['content'] ?? r['message'] ?? ''}',
          DateTime.tryParse('${r['created_at']}')?.toLocal() ?? since,
        ),
  ].where((l) => l.text.trim().isNotEmpty).toList();
}

/// Link under the live overview; hidden when no live ran recently.
class LiveRueckblickLink extends StatefulWidget {
  const LiveRueckblickLink(
      {super.key, required this.world, required this.accent});

  final String world;
  final Color accent;

  @override
  State<LiveRueckblickLink> createState() => _LiveRueckblickLinkState();
}

class _LiveRueckblickLinkState extends State<LiveRueckblickLink> {
  RtLiveSession? _live;

  @override
  void initState() {
    super.initState();
    rtRecentLive(widget.world).then((l) {
      if (mounted) setState(() => _live = l);
    }).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final l = _live;
    if (l == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: WBLinkRow(
        accent: widget.accent,
        link: WBTodayLink(
          icon: Icons.history,
          label: 'Rückblick auf das Live',
          sub: '„${l.topic}“: Themen und geteilte Quellen',
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  LiveRueckblickScreen(world: widget.world, session: l),
            ),
          ),
        ),
      ),
    );
  }
}

class LiveRueckblickScreen extends StatefulWidget {
  const LiveRueckblickScreen({
    super.key,
    required this.world,
    required this.session,
    this.service,
    this.initial,
  });

  final String world;
  final RtLiveSession session;
  final RechercheTiefService? service;
  final RtLive? initial;

  @override
  State<LiveRueckblickScreen> createState() => _LiveRueckblickScreenState();
}

class _LiveRueckblickScreenState extends State<LiveRueckblickScreen> {
  late final RechercheTiefService _service =
      widget.service ?? RechercheTiefService();
  RtLive? _result;
  String? _message;

  @override
  void initState() {
    super.initState();
    _result = widget.initial;
    // After the first frame: _load calls setState right away.
    if (_result == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _message = null);
    try {
      final lines = await rtLiveChat(widget.world, widget.session.start);
      final r = await _service.liveRueckblick(
          widget.world, widget.session.topic, lines);
      if (mounted) setState(() => _result = r);
    } on RtNetError catch (e) {
      if (mounted) setState(() => _message = e.message);
    } catch (_) {
      if (mounted)
        setState(() => _message = 'Der Chat ließ sich gerade nicht lesen.');
    }
  }

  WBWorld get _w => WBWorld.values
      .firstWhere((w) => w.name == widget.world, orElse: () => WBWorld.materie);

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final s = widget.session;
    return WBSubPage(
      world: _w,
      title: 'Rückblick auf das Live',
      onRefresh: _load,
      children: [
        PlainText(s.topic,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
        Text(
          'Live ab ${s.start.hour}:${s.start.minute.toString().padLeft(2, '0')} Uhr. '
          'Nur aus dem Welt-Chat und geteilten Links, ohne Tonaufnahme.',
          style: rtGrey,
        ),
        const SizedBox(height: 12),
        if (r == null && _message == null) const LinearProgressIndicator(),
        if (_message != null) Text(_message!, style: rtGrey),
        if (r != null) ...[
          if (r.note.isNotEmpty) Text(r.note, style: rtGrey),
          if (r.summary.isNotEmpty) ...[
            const RtHeading(Icons.forum, 'Kurzfassung'),
            PlainText(r.summary, style: rtBody),
            const SizedBox(height: 6),
            Text('Aus ${r.count} Chat-Nachrichten, von der KI zusammengefasst.',
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ],
          if (r.themes.isNotEmpty) ...[
            const RtHeading(Icons.hub_outlined, 'Themen'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in r.themes)
                  Chip(
                    label: PlainText(t),
                    backgroundColor: rtCard,
                    side: const BorderSide(color: rtLine),
                  ),
              ],
            ),
          ],
          if (r.questions.isNotEmpty) ...[
            const RtHeading(Icons.help_outline, 'Offene Fragen'),
            for (final q in r.questions)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: PlainText('• $q', style: rtBody),
              ),
          ],
          RtHeading(Icons.link, 'Geteilte Quellen',
              sub: r.sources.isEmpty
                  ? 'Im Chat wurden keine Links geteilt.'
                  : ''),
          for (final src in r.sources)
            RtSourceLine(src.host, src.url, extra: 'geteilt von ${src.by}'),
        ],
      ],
    );
  }
}
