// Voice messages right in the message bar: hold the microphone and talk,
// let go to send, swipe up to lock, swipe left to throw it away. Locked
// recordings can be listened to before they are sent. One tap starts a
// locked recording, for everybody who cannot hold a button.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../services/chat/voice_wave.dart';
import '../../services/live_audio_state.dart';
import '../../services/phone_sound.dart';
import '../../services/voice_message_sender.dart' show VoiceRecording;
import '../android_voice_recorder.dart'
    show AndroidVoiceRecorder, deleteVoiceRecording;
import '../voice_message_player.dart' show ChatVoicePlayer;
import 'chat_world_style.dart';

/// The microphone of the phone. Tests put their own in place.
abstract class VoiceMic {
  /// True when recording is allowed.
  Future<bool> allowed();

  /// Starts and returns the file; [level] gets decibels while it runs.
  Future<String> start(void Function(double decibels) level);
  Future<void> stop();
  Future<void> close();
}

class PhoneVoiceMic implements VoiceMic {
  final FlutterSoundRecorder _rec = FlutterSoundRecorder();
  StreamSubscription<RecordingDisposition>? _sub;
  bool _open = false;

  @override
  Future<bool> allowed() async {
    if (await Permission.microphone.isGranted) return true;
    return (await Permission.microphone.request()).isGranted;
  }

  @override
  Future<String> start(void Function(double decibels) level) async {
    if (!_open) {
      await _rec.openRecorder();
      await _rec.setSubscriptionDuration(const Duration(milliseconds: 100));
      _open = true;
    }
    // A call or livestream before can have left the microphone off.
    await PhoneSound.openMicrophone();
    if (!LiveAudioState.active) await PhoneSound.normal();
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.aac';
    await _sub?.cancel();
    _sub = _rec.onProgress?.listen((d) => level(d.decibels ?? 0));
    await _rec.startRecorder(
      toFile: path,
      codec: Codec.aacADTS,
      sampleRate: 44100,
      bitRate: 64000,
      numChannels: 1,
    );
    return path;
  }

  @override
  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    await _rec.stopRecorder();
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    if (_open) await _rec.closeRecorder();
  }
}

enum VoiceHoldState { idle, holding, locked, review }

class VoiceHoldController extends ChangeNotifier {
  VoiceHoldController({
    required this.onSend,
    required this.onHint,
    VoiceMic? mic,
    this.mayStart,
  }) : _mic = mic ?? PhoneVoiceMic();

  final Future<void> Function(VoiceRecording recording) onSend;

  /// Short sentence for the person.
  final void Function(String text) onHint;

  /// False stops a new recording, e.g. while the last one is being sent.
  final bool Function()? mayStart;
  final VoiceMic _mic;

  static const lockDistance = 64.0;
  static const cancelDistance = 96.0;

  VoiceHoldState _state = VoiceHoldState.idle;
  VoiceHoldState get state => _state;
  bool get active => _state != VoiceHoldState.idle;
  bool get recording =>
      _state == VoiceHoldState.holding || _state == VoiceHoldState.locked;

  final Stopwatch _clock = Stopwatch();
  Timer? _ticker;
  Duration get elapsed => _clock.elapsed;
  final List<double> _loud = [];

  /// Newest levels from 0 to 1 for the running wave.
  List<double> get levels => [
        for (final d
            in _loud.length > 40 ? _loud.sublist(_loud.length - 40) : _loud)
          ((d - 25) / 55).clamp(0.06, 1.0),
      ];

  /// How far the finger is to the left (negative) and up (negative).
  Offset slide = Offset.zero;
  VoiceRecording? _done;
  VoiceRecording? get done => _done;
  String? _path;
  bool _fingerDown = false;
  bool _busy = false;
  bool _closed = false;

  Future<void> press() async {
    _fingerDown = true;
    await _begin(VoiceHoldState.holding);
  }

  /// Hands-free from the start.
  Future<void> tap() => _begin(VoiceHoldState.locked);

