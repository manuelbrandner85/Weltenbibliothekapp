// Shared tools of a live room over the LiveKit data channel: hand queue,
// research board, votes, checking a text together and reading together.
// Same pattern as CoWatchService: packets go to everyone, the sender's
// identity always comes from LiveKit, never from the packet.
//
// Late joiners: whoever owns something (a source, a vote, the reading) sends
// it again to a person who just joined. Nothing is stored on a server.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart' as lk;

import '../config/api_config.dart';
import 'admin_auth_service.dart';
import 'live_tools.dart';

/// What the leader can do; checked again by the worker.
enum LeadAction {
  mute('mute'),
  unmute('unmute'),
  kick('kick'),
  report('report'),
  turn('turn'),
  pictureSmall('picture_small'),
  pictureBig('picture_big');

  const LeadAction(this.wire);

  /// Name in the request to the worker.
  final String wire;
}

class LiveToolsService extends ChangeNotifier {
  LiveToolsService._();
  static final LiveToolsService instance = LiveToolsService._();

  /// For pictures and tests: a service that is not connected to a room.
  @visibleForTesting
  LiveToolsService.detached();

  lk.Room? _room;
  String? _localIdentity;
  String Function()? _token;
  bool _isAdmin = false;
  String _roomName = '';

  /// The live of a private room: the place in that room decides, not a team
  /// role and not who came first.
  bool get isPrivate => isPrivateLive(_roomName);

  String? get localIdentity => _localIdentity;
  bool get attached => _room != null;

  /// Admin or moderator by the local profile. Only decides which buttons
  /// show; the worker checks the role again with the HMAC proof.
  set isAdmin(bool v) => _isAdmin = v;
  bool get isAdmin => _isAdmin;

  final Map<String, LiveSource> _sources = {};
  final Map<String, LivePoll> _polls = {};
  LiveCheck? _check;
  LiveReading? _reading;
  String? _turn;

  /// Own votes: poll key -> answer, so they can be sent to newcomers.
  final Map<String, int> _myVotes = {};

  List<LiveSource> get sources => _sources.values.toList();
  List<LivePoll> get polls => _polls.values.toList();
  LiveCheck? get check => _check;
  LiveReading? get reading => _reading;

  /// Identity of the person who has the word, set by the leader.
  String? get turn => _turn;

  void attachRoom(
    lk.Room room,
    String identity, {
    required String Function() token,
    String roomName = '',
  }) {
    _room = room;
    _roomName = roomName;
    _localIdentity = identity;
    _token = token;
    _turn = turnFromMetadata(room.metadata);
    notifyListeners();
  }

  void detachRoom() {
    _room = null;
    _roomName = '';
    _localIdentity = null;
    _token = null;
    _sources.clear();
    _polls.clear();
    _myVotes.clear();
    _check = null;
    _reading = null;
    _turn = null;
    notifyListeners();
  }

  // ── People, leader, hands ────────────────────────────────────────────────

  /// Everybody in the room as the tools see them, own phone first.
  List<LivePerson> get people {
    final r = _room;
    if (r == null) return _previewPeople;
    final out = <LivePerson>[];
    final lp = r.localParticipant;
    if (lp != null) out.add(_person(lp));
    for (final p in r.remoteParticipants.values) {
      out.add(_person(p));
    }
    return out;
  }

  LivePerson _person(lk.Participant p) => LivePerson(
        identity: p.identity,
        name: p.name.isNotEmpty ? clipText(p.name, 60) : 'Mitglied',
        joinedAtMs: p.joinedAt.millisecondsSinceEpoch,
        handUp: p.attributes['handRaised'] == 'true',
        handAtMs: int.tryParse(p.attributes['handAt'] ?? ''),
        // Set by the server in the signed token; the server checks again.
        level: p.attributes['wbRole'] ?? '',
      );

  String? get leader => isPrivate ? privateLeader(people) : liveLeader(people);

  int _rankOf(String identity) {
    for (final p in people) {
      if (p.identity == identity) return privateRank(p.level);
    }
    return 0;
  }

  /// Leads this live. In a private room several people may.
  bool leads(String identity) =>
      isPrivate ? _rankOf(identity) >= 2 : identity == leader;

  /// Same rule for the services next to this one, with their own [leader].
  static bool leadsWith(String? leader, String? identity) =>
      identity != null &&
      (instance.isPrivate ? instance.leads(identity) : identity == leader);

  bool get isLeader {
    final me = _localIdentity;
    return me != null && leads(me);
  }

