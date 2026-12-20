// Stage tools of a live room: talk show and event mode, topic, guests on
// the stage, thank-you gestures, sending everybody to another world, a fact
// check on the stage, guided tours, a shared whiteboard, moments for the
// replay, recording and streaming out.
//
// The stage itself (mode, topic, guests) is room metadata written by the
// worker after it checked the leader; every phone only reads it. The other
// parts go over the LiveKit data channel with the same rules as the other
// live tools: the sender's identity comes from LiveKit, leader-only parts
// are checked on every phone, and whoever owns something sends it again to
// people who join late.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart' as lk;

import '../config/api_config.dart';
import 'admin_auth_service.dart';
import 'live_stage.dart';
import 'live_tools.dart' show clipText, safeLink;
import 'live_tools_service.dart';

/// A thanks shown on the stage for a few seconds.
class StageThanks {
  const StageThanks(this.fromName, this.toName, this.gesture, this.atMs);
  final String fromName;
  final String toName;
  final ThanksGesture gesture;
  final int atMs;
}

/// A fact check the leader shows to everybody.
class StageFact {
  const StageFact({
    required this.claim,
    required this.summary,
    this.publisher = '',
    this.verdict = '',
    this.url,
  });

  final String claim;

  /// For example "2 Prüfungen widersprechen, 1 stützt die Aussage".
  final String summary;
  final String publisher;
  final String verdict;
  final String? url;

  Map<String, Object> toWire() => {
        'kind': 'fact',
        'claim': claim,
        'summary': summary,
        'publisher': publisher,
        'verdict': verdict,
        if (url != null) 'url': url!,
      };

  static StageFact? fromWire(Map data) {
    final claim = clipText(data['claim'], 200);
    final summary = clipText(data['summary'], 200);
    if (claim.isEmpty || summary.isEmpty) return null;
    return StageFact(
      claim: claim,
      summary: summary,
      publisher: clipText(data['publisher'], 80),
      verdict: clipText(data['verdict'], 80),
      url: safeLink(data['url']),
    );
  }
}

/// Where the tour of the room stands.
class StageTour {
  const StageTour(this.tour, this.index);
  final String tour;
  final int index;
}

class LiveStageService extends ChangeNotifier {
  LiveStageService._();
  static final LiveStageService instance = LiveStageService._();

  @visibleForTesting
  LiveStageService.detached();

  lk.Room? _room;
  String? _me;
  String _world = '';
  String Function()? _token;

  /// Admin or moderator by the local profile; the worker checks again.
  bool isAdmin = false;

  String? Function() leaderOf = () => LiveToolsService.instance.leader;
  String Function(String identity) nameOf =
      (id) => LiveToolsService.instance.nameOf(id);

  LiveStage _stage = const LiveStage();
  final Map<String, int> _thanksFor = {};
  final Map<String, int> _lastThanksBy = {};
  final List<StageThanks> _recentThanks = [];
  String? _forward;
  String? _forwardBy;
  StageFact? _fact;
  StageTour? _tour;
  final List<BoardStroke> _strokes = [];
  bool _boardOpen = false;
  final List<String> _moments = [];
  bool? _egressReady;
  String? _recordingId;
  String? _streamId;
  bool _busy = false;

  LiveStage get stage => _stage;
  String? get localIdentity => _me;
  String get world => _world;
  bool get attached => _room != null;
  bool get isLeader => LiveToolsService.leadsWith(leaderOf(), _me);
  bool get canLead => isLeader || isAdmin;
  bool get busy => _busy;

  /// May this phone speak now? Team members are allowed by the server.
  bool get maySpeak => isAdmin || mayDraw;

  /// Drawing follows the stage rule exactly, so every phone keeps the line.
  bool get mayDraw => _allowed(_me);
  bool isGuest(String identity) => _stage.guests.contains(identity);
  bool maySpeakFor(String identity) => _allowed(identity);

