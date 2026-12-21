// Friends and direct messages: people, chats, messages and "who may reach
// me". Everything goes through the worker; the database decides who may
// read and write (migration v251).

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../upload_auth.dart';

/// A message for the person, ready to be shown.
class FriendError implements Exception {
  const FriendError(this.message);
  final String message;
  @override
  String toString() => message;
}

DateTime? _time(Object? v) => DateTime.tryParse('${v ?? ''}')?.toLocal();
Map<String, dynamic> _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : const {};
List<Map<String, dynamic>> _maps(Object? v) => (v is List ? v : const [])
    .whereType<Map>()
    .map((m) => Map<String, dynamic>.from(m))
    .toList();

class FriendPerson {
  const FriendPerson({
    required this.id,
    required this.name,
    this.uid,
    this.username,
    this.avatar,
    this.state = 'none',
    this.seenAt,
    this.online = false,
    this.blocked = false,
    this.role = 'member',
  });

  final String id;

  /// Sign-in of the person; can differ from the profile.
  final String? uid;
  final String name;
  final String? username;
  final String? avatar;

  /// none, friend, asked (I asked), asks (the person asked me).
  final String state;

  /// Null when the person hides it.
  final DateTime? seenAt;
  final bool online;
  final bool blocked;

  /// Only in groups: owner or member.
  final String role;

  bool get isFriend => state == 'friend';

  factory FriendPerson.fromJson(Map<String, dynamic> j) => FriendPerson(
        id: '${j['id'] ?? ''}',
        uid: j['uid']?.toString(),
        name: '${j['name'] ?? 'Mitglied'}',
        username: j['username']?.toString(),
        avatar: j['avatar']?.toString(),
        state: '${j['state'] ?? 'none'}',
        seenAt: _time(j['seen_at']),
        online: j['online'] == true,
        blocked: j['blocked'] == true,
        role: '${j['role'] ?? 'member'}',
      );
}

/// One notice per conversation on the phone; the next one replaces it.
/// The same number in the background, so opening the chat clears it.
int dmNoticeId(String chatId) => 'wb_chat_dm_$chatId'.hashCode & 0x7FFFFFFF;

/// "online", "zuletzt heute, 14:05", "zuletzt vor 3 Tagen". Null = hidden.
String? seenText(FriendPerson p, DateTime now) {
  if (p.online) return 'online';
  final t = p.seenAt;
  if (t == null) return null;
  final hm = '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';
  final days = DateTime(now.year, now.month, now.day)
      .difference(DateTime(t.year, t.month, t.day))
      .inDays;
  if (days <= 0) return 'zuletzt heute, $hm';
  if (days == 1) return 'zuletzt gestern, $hm';
  if (days < 7) return 'zuletzt vor $days Tagen';
  return 'zuletzt am ${t.day}.${t.month}.${t.year == now.year ? '' : t.year}';
}

/// Who may reach me, and what others may see of me.
class ReachSettings {
  const ReachSettings({
    this.messagesFrom = 'all',
    this.callsFrom = 'all',
    this.showOnline = true,
    this.readTicks = true,
  });

  /// all, friends, none.
  final String messagesFrom;
  final String callsFrom;
  final bool showOnline;
  final bool readTicks;

  factory ReachSettings.fromJson(Map<String, dynamic> j) => ReachSettings(
        messagesFrom: '${j['messages_from'] ?? 'all'}',
        callsFrom: '${j['calls_from'] ?? 'all'}',
        showOnline: j['show_online'] != false,
        readTicks: j['read_ticks'] != false,
      );
}

class FriendLists {
  const FriendLists({
    this.friends = const [],
    this.incoming = const [],
    this.outgoing = const [],
    this.settings = const ReachSettings(),
    this.me,
  });
  final List<FriendPerson> friends;
  final List<FriendPerson> incoming;
  final List<FriendPerson> outgoing;
  final ReachSettings settings;
  final String? me;
}

/// How far somebody else has got and read the messages of a chat.
class DmReceipt {
  const DmReceipt(this.gotAt, this.readAt);
  final DateTime? gotAt;
  final DateTime? readAt;
}

class DirectChat {
  const DirectChat({
    required this.id,
    this.kind = 'direct',
    this.name,
    this.vanish = false,
    this.muted = false,
    this.myRole = 'member',
    this.other,
    this.members = const [],
    this.receipts = const [],
    this.refusal,
    this.lastText,
    this.lastType,
    this.lastAt,
    this.lastMine = false,
    this.lastDeleted = false,
    this.lastName,
    this.lastSeconds,
    this.unread = 0,
  });

