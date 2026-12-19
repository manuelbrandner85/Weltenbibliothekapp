// Worker routes around a call that are not about ringing: the quick reply
// when declining, and the summary after the call (transcribing short pieces
// of the own microphone, then summarising). The worker stores neither sound
// nor text; it only passes them to the free Workers AI and back.

import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../chat/private_room_service.dart';
import '../upload_auth.dart';
import 'call_api.dart' show CallError;
import 'call_extras.dart';

/// Biggest sound piece the worker takes (the worker checks it again).
const int callAudioMaxBytes = 400 * 1024;

/// Friendly text when the free AI is used up or not reachable.
const String callAiBusy =
    'Die kostenlose KI ist gerade ausgelastet. Die Zusammenfassung klappt '
    'später wieder.';

class CallAiApi {
  CallAiApi({http.Client? client, Map<String, String> Function()? auth})
      : _client = client ?? http.Client(),
        _auth = auth ?? uploadAuthHeaders;

  final http.Client _client;
  final Map<String, String> Function() _auth;

  Uri _uri(String path) => Uri.parse('${ApiConfig.workerUrl}/api/call/$path');

  Future<Map<String, dynamic>> _post(String path, Map<String, Object> body,
      {Duration timeout = const Duration(seconds: 20),
      String fallback = callAiBusy}) async {
    final http.Response res;
    try {
      res = await _client
          .post(_uri(path),
              headers: {'Content-Type': 'application/json', ..._auth()},
              body: json.encode(body))
          .timeout(timeout);
    } catch (_) {
      throw const CallError(
          'Keine Verbindung. Bitte prüfe dein Internet und versuche es noch einmal.');
    }
    Map<String, dynamic> out = const {};
    try {
      final d = json.decode(res.body);
      if (d is Map) out = Map<String, dynamic>.from(d);
    } catch (_) {/* not JSON */}
    if (res.statusCode >= 200 && res.statusCode < 300) return out;
    final msg = out['error'];
    throw CallError(msg is String && msg.trim().isNotEmpty ? msg : fallback);
  }

  /// Tells the caller my quick reply right away (a push, nothing stored).
  Future<void> reply(String callId, String text) async {
    await _post('reply', {'call_id': callId, 'text': text},
        timeout: const Duration(seconds: 12),
        fallback: 'Die Nachricht kam gerade nicht an.');
  }

  /// Text of one piece of my own microphone. Empty when nothing was said.
  Future<String> transcribe(String callId, Uint8List audio) async {
    if (audio.isEmpty || audio.length > callAudioMaxBytes) return '';
    final out = await _post(
        'transcribe', {'call_id': callId, 'audio': base64Encode(audio)},
        timeout: const Duration(seconds: 40));
    final t = out['text'];
    return t is String ? t.trim() : '';
  }

  /// "Worum ging es? Was ist zu tun?" for the whole transcript.
  Future<String> summarize(String callId, String transcript) async {
    final out = await _post(
        'summary', {'call_id': callId, 'transcript': transcript},
        timeout: const Duration(seconds: 60));
    final s = out['summary'];
    if (s is! String || s.trim().isEmpty) throw const CallError(callAiBusy);
    return s.trim();
  }
}

/// The parts of the private chat a quick reply needs (fake in tests).
abstract class CallReplyChat {
  Future<List<PrivateRoom>> rooms();
  Future<PrivateRoom> create(String name, String world, List<String> members);
  Future<void> send(String roomId, String text);
}

class PrivateRoomReplyChat implements CallReplyChat {
  PrivateRoomReplyChat([PrivateRoomService? svc])
      : _svc = svc ?? PrivateRoomService.instance;
  final PrivateRoomService _svc;
  @override
  Future<List<PrivateRoom>> rooms() => _svc.rooms();
  @override
  Future<PrivateRoom> create(String name, String world, List<String> members) =>
      _svc.create(name, world, members);
  @override
  Future<void> send(String roomId, String text) async {
    await _svc.send(roomId, text: text);
  }
}

/// The private room of exactly these two people, if there is one. A room
/// where the other person is still invited counts too: it was opened for
/// them before.
PrivateRoom? roomOfTwo(List<PrivateRoom> rooms, String peerId) {
  for (final r in rooms) {
    if (r.members.length == 2 && r.members.any((m) => m.id == peerId)) {
      return r;
    }
  }
  return null;
}

/// Name of a new two-person room, at most 60 characters.
String roomNameForTwo(String myName, String peerName) {
  String short(String s, int n) {
    final t = s.trim().isEmpty ? 'Mitglied' : s.trim();
    final r = t.runes.toList();
    return r.length <= n ? t : String.fromCharCodes(r.take(n)).trim();
  }

  return '${short(myName, 28)} und ${short(peerName, 27)}';
}

/// What happened to a quick reply.
class CallReplyResult {
  const CallReplyResult({required this.pushed, required this.stored});

  /// The caller got the push.
  final bool pushed;

  /// The text is in the private chat of the two.
  final bool stored;

  bool get ok => pushed || stored;

  String get message {
    if (pushed && stored) return 'Nachricht gesendet';
    if (stored) return 'Nachricht im privaten Chat gesendet';
    if (pushed) return 'Nachricht gesendet';
    return 'Die Nachricht kam gerade nicht an. Schreib bitte im Chat.';
  }
}

/// Sends a quick reply after declining: right away as a push through the
/// call, and as a message in the private chat of the two (the existing
/// messaging path). Either one is enough.
Future<CallReplyResult> deliverCallReply({
  required String callId,
  required String peerId,
  required String peerName,
  required String myName,
  required String text,
  required Future<void> Function(String callId, String text) push,
  required CallReplyChat chat,
}) async {
  final clean = cleanCallReply(text);
  if (clean == null) {
    return const CallReplyResult(pushed: false, stored: false);
  }
  var pushed = false;
  var stored = false;
  try {
    await push(callId, clean);
    pushed = true;
  } catch (_) {/* the chat may still work */}
  if (peerId.isNotEmpty) {
    try {
      final room = roomOfTwo(await chat.rooms(), peerId) ??
          await chat
              .create(roomNameForTwo(myName, peerName), 'materie', [peerId]);
      await chat.send(room.id, clean);
      stored = true;
    } catch (_) {/* the push may have worked */}
  }
  return CallReplyResult(pushed: pushed, stored: stored);
}
