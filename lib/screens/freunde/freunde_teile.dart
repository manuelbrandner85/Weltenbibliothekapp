// Building blocks of the friends pages: a person in a row, the contact card
// of one person, the QR code, "Wer darf mich erreichen?" and a new group.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../services/calls/call_api.dart'
    show CallError, CallLogEntry, CallMember;
import '../../services/calls/call_favourites.dart';
import '../../services/chat/freunde_zaehler.dart';
import '../../services/chat/friend_service.dart';
import '../../widgets/community_safety.dart' show confirmAndBlock;
import '../calls/anrufe_screen.dart' show callLine, callWhen;
import '../calls/call_screen.dart' show CallAvatar;
import '../calls/call_sheets.dart' show CallInk, SheetChoice, startCall;
import 'direkt_chat_screen.dart';
import 'freunde_scanner.dart';
import 'freunde_screen.dart' show chatWhen;

void friendToast(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<T?> friendSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CallInk.sheet,
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (c) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
        child: SafeArea(top: false, child: child),
      ),
    );

CallMember callMemberOf(FriendPerson p) =>
    CallMember(id: p.id, name: p.name, avatar: p.avatar, state: '');

/// Opens the conversation with one person, or says why it cannot be opened.
Future<void> openDirectChat(BuildContext context, String personId,
    {FriendService? service, bool record = false}) async {
  final nav = Navigator.of(context);
  try {
    final chat = await (service ?? FriendService.instance).open(personId);
    await nav.push(MaterialPageRoute<void>(
      builder: (_) =>
          DirektChatScreen(chat: chat, service: service, record: record),
    ));
  } on FriendError catch (e) {
    if (context.mounted) friendToast(context, e.message);
  }
}

/// After a call nobody took: leave a voice message or write instead.
Future<void> offerVoiceMessage(BuildContext context, CallMember person) async {
  final record = await friendSheet<bool>(
      context,
      Builder(
        builder: (c) => Padding(
          padding: const EdgeInsets.fromLTRB(0, 24, 0, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text('${person.name} war nicht zu erreichen',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: CallInk.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
            ),
            SheetChoice(
                icon: Icons.mic_rounded,
                strong: true,
                label: 'Sprachnachricht hinterlassen',
                detail: 'Die Aufnahme beginnt sofort',
                onTap: () => Navigator.pop(c, true)),
            SheetChoice(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Nachricht schreiben',
                onTap: () => Navigator.pop(c, false)),
          ]),
        ),
      ));
  if (record != null && context.mounted) {
    await openDirectChat(context, person.id, record: record);
  }
}

/// Opens the page of a scanned QR code or of a notice.
Future<void> openFriendById(BuildContext context, String personId,
    {FriendService? service}) async {
  final svc = service ?? FriendService.instance;
  try {
    final p = await svc.person(personId);
    if (!context.mounted) return;
    if (p == null) {
      friendToast(context, 'Das ist dein eigener Code.');
      return;
    }
    await friendSheet<void>(
        context, FriendPersonSheet(person: p, service: svc));
  } on FriendError catch (e) {
    if (context.mounted) friendToast(context, e.message);
  }
}

class FriendAvatar extends StatelessWidget {
  const FriendAvatar(
      {super.key,
      required this.name,
      this.url,
      this.online = false,
      this.group = false,
      this.size = 48});
  final String name;
  final String? url;
  final bool online;
  final bool group;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(children: [
          if (group)
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: CallInk.goldSoft,
                border: Border.all(color: const Color(0x66E8C98A), width: 1.5),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.groups, color: CallInk.gold, size: size * 0.5),
            )
          else
            CallAvatar(name: name, url: url, size: size),
          if (online)
            Positioned(
              right: 0,
              bottom: 0,
              child: Semantics(
                label: 'online',
                child: Container(
                  width: size * 0.28,
                  height: size * 0.28,
                  decoration: BoxDecoration(
                    color: const Color(0xFF57C27B),
                    shape: BoxShape.circle,
                    border: Border.all(color: CallInk.page, width: 2),
                  ),
                ),
              ),
            ),
        ]),
      );
}

