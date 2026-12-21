import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:io' if (dart.library.html) '../stubs/dart_io_stub.dart';
import 'package:path_provider/path_provider.dart';

import '../services/chat/voice_wave.dart';
import '../services/live_audio_state.dart';
import '../services/phone_sound.dart';
import '../services/voice_message_sender.dart' show VoiceRecording;

export '../services/voice_message_sender.dart' show VoiceRecording;

/// Opens the recorder sheet. Returns the recording, or null when cancelled.
Future<VoiceRecording?> showVoiceRecorderSheet(BuildContext context) {
  return showModalBottomSheet<VoiceRecording>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const AndroidVoiceRecorder(),
  );
}

/// Deletes a recording file once it was sent or dropped.
Future<void> deleteVoiceRecording(String path) async {
  try {
    final f = File(path);
    if (await f.exists()) await f.delete();
  } catch (_) {
    // A leftover temp file is harmless.
  }
}

/// Voice message recorder, works like in common messengers:
/// hold the button to record and let go to send, slide left to cancel,
/// or tap once to start and tap "Senden" to finish.
/// Pops the sheet with a [VoiceRecording], or with null when cancelled.
class AndroidVoiceRecorder extends StatefulWidget {
  const AndroidVoiceRecorder({super.key});

  /// Longest recording. AAC at 64 kbit/s keeps this far below the 10 MB
  /// upload limit of the worker.
  static const maxDuration = Duration(minutes: 5);

  /// Shorter recordings are dropped (accidental taps).
  static const minDuration = Duration(seconds: 1);

  /// True when the phone reported no sound at all for the whole recording.
  /// Phones that report nothing are trusted.
  static bool isSilent(List<double> decibels) =>
      decibels.length >= 8 && decibels.every((d) => d <= 0);

  /// How far the finger must slide left to cancel.
  static const cancelDistance = 90.0;

  @override
  State<AndroidVoiceRecorder> createState() => _AndroidVoiceRecorderState();
}

const _gold = Color(0xFFEBBE3A);