  final String id;
  final String kind;
  final String? name;
  final bool vanish;
  final bool muted;
  final String myRole;

  /// The other person of a direct chat; null when the profile is gone.
  final FriendPerson? other;
  final List<FriendPerson> members;
  final List<DmReceipt> receipts;

  /// Why I cannot write here right now.
  final String? refusal;
  final String? lastText;
  final String? lastType;
  final DateTime? lastAt;
  final bool lastMine;
  final bool lastDeleted;
  final String? lastName;
  final int? lastSeconds;
  final int unread;

  bool get isGroup => kind == 'group';
  bool get iLead => isGroup && myRole == 'owner';
  String get title => isGroup
      ? (name ?? 'Gruppe')
      : (other?.name ?? 'Profil nicht mehr da');

  /// Line in the list of chats.
  String get preview {
    if (lastType == null) return 'Noch keine Nachrichten';
    final what = lastDeleted
        ? 'Nachricht gelöscht'
        : switch (lastType) {
            'voice' => 'Sprachnachricht'
                '${lastSeconds == null ? '' : ', $lastSeconds Sek.'}',
            'image' => 'Bild',
            'gif' => 'GIF',
            _ => (lastText ?? '').replaceAll(RegExp(r'\s+'), ' ').trim(),
          };
    if (lastType == 'info') return what;
    if (lastMine) return 'Du: $what';
    return isGroup && lastName != null ? '$lastName: $what' : what;
  }

  /// sent, got or read for a message of mine from [at].
  String tickOf(DateTime at) {
    final others = isGroup ? members.length - 1 : 1;
    int upTo(DateTime? Function(DmReceipt) f) => receipts.where((r) {
          final t = f(r);
          return t != null && !t.isBefore(at);
        }).length;
    if (others > 0 && upTo((r) => r.readAt) >= others) return 'read';
    if (others > 0 && upTo((r) => r.gotAt) >= others) return 'got';
    return 'sent';
  }

  factory DirectChat.fromJson(Map<String, dynamic> j) {
    final last = _map(j['last']);
    return DirectChat(
      id: '${j['id'] ?? ''}',
      kind: '${j['kind'] ?? 'direct'}',
      name: j['name']?.toString(),
      vanish: j['vanish'] == true,
      muted: j['muted'] == true,
      myRole: '${j['my_role'] ?? 'member'}',
      other: j['other'] is Map ? FriendPerson.fromJson(_map(j['other'])) : null,
      members: _maps(j['members']).map(FriendPerson.fromJson).toList(),
      receipts: _maps(j['receipts'])
          .map((r) => DmReceipt(_time(r['got_at']), _time(r['read_at'])))
          .toList(),
      refusal: j['refusal']?.toString(),
      lastText: last['text']?.toString(),
      lastType: last['type']?.toString(),
      lastAt: _time(last['at']),
      lastMine: last['mine'] == true,
      lastDeleted: last['deleted'] == true,
      lastName: last['name']?.toString(),
      lastSeconds: (last['seconds'] as num?)?.toInt(),
      unread: (j['unread'] as num?)?.toInt() ?? 0,
    );
  }
}

/// A call between both people, shown between the messages.
class DmCall {
  const DmCall({
    required this.id,
    required this.at,
    required this.outgoing,
    this.video = false,
    this.seconds,
    this.state,
    this.ended = true,
  });
  final String id;
  final DateTime at;
  final bool outgoing;
  final bool video;

  /// Length of the talk, null when nobody answered.
  final int? seconds;

  /// How the called person reacted.
  final String? state;
  final bool ended;

  bool get answered => seconds != null;
  bool get missedByMe => !outgoing && !answered && state != 'declined';

  String get label {
    final kind = video ? 'Videoanruf' : 'Anruf';
    final s = seconds;
    if (s != null) {
      final m = s ~/ 60;
      return '$kind, ${m == 0 ? '$s Sekunden' : '$m Min. ${s % 60} Sek.'}';
    }
    if (!ended) return '$kind läuft';
    if (!outgoing) {
      return state == 'declined' ? '$kind abgelehnt' : '$kind verpasst';
    }
    return switch (state) {
      'declined' => '$kind wurde abgelehnt',
      'busy' => '$kind, war besetzt',
      _ => '$kind nicht angenommen',
    };
  }

