// The friends area: one place for chats, calls, friends and requests. Four
// tabs with their own numbers, one search field for everything, the
// favourites and who is online, one plus button and the settings in one
// sheet.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../services/calls/call_api.dart';
import '../../services/calls/call_controller.dart';
import '../../services/calls/call_favourites.dart';
import '../../services/calls/call_quiet.dart';
import '../../services/chat/freunde_zaehler.dart';
import '../../services/chat/friend_service.dart';
import '../../services/restriction_guard.dart';
import '../../services/user_service.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/wb_skeleton.dart';
import '../calls/anrufe_screen.dart';
import '../calls/call_list_parts.dart' show QuietChoiceSheet, quietUntil;
import '../calls/call_people_sheet.dart';
import '../calls/call_sheets.dart' show CallInk, SheetChoice, startCall;
import '../shared/blocked_people_screen.dart';
import 'direkt_chat_screen.dart';
import 'freunde_kopf.dart';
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

/// The four tabs of the friends area, in their order.
enum FreundeTab { chats, anrufe, freunde, anfragen }

class FreundeScreen extends StatefulWidget {
  const FreundeScreen({
    super.key,
    this.service,
    this.now,
    this.startWithFriends = false,
    this.tab,
    this.callApi,
    this.calls,
    this.favourites,
    this.intro,
  });
  final FriendService? service;

  /// For previews: a fixed "now".
  final DateTime? now;

  /// Older way to open the tab of friends.
  final bool startWithFriends;
  final FreundeTab? tab;
  final CallApi? callApi;

  /// For previews: a fixed list of calls instead of asking the server.
  final List<CallLogEntry>? calls;
  final CallFavourites? favourites;

  /// For previews: show the introduction or not. Null asks the phone.
  final bool? intro;

  @override
  State<FreundeScreen> createState() => _FreundeScreenState();
}

