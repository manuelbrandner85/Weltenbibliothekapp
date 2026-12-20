// Private chat rooms: small rooms only for invited members.
//
// Talks to the worker routes /api/private/* (the worker checks the Supabase
// token; the database lets only members read). New messages arrive live
// through Supabase Realtime, the RLS of migration v197 delivers them only
// to members.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../live_tools.dart' show privateRank;
import '../upload_auth.dart';

class PrivateRoomError implements Exception {
  const PrivateRoomError(this.message);
  final String message;
  @override
  String toString() => message;
}

class PrivateRoomMember {
  const PrivateRoomMember({
    required this.id,
    required this.name,
    this.avatar,
    this.role = 'member',
    this.status = 'accepted',
    this.level = '',
  });
  final String id;
  final String name;
  final String? avatar;
  final String role;

  /// 'invited' until the person accepts, then 'accepted'.
  final String status;

  /// Place in this room as the server sees it: 'root' (main admin), 'owner',
  /// 'moderator' or 'member'.
  final String level;

  bool get isOwner => role == 'owner';
  bool get isPending => status == 'invited';
  bool get isModerator => level == 'moderator';
  int get rank => privateRank(level.isEmpty ? role : level);

  factory PrivateRoomMember.fromJson(Map<String, dynamic> j) =>
      PrivateRoomMember(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? 'Mitglied'}',
        avatar: j['avatar']?.toString(),
        role: '${j['role'] ?? 'member'}',
        status: '${j['status'] ?? 'accepted'}',
        level: '${j['level'] ?? ''}',
      );
}

class PrivateRoom {
  const PrivateRoom({
    required this.id,
    required this.name,
    required this.world,
    required this.members,
    this.myRole = 'member',
    this.lastText,
    this.lastType,
    this.lastAt,
    this.unread = 0,
    this.myLevel = '',
    this.isMember = true,
    this.active = true,
  });

  final String id;
  final String name;
  final String world;
  final List<PrivateRoomMember> members;
  final String myRole;
  final String? lastText;
  final String? lastType;
  final DateTime? lastAt;
  final int unread;

  /// My place in this room, decided by the server.
  final String myLevel;

  /// False when the main admin looks into a room without being a member.
  final bool isMember;

  /// Somebody wrote in the last hours. Only then moderators can be named.
  final bool active;

  bool get iAmOwner => myRole == 'owner';

  int get myRank => privateRank(myLevel.isEmpty ? myRole : myLevel);

  /// Owner and main admin: invite, name moderators, delete the room.
  bool get canManage => myRank >= 3;

  /// Also moderators: remove messages and people below them.
  bool get canModerate => myRank >= 2;

  /// May I remove a message of this person?
  bool mayDeleteOf(String userId) {
    if (!canModerate) return false;
    for (final m in members) {
      if (m.id == userId) return m.rank < myRank;
    }
    return true;
  }

  /// Members who accepted (invited people are not in the room yet).
  List<PrivateRoomMember> get joined =>
      members.where((m) => !m.isPending).toList();

  /// Short line for the room list.
  String get preview {
    if (lastType == 'image') return 'Bild';
    if (lastType == 'voice') return 'Sprachnachricht';
    final t = (lastText ?? '').trim();
    return t.isEmpty ? 'Noch keine Nachrichten' : t;
  }

  factory PrivateRoom.fromJson(Map<String, dynamic> j) {
    final last = j['last'] is Map
        ? Map<String, dynamic>.from(j['last'] as Map)
        : const <String, dynamic>{};
    return PrivateRoom(
      id: '${j['id'] ?? ''}',
      name: '${j['name'] ?? 'Raum'}',
      world: '${j['world'] ?? 'materie'}',
      myRole: '${j['my_role'] ?? 'member'}',
      members: ((j['members'] as List?) ?? const [])
          .whereType<Map>()
          .map((m) => PrivateRoomMember.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
      lastText: last['text']?.toString(),
      lastType: last['type']?.toString(),
      lastAt: DateTime.tryParse('${last['at'] ?? ''}')?.toLocal(),
      unread: (j['unread'] as num?)?.toInt() ?? 0,
      myLevel: '${j['my_level'] ?? ''}',
      isMember: j['is_member'] != false,
      active: j['active'] != false,
    );
  }
}

/// An open invitation: the person decides whether to join.
class PrivateRoomInvitation {
  const PrivateRoomInvitation({
    required this.roomId,
    required this.name,
    required this.world,
    required this.invitedBy,
    this.invitedByAvatar,
    this.members = 0,
  });
  final String roomId;
  final String name;
  final String world;
  final String invitedBy;
  final String? invitedByAvatar;
  final int members;

  factory PrivateRoomInvitation.fromJson(Map<String, dynamic> j) =>
      PrivateRoomInvitation(
        roomId: '${j['room_id'] ?? ''}',
        name: '${j['name'] ?? 'Raum'}',
        world: '${j['world'] ?? 'materie'}',
        invitedBy: '${j['invited_by'] ?? 'Mitglied'}',
        invitedByAvatar: j['invited_by_avatar']?.toString(),
        members: (j['members'] as num?)?.toInt() ?? 0,
      );
}

/// A room with its messages (oldest first).
class PrivateRoomPage {
  const PrivateRoomPage(this.room, this.messages, {this.live = 0, this.me});
  final PrivateRoom? room;
  final List<Map<String, dynamic>> messages;

  /// People in the livestream of this room right now.
  final int live;

