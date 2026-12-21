// Friends: conversations with the newest on top, the list of friends, open
// requests, the search for people, my QR code and who may reach me.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/chat/friend_service.dart';
import '../../services/restriction_guard.dart';
import '../../services/user_service.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/wb_skeleton.dart';
import '../calls/call_sheets.dart' show CallInk, startCall;
import 'direkt_chat_screen.dart';
import 'freunde_teile.dart';

/// "14:05", "Gestern", "Mo", "3.12." for the list of chats.
String chatWhen(DateTime t, DateTime now) {
  final days = DateTime(now.year, now.month, now.day)
      .difference(DateTime(t.year, t.month, t.day))
      .inDays;
  if (days <= 0) {
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }
  if (days == 1) return 'Gestern';
  if (days < 7) {
    return const ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'][t.weekday - 1];
  }
  return '${t.day}.${t.month}.${t.year == now.year ? '' : t.year}';
}

class FreundeScreen extends StatefulWidget {
  const FreundeScreen({
    super.key,
    this.service,
    this.now,
    this.startWithFriends = false,
  });
  final FriendService? service;

  /// For previews: a fixed "now".
  final DateTime? now;
  final bool startWithFriends;

  @override
  State<FreundeScreen> createState() => _FreundeScreenState();
}

class _FreundeScreenState extends State<FreundeScreen>
    with WidgetsBindingObserver {
  FriendService get _svc => widget.service ?? FriendService.instance;
  DateTime get _now => widget.now ?? DateTime.now();
  late bool _friendsTab = widget.startWithFriends;
  FriendLists? _lists;
  DmOverview? _chats;
  String? _error;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _poll = Timer.periodic(const Duration(seconds: 20), (_) => _load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    try {
      final r = await Future.wait<Object>([_svc.friends(), _svc.chats()]);
      if (!mounted) return;
      setState(() {
        _lists = r[0] as FriendLists;
        _chats = r[1] as DmOverview;
        _error = null;
      });
    } on FriendError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _then(Future<void> Function() what) async {
    await what();
    if (mounted) await _load();
  }

  Future<void> _answer(FriendPerson p, bool yes) => _then(() async {
        try {
          await _svc.answer(p.id, yes: yes);
          if (mounted && yes) {
            friendToast(context, '${p.name} und du seid jetzt Freunde.');
          }
        } on FriendError catch (e) {
          if (mounted) friendToast(context, e.message);
        }
      });

  Future<void> _openChat(DirectChat c) => _then(() async {
        await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => DirektChatScreen(chat: c, service: widget.service),
        ));
      });

  Future<void> _person(FriendPerson p) => _then(() => friendSheet<void>(
      context, FriendPersonSheet(person: p, service: _svc, now: widget.now)));

  Future<void> _find() => _then(() async {
        await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => FreundeSuchenScreen(service: _svc),
        ));
      });

  Future<void> _group() => _then(() async {
        final pick = await friendSheet<List<String>>(
            context,
            PickFriendsSheet(
              friends: _lists?.friends ?? const [],
              title: 'Neue Gruppe',
              button: 'Gruppe anlegen',
              askName: true,
            ));
        if (pick == null || !mounted) return;
        try {
          final chat = await _svc.createGroup(pick.first, pick.sublist(1));
          if (mounted) await _openChat(chat);
        } on FriendError catch (e) {
          if (mounted) friendToast(context, e.message);
        }
      });

  void _qr() {
    final me = _lists?.me;
    if (me == null) return;
    friendSheet<void>(
        context, FriendQrSheet(me: me, name: UserService.getCurrentUsername()));
  }

  @override
  Widget build(BuildContext context) {
    if (RestrictionGuard.instance.isRestricted('direct_messages')) {
      return const RestrictionGate(
          scope: 'direct_messages', page: true, child: SizedBox.shrink());
    }
    final lists = _lists;
    final chats = _chats;
    final unread = chats?.chats
            .where((c) => !c.muted)
            .fold<int>(0, (n, c) => n + c.unread) ??
        0;
    return Scaffold(
      backgroundColor: CallInk.page,
      appBar: AppBar(
        backgroundColor: CallInk.page,
        foregroundColor: CallInk.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Freunde',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
              tooltip: 'Mein Freunde-Code',
              onPressed: lists?.me == null ? null : _qr,
              icon: const Icon(Icons.qr_code)),
          IconButton(
              tooltip: 'Wer darf mich erreichen?',
              onPressed: lists == null
                  ? null
                  : () => _then(() => friendSheet<void>(
                      context,
                      ReachSettingsSheet(
                          settings: lists.settings, service: _svc))),
              icon: const Icon(Icons.tune_rounded)),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: lists == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: CallInk.gold,
              foregroundColor: CallInk.page,
              onPressed: _find,
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Freunde finden'),
            ),
      body: lists == null || chats == null
          ? (_error == null
              ? const WBListLoading()
              : _FriendsNotice(_error!, action: 'Noch einmal', onTap: _load))
          : RefreshIndicator(
              color: CallInk.gold,
              backgroundColor: CallInk.sheet,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 104),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (lists.incoming.isNotEmpty) _requests(lists.incoming),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Wrap(spacing: 8, runSpacing: 8, children: [
                      FriendChip(
                        label: unread == 0 ? 'Chats' : 'Chats ($unread neu)',
                        selected: !_friendsTab,
                        onTap: () => setState(() => _friendsTab = false),
                      ),
                      FriendChip(
                        label: lists.friends.isEmpty
                            ? 'Freunde'
                            : 'Freunde (${lists.friends.length})',
                        selected: _friendsTab,
                        onTap: () => setState(() => _friendsTab = true),
                      ),
                    ]),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: Text(_error!,
                          style: const TextStyle(
                              color: CallInk.missed, fontSize: 14)),
                    ),
                  ...(_friendsTab ? _friends(lists) : _conversations(chats)),
                ],
              ),
            ),
    );
  }

  Widget _requests(List<FriendPerson> list) => Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        padding: const EdgeInsets.fromLTRB(0, 14, 0, 6),
        decoration: BoxDecoration(
          color: CallInk.goldSoft,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
              child: Text(
                  list.length == 1
                      ? 'Möchte dein Freund sein'
                      : 'Möchten deine Freunde sein',
                  style: const TextStyle(
                      color: CallInk.gold,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ),
            for (final p in list)
              FriendRow(
                avatar: FriendAvatar(name: p.name, url: p.avatar, size: 44),
                title: p.name,
                onTap: () => _person(p),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  RoundAction(Icons.close_rounded, '${p.name} ablehnen',
                      () => _answer(p, false)),
                  const SizedBox(width: 8),
                  RoundAction(Icons.check_rounded, '${p.name} annehmen',
                      () => _answer(p, true),
                      strong: true),
                ]),
              ),
          ],
        ),
      );

  List<Widget> _conversations(DmOverview o) {
    if (o.chats.isEmpty) {
      return [
        _FriendsNotice(
          'Hier stehen deine Unterhaltungen. Tippe bei Freunden auf eine '
          'Person und schreib ihr.',
          action: 'Freunde ansehen',
          onTap: () async => setState(() => _friendsTab = true),
        ),
      ];
    }
    return [
      for (final c in o.chats)
        FriendRow(
          avatar: FriendAvatar(
            name: c.title,
            url: c.other?.avatar,
            online: c.other?.online ?? false,
            group: c.isGroup,
            size: 52,
          ),
          title: c.title,
          line: c.preview,
          lineColor: c.unread > 0 ? CallInk.text : CallInk.text2,
          onTap: () => _openChat(c),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (c.lastAt != null)
                Text(chatWhen(c.lastAt!, _now),
                    style: TextStyle(
                        color: c.unread > 0 ? CallInk.gold : CallInk.text3,
                        fontSize: 13)),
              const SizedBox(height: 5),
              if (c.unread > 0)
                _Unread(c.unread, muted: c.muted)
              else if (c.muted)
                const Icon(Icons.notifications_off_rounded,
                    size: 16, color: CallInk.text3, semanticLabel: 'stumm')
              else
                const SizedBox(height: 22),
            ],
          ),
        ),
    ];
  }

  List<Widget> _friends(FriendLists l) => [
        if (l.friends.isEmpty)
          _FriendsNotice(
            'Such jemanden über den Namen oder zeig deinen QR-Code. Sobald '
            'die Person zusagt, steht sie hier.',
            action: 'Meinen Code zeigen',
            onTap: () async => _qr(),
          )
        else ...[
          _GoldLine(
              icon: Icons.groups, label: 'Neue Gruppe anlegen', onTap: _group),
          for (final p in l.friends)
            FriendRow(
              avatar: FriendAvatar(
                  name: p.name, url: p.avatar, online: p.online, size: 48),
              title: p.name,
              line: seenText(p, _now),
              lineColor: p.online ? const Color(0xFF7FD69C) : CallInk.text2,
              onTap: () => _then(
                  () => openDirectChat(context, p.id, service: widget.service)),
              onLongPress: () => _person(p),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                RoundAction(Icons.phone_rounded, '${p.name} anrufen',
                    () => startCall(context, [callMemberOf(p)], video: false)),
                IconButton(
                    tooltip: 'Mehr zu ${p.name}',
                    onPressed: () => _person(p),
                    icon: const Icon(Icons.more_vert, color: CallInk.text3)),
              ]),
            ),
        ],
        if (l.outgoing.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text('Angefragt',
                style: TextStyle(color: CallInk.text3, fontSize: 14)),
          ),
          for (final p in l.outgoing)
            FriendRow(
              avatar: FriendAvatar(name: p.name, url: p.avatar, size: 44),
              title: p.name,
              line: 'wartet auf Antwort',
              onTap: () => _person(p),
              trailing: TextButton(
                style: TextButton.styleFrom(foregroundColor: CallInk.gold),
                onPressed: () => _then(() async {
                  try {
                    await _svc.remove(p.id);
                  } on FriendError catch (e) {
                    if (mounted) friendToast(context, e.message);
                  }
                }),
                child: const Text('Zurücknehmen'),
              ),
            ),
        ],
      ];
}