class _FreundeScreenState extends State<FreundeScreen>
    with WidgetsBindingObserver {
  FriendService get _svc => widget.service ?? FriendService.instance;
  CallApi get _api => widget.callApi ?? CallController.instance.api;
  late final CallFavourites _favs =
      widget.favourites ?? CallFavourites.instance;
  DateTime get _now => widget.now ?? DateTime.now();
  late FreundeTab _tab = widget.tab ??
      (widget.startWithFriends ? FreundeTab.freunde : FreundeTab.chats);
  FriendLists? _lists;
  DmOverview? _chats;
  List<CallLogEntry> _calls = const [];
  String? _error;
  Timer? _poll;
  bool _intro = false;

  final _search = TextEditingController();
  Timer? _searchWait;
  List<FriendPerson>? _people;
  bool _peopleLoading = false;
  int _searchNr = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.calls != null) _calls = widget.calls!;
    _favs.loadLocal();
    if (widget.favourites == null) unawaited(_favs.refresh());
    unawaited(FriendAcceptLog.instance.load());
    _load();
    _poll = Timer.periodic(const Duration(seconds: 20), (_) => _load());
    if (_tab == FreundeTab.anrufe) _seenCalls();
    _checkIntro();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _searchWait?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _checkIntro() async {
    final show = widget.intro ?? await FreundeIntro.needed();
    if (show && mounted) setState(() => _intro = true);
  }

  void _introDone() {
    setState(() => _intro = false);
    unawaited(FreundeIntro.done());
  }

  Future<void> _load() async {
    final calls = widget.calls != null
        ? Future.value(widget.calls!)
        : _api.history().catchError((Object _) => _calls);
    try {
      final r = await Future.wait<Object>([_svc.friends(), _svc.chats()]);
      final c = await calls;
      if (!mounted) return;
      final lists = r[0] as FriendLists;
      setState(() {
        _lists = lists;
        _chats = r[1] as DmOverview;
        _calls = c;
        _error = null;
      });
      unawaited(FriendAcceptLog.instance.compare(lists));
      if (_tab == FreundeTab.anrufe) {
        unawaited(CallMissedBadge.instance.markSeen(_now));
      } else {
        unawaited(CallMissedBadge.instance.update(c));
      }
    } on FriendError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _seenCalls() => unawaited(CallMissedBadge.instance.markSeen(_now));

  void _go(FreundeTab t) {
    if (t == _tab) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _tab = t);
    if (t == FreundeTab.anrufe) _seenCalls();
  }

  Future<void> _then(Future<void> Function() what) async {
    await what();
    if (mounted) await _load();
  }

  // ── Actions ───────────────────────────────────────────────────────────
  Future<void> _answer(FriendPerson p, bool yes) => _then(() async {
        try {
          final now = await _svc.answer(p.id, yes: yes);
          if (yes) unawaited(FriendAcceptLog.instance.accepted(now, _now));
          if (mounted && yes) {
            friendToast(context, '${p.name} und du seid jetzt Freunde.');
          }
        } on FriendError catch (e) {
          if (mounted) friendToast(context, e.message);
        }
      });

  Future<void> _withdraw(FriendPerson p) => _then(() async {
        try {
          await _svc.remove(p.id);
        } on FriendError catch (e) {
          if (mounted) friendToast(context, e.message);
        }
      });

  Future<void> _openChat(DirectChat c) => _then(() async {
        await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => DirektChatScreen(chat: c, service: widget.service),
        ));
      });

  DirectChat? _chatWith(String personId) {
    for (final c in _chats?.chats ?? const <DirectChat>[]) {
      if (!c.isGroup && c.other?.id == personId) return c;
    }
    return null;
  }

  /// The contact card of a person.
  Future<void> _person(FriendPerson p) => _then(() => friendSheet<void>(
      context,
      FriendPersonSheet(
        person: p,
        service: _svc,
        now: widget.now,
        chat: _chatWith(p.id),
        calls: _calls,
        favourites: _favs,
      )));

  FriendPerson _known(String id, String name, String? avatar) {
    for (final f in [
      ...?_lists?.friends,
      ...?_lists?.incoming,
      ...?_lists?.outgoing
    ]) {
      if (f.id == id) return f;
    }
    return FriendPerson(id: id, name: name, avatar: avatar);
  }

  /// The card of somebody who may not be in my lists: asks the server first.
  Future<void> _personById(String id, String name, String? avatar) async {
    final known = _known(id, name, avatar);
    if (known.state != 'none') return _person(known);
    try {
      final p = await _svc.person(id);
      if (p != null && mounted) await _person(p);
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  Future<void> _find() => _then(() async {
        await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => FreundeSuchenScreen(
            service: _svc,
            suggestions: _suggestions(),
            me: _lists?.me,
          ),
        ));
      });

  /// People I wrote or talked with who are no friends yet.
  List<FriendPerson> _suggestions() {
    final skip = <String>{
      if (_lists?.me != null) _lists!.me!,
      for (final f in [
        ...?_lists?.friends,
        ...?_lists?.incoming,
        ...?_lists?.outgoing
      ])
        f.id,
    };
    final out = <String, FriendPerson>{};
    for (final c in _chats?.chats ?? const <DirectChat>[]) {
      final o = c.other;
      if (!c.isGroup && o != null && !skip.contains(o.id)) out[o.id] = o;
      if (c.isGroup) {
        for (final m in c.members) {
          if (!skip.contains(m.id)) out.putIfAbsent(m.id, () => m);
        }
      }
    }
    for (final e in _calls) {
      for (final o in e.others) {
        if (!skip.contains(o.id)) {
          out.putIfAbsent(o.id,
              () => FriendPerson(id: o.id, name: o.name, avatar: o.avatar));
        }
      }
    }
    return out.values.take(12).toList();
  }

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

  Future<void> _newChat() => _then(() async {
        final pick = await friendSheet<List<String>>(
            context,
            PickFriendsSheet(
              friends: _lists?.friends ?? const [],
              title: 'Neuer Chat',
              button: 'Chat öffnen',
              max: 1,
            ));
        if (pick == null || pick.isEmpty || !mounted) return;
        await openDirectChat(context, pick.first, service: widget.service);
      });

  Future<void> _newCall({required bool video}) async {
    final me = CallController.instance.me;
    final people = await showCallPeopleSheet(context,
        title: video ? 'Videoanruf' : 'Anrufen',
        exclude: {if (me != null) me, if (_lists?.me != null) _lists!.me!});
    if (people == null || people.isEmpty || !mounted) return;
    await startCall(context, people, video: video, api: _api);
    if (mounted) await _load();
  }

  void _qr() {
    final me = _lists?.me;
    if (me == null) return;
    friendSheet<void>(
        context, FriendQrSheet(me: me, name: UserService.getCurrentUsername()));
  }

  Future<void> _addFavourite() => _then(() async {
        final pick = await friendSheet<List<String>>(
            context,
            PickFriendsSheet(
              friends: [
                for (final f in _lists?.friends ?? const <FriendPerson>[])
                  if (!_favs.isFavourite(f.id)) f,
              ],
              title: 'Zu den Favoriten',
              button: 'Hinzufügen',
            ));
        if (pick == null || !mounted) return;
        for (final id in pick) {
          final f = _known(id, 'Mitglied', null);
          try {
            await _favs.toggle(
                FavouritePerson(id: f.id, name: f.name, avatar: f.avatar));
          } on CallError catch (e) {
            if (mounted) friendToast(context, e.message);
            break;
          }
        }
      });

  void _favouriteMore(FavouritePerson p) {
    final f = _known(p.id, p.name, p.avatar);
    _person(f);
  }

  /// One button for everything new.
  Future<void> _plus() async {
    final pick = await friendSheet<String>(
        context,
        Builder(
          builder: (c) => Padding(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('Neu',
                    style: TextStyle(
                        color: CallInk.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w600)),
              ),
              SheetChoice(
                  icon: Icons.chat_bubble_outline_rounded,
                  strong: true,
                  label: 'Neuer Chat',
                  detail: 'Einem Freund schreiben',
                  onTap: () => Navigator.pop(c, 'chat')),
              SheetChoice(
                  icon: Icons.phone_rounded,
                  label: 'Neuer Anruf',
                  onTap: () => Navigator.pop(c, 'call')),
              SheetChoice(
                  icon: Icons.videocam_rounded,
                  label: 'Neuer Videoanruf',
                  onTap: () => Navigator.pop(c, 'video')),
              SheetChoice(
                  icon: Icons.groups,
                  label: 'Neue Gruppe',
                  detail: 'Bis zu sieben Freunde in einem Chat',
                  onTap: () => Navigator.pop(c, 'group')),
              SheetChoice(
                  icon: Icons.person_add_rounded,
                  label: 'Freund hinzufügen',
                  detail: 'Name, QR-Code oder Einladungslink',
                  onTap: () => Navigator.pop(c, 'find')),
            ]),
          ),
        ));
    if (!mounted) return;
    switch (pick) {
      case 'chat':
        await _newChat();
      case 'call':
        await _newCall(video: false);
      case 'video':
        await _newCall(video: true);
      case 'group':
        await _group();
      case 'find':
        await _find();
    }
  }

  /// All settings of the area in one sheet.
  Future<void> _settings() async {
    final lists = _lists;
    if (lists == null) return;
    final muted = [
      for (final c in _chats?.chats ?? const <DirectChat>[])
        if (c.muted) c
    ];
    await friendSheet<void>(
      context,
      Builder(
        builder: (c) {
          void go(Future<void> Function(BuildContext context) then) {
            final nav = Navigator.of(c);
            nav.pop();
            then(nav.context);
          }

          final until = CallQuiet.instance.until.value;
          final quiet = until != null && until.isAfter(_now);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Einstellungen',
                      style: TextStyle(
                          color: CallInk.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w600)),
                ),
              ),
              SheetChoice(
                  icon: Icons.tune_rounded,
                  label: 'Wer darf mich erreichen?',
                  detail: 'Nachrichten, Anrufe, online und gelesen',
                  onTap: () => go((x) => _then(() => friendSheet<void>(
                      x,
                      ReachSettingsSheet(
                          settings: lists.settings, service: _svc))))),
              SheetChoice(
                  icon: quiet
                      ? Icons.notifications_off_rounded
                      : Icons.bedtime_rounded,
                  label: quiet
                      ? 'Ruhezeit bis ${quietUntil(until!, _now)}'
                      : 'Ruhezeit für Anrufe',
                  detail: quiet
                      ? 'Tippen beendet sie'
                      : 'Eine Zeit lang klingelt nichts',
                  onTap: () => go((x) => _quiet(x, quiet))),
              SheetChoice(
                  icon: Icons.notifications_off_rounded,
                  label: muted.isEmpty
                      ? 'Stummgeschaltete Chats'
                      : 'Stummgeschaltete Chats (${muted.length})',
                  detail: muted.isEmpty
                      ? 'Keiner – stumm schaltest du in der Kontaktkarte'
                      : 'Ton wieder einschalten',
                  onTap: () => go((x) => _mutedSheet(x, muted))),
              SheetChoice(
                  icon: Icons.block,
                  label: 'Blockierte Personen',
                  onTap: () => go((x) => Navigator.of(x).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const BlockedPeopleScreen())))),
              SheetChoice(
                  icon: Icons.qr_code,
                  label: 'Mein Freunde-Code',
                  onTap: () => go((_) async => _qr())),
            ]),
          );
        },
      ),
    );
  }

  Future<void> _quiet(BuildContext context, bool on) async {
    try {
      if (on) {
        await CallQuiet.instance.set(null);
        if (context.mounted) friendToast(context, 'Ruhezeit beendet.');
        return;
      }
      final to =
          await friendSheet<DateTime>(context, QuietChoiceSheet(now: _now));
      if (to == null) return;
      await CallQuiet.instance.set(to);
      if (context.mounted) {
        friendToast(context, 'Ruhezeit bis ${quietUntil(to, _now)}.');
      }
    } on CallError catch (e) {
      if (context.mounted) friendToast(context, e.message);
    }
  }

  Future<void> _mutedSheet(BuildContext context, List<DirectChat> muted) =>
      _then(() => friendSheet<void>(
            context,
            _MutedChatsSheet(chats: muted, service: _svc),
          ));

  // ── Building ──────────────────────────────────────────────────────────
  int get _unread =>
      _chats?.chats
          .where((c) => !c.muted)
          .fold<int>(0, (n, c) => n + c.unread) ??
      0;

  @override
  Widget build(BuildContext context) {
    if (RestrictionGuard.instance.isRestricted('direct_messages')) {
      return const RestrictionGate(
          scope: 'direct_messages', page: true, child: SizedBox.shrink());
    }
    final lists = _lists;
    final ownHeader = _tab != FreundeTab.anrufe;
    return Stack(children: [
      Scaffold(
        backgroundColor: CallInk.page,
        appBar: !ownHeader
            ? null
            : AppBar(
                backgroundColor: CallInk.page,
                foregroundColor: CallInk.text,
                elevation: 0,
                scrolledUnderElevation: 0,
                title: const Text('Freunde',
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                actions: [
                  IconButton(
                      tooltip: 'Mein Freunde-Code',
                      onPressed: lists?.me == null ? null : _qr,
                      icon: const Icon(Icons.qr_code)),
                  IconButton(
                      tooltip: 'Einstellungen',
                      onPressed: lists == null ? null : _settings,
                      icon: const Icon(Icons.settings_outlined)),
                  const SizedBox(width: 4),
                ],
              ),
        floatingActionButton: lists == null || !ownHeader
            ? null
            : FloatingActionButton(
                tooltip: 'Neu: Chat, Anruf, Gruppe oder Freund',
                backgroundColor: CallInk.gold,
                foregroundColor: CallInk.page,
                elevation: 2,
                highlightElevation: 4,
                onPressed: _plus,
                child: const Icon(Icons.add_rounded, size: 30),
              ),
        bottomNavigationBar: _nav(),
        body: IndexedStack(
          index: _tab.index,
          children: [
            _own(FreundeTab.chats),
            AnrufeScreen(
              api: widget.callApi,
              initial: widget.calls,
              favourites: widget.favourites,
              now: widget.now,
            ),
            _own(FreundeTab.freunde),
            _own(FreundeTab.anfragen),
          ],
        ),
      ),
      if (_intro)
        Positioned.fill(child: FreundeIntroOverlay(onDone: _introDone)),
    ]);
  }

  Widget _nav() {
    Widget icon(IconData i, int n, String what) => Semantics(
          label: n == 0 ? null : '$n $what',
          child: Badge(
            isLabelVisible: n > 0,
            backgroundColor: CallInk.missed,
            label: Text(n > 99 ? '99+' : '$n'),
            child: Icon(i),
          ),
        );
    final requests = _lists?.incoming.length ?? 0;
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: CallInk.sheet,
        indicatorColor: CallInk.goldSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: s.contains(WidgetState.selected)
                ? CallInk.gold
                : CallInk.text2)),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? CallInk.gold
                : CallInk.text2)),
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: CallMissedBadge.instance.count,
        builder: (_, missed, __) => NavigationBar(
          selectedIndex: _tab.index,
          onDestinationSelected: (i) => _go(FreundeTab.values[i]),
          height: 68,
          destinations: [
            NavigationDestination(
                icon: icon(
                    Icons.chat_bubble_outline_rounded, _unread, 'ungelesen'),
                selectedIcon:
                    icon(Icons.chat_bubble_rounded, _unread, 'ungelesen'),
                label: 'Chats'),
            NavigationDestination(
                icon: icon(Icons.phone_rounded, missed, 'verpasst'),
                selectedIcon: icon(Icons.phone_rounded, 0, 'verpasst'),
                label: 'Anrufe'),
            NavigationDestination(
                icon: icon(Icons.people_outline, 0, ''),
                selectedIcon: icon(Icons.people_rounded, 0, ''),
                label: 'Freunde'),
            NavigationDestination(
                icon: icon(Icons.person_add_outlined, requests, 'offen'),
                selectedIcon:
                    icon(Icons.person_add_alt_1_rounded, requests, 'offen'),
                label: 'Anfragen'),
          ],
        ),
      ),
    );
  }

  void _typed(String _) {
    setState(() {});
    _searchWait?.cancel();
    _searchWait = Timer(const Duration(milliseconds: 350), _findPeople);
  }

  void _clearSearch() {
    _search.clear();
    FocusScope.of(context).unfocus();
    setState(() => _people = null);
  }

  Future<void> _findPeople() async {
    final q = _search.text.trim();
    final nr = ++_searchNr;
    if (q.length < 2) {
      if (mounted) setState(() => _people = null);
      return;
    }
    if (!mounted) return;
    setState(() => _peopleLoading = true);
    try {
      final r = await _svc.find(q);
      if (!mounted || nr != _searchNr) return;
      setState(() {
        _people = r;
        _peopleLoading = false;
      });
    } on FriendError catch (_) {
      if (mounted && nr == _searchNr) setState(() => _peopleLoading = false);
    }
  }

  /// Chats, friends and requests: the same top, their own list below.
  Widget _own(FreundeTab tab) {
    final lists = _lists;
    final chats = _chats;
    if (lists == null || chats == null) {
      return _error == null
          ? const WBListLoading()
          : FriendsNotice(_error!, action: 'Noch einmal', onTap: _load);
    }
    final searching = _search.text.trim().isNotEmpty;
    final online = [
      for (final f in lists.friends)
        if (f.online) f
    ];
    return RefreshIndicator(
      color: CallInk.gold,
      backgroundColor: CallInk.sheet,
      onRefresh: _load,
      child: ListView(
        primary: false,
        padding: const EdgeInsets.only(bottom: 104),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          FriendsSearchField(
              controller: _search, onChanged: _typed, onClear: _clearSearch),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(_error!,
                  style: const TextStyle(color: CallInk.missed, fontSize: 14)),
            ),
          if (searching)
            ..._results(lists, chats)
          else ...[
            if (tab != FreundeTab.anfragen) ...[
              FavouritesBar(
                favourites: _favs,
                online: {for (final f in online) f.id},
                onCall: (p) =>
                    startCall(context, [p.toMember()], video: false, api: _api),
                onMore: _favouriteMore,
                onAdd: _addFavourite,
              ),
              OnlineRow(people: online, onOpen: _person),
            ],
            if (tab != FreundeTab.anfragen && lists.incoming.isNotEmpty)
              _requestHint(lists.incoming.length),
            ...switch (tab) {
              FreundeTab.chats => _conversations(chats),
              FreundeTab.freunde => _friends(lists),
              _ => _requests(lists),
            },
          ],
        ],
      ),
    );
  }

  Widget _requestHint(int n) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Material(
          color: CallInk.goldSoft,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _go(FreundeTab.anfragen),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(children: [
                const Icon(Icons.person_add_alt_1_rounded, color: CallInk.gold),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                      n == 1
                          ? '1 Person möchte dein Freund sein'
                          : '$n Personen möchten deine Freunde sein',
                      style: const TextStyle(
                          color: CallInk.gold,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                ),
                const Icon(Icons.chevron_right_rounded, color: CallInk.gold),
              ]),
            ),
          ),
        ),
      );

  List<Widget> _results(FriendLists lists, DmOverview chats) {
    final found =
        searchFriends(_search.text, lists.friends, chats.chats, _calls);
    final mine = {
      for (final f in lists.friends) f.id,
      if (lists.me != null) lists.me!,
    };
    final others = [
      for (final p in _people ?? const <FriendPerson>[])
        if (!mine.contains(p.id) && !p.isFriend) p,
    ];
    return [
      if (found.friends.isNotEmpty) ...[
        const FriendsSection('Freunde'),
        for (final p in found.friends) _friendRow(p),
      ],
      if (found.chats.isNotEmpty) ...[
        const FriendsSection('Chats'),
        for (final c in found.chats) _chatRow(c),
      ],
      if (found.calls.isNotEmpty) ...[
        const FriendsSection('Anrufe'),
        for (final e in found.calls) _callRow(e, missedLine: false),
      ],
      const FriendsSection('Weitere Personen'),
      if (_peopleLoading)
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: LinearProgressIndicator(
              color: CallInk.gold, backgroundColor: Colors.transparent),
        )
      else if (_search.text.trim().length < 2)
        const _Quiet('Gib mindestens zwei Buchstaben ein, um alle Mitglieder '
            'zu durchsuchen.')
      else if (others.isEmpty)
        _Quiet(found.isEmpty
            ? 'Niemand mit diesem Namen. Prüfe die Schreibweise oder lass dir '
                'den QR-Code zeigen.'
            : 'Keine weiteren Mitglieder mit diesem Namen.')
      else
        for (final p in others)
          FriendRow(
            avatar: FriendAvatar(name: p.name, url: p.avatar, online: p.online),
            title: p.name,
            line: switch (p.state) {
              'asked' => 'Anfrage läuft',
              'asks' => 'möchte dein Freund sein',
              _ => null,
            },
            onTap: () => _person(p),
            trailing: switch (p.state) {
              'asks' => FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: CallInk.gold,
                      foregroundColor: CallInk.page),
                  onPressed: () async {
                    await _answer(p, true);
                    await _findPeople();
                  },
                  child: const Text('Annehmen')),
              'asked' => const Text('Angefragt',
                  style: TextStyle(color: CallInk.text3, fontSize: 14)),
              _ => FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: CallInk.goldSoft,
                      foregroundColor: CallInk.gold),
                  onPressed: () async {
                    try {
                      await _svc.ask(p.id);
                      if (mounted) {
                        friendToast(context, 'Anfrage an ${p.name} gesendet.');
                      }
                    } on FriendError catch (e) {
                      if (mounted) friendToast(context, e.message);
                    }
                    await _findPeople();
                    await _load();
                  },
                  icon: const Icon(Icons.person_add_rounded, size: 18),
                  label: const Text('Anfrage senden')),
            },
          ),
    ];
  }

  Widget _chatRow(DirectChat c) => FriendRow(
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
        onLongPress:
            c.other == null || c.isGroup ? null : () => _person(c.other!),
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
              UnreadCount(c.unread, muted: c.muted)
            else if (c.muted)
              const Icon(Icons.notifications_off_rounded,
                  size: 16, color: CallInk.text3, semanticLabel: 'stumm')
            else
              const SizedBox(height: 22),
          ],
        ),
      );

  Widget _callRow(CallLogEntry e, {bool missedLine = true}) {
    final o = e.others.first;
    final title =
        e.others.length == 1 ? o.name : e.others.map((x) => x.name).join(', ');
    return FriendRow(
      avatar: FriendAvatar(name: o.name, url: o.avatar, size: 52),
      title: title,
      line: missedLine
          ? '${e.video ? 'Verpasster Videoanruf' : 'Verpasster Anruf'} · '
              '${chatWhen(e.when, _now)}'
          : callLine(e),
      lineColor: e.missed ? CallInk.missed : CallInk.text2,
      onTap: () => _personById(o.id, o.name, o.avatar),
      trailing: e.others.length != 1
          ? null
          : RoundAction(Icons.phone_rounded, '${o.name} zurückrufen', () async {
              await startCall(context, [o], video: e.video, api: _api);
              if (mounted) await _load();
            }, strong: missedLine),
    );
  }

  List<Widget> _conversations(DmOverview o) {
    final rows = chatsWithMissedCalls(o.chats, _calls);
    if (rows.isEmpty) {
      return [
        FriendsNotice(
          'Hier stehen deine Unterhaltungen und verpassten Anrufe. Tippe '
          'unten auf „Freunde“ und schreib jemandem.',
          action: 'Freunde ansehen',
          onTap: () async => _go(FreundeTab.freunde),
        ),
      ];
    }
    return [
      const FriendsSection('Chats'),
      for (final r in rows)
        if (r.chat case final c?) _chatRow(c) else _callRow(r.call!),
    ];
  }

  Widget _friendRow(FriendPerson p) => FriendRow(
        avatar: FriendAvatar(
            name: p.name, url: p.avatar, online: p.online, size: 48),
        title: p.name,
        line: seenText(p, _now),
        lineColor: p.online ? const Color(0xFF7FD69C) : CallInk.text2,
        onTap: () => _person(p),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          RoundAction(
              Icons.chat_bubble_outline_rounded,
              '${p.name} schreiben',
              () => _then(() =>
                  openDirectChat(context, p.id, service: widget.service))),
          const SizedBox(width: 8),
          RoundAction(Icons.phone_rounded, '${p.name} anrufen',
              () => startCall(context, [callMemberOf(p)], video: false)),
        ]),
      );

  List<Widget> _friends(FriendLists l) {
    if (l.friends.isEmpty) {
      return [
        FriendsNotice(
          'Such jemanden über den Namen, zeig deinen QR-Code oder schick '
          'einen Einladungslink. Sobald die Person zusagt, steht sie hier.',
          action: 'Freunde finden',
          onTap: _find,
        ),
      ];
    }
    final sorted = [...l.friends]..sort((a, b) {
        if (a.online != b.online) return a.online ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return [
      FriendsSection('Freunde (${l.friends.length})'),
      GoldLine(
          icon: Icons.person_add_rounded,
          label: 'Freunde finden',
          onTap: _find),
      GoldLine(icon: Icons.groups, label: 'Neue Gruppe anlegen', onTap: _group),
      for (final p in sorted) _friendRow(p),
    ];
  }

  List<Widget> _requests(FriendLists l) => [
        const FriendsSection('Möchten deine Freunde sein'),
        if (l.incoming.isEmpty)
          const _Quiet('Gerade fragt niemand an.')
        else
          for (final p in l.incoming)
            FriendRow(
              avatar: FriendAvatar(
                  name: p.name, url: p.avatar, online: p.online, size: 52),
              title: p.name,
              line: 'Tippen zeigt das Profil',
              onTap: () => _person(p),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton.outlined(
                  tooltip: '${p.name} ablehnen',
                  style: IconButton.styleFrom(
                      foregroundColor: CallInk.text2,
                      side: const BorderSide(color: CallInk.line),
                      minimumSize: const Size(48, 48)),
                  onPressed: () => _answer(p, false),
                  icon: const Icon(Icons.close_rounded, size: 22),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: CallInk.gold,
                      foregroundColor: CallInk.page,
                      minimumSize: const Size(48, 44)),
                  onPressed: () => _answer(p, true),
                  child: Text('Annehmen', semanticsLabel: '${p.name} annehmen'),
                ),
              ]),
            ),
        const FriendsSection('Von dir angefragt'),
        if (l.outgoing.isEmpty)
          const _Quiet('Du wartest gerade auf niemanden.')
        else
          for (final p in l.outgoing)
            FriendRow(
              avatar: FriendAvatar(name: p.name, url: p.avatar, size: 48),
              title: p.name,
              line: 'wartet auf Antwort',
              onTap: () => _person(p),
              trailing: TextButton(
                style: TextButton.styleFrom(foregroundColor: CallInk.gold),
                onPressed: () => _withdraw(p),
                child: Text('Zurücknehmen',
                    semanticsLabel: 'Anfrage an ${p.name} zurücknehmen'),
              ),
            ),
        ValueListenableBuilder<List<AcceptedFriend>>(
          valueListenable: FriendAcceptLog.instance.list,
          builder: (_, log, __) => log.isEmpty
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const FriendsSection('Zuletzt dazugekommen'),
                    for (final a in log.take(8))
                      FriendRow(
                        avatar:
                            FriendAvatar(name: a.name, url: a.avatar, size: 44),
                        title: a.name,
                        line:
                            '${a.byMe ? 'Du hast angenommen' : 'Hat deine Anfrage angenommen'}'
                            ' · ${callWhen(a.at, _now)}',
                        onTap: () => _personById(a.id, a.name, a.avatar),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                foregroundColor: CallInk.gold,
                side: const BorderSide(color: Color(0x66E8C98A)),
                minimumSize: const Size.fromHeight(48)),
            onPressed: _find,
            icon: const Icon(Icons.person_add_rounded),
            label: const Text('Freunde finden'),
          ),
        ),
      ];
}