class _AndroidVoiceRecorderState extends State<AndroidVoiceRecorder> {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  StreamSubscription<RecordingDisposition>? _progressSub;
  bool _ready = false;
  bool _permissionDenied = false;
  String? _initError;
  bool _recording = false;
  bool _holding = false; // started by long press
  bool _fingerDown = false;
  final Stopwatch _clock = Stopwatch();
  Timer? _ticker;
  bool _finishing = false;
  double _slide = 0;
  Duration _elapsed = Duration.zero;
  final List<double> _levels = [];
  final List<double> _loudness = [];
  String? _path;
  String? _hint;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _progressSub?.cancel();
    _ticker?.cancel();
    if (_recording) {
      // Sheet closed by swipe or back button: drop the unfinished recording.
      _recorder.stopRecorder().then((_) => _deleteFile()).catchError((_) {});
    }
    _recorder.closeRecorder();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      final status = await Permission.microphone.request();
      if (!mounted) return;
      if (!status.isGranted) {
        setState(() => _permissionDenied = true);
        return;
      }
      await _recorder.openRecorder();
      await _recorder
          .setSubscriptionDuration(const Duration(milliseconds: 100));
      _progressSub = _recorder.onProgress?.listen(_onProgress);
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) {
        setState(() => _initError =
            'Das Mikrofon lässt sich nicht starten. Schließe andere Apps, '
                'die es nutzen, und versuche es nochmal.');
      }
    }
  }

  void _onProgress(RecordingDisposition d) {
    if (!mounted || !_recording) return;
    _loudness.add(d.decibels ?? 0);
    // Decibels are roughly 0..120; map to 0..1 for the level bars.
    final level = ((d.decibels ?? 0) / 100).clamp(0.05, 1.0);
    setState(() {
      _levels.add(level);
      if (_levels.length > 48) _levels.removeAt(0);
    });
  }

  // The clock, not the recorder callback, measures the length: some devices
  // send no progress events.
  void _tick(Timer _) {
    if (!mounted || !_recording) return;
    setState(() => _elapsed = _clock.elapsed);
    if (_clock.elapsed >= AndroidVoiceRecorder.maxDuration) _finish();
  }

  Future<void> _start({required bool holding}) async {
    if (!_ready || _recording || _finishing) return;
    _loudness.clear();
    try {
      // A call or livestream before can have left the microphone off.
      await PhoneSound.openMicrophone();
      if (!LiveAudioState.active) await PhoneSound.normal();
      final dir = await getTemporaryDirectory();
      _path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.aac';
      await _recorder.startRecorder(
        toFile: _path,
        codec: Codec.aacADTS,
        sampleRate: 44100,
        bitRate: 64000,
        numChannels: 1,
      );
      _clock
        ..reset()
        ..start();
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(milliseconds: 200), _tick);
      if (!mounted) return;
      setState(() {
        _recording = true;
        _holding = holding;
        _slide = 0;
        _elapsed = Duration.zero;
        _levels.clear();
        _hint = null;
      });
      // Finger already lifted while the recorder was starting.
      if (holding && !_fingerDown) _finish();
    } catch (e) {
      if (mounted) {
        setState(() => _hint = 'Aufnahme konnte nicht starten. Tippe nochmal.');
      }
    }
  }

  Future<void> _finish() async {
    if (!_recording || _finishing) return;
    _finishing = true;
    _ticker?.cancel();
    _clock.stop();
    final elapsed = _clock.elapsed;
    try {
      await _recorder.stopRecorder();
    } catch (_) {
      // The file is still checked below.
    }
    _recording = false;
    if (!mounted) return;
    if (elapsed < AndroidVoiceRecorder.minDuration || _path == null) {
      await _deleteFile();
      if (!mounted) return;
      setState(() {
        _finishing = false;
        _holding = false;
        _elapsed = Duration.zero;
        _levels.clear();
        _hint = 'Zu kurz. Halte den Knopf gedrückt, solange du sprichst.';
      });
      return;
    }
    if (AndroidVoiceRecorder.isSilent(_loudness)) {
      await _deleteFile();
      if (!mounted) return;
      setState(() {
        _finishing = false;
        _holding = false;
        _elapsed = Duration.zero;
        _levels.clear();
        _hint = 'Dein Mikrofon hat nichts aufgenommen. Beende Anrufe und '
            'andere Apps mit Mikrofon und versuche es nochmal.';
      });
      return;
    }
    Navigator.of(context)
        .pop(VoiceRecording(_path!, elapsed, wave: waveOf(_loudness)));
  }

  Future<void> _cancel() async {
    if (_finishing) return;
    _finishing = true;
    _ticker?.cancel();
    _clock.stop();
    if (_recording) {
      try {
        await _recorder.stopRecorder();
      } catch (_) {
        // Nothing to keep.
      }
      _recording = false;
      await _deleteFile();
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _deleteFile() async {
    final p = _path;
    if (p == null) return;
    try {
      final f = File(p);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // A leftover temp file is harmless.
    }
  }

  String _format(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const WBBoxDecoration(
          color: Color(0xFF16130F),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              _recording ? 'Aufnahme läuft' : 'Sprachnachricht',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            if (_permissionDenied)
              _PermissionHint(onClose: () => Navigator.of(context).pop())
            else if (_initError != null)
              _Message(text: _initError!)
            else ...[
              _LevelBars(levels: _levels, active: _recording),
              const SizedBox(height: 8),
              Text(
                _format(_elapsed),
                style: TextStyle(
                  color: _recording ? _gold : Colors.white54,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _hint ??
                    (_recording
                        ? (_holding
                            ? '‹ Zum Abbrechen nach links wischen'
                            : 'Tippe auf Senden, wenn du fertig bist')
                        : 'Gedrückt halten und sprechen. Loslassen sendet.\n'
                            'Oder einmal tippen zum Starten.'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color:
                      _hint != null ? Colors.orange.shade200 : Colors.white60,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              _buildControls(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    if (!_ready) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: CircularProgressIndicator(color: _gold),
      );
    }
    final cancelling =
        _holding && _slide <= -AndroidVoiceRecorder.cancelDistance * 0.6;
    final mic = GestureDetector(
      onTap: () {
        if (!_recording) _start(holding: false);
      },
      onLongPressStart: (_) {
        _fingerDown = true;
        _start(holding: true);
      },
      onLongPressMoveUpdate: (d) {
        if (!_holding) return;
        setState(() => _slide = d.offsetFromOrigin.dx.clamp(-200.0, 0.0));
        if (d.offsetFromOrigin.dx <= -AndroidVoiceRecorder.cancelDistance) {
          _cancel();
        }
      },
      onLongPressEnd: (_) {
        _fingerDown = false;
        if (_holding) _finish();
      },
      child: Transform.translate(
        offset: Offset(_slide, 0),
        child: Semantics(
          button: true,
          label: 'Aufnehmen',
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: _holding ? 92 : 76,
            height: _holding ? 92 : 76,
            decoration: BoxDecoration(
              color: cancelling ? Colors.red.shade700 : _gold,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _recording ? Icons.mic : Icons.mic_rounded,
              color: const Color(0xFF16130F),
              size: 36,
            ),
          ),
        ),
      ),
    );

    if (_recording && !_holding) {
      // Tap mode: explicit buttons, nothing happens by accident.
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton.icon(
            onPressed: _cancel,
            icon: const Icon(Icons.delete_outline, color: Colors.white70),
            label: const Text('Verwerfen',
                style: TextStyle(color: Colors.white70)),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: const Color(0xFF16130F),
            ),
            onPressed: _finish,
            icon: const Icon(Icons.send_rounded),
            label: const Text('Senden'),
          ),
        ],
      );
    }
    return Column(
      children: [
        mic,
        if (!_recording) ...[
          const SizedBox(height: 12),
          TextButton(
            onPressed: _cancel,
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white70)),
          ),
        ],
      ],
    );
  }
}

class _LevelBars extends StatelessWidget {
  final List<double> levels;
  final bool active;
  const _LevelBars({required this.levels, required this.active});

  @override
  Widget build(BuildContext context) {
    const count = 32;
    final shown =
        levels.length > count ? levels.sublist(levels.length - count) : levels;
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final idx = i - (count - shown.length);
          final v = idx >= 0 ? shown[idx] : 0.05;
          return Container(
            width: 4,
            height: 4 + v * 40,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: WBBoxDecoration(
              color: active
                  ? _gold.withValues(alpha: 0.4 + v * 0.6)
                  : Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  const _Message({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 15)),
    );
  }
}

class _PermissionHint extends StatelessWidget {
  final VoidCallback onClose;
  const _PermissionHint({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _Message(
          text: 'Für Sprachnachrichten braucht die App dein Mikrofon. '
              'Erlaube es in den Einstellungen.',
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton(
              onPressed: onClose,
              child: const Text('Schließen',
                  style: TextStyle(color: Colors.white70)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: const Color(0xFF16130F),
              ),
              onPressed: () => openAppSettings(),
              child: const Text('Einstellungen öffnen'),
            ),
          ],
        ),
      ],
    );
  }
}
