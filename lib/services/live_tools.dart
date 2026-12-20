// Shared tools of a live room: pure data and rules, no network.
//
// Everything here comes from other people over the LiveKit data channel, so
// it is untrusted: texts are cut to a fixed length, links must be http(s),
// numbers must be in range. Nothing is ever shown as HTML.
library;

import 'manipulation_detector.dart';

/// Data channel packet type for all tools of this file.
const liveToolType = 'livetool';

// Limits for what one person can put into the room.
const maxSourceTitle = 140;
const maxSourceUrl = 500;
const maxSourcesPerPerson = 10;
const maxSources = 30;
const maxPollQuestion = 140;
const maxPollOption = 60;
const maxPolls = 3;
const maxCheckText = 2000;
const maxReason = 300;

final _control = RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]');

/// Plain text, without control characters, at most [max] characters.
String clipText(Object? v, int max) {
  if (v is! String) return '';
  final s = v.replaceAll(_control, '').trim();
  if (s.length <= max) return s;
  return s.substring(0, max).trimRight();
}

/// A link that may be opened: http or https with a host, else null.
String? safeLink(Object? v) {
  if (v is! String) return null;
  final s = v.trim();
  if (s.isEmpty || s.length > maxSourceUrl || s.contains(RegExp(r'\s'))) {
    return null;
  }
  final u = Uri.tryParse(s);
  if (u == null || !u.hasScheme || u.host.isEmpty) return null;
  final scheme = u.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return null;
  if (u.userInfo.isNotEmpty) return null;
  return u.toString();
}

/// Short id made of letters and digits only.
String? cleanId(Object? v) {
  if (v is! String) return null;
  return RegExp(r'^[A-Za-z0-9_-]{1,24}$').hasMatch(v) ? v : null;
}

/// One source on the research board.
class LiveSource {
  const LiveSource({
    required this.id,
    required this.title,
    required this.url,
    required this.byIdentity,
    required this.byName,
  });

  final String id;
  final String title;
  final String url;
  final String byIdentity;
  final String byName;

  /// Key in the room: the same id from two people are two sources.
  String get key => '$byIdentity|$id';

  Map<String, Object> toWire() => {
        'type': liveToolType,
        'kind': 'source',
        'id': id,
        'title': title,
        'url': url,
        // Older app versions drop a source without this field.
        'strength': 'offen',
      };

  /// Null when anything is missing or not allowed.
  static LiveSource? fromWire(Map data, String by, String byName) {
    final id = cleanId(data['id']);
    final title = clipText(data['title'], maxSourceTitle);
    final url = safeLink(data['url']);
    if (id == null || title.isEmpty || url == null) return null;
    return LiveSource(
      id: id,
      title: title,
      url: url,
      byIdentity: by,
      byName: byName,
    );
  }
}

/// A short vote: question with two to four answers.
class LivePoll {
  LivePoll({
    required this.id,
    required this.question,
    required this.options,
    required this.byIdentity,
    required this.byName,
    this.closed = false,
  });

  final String id;
  final String question;
  final List<String> options;
  final String byIdentity;
  final String byName;
  bool closed;

  /// One vote per person, the last one counts.
  final Map<String, int> votes = {};

  String get key => '$byIdentity|$id';

  List<int> get counts {
    final c = List<int>.filled(options.length, 0);
    for (final v in votes.values) {
      if (v >= 0 && v < c.length) c[v]++;
    }
    return c;
  }

  int get total => votes.length;

  Map<String, Object> toWire() => {
        'type': liveToolType,
        'kind': 'poll',
        'id': id,
        'q': question,
        'options': options,
        'closed': closed,
      };

  static LivePoll? fromWire(Map data, String by, String byName) {
    final id = cleanId(data['id']);
    final q = clipText(data['q'], maxPollQuestion);
    final raw = data['options'];
    if (id == null || q.isEmpty || raw is! List) return null;
    final options = [
      for (final o in raw.take(4)) clipText(o, maxPollOption),
    ].where((o) => o.isNotEmpty).toList();
    if (options.length < 2) return null;
    return LivePoll(
      id: id,
      question: q,
      options: options,
      byIdentity: by,
      byName: byName,
      closed: data['closed'] == true,
    );
  }
}