  /// May use the leading actions: leader of the room, or admin/moderator.
  bool get canLead => isLeader || (_isAdmin && !isPrivate);

  /// May make shown pictures small: the team, in a private room its leaders.
  bool get canShrinkPictures => isPrivate ? isLeader : _isAdmin;

  /// For previews and tests.
  @visibleForTesting
  void previewRoom(String roomName) => _roomName = roomName;

  List<LivePerson> get hands =>
      handQueue(people, DateTime.now().millisecondsSinceEpoch);

  String nameOf(String identity) {
    for (final p in people) {
      if (p.identity == identity) return p.name;
    }
    return 'Mitglied';
  }

  // ── Incoming ─────────────────────────────────────────────────────────────

  void onRoomMetadata(String? metadata) {
    final t = turnFromMetadata(metadata);
    if (t == _turn) return;
    _turn = t;
    notifyListeners();
  }

  /// A packet from someone else. [from] is set by LiveKit.
  void handleIncomingData(Map<dynamic, dynamic> data, lk.Participant? from) {
    if (from == null || from.identity.isEmpty) return;
    final by = from.identity;
    final byName = from.name.isNotEmpty ? clipText(from.name, 60) : 'Mitglied';
    try {
      if (_apply(data, by, byName)) notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('live_tools: dropped packet -> $e');
    }
  }

  /// Applies one packet. Also used for own actions. True if state changed.
  bool _apply(Map data, String by, String byName) {
    switch (data['kind']) {
      case 'source':
        final s = LiveSource.fromWire(data, by, byName);
        if (s == null) return false;
        final own = _sources.values.where((x) => x.byIdentity == by).length;
        if (!_sources.containsKey(s.key) &&
            (own >= maxSourcesPerPerson || _sources.length >= maxSources)) {
          return false;
        }
        _sources[s.key] = s;
        return true;
      case 'source_del':
        final id = cleanId(data['id']);
        if (id == null) return false;
        // Own sources, or everything when the leader tidies up.
        if (leads(by) && data['of'] is String) {
          return _sources.remove('${data['of']}|$id') != null;
        }
        return _sources.remove('$by|$id') != null;
      case 'poll':
        final p = LivePoll.fromWire(data, by, byName);
        if (p == null) return false;
        final old = _polls[p.key];
        if (old == null && _polls.length >= maxPolls) {
          // Make room: drop the oldest closed vote.
          final closed = _polls.values.where((x) => x.closed).toList();
          if (closed.isEmpty) return false;
          _polls.remove(closed.first.key);
        }
        if (old != null) p.votes.addAll(old.votes);
        _polls[p.key] = p;
        return true;
      case 'poll_del':
        final id = cleanId(data['id']);
        return id != null && _polls.remove('$by|$id') != null;
      case 'vote':
        final owner = data['owner'];
        final id = cleanId(data['poll']);
        final option = data['option'];
        if (owner is! String || id == null || option is! int) return false;
        final p = _polls['$owner|$id'];
        if (p == null || p.closed) return false;
        if (option < 0 || option >= p.options.length) return false;
        if (p.votes[by] == option) return false;
        p.votes[by] = option;
        return true;
      case 'check':
        final c = LiveCheck.fromWire(data, by, byName);
        if (c == null) return false;
        _check = c;
        return true;
      case 'check_clear':
        final c = _check;
        if (c == null || (c.byIdentity != by && !leads(by))) return false;
        _check = null;
        return true;
      case 'reading':
        final r = LiveReading.fromWire(data, by, byName);
        if (r == null) return false;
        final cur = _reading;
        // One reader at a time; the leader may take over.
        if (cur != null && cur.byIdentity != by && !leads(by)) return false;
        _reading = r;
        return true;
      case 'reading_stop':
        final cur = _reading;
        if (cur == null || (cur.byIdentity != by && !leads(by))) {
          return false;
        }
        _reading = null;
        return true;
    }
    return false;
  }

  /// Someone joined: send them what this phone owns.
  void onParticipantJoined(String identity) {
    final me = _localIdentity;
    if (me == null || identity.isEmpty) return;
    final to = [identity];
    for (final s in _sources.values.where((s) => s.byIdentity == me)) {
      _send(s.toWire(), to: to);
    }
    for (final p in _polls.values.where((p) => p.byIdentity == me)) {
      _send(p.toWire(), to: to);
    }
    // Votes after the polls, so the poll is there when the vote arrives.
    Timer(const Duration(milliseconds: 800), () {
      _myVotes.forEach((key, option) {
        final i = key.indexOf('|');
        _send({
          'type': liveToolType,
          'kind': 'vote',
          'owner': key.substring(0, i),
          'poll': key.substring(i + 1),
          'option': option,
        }, to: to);
      });
    });
    final c = _check;
    if (c != null && c.byIdentity == me) _send(c.toWire(), to: to);
    final r = _reading;
    if (r != null && r.byIdentity == me) _send(r.toWire(), to: to);
  }

