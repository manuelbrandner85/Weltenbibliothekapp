import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../upload_auth.dart';

/// A failed call request, with a message that can be shown as it is.
class CallError implements Exception {
  final String message;
  const CallError(this.message);
  @override
  String toString() => message;
}

/// One person in a call.
class CallMember {
  final String id;
  final String name;
  final String? avatar;

  /// calling, ringing, accepted, declined, missed, busy, left.
  final String state;
  const CallMember({
    required this.id,
    required this.name,
    required this.avatar,
    required this.state,
  });

  bool get inCall => state == 'calling' || state == 'accepted';
  bool get rings => state == 'ringing';

  factory CallMember.fromJson(Map<String, dynamic> j) => CallMember(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? 'Mitglied'}',
        avatar: (j['avatar'] as String?)?.trim().isEmpty == true
            ? null
            : j['avatar'] as String?,
        state: '${j['state'] ?? ''}',
      );
}

/// A call as the server sees it.
class CallInfo {
  final String id;
  final String roomName;
  final bool video;

  /// ringing, active, ended.
  final String status;
  final String createdBy;
  final List<CallMember> members;
  const CallInfo({
    required this.id,
    required this.roomName,
    required this.video,
    required this.status,
    required this.createdBy,
    required this.members,
  });

  bool get ended => status == 'ended';

  List<CallMember> others(String me) =>
      members.where((m) => m.id != me).toList();

  factory CallInfo.fromJson(Map<String, dynamic> j) => CallInfo(
        id: '${j['id'] ?? ''}',
        roomName: '${j['room_name'] ?? ''}',
        video: j['video'] == true,
        status: '${j['status'] ?? 'ended'}',
        createdBy: '${j['created_by'] ?? ''}',
        members: ((j['members'] as List?) ?? const [])
            .whereType<Map>()
            .map((m) => CallMember.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
      );
}

/// One line of the call log.
class CallLogEntry {
  final String id;
  final bool video;
  final bool outgoing;
  final String myState;
  final int seconds;
  final DateTime when;
  final List<CallMember> others;
  const CallLogEntry({
    required this.id,
    required this.video,
    required this.outgoing,
    required this.myState,
    required this.seconds,
    required this.when,
    required this.others,
  });

  /// Somebody called me and I did not talk.
  bool get missed => !outgoing && (myState == 'missed' || myState == 'ringing');

  /// I called and nobody talked to me.
  bool get unanswered => outgoing && seconds == 0;

  factory CallLogEntry.fromJson(Map<String, dynamic> j) => CallLogEntry(
        id: '${j['id'] ?? ''}',
        video: j['video'] == true,
        outgoing: j['outgoing'] == true,
        myState: '${j['my_state'] ?? ''}',
        seconds: (j['seconds'] as num?)?.toInt() ?? 0,
        when: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal() ??
            DateTime.fromMillisecondsSinceEpoch(0),
        others: ((j['others'] as List?) ?? const [])
            .whereType<Map>()
            .map((m) => CallMember.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
      );
}

/// A call that was started (or people added): how many phones should ring
/// and how many the server could reach.
class CallStarted {
  final CallInfo call;
  final int rang;
  final int reached;
  const CallStarted(this.call, this.rang, this.reached);
}

/// Talks to the worker routes of private calls.
class CallApi {
  CallApi({http.Client? client, Future<Map<String, String>> Function()? auth})
      : _client = client ?? http.Client(),
        _auth = auth ?? identityHeaders;
  final http.Client _client;

  /// The sign-in, renewed when it ran out. A phone that rings after the app
  /// slept for an hour holds an old one, and the server refuses that.
  final Future<Map<String, String>> Function() _auth;

  static const _timeout = Duration(seconds: 12);

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${ApiConfig.workerUrl}/api/call/$path')
          .replace(queryParameters: query);

  Future<Map<String, String>> _headers() async => {
        'Content-Type': 'application/json',
        ...await _auth(),
      };

  Future<Map<String, dynamic>> _send(
      Future<http.Response> Function(Map<String, String> headers)
          request) async {
    final http.Response res;
    try {
      res = await request(await _headers()).timeout(_timeout);
    } catch (_) {
      throw const CallError(
          'Keine Verbindung. Bitte prüfe dein Internet und versuche es noch einmal.');
    }
    Map<String, dynamic> body = const {};
    try {
      final d = json.decode(res.body);
      if (d is Map) body = Map<String, dynamic>.from(d);
    } catch (_) {/* not JSON */}
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = body['error'];
    throw CallError(msg is String && msg.trim().isNotEmpty
        ? msg
        : 'Der Anruf hat gerade nicht geklappt. Bitte versuche es gleich noch einmal.');
  }

  CallInfo _call(Map<String, dynamic> body) {
    final c = body['call'];
    if (c is! Map) {
      throw const CallError('Der Anruf hat gerade nicht geklappt.');
    }
    return CallInfo.fromJson(Map<String, dynamic>.from(c));
  }

  Future<CallStarted> start(List<String> to, {required bool video}) async {
    final body = await _send((h) => _client.post(_uri('start'),
        headers: h, body: json.encode({'to': to, 'video': video})));
    return CallStarted(
        _call(body), _count(body['rang']), _count(body['reached']));
  }

  Future<CallStarted> invite(String callId, List<String> to) async {
    final body = await _send((h) => _client.post(_uri('invite'),
        headers: h, body: json.encode({'call_id': callId, 'to': to})));
    return CallStarted(
        _call(body), _count(body['rang']), _count(body['reached']));
  }

  static int _count(Object? v) => v is num ? v.toInt() : 0;

  /// [action]: accept, decline or busy.
  Future<CallInfo> answer(String callId, String action) async =>
      _call(await _send((h) => _client.post(_uri('answer'),
          headers: h,
          body: json.encode({'call_id': callId, 'action': action}))));

  Future<CallInfo> leave(String callId) async =>
      _call(await _send((h) => _client.post(_uri('leave'),
          headers: h, body: json.encode({'call_id': callId}))));

  Future<CallInfo> state(String callId) async => _call(await _send((h) => _client.get(_uri('state', {'id': callId}), headers: h)));

  Future<List<CallLogEntry>> history() async {
    final body =
        await _send((h) => _client.get(_uri('history'), headers: h));
    return ((body['calls'] as List?) ?? const [])
        .whereType<Map>()
        .map((m) => CallLogEntry.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  /// Before ringing one person: 'dnd' (Nicht stören), 'live' (in a live
  /// room) or 'free'. Never throws and never waits long: a failed check
  /// must not stop a call, so it reads as 'free'.
  Future<String> reach(String personId) async {
    try {
      final res = await _headers()
          .then((h) =>
              _client.get(_uri('reach', {'id': personId}), headers: h))
          .timeout(const Duration(seconds: 3));
      if (res.statusCode != 200) return 'free';
      final d = json.decode(res.body);
      final s = d is Map ? '${d['state'] ?? ''}' : '';
      return s == 'dnd' || s == 'live' ? s : 'free';
    } catch (_) {
      return 'free';
    }
  }

  Future<bool> forget(String callId) async {
    final body = await _send((h) => _client.post(_uri('forget'),
        headers: h, body: json.encode({'call_id': callId})));
    return body['removed'] == true;
  }

  /// Empties my own call log (finished calls); returns how many left it.
  Future<int> forgetAll() async {
    final body = await _send((h) => _client.post(_uri('forget-all'),
        headers: h, body: json.encode(const <String, dynamic>{})));
    final n = body['removed'];
    return n is int ? n : 0;
  }
}
