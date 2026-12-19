// Extras of a private call that hold no widgets and no LiveKit objects, so
// tests can drive them: quick replies, hold, the network guard, the "you are
// muted" hint and the consent for a summary after the call.
//
// Signals between the two phones travel as LiveKit data messages of the type
// [callSignalType]. Older app versions do not know the type and ignore it, so
// nothing breaks for them; they simply never ask or answer.

/// Ready-made answers when declining a call.
const List<String> callQuickReplies = [
  'Rufe gleich zurück',
  'Bin unterwegs',
  'Schreib mir bitte',
];

/// Longest own answer when declining.
const int callReplyMaxLength = 160;

/// A quick reply as it is sent: one line, no control characters, at most
/// [callReplyMaxLength] characters. Null when nothing is left.
String? cleanCallReply(String? raw) {
  if (raw == null) return null;
  final s = raw
      .replaceAll(RegExp(r'[\u0000-\u001f\u007f]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (s.isEmpty) return null;
  final chars = s.runes.toList();
  if (chars.length <= callReplyMaxLength) return s;
  return String.fromCharCodes(chars.take(callReplyMaxLength)).trim();
}

/// Type of all LiveKit data messages of private calls.
const String callSignalType = 'wb_call';

/// Participant attribute that says "this person holds the call".
const String callHoldAttribute = 'wb_hold';

/// True when the attributes of a participant say the call is on hold.
bool holdFromAttributes(Map<String, String>? attributes) =>
    attributes?[callHoldAttribute] == '1';

/// What one call signal means.
enum CallSignalKind {
  /// "May we get a summary after the call?"
  summaryAsk('sum_ask'),

  /// Yes to the question.
  summaryYes('sum_yes'),

  /// No to the question.
  summaryNo('sum_no'),

  /// The summary is off again (taken back by either side).
  summaryStop('sum_stop'),

  /// A piece of the sender's own transcript (only while both agreed).
  summaryText('sum_text');

  const CallSignalKind(this.wire);
  final String wire;

  static CallSignalKind? fromWire(Object? w) {
    for (final k in values) {
      if (k.wire == w) return k;
    }
    return null;
  }
}

/// Longest transcript piece in one data message (LiveKit allows ~15 kB).
const int callSignalMaxText = 2000;

/// One call signal, as it goes over the wire.
class CallSignal {
  const CallSignal(this.kind, {this.text = '', this.atMs = 0});
  final CallSignalKind kind;
  final String text;

  /// For transcript pieces: milliseconds since the call started talking.
  final int atMs;

  Map<String, Object> toJson() => {
        'type': callSignalType,
        'k': kind.wire,
        if (text.isNotEmpty) 't': text,
        if (atMs > 0) 'at': atMs,
      };

  /// Null for anything that is not a valid call signal.
  static CallSignal? fromJson(Object? j) {
    if (j is! Map || j['type'] != callSignalType) return null;
    final kind = CallSignalKind.fromWire(j['k']);
    if (kind == null) return null;
    final raw = j['t'];
    var text = raw is String ? raw : '';
    if (text.length > callSignalMaxText) {
      text = text.substring(0, callSignalMaxText);
    }
    if (kind == CallSignalKind.summaryText && text.trim().isEmpty) return null;
    final at = j['at'];
    return CallSignal(kind,
        text: text,
        atMs: at is num && at.isFinite && at > 0 ? at.toInt() : 0);
  }
}

/// Which of microphone and camera a hold step switches.
class CallHoldStep {
  const CallHoldStep({this.mic = false, this.camera = false});
  final bool mic;
  final bool camera;
  static const none = CallHoldStep();
}

/// Hold: microphone and camera off, back to how they were afterwards.
class CallHold {
  bool _on = false;
  bool _micWasOn = false;
  bool _cameraWasOn = false;

  bool get on => _on;

  /// Puts the call on hold. Returns what has to be switched off now.
  CallHoldStep hold({required bool micOn, required bool cameraOn}) {
    if (_on) return CallHoldStep.none;
    _on = true;
    _micWasOn = micOn;
    _cameraWasOn = cameraOn;
    return CallHoldStep(mic: micOn, camera: cameraOn);
  }

  /// Ends the hold. Returns what has to be switched on again.
  CallHoldStep resume() {
    if (!_on) return CallHoldStep.none;
    _on = false;
    final step = CallHoldStep(mic: _micWasOn, camera: _cameraWasOn);
    _micWasOn = false;
    _cameraWasOn = false;
    return step;
  }
}

/// Connection quality of the own phone, as LiveKit reports it.
enum CallNetQuality { excellent, good, poor, lost, unknown }

/// Bars shown at the top: 3 excellent, 2 good, 1 poor, 0 lost, -1 unknown.
int callNetBars(CallNetQuality q) {
  switch (q) {
    case CallNetQuality.excellent:
      return 3;
    case CallNetQuality.good:
      return 2;
    case CallNetQuality.poor:
      return 1;
    case CallNetQuality.lost:
      return 0;
    case CallNetQuality.unknown:
      return -1;
  }
}

bool _weak(CallNetQuality q) =>
    q == CallNetQuality.poor || q == CallNetQuality.lost;
bool _good(CallNetQuality q) =>
    q == CallNetQuality.good || q == CallNetQuality.excellent;

/// What the call screen does on a tick of the network guard.
enum CallNetAction { none, videoOff, offerVideo }

/// Where the guard stands.
enum CallNetState {
  /// Nothing to show.
  normal,

  /// Weak network: own video was turned off, the sound goes on.
  paused,

  /// The network is good again: video can come back.
  recovered,
}

/// Weak for [poorFor] while the own camera is on: turn the own video off.
/// Good again for [goodFor] afterwards: offer the video back.
class CallNetGuard {
  CallNetGuard({
    this.poorFor = const Duration(seconds: 6),
    this.goodFor = const Duration(seconds: 8),
  });

  final Duration poorFor;
  final Duration goodFor;

  CallNetQuality _quality = CallNetQuality.unknown;
  DateTime? _since;
  CallNetState _state = CallNetState.normal;

  CallNetQuality get quality => _quality;
  CallNetState get state => _state;

  /// Feeds the newest quality.
  void update(CallNetQuality q, DateTime now) {
    final changedKind = _weak(q) != _weak(_quality) ||
        _good(q) != _good(_quality) ||
        _since == null;
    _quality = q;
    if (changedKind) _since = now;
  }

  /// Once a second.
  CallNetAction tick(DateTime now, {required bool cameraOn}) {
    final since = _since;
    final lasted = since == null ? Duration.zero : now.difference(since);
    switch (_state) {
      case CallNetState.normal:
        if (cameraOn && _weak(_quality) && lasted >= poorFor) {
          _state = CallNetState.paused;
          return CallNetAction.videoOff;
        }
        return CallNetAction.none;
      case CallNetState.paused:
        if (cameraOn) {
          // The person turned the camera back on by hand.
          _state = CallNetState.normal;
          return CallNetAction.none;
        }
        if (_good(_quality) && lasted >= goodFor) {
          _state = CallNetState.recovered;
          return CallNetAction.offerVideo;
        }
        return CallNetAction.none;
      case CallNetState.recovered:
        if (cameraOn) {
          _state = CallNetState.normal;
        } else if (_weak(_quality)) {
          _state = CallNetState.paused;
        }
        return CallNetAction.none;
    }
  }

  /// The person took the video back, or chose to stay with sound only.
  void settle() => _state = CallNetState.normal;
}

/// "Du bist stumm": muted, and the microphone hears speech for [needed].
class MuteHintDetector {
  MuteHintDetector({
    this.threshold = 0.04,
    this.needed = const Duration(milliseconds: 1000),
    this.gap = const Duration(milliseconds: 450),
    this.cooldown = const Duration(seconds: 30),
  });

  /// Loudness 0..1 (WebRTC audio level) that counts as speech.
  final double threshold;
  final Duration needed;

  /// A pause shorter than this does not break the speech.
  final Duration gap;

  /// Time before the hint may come back.
  final Duration cooldown;

  DateTime? _start;
  DateTime? _lastLoud;
  DateTime? _quietUntil;

  /// Feeds one level. Returns true exactly when the hint should appear.
  bool feed(double? level, DateTime now, {required bool muted}) {
    if (!muted || level == null) {
      _start = null;
      _lastLoud = null;
      return false;
    }
    if (level >= threshold) {
      _start ??= now;
      _lastLoud = now;
      final quiet = _quietUntil;
      if (now.difference(_start!) >= needed &&
          (quiet == null || !now.isBefore(quiet))) {
        _quietUntil = now.add(cooldown);
        _start = null;
        return true;
      }
    } else if (_lastLoud != null && now.difference(_lastLoud!) > gap) {
      _start = null;
      _lastLoud = null;
    }
    return false;
  }

  /// Hint closed by hand: stay quiet for the cooldown.
  void dismissed(DateTime now) => _quietUntil = now.add(cooldown);
}

/// Where the consent for a summary stands.
enum SummaryConsentState {
  /// Nobody asked.
  off,

  /// I asked, the other side has not answered yet.
  waitingForPeer,

  /// The other side asks me.
  peerAsks,

  /// Both agreed: transcripts are kept on both phones.
  on,

  /// The other side said no.
  declined,
}

/// Summary after the call only when BOTH sides agree. Every method returns
/// the signal to send, or null.
class SummaryConsent {
  SummaryConsentState _state = SummaryConsentState.off;
  SummaryConsentState get state => _state;

  /// True only when both sides agreed.
  bool get active => _state == SummaryConsentState.on;

  /// I switch the summary on (asking, or saying yes to a question).
  CallSignalKind? request() {
    switch (_state) {
      case SummaryConsentState.off:
      case SummaryConsentState.declined:
        _state = SummaryConsentState.waitingForPeer;
        return CallSignalKind.summaryAsk;
      case SummaryConsentState.peerAsks:
        _state = SummaryConsentState.on;
        return CallSignalKind.summaryYes;
      case SummaryConsentState.waitingForPeer:
      case SummaryConsentState.on:
        return null;
    }
  }

  /// I say yes to the other side's question.
  CallSignalKind? accept() =>
      _state == SummaryConsentState.peerAsks ? request() : null;

  /// I say no to the other side's question.
  CallSignalKind? decline() {
    if (_state != SummaryConsentState.peerAsks) return null;
    _state = SummaryConsentState.off;
    return CallSignalKind.summaryNo;
  }

  /// I switch it off again (also takes back my own question).
  CallSignalKind? stop() {
    if (_state != SummaryConsentState.on &&
        _state != SummaryConsentState.waitingForPeer) {
      return null;
    }
    _state = SummaryConsentState.off;
    return CallSignalKind.summaryStop;
  }

  /// A signal from the other side. Returns true when the state changed.
  bool onRemote(CallSignalKind kind) {
    final before = _state;
    switch (kind) {
      case CallSignalKind.summaryAsk:
        if (_state == SummaryConsentState.waitingForPeer) {
          // Both asked at the same moment: both agreed.
          _state = SummaryConsentState.on;
        } else if (_state != SummaryConsentState.on) {
          _state = SummaryConsentState.peerAsks;
        }
      case CallSignalKind.summaryYes:
        if (_state == SummaryConsentState.waitingForPeer) {
          _state = SummaryConsentState.on;
        }
      case CallSignalKind.summaryNo:
        if (_state == SummaryConsentState.waitingForPeer) {
          _state = SummaryConsentState.declined;
        }
      case CallSignalKind.summaryStop:
        _state = SummaryConsentState.off;
      case CallSignalKind.summaryText:
        break;
    }
    return before != _state;
  }

  /// The other person left the call: nothing more can be agreed.
  void peerGone() {
    if (_state != SummaryConsentState.on) _state = SummaryConsentState.off;
  }
}

/// One line of the transcript of a call.
class CallTranscriptLine {
  const CallTranscriptLine(
      {required this.mine, required this.atMs, required this.text});
  final bool mine;
  final int atMs;
  final String text;
}

/// The transcript of one call. Only in the memory of this phone, gone when
/// the call screen closes. Lines are only taken while [allowed] says so.
class CallTranscript {
  CallTranscript({this.maxChars = 24000});
  final int maxChars;
  final List<CallTranscriptLine> _lines = [];
  int _chars = 0;

  List<CallTranscriptLine> get lines => List.unmodifiable(_lines);
  bool get isEmpty => _lines.isEmpty;
  bool get full => _chars >= maxChars;

  /// Adds a line. Returns false when it was not taken.
  bool add({
    required bool mine,
    required int atMs,
    required String text,
    required bool allowed,
  }) {
    final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (!allowed || t.isEmpty || full) return false;
    final room = maxChars - _chars;
    final take = t.length > room ? t.substring(0, room) : t;
    _lines.add(CallTranscriptLine(mine: mine, atMs: atMs, text: take));
    _chars += take.length;
    return true;
  }

  /// "Anna: …" lines in the order they were spoken.
  String forSummary({required String myName, required String peerName}) {
    final sorted = [..._lines]..sort((a, b) => a.atMs.compareTo(b.atMs));
    return sorted
        .map((l) => '${l.mine ? myName : peerName}: ${l.text}')
        .join('\n');
  }

  void clear() {
    _lines.clear();
    _chars = 0;
  }
}