  Future<void> _begin(VoiceHoldState mode) async {
    if (active || _busy || !(mayStart?.call() ?? true)) return;
    _busy = true;
    try {
      final before = DateTime.now();
      if (!await _mic.allowed()) {
        onHint('Für Sprachnachrichten braucht die App dein Mikrofon. '
            'Erlaube es in den Einstellungen deines Handys.');
        return;
      }
      // The question of the phone took the finger away from the button.
      if (mode == VoiceHoldState.holding && !_fingerDown) {
        if (DateTime.now().difference(before).inMilliseconds > 600) {
          onHint('Jetzt geht es: Halte das Mikrofon und sprich.');
        }
        return;
      }
      _loud.clear();
      slide = Offset.zero;
      _path = await _mic.start((d) {
        _loud.add(d);
        _tell();
      });
      if (_closed) {
        await _drop();
        return;
      }
      _clock
        ..reset()
        ..start();
      _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (_clock.elapsed >= AndroidVoiceRecorder.maxDuration) {
          unawaited(review());
        } else {
          _tell();
        }
      });
      _state = mode;
      HapticFeedback.selectionClick();
      _tell();
    } catch (e) {
      onHint('Die Aufnahme konnte nicht starten. Schließe andere Apps, die '
          'das Mikrofon nutzen, und versuche es noch einmal.');
    } finally {
      _busy = false;
    }
    // Finger already lifted while the recorder was starting.
    if (_state == VoiceHoldState.holding && !_fingerDown) await release();
  }

  void move(Offset fromStart) {
    if (_state != VoiceHoldState.holding) return;
    slide = Offset(fromStart.dx.clamp(-160.0, 0.0),
        fromStart.dy.clamp(-lockDistance, 0.0));
    if (fromStart.dx <= -cancelDistance) {
      HapticFeedback.mediumImpact();
      unawaited(discard());
    } else if (fromStart.dy <= -lockDistance) {
      HapticFeedback.mediumImpact();
      _state = VoiceHoldState.locked;
      slide = Offset.zero;
      _tell();
    } else {
      _tell();
    }
  }

  Future<void> release() async {
    _fingerDown = false;
    if (_state == VoiceHoldState.holding) await send();
  }

  /// Stops the microphone. Null (and a hint) when there is nothing to keep.
  Future<VoiceRecording?> _finish() async {
    _ticker?.cancel();
    _clock.stop();
    try {
      await _mic.stop();
    } catch (_) {
      // The length and the levels below decide.
    }
    final path = _path;
    if (path == null) return null;
    if (_clock.elapsed < AndroidVoiceRecorder.minDuration) {
      onHint('Zu kurz. Halte das Mikrofon gedrückt, solange du sprichst.');
    } else if (AndroidVoiceRecorder.isSilent(_loud)) {
      onHint('Dein Mikrofon hat nichts aufgenommen. Beende Anrufe und andere '
          'Apps mit Mikrofon und versuche es noch einmal.');
    } else {
      _path = null;
      return VoiceRecording(path, _clock.elapsed, wave: waveOf(_loud));
    }
    await _drop();
    return null;
  }

  Future<void> _drop() async {
    final p = _path;
    _path = null;
    if (p != null) await deleteVoiceRecording(p);
  }

  /// Stop and listen before sending.
  Future<void> review() async {
    if (!recording || _busy) return;
    _busy = true;
    _done = await _finish();
    _busy = false;
    _state = _done == null ? VoiceHoldState.idle : VoiceHoldState.review;
    _tell();
  }

  Future<void> send() async {
    if (!active || _busy) return;
    _busy = true;
    final rec = _done ?? await _finish();
    _done = null;
    _state = VoiceHoldState.idle;
    _busy = false;
    _tell();
    if (rec != null) await onSend(rec);
  }

  Future<void> discard() async {
    if (!active || _busy) return;
    _busy = true;
    final wasRecording = recording;
    _ticker?.cancel();
    _clock.stop();
    _state = VoiceHoldState.idle;
    slide = Offset.zero;
    _tell();
    if (wasRecording) {
      try {
        await _mic.stop();
      } catch (_) {/* nothing to keep */}
      await _drop();
    }
    final d = _done;
    _done = null;
    if (d != null) await deleteVoiceRecording(d.path);
    _busy = false;
  }

  void _tell() {
    if (!_closed) notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    _ticker?.cancel();
    unawaited(() async {
      if (recording) {
        try {
          await _mic.stop();
        } catch (_) {/* nothing to keep */}
      }
      await _drop();
      final d = _done;
      if (d != null) await deleteVoiceRecording(d.path);
      await _mic.close();
    }());
    super.dispose();
  }
}

String voiceClock(Duration d) =>
    '${d.inMinutes}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