/// A text the room checks together with the manipulation detector.
///
/// Every phone runs the word rules itself on the shared text, so nobody can
/// send a made-up result. The AI second look of the sender is re-checked:
/// only known techniques with quotes that stand in the text survive.
class LiveCheck {
  LiveCheck({
    required this.id,
    required this.text,
    required this.byIdentity,
    required this.byName,
    List<dynamic> ai = const [],
  }) : ai = List.unmodifiable(ai.take(12));

  final String id;
  final String text;
  final String byIdentity;
  final String byName;
  final List<dynamic> ai;

  DetectorResult get result {
    final words = detectManipulation(text);
    return ai.isEmpty ? words : words.withAi(aiFindings(text, ai));
  }

  Map<String, Object> toWire() => {
        'type': liveToolType,
        'kind': 'check',
        'id': id,
        'text': text,
        'ai': [
          for (final a in ai)
            if (a is Map)
              {
                'id': clipText(a['id'], 30),
                'quote': clipText(a['quote'], 200),
                'reason': clipText(a['reason'], 240),
              },
        ],
      };

  static LiveCheck? fromWire(Map data, String by, String byName) {
    final id = cleanId(data['id']);
    final text = clipText(data['text'], maxCheckText);
    if (id == null || text.length < 10) return null;
    final raw = data['ai'];
    return LiveCheck(
      id: id,
      text: text,
      byIdentity: by,
      byName: byName,
      ai: [
        if (raw is List)
          for (final a in raw.take(12))
            if (a is Map)
              {
                'id': clipText(a['id'], 30),
                'quote': clipText(a['quote'], 200),
                'reason': clipText(a['reason'], 240),
              },
      ],
    );
  }
}

/// Where the reader is in a text of the Ursprung library. Only positions
/// travel; every phone loads the same text itself.
class LiveReading {
  const LiveReading({
    required this.lehreId,
    required this.chapter,
    required this.paragraph,
    required this.byIdentity,
    required this.byName,
  });

  final String lehreId;
  final int chapter;
  final int paragraph;
  final String byIdentity;
  final String byName;

  Map<String, Object> toWire() => {
        'type': liveToolType,
        'kind': 'reading',
        'lehre': lehreId,
        'ch': chapter,
        'p': paragraph,
      };

  static LiveReading? fromWire(Map data, String by, String byName) {
    final lehre = data['lehre'];
    final ch = data['ch'];
    final p = data['p'];
    if (lehre is! String ||
        !RegExp(r'^[a-z0-9_-]{1,60}$').hasMatch(lehre) ||
        ch is! int ||
        p is! int ||
        ch < 0 ||
        p < 0 ||
        ch > 999 ||
        p > 99999) {
      return null;
    }
    return LiveReading(
      lehreId: lehre,
      chapter: ch,
      paragraph: p,
      byIdentity: by,
      byName: byName,
    );
  }
}

/// Splits a chapter into the passages the reader steps through.
List<String> readingPassages(String text) => text
    .split(RegExp(r'\n\s*\n'))
    .map((p) => p.trim())
    .where((p) => p.isNotEmpty)
    .toList();

/// A person as the tools see them.
class LivePerson {
  const LivePerson({
    required this.identity,
    required this.name,
    required this.joinedAtMs,
    this.handUp = false,
    this.handAtMs,
    this.level = '',
  });

  final String identity;
  final String name;
  final int joinedAtMs;
  final bool handUp;

  /// When the hand went up, as the person's phone says.
  final int? handAtMs;

  /// Place in a private room: 'root', 'owner', 'moderator', 'member'.
  final String level;
}

// ── Private rooms ──────────────────────────────────────────────────────────

/// Name of the live of a private room (workers/src/lib/private_live.js).
String privateLiveName(String roomId) =>
    'private_${roomId.toLowerCase().replaceAll('-', '')}';

bool isPrivateLive(String? roomName) =>
    (roomName ?? '').toLowerCase().startsWith('private_');

/// Main admin 4, owner 3, moderator 2, member 1, nobody 0.
int privateRank(String? level) => switch (level) {
      'root' => 4,
      'owner' => 3,
      'moderator' => 2,
      'member' => 1,
      _ => 0,
    };

