// Community parts of a live room: a shared goal everyone fills with hearts,
// loyalty levels per world and a leaderboard of taking part. No money, no
// gifts: everything here is earned by being there and joining in.
//
// The goal is set by the room leader (checked on every phone, like the show
// tools). Loyalty minutes are kept on this phone per world; the level a phone
// tells the room is only a badge and unlocks nothing.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:shared_preferences/shared_preferences.dart';

import 'live_tools.dart' show clipText;
import 'live_tools_service.dart';

const liveCommunityType = 'livecommunity';
const maxGoalText = 80;
const goalTargets = [50, 100, 250, 500];

/// Points for taking part (one live).
const pointsQuestion = 2;
const pointsQuizAnswer = 1;
const pointsQuizRight = 3;
const pointsReaction = 1;
const maxReactionPoints = 20;

/// Asking, withdrawing and asking again earns nothing extra.
const maxQuestionPoints = 6;

class LoyaltyLevel {
  const LoyaltyLevel(this.rank, this.name, this.minutes);
  final int rank;
  final String name;

  /// Minutes in lives of this world needed for the level.
  final int minutes;
}

const loyaltyLevels = [
  LoyaltyLevel(0, 'Neu dabei', 0),
  LoyaltyLevel(1, 'Gast', 10),
  LoyaltyLevel(2, 'Stammgast', 60),
  LoyaltyLevel(3, 'Kenner', 300),
  LoyaltyLevel(4, 'Hüter der Welt', 1000),
];

LoyaltyLevel loyaltyFor(int minutes) {
  var best = loyaltyLevels.first;
  for (final l in loyaltyLevels) {
    if (minutes >= l.minutes) best = l;
  }
  return best;
}

/// Next level and the minutes still missing, or null at the top.
LoyaltyLevel? nextLoyalty(int minutes) {
  for (final l in loyaltyLevels) {
    if (minutes < l.minutes) return l;
  }
  return null;
}

class LiveGoal {
  LiveGoal({required this.text, required this.target, this.done = 0});
  final String text;
  final int target;
  int done;

  bool get reached => done >= target;
  double get share => target <= 0 ? 0 : (done / target).clamp(0, 1).toDouble();
}

class LiveCommunityService extends ChangeNotifier {
  LiveCommunityService._();
  static final LiveCommunityService instance = LiveCommunityService._();

  @visibleForTesting
  LiveCommunityService.detached();

  lk.Room? _room;
  String? _me;
  String _world = '';
  DateTime? _since;
  int _minutesBefore = 0;

  String? Function() leaderOf = () => LiveToolsService.instance.leader;

  LiveGoal? _goal;
  final Map<String, int> _points = {};
  final Map<String, int> _reactionPoints = {};
  final Map<String, int> _questionPoints = {};
  final Map<String, int> _levels = {};
  bool _goalCheered = false;

  String? get localIdentity => _me;
  bool get isLeader => LiveToolsService.leadsWith(leaderOf(), _me);
  LiveGoal? get goal => _goal;

  /// True once, right after the goal was reached (for a small thank-you).
  bool get goalJustReached => _goal != null && _goal!.reached && !_goalCheered;
  void cheerSeen() {
    _goalCheered = true;
    notifyListeners();
  }

  /// Minutes in lives of this world, including the running one.
  int get myMinutes {
    final s = _since;
    final now = s == null ? 0 : DateTime.now().difference(s).inMinutes;
    return _minutesBefore + now;
  }

  LoyaltyLevel get myLevel => loyaltyFor(myMinutes);

  /// Level a person told the room (badge only).
  int levelOf(String identity) =>
      identity == _me ? myLevel.rank : (_levels[identity] ?? 0);

  /// Taking part, best first: (identity, points).
  List<MapEntry<String, int>> get leaderboard =>
      _points.entries.where((e) => e.value > 0).toList()
        ..sort((a, b) {
          final c = b.value.compareTo(a.value);
          return c != 0 ? c : a.key.compareTo(b.key);
        });

  static String _key(String world) => 'live_minutes_$world';

  Future<void> attachRoom(lk.Room room, String identity, String world) async {
    _room = room;
    _me = identity;
    _world = world;
    _since = DateTime.now();
    try {
      final p = await SharedPreferences.getInstance();
      _minutesBefore = p.getInt(_key(world)) ?? 0;
    } catch (_) {
      _minutesBefore = 0;
    }
    _sendLevel();
    notifyListeners();
  }