  factory DmCall.fromJson(Map<String, dynamic> j) {
    final from = _time(j['answered_at']);
    final to = _time(j['ended_at']);
    return DmCall(
      id: '${j['id'] ?? ''}',
      at: _time(j['created_at']) ?? DateTime.now(),
      outgoing: j['outgoing'] == true,
      video: j['video'] == true,
      seconds: from == null || to == null
          ? null
          : to.difference(from).inSeconds.clamp(0, 86400),
      state: j['state']?.toString(),
      ended: j['status'] == 'ended',
    );
  }
}

class DmPage {
  const DmPage({
    required this.chat,
    this.messages = const [],
    this.calls = const [],
    this.more = false,
    this.me,
  });
  final DirectChat chat;

  /// Oldest first, with the field names of the chat bubble.
  final List<Map<String, dynamic>> messages;
  final List<DmCall> calls;

  /// There are older messages.
  final bool more;
  final String? me;
}

class DmOverview {
  const DmOverview({this.chats = const [], this.requests = 0});
  final List<DirectChat> chats;
  final int requests;
}

class FriendService {
  FriendService({http.Client? client, Map<String, String> Function()? auth})
      : _client = client ?? http.Client(),
        _auth = auth ?? uploadAuthHeaders;

  static final FriendService instance = FriendService();

  final http.Client _client;
  final Map<String, String> Function() _auth;
  static const _timeout = Duration(seconds: 12);
  static const String offline =
      'Keine Verbindung. Bitte prüfe dein Internet und versuche es noch einmal.';

  /// Unread messages and open friend requests, for the start page.
  static final ValueNotifier<int> badge = ValueNotifier(0);

  /// The chat on screen: its messages need no notice on the phone.
  static String? openChat;

  /// Address in the QR code. The phone camera opens it, the page opens the
  /// app at this person.
  static String linkOf(String personId) =>
      '${ApiConfig.workerUrl}/freund/$personId';

  Uri _uri(String path, [Map<String, String>? q]) =>
      Uri.parse('${ApiConfig.workerUrl}/api/$path').replace(queryParameters: q);

  Map<String, String> get _headers =>
      {'Content-Type': 'application/json', ..._auth()};

  Future<Map<String, dynamic>> _run(
      Future<http.Response> Function() request, Duration limit) async {
    final http.Response res;
    try {
      res = await request().timeout(limit);
    } catch (_) {
      throw const FriendError(offline);
    }
    Map<String, dynamic> body = const {};
    try {
      body = _map(json.decode(utf8.decode(res.bodyBytes)));
    } catch (_) {/* not JSON */}
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = body['error'];
    throw FriendError(msg is String && msg.trim().isNotEmpty
        ? msg
        : 'Das hat gerade nicht geklappt. Bitte versuche es gleich noch einmal.');
  }

