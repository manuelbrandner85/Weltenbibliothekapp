import 'dart:async';

import 'package:flutter/foundation.dart';

import 'call_api.dart';

/// The sound and picture of a call (LiveKit in the app, a fake in tests).
abstract class CallMedia implements Listenable {
  Future<void> join({
    required String room,
    required bool video,
    required String name,
    String? avatar,
  });
  Future<void> leave();
  bool get connected;

  /// Other people whose sound arrives.
  int get remoteCount;
  bool get micOn;
  bool get cameraOn;
  bool get speakerOn;
  Future<void> toggleMic();
  Future<void> toggleCamera();
  Future<void> setSpeaker(bool on);
  Future<void> flipCamera();
}

enum CallPhase {
  /// Asking the server.
  starting,

  /// The other phone rings.
  ringing,

  /// Answered, the sound connects.
  connecting,

  /// Talking.
  talking,

  /// Over (with [CallSession.endText]).
  ended,
}

/// One call from the first ring to hanging up. Holds no widgets, so the call
/// keeps going while its screen is closed (the bar at the top brings it back).
class CallSession extends ChangeNotifier {
  CallSession({
    required this.api,
    required this.media,
    required this.me,
    required this.myName,
    this.myAvatar,
    this.pollEvery = const Duration(seconds: 2),
    this.giveUpAfter = const Duration(seconds: 50),
  }) {
    media.addListener(_onMedia);
  }

  final CallApi api;
  final CallMedia media;
  final String me;
  final String myName;
  final String? myAvatar;
  final Duration pollEvery;
  final Duration giveUpAfter;

  CallPhase _phase = CallPhase.starting;
  CallPhase get phase => _phase;

  CallInfo? _call;
  CallInfo? get call => _call;

  bool _video = false;
  bool get video => _video;

  bool _outgoing = true;
  bool get outgoing => _outgoing;

  /// Why the call is over, in words for the person.
  String _endText = '';
  String get endText => _endText;

  DateTime? _talkingSince;
  DateTime? get talkingSince => _talkingSince;

  /// Names while nobody has joined yet (the people called, or the caller).
  List<CallMember> _peers = const [];

  /// How long a call stays open after the others' sound stopped.
  static const Duration aloneLimit = Duration(seconds: 30);
  DateTime? _aloneSince;

  Timer? _poll;
  Timer? _giveUp;
  bool _left = false;
  bool _disposed = false;
  bool _hadRemote = false;

  /// The others in the call (with their state), newest view of the server.
  List<CallMember> get others {
    final c = _call;
    if (c == null) return _peers;
    final list = c.others(me);
    return list.isEmpty ? _peers : list;
  }

  /// Who is shown at the top: one name, or "Anna, Ben und 2 weitere".
  String get title {
    final people = others
        .where((m) =>
            m.inCall || m.rings || _phase.index < CallPhase.talking.index)
        .toList();
    final names =
        (people.isEmpty ? others : people).map((m) => m.name).toList();
    if (names.isEmpty) return 'Anruf';
    if (names.length == 1) return names.first;
    if (names.length == 2) return '${names[0]} und ${names[1]}';
    return '${names[0]}, ${names[1]} und ${names.length - 2} weitere';
  }

  bool get isGroup => others.length > 1;

  /// Start a call to [people].
  Future<void> startOutgoing(List<CallMember> people,
      {required bool video}) async {
    _outgoing = true;
    _video = video;
    _peers = people;
    _set(CallPhase.starting);
    try {
      final started =
          await api.start(people.map((p) => p.id).toList(), video: video);
      _call = started.call;
      if (_finishIfOver()) return;
      if (started.reached == 0) {
        await _end(people.length == 1
            ? '${people.first.name} ist gerade nicht erreichbar.'
            : 'Gerade ist niemand erreichbar.');
        return;
      }
      _set(CallPhase.ringing);
      _giveUp = Timer(giveUpAfter, () {
        if (_phase == CallPhase.ringing)
          unawaited(_end(_noAnswerText(), unanswered: _outgoing));
      });
      _startPolling();
      await _joinMedia();
    } on CallError catch (e) {
      await _end(e.message, tellServer: false);
    }
  }

  /// Answer a call that rang on this phone.
  Future<void> answerIncoming(String callId,
      {required bool video, String? peerName, String? peerAvatar}) async {
    _outgoing = false;
    _video = video;
    _peers = [
      CallMember(
          id: '',
          name: peerName ?? 'Anruf',
          avatar: peerAvatar,
          state: 'calling'),
    ];
    _set(CallPhase.connecting);
    try {
      _call = await api.answer(callId, 'accept');
      if (_finishIfOver()) return;
      _startPolling();
      await _joinMedia();
    } on CallError catch (e) {
      await _end(e.message, tellServer: false);
    }
  }