class _Quiet extends StatelessWidget {
  const _Quiet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
        child: Text(text,
            style: const TextStyle(
                color: CallInk.text3, fontSize: 14.5, height: 1.45)),
      );
}

/// Muted chats with a switch back to sound.
class _MutedChatsSheet extends StatefulWidget {
  const _MutedChatsSheet({required this.chats, required this.service});
  final List<DirectChat> chats;
  final FriendService service;

  @override
  State<_MutedChatsSheet> createState() => _MutedChatsSheetState();
}

class _MutedChatsSheetState extends State<_MutedChatsSheet> {
  late final List<DirectChat> _chats = [...widget.chats];

  Future<void> _unmute(DirectChat c) async {
    try {
      await widget.service.set(c.id, muted: false);
      if (mounted) setState(() => _chats.removeWhere((x) => x.id == c.id));
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Text('Stummgeschaltete Chats',
                  style: TextStyle(
                      color: CallInk.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
            ),
            if (_chats.isEmpty)
              const _Quiet('Kein Chat ist stumm geschaltet.')
            else
              Flexible(
                child: ListView(shrinkWrap: true, children: [
                  for (final c in _chats)
                    FriendRow(
                      avatar: FriendAvatar(
                          name: c.title,
                          url: c.other?.avatar,
                          group: c.isGroup,
                          size: 44),
                      title: c.title,
                      trailing: TextButton(
                        style:
                            TextButton.styleFrom(foregroundColor: CallInk.gold),
                        onPressed: () => _unmute(c),
                        child: const Text('Ton an'),
                      ),
                    ),
                ]),
              ),
            const SizedBox(height: 16),
          ],
        ),
      );
}