  Future<void> detachRoom() async {
    final s = _since;
    final world = _world;
    final total = myMinutes;
    _room = null;
    _me = null;
    _since = null;
    _goal = null;
    _goalCheered = false;
    _points.clear();
    _reactionPoints.clear();
    _questionPoints.clear();
    _levels.clear();
    notifyListeners();
    if (s == null || world.isEmpty) return;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setInt(_key(world), total);
    } catch (_) {
      // Loyalty minutes are a nice extra; losing one session is fine.
    }
  }

  // ── Taking part (fed by the call service and the show tools) ─────────────

  void _add(String identity, int pts) {
    if (identity.isEmpty) return;
    _points[identity] = (_points[identity] ?? 0) + pts;
  }

  /// A heart or other reaction, from anyone including this phone.
  void noteReaction(String identity) {
    final used = _reactionPoints[identity] ?? 0;
    if (used < maxReactionPoints) {
      _reactionPoints[identity] = used + pointsReaction;
      _add(identity, pointsReaction);
    }
    final g = _goal;
    if (g != null && !g.reached) g.done++;
    notifyListeners();
  }

  void noteQuestion(String identity) {
    final used = _questionPoints[identity] ?? 0;
    if (used >= maxQuestionPoints) return;
    _questionPoints[identity] = used + pointsQuestion;
    _add(identity, pointsQuestion);
    notifyListeners();
  }

  void noteQuizAnswer(String identity, {required bool right}) {
    _add(identity, right ? pointsQuizRight : pointsQuizAnswer);
    notifyListeners();
  }

  // ── Incoming ─────────────────────────────────────────────────────────────

  void handleIncomingData(Map<dynamic, dynamic> data, lk.Participant? from) {
    if (from == null || from.identity.isEmpty) return;
    try {
      if (_apply(data, from.identity)) notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('live_community: dropped packet -> $e');
    }
  }

  bool _apply(Map data, String by) {
    switch (data['kind']) {
      case 'goal':
        if (!LiveToolsService.leadsWith(leaderOf(), by)) return false;
        final t = data['target'];
        final text = clipText(data['text'], maxGoalText);
        if (t is! int || t < 1 || t > 10000) return false;
        final done = data['done'];
        _goal = LiveGoal(
          text: text.isEmpty ? 'Gemeinsam $t Herzen' : text,
          target: t,
          done: done is int && done >= 0 ? done.clamp(0, t) : 0,
        );
        _goalCheered = false;
        return true;
      case 'goal_clear':
        if (!LiveToolsService.leadsWith(leaderOf(), by) || _goal == null) {
          return false;
        }
        _goal = null;
        return true;
      case 'level':
        final r = data['rank'];
        if (r is! int || r < 0 || r >= loyaltyLevels.length) return false;
        _levels[by] = r;
        return true;
    }
    return false;
  }

  void onParticipantJoined(String identity) {
    if (_me == null || identity.isEmpty) return;
    _sendLevel(to: [identity]);
    final g = _goal;
    if (isLeader && g != null) {
      _send({
        'type': liveCommunityType,
        'kind': 'goal',
        'text': g.text,
        'target': g.target,
        'done': g.done,
      }, to: [
        identity
      ]);
    }
  }

  void onParticipantLeft(String identity) {
    _levels.remove(identity);
  }

  // ── Own actions ──────────────────────────────────────────────────────────

  /// Null when it worked, else a message for the person.
  String? setGoal(String text, int target) {
    final me = _me;
    if (me == null || !isLeader) {
      return 'Nur wer das Live leitet, kann ein Ziel setzen.';
    }
    final wire = <String, Object>{
      'type': liveCommunityType,
      'kind': 'goal',
      'text': clipText(text, maxGoalText),
      'target': target,
      'done': 0,
    };
    if (!_apply(wire, me)) return 'Das Ziel ließ sich nicht setzen.';
    _send(wire);
    notifyListeners();
    return null;
  }

  void clearGoal() {
    final me = _me;
    if (me == null) return;
    final wire = <String, Object>{
      'type': liveCommunityType,
      'kind': 'goal_clear'
    };
    if (_apply(wire, me)) {
      _send(wire);
      notifyListeners();
    }
  }

  void _sendLevel({List<String>? to}) {
    _send({
      'type': liveCommunityType,
      'kind': 'level',
      'rank': myLevel.rank,
    }, to: to);
  }

  void _send(Map<String, Object> payload, {List<String>? to}) {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    lp
        .publishData(utf8.encode(jsonEncode(payload)),
            reliable: true, destinationIdentities: to)
        .catchError((Object e) {
      if (kDebugMode) debugPrint('live_community: send failed -> $e');
    });
  }

  // ── Tests and pictures ───────────────────────────────────────────────────

  @visibleForTesting
  bool applyForTest(Map data, String by) => _apply(data, by);

  @visibleForTesting
  void previewAs(String me, String world, {int minutes = 0}) {
    _me = me;
    _world = world;
    _minutesBefore = minutes;
  }
}
