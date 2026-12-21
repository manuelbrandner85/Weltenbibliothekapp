import 'dart:async';

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

import '../../services/calls/call_api.dart';
import '../../services/calls/call_controller.dart';
import '../../services/calls/call_favourites.dart';
import '../../services/calls/call_log_groups.dart';
import '../../services/calls/call_quiet.dart';
import '../../services/calls/call_reminders.dart';
import '../../services/chat/private_room_service.dart';
import '../shared/private_rooms_screen.dart';
import 'call_detail_screen.dart';
import 'call_list_parts.dart';
import 'call_people_sheet.dart';
import 'call_screen.dart';
import 'call_sheets.dart';
import '../../widgets/restriction_gate.dart';

/// "Heute, 14:05" / "Gestern, 09:12" / "12.12., 18:40".
String callWhen(DateTime t, DateTime now) {
  final hm = _hm(t);
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Heute, $hm';
  if (diff == 1) return 'Gestern, $hm';
  return '${t.day}.${t.month}.${t.year == now.year ? '' : t.year}, $hm';
}

String _hm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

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

/// The call log: a look at the week, favourites, planned callbacks, then
/// the calls by day with filters and search. A tap opens everything about
/// a person, the gold button calls back.
class AnrufeScreen extends StatefulWidget {
  const AnrufeScreen({
    super.key,
    this.api,
    this.initial,
    this.favourites,
    this.reminders,
    this.quiet,
    this.now,
  });

  final CallApi? api;

  /// For previews: a fixed list instead of asking the server.
  final List<CallLogEntry>? initial;
  final CallFavourites? favourites;
  final CallReminders? reminders;
  final CallQuiet? quiet;

  /// For previews: a fixed "now".
  final DateTime? now;

  @override
  State<AnrufeScreen> createState() => _AnrufeScreenState();
}

class _AnrufeScreenState extends State<AnrufeScreen> {
  late final CallApi _api = widget.api ?? CallController.instance.api;
  late final CallFavourites _favs =
      widget.favourites ?? CallFavourites.instance;
  late final CallReminders _reminders =
      widget.reminders ?? CallReminders.instance;
  late final CallQuiet _quiet = widget.quiet ?? CallQuiet.instance;
  List<CallLogEntry>? _list;
  String? _error;
  CallLogFilter _filter = CallLogFilter.all;
  final TextEditingController _search = TextEditingController();
  bool _searching = false;

  /// Ids being chosen; null while nothing is being chosen.
  Set<String>? _chosen;

  /// Removed on screen, still to be removed on the server: there is a
  /// moment to undo it.
  final Set<String> _hidden = {};
  bool _canRingFull = true;