class _Unread extends StatelessWidget {
  const _Unread(this.count, {required this.muted});
  final int count;
  final bool muted;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$count neu',
        excludeSemantics: true,
        child: Container(
          height: 22,
          constraints: const BoxConstraints(minWidth: 22),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: muted ? CallInk.raisedHi : CallInk.gold,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(count > 99 ? '99+' : '$count',
                style: TextStyle(
                    color: muted ? CallInk.text : CallInk.page,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}

/// A line with a gold sign, for one action above a list.
class _GoldLine extends StatelessWidget {
  const _GoldLine(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                    color: CallInk.goldSoft, shape: BoxShape.circle),
                child: Icon(icon, color: CallInk.gold, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        color: CallInk.gold,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        ),
      );
}

class _FriendsNotice extends StatelessWidget {
  const _FriendsNotice(this.text, {required this.action, required this.onTap});
  final String text;
  final String action;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 48, 32, 24),
        child: Column(children: [
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: CallInk.text2, fontSize: 16, height: 1.5)),
          const SizedBox(height: 16),
          TextButton(
              style: TextButton.styleFrom(foregroundColor: CallInk.gold),
              onPressed: onTap,
              child: Text(action)),
        ]),
      );
}

/// Search for people by name.
class FreundeSuchenScreen extends StatefulWidget {
  const FreundeSuchenScreen({super.key, this.service, this.query});
  final FriendService? service;