/// Picture, name, a line below and something at the end.
class FriendRow extends StatelessWidget {
  const FriendRow({
    super.key,
    required this.avatar,
    required this.title,
    this.line,
    this.lineColor = CallInk.text2,
    this.trailing,
    this.onTap,
    this.onLongPress,
  });
  final Widget avatar;
  final String title;
  final String? line;
  final Color lineColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(children: [
              avatar,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: CallInk.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    if (line != null) ...[
                      const SizedBox(height: 3),
                      Text(line!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: lineColor, fontSize: 14)),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ]),
          ),
        ),
      );
}

class RoundAction extends StatelessWidget {
  const RoundAction(this.icon, this.tooltip, this.onTap,
      {super.key, this.strong = false});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: strong ? CallInk.gold : CallInk.goldSoft,
          foregroundColor: strong ? CallInk.page : CallInk.gold,
          minimumSize: const Size.square(44),
        ),
        icon: Icon(icon, size: 20),
      );
}

/// Everything I can do with one person: call, video, write, leave a voice
/// message, what we last said and called, favourite, mute, friendship and
/// blocking.
class FriendPersonSheet extends StatefulWidget {
  const FriendPersonSheet({
    super.key,
    required this.person,
    required this.service,
    this.now,
    this.chat,
    this.calls = const [],
    this.favourites,
  });
  final FriendPerson person;
  final FriendService service;
  final DateTime? now;

  /// Our conversation, when there is one: its last message and muting.
  final DirectChat? chat;

  /// My calls; the ones with this person are shown.
  final List<CallLogEntry> calls;
  final CallFavourites? favourites;

  @override
  State<FriendPersonSheet> createState() => _FriendPersonSheetState();
}