/// Left part of the message bar while a voice message is being made.
class VoiceHoldPanel extends StatelessWidget {
  const VoiceHoldPanel(
      {super.key, required this.controller, required this.style});
  final VoiceHoldController controller;
  final ChatWorldStyle style;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final bin = IconButton(
      tooltip: 'Verwerfen',
      onPressed: c.discard,
      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF8A80)),
    );
    if (c.state == VoiceHoldState.review && c.done != null) {
      return Row(children: [
        bin,
        Expanded(
          child: ChatVoicePlayer(
            key: ValueKey(c.done!.path),
            audioUrl: c.done!.path,
            duration: c.done!.duration,
            wave: c.done!.wave,
            accentColor: style.nameColor,
          ),
        ),
      ]);
    }
    final holding = c.state == VoiceHoldState.holding;
    return SizedBox(
      height: 48,
      child: Row(children: [
        if (holding)
          const Padding(
            padding: EdgeInsets.only(left: 14, right: 10),
            child: Icon(Icons.mic_rounded, color: Color(0xFFFF6B5E), size: 20),
          )
        else
          bin,
        Text(voiceClock(c.elapsed),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()])),
        const SizedBox(width: 12),
        Expanded(
          child: holding
              ? Transform.translate(
                  offset: Offset(c.slide.dx / 2, 0),
                  child: const Row(children: [
                    Icon(Icons.chevron_left, color: Colors.white70, size: 20),
                    Flexible(
                      child: Text('Wischen verwirft',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(color: Colors.white70, fontSize: 14)),
                    ),
                  ]),
                )
              : CustomPaint(
                  size: const Size.fromHeight(28),
                  painter: _LiveWave(c.levels, style.nameColor),
                ),
        ),
        if (!holding)
          IconButton(
            tooltip: 'Anhalten und anhören',
            onPressed: c.review,
            icon: Icon(Icons.stop_rounded, color: style.nameColor),
          ),
      ]),
    );
  }
}

class _LiveWave extends CustomPainter {
  _LiveWave(this.levels, this.color);
  final List<double> levels;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 40;
    final step = size.width / count;
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (step * 0.5).clamp(1.5, 4.0);
    for (var i = 0; i < count; i++) {
      final at = levels.length - count + i;
      final v = at < 0 ? 0.06 : levels[at];
      final h = (v * size.height).clamp(3.0, size.height);
      final x = (i + 0.5) * step;
      canvas.drawLine(Offset(x, (size.height - h) / 2),
          Offset(x, (size.height + h) / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_LiveWave old) => true;
}

/// The round button at the right end of the bar. It stays the same widget
/// while the bar changes, so the finger never loses it.
class VoiceHoldButton extends StatelessWidget {
  const VoiceHoldButton({
    super.key,
    required this.controller,
    required this.style,
    this.onSendText,
    this.enabled = true,
  });
  final VoiceHoldController controller;
  final ChatWorldStyle style;

  /// Set while there is text: the button sends it instead of recording.
  final VoidCallback? onSendText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final holding = c.state == VoiceHoldState.holding;
    final sends = onSendText != null ||
        c.state == VoiceHoldState.locked ||
        c.state == VoiceHoldState.review;
    final label = sends
        ? 'Senden'
        : 'Sprachnachricht. Halten zum Sprechen, tippen für freihändig';
    return Semantics(
      button: true,
      label: label,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: !enabled
            ? null
            : () {
                if (onSendText != null) {
                  onSendText!();
                } else if (c.active) {
                  c.send();
                } else {
                  c.tap();
                }
              },
        onLongPressStart: !enabled
            ? null
            : (_) {
                if (!sends) unawaited(c.press());
              },
        onLongPressMoveUpdate:
            !enabled ? null : (d) => c.move(d.localOffsetFromOrigin),
        onLongPressEnd: !enabled ? null : (_) => unawaited(c.release()),
        onLongPressCancel: !enabled ? null : () => unawaited(c.release()),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: holding ? 48 : 40,
              height: holding ? 48 : 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: enabled ? style.accent : Colors.white24,
              ),
              child: Icon(sends ? Icons.send_rounded : Icons.mic_rounded,
                  size: 20,
                  color: style.accent.computeLuminance() > 0.4
                      ? const Color(0xFF16130F)
                      : Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floats above the microphone while it is held: swipe up to lock.
class VoiceLockHint extends StatelessWidget {
  const VoiceLockHint(
      {super.key, required this.controller, required this.style});
  final VoiceHoldController controller;
  final ChatWorldStyle style;

  @override
  Widget build(BuildContext context) {
    if (controller.state != VoiceHoldState.holding) {
      return const SizedBox.shrink();
    }
    final near = controller.slide.dy < -VoiceHoldController.lockDistance / 2;
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: style.otherBubble.withValues(alpha: 1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: style.otherBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.lock_rounded,
              size: 18, color: near ? style.nameColor : Colors.white70),
          const SizedBox(width: 8),
          Text('Hochwischen: freihändig',
              style: TextStyle(
                  color: near ? style.nameColor : Colors.white70,
                  fontSize: 13)),
        ]),
      ),
    );
  }
}
