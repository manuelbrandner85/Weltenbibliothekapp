// Show tools of a live room over the LiveKit data channel: questions from
// viewers, the "question of the show" on screen, a pinned note, a quiz with
// a timer and a welcome for newcomers.
//
// Same rules as LiveToolsService: the sender's identity comes from LiveKit,
// never from the packet. Only the room leader may highlight, pin, start a
// quiz or set the welcome; every phone checks that itself. Owners send their
// items again to people who join late. Nothing is stored on a server.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

import 'chat/chat_word_filter_service.dart';
import 'live_tools.dart' show clipText, cleanId;
import 'live_tools_service.dart';

const liveShowType = 'liveshow';
const maxQuestionText = 200;
const maxQuestionsPerPerson = 3;
const maxQuestions = 40;
const maxPinText = 200;
const maxWelcomeText = 200;
const maxQuizQuestion = 140;
const maxQuizOption = 60;
const quizSeconds = [15, 30, 60];

class LiveQuestion {
  LiveQuestion({
    required this.id,
    required this.text,
    required this.byIdentity,
    required this.byName,
    required this.atMs,
  });

  final String id;
  final String text;
  final String byIdentity;
  final String byName;
  final int atMs;

  String get key => '$byIdentity|$id';

  Map<String, Object> toWire() => {
        'type': liveShowType,
        'kind': 'q_ask',
        'id': id,
        'text': text,
      };
}

class LiveQuiz {
  LiveQuiz({
    required this.id,
    required this.question,
    required this.options,
    required this.endsAtMs,
    this.correct,
  });

  final String id;
  final String question;
  final List<String> options;

  /// End of the answer time, wall clock of the leader's phone.
  final int endsAtMs;

  /// Known to everyone only after the reveal.
  int? correct;

  /// One answer per person, the first one counts.
  final Map<String, int> answers = {};

  bool get revealed => correct != null;

  List<int> get counts {
    final c = List<int>.filled(options.length, 0);
    for (final v in answers.values) {
      if (v >= 0 && v < c.length) c[v]++;
    }
    return c;
  }

  Map<String, Object> toWire() => {
        'type': liveShowType,
        'kind': 'quiz',
        'id': id,
        'q': question,
        'options': options,
        'ends': endsAtMs,
      };

  static LiveQuiz? fromWire(Map data) {
    final id = cleanId(data['id']);
    final q = clipText(data['q'], maxQuizQuestion);
    final raw = data['options'];
    final ends = data['ends'];
    if (id == null || q.isEmpty || raw is! List || ends is! int) return null;
    final options = [
      for (final o in raw.take(4)) clipText(o, maxQuizOption),
    ].where((o) => o.isNotEmpty).toList();
    if (options.length < 2) return null;
    return LiveQuiz(id: id, question: q, options: options, endsAtMs: ends);
  }
}

/// Default welcome of a world when the leader set none.
String defaultWelcome(String world) => switch (world) {
      'materie' => 'Willkommen in der Materie! Hier geht es um Fakten und '
          'Quellen. Stell deine Frage über „Fragerunde“.',
      'energie' => 'Willkommen in der Energie! Atme kurz durch und mach es '
          'dir bequem.',
      'vorhang' => 'Willkommen hinter dem Vorhang! Wir schauen genau hin, '
          'was belegt ist und was nicht.',
      'ursprung' => 'Willkommen im Ursprung! Heute reisen wir zu alten '
          'Kulturen und Mythen.',
      _ => 'Willkommen in der Weltenbibliothek!',
    };

class LiveShowService extends ChangeNotifier {
  LiveShowService._();
  static final LiveShowService instance = LiveShowService._();

  @visibleForTesting
  LiveShowService.detached();

  lk.Room? _room;
  String? _me;
  String _world = '';

  /// Leader of the room as the shared tools see it (overridable in tests).
  String? Function() leaderOf = () => LiveToolsService.instance.leader;

  /// Taking part, for the leaderboard (set by the call service).
  void Function(String identity)? onQuestion;
  void Function(String identity, bool right)? onQuizResult;

  final Map<String, LiveQuestion> _questions = {};
  String? _shownKey; // question of the show: owner|id
  String? _shownText;
  String? _shownBy;
  String? _pin;
  String? _welcome;
  String? _welcomeShown; // what this phone shows right now
  String? _joinNotice;
  LiveQuiz? _quiz;
  final Map<String, int> _scores = {};
  Timer? _noticeTimer;
  Timer? _welcomeTimer;
  Timer? _quizTick;

  final _rnd = Random();