  /// Open round, guest on the stage, or somebody who leads this live.
  bool _allowed(String? identity) => _stage.maySpeak(identity, leaderOf(),
      staff: LiveToolsService.leadsWith(leaderOf(), identity));

  /// Message for the microphone button when this phone may not speak.
  String? get micBlockedReason => maySpeak
      ? null
      : 'Gerade sprechen nur die Gäste auf der Bühne. Heb die Hand, '
          'dann kann dich die Leitung auf die Bühne holen.';

  int thanksFor(String identity) => _thanksFor[identity] ?? 0;
  List<StageThanks> get recentThanks => List.unmodifiable(_recentThanks);
  String? get forward => _forward;
  String get forwardByName => _forwardBy == null ? '' : nameOf(_forwardBy!);
  StageFact? get fact => _fact;
  StageTour? get tour => _tour;
  List<BoardStroke> get strokes => List.unmodifiable(_strokes);
  bool get boardOpen => _boardOpen;
  List<String> get moments => List.unmodifiable(_moments);

  /// Null until asked; false while the egress runner is not set up.
  bool? get egressReady => _egressReady;
  bool get recording => _recordingId != null;
  bool get streaming => _streamId != null;

  void attachRoom(
    lk.Room room,
    String identity,
    String world, {
    required String Function() token,
  }) {
    _room = room;
    _me = identity;
    _world = world;
    _token = token;
    _stage = LiveStage.fromMetadata(room.metadata);
    notifyListeners();
    unawaited(loadEgressStatus());
  }

  void detachRoom() {
    _room = null;
    _me = null;
    _token = null;
    _stage = const LiveStage();
    _thanksFor.clear();
    _lastThanksBy.clear();
    _recentThanks.clear();
    _forward = null;
    _forwardBy = null;
    _fact = null;
    _tour = null;
    _strokes.clear();
    _boardOpen = false;
    _moments.clear();
    _recordingId = null;
    _streamId = null;
    notifyListeners();
  }

  // ── Room metadata (server written) ───────────────────────────────────────

  void onRoomMetadata(String? metadata) {
    _stage = LiveStage.fromMetadata(metadata);
    notifyListeners();
  }

  // ── Incoming packets ─────────────────────────────────────────────────────