class _FriendPersonSheetState extends State<FriendPersonSheet> {
  late FriendPerson _p = widget.person;
  late DirectChat? _chat = widget.chat;
  late final CallFavourites _favs =
      widget.favourites ?? CallFavourites.instance;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _favs.loadLocal();
  }

  Future<void> _do(Future<FriendPerson> Function() change) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final before = _p.state;
      final p = await change();
      if (before == 'asks' && p.isFriend) {
        unawaited(FriendAcceptLog.instance.accepted(p));
      }
      if (mounted) setState(() => _p = p);
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _mute() async {
    final c = _chat;
    if (c == null || _busy) return;
    setState(() => _busy = true);
    try {
      final now = await widget.service.set(c.id, muted: !c.muted);
      if (mounted) setState(() => _chat = now);
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _favourite() async {
    try {
      final added = await _favs
          .toggle(FavouritePerson(id: _p.id, name: _p.name, avatar: _p.avatar));
      if (!mounted) return;
      friendToast(
          context,
          added
              ? '${_p.name} steht jetzt bei den Favoriten.'
              : '${_p.name} ist kein Favorit mehr.');
    } on CallError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  void _leave(Future<void> Function(BuildContext context) then) {
    final nav = Navigator.of(context);
    nav.pop();
    then(nav.context);
  }

  Widget _big(IconData icon, String label, VoidCallback onTap,
          {bool strong = false}) =>
      Expanded(
        child: Column(children: [
          RoundAction(icon, label, onTap, strong: strong),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CallInk.text2, fontSize: 12.5)),
        ]),
      );

  List<Widget> _history(DateTime now) {
    final calls = [
      for (final e in widget.calls)
        if (e.others.length == 1 && e.others.first.id == _p.id) e,
    ]..sort((a, b) => b.when.compareTo(a.when));
    final c = _chat;
    final hasText = c != null && c.lastAt != null;
    if (!hasText && calls.isEmpty) return const [];
    return [
      const Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 6),
        child: Text('Zuletzt zwischen euch',
            style: TextStyle(color: CallInk.text3, fontSize: 13.5)),
      ),
      if (hasText)
        _HistoryLine(
          icon: Icons.chat_bubble_outline_rounded,
          text: c.preview,
          when: chatWhen(c.lastAt!, now),
        ),
      for (final e in calls.take(4))
        _HistoryLine(
          icon: e.video
              ? Icons.videocam_rounded
              : e.outgoing
                  ? Icons.north_east_rounded
                  : Icons.south_west_rounded,
          text: callLine(e),
          when: callWhen(e.when, now),
          missed: e.missed,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now ?? DateTime.now();
    final seen = seenText(_p, now);
    final svc = widget.service;
    final member = callMemberOf(_p);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 28, 0, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(
          child: FriendAvatar(
              name: _p.name, url: _p.avatar, online: _p.online, size: 92),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(_p.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: CallInk.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 4),
        Text(
            [
              if (_p.isFriend) 'Freund',
              if (_p.state == 'asks') 'möchte dein Freund sein',
              if (_p.state == 'asked') 'Anfrage läuft',
              if (seen != null) seen,
            ].join(' · '),
            textAlign: TextAlign.center,
            style: TextStyle(
                color: _p.online ? const Color(0xFF7FD69C) : CallInk.text2,
                fontSize: 14)),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _big(Icons.phone_rounded, 'Anrufen',
                () => _leave((c) => startCall(c, [member], video: false)),
                strong: true),
            _big(Icons.videocam_rounded, 'Video',
                () => _leave((c) => startCall(c, [member], video: true))),
            _big(Icons.chat_bubble_outline_rounded, 'Schreiben',
                () => _leave((c) => openDirectChat(c, _p.id, service: svc))),
            _big(
                Icons.mic_rounded,
                'Sprach-\nnachricht',
                () => _leave((c) =>
                    openDirectChat(c, _p.id, service: svc, record: true))),
          ]),
        ),
        ..._history(now),
        const SizedBox(height: 12),
        const Divider(height: 1, color: CallInk.line),
        const SizedBox(height: 4),
        switch (_p.state) {
          'friend' => const SizedBox.shrink(),
          'asked' => SheetChoice(
              icon: Icons.schedule,
              label: 'Anfrage ist unterwegs',
              detail: 'Tippen nimmt sie zurück',
              onTap: () => _do(() => svc.remove(_p.id))),
          'asks' => Column(children: [
              SheetChoice(
                  icon: Icons.check_rounded,
                  strong: true,
                  label: 'Freundschaft annehmen',
                  onTap: () => _do(() => svc.answer(_p.id, yes: true))),
              SheetChoice(
                  icon: Icons.close_rounded,
                  label: 'Ablehnen',
                  onTap: () => _do(() => svc.answer(_p.id, yes: false))),
            ]),
          _ => SheetChoice(
              icon: Icons.person_add_rounded,
              strong: true,
              label: 'Freundschaft anfragen',
              onTap: () => _do(() => svc.ask(_p.id))),
        },
        ValueListenableBuilder<List<FavouritePerson>>(
          valueListenable: _favs.people,
          builder: (_, __, ___) {
            final fav = _favs.isFavourite(_p.id);
            return SheetChoice(
                icon: fav ? Icons.star_rounded : Icons.star_outline_rounded,
                label: fav ? 'Aus den Favoriten nehmen' : 'Zu den Favoriten',
                detail: fav ? null : 'Steht dann oben, ein Tipp ruft an',
                onTap: _favourite);
          },
        ),
        if (_chat case final c?)
          SheetChoice(
              icon: c.muted
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
              label: c.muted ? 'Stumm aufheben' : 'Stummschalten',
              detail: c.muted
                  ? 'Neue Nachrichten melden sich wieder'
                  : 'Nachrichten kommen an, aber ohne Ton',
              onTap: _mute),
        if (_p.isFriend)
          SheetChoice(
              icon: Icons.person_remove_rounded,
              label: 'Freundschaft beenden',
              detail: 'Eure Nachrichten bleiben erhalten',
              onTap: () => _do(() => svc.remove(_p.id))),
        if (!_p.blocked)
          SheetChoice(
              icon: Icons.block,
              label: 'Blockieren',
              onTap: () =>
                  _leave((c) => confirmAndBlock(c, id: _p.id, name: _p.name))),
      ]),
    );
  }
}

