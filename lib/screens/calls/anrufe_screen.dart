import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

import '../../services/calls/call_api.dart';
import '../../services/calls/call_controller.dart';
import 'call_people_sheet.dart';
import 'call_screen.dart';

/// "Heute, 14:05" / "Gestern, 09:12" / "12.12., 18:40".
String callWhen(DateTime t, DateTime now) {
  final hm =
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Heute, $hm';
  if (diff == 1) return 'Gestern, $hm';
  return '${t.day}.${t.month}.${t.year == now.year ? '' : t.year}, $hm';
}

/// "Ausgehend · 3:12", "Verpasst", "Abgelehnt" ...
String callLine(CallLogEntry e) {
  final kind = e.video ? 'Video' : '';
  String how;
  if (e.missed) {
    how = 'Verpasst';
  } else if (!e.outgoing && e.myState == 'declined') {
    how = 'Abgelehnt';
  } else if (!e.outgoing && e.myState == 'busy') {
    how = 'Während eines Gesprächs';
  } else if (e.unanswered) {
    final o = e.others;
    how = o.length == 1 && o.first.state == 'declined'
        ? 'Abgelehnt'
        : o.length == 1 && o.first.state == 'busy'
            ? 'Besetzt'
            : 'Nicht angenommen';
  } else {
    final d = Duration(seconds: e.seconds);
    how = '${e.outgoing ? 'Ausgehend' : 'Eingehend'} · ${callClock(d)}';
  }
  return kind.isEmpty ? how : '$kind · $how';
}

/// The call log with "new call", call back and the ringing permission.
class AnrufeScreen extends StatefulWidget {
  const AnrufeScreen({super.key, this.api, this.initial});

  final CallApi? api;

  /// For previews: a fixed list instead of asking the server.
  final List<CallLogEntry>? initial;

  @override
  State<AnrufeScreen> createState() => _AnrufeScreenState();
}