  /// Text of the reminder link on an open missed call.
  String _remindLabel(String personId) {
    final r = _reminders.of(personId);
    if (r == null) return 'Später erinnern';
    return r.dueAt(_now)
        ? 'Erinnerung fällig'
        : 'Erinnerung um ${reminderTime(r.at, _now)} Uhr';
  }

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _list = widget.initial;
    } else {
      _load();
      _checkRinging();
      _favs.refresh();
      _reminders.load();
      _quiet.load();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// My calls without the ones just removed.
  List<CallLogEntry> get _mine =>
      [...?_list].where((e) => !_hidden.contains(e.id)).toList();

  List<CallLogEntry> get _shown =>
      filterCallLog(_mine, _filter, _searching ? _search.text : '');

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

  Future<void> _call(List<CallMember> people, {required bool video}) async {
    await startCall(context, people, video: video, api: _api);
    if (mounted && widget.initial == null) _load();
  }

  Future<void> _newCall({required bool video}) async {
    final me = CallController.instance.me;
    final people = await showCallPeopleSheet(context,
        title: video ? 'Videoanruf' : 'Anrufen', exclude: {if (me != null) me});
    if (people == null || people.isEmpty || !mounted) return;
    await _call(people, video: video);
  }

  Future<bool> _ask(String title, String text, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: CallInk.sheet,
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
          ],
        ),
      ) ==
      true;

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Takes calls off the list at once; the server follows when nobody
  /// pressed "Rückgängig".
  void _remove(List<String> ids) {
    if (ids.isEmpty) return;
    setState(() {
      _hidden.addAll(ids);
      _chosen = null;
    });
    final timer = Timer(const Duration(seconds: 5), () => _forget(ids));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 4),
        persist: false,
        content: Text(ids.length == 1
            ? 'Anruf entfernt.'
            : '${ids.length} Anrufe entfernt.'),
        action: SnackBarAction(
          label: 'Rückgängig',
          onPressed: () {
            if (!timer.isActive) return;
            timer.cancel();
            if (mounted) setState(() => _hidden.removeAll(ids));
          },
        ),
      ));
  }

  /// Runs on even when the page was left meanwhile.
  Future<void> _forget(List<String> ids) async {
    final kept = <String>[];
    String? problem;
    for (final id in ids) {
      try {
        if (!await _api.forget(id)) {
          kept.add(id);
          problem ??= 'Dieser Anruf läuft gerade noch. Du kannst ihn danach '
              'entfernen.';
        }
      } on CallError catch (e) {
        kept.add(id);
        problem = e.message;
      }
    }
    if (!mounted) return;
    final gone = ids.where((id) => !kept.contains(id)).toSet();
    setState(() {
      _list = _list?.where((e) => !gone.contains(e.id)).toList();
      _hidden.removeAll(ids);
    });
    if (problem != null) _say(problem);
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

  Future<void> _toggleFavourite(CallMember m) async {
    try {
      final now = await _favs
          .toggle(FavouritePerson(id: m.id, name: m.name, avatar: m.avatar));
      _say(now
          ? '${m.name} ist jetzt ein Favorit.'
          : '${m.name} ist kein Favorit mehr.');
    } on CallError catch (e) {
      _say(e.message);
    }
  }

  Future<void> _remind(CallMember m, {bool video = false}) =>
      showReminderSheet(context, m, video: video, reminders: _reminders);

  Future<void> _write(CallMember m) => openPrivateRooms(context,
      world: 'materie',
      startWith: PrivateRoomMember(id: m.id, name: m.name, avatar: m.avatar));

  /// Everything about the people of one call.
  Future<void> _openDetails(CallLogEntry e) async {
    final calls = callsWithSame(_mine, e);
    if (calls.isEmpty) return;
    final people = e.others.where((m) => m.id.isNotEmpty).toList();
    final pick = await Navigator.of(context).push(
      MaterialPageRoute<CallDetailAction>(
        builder: (_) => CallDetailScreen(
          calls: calls,
          now: _now,
          favourites: _favs,
          onFavourite: _toggleFavourite,
        ),
      ),
    );
    if (!mounted) return;
    switch (pick) {
      case CallDetailAction.call:
        await _call(people, video: false);
      case CallDetailAction.video:
        await _call(people, video: true);
      case CallDetailAction.message:
        await _write(people.first);
      case CallDetailAction.remind:
        await _remind(people.first);
      case CallDetailAction.removeAll:
        _remove([for (final c in calls) c.id]);
      case null:
        break;
    }
  }

  Future<void> _chooseQuiet() async {
    final until = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: CallInk.sheet,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(top: false, child: QuietChoiceSheet(now: _now)),
    );
    if (until != null) await _setQuiet(until);
  }

  Future<void> _setQuiet(DateTime? until) async {
    try {
      await _quiet.set(until);
      _say(until == null
          ? 'Du bist wieder erreichbar.'
          : 'Nicht stören bis ${quietUntil(until, _now)}.');
    } on CallError catch (e) {
      _say(e.message);
    }
  }

  void _choose(CallLogRow row) {
    final chosen = _chosen;
    if (chosen == null) return;
    setState(() => chosen.containsAll(row.ids)
        ? chosen.removeAll(row.ids)
        : chosen.addAll(row.ids));
  }

  void _toggleSearch() => setState(() {
        _searching = !_searching;
        _search.clear();
      });

  /// Long press on a line: everything that can be done with it.
  Future<void> _options(CallLogRow row) async {
    final e = row.first;
    final people = e.others.where((m) => m.id.isNotEmpty).toList();
    final one = people.length == 1 ? people.first : null;
    final fav = one != null && _favs.isFavourite(one.id);
    final pick = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: CallInk.sheet,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(callTitle(e),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: CallInk.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
            ),
            if (people.isNotEmpty) ...[
              SheetChoice(
                icon: Icons.phone_in_talk_rounded,
                label: 'Anrufen',
                strong: true,
                onTap: () => Navigator.pop(ctx, 'call'),
              ),
              SheetChoice(
                icon: Icons.videocam_rounded,
                label: 'Videoanruf',
                onTap: () => Navigator.pop(ctx, 'video'),
              ),
            ],
            if (one != null) ...[
              SheetChoice(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Nachricht schreiben',
                detail: 'In einem privaten Raum, nur ihr beide',
                onTap: () => Navigator.pop(ctx, 'write'),
              ),
              SheetChoice(
                icon: fav ? Icons.star_rounded : Icons.star_border_rounded,
                label: fav ? 'Aus den Favoriten nehmen' : 'Zu den Favoriten',
                onTap: () => Navigator.pop(ctx, 'fav'),
              ),
              SheetChoice(
                icon: Icons.notifications_active_rounded,
                label: 'Später erinnern',
                detail: 'In 10 Minuten oder in einer Stunde',
                onTap: () => Navigator.pop(ctx, 'remind'),
              ),
            ],
            SheetChoice(
              icon: Icons.checklist,
              label: 'Mehrere auswählen',
              onTap: () => Navigator.pop(ctx, 'choose'),
            ),
            SheetChoice(
              icon: Icons.delete_outline_rounded,
              label: row.count == 1
                  ? 'Aus der Liste entfernen'
                  : '${row.count} Anrufe entfernen',
              onTap: () => Navigator.pop(ctx, 'forget'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (pick) {
      case 'call':
        await _call(people, video: false);
      case 'video':
        await _call(people, video: true);
      case 'fav':
        if (one != null) await _toggleFavourite(one);
      case 'remind':
        if (one != null) await _remind(one, video: e.video);
      case 'write':
        if (one != null) await _write(one);
      case 'choose':
        setState(() => _chosen = {...row.ids});
      case 'forget':
        _remove(row.ids);
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'direct_messages',
        page: true,
        child: PopScope(
          // Back first ends choosing or searching.
          canPop: _chosen == null && !_searching,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (_chosen != null) {
              setState(() => _chosen = null);
            } else {
              _toggleSearch();
            }
          },
          child: _openPage(context),
        ),
      );

  List<Widget> _barActions(List<CallLogEntry> list) {
    if (_chosen != null) {
      return [
        IconButton(
          tooltip: 'Auswahl beenden',
          onPressed: () => setState(() => _chosen = null),
          icon: const Icon(Icons.close_rounded, color: CallInk.text2),
        ),
      ];
    }
    return [
      if (list.isNotEmpty)
        IconButton(
          tooltip: 'Name suchen',
          onPressed: _toggleSearch,
          icon: const Icon(Icons.search_rounded, color: CallInk.text2),
        ),
      IconButton(
        tooltip: 'Nicht stören',
        onPressed: _chooseQuiet,
        icon: const Icon(Icons.bedtime_rounded, color: CallInk.text2),
      ),
      if (list.isNotEmpty)
        PopupMenuButton<String>(
          tooltip: 'Mehr',
          color: CallInk.sheet,
          icon: const Icon(Icons.more_vert_rounded, color: CallInk.text2),
          onSelected: (v) {
            if (v == 'choose') setState(() => _chosen = {});
            if (v == 'all') _forgetAll();
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'choose', child: Text('Mehrere auswählen')),
            PopupMenuItem(value: 'all', child: Text('Anrufliste löschen')),
          ],
        ),
    ];
  }

  Widget _openPage(BuildContext context) {
    final list = _mine;
    final shown = _shown;
    final open = openMissedCount(list);
    final chosen = _chosen;
    final plain = chosen == null && !_searching;
    final week = CallSums(lastWeek(list, _now));
    return Scaffold(
      backgroundColor: CallInk.page,
      bottomNavigationBar: chosen == null
          ? null
          : CallSelectionBar(
              count: chosen.length,
              all: shown.isNotEmpty &&
                  chosen.containsAll(shown.map((e) => e.id)),
              onAll: () => setState(() => _chosen =
                  chosen.containsAll(shown.map((e) => e.id))
                      ? {}
                      : {for (final e in shown) e.id}),
              onDelete: () => _remove(chosen.toList()),
            ),
      body: RefreshIndicator(
        color: CallInk.gold,
        onRefresh: () async {
          await Future.wait([_load(), _favs.refresh()]);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 188,
              backgroundColor: CallInk.page,
              surfaceTintColor: Colors.transparent,
              foregroundColor: CallInk.text,
              actions: _barActions(list),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsetsDirectional.only(start: 20, bottom: 14),
                expandedTitleScale: 1.6,
                title: Text(chosen == null ? 'Anrufe' : 'Auswählen',
                    style: const TextStyle(
                        color: CallInk.text,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2)),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(callBackdrop,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.2),
                        errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, 0.55, 1],
                          colors: [
                            Color(0x660E0B16),
                            Color(0xB30E0B16),
                            CallInk.page,
                          ],
                        ),
                      ),
                    ),
                    if (open > 0)
                      Positioned(
                        left: 20,
                        bottom: 58,
                        child: Text(
                          open == 1
                              ? '1 verpasster Anruf'
                              : '$open verpasste Anrufe',
                          style: const TextStyle(
                              color: CallInk.missed,
                              fontSize: 14,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (plain)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
            if (plain) ...[
              SliverToBoxAdapter(child: _quietSection()),
              if (week.count > 0)
                SliverToBoxAdapter(
                  child: CallSumsCard(title: 'Letzte sieben Tage', sums: week),
                ),
              SliverToBoxAdapter(child: _remindersSection()),
              SliverToBoxAdapter(child: _favouritesSection()),
              SliverToBoxAdapter(child: _frequentSection(list)),
            ],
            if (_searching)
              SliverToBoxAdapter(
                child: CallSearchField(
                  controller: _search,
                  onChange: (_) => setState(() {}),
                  onClose: _toggleSearch,
                ),
              ),
            if (list.isNotEmpty)
              SliverToBoxAdapter(
                child: CallFilterBar(
                  value: _filter,
                  onChange: (f) => setState(() => _filter = f),
                ),
              ),
            ..._content(list, shown),
          ],
        ),
      ),
    );
  }

  Widget _quietSection() => ValueListenableBuilder<DateTime?>(
        valueListenable: _quiet.until,
        builder: (_, until, __) => until == null || !until.isAfter(_now)
            ? const SizedBox.shrink()
            : CallQuietBanner(
                until: until, now: _now, onEnd: () => _setQuiet(null)),
      );

  /// People I call often who are no favourites yet.
  Widget _frequentSection(List<CallLogEntry> list) =>
      ValueListenableBuilder<List<FavouritePerson>>(
        valueListenable: _favs.people,
        builder: (_, favs, __) {
          final people =
              frequentPeople(list, without: {for (final f in favs) f.id});
          if (people.length < 2) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionLabel('Häufig'),
              FrequentPeople(
                people: people,
                onOpen: (p) => _openDetails(list.firstWhere(
                    (e) => e.others.length == 1 && e.others.first.id == p.id)),
              ),
            ],
          );
        },
      );

  Widget _remindersSection() => ValueListenableBuilder<List<CallReminder>>(
        valueListenable: _reminders.list,
        builder: (_, list, __) {
          if (list.isEmpty) return const SizedBox.shrink();
          final now = _now;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionLabel('Zurückrufen'),
              for (final r in list)
                _ReminderRow(
                  reminder: r,
                  now: now,
                  onCall: () => _call([r.toMember()], video: r.video),
                  onCancel: () => _reminders.cancel(r),
                ),
            ],
          );
        },
      );

  Widget _favouritesSection() => ValueListenableBuilder<List<FavouritePerson>>(
        valueListenable: _favs.people,
        builder: (_, favs, __) {
          if (favs.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionLabel('Favoriten'),
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: favs.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final f = favs[i];
                    return _SpeedDial(
                      person: f,
                      onCall: () => _call([f.toMember()], video: false),
                      onMore: () => _favouriteOptions(f),
                    );
                  },
                ),
              ),
            ],
          );
        },
      );

  Future<void> _favouriteOptions(FavouritePerson f) async {
    final pick = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: CallInk.sheet,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(f.name,
                  style: const TextStyle(
                      color: CallInk.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
            ),
            SheetChoice(
              icon: Icons.phone_in_talk_rounded,
              label: 'Anrufen',
              strong: true,
              onTap: () => Navigator.pop(ctx, 'call'),
            ),
            SheetChoice(
              icon: Icons.videocam_rounded,
              label: 'Videoanruf',
              onTap: () => Navigator.pop(ctx, 'video'),
            ),
            SheetChoice(
              icon: Icons.star_border_rounded,
              label: 'Aus den Favoriten nehmen',
              onTap: () => Navigator.pop(ctx, 'fav'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (pick) {
      case 'call':
        await _call([f.toMember()], video: false);
      case 'video':
        await _call([f.toMember()], video: true);
      case 'fav':
        await _toggleFavourite(f.toMember());
    }
  }

  List<Widget> _content(List<CallLogEntry> list, List<CallLogEntry> shown) {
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
    if (_list == null) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: WBListLoading(),
        ),
      ];
    }
    if (list.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Message(
            text: 'Noch keine Anrufe\n\nRufe jemanden aus der Weltenbibliothek '
                'an. Das Handy klingelt auch, wenn die App geschlossen ist. '
                'Während des Gesprächs kannst du weitere Personen dazuholen.',
          ),
        ),
      ];
    }
    if (shown.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: _Message(
            text: _searching && _search.text.trim().isNotEmpty
                ? 'Kein Anruf mit „${_search.text.trim()}“ gefunden.'
                : 'Hier ist nichts. Unter „Alle“ findest du die anderen Anrufe.',
          ),
        ),
      ];
    }
    final now = _now;
    final days = groupCallLog(shown, now);
    return [
      for (final day in days) ...[
        SliverToBoxAdapter(child: _SectionLabel(day.label)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: DecoratedSliver(
            decoration: callCard(),
            sliver: SliverList.separated(
              itemCount: day.rows.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 72, color: CallInk.line),
              itemBuilder: (_, i) => _row(day.rows[i], list),
            ),
          ),
        ),
      ],
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 40),
          child: Text(
            'Antippen zeigt alles zu einer Person. Zum Entfernen zur Seite '
            'wischen, lange drücken zeigt alle Möglichkeiten.',
            style: TextStyle(color: CallInk.text3, fontSize: 12, height: 1.4),
          ),
        ),
      ),
    ];
  }

  Widget _row(CallLogRow row, List<CallLogEntry> all) {
    final e = row.first;
    final people = e.others.where((m) => m.id.isNotEmpty).toList();
    final one = people.length == 1 ? people.first : null;
    final open = missedIsOpen(e, all);
    final chosen = _chosen;
    return Dismissible(
      direction:
          chosen == null ? DismissDirection.horizontal : DismissDirection.none,
      key: ValueKey('call-${row.ids.join('-')}'),
      background: const _SwipeDelete(alignment: Alignment.centerLeft),
      secondaryBackground: const _SwipeDelete(alignment: Alignment.centerRight),
      onDismissed: (_) => _remove(row.ids),
      child: AnimatedBuilder(
        animation: Listenable.merge([_favs.people, _reminders.list]),
        builder: (_, __) => _CallRow(
          row: row,
          open: open,
          remindLabel: one == null ? null : _remindLabel(one.id),
          favourite: one != null && _favs.isFavourite(one.id),
          canStar: one != null,
          chosen: chosen?.containsAll(row.ids),
          onTap: () => chosen == null ? _openDetails(e) : _choose(row),
          onCall: () => _call(people, video: e.video),
          onLongPress: () => chosen == null ? _options(row) : _choose(row),
          onStar: one == null ? null : () => _toggleFavourite(one),
          onRemind:
              open && one != null ? () => _remind(one, video: e.video) : null,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
        child: Text(text,
            style: const TextStyle(
                color: CallInk.text3,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.2)),
      );
}

/// One line of the log.
class _CallRow extends StatelessWidget {
  const _CallRow({
    required this.row,
    required this.open,
    required this.favourite,
    required this.canStar,
    required this.onTap,
    required this.onCall,
    required this.onLongPress,
    this.onStar,
    this.onRemind,
    this.remindLabel,
    this.chosen,
  });
  final CallLogRow row;

  /// Null = nothing is being chosen right now.
  final bool? chosen;
  final bool open;
  final String? remindLabel;
  final bool favourite;
  final bool canStar;
  final VoidCallback onTap;
  final VoidCallback onCall;
  final VoidCallback onLongPress;
  final VoidCallback? onStar;
  final VoidCallback? onRemind;

  @override
  Widget build(BuildContext context) {
    final e = row.first;
    final title = callTitle(e);
    final missed = e.missed;
    final dirColor = missed ? CallInk.missed : CallInk.text3;
    final times = switch (row.count) {
      1 => _hm(e.when),
      2 => '${_hm(e.when)}, ${_hm(row.entries[1].when)}',
      _ => 'zuletzt ${_hm(e.when)}',
    };
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              if (chosen != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Icon(
                      chosen!
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      semanticLabel:
                          chosen! ? 'Ausgewählt' : 'Nicht ausgewählt',
                      color: chosen! ? CallInk.gold : CallInk.text3),
                ),
              CallAvatar(
                  name: title,
                  url: e.others.length == 1 ? e.others.first.avatar : null,
                  size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: open ? CallInk.missed : CallInk.text,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500)),
                        ),
                        if (row.count > 1)
                          Text(' (${row.count})',
                              style: TextStyle(
                                  color: open ? CallInk.missed : CallInk.text2,
                                  fontSize: 16,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ])),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                            e.outgoing
                                ? Icons.north_east_rounded
                                : Icons.south_west_rounded,
                            size: 14,
                            color: dirColor),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text('${callLine(e)} · $times Uhr',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: CallInk.text3,
                                  fontSize: 13,
                                  fontFeatures: [
                                    FontFeature.tabularFigures()
                                  ])),
                        ),
                      ],
                    ),
                    if (onRemind != null && chosen == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onRemind,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(remindLabel ?? 'Später erinnern',
                                style: const TextStyle(
                                    color: CallInk.gold,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (canStar && chosen == null)
                IconButton(
                  tooltip: favourite
                      ? 'Aus den Favoriten nehmen'
                      : 'Zu den Favoriten',
                  onPressed: onStar,
                  icon: Icon(
                      favourite
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 22,
                      color: favourite ? CallInk.gold : CallInk.text3),
                ),
              if (chosen == null) _CallButton(video: e.video, onTap: onCall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round gold call button.
class _CallButton extends StatelessWidget {
  const _CallButton({required this.video, required this.onTap});
  final bool video;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tooltip(
        message: video ? 'Videoanruf' : 'Anrufen',
        child: Material(
          color: CallInk.goldSoft,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(video ? Icons.videocam_rounded : Icons.phone_rounded,
                  size: 20, color: CallInk.gold),
            ),
          ),
        ),
      );
}

/// A person on the speed dial: tap calls, long press shows more.
class _SpeedDial extends StatelessWidget {
  const _SpeedDial(
      {required this.person, required this.onCall, required this.onMore});
  final FavouritePerson person;
  final VoidCallback onCall;
  final VoidCallback onMore;
  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onCall,
          onLongPress: onMore,
          child: SizedBox(
            width: 76,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  CallAvatar(name: person.name, url: person.avatar, size: 56),
                  const SizedBox(height: 8),
                  Text(person.name.split(' ').first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: CallInk.text2, fontSize: 13)),
                ],
              ),
            ),
          ),
        ),
      );
}