  /// My id as the server knows it.
  final String? me;
}

/// My rooms, and for the main admin also all the others.
class PrivateRoomOverview {
  const PrivateRoomOverview(this.mine, {this.others = const [], this.me});
  final List<PrivateRoom> mine;
  final List<PrivateRoom> others;
  final String? me;
}

String? _idOf(Object? v) {
  final s = v?.toString() ?? '';
  return s.isEmpty ? null : s;
}

class PrivateRoomService {
  PrivateRoomService(
      {http.Client? client, Map<String, String> Function()? auth})
      : _client = client ?? http.Client(),
        _auth = auth ?? uploadAuthHeaders;

  static final PrivateRoomService instance = PrivateRoomService();

  final http.Client _client;
  final Map<String, String> Function() _auth;
  static const _timeout = Duration(seconds: 12);
  static const String offline =
      'Keine Verbindung. Bitte prüfe dein Internet und versuche es noch einmal.';

  Uri _uri(String path, [Map<String, String>? q]) =>
      Uri.parse('${ApiConfig.workerUrl}/api/private/$path')
          .replace(queryParameters: q);

  Map<String, String> get _headers =>
      {'Content-Type': 'application/json', ..._auth()};

  Future<Map<String, dynamic>> _send(
      Future<http.Response> Function() request) async {
    final http.Response res;
    try {
      res = await request().timeout(_timeout);
    } catch (_) {
      throw const PrivateRoomError(offline);
    }
    Map<String, dynamic> body = const {};
    try {
      final d = json.decode(res.body);
      if (d is Map) body = Map<String, dynamic>.from(d);
    } catch (_) {/* not JSON */}
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = body['error'];
    throw PrivateRoomError(msg is String && msg.trim().isNotEmpty
        ? msg
        : 'Das hat gerade nicht geklappt. Bitte versuche es gleich noch einmal.');
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) =>
      _send(() =>
          _client.post(_uri(path), headers: _headers, body: json.encode(body)));

  PrivateRoom _room(Map<String, dynamic> body) {
    final r = body['room'];
    if (r is! Map)
      throw const PrivateRoomError('Diesen Raum gibt es nicht mehr.');
    return PrivateRoom.fromJson(Map<String, dynamic>.from(r));
  }

  Future<List<PrivateRoom>> rooms() async => (await overview()).mine;

  Future<PrivateRoomOverview> overview() async {
    final body =
        await _send(() => _client.get(_uri('rooms'), headers: _headers));
    List<PrivateRoom> list(Object? v) => (v is List ? v : const [])
        .whereType<Map>()
        .map((m) => PrivateRoom.fromJson(Map<String, dynamic>.from(m)))
        .toList();
    final mine = list(body['rooms']);
    final ids = mine.map((r) => r.id).toSet();
    return PrivateRoomOverview(
      mine,
      others:
          list(body['all_rooms']).where((r) => !ids.contains(r.id)).toList(),
      me: _idOf(body['me']),
    );
  }

  Future<List<PrivateRoomInvitation>> invitations() async {
    final body =
        await _send(() => _client.get(_uri('invitations'), headers: _headers));
    return ((body['invitations'] as List?) ?? const [])
        .whereType<Map>()
        .map(
            (m) => PrivateRoomInvitation.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  /// Accept (returns the room) or decline (returns null) an invitation.
  Future<PrivateRoom?> respond(String roomId, {required bool accept}) async {
    final body = await _post('respond', {'room_id': roomId, 'accept': accept});
    final r = body['room'];
    return r is Map ? PrivateRoom.fromJson(Map<String, dynamic>.from(r)) : null;
  }

  Future<PrivateRoom> create(
          String name, String world, List<String> members) async =>
      _room(await _post(
          'create', {'name': name.trim(), 'world': world, 'members': members}));

  Future<PrivateRoom> invite(String roomId, List<String> members) async =>
      _room(await _post('invite', {'room_id': roomId, 'members': members}));

  Future<PrivateRoom> remove(String roomId, String memberId) async =>
      _room(await _post('remove', {'room_id': roomId, 'member_id': memberId}));

  Future<void> leave(String roomId) => _post('leave', {'room_id': roomId});

  /// Deletes the room with everything in it, for all members.
  Future<void> deleteRoom(String roomId) =>
      _post('delete-room', {'room_id': roomId});

  Future<PrivateRoom> setModerator(String roomId, String memberId,
          {required bool on}) async =>
      _room(await _post(
          'moderator', {'room_id': roomId, 'member_id': memberId, 'on': on}));

  Future<PrivateRoomPage> messages(String roomId) async {
    final body = await _send(() => _client.get(
        _uri('messages', {'room': roomId, 'limit': '200'}),
        headers: _headers));
    final room = body['room'] is Map
        ? PrivateRoom.fromJson(Map<String, dynamic>.from(body['room'] as Map))
        : null;
    final list = ((body['messages'] as List?) ?? const [])
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
    return PrivateRoomPage(room, list,
        live: (body['live'] as num?)?.toInt() ?? 0, me: _idOf(body['me']));
  }

  Future<Map<String, dynamic>> send(
    String roomId, {
    String text = '',
    String type = 'text',
    String? mediaUrl,
    String? replyTo,
  }) async {
    final body = await _post('send', {
      'room_id': roomId,
      'text': text,
      'type': type,
      if (mediaUrl != null) 'media_url': mediaUrl,
      if (replyTo != null) 'reply_to': replyTo,
    });
    final m = body['message'];
    if (m is! Map) throw const PrivateRoomError('Die Nachricht kam nicht an.');
    return Map<String, dynamic>.from(m);
  }

  Future<void> deleteMessage(String roomId, String messageId) =>
      _post('delete', {'room_id': roomId, 'message_id': messageId});
}
