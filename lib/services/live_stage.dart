// Stage of a live room: pure data and rules, no network.
//
// The stage (mode, topic, guests) comes from the room metadata, which only
// the worker writes, so it can be trusted. Everything else here (thanks,
// tours, drawings) comes from other people over the data channel and is
// checked and cut to size before it is shown.
library;

import 'dart:convert';
import 'dart:math' as math;

import '../data/unseen.dart' show UnseenEntry;
import '../data/unseen_world.dart' show hauntedPins, unseenLegends;
import '../data/vorhang/haunted_texts.dart' show hauntedTexts;
import 'live_tools.dart' show clipText;

/// Data channel packet type of the stage tools.
const liveStageType = 'livestage';

const stageOpen = 'open';
const stageTalk = 'talk';
const stageEvent = 'event';
const stageModes = [stageOpen, stageTalk, stageEvent];
const maxStageGuests = 4;
const maxStageTopic = 80;
const maxMomentLabel = 80;

String stageModeLabel(String mode) => switch (mode) {
      stageTalk => 'Talkshow',
      stageEvent => 'Veranstaltung',
      _ => 'Offene Runde',
    };

String stageModeHint(String mode) => switch (mode) {
      stageTalk => 'Die Leitung und bis zu vier Gäste sprechen. '
          'Alle anderen hören zu und können die Hand heben.',
      stageEvent => 'Auf der Bühne wird gesprochen, das Publikum stellt '
          'Fragen über die Fragerunde.',
      _ => 'Alle dürfen sprechen.',
    };

class LiveStage {
  const LiveStage({
    this.mode = stageOpen,
    this.topic = '',
    this.guests = const [],
  });

  final String mode;
  final String topic;
  final List<String> guests;

  bool get open => mode == stageOpen;

  /// Same rule as the worker: in open mode everybody, else the leader and
  /// the guests. Team members are allowed by the server as well.
  bool maySpeak(String? identity, String? leader, {bool staff = false}) {
    if (open || staff) return true;
    if (identity == null || identity.isEmpty) return false;
    return identity == leader || guests.contains(identity);
  }

  static LiveStage fromMetadata(String? metadata) {
    final m = _decode(metadata);
    final mode =
        stageModes.contains(m['mode']) ? m['mode'] as String : stageOpen;
    final raw = m['guests'];
    final guests = <String>[];
    if (raw is List) {
      for (final g in raw) {
        if (g is String &&
            g.isNotEmpty &&
            g.length <= 200 &&
            !guests.contains(g)) {
          guests.add(g);
        }
        if (guests.length >= maxStageGuests) break;
      }
    }
    return LiveStage(
      mode: mode,
      topic: clipText(m['topic'], maxStageTopic).replaceAll('\n', ' '),
      guests: mode == stageOpen ? const [] : guests,
    );
  }
}

Map<String, Object?> _decode(String? metadata) {
  if (metadata == null || metadata.isEmpty) return const {};
  try {
    final v = jsonDecode(metadata);
    if (v is Map) return v.map((k, v) => MapEntry('$k', v));
  } catch (_) {/* broken metadata counts as none */}
  return const {};
}

// ═══════════════════════════════════════════════════════════════════════════
// SPEAKER FOCUS
// ═══════════════════════════════════════════════════════════════════════════

/// Picks the person in focus without jumping at every cough: a new speaker
/// takes over only after talking for [takeMs], and never earlier than
/// [holdMs] after the last change, unless the person in focus left.
class SpeakerFocus {
  SpeakerFocus({this.takeMs = 900, this.holdMs = 2500});

  final int takeMs;
  final int holdMs;

  String? _focus;
  int _focusAt = 0;
  final Map<String, int> _since = {};

  String? get focus => _focus;

  /// [speaking]: who speaks now, loudest first. [present]: who is in the
  /// room. Returns the identity in focus.
  String? update(List<String> speaking, int nowMs, {Set<String>? present}) {
    _since.removeWhere((id, _) => !speaking.contains(id));
    for (final id in speaking) {
      _since.putIfAbsent(id, () => nowMs);
    }
    final f = _focus;
    if (f != null && present != null && !present.contains(f)) {
      _focus = null;
    }
    if (_focus == null) {
      if (speaking.isNotEmpty) _set(speaking.first, nowMs);
      return _focus;
    }
    if (speaking.contains(_focus)) return _focus;
    if (nowMs - _focusAt < holdMs) return _focus;
    String? best;
    int? bestSince;
    for (final id in speaking) {
      final s = _since[id] ?? nowMs;
      if (nowMs - s >= takeMs && (bestSince == null || s < bestSince)) {
        best = id;
        bestSince = s;
      }
    }
    if (best != null) _set(best, nowMs);
    return _focus;
  }

