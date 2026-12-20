// Runs the extras of one call next to its CallSession: hold, the "you are
// muted" hint, the network guard, the automatic sound route and the summary
// after the call (only when both people agreed).

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

import '../livekit_call_service.dart';
import 'call_ai_api.dart';
import 'call_api.dart' show CallError;
import 'call_extras.dart';
import 'call_mic_pieces.dart';
import 'call_session.dart';

/// What the extras need from the room (LiveKit in the app, a fake in tests).
abstract class CallLink {
  Stream<Map<String, dynamic>> get signals;

  /// Sends a call signal only to [to] (a LiveKit identity), never to the
  /// whole room.
  Future<bool> send(Map<String, Object> data, {required String to});

  /// Identities of the other people in the room right now.
  List<String> get remoteIdentities;
  Future<bool> setHold(bool on);

  /// True when one of the others holds the call.
  bool get peerHolds;
  CallNetQuality get quality;

  /// Own microphone loudness 0..1, also while muted; null if unknown.
  Future<double?> micLevel();
  Future<bool> headset();
  Stream<Object?> get deviceChanges;

  /// Silences (or brings back) the sound of the others for me.
  Future<void> silenceOthers(bool silent);
}

class LiveKitCallLink implements CallLink {
  LiveKitCallLink(this.svc);
  final LiveKitCallService svc;
  final Map<String, double> _volumes = {};

  @override
  Stream<Map<String, dynamic>> get signals => svc.callSignals;
  @override
  Future<bool> send(Map<String, Object> data, {required String to}) =>
      svc.sendCallSignal(data, to: [to]);

  @override
  List<String> get remoteIdentities {
    final r = svc.room;
    if (r == null) return const [];
    return [for (final p in r.remoteParticipants.values) p.identity];
  }

  @override
  Future<bool> setHold(bool on) =>
      svc.setOwnAttribute(callHoldAttribute, on ? '1' : '');

  @override
  bool get peerHolds {
    final r = svc.room;
    if (r == null) return false;
    return r.remoteParticipants.values
        .any((p) => holdFromAttributes(p.attributes));
  }

  @override
  CallNetQuality get quality {
    switch (svc.localConnectionQuality) {
      case lk.ConnectionQuality.excellent:
        return CallNetQuality.excellent;
      case lk.ConnectionQuality.good:
        return CallNetQuality.good;
      case lk.ConnectionQuality.poor:
        return CallNetQuality.poor;
      case lk.ConnectionQuality.lost:
        return CallNetQuality.lost;
      default:
        return CallNetQuality.unknown;
    }
  }

  @override
  Future<double?> micLevel() => svc.localMicSourceLevel();
  @override
  Future<bool> headset() => svc.headsetConnected();
  @override
  Stream<Object?> get deviceChanges => svc.audioDeviceChanges;

  @override
  Future<void> silenceOthers(bool silent) async {
    final r = svc.room;
    if (r == null) return;
    for (final p in r.remoteParticipants.values) {
      final id = p.identity;
      if (silent) {
        _volumes[id] = svc.remoteVolumeOf(id);
        await svc.setRemoteVolume(id, 0);
      } else {
        await svc.setRemoteVolume(id, _volumes.remove(id) ?? 1.0);
      }
    }
  }
}

/// Short notices above the buttons, one at a time.
enum CallNotice {
  none,

  /// Muted while speaking.
  muted,

  /// Weak network: own video is off.
  netVideoOff,

  /// Network good again: video can come back.
  netRecovered,

  /// The other person asks for a summary.
  summaryAsk,
}