  /// For previews.
  final String? query;

  @override
  State<FreundeSuchenScreen> createState() => _FreundeSuchenScreenState();
}

class _FreundeSuchenScreenState extends State<FreundeSuchenScreen> {
  FriendService get _svc => widget.service ?? FriendService.instance;
  late final _text = TextEditingController(text: widget.query);
  Timer? _wait;
  List<FriendPerson>? _found;
  String? _error;
  bool _loading = false;
  int _asked = 0;

  @override
  void initState() {
    super.initState();
    if (widget.query != null) _search();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _typed(String _) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 350), _search);
  }

  Future<void> _search() async {
    final q = _text.text.trim();
    final nr = ++_asked;
    if (q.length < 2) {
      if (!mounted) return;
      setState(() {
        _found = null;
        _error = null;
        _loading = false;
      });
      return;
    }
    if (mounted) setState(() => _loading = true);
    try {
      final r = await _svc.find(q);
      if (!mounted || nr != _asked) return;
      setState(() {
        _found = r;
        _error = null;
        _loading = false;
      });
    } on FriendError catch (e) {
      if (!mounted || nr != _asked) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _change(Future<FriendPerson> Function() change) async {
    try {
      final now = await change();
      if (!mounted) return;
      setState(() => _found = [
            for (final x in _found ?? const <FriendPerson>[])
              x.id == now.id ? now : x,
          ]);
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  Widget _action(FriendPerson p) => switch (p.state) {
        'friend' => const Text('Freund',
            style: TextStyle(color: CallInk.text3, fontSize: 14)),
        'asked' => const Text('Angefragt',
            style: TextStyle(color: CallInk.text3, fontSize: 14)),
        'asks' => FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: CallInk.gold, foregroundColor: CallInk.page),
            onPressed: () => _change(() => _svc.answer(p.id, yes: true)),
            child: const Text('Annehmen')),
        _ => RoundAction(Icons.person_add_rounded, '${p.name} anfragen',
            () => _change(() => _svc.ask(p.id))),
      };

  @override
  Widget build(BuildContext context) {
    final found = _found;
    final String? hint = _error ??
        (found == null
            ? 'Gib mindestens zwei Buchstaben vom Namen ein.'
            : found.isEmpty
                ? 'Niemand mit diesem Namen. Prüfe die Schreibweise oder lass '
                    'dir den QR-Code zeigen.'
                : null);
    return Scaffold(
      backgroundColor: CallInk.page,
      appBar: AppBar(
        backgroundColor: CallInk.page,
        foregroundColor: CallInk.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Freunde finden'),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TextField(
            controller: _text,
            autofocus: widget.query == null,
            onChanged: _typed,
            textInputAction: TextInputAction.search,
            style: const TextStyle(color: CallInk.text, fontSize: 16),
            cursorColor: CallInk.gold,
            decoration: InputDecoration(
              hintText: 'Name suchen',
              hintStyle: const TextStyle(color: CallInk.text3),
              filled: true,
              fillColor: CallInk.raised,
              prefixIcon:
                  const Icon(Icons.search_rounded, color: CallInk.text3),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: CallInk.gold)),
            ),
          ),
        ),
        SizedBox(
          height: 2,
          child: _loading
              ? const LinearProgressIndicator(
                  color: CallInk.gold, backgroundColor: Colors.transparent)
              : null,
        ),
        Expanded(
          child: hint != null
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(32, 32, 32, 0),
                  child: Text(hint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: CallInk.text2, fontSize: 15, height: 1.5)),
                )
              : ListView(children: [
                  for (final p in found!)
                    FriendRow(
                      avatar: FriendAvatar(
                          name: p.name, url: p.avatar, online: p.online),
                      title: p.name,
                      trailing: _action(p),
                      onTap: () async {
                        await friendSheet<void>(context,
                            FriendPersonSheet(person: p, service: _svc));
                        await _search();
                      },
                    ),
                ]),
        ),
      ]),
    );
  }
}