  String? get localIdentity => _me;
  bool get attached => _room != null;
  String? get leader => leaderOf();
  bool get isLeader => LiveToolsService.leadsWith(leader, _me);

  List<LiveQuestion> get questions =>
      _questions.values.toList()..sort((a, b) => a.atMs.compareTo(b.atMs));
  String? get shownQuestion => _shownText;
  String? get shownBy => _shownBy;
  String? get shownKey => _shownKey;
  String? get pin => _pin;
  String get welcomeText => _welcome ?? defaultWelcome(_world);
  bool get welcomeCustom => _welcome != null;

  /// Welcome banner this phone shows (after joining), or null.
  String? get welcomeBanner => _welcomeShown;

  /// "Name ist dazugekommen", for a few seconds.
  String? get joinNotice => _joinNotice;
  LiveQuiz? get quiz => _quiz;

  /// Quiz points per identity (correct answers in this live).
  Map<String, int> get scores => Map.unmodifiable(_scores);

  int? myQuizAnswer() => _me == null ? null : _quiz?.answers[_me];

  void attachRoom(lk.Room room, String identity, String world) {
    _room = room;
    _me = identity;
    _world = world;
    // Own welcome right away; the leader may send a custom one.
    _showWelcome(defaultWelcome(world));
    notifyListeners();
  }

  void detachRoom() {
    _room = null;
    _me = null;
    _questions.clear();
    _shownKey = _shownText = _shownBy = _pin = _welcome = null;
    _welcomeShown = _joinNotice = null;
    _quiz = null;
    _scores.clear();
    _noticeTimer?.cancel();
    _welcomeTimer?.cancel();
    _quizTick?.cancel();
    notifyListeners();
  }

  // ── Incoming ─────────────────────────────────────────────────────────────

  void handleIncomingData(Map<dynamic, dynamic> data, lk.Participant? from) {
    if (from == null || from.identity.isEmpty) return;
    final name = from.name.isNotEmpty ? clipText(from.name, 60) : 'Mitglied';
    try {
      if (_apply(data, from.identity, name)) notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('live_show: dropped packet -> $e');
    }
  }

  bool _fromLeader(String by) => LiveToolsService.leadsWith(leader, by);

  bool _apply(Map data, String by, String byName, {int? nowMs}) {
    switch (data['kind']) {
      case 'q_ask':
        final id = cleanId(data['id']);
        final text = clipText(data['text'], maxQuestionText);
        if (id == null || text.length < 3) return false;
        // Moderation: questions with blocked words never reach the stage.
        if (ChatWordFilterService.instance.firstHit(text) != null) return false;
        final key = '$by|$id';
        if (_questions.containsKey(key)) return false;
        final own = _questions.values.where((q) => q.byIdentity == by).length;
        if (own >= maxQuestionsPerPerson || _questions.length >= maxQuestions) {
          return false;
        }
        _questions[key] = LiveQuestion(
            id: id,
            text: text,
            byIdentity: by,
            byName: byName,
            atMs: nowMs ?? DateTime.now().millisecondsSinceEpoch);
        onQuestion?.call(by);
        return true;
      case 'q_del':
        final id = cleanId(data['id']);
        if (id == null) return false;
        // Own question, or the leader removes any.
        final of = data['of'];
        final key = (of is String && _fromLeader(by)) ? '$of|$id' : '$by|$id';
        final gone = _questions.remove(key) != null;
        if (gone && _shownKey == key) _shownKey = null;
        return gone;
      case 'q_show':
        if (!_fromLeader(by)) return false;
        final text = clipText(data['text'], maxQuestionText);
        if (text.isEmpty) return false;
        _shownText = text;
        _shownBy = clipText(data['name'], 60);
        final key = data['key'];
        _shownKey = key is String ? clipText(key, 120) : null;
        return true;
      case 'q_clear':
        if (!_fromLeader(by) || _shownText == null) return false;
        _shownText = _shownBy = _shownKey = null;
        return true;
      case 'pin':
        if (!_fromLeader(by)) return false;
        final t = clipText(data['text'], maxPinText);
        _pin = t.isEmpty ? null : t;
        return true;
      case 'welcome':
        if (!_fromLeader(by)) return false;
        final t = clipText(data['text'], maxWelcomeText);
        _welcome = t.isEmpty ? null : t;
        if (data['show'] == true) _showWelcome(welcomeText);
        return true;
      case 'quiz':
        if (!_fromLeader(by)) return false;
        final q = LiveQuiz.fromWire(data);
        if (q == null) return false;
        if (_quiz?.id == q.id) return false;
        _quiz = q;
        _startTick();
        return true;
      case 'quiz_ans':
        final q = _quiz;
        final id = cleanId(data['id']);
        final o = data['option'];
        if (q == null || id != q.id || o is! int || q.revealed) return false;
        if (o < 0 || o >= q.options.length) return false;
        if (q.answers.containsKey(by)) return false;
        q.answers[by] = o;
        return true;
      case 'quiz_reveal':
        final q = _quiz;
        final c = data['correct'];
        if (!_fromLeader(by) || q == null || q.revealed) return false;
        if (cleanId(data['id']) != q.id || c is! int) return false;
        if (c < 0 || c >= q.options.length) return false;
        q.correct = c;
        q.answers.forEach((who, a) {
          if (a == c) _scores[who] = (_scores[who] ?? 0) + 1;
          onQuizResult?.call(who, a == c);
        });
        _quizTick?.cancel();
        return true;
      case 'quiz_clear':
        if (!_fromLeader(by) || _quiz == null) return false;
        _quiz = null;
        _quizTick?.cancel();
        return true;
    }
    return false;
  }