class CallExtras extends ChangeNotifier {
  CallExtras({
    required this.session,
    required this.link,
    this.ai,
    this.pieces,
    this.onEnded,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  /// Called once when the call is over (also with its screen closed).
  final void Function(CallExtras extras)? onEnded;
  bool _ended = false;

  final CallSession session;
  final CallLink link;
  final CallAiApi? ai;
  final CallMicPieces? pieces;
  final DateTime Function() _now;

  final CallHold hold = CallHold();
  final CallNetGuard net = CallNetGuard();
  final MuteHintDetector muteDetector = MuteHintDetector();
  final SummaryConsent consent = SummaryConsent();
  final CallTranscript transcript = CallTranscript();

  StreamSubscription<Map<String, dynamic>>? _signalSub;
  StreamSubscription<Object?>? _deviceSub;
  Timer? _tick;
  Timer? _level;
  bool _started = false;
  bool _disposed = false;
  bool _routed = false;
  bool _manualRoute = false;

  CallNotice _notice = CallNotice.none;
  CallNotice get notice => _notice;

  bool _peerOnHold = false;
  bool get peerOnHold => _peerOnHold;

  bool _headset = false;

  /// A headset plays the call.
  bool get headset => _headset;

  /// Both still agreed when the call ended (only then a summary).
  bool _wantedAtEnd = false;
  bool get summaryWanted => _ended ? _wantedAtEnd : consent.active;

  /// Summary only works in a call of two.
  bool get summaryPossible => !session.isGroup && session.others.length == 1;

  /// LiveKit identity of the one other person, when exactly that person is
  /// in the room. Summary signals are only taken from and sent to it.
  String? get peerIdentity {
    if (!summaryPossible) return null;
    final peer = session.others.first.id;
    final ids = link.remoteIdentities;
    if (ids.length != 1) return null;
    final id = ids.first;
    return id == peer || id == 'anon-$peer' ? id : null;
  }

  int get netBars => callNetBars(net.quality);

  DateTime? _recordStart;

  /// Since when the other person is missing in the room while the summary
  /// was agreed. Hanging up looks like this until the server ends the call.
  DateTime? _peerGoneSince;
  static const Duration peerGoneLimit = Duration(seconds: 6);

  /// Counts up whenever the transcript is dropped, so that a piece still on
  /// its way to the AI never lands in a later agreement.
  int _epoch = 0;
  int _pending = 0;

  /// Starts watching. Call once the call screen is attached.
  void start() {
    if (_started) return;
    _started = true;
    session.addListener(_onSession);
    _signalSub = link.signals.listen(_onSignal);
    try {
      _deviceSub = link.deviceChanges.listen((_) => unawaited(_route()));
    } catch (_) {/* no device events on this platform */}
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    _level = Timer.periodic(
        const Duration(milliseconds: 300), (_) => unawaited(_onLevel()));
  }

  bool get _talking => session.phase == CallPhase.talking;

  void _onSession() {
    if (_ended || session.phase != CallPhase.ended) {
      _syncPieces();
      return;
    }
    _ended = true;
    _wantedAtEnd = consent.active && summaryPossible;
    if (!_wantedAtEnd) transcript.clear();
    _tick?.cancel();
    _level?.cancel();
    _signalSub?.cancel();
    _deviceSub?.cancel();
    try {
      session.removeListener(_onSession);
    } catch (_) {/* already gone */}
    if (hold.on) hold.resume();
    unawaited(_stopPieces());
    final cb = onEnded;
    if (cb != null) {
      cb(this);
    } else {
      dispose();
    }
  }

  void _set(CallNotice n) {
    if (_notice == n) return;
    _notice = n;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // ── Sound route ─────────────────────────────────────────────────────────

  /// Bluetooth or a headset first; otherwise the loudspeaker for video and
  /// the earpiece for voice. A choice of the person wins until the next
  /// device change.
  Future<void> _route({bool fromDevice = true}) async {
    if (!_talking && session.phase != CallPhase.connecting) return;
    final hs = await link.headset();
    final changed = hs != _headset;
    _headset = hs;
    if (fromDevice && !changed && _routed) return;
    if (_manualRoute && !changed) return;
    _manualRoute = false;
    _routed = true;
    final wantSpeaker = !hs && (session.video || session.media.cameraOn);
    if (session.media.speakerOn != wantSpeaker) {
      await session.media.setSpeaker(wantSpeaker);
    }
    _notify();
  }

  /// The speaker button: the person decides by hand.
  Future<void> toggleSpeaker() async {
    _manualRoute = true;
    await session.toggleSpeaker();
    _notify();
  }

  // ── Hold ─────────────────────────────────────────────────────────────────

  Future<void> toggleHold() async {
    if (!hold.on) {
      final step = hold.hold(
          micOn: session.media.micOn, cameraOn: session.media.cameraOn);
      _notify();
      if (step.mic) await session.toggleMic();
      if (step.camera) await session.media.toggleCamera();
      await link.setHold(true);
      await link.silenceOthers(true);
      await _stopPieces();
    } else {
      final step = hold.resume();
      _notify();
      await link.setHold(false);
      await link.silenceOthers(false);
      if (step.mic && !session.media.micOn) await session.toggleMic();
      if (step.camera && !session.media.cameraOn) {
        await session.media.toggleCamera();
      }
    }
    _notify();
  }

  // ── Mute hint ────────────────────────────────────────────────────────────

  Future<void> _onLevel() async {
    if (!_talking || hold.on) return;
    final muted = !session.media.micOn;
    if (!muted) {
      muteDetector.feed(null, _now(), muted: false);
      if (_notice == CallNotice.muted) _set(CallNotice.none);
      return;
    }
    final level = await link.micLevel();
    if (muteDetector.feed(level, _now(), muted: !session.media.micOn) &&
        _notice == CallNotice.none) {
      _set(CallNotice.muted);
    }
  }

  /// "Ton an" in the hint.
  Future<void> unmuteFromHint() async {
    _set(CallNotice.none);
    if (!session.media.micOn) await session.toggleMic();
  }

  void dismissNotice() {
    if (_notice == CallNotice.muted) muteDetector.dismissed(_now());
    if (_notice == CallNotice.netVideoOff ||
        _notice == CallNotice.netRecovered) {
      net.settle();
    }
    _set(CallNotice.none);
  }

  // ── Network guard ────────────────────────────────────────────────────────

  void _onTick() {
    if (_disposed) return;
    final now = _now();
    if (_talking && !_routed) unawaited(_route(fromDevice: false));
    net.update(link.quality, now);
    final holds = link.peerHolds;
    var changed = false;
    if (holds != _peerOnHold) {
      _peerOnHold = holds;
      changed = true;
    }
    if (!_talking) {
      if (changed) _notify();
      return;
    }
    if (_checkPeer(now)) changed = true;
    final before = netBars;
    switch (net.tick(now, cameraOn: session.media.cameraOn)) {
      case CallNetAction.videoOff:
        unawaited(session.media.toggleCamera());
        _set(CallNotice.netVideoOff);
        return;
      case CallNetAction.offerVideo:
        _set(CallNotice.netRecovered);
        return;
      case CallNetAction.none:
        break;
    }
    if (net.state == CallNetState.normal &&
        (_notice == CallNotice.netVideoOff ||
            _notice == CallNotice.netRecovered)) {
      _set(CallNotice.none);
      return;
    }
    if (changed || before != netBars) _notify();
    _syncPieces();
  }

  /// "Video an" after the network recovered.
  Future<void> videoBack() async {
    net.settle();
    _set(CallNotice.none);
    if (!session.media.cameraOn) await session.media.toggleCamera();
  }

  // ── Summary ──────────────────────────────────────────────────────────────

  Future<void> _sendKind(CallSignalKind? k) async {
    final to = peerIdentity;
    if (k == null || to == null) return;
    await link.send(CallSignal(k).toJson(), to: to);
  }

  /// A third person joined or the other one left: the summary ends. Only a
  /// hang-up (the call itself ends within [peerGoneLimit]) keeps what both
  /// agreed to; nothing is recorded meanwhile. Somebody who comes back has
  /// to agree again. Returns true when the summary ended.
  bool _checkPeer(DateTime now) {
    final goneSince = _peerGoneSince;
    if (consent.state == SummaryConsentState.off) {
      _peerGoneSince = null;
      return false;
    }
    if (peerIdentity != null) {
      if (goneSince == null) return false;
      _endSummary();
      unawaited(_sendKind(CallSignalKind.summaryStop));
      return true;
    }
    if (consent.active && summaryPossible && link.remoteIdentities.isEmpty) {
      if (goneSince == null) {
        _peerGoneSince = now;
        return false;
      }
      if (now.difference(goneSince) < peerGoneLimit) return false;
    }
    _endSummary();
    return true;
  }

  void _dropTranscript() {
    _epoch++;
    transcript.clear();
  }

  /// Consent is gone (taken back, declined, a third person, the other one
  /// left): nothing is recorded any more and what was written is dropped.
  void _endSummary() {
    // Both sides see the same room, so the other phone ends it too.
    consent.peerGone();
    if (consent.state == SummaryConsentState.on) consent.stop();
    _peerGoneSince = null;
    _dropTranscript();
    if (_notice == CallNotice.summaryAsk) _notice = CallNotice.none;
    unawaited(_stopPieces());
  }

  /// The switch "Zusammenfassung nach dem Anruf".
  Future<void> toggleSummary() async {
    if (!summaryPossible || peerIdentity == null) return;
    if (consent.state == SummaryConsentState.on ||
        consent.state == SummaryConsentState.waitingForPeer) {
      final k = consent.stop();
      _dropTranscript();
      await _stopPieces();
      await _sendKind(k);
    } else {
      final k = consent.request();
      if (_notice == CallNotice.summaryAsk) _notice = CallNotice.none;
      await _sendKind(k);
    }
    _syncPieces();
    _notify();
  }

  Future<void> acceptSummary() async {
    if (!summaryPossible || peerIdentity == null) {
      _endSummary();
      _notify();
      return;
    }
    final k = consent.accept();
    _set(CallNotice.none);
    await _sendKind(k);
    _syncPieces();
    _notify();
  }

  Future<void> declineSummary() async {
    final k = consent.decline();
    _set(CallNotice.none);
    await _sendKind(k);
    _dropTranscript();
    _notify();
  }

  void _onSignal(Map<String, dynamic> raw) {
    // Only the one other person of a call of two; who sent it comes from
    // LiveKit, not from the message.
    final from = raw['from'];
    final peer = peerIdentity;
    if (peer == null || from != peer) return;
    final s = CallSignal.fromJson(raw);
    if (s == null) return;
    if (s.kind == CallSignalKind.summaryText) {
      transcript.add(
          mine: false, atMs: s.atMs, text: s.text, allowed: consent.active);
      return;
    }
    final changed = consent.onRemote(s.kind);
    if (consent.state == SummaryConsentState.peerAsks) {
      _set(CallNotice.summaryAsk);
    } else if (_notice == CallNotice.summaryAsk) {
      _set(CallNotice.none);
    }
    if (!consent.active) {
      _dropTranscript();
      unawaited(_stopPieces());
    }
    _syncPieces();
    if (changed) _notify();
  }

  /// Records while both agreed, the call runs, my microphone is on and the
  /// call is not on hold.
  void _syncPieces() {
    final p = pieces;
    if (p == null || ai == null) return;
    final want = consent.active &&
        peerIdentity != null &&
        _talking &&
        session.media.micOn &&
        !hold.on &&
        !transcript.full;
    if (want && !p.running) {
      _recordStart ??= _now();
      unawaited(p.start(_onPiece));
    } else if (!want && p.running) {
      unawaited(_stopPieces());
    }
  }

  Future<void> _stopPieces() async {
    final p = pieces;
    if (p != null && p.running) await p.stop();
  }

  int _sinceStart() {
    final t = session.talkingSince ?? _recordStart ?? _now();
    final ms = _now().difference(t).inMilliseconds;
    return ms < 1 ? 1 : ms;
  }

  void _onPiece(Uint8List bytes, int _) {
    final api = ai;
    final id = session.call?.id;
    if (api == null || id == null || !consent.active) return;
    final at = _sinceStart();
    final epoch = _epoch;
    _pending++;
    unawaited(() async {
      try {
        final text = await api.transcribe(id, bytes);
        final to = peerIdentity;
        if (text.isEmpty || !consent.active || epoch != _epoch) return;
        if (to == null) return;
        if (transcript.add(mine: true, atMs: at, text: text, allowed: true)) {
          final piece = text.length > callSignalMaxText
              ? text.substring(0, callSignalMaxText)
              : text;
          // Only to the other person, never to the whole room.
          await link.send(
              CallSignal(CallSignalKind.summaryText, text: piece, atMs: at)
                  .toJson(),
              to: to);
        }
      } on CallError {
        // A piece less; the summary works with the rest.
      } catch (_) {/* same */} finally {
        _pending--;
      }
    }());
  }

  /// After hanging up: the last piece, then the summary. Null when no
  /// summary was agreed or nothing was said.
  Future<String?> finish({
    required String myName,
    required String peerName,
  }) async {
    if (!summaryWanted) {
      transcript.clear();
      return null;
    }
    await _stopPieces();
    // Wait briefly for pieces still on their way to the AI.
    for (var i = 0; i < 50 && _pending > 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    final api = ai;
    final id = session.call?.id;
    if (api == null || id == null) return null;
    if (transcript.isEmpty) {
      throw const CallError(
          'Im Gespräch wurde nichts erkannt, darum gibt es keine Zusammenfassung.');
    }
    try {
      return await api.summarize(
          id, transcript.forSummary(myName: myName, peerName: peerName));
    } finally {
      transcript.clear();
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    try {
      session.removeListener(_onSession);
    } catch (_) {/* already gone */}
    _tick?.cancel();
    _level?.cancel();
    _signalSub?.cancel();
    _deviceSub?.cancel();
    transcript.clear();
    final p = pieces;
    if (p is FlutterSoundMicPieces) unawaited(p.close());
    super.dispose();
  }
}
