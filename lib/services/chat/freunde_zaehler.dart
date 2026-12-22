// Numbers and small records of the friends area: missed calls not seen yet,
// one number for the start page, the last accepted friendships and the
// merged list of chats and missed calls.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../calls/call_api.dart';
import '../calls/call_log_groups.dart';
import 'friend_service.dart';

/// The signed-in account: what this file keeps on the phone belongs to it,
/// so a second account on the same phone never sees it.
String currentAccount() {
  try {
    return Supabase.instance.client.auth.currentUser?.id ?? 'gast';
  } catch (_) {
    return 'gast';
  }
}

/// Missed calls since the call list was last looked at.
class CallMissedBadge {
  CallMissedBadge({this.account = currentAccount});
  static final CallMissedBadge instance = CallMissedBadge();

  static const _kSeen = 'calls_missed_seen_v1';
  final String Function() account;

  final ValueNotifier<int> count = ValueNotifier(0);
  DateTime? _seen;
  String? _loadedFor;

  String get _key => '${_kSeen}_${account()}';

  Future<DateTime> _seenAt() async {
    final who = account();
    if (_loadedFor != who) {
      _loadedFor = who;
      _seen = null;
      try {
        final prefs = await SharedPreferences.getInstance();
        final ms = prefs.getInt(_key);
        if (ms != null) _seen = DateTime.fromMillisecondsSinceEpoch(ms);
      } catch (_) {/* no storage: everything counts as new */}
    }
    return _seen ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  /// Counts from a list that was loaded anyway.
  Future<void> update(List<CallLogEntry> calls) async {
    count.value = missedSince(calls, await _seenAt());
  }

  /// Asks the server; a failure keeps the last number.
  Future<void> refresh(CallApi api) async {
    try {
      await update(await api.history());
    } catch (_) {/* the number is a hint only */}
  }

  /// The call list is on screen now.
  Future<void> markSeen([DateTime? now]) async {
    await _seenAt();
    _seen = now ?? DateTime.now();
    count.value = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, _seen!.millisecondsSinceEpoch);
    } catch (_) {/* counted again next time, nothing lost */}
  }

  /// After signing out: forget the account [who].
  Future<void> clear(String? who) async {
    count.value = 0;
    _seen = null;
    _loadedFor = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('${_kSeen}_${who ?? 'gast'}');
    } catch (_) {/* nothing stored */}
  }
}

/// Missed calls that came in after [seen].
int missedSince(List<CallLogEntry> calls, DateTime seen) =>
    calls
        .where((e) =>
            e.missed && e.when.isAfter(seen) && missedIsOpen(e, calls))
        .length;

/// One number for the "Freunde" tile: unread messages, open requests and
/// missed calls together.
class FreundeBadge {
  FreundeBadge._();
  static final ValueNotifier<int> total = _total();

  static ValueNotifier<int> _total() {
    final n = ValueNotifier<int>(0);
    void sum() => n.value =
        FriendService.badge.value + CallMissedBadge.instance.count.value;
    FriendService.badge.addListener(sum);
    CallMissedBadge.instance.count.addListener(sum);
    sum();
    return n;
  }
}

/// Somebody who became a friend, and when.
class AcceptedFriend {
  const AcceptedFriend(
      {required this.id,
      required this.name,
      this.avatar,
      required this.at,
      required this.byMe});
  final String id;
  final String name;
  final String? avatar;
  final DateTime at;

  /// True: I accepted. False: the other person accepted my request.
  final bool byMe;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (avatar != null) 'avatar': avatar,
        'at': at.millisecondsSinceEpoch,
        'me': byMe,
      };

  static AcceptedFriend? fromJson(Object? v) {
    if (v is! Map) return null;
    final id = '${v['id'] ?? ''}';
    final at = v['at'];
    if (id.isEmpty || at is! int) return null;
    return AcceptedFriend(
      id: id,
      name: '${v['name'] ?? 'Mitglied'}',
      avatar: v['avatar']?.toString(),
      at: DateTime.fromMillisecondsSinceEpoch(at),
      byMe: v['me'] == true,
    );
  }
}

/// The last friendships on this phone: what I accepted and which of my
/// requests were accepted. The server keeps no such history, so the phone
/// notices it by comparing the lists of two visits.
class FriendAcceptLog {
  FriendAcceptLog({this.keep = 20, this.account = currentAccount});
  static final FriendAcceptLog instance = FriendAcceptLog();

  static const _kLog = 'friend_accept_log_v1';
  static const _kAsked = 'friend_asked_ids_v1';
  final int keep;
  final String Function() account;

  final ValueNotifier<List<AcceptedFriend>> list =
      ValueNotifier(const <AcceptedFriend>[]);
  Set<String>? _asked;
  String? _loadedFor;

  String _logKey(String who) => '${_kLog}_$who';
  String _askedKey(String who) => '${_kAsked}_$who';