  void _startTick() {
    _quizTick?.cancel();
    _quizTick = Timer.periodic(const Duration(seconds: 1), (t) {
      final q = _quiz;
      if (q == null || q.revealed) {
        t.cancel();
        return;
      }
      notifyListeners();
      if (DateTime.now().millisecondsSinceEpoch > q.endsAtMs + 1000) {
        t.cancel();
      }
    });
  }

  void _showWelcome(String text) {
    _welcomeShown = text;
    _welcomeTimer?.cancel();
    _welcomeTimer = Timer(const Duration(seconds: 12), () {
      _welcomeShown = null;
      notifyListeners();
    });
  }

  void dismissWelcome() {
    _welcomeTimer?.cancel();
    _welcomeShown = null;
    notifyListeners();
  }

  /// Someone joined: greet them here and send them what this phone owns.
  void onParticipantJoined(String identity, String name) {
    final me = _me;
    if (me == null || identity.isEmpty) return;
    _joinNotice = '${clipText(name.isEmpty ? 'Jemand' : name, 40)} ist '
        'dazugekommen. Willkommen!';
    _noticeTimer?.cancel();
    _noticeTimer = Timer(const Duration(seconds: 5), () {
      _joinNotice = null;
      notifyListeners();
    });
    final to = [identity];
    for (final q in _questions.values.where((q) => q.byIdentity == me)) {
      _send(q.toWire(), to: to);
    }
    if (isLeader) {
      _send({
        'type': liveShowType,
        'kind': 'welcome',
        'text': _welcome ?? '',
        'show': true,
      }, to: to);
      if (_shownText != null) {
        _send({
          'type': liveShowType,
          'kind': 'q_show',
          'text': _shownText!,
          'name': _shownBy ?? '',
          if (_shownKey != null) 'key': _shownKey!,
        }, to: to);
      }
      if (_pin != null) {
        _send({'type': liveShowType, 'kind': 'pin', 'text': _pin!}, to: to);
      }
      final q = _quiz;
      if (q != null && !q.revealed) _send(q.toWire(), to: to);
    }
    notifyListeners();
  }

  void onParticipantLeft(String identity) {
    final before = _questions.length;
    _questions.removeWhere((_, q) => q.byIdentity == identity);
    if (_questions.length != before) notifyListeners();
  }

  // ── Own actions ──────────────────────────────────────────────────────────

  String _newId() => List.generate(
      10, (_) => 'abcdefghijkmnpqrstuvwxyz23456789'[_rnd.nextInt(32)]).join();

  bool _act(Map<String, Object> wire) {
    final me = _me;
    if (me == null) return false;
    if (!_apply(wire, me, 'Du')) return false;
    _send(wire);
    notifyListeners();
    return true;
  }

  /// Null when it worked, else a message for the person.
  String? ask(String text) {
    if (_me == null) return 'Du bist gerade nicht im Live.';
    final t = clipText(text, maxQuestionText);
    if (t.length < 3) return 'Bitte schreib eine Frage.';
    final hit = ChatWordFilterService.instance.firstHit(t);
    if (hit != null) {
      return 'Die Frage enthält ein gesperrtes Wort: "${hit.trim()}".';
    }
    final own = _questions.values.where((q) => q.byIdentity == _me).length;
    if (own >= maxQuestionsPerPerson) {
      return 'Du hast schon $maxQuestionsPerPerson offene Fragen.';
    }
    final ok = _act({
      'type': liveShowType,
      'kind': 'q_ask',
      'id': _newId(),
      'text': t,
    });
    return ok ? null : 'Die Fragerunde ist gerade voll.';
  }