/// A planned callback: who, when, call now or drop it.
class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.reminder,
    required this.now,
    required this.onCall,
    required this.onCancel,
  });
  final CallReminder reminder;
  final DateTime now;
  final VoidCallback onCall;
  final VoidCallback onCancel;
  @override
  Widget build(BuildContext context) {
    final due = reminder.dueAt(now);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Material(
        color: CallInk.raised,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onCall,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                CallAvatar(name: reminder.name, url: reminder.avatar, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(reminder.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: CallInk.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(
                          due
                              ? 'Jetzt zurückrufen'
                              : 'Erinnerung um ${reminderTime(reminder.at, now)} Uhr',
                          style: TextStyle(
                              color: due ? CallInk.gold : CallInk.text3,
                              fontSize: 13,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ])),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Erinnerung löschen',
                  onPressed: onCancel,
                  icon: const Icon(Icons.close_rounded,
                      size: 20, color: CallInk.text3),
                ),
                _CallButton(video: reminder.video, onTap: onCall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Red strip with a bin that shows while a call is swiped away.
class _SwipeDelete extends StatelessWidget {
  const _SwipeDelete({required this.alignment});
  final Alignment alignment;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF5E2424),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded, color: CallInk.text, size: 20),
            SizedBox(width: 8),
            Text('Entfernen',
                style: TextStyle(
                    color: CallInk.text, fontWeight: FontWeight.w500)),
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
        color: CallInk.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: CallInk.line),
        ),
        child: InkWell(
          customBorder:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: CallInk.gold, size: 20),
                const SizedBox(width: 10),
                Text(label,
                    style: const TextStyle(
                        color: CallInk.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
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
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          decoration: BoxDecoration(
            color: CallInk.raised,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x40E8C98A)),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Damit Anrufe auch bei gesperrtem Handy groß erscheinen, braucht die App eine Erlaubnis.',
                  style: TextStyle(
                      color: CallInk.text2, fontSize: 14, height: 1.4),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: CallInk.gold,
                    foregroundColor: CallInk.page),
                onPressed: onAllow,
                child: const Text('Erlauben'),
              ),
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
                  style: const TextStyle(color: CallInk.text2, height: 1.45)),
              if (action != null) ...[
                const SizedBox(height: 16),
                OutlinedButton(onPressed: onAction, child: Text(action!)),
              ],
            ],
          ),
        ),
      );
}