class _AnrufeScreenState extends State<AnrufeScreen> {
  late final CallApi _api = widget.api ?? CallController.instance.api;
  List<CallLogEntry>? _list;
  String? _error;
  bool _canRingFull = true;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _list = widget.initial;
    } else {
      _load();
      _checkRinging();
    }
  }

  Future<void> _checkRinging() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final ok = await FlutterCallkitIncoming.canUseFullScreenIntent();
      if (mounted) setState(() => _canRingFull = ok);
    } catch (_) {/* older Android: always allowed */}
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final list = await _api.history();
      if (mounted) setState(() => _list = list);
    } on CallError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _newCall({required bool video}) async {
    final me = CallController.instance.me;
    final people = await showCallPeopleSheet(context,
        title: video ? 'Videoanruf' : 'Anrufen', exclude: {if (me != null) me});
    if (people == null || people.isEmpty) return;
    await CallController.instance.call(people, video: video);
    if (mounted) _load();
  }

  Future<void> _callAgain(CallLogEntry e, {required bool video}) async {
    final people = e.others.where((m) => m.id.isNotEmpty).toList();
    if (people.isEmpty) return;
    await CallController.instance.call(people, video: video);
    if (mounted) _load();
  }

  Future<bool> _ask(String title, String text, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(yes)),
          ],
        ),
      ) ==
      true;

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Asks, then removes one call from my log on the server. True = gone.
  Future<bool> _forgetOnServer(CallLogEntry e) async {
    if (!await _ask(
        'Aus der Liste entfernen?',
        'Der Anruf verschwindet nur aus deiner Liste. Die anderen sehen ihn weiter.',
        'Entfernen')) {
      return false;
    }
    try {
      final ok = await _api.forget(e.id);
      if (!ok) _say('Ein laufender Anruf kann erst nach dem Ende entfernt werden.');
      return ok;
    } on CallError catch (err) {
      _say(err.message);
      return false;
    }
  }

  Future<void> _forget(CallLogEntry e) async {
    if (await _forgetOnServer(e) && mounted) {
      setState(() => _list?.removeWhere((x) => x.id == e.id));
    }
  }

  /// Empties my whole call log (finished calls; the others keep theirs).
  Future<void> _forgetAll() async {
    if (!await _ask(
        'Ganze Anrufliste löschen?',
        'Alle beendeten Anrufe verschwinden aus deiner Liste. Das lässt sich '
            'nicht rückgängig machen. Die anderen sehen ihre Anrufe weiter.',
        'Alles löschen')) {
      return;
    }
    try {
      final n = await _api.forgetAll();
      _say(n == 1 ? '1 Anruf gelöscht.' : '$n Anrufe gelöscht.');
      await _load();
    } on CallError catch (err) {
      _say(err.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0B16),
      body: RefreshIndicator(
        color: const Color(0xFFE8C98A),
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 210,
              backgroundColor: const Color(0xFF0E0B16),
              foregroundColor: Colors.white,
              actions: [
                if (_list?.isNotEmpty ?? false)
                  IconButton(
                    tooltip: 'Anrufliste löschen',
                    onPressed: _forgetAll,
                    icon: const Icon(Icons.delete_sweep_rounded),
                  ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsetsDirectional.only(start: 56, bottom: 14),
                title: const Text('Anrufe',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(callBackdrop,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x330E0B16), Color(0xF20E0B16)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: _BigAction(
                        icon: Icons.phone_in_talk_rounded,
                        label: 'Anrufen',
                        onTap: () => _newCall(video: false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BigAction(
                        icon: Icons.videocam_rounded,
                        label: 'Videoanruf',
                        onTap: () => _newCall(video: true),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_canRingFull)
              SliverToBoxAdapter(
                child: _Hint(
                  onAllow: () async {
                    await CallController.askForRingingScreen();
                    await _checkRinging();
                  },
                ),
              ),
            ..._content(),
          ],
        ),
      ),
    );
  }

  List<Widget> _content() {
    if (_error != null && _list == null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Message(
            text: _error!,
            action: 'Noch einmal',
            onAction: _load,
          ),
        ),
      ];
    }
    final list = _list;
    if (list == null) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
              child: CircularProgressIndicator(color: Color(0xFFE8C98A))),
        ),
      ];
    }
    if (list.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Message(
            text:
                'Noch keine Anrufe.\n\nRufe jemanden aus der Weltenbibliothek an – '
                'das Handy klingelt auch, wenn die App geschlossen ist. '
                'Während des Gesprächs kannst du weitere Personen dazuholen.',
          ),
        ),
      ];
    }
    final now = DateTime.now();
    return [
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Text(
            'Zum Entfernen einen Anruf zur Seite wischen.',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.only(top: 4, bottom: 32),
        sliver: SliverList.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final e = list[i];
            final names = e.others.map((m) => m.name).toList();
            final title = names.isEmpty
                ? 'Anruf'
                : names.length <= 2
                    ? names.join(' und ')
                    : '${names.take(2).join(', ')} und ${names.length - 2} weitere';
            final bad = e.missed;
            final tile = ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              leading: CallAvatar(
                  name: title,
                  url: e.others.length == 1 ? e.others.first.avatar : null,
                  size: 48),
              title: Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: bad ? const Color(0xFFFF8A7A) : Colors.white,
                      fontWeight: FontWeight.w600)),
              subtitle: Row(
                children: [
                  Icon(
                    e.outgoing
                        ? Icons.north_east_rounded
                        : Icons.south_west_rounded,
                    size: 14,
                    color:
                        bad ? const Color(0xFFFF8A7A) : const Color(0xFF3DDC84),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text('${callLine(e)} · ${callWhen(e.when, now)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 13)),
                  ),
                ],
              ),
              trailing: IconButton(
                tooltip: e.video ? 'Videoanruf' : 'Anrufen',
                onPressed: () => _callAgain(e, video: e.video),
                icon: Icon(
                    e.video
                        ? Icons.videocam_rounded
                        : Icons.phone_in_talk_rounded,
                    color: const Color(0xFF3DDC84)),
              ),
              onTap: () => _callAgain(e, video: false),
              onLongPress: () => _forget(e),
            );
            // Swipe sideways to remove one call from my list.
            return Dismissible(
              key: ValueKey('call-${e.id}'),
              background: const _SwipeDelete(alignment: Alignment.centerLeft),
              secondaryBackground:
                  const _SwipeDelete(alignment: Alignment.centerRight),
              confirmDismiss: (_) => _forgetOnServer(e),
              onDismissed: (_) =>
                  setState(() => _list?.removeWhere((x) => x.id == e.id)),
              child: tile,
            );
          },
        ),
      ),
    ];
  }
}

/// Red strip with a bin that shows while a call is swiped away.
class _SwipeDelete extends StatelessWidget {
  const _SwipeDelete({required this.alignment});
  final Alignment alignment;
  @override
  Widget build(BuildContext context) => Container(
        color: const Color(0xFF7A1F1F),
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text('Entfernen',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class _BigAction extends StatelessWidget {
  const _BigAction(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icon, color: const Color(0xFF3DDC84), size: 28),
                const SizedBox(height: 6),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      );
}

class _Hint extends StatelessWidget {
  const _Hint({required this.onAllow});
  final VoidCallback onAllow;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0x26E8C98A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x66E8C98A)),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Damit Anrufe auch bei gesperrtem Handy groß erscheinen, braucht die App eine Erlaubnis.',
                  style: TextStyle(color: Colors.white, height: 1.35),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: onAllow, child: const Text('Erlauben')),
            ],
          ),
        ),
      );
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, height: 1.45)),
              if (action != null) ...[
                const SizedBox(height: 16),
                OutlinedButton(onPressed: onAction, child: Text(action!)),
              ],
            ],
          ),
        ),
      );
}