class _HistoryLine extends StatelessWidget {
  const _HistoryLine(
      {required this.icon,
      required this.text,
      required this.when,
      this.missed = false});
  final IconData icon;
  final String text;
  final String when;
  final bool missed;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 5, 20, 5),
        child: Row(children: [
          Icon(icon, size: 18, color: missed ? CallInk.missed : CallInk.text3),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: missed ? CallInk.missed : CallInk.text,
                    fontSize: 14.5)),
          ),
          const SizedBox(width: 8),
          Text(when,
              style: const TextStyle(color: CallInk.text3, fontSize: 13)),
        ]),
      );
}

/// My code: others scan it with the camera of their phone.
class FriendQrSheet extends StatelessWidget {
  const FriendQrSheet({super.key, required this.me, required this.name});
  final String me;
  final String name;

  @override
  Widget build(BuildContext context) {
    final link = FriendService.linkOf(me);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      child: Column(children: [
        const Text('Mein Freunde-Code',
            style: TextStyle(
                color: CallInk.text,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        const Text(
            'Wer ihn mit der Handykamera scannt, landet in der '
            'Weltenbibliothek bei dir und kann dich als Freund anfragen.',
            textAlign: TextAlign.center,
            style: TextStyle(color: CallInk.text2, fontSize: 14, height: 1.45)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Semantics(
            image: true,
            label: 'QR-Code von $name',
            child: QrImageView(
              data: link,
              size: 220,
              padding: EdgeInsets.zero,
              backgroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(name,
            style: const TextStyle(
                color: CallInk.text,
                fontSize: 17,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: CallInk.gold,
              foregroundColor: CallInk.page,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => Share.share(
                'Werde mein Freund in der Weltenbibliothek:\n$link'),
            icon: const Icon(Icons.share_rounded, size: 20),
            label: const Text('Link verschicken'),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            style: TextButton.styleFrom(
                foregroundColor: CallInk.gold,
                minimumSize: const Size.fromHeight(48)),
            onPressed: () async {
              final nav = Navigator.of(context);
              nav.pop();
              final id = await nav.push<String>(
                  MaterialPageRoute(builder: (_) => const FreundeScanner()));
              if (id != null && nav.context.mounted) {
                await openFriendById(nav.context, id);
              }
            },
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
            label: const Text('Code einer anderen Person scannen'),
          ),
        ),
      ]),
    );
  }
}

/// "Wer darf mich erreichen?" and what others see of me.
class ReachSettingsSheet extends StatefulWidget {
  const ReachSettingsSheet(
      {super.key, required this.settings, required this.service});
  final ReachSettings settings;
  final FriendService service;

  @override
  State<ReachSettingsSheet> createState() => _ReachSettingsSheetState();
}

class _ReachSettingsSheetState extends State<ReachSettingsSheet> {
  late ReachSettings _s = widget.settings;

  Future<void> _save(Map<String, dynamic> set) async {
    try {
      final s = await widget.service.saveSettings(set);
      if (mounted) setState(() => _s = s);
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  Widget _who(String title, String key, String value) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(color: CallInk.text, fontSize: 16)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              FriendChip(
                  label: 'Alle',
                  selected: value == 'all',
                  onTap: () => _save({key: 'all'})),
              FriendChip(
                  label: 'Nur Freunde',
                  selected: value == 'friends',
                  onTap: () => _save({key: 'friends'})),
              FriendChip(
                  label: 'Niemand',
                  selected: value == 'none',
                  onTap: () => _save({key: 'none'})),
            ]),
          ],
        ),
      );

  Widget _switch(String title, String sub, String key, bool value) =>
      MergeSemantics(
        child: InkWell(
          onTap: () => _save({key: !value}),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style:
                            const TextStyle(color: CallInk.text, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(
                            color: CallInk.text2, fontSize: 13, height: 1.4)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch(
                value: value,
                activeColor: CallInk.gold,
                onChanged: (v) => _save({key: v}),
              ),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Text('Wer darf mich erreichen?',
                    style: TextStyle(
                        color: CallInk.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w600)),
              ),
              _who('Nachrichten schreiben', 'messages_from', _s.messagesFrom),
              _who('Anrufen', 'calls_from', _s.callsFrom),
              const SizedBox(height: 20),
              const Divider(height: 1, color: CallInk.line),
              _switch(
                  'Online anzeigen',
                  'Andere sehen, ob du da bist und wann zuletzt.',
                  'show_online',
                  _s.showOnline),
              _switch(
                  'Lesebestätigung',
                  'Andere sehen, dass du gelesen hast. Ausgeschaltet siehst '
                      'du es auch bei ihnen nicht.',
                  'read_ticks',
                  _s.readTicks),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Text(
                    'Eure Direktnachrichten lesen nur die Personen im Chat. '
                    'Das Team sieht nur eine Nachricht, die jemand meldet.',
                    style: TextStyle(
                        color: CallInk.text3, fontSize: 13, height: 1.45)),
              ),
            ],
          ),
        ),
      );
}