  /// Someone left: what they shared leaves with them (nobody can renew it).
  void onParticipantLeft(String identity) {
    var changed = false;
    _sources.removeWhere((_, s) {
      final gone = s.byIdentity == identity;
      changed |= gone;
      return gone;
    });
    _polls.removeWhere((_, p) {
      final gone = p.byIdentity == identity;
      changed |= gone;
      return gone;
    });
    if (_check?.byIdentity == identity) {
      _check = null;
      changed = true;
    }
    if (_reading?.byIdentity == identity) {
      _reading = null;
      changed = true;
    }
    // The hand queue and the leader change too.
    if (changed || _room != null) notifyListeners();
  }

  // ── Own actions ──────────────────────────────────────────────────────────

  final _rnd = Random();
  String _newId() => List.generate(
      10, (_) => 'abcdefghijkmnpqrstuvwxyz23456789'[_rnd.nextInt(32)]).join();

  /// Null when it worked, else a message for the person.
  String? addSource(String title, String url) {
    final me = _localIdentity;
    if (me == null) return 'Du bist gerade nicht im Live.';
    final link = safeLink(url);
    if (link == null) {
      return 'Bitte einen vollständigen Link mit https:// eingeben.';
    }
    final t = clipText(title, maxSourceTitle);
    if (t.isEmpty) return 'Bitte einen Titel eingeben.';
    final wire = {
      'type': liveToolType,
      'kind': 'source',
      'id': _newId(),
      'title': t,
      'url': link,
      // Older app versions drop a source without this field.
      'strength': 'offen',
    };
    if (!_apply(wire, me, 'Du')) {
      return 'Die Tafel ist voll. Nimm erst eine eigene Quelle heraus.';
    }
    _send(wire);
    notifyListeners();
    return null;
  }

  void removeSource(LiveSource s) {
    final me = _localIdentity;
    if (me == null) return;
    final wire = {
      'type': liveToolType,
      'kind': 'source_del',
      'id': s.id,
      if (s.byIdentity != me) 'of': s.byIdentity,
    };
    if (_apply(wire, me, 'Du')) {
      _send(wire);
      notifyListeners();
    }
  }

  String? startPoll(String question, List<String> options) {
    final me = _localIdentity;
    if (me == null) return 'Du bist gerade nicht im Live.';
    final wire = {
      'type': liveToolType,
      'kind': 'poll',
      'id': _newId(),
      'q': clipText(question, maxPollQuestion),
      'options': [
        for (final o in options) clipText(o, maxPollOption),
      ].where((o) => o.isNotEmpty).take(4).toList(),
      'closed': false,
    };
    if ((wire['q'] as String).isEmpty) return 'Bitte eine Frage eingeben.';
    if ((wire['options'] as List).length < 2) {
      return 'Bitte mindestens zwei Antworten eingeben.';
    }
    if (!_apply(wire, me, 'Du')) {
      return 'Es laufen schon $maxPolls Abstimmungen. Beende erst eine.';
    }
    _send(wire);
    notifyListeners();
    return null;
  }

  void vote(LivePoll p, int option) {
    final me = _localIdentity;
    if (me == null) return;
    final wire = {
      'type': liveToolType,
      'kind': 'vote',
      'owner': p.byIdentity,
      'poll': p.id,
      'option': option,
    };
    if (_apply(wire, me, 'Du')) {
      _myVotes[p.key] = option;
      _send(wire);
      notifyListeners();
    }
  }

  int? myVote(LivePoll p) => _myVotes[p.key];

  void closePoll(LivePoll p) {
    final me = _localIdentity;
    if (me == null || p.byIdentity != me || p.closed) return;
    p.closed = true;
    _send(p.toWire());
    notifyListeners();
  }

  void removePoll(LivePoll p) {
    final me = _localIdentity;
    if (me == null || p.byIdentity != me) return;
    _polls.remove(p.key);
    _send({'type': liveToolType, 'kind': 'poll_del', 'id': p.id});
    notifyListeners();
  }