  /// Milliseconds until [update] could change the focus, or null when it
  /// would not change without new speaking events.
  int? recheckIn(List<String> speaking, int nowMs) {
    if (_focus == null || speaking.isEmpty || speaking.contains(_focus)) {
      return null;
    }
    var wait = holdMs - (nowMs - _focusAt);
    for (final id in speaking) {
      final s = _since[id] ?? nowMs;
      wait = math.max(wait, takeMs - (nowMs - s));
    }
    return math.max(50, wait);
  }

  void reset() {
    _focus = null;
    _since.clear();
  }

  void _set(String id, int nowMs) {
    _focus = id;
    _focusAt = nowMs;
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// THANKS GESTURES (no money, no value)
// ═══════════════════════════════════════════════════════════════════════════

class ThanksGesture {
  const ThanksGesture(this.id, this.label, this.line);
  final String id;
  final String label;

  /// Shown on the stage: "<name> <line> <to>".
  final String line;
}

const thanksGestures = [
  ThanksGesture('danke', 'Danke', 'sagt Danke an'),
  ThanksGesture('licht', 'Licht senden', 'schickt Licht an'),
  ThanksGesture('respekt', 'Respekt', 'zeigt Respekt für'),
  ThanksGesture('verstanden', 'Verstanden', 'dankt fürs Erklären:'),
];

ThanksGesture? thanksById(Object? id) {
  for (final g in thanksGestures) {
    if (g.id == id) return g;
  }
  return null;
}

/// One thanks per person every [thanksGapMs], so nobody floods the stage.
const thanksGapMs = 3000;

// ═══════════════════════════════════════════════════════════════════════════
// FORWARD TO ANOTHER WORLD
// ═══════════════════════════════════════════════════════════════════════════

const liveWorlds = ['materie', 'energie', 'vorhang', 'ursprung'];

/// A world the leader may send everybody to, or null.
String? forwardWorld(Object? world, String current) {
  if (world is! String || !liveWorlds.contains(world) || world == current) {
    return null;
  }
  return world;
}

// ═══════════════════════════════════════════════════════════════════════════
// GUIDED TOURS: haunted places and the map of legends
// ═══════════════════════════════════════════════════════════════════════════

class LiveTourStop {
  const LiveTourStop({
    required this.title,
    required this.place,
    required this.told,
    this.known = '',
    this.article,
    this.photo,
    this.lat,
    this.lon,
    this.year,
  });

  final String title;
  final String place;

  /// What people tell.
  final String told;

  /// What is known (counter-evidence, explanation).
  final String known;
  final String? article;
  final String? photo;
  final double? lat;
  final double? lon;

  /// First year named in the texts, for the time line.
  final int? year;
}

class LiveTour {
  const LiveTour(this.id, this.title, this.hint, this.world);
  final String id;
  final String title;
  final String hint;
  final String world;
}

const liveTours = [
  LiveTour('spuk', 'Spukort-Rundgang',
      'Echte Orte mit Spukgeschichten, mit Foto und Karte', 'vorhang'),
  LiveTour('mythen', 'Mythen-Karte',
      'Sagen und Legenden: was erzählt wird und was man weiß', 'ursprung'),
  LiveTour(
      'zeit',
      'Mythen-Zeitstrahl',
      'Dieselben Sagen nach Jahr geordnet, wo ein Jahr bekannt ist',
      'ursprung'),
];

LiveTour? tourById(Object? id) {
  for (final t in liveTours) {
    if (t.id == id) return t;
  }
  return null;
}

/// First plausible year (500 to 2099) in [texts], or null.
int? yearIn(Iterable<String> texts) {
  final re = RegExp(
      r'(?<![\d.,])(\d{3,4})(?![\d.,]*\s*(?:Meter|m\b|km|Kilo|Prozent|%))');
  for (final t in texts) {
    for (final m in re.allMatches(t)) {
      final y = int.tryParse(m.group(1)!);
      if (y != null && y >= 500 && y <= 2099) return y;
    }
  }
  return null;
}

String _articleTitle(String article) =>
    article.startsWith('en:') ? article.substring(3) : article;

LiveTourStop _legendStop(UnseenEntry e) => LiveTourStop(
      title: e.title,
      place: e.sub,
      told: e.told,
      known: e.known,
      article: e.wiki,
      photo: e.photo,
      lat: e.lat,
      lon: e.lon,
      year: yearIn([e.told, e.known]),
    );

final Map<String, List<LiveTourStop>> _tourCache = {};

/// Stops of a tour, in the order everybody walks through them.
List<LiveTourStop> tourStops(String id) =>
    _tourCache.putIfAbsent(id, () => _buildTour(id));

List<LiveTourStop> _buildTour(String id) {
  switch (id) {
    case 'spuk':
      return [
        for (final p in hauntedPins)
          if ((hauntedTexts[p.article] ?? '').isNotEmpty)
            LiveTourStop(
              title: _articleTitle(p.article),
              place: p.land,
              told: hauntedTexts[p.article]!,
              article: p.article,
              lat: p.lat,
              lon: p.lon,
              year: yearIn([hauntedTexts[p.article]!]),
            ),
      ];
    case 'mythen':
      return [
        for (final e in unseenLegends)
          if (e.lat != null && e.lon != null) _legendStop(e),
      ];
    case 'zeit':
      final withYear = [
        for (final e in unseenLegends) _legendStop(e),
      ].where((s) => s.year != null).toList()
        ..sort((a, b) => a.year!.compareTo(b.year!));
      return withYear;
  }
  return const [];
}

/// Valid stop index of a tour, or null.
int? tourIndex(String tour, Object? index) {
  if (index is! int) return null;
  final n = tourStops(tour).length;
  return index >= 0 && index < n ? index : null;
}

// ═══════════════════════════════════════════════════════════════════════════
// WHITEBOARD
// ═══════════════════════════════════════════════════════════════════════════

const boardColors = [
  0xFFFFFFFF, // chalk white
  0xFFEBBE3A, // gold
  0xFF4FC3F7, // light blue
  0xFFEF5350, // red
  0xFF81C784, // green
];
const maxStrokePoints = 160;
const maxStrokes = 300;

/// One line on the shared board. Points are 0..1 of the board size, so
/// every phone draws the same picture whatever its screen.
class BoardStroke {
  const BoardStroke({
    required this.id,
    required this.by,
    required this.color,
    required this.width,
    required this.points,
  });

  final String id;
  final String by;
  final int color;
  final double width;

  /// x0, y0, x1, y1, ...
  final List<double> points;

  int get length => points.length ~/ 2;

  /// From a packet; null when anything is out of range.
  static BoardStroke? fromWire(Map data, String by) {
    final id = data['id'];
    final c = data['c'];
    final w = data['w'];
    final p = data['p'];
    if (id is! String || !RegExp(r'^[A-Za-z0-9_-]{1,24}$').hasMatch(id)) {
      return null;
    }
    if (c is! int || c < 0 || c >= boardColors.length) return null;
    if (w is! num || w < 1 || w > 12) return null;
    if (p is! List || p.length < 4 || p.length.isOdd) return null;
    if (p.length > maxStrokePoints * 2) return null;
    final pts = <double>[];
    for (final v in p) {
      if (v is! num) return null;
      final d = v.toDouble();
      if (d.isNaN || d < 0 || d > 1) return null;
      pts.add(d);
    }
    return BoardStroke(
        id: id, by: by, color: c, width: w.toDouble(), points: pts);
  }

  Map<String, Object> toWire() => {
        'kind': 'stroke',
        'id': id,
        'c': color,
        'w': width,
        // Three decimals are enough on a phone and keep packets small.
        'p': [for (final v in points) (v * 1000).round() / 1000],
      };
}

/// Fewer points for a long line: keeps every n-th point, first and last.
List<double> thinPoints(List<double> pts, {int max = maxStrokePoints}) {
  final n = pts.length ~/ 2;
  if (n <= max) return pts;
  final out = <double>[];
  for (var i = 0; i < max; i++) {
    final k = (i * (n - 1) / (max - 1)).round();
    out
      ..add(pts[k * 2])
      ..add(pts[k * 2 + 1]);
  }
  return out;
}