  void handleIncomingData(Map<dynamic, dynamic> data, lk.Participant? from) {
    if (from == null || from.identity.isEmpty) return;
    try {
      if (_apply(data, from.identity, DateTime.now().millisecondsSinceEpoch)) {
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('live_stage: dropped packet -> $e');
    }
  }

  bool _apply(Map data, String by, int nowMs) {
    final fromLeader = LiveToolsService.leadsWith(leaderOf(), by);
    switch (data['kind']) {
      case 'thanks':
        final g = thanksById(data['gesture']);
        final to = data['to'];
        if (g == null || to is! String || to.isEmpty || to == by) return false;
        final last = _lastThanksBy[by];
        if (last != null && nowMs - last < thanksGapMs) return false;
        _lastThanksBy[by] = nowMs;
        _thanksFor[to] = (_thanksFor[to] ?? 0) + 1;
        _recentThanks.add(StageThanks(nameOf(by), nameOf(to), g, nowMs));
        _recentThanks.removeWhere((t) => nowMs - t.atMs > 6000);
        if (_recentThanks.length > 3) _recentThanks.removeAt(0);
        return true;
      case 'forward':
        if (!fromLeader) return false;
        final w = forwardWorld(data['world'], _world);
        if (w == null) return false;
        _forward = w;
        _forwardBy = by;
        return true;
      case 'forward_clear':
        if (!fromLeader || _forward == null) return false;
        _forward = null;
        return true;
      case 'fact':
        if (!fromLeader) return false;
        final f = StageFact.fromWire(data);
        if (f == null) return false;
        _fact = f;
        return true;
      case 'fact_clear':
        if (!fromLeader || _fact == null) return false;
        _fact = null;
        return true;
      case 'tour':
        if (!fromLeader) return false;
        final t = tourById(data['tour']);
        if (t == null) return false;
        final i = tourIndex(t.id, data['index']);
        if (i == null) return false;
        _tour = StageTour(t.id, i);
        return true;
      case 'tour_stop':
        if (!fromLeader || _tour == null) return false;
        _tour = null;
        return true;
      case 'board':
        if (!fromLeader) return false;
        _boardOpen = data['open'] == true;
        return true;
      case 'stroke':
        // Drawing is for the people who may speak.
        if (!_allowed(by)) return false;
        final s = BoardStroke.fromWire(data, by);
        if (s == null) return false;
        if (_strokes.any((x) => x.id == s.id && x.by == by)) return false;
        _strokes.add(s);
        if (_strokes.length > maxStrokes) _strokes.removeAt(0);
        return true;
      case 'board_clear':
        if (!fromLeader) return false;
        _strokes.clear();
        return true;
      case 'undo':
        final id = data['id'];
        final before = _strokes.length;
        _strokes.removeWhere((x) => x.by == by && x.id == id);
        return _strokes.length != before;
    }
    return false;
  }

  /// Late joiners get what the leader shows and the drawings of this phone.
  void onParticipantJoined(String identity) {
    if (_me == null || identity.isEmpty) return;
    final to = [identity];
    if (isLeader) {
      if (_forward != null)
        _send({'kind': 'forward', 'world': _forward!}, to: to);
      if (_fact != null) _send(_fact!.toWire(), to: to);
      final t = _tour;
      if (t != null)
        _send({'kind': 'tour', 'tour': t.tour, 'index': t.index}, to: to);
      if (_boardOpen) _send({'kind': 'board', 'open': true}, to: to);
    }
    for (final s in _strokes.where((s) => s.by == _me)) {
      _send(s.toWire(), to: to);
    }
  }

  void onParticipantLeft(String identity) {
    _lastThanksBy.remove(identity);
  }

  // ── Own actions over the data channel ────────────────────────────────────

  /// Null when it worked, else a message.
  String? sendThanks(String to, ThanksGesture g) {
    final me = _me;
    if (me == null) return 'Du bist gerade nicht im Live.';
    if (to == me) return 'Danke an dich selbst geht nicht.';
    final now = DateTime.now().millisecondsSinceEpoch;
    final wire = <String, Object>{'kind': 'thanks', 'to': to, 'gesture': g.id};
    if (!_apply(wire, me, now)) return 'Einen Moment, dann wieder.';
    _send(wire);
    notifyListeners();
    return null;
  }

  String? _leaderSend(Map<String, Object> wire) {
    final me = _me;
    if (me == null) return 'Du bist gerade nicht im Live.';
    if (!isLeader) return 'Das kann nur, wer das Live leitet.';
    if (!_apply(wire, me, DateTime.now().millisecondsSinceEpoch)) {
      return 'Das ließ sich nicht senden.';
    }
    _send(wire);
    notifyListeners();
    return null;
  }

  String? forwardTo(String world) =>
      _leaderSend({'kind': 'forward', 'world': world});
  String? clearForward() => _leaderSend({'kind': 'forward_clear'});
  void dismissForward() {
    _forward = null;
    notifyListeners();
  }

  String? showFact(StageFact f) => _leaderSend(f.toWire());
  String? clearFact() => _leaderSend({'kind': 'fact_clear'});

  String? showTour(String tour, int index) =>
      _leaderSend({'kind': 'tour', 'tour': tour, 'index': index});
  String? stopTour() => _leaderSend({'kind': 'tour_stop'});

  String? setBoard(bool open) => _leaderSend({'kind': 'board', 'open': open});
  String? clearBoard() => _leaderSend({'kind': 'board_clear'});

  int _strokeNo = 0;

  /// Sends a finished line. Null when it worked, else a message.
  String? addStroke(List<double> points, int color, double width) {
    final me = _me;
    if (me == null) return 'Du bist gerade nicht im Live.';
    if (!mayDraw) {
      return 'Zeichnen dürfen gerade nur die Leute auf der Bühne.';
    }
    final pts = thinPoints(points);
    if (pts.length < 4) return null;
    _strokeNo++;
    final s = BoardStroke(
      id: 's${DateTime.now().millisecondsSinceEpoch % 100000000}$_strokeNo',
      by: me,
      color: color,
      width: width,
      points: [for (final v in pts) v.clamp(0.0, 1.0).toDouble()],
    );
    final wire = s.toWire();
    final again = BoardStroke.fromWire(wire, me);
    if (again == null) return 'Diese Linie ließ sich nicht senden.';
    _strokes.add(again);
    if (_strokes.length > maxStrokes) _strokes.removeAt(0);
    _send(wire);
    notifyListeners();
    return null;
  }

  void undoStroke() {
    final me = _me;
    if (me == null) return;
    for (var i = _strokes.length - 1; i >= 0; i--) {
      if (_strokes[i].by == me) {
        final id = _strokes[i].id;
        _strokes.removeAt(i);
        _send({'kind': 'undo', 'id': id});
        notifyListeners();
        return;
      }
    }
  }

  // ── Server actions (checked by the worker) ───────────────────────────────

  Future<String?> setMode(String mode) => _stageChange({'mode': mode});
  Future<String?> setTopic(String topic) =>
      _stageChange({'topic': clipText(topic, maxStageTopic)});
  Future<String?> addGuest(String identity) {
    if (_stage.guests.length >= maxStageGuests &&
        !_stage.guests.contains(identity)) {
      return Future.value('Auf der Bühne ist Platz für $maxStageGuests Gäste.');
    }
    return _stageChange({'addGuest': identity});
  }

  Future<String?> removeGuest(String identity) =>
      _stageChange({'removeGuest': identity});

  Future<String?> _stageChange(Map<String, Object> patch) async {
    final r = await _post('/api/livekit/lead', {
      'action': 'stage',
      'stage': patch,
    });
    if (r.error != null) return r.error;
    final s = r.body['stage'];
    if (s is Map) {
      // Show the change at once; the metadata event confirms it.
      _stage = LiveStage.fromMetadata(jsonEncode(s));
      notifyListeners();
    }
    final failed = r.body['failed'];
    if (failed is int && failed > 0) {
      return 'Die Bühne ist gesetzt, bei $failed Leuten hat das Umstellen '
          'nicht geklappt.';
    }
    return null;
  }

  /// Marks a moment for the replay. Null when it worked.
  Future<String?> markMoment(String label) async {
    final clean = clipText(label, maxMomentLabel);
    if (clean.isEmpty) return 'Bitte gib dem Moment einen kurzen Namen.';
    final r = await _post('/api/livekit/moment', {'label': clean});
    if (r.error != null) return r.error;
    _moments.add(clean);
    notifyListeners();
    return null;
  }

  Future<void> loadEgressStatus({http.Client? client}) async {
    final c = client ?? http.Client();
    try {
      final res = await c
          .get(Uri.parse('${ApiConfig.workerUrl}/api/livekit/egress/status'))
          .timeout(const Duration(seconds: 8));
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      _egressReady =
          res.statusCode == 200 && body is Map && body['ready'] == true;
    } catch (_) {
      _egressReady = false;
    } finally {
      if (client == null) c.close();
    }
    notifyListeners();
  }

  Future<String?> startRecording() async {
    if (_recordingId != null) return null;
    final r = await _post('/api/livekit/recording/start', const {});
    if (r.error != null) return r.error;
    final id = r.body['egressId'];
    if (id is! String || id.isEmpty)
      return 'Die Aufnahme ließ sich nicht starten.';
    _recordingId = id;
    notifyListeners();
    return null;
  }

  Future<String?> stopRecording() async {
    final id = _recordingId;
    if (id == null) return null;
    final r = await _post('/api/livekit/recording/stop', {'egressId': id});
    if (r.error != null) return r.error;
    _recordingId = null;
    notifyListeners();
    return null;
  }

  /// Sends the room to an outside live server, for example TikTok LIVE.
  /// The key goes to our server once and is not kept on this phone.
  Future<String?> startStream(String serverUrl, String streamKey) async {
    if (_streamId != null) return null;
    final r = await _post('/api/livekit/stream/start', {
      'serverUrl': serverUrl.trim(),
      'streamKey': streamKey.trim(),
    });
    if (r.error != null) return r.error;
    final id = r.body['egressId'];
    if (id is! String || id.isEmpty)
      return 'Das Mitsenden ließ sich nicht starten.';
    _streamId = id;
    notifyListeners();
    return null;
  }

  Future<String?> stopStream() async {
    final id = _streamId;
    if (id == null) return null;
    final r = await _post('/api/livekit/stream/stop', {'egressId': id});
    if (r.error != null) return r.error;
    _streamId = null;
    notifyListeners();
    return null;
  }

  @visibleForTesting
  http.Client? httpClient;

  Future<_Reply> _post(String path, Map<String, Object> body) async {
    final token = _token?.call() ?? '';
    if (token.isEmpty)
      return const _Reply.fail('Du bist gerade nicht im Live.');
    if (_busy) return const _Reply.fail('Einen Moment, das Letzte läuft noch.');
    _busy = true;
    notifyListeners();
    final c = httpClient ?? http.Client();
    try {
      final admin = isAdmin
          ? await AdminAuthService.instance.headers()
          : const <String, String>{};
      final res = await c
          .post(
            Uri.parse('${ApiConfig.workerUrl}$path'),
            headers: {'Content-Type': 'application/json', ...admin},
            body: jsonEncode({'token': token, ...body}),
          )
          .timeout(const Duration(seconds: 15));
      Object? decoded;
      try {
        decoded = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        decoded = null;
      }
      final map = decoded is Map ? decoded : const {};
      if (res.statusCode == 200) return _Reply.ok(map);
      final err = map['error'];
      return _Reply.fail(err is String && err.isNotEmpty
          ? clipText(err, 200)
          : 'Das hat nicht geklappt. Bitte noch einmal.');
    } catch (_) {
      return const _Reply.fail(
          'Keine Verbindung zum Server. Bitte noch einmal.');
    } finally {
      if (httpClient == null) c.close();
      _busy = false;
      notifyListeners();
    }
  }

  void _send(Map<String, Object> payload, {List<String>? to}) {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    final bytes = utf8.encode(jsonEncode({'type': liveStageType, ...payload}));
    // LiveKit drops reliable packets above about 15 kB.
    if (bytes.length > 14000) return;
    lp
        .publishData(bytes, reliable: true, destinationIdentities: to)
        .catchError((Object e) {
      if (kDebugMode) debugPrint('live_stage: send failed -> $e');
    });
  }

  // ── Tests and pictures ───────────────────────────────────────────────────

  @visibleForTesting
  bool applyForTest(Map data, String by, {int? nowMs}) =>
      _apply(data, by, nowMs ?? DateTime.now().millisecondsSinceEpoch);

  @visibleForTesting
  void previewAs(String me, String world,
      {String? metadata, String Function()? token}) {
    _me = me;
    _world = world;
    _token = token;
    _stage = LiveStage.fromMetadata(metadata);
  }

  @visibleForTesting
  void previewEgress(bool ready) => _egressReady = ready;
}

class _Reply {
  const _Reply.ok(this.body) : error = null;
  const _Reply.fail(String this.error) : body = const {};
  final Map body;
  final String? error;
}