  /// Shares a text to check. [ai] is the raw AI second look, may be empty.
  String? shareCheck(String text, {List<dynamic> ai = const []}) {
    final me = _localIdentity;
    if (me == null) return 'Du bist gerade nicht im Live.';
    final t = clipText(text, maxCheckText);
    if (t.length < 10) return 'Der Text ist zu kurz.';
    final c =
        LiveCheck(id: _newId(), text: t, byIdentity: me, byName: 'Du', ai: ai);
    _check = c;
    _send(c.toWire());
    notifyListeners();
    return null;
  }

  void clearCheck() {
    final me = _localIdentity;
    final c = _check;
    if (me == null || c == null) return;
    if (c.byIdentity != me && !isLeader) return;
    _check = null;
    _send({'type': liveToolType, 'kind': 'check_clear'});
    notifyListeners();
  }

  /// Starts or moves the reading. Only the reader (or the leader) may.
  bool readAt(String lehreId, int chapter, int paragraph) {
    final me = _localIdentity;
    if (me == null) return false;
    final cur = _reading;
    if (cur != null && cur.byIdentity != me && !isLeader) return false;
    final r = LiveReading(
        lehreId: lehreId,
        chapter: chapter,
        paragraph: paragraph,
        byIdentity: me,
        byName: 'Du');
    _reading = r;
    _send(r.toWire());
    notifyListeners();
    return true;
  }

  bool get isReader =>
      _reading != null && _reading!.byIdentity == _localIdentity;

  void stopReading() {
    final me = _localIdentity;
    final cur = _reading;
    if (me == null || cur == null) return;
    if (cur.byIdentity != me && !isLeader) return;
    _reading = null;
    _send({'type': liveToolType, 'kind': 'reading_stop'});
    notifyListeners();
  }

  // ── Leading (server checked) ─────────────────────────────────────────────

  /// Null when it worked, else a message for the person.
  Future<String?> lead(LeadAction action, String identity,
      {String reason = '', http.Client? client}) async {
    final token = _token?.call() ?? '';
    if (token.isEmpty) return 'Du bist gerade nicht im Live.';
    final c = client ?? http.Client();
    try {
      final admin = _isAdmin
          ? await AdminAuthService.instance.headers()
          : const <String, String>{};
      final res = await c
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/livekit/lead'),
            headers: {
              'Content-Type': 'application/json',
              ...admin,
            },
            body: jsonEncode({
              'token': token,
              'action': action.wire,
              'identity': identity,
              if (reason.isNotEmpty) 'reason': clipText(reason, maxReason),
            }),
          )
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        if (action == LeadAction.turn) onRoomMetadataLocal(identity);
        return null;
      }
      try {
        final body = jsonDecode(utf8.decode(res.bodyBytes));
        if (body is Map && body['error'] is String) {
          return clipText(body['error'], 200);
        }
      } catch (_) {/* below */}
      return 'Das hat nicht geklappt. Bitte noch einmal.';
    } catch (_) {
      return 'Keine Verbindung zum Server. Bitte noch einmal.';
    } finally {
      if (client == null) c.close();
    }
  }

  /// Shows the new turn at once; the room metadata event confirms it.
  void onRoomMetadataLocal(String identity) {
    _turn = identity.isEmpty ? null : identity;
    notifyListeners();
  }

  // ── Sending ──────────────────────────────────────────────────────────────

  void _send(Map<String, Object> payload, {List<String>? to}) {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    final bytes = utf8.encode(jsonEncode(payload));
    // LiveKit drops reliable packets above about 15 kB.
    if (bytes.length > 14000) return;
    lp
        .publishData(bytes, reliable: true, destinationIdentities: to)
        .catchError((Object e) {
      if (kDebugMode) debugPrint('live_tools: send failed -> $e');
    });
  }

  // ── Preview (pictures in test_shots) ─────────────────────────────────────

  List<LivePerson> _previewPeople = const [];

  /// Fills the service with sample data for a picture of the panels.
  @visibleForTesting
  void preview({
    required List<LivePerson> people,
    required String me,
    List<Map<String, Object>> packets = const [],
    String? turn,
  }) {
    _previewPeople = people;
    _localIdentity = me;
    for (final p in packets) {
      final from = p['_from'] as String? ?? me;
      _apply(p, from, from == me ? 'Du' : nameOf(from));
    }
    _turn = turn;
    notifyListeners();
  }

  /// Sample vote for pictures: [option] chosen by [who].
  @visibleForTesting
  void previewVote(String who, String pollOwner, String pollId, int option) {
    _apply({
      'kind': 'vote',
      'owner': pollOwner,
      'poll': pollId,
      'option': option,
    }, who, nameOf(who));
  }
}