  /// Reads the record of the signed-in account; another account starts
  /// with its own.
  Future<void> load() async {
    final who = account();
    if (_loadedFor == who) return;
    _loadedFor = who;
    list.value = const [];
    _asked = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = json.decode(prefs.getString(_logKey(who)) ?? '[]');
      list.value = [
        for (final v in raw is List ? raw : const [])
          if (AcceptedFriend.fromJson(v) case final a?) a,
      ];
      _asked = (prefs.getStringList(_askedKey(who)) ?? const []).toSet();
    } catch (_) {
      _asked = <String>{};
    }
  }

  Future<void> _save() async {
    final who = _loadedFor;
    if (who == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _logKey(who), json.encode([for (final a in list.value) a.toJson()]));
      await prefs.setStringList(
          _askedKey(who), (_asked ?? const <String>{}).toList());
    } catch (_) {/* shown again from memory until the app closes */}
  }

  /// After signing out: the record of [who] leaves the phone.
  Future<void> clear(String? who) async {
    list.value = const [];
    _asked = null;
    _loadedFor = null;
    final w = who ?? 'gast';
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_logKey(w));
      await prefs.remove(_askedKey(w));
    } catch (_) {/* nothing stored */}
  }

  void _add(AcceptedFriend a) {
    list.value = [
      a,
      for (final x in list.value)
        if (x.id != a.id) x,
    ].take(keep).toList();
  }

  /// I accepted somebody.
  Future<void> accepted(FriendPerson p, [DateTime? now]) async {
    await load();
    _add(AcceptedFriend(
        id: p.id,
        name: p.name,
        avatar: p.avatar,
        at: now ?? DateTime.now(),
        byMe: true));
    await _save();
  }

  /// After every load: my open requests that turned into friends.
  Future<void> compare(FriendLists lists, [DateTime? now]) async {
    await load();
    final before = _asked ?? <String>{};
    final friends = {for (final f in lists.friends) f.id: f};
    var changed = false;
    for (final id in before) {
      final f = friends[id];
      if (f == null) continue;
      _add(AcceptedFriend(
          id: f.id,
          name: f.name,
          avatar: f.avatar,
          at: now ?? DateTime.now(),
          byMe: false));
      changed = true;
    }
    final asked = {for (final p in lists.outgoing) p.id};
    if (changed || !setEquals(asked, before)) {
      _asked = asked;
      await _save();
    }
  }
}

/// A line in the list of chats: a conversation or a missed call that was
/// not answered yet.
class ChatOrCall {
  const ChatOrCall.chat(DirectChat this.chat) : call = null;
  const ChatOrCall.call(CallLogEntry this.call) : chat = null;
  final DirectChat? chat;
  final CallLogEntry? call;

  DateTime get when =>
      chat?.lastAt ?? call?.when ?? DateTime.fromMillisecondsSinceEpoch(0);
}

/// Chats and open missed calls, newest first. A missed call of a person
/// whose chat has a newer message is left out: the chat is on top already.
List<ChatOrCall> chatsWithMissedCalls(
    List<DirectChat> chats, List<CallLogEntry> calls) {
  final lastChat = <String, DateTime>{
    for (final c in chats)
      if (!c.isGroup && c.other != null && c.lastAt != null)
        c.other!.id: c.lastAt!,
  };
  final shown = <String>{};
  final missed = <ChatOrCall>[];
  for (final e in [...calls]..sort((a, b) => b.when.compareTo(a.when))) {
    if (!e.missed || e.others.length != 1 || !missedIsOpen(e, calls)) {
      continue;
    }
    final who = e.others.first.id;
    if (!shown.add(who)) continue;
    final chatAt = lastChat[who];
    if (chatAt != null && chatAt.isAfter(e.when)) continue;
    missed.add(ChatOrCall.call(e));
  }
  final all = [for (final c in chats) ChatOrCall.chat(c), ...missed];
  all.sort((a, b) => b.when.compareTo(a.when));
  return all;
}

/// What the search field finds in what is already on the phone.
class FriendsSearch {
  const FriendsSearch(
      {this.friends = const [], this.chats = const [], this.calls = const []});
  final List<FriendPerson> friends;
  final List<DirectChat> chats;
  final List<CallLogEntry> calls;

  bool get isEmpty => friends.isEmpty && chats.isEmpty && calls.isEmpty;
}

bool _has(String text, String q) => text.toLowerCase().contains(q);

FriendsSearch searchFriends(String query, List<FriendPerson> friends,
    List<DirectChat> chats, List<CallLogEntry> calls) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const FriendsSearch();
  final seenCall = <String>{};
  return FriendsSearch(
    friends: [
      for (final f in friends)
        if (_has(f.name, q) || _has(f.username ?? '', q)) f,
    ],
    chats: [
      for (final c in chats)
        if (_has(c.title, q) || _has(c.lastText ?? '', q)) c,
    ],
    calls: [
      for (final e in calls)
        if (e.others.any((o) => _has(o.name, q)) && seenCall.add(peopleKey(e)))
          e,
    ].take(5).toList(),
  );
}