class UnreadCount extends StatelessWidget {
  const UnreadCount(this.count, {super.key, required this.muted});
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
class GoldLine extends StatelessWidget {
  const GoldLine(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap});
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

class FriendsNotice extends StatelessWidget {
  const FriendsNotice(this.text,
      {super.key, required this.action, required this.onTap});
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

/// Finding friends: by name, by QR code, by an invitation link, and
/// people I already wrote or talked with.
class FreundeSuchenScreen extends StatefulWidget {
  const FreundeSuchenScreen({
    super.key,
    this.service,
    this.query,
    this.suggestions = const [],
    this.me,
  });
  final FriendService? service;

  /// For previews.
  final String? query;

  /// People from my chats, groups and calls who are no friends yet.
  final List<FriendPerson> suggestions;

  /// My id, for the QR code and the link.
  final String? me;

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
  late final Map<String, String> _suggested = {
    for (final p in widget.suggestions) p.id: p.state,
  };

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
      if (now.isFriend) unawaited(FriendAcceptLog.instance.accepted(now));
      setState(() {
        _found = [
          for (final x in _found ?? const <FriendPerson>[])
            x.id == now.id ? now : x,
        ];
        if (_suggested.containsKey(now.id)) _suggested[now.id] = now.state;
      });
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  Widget _action(FriendPerson p, [String? state]) => switch (state ?? p.state) {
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

  void _qr() {
    final me = widget.me;
    if (me == null) return;
    friendSheet<void>(
        context, FriendQrSheet(me: me, name: UserService.getCurrentUsername()));
  }

  void _scanHelp() => friendSheet<void>(
        context,
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.photo_camera, color: CallInk.gold, size: 44),
            SizedBox(height: 14),
            Text('Code einer anderen Person scannen',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: CallInk.text,
                    fontSize: 19,
                    fontWeight: FontWeight.w600)),
            SizedBox(height: 10),
            Text(
                '1. Die andere Person öffnet „Freunde“ und tippt oben auf das '
                'QR-Zeichen.\n'
                '2. Du öffnest die Kamera deines Handys und hältst sie auf den '
                'Code.\n'
                '3. Tippe auf den Link, der erscheint: Die Weltenbibliothek '
                'öffnet sich bei dieser Person, und du kannst sie anfragen.',
                style: TextStyle(
                    color: CallInk.text2, fontSize: 15, height: 1.55)),
          ]),
        ),
      );

  void _share() {
    final me = widget.me;
    if (me == null) return;
    Share.share('Werde mein Freund in der Weltenbibliothek:\n'
        '${FriendService.linkOf(me)}');
  }

  Widget _way(IconData icon, String title, String text, VoidCallback? onTap) =>
      Expanded(
        child: Material(
          color: CallInk.raised,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
              child: Column(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                      color: CallInk.goldSoft, shape: BoxShape.circle),
                  child: Icon(icon, color: CallInk.gold, size: 22),
                ),
                const SizedBox(height: 8),
                Text(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: CallInk.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: CallInk.text3, fontSize: 12, height: 1.3)),
              ]),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final found = _found;
    final typing = _text.text.trim().length >= 2;
    final String? hint = _error ??
        (found != null && found.isEmpty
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
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _text,
              autofocus: false,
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
          if (typing) ...[
            if (hint != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
                child: Text(hint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: CallInk.text2, fontSize: 15, height: 1.5)),
              )
            else
              for (final p in found ?? const <FriendPerson>[])
                FriendRow(
                  avatar: FriendAvatar(
                      name: p.name, url: p.avatar, online: p.online),
                  title: p.name,
                  trailing: _action(p),
                  onTap: () async {
                    await friendSheet<void>(
                        context, FriendPersonSheet(person: p, service: _svc));
                    await _search();
                  },
                ),
          ] else ...[
            const FriendsSection('Andere Wege'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _way(Icons.photo_camera, 'Code scannen', 'mit der Handykamera',
                    _scanHelp),
                const SizedBox(width: 10),
                _way(Icons.qr_code, 'Meinen Code zeigen', 'zum Scannen',
                    widget.me == null ? null : _qr),
                const SizedBox(width: 10),
                _way(Icons.share_rounded, 'Link schicken',
                    'per WhatsApp, Mail …', widget.me == null ? null : _share),
              ]),
            ),
            if (widget.suggestions.isNotEmpty) ...[
              const FriendsSection('Vorschläge'),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(
                    'Mit ihnen hast du schon geschrieben, in einer Gruppe '
                    'gesprochen oder telefoniert.',
                    style: TextStyle(
                        color: CallInk.text3, fontSize: 13, height: 1.4)),
              ),
              for (final p in widget.suggestions)
                FriendRow(
                  avatar: FriendAvatar(
                      name: p.name, url: p.avatar, online: p.online),
                  title: p.name,
                  trailing: _action(p, _suggested[p.id]),
                  onTap: () => friendSheet<void>(
                      context, FriendPersonSheet(person: p, service: _svc)),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