String privateLevelName(String level) => switch (level) {
      'root' => 'Haupt-Admin',
      'owner' => 'Ersteller',
      'moderator' => 'Moderator',
      _ => '',
    };

/// Who is shown as leading a private live: the owner, else a moderator, else
/// the main admin. All three may use the leading actions.
String? privateLeader(Iterable<LivePerson> people) {
  for (final level in const ['owner', 'moderator', 'root']) {
    final here = people.where((p) => p.level == level).toList()
      ..sort((a, b) => a.identity.compareTo(b.identity));
    if (here.isNotEmpty) return here.first.identity;
  }
  return null;
}

/// Who leads the room: the longest present signed-in person. The worker uses the
/// same rule (workers/src/lib/live_lead.js pickLeader), so the button the
/// app shows is the one the server accepts.
String? liveLeader(Iterable<LivePerson> people) {
  LivePerson? best;
  for (final p in people) {
    // Guests and anonymous accounts never lead (same as the worker).
    // The server sets these prefixes in the signed token.
    if (p.identity.isEmpty ||
        p.identity.startsWith('guest-') ||
        p.identity.startsWith('anon-')) {
      continue;
    }
    if (best == null ||
        p.joinedAtMs ~/ 1000 < best.joinedAtMs ~/ 1000 ||
        (p.joinedAtMs ~/ 1000 == best.joinedAtMs ~/ 1000 &&
            p.identity.compareTo(best.identity) < 0)) {
      best = p;
    }
  }
  return best?.identity;
}

/// Raised hands in the order they went up. A phone cannot move itself in
/// front of people who were there before it: the time counts from joining.
List<LivePerson> handQueue(Iterable<LivePerson> people, int nowMs) {
  int key(LivePerson p) {
    final at = p.handAtMs ?? nowMs;
    if (at < p.joinedAtMs) return p.joinedAtMs;
    if (at > nowMs) return nowMs;
    return at;
  }

  final up = people.where((p) => p.handUp).toList()
    ..sort((a, b) {
      final c = key(a).compareTo(key(b));
      return c != 0 ? c : a.identity.compareTo(b.identity);
    });
  return up;
}

/// Who has the word, from the room metadata. Only the server can write
/// room metadata, so nobody can give themselves the turn.
String? turnFromMetadata(String? metadata) {
  if (metadata == null || metadata.isEmpty) return null;
  final m = RegExp(r'"turn"\s*:\s*"([^"\\]{0,200})"').firstMatch(metadata);
  final id = m?.group(1);
  return (id == null || id.isEmpty) ? null : id;
}

/// Connection grade of this phone, as LiveKit reports it.
enum NetGrade { good, weak, unknown }

/// Watches the own connection and decides when to fall back to sound only.
///
/// Weak for [weakFor] without a break: switch to sound only. Good again for
/// [goodFor] afterwards: offer to turn the picture back on.
class NetWatch {
  NetWatch({
    this.weakFor = const Duration(seconds: 20),
    this.goodFor = const Duration(seconds: 30),
  });

  final Duration weakFor;
  final Duration goodFor;

  NetGrade _grade = NetGrade.unknown;
  DateTime? _since;
  bool _switched = false;

  NetGrade get grade => _grade;

  /// True while sound only is on because of the connection.
  bool get switched => _switched;

  /// Feeds a new grade. Returns true when it changes what the UI shows.
  bool update(NetGrade g, DateTime now) {
    if (g == _grade) return false;
    _grade = g;
    _since = now;
    return true;
  }

  /// Weak long enough: the caller turns sound only on now.
  bool shouldSwitch(DateTime now) =>
      !_switched &&
      _grade == NetGrade.weak &&
      _since != null &&
      now.difference(_since!) >= weakFor;

  void markSwitched() => _switched = true;

  /// Good again long enough to offer the picture back.
  bool recovered(DateTime now) =>
      _switched &&
      _grade == NetGrade.good &&
      _since != null &&
      now.difference(_since!) >= goodFor;

  /// The person chose: picture back on, or sound only on purpose.
  ///
  /// With [now], a weak phase starts counting again from there, so sound
  /// only does not come back at once while the connection is still weak.
  void reset({DateTime? now}) {
    _switched = false;
    if (now != null && _since != null) _since = now;
  }
}