  void removeQuestion(LiveQuestion q) {
    _act({
      'type': liveShowType,
      'kind': 'q_del',
      'id': q.id,
      if (q.byIdentity != _me) 'of': q.byIdentity,
    });
  }

  void showQuestion(LiveQuestion q) {
    if (!isLeader) return;
    _act({
      'type': liveShowType,
      'kind': 'q_show',
      'text': q.text,
      'name': q.byIdentity == _me ? 'Moderation' : q.byName,
      'key': q.key,
    });
  }

  /// Shows any text as question of the show (e.g. from the chat).
  void showText(String text) {
    if (!isLeader) return;
    _act({
      'type': liveShowType,
      'kind': 'q_show',
      'text': clipText(text, maxQuestionText),
      'name': '',
    });
  }

  void clearShown() {
    if (!isLeader) return;
    _act({'type': liveShowType, 'kind': 'q_clear'});
  }

  void setPin(String text) {
    if (!isLeader) return;
    _act({
      'type': liveShowType,
      'kind': 'pin',
      'text': clipText(text, maxPinText),
    });
  }

  void setWelcome(String text) {
    if (!isLeader) return;
    _act({
      'type': liveShowType,
      'kind': 'welcome',
      'text': clipText(text, maxWelcomeText),
    });
  }

  /// Null when it worked, else a message for the person.
  String? startQuiz(
      String question, List<String> options, int correct, int seconds) {
    if (!isLeader) return 'Nur wer das Live leitet, kann ein Quiz starten.';
    final q = clipText(question, maxQuizQuestion);
    final opts = [for (final o in options) clipText(o, maxQuizOption)]
        .where((o) => o.isNotEmpty)
        .take(4)
        .toList();
    if (q.isEmpty) return 'Bitte eine Frage eingeben.';
    if (opts.length < 2) return 'Bitte mindestens zwei Antworten eingeben.';
    if (correct < 0 || correct >= opts.length) {
      return 'Bitte die richtige Antwort wählen.';
    }
    final id = _newId();
    _correctOf[id] = correct;
    final ok = _act({
      'type': liveShowType,
      'kind': 'quiz',
      'id': id,
      'q': q,
      'options': opts,
      'ends': DateTime.now().millisecondsSinceEpoch + seconds * 1000,
    });
    return ok ? null : 'Das Quiz ließ sich nicht starten.';
  }

  /// The right answer stays on the leader's phone until the reveal.
  final Map<String, int> _correctOf = {};

  void answerQuiz(int option) {
    final q = _quiz;
    if (q == null || q.revealed) return;
    if (DateTime.now().millisecondsSinceEpoch > q.endsAtMs) return;
    _act({
      'type': liveShowType,
      'kind': 'quiz_ans',
      'id': q.id,
      'option': option,
    });
  }

  void revealQuiz() {
    final q = _quiz;
    final c = q == null ? null : _correctOf[q.id];
    if (!isLeader || q == null || c == null) return;
    _act({
      'type': liveShowType,
      'kind': 'quiz_reveal',
      'id': q.id,
      'correct': c,
    });
  }

  void clearQuiz() {
    if (!isLeader) return;
    _act({'type': liveShowType, 'kind': 'quiz_clear'});
  }

  /// Seconds left to answer (0 when over).
  int secondsLeft([int? nowMs]) {
    final q = _quiz;
    if (q == null) return 0;
    final left =
        (q.endsAtMs - (nowMs ?? DateTime.now().millisecondsSinceEpoch)) / 1000;
    return left <= 0 ? 0 : left.ceil();
  }

  void _send(Map<String, Object> payload, {List<String>? to}) {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    final bytes = utf8.encode(jsonEncode(payload));
    if (bytes.length > 14000) return;
    lp
        .publishData(bytes, reliable: true, destinationIdentities: to)
        .catchError((Object e) {
      if (kDebugMode) debugPrint('live_show: send failed -> $e');
    });
  }

  // ── Tests and pictures ───────────────────────────────────────────────────

  @visibleForTesting
  bool applyForTest(Map data, String by, String byName, {int? nowMs}) =>
      _apply(data, by, byName, nowMs: nowMs);

  @visibleForTesting
  void previewAs(String me, String world) {
    _me = me;
    _world = world;
  }

  @visibleForTesting
  void rememberCorrectForTest(String quizId, int correct) =>
      _correctOf[quizId] = correct;
}