  /// Ring more people into this call.
  Future<String?> addPeople(List<CallMember> people) async {
    final c = _call;
    if (c == null || people.isEmpty) return null;
    try {
      final added = await api.invite(c.id, people.map((p) => p.id).toList());
      _call = added.call;
      notifyListeners();
      if (added.reached == 0) {
        return people.length == 1
            ? '${people.first.name} ist gerade nicht erreichbar.'
            : 'Gerade ist niemand erreichbar.';
      }
      return null;
    } on CallError catch (e) {
      return e.message;
    }
  }

  Future<void> hangUp() => _end('Anruf beendet');

  Future<void> toggleMic() => media.toggleMic();
  Future<void> toggleSpeaker() => media.setSpeaker(!media.speakerOn);
  Future<void> flipCamera() => media.flipCamera();
  Future<void> toggleCamera() async {
    await media.toggleCamera();
    // Turning the camera on during a voice call: the loudspeaker helps.
    if (media.cameraOn && !media.speakerOn) await media.setSpeaker(true);
  }

  Future<void> _joinMedia() async {
    final c = _call;
    if (c == null || _left) return;
    try {
      await media.join(
          room: c.roomName, video: _video, name: myName, avatar: myAvatar);
    } on CallError catch (e) {
      await _end(e.message);
    } catch (_) {
      await _end(
          'Die Verbindung hat nicht geklappt. Bitte versuche es noch einmal.');
    }
  }

  void _onMedia() {
    if (_left) return;
    if (media.remoteCount > 0) {
      _hadRemote = true;
      if (_phase != CallPhase.talking && media.connected) {
        _talkingSince ??= DateTime.now();
        _giveUp?.cancel();
        _set(CallPhase.talking);
        return;
      }
    }
    notifyListeners();
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(pollEvery, (_) => unawaited(_refresh()));
  }

  Future<void> _refresh() async {
    final c = _call;
    if (c == null || _left) return;
    try {
      final now = await api.state(c.id);
      // Hung up or page closed while the answer was on its way.
      if (_left || _disposed) return;
      _call = now;
    } on CallError {
      return; // try again on the next tick
    }
    if (_finishIfOver()) return;
    final others = _call!.others(me);
    if (_phase == CallPhase.ringing &&
        others.any((m) => m.state == 'accepted')) {
      _set(CallPhase.connecting);
      return;
    }
    // Everybody else hung up while I was talking, or their phone went
    // quiet without hanging up (no network, battery empty).
    if (_phase == CallPhase.talking && _hadRemote && media.remoteCount == 0) {
      _aloneSince ??= DateTime.now();
      final gone = !others.any((m) => m.inCall || m.rings);
      if (gone || DateTime.now().difference(_aloneSince!) > aloneLimit) {
        await _end(gone ? 'Anruf beendet' : 'Die Verbindung ist abgebrochen.');
        return;
      }
    } else {
      _aloneSince = null;
    }
    notifyListeners();
  }

  /// True (and ended) when the server says nobody is left to talk to.
  bool _finishIfOver() {
    final c = _call;
    if (c == null) return false;
    final others = c.others(me);
    final someoneThere = others.any((m) => m.inCall || m.rings);
    if (!c.ended && someoneThere) return false;
    if (_phase == CallPhase.talking || _hadRemote) {
      unawaited(_end('Anruf beendet'));
    } else {
      unawaited(_end(_noAnswerText(), unanswered: _outgoing));
    }
    return true;
  }

  String _noAnswerText() {
    final others = _call?.others(me) ?? _peers;
    if (!_outgoing) return 'Der Anruf ist schon vorbei.';
    if (others.length == 1) {
      return switch (others.first.state) {
        'busy' => 'Besetzt – ${others.first.name} telefoniert gerade.',
        'declined' => '${others.first.name} hat abgelehnt.',
        _ => '${others.first.name} hat nicht abgenommen.',
      };
    }
    return 'Niemand hat abgenommen.';
  }

  /// My call rang and nobody took it (no answer, declined, busy).
  bool get unanswered => _unanswered;
  bool _unanswered = false;

  Future<void> _end(String text,
      {bool tellServer = true, bool unanswered = false}) async {
    if (_left) return;
    _unanswered = unanswered;
    _left = true;
    _poll?.cancel();
    _giveUp?.cancel();
    _endText = text;
    _set(CallPhase.ended);
    final c = _call;
    if (tellServer && c != null) {
      try {
        await api.leave(c.id);
      } on CallError {
        // The server ends it by itself when nobody is in the room.
      }
    }
    try {
      await media.leave();
    } catch (_) {/* already gone */}
  }

  void _set(CallPhase p) {
    _phase = p;
    notifyListeners();
  }

  /// Answers of the server may still arrive after the page is gone.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _poll?.cancel();
    _giveUp?.cancel();
    media.removeListener(_onMedia);
    super.dispose();
  }
}