  Future<Map<String, dynamic>> _get(String path, [Map<String, String>? q]) =>
      _run(() => _client.get(_uri(path, q), headers: _headers), _timeout);

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body,
          {Duration limit = _timeout}) =>
      _run(
          () => _client.post(_uri(path),
              headers: _headers, body: json.encode(body)),
          limit);

  // ── Friends ───────────────────────────────────────────────────────────
  Future<FriendLists> friends() async {
    final b = await _get('friends');
    List<FriendPerson> list(String k) =>
        _maps(b[k]).map(FriendPerson.fromJson).toList();
    return FriendLists(
      friends: list('friends'),
      incoming: list('incoming'),
      outgoing: list('outgoing'),
      settings: ReachSettings.fromJson(_map(b['settings'])),
      me: b['me']?.toString(),
    );
  }

  Future<List<FriendPerson>> find(String text) async =>
      _maps((await _get('friends/find', {'q': text}))['people'])
          .map(FriendPerson.fromJson)
          .toList();

  /// Null when it is my own profile.
  Future<FriendPerson?> person(String id) async {
    final b = await _get('friends/person', {'id': id});
    return b['self'] == true ? null : FriendPerson.fromJson(_map(b['person']));
  }

  Future<FriendPerson> _change(String path, Map<String, dynamic> body) async =>
      FriendPerson.fromJson(_map((await _post(path, body))['person']));

  Future<FriendPerson> ask(String id) => _change('friends/ask', {'id': id});
  Future<FriendPerson> answer(String id, {required bool yes}) =>
      _change('friends/answer', {'id': id, 'yes': yes});
  Future<FriendPerson> remove(String id) =>
      _change('friends/remove', {'id': id});

  Future<ReachSettings> saveSettings(Map<String, dynamic> set) async =>
      ReachSettings.fromJson(
          _map((await _post('friends/settings', {'set': set}))['settings']));

  // ── Chats ─────────────────────────────────────────────────────────────
  Future<DmOverview> chats() async {
    final b = await _get('dm/chats');
    final chats = _maps(b['chats']).map(DirectChat.fromJson).toList();
    final requests = (b['requests'] as num?)?.toInt() ?? 0;
    badge.value = requests +
        chats.where((c) => !c.muted).fold<int>(0, (n, c) => n + c.unread);
    return DmOverview(chats: chats, requests: requests);
  }

  Future<void> refreshBadge() async {
    try {
      _setBadge(await _get('dm/badge'));
    } on FriendError catch (_) {
      // The number is a hint only; the pages show what went wrong.
    }
  }

  void _setBadge(Map<String, dynamic> b) => badge.value =
      ((b['unread'] as num?)?.toInt() ?? 0) +
          ((b['requests'] as num?)?.toInt() ?? 0);

  DirectChat _chat(Map<String, dynamic> b) {
    if (b['chat'] is! Map) {
      throw const FriendError('Diesen Chat gibt es nicht mehr.');
    }
    return DirectChat.fromJson(_map(b['chat']));
  }

  Future<DirectChat> open(String personId) async =>
      _chat(await _post('dm/open', {'id': personId}));

  Future<DmPage> messages(String chat, {String? before}) async {
    final b = await _get('dm/messages', {
      'chat': chat,
      'limit': '60',
      if (before != null) 'before': before,
    });
    return DmPage(
      chat: _chat(b),
      messages: _maps(b['messages']),
      calls: _maps(b['calls']).map(DmCall.fromJson).toList(),
      more: b['more'] == true,
      me: b['me']?.toString(),
    );
  }

  Map<String, dynamic> _message(Map<String, dynamic> b) {
    if (b['message'] is! Map) {
      throw const FriendError('Die Nachricht kam nicht an.');
    }
    return _map(b['message']);
  }

  Future<Map<String, dynamic>> send(
    String chat, {
    String text = '',
    String type = 'text',
    String? mediaUrl,
    int? seconds,
    String? wave,
    String? replyTo,
  }) async =>
      _message(await _post('dm/send', {
        'chat': chat,
        'text': text,
        'type': type,
        if (mediaUrl != null) 'media_url': mediaUrl,
        if (seconds != null) 'seconds': seconds,
        if (wave != null) 'wave': wave,
        if (replyTo != null) 'reply_to': replyTo,
      }));

  Future<Map<String, dynamic>> edit(String id, String text) async =>
      _message(await _post('dm/edit', {'id': id, 'text': text}));
  Future<void> delete(String id) => _post('dm/delete', {'id': id});
  Future<Map<String, dynamic>> react(String id, String emoji) async =>
      _message(await _post('dm/react', {'id': id, 'emoji': emoji}));

  Future<void> read(String chat) async =>
      _setBadge(await _post('dm/read', {'chat': chat}));

  Future<DirectChat> set(String chat, {bool? muted, bool? vanish}) async =>
      _chat(await _post('dm/chat', {
        'chat': chat,
        'set': {
          if (muted != null) 'muted': muted,
          if (vanish != null) 'vanish': vanish,
        },
      }));
  Future<void> clear(String chat) => _post('dm/clear', {'chat': chat});

  Future<DirectChat> createGroup(String name, List<String> members) async =>
      _chat(await _post('dm/group', {'name': name, 'members': members}));
  Future<DirectChat> changeGroup(String chat,
          {String? name, List<String>? add, String? remove}) async =>
      _chat(await _post('dm/group-change', {
        'chat': chat,
        if (name != null) 'name': name,
        if (add != null) 'add': add,
        if (remove != null) 'remove': remove,
      }));
  Future<void> leaveGroup(String chat) =>
      _post('dm/group-leave', {'chat': chat});

  Future<void> report(String id, String code) =>
      _post('dm/report', {'id': id, 'code': code});

  /// Words of a voice message.
  Future<String> transcribe(String id) async =>
      '${(await _post('dm/transcribe', {
            'id': id
          }, limit: const Duration(seconds: 60)))['text'] ?? ''}';
}