class FriendChip extends StatelessWidget {
  const FriendChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? CallInk.gold : CallInk.raised,
          shape: StadiumBorder(
              side: BorderSide(color: selected ? CallInk.gold : CallInk.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Text(label,
                  style: TextStyle(
                      color: selected ? CallInk.page : CallInk.text2,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      );
}

/// Choice of friends. Pops their ids; with [askName] the first entry of the
/// list is the name of the group.
class PickFriendsSheet extends StatefulWidget {
  const PickFriendsSheet({
    super.key,
    required this.friends,
    required this.title,
    required this.button,
    this.askName = false,
    this.max = 7,
  });
  final List<FriendPerson> friends;
  final String title;
  final String button;
  final bool askName;
  final int max;

  @override
  State<PickFriendsSheet> createState() => _PickFriendsSheetState();
}

class _PickFriendsSheetState extends State<PickFriendsSheet> {
  final _name = TextEditingController();
  final Set<String> _ids = {};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ready =>
      _ids.isNotEmpty && (!widget.askName || _name.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Text(widget.title,
                  style: const TextStyle(
                      color: CallInk.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
            ),
            if (widget.askName)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: TextField(
                  controller: _name,
                  maxLength: 60,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: CallInk.text, fontSize: 16),
                  cursorColor: CallInk.gold,
                  decoration: const InputDecoration(
                    hintText: 'Name der Gruppe',
                    hintStyle: TextStyle(color: CallInk.text3),
                    counterText: '',
                    enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: CallInk.line)),
                    focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: CallInk.gold)),
                  ),
                ),
              ),
            if (widget.friends.isEmpty)
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Text(
                    'Hier erscheinen deine Freunde. Finde zuerst jemanden.',
                    style: TextStyle(color: CallInk.text2, fontSize: 15)),
              ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final p in widget.friends)
                    Semantics(
                      selected: _ids.contains(p.id),
                      child: FriendRow(
                        avatar: FriendAvatar(
                            name: p.name,
                            url: p.avatar,
                            online: p.online,
                            size: 44),
                        title: p.name,
                        trailing: Icon(
                            _ids.contains(p.id)
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: _ids.contains(p.id)
                                ? CallInk.gold
                                : CallInk.text3),
                        onTap: () => setState(() {
                          if (!_ids.remove(p.id) && _ids.length < widget.max) {
                            _ids.add(p.id);
                          }
                        }),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: CallInk.gold,
                  foregroundColor: CallInk.page,
                  disabledBackgroundColor: CallInk.raisedHi,
                  disabledForegroundColor: CallInk.text3,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _ready
                    ? () => Navigator.pop(context, <String>[
                          if (widget.askName) _name.text.trim(),
                          ..._ids,
                        ])
                    : null,
                child: Text(widget.button),
              ),
            ),
          ],
        ),
      );
}
