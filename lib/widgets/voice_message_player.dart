import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:math' as math;

import '../services/chat/voice_wave.dart';
import '../services/phone_sound.dart';

/// Chat Voice Message Player Widget
/// Displays and plays voice messages in chat
class ChatVoicePlayer extends StatefulWidget {
  final String audioUrl;
  final Duration duration;
  final Color accentColor;

  /// Real loudness of the message (voice_wave.dart), null = drawn bars.
  final String? wave;

  /// Several voice messages in a row: the player whose [queueId] is set in
  /// [queue] starts by itself, [onDone] says that this one has ended.
  final ValueNotifier<String?>? queue;
  final String? queueId;
  final VoidCallback? onDone;

  const ChatVoicePlayer({
    super.key,
    required this.audioUrl,
    required this.duration,
    this.accentColor = const Color(0xFFA951FB),
    this.wave,
    this.queue,
    this.queueId,
    this.onDone,
  });

  @override
  State<ChatVoicePlayer> createState() => _ChatVoicePlayerState();
}

class _ChatVoicePlayerState extends State<ChatVoicePlayer> {
  // Only one voice message plays at a time, as in common messengers.
  static _ChatVoicePlayerState? _active;

  // Playback speed, the same for all voice messages, saved on the phone.
  static const List<double> speeds = <double>[1.0, 1.5, 2.0];
  static double _speed = 1.0;
  static bool _speedLoaded = false;
  static const String _speedKey = 'voice_speed_v1';

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _stateSubscription;

  @override
  void initState() {
    super.initState();
    _totalDuration = widget.duration;
    _setupAudioPlayer();
    widget.queue?.addListener(_onQueue);
    if (!_speedLoaded) {
      _speedLoaded = true;
      SharedPreferences.getInstance().then((p) {
        final v = p.getDouble(_speedKey);
        if (v != null && speeds.contains(v)) _speed = v;
        if (mounted) setState(() {});
      }).catchError((Object _) {});
    }
  }

  void _onQueue() {
    if (!mounted || widget.queue?.value != widget.queueId) return;
    widget.queue!.value = null;
    if (!_isPlaying) _togglePlayPause();
  }

  @override
  void didUpdateWidget(ChatVoicePlayer old) {
    super.didUpdateWidget(old);
    if (!identical(old.queue, widget.queue)) {
      old.queue?.removeListener(_onQueue);
      widget.queue?.addListener(_onQueue);
    }
  }

  /// Icon colour on the accent button with enough contrast.
  Color get _onAccent => widget.accentColor.computeLuminance() > 0.40
      ? Colors.black
      : Colors.white;

  static String speedLabel(double v) =>
      v == 1.0 ? '1×' : (v == 1.5 ? '1,5×' : '2×');

  Future<void> _cycleSpeed() async {
    final i = speeds.indexOf(_speed);
    _speed = speeds[(i + 1) % speeds.length];
    setState(() {});
    try {
      if (_isPlaying) await _audioPlayer.setPlaybackRate(_speed);
      final p = await SharedPreferences.getInstance();
      await p.setDouble(_speedKey, _speed);
    } catch (_) {
      // speed stays for this session
    }
  }

  /// Jumps to [fraction] (0 to 1) of the message.
  Future<void> _seekTo(double fraction) async {
    final total = _totalDuration;
    if (total.inMilliseconds <= 0) return;
    final target = Duration(
        milliseconds:
            (total.inMilliseconds * fraction.clamp(0.0, 1.0)).round());
    try {
      if (!_isPlaying && _currentPosition == Duration.zero) {
        await _togglePlayPause();
      }
      await _audioPlayer.seek(target);
      if (mounted) setState(() => _currentPosition = target);
    } catch (_) {
      // seeking is optional; playback keeps going
    }
  }

  @override
  void dispose() {
    if (identical(_active, this)) _active = null;
    widget.queue?.removeListener(_onQueue);
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _stateSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _setupAudioPlayer() {
    // Listen to position changes
    _positionSubscription = _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    });

    // Listen to duration changes
    _durationSubscription = _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) {
        setState(() {
          _totalDuration = duration;
        });
      }
    });

    // Listen to player state changes
    _stateSubscription = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
          _isLoading = false;

          // Auto-stop at end
          if (state == PlayerState.completed) {
            _currentPosition = Duration.zero;
            _isPlaying = false;
          }
        });
        if (state == PlayerState.completed) widget.onDone?.call();
      }
    });
  }

  /// The whole file first: some phones play nothing while it still loads.
  Future<Source> _source() async {
    // A recording that is still on this phone.
    if (!widget.audioUrl.startsWith('http')) {
      return DeviceFileSource(widget.audioUrl);
    }
    try {
      final file = await DefaultCacheManager()
          .getSingleFile(widget.audioUrl)
          .timeout(const Duration(seconds: 25));
      return DeviceFileSource(file.path);
    } catch (_) {
      return UrlSource(widget.audioUrl);
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isLoading) return;
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        final other = _active;
        if (other != null && !identical(other, this)) {
          other._audioPlayer.pause().catchError((_) {});
        }
        _active = this;
        setState(() => _isLoading = true);

        // Without a time limit a dead link would spin forever.
        if (_currentPosition == Duration.zero) {
          final source = await _source();
          if (!mounted || !identical(_active, this)) return;
          // Loud through the loudspeaker, also after a call or livestream.
          await _audioPlayer.setAudioContext(PhoneSound.voiceMessage());
          await _audioPlayer.play(source).timeout(const Duration(seconds: 20));
        } else {
          await _audioPlayer.resume().timeout(const Duration(seconds: 20));
        }
        if (_speed != 1.0) {
          await _audioPlayer.setPlaybackRate(_speed).catchError((Object _) {});
        }
      }
    } catch (e) {
      _audioPlayer.stop().catchError((_) {});
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Sprachnachricht lässt sich nicht abspielen. Prüfe deine Verbindung.'),
            backgroundColor: meldungFehler,
          ),
        );
      }
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalDuration.inMilliseconds > 0
        ? _currentPosition.inMilliseconds / _totalDuration.inMilliseconds
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: WBBoxDecoration(
        color: widget.accentColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.accentColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Play/Pause Button
          Semantics(
            button: true,
            label: _isPlaying
                ? 'Sprachnachricht anhalten'
                : 'Sprachnachricht abspielen',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _togglePlayPause,
              child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.accentColor,
                      shape: BoxShape.circle,
                    ),
                    child: _isLoading
                        ? Padding(
                            padding: const EdgeInsets.all(10),
                            child: CircularProgressIndicator(
                              color: _onAccent,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            color: _onAccent,
                            size: 24,
                          ),
                  )),
            ),
          ),

          const SizedBox(width: 12),

          // Waveform + Duration
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Feature #13: Waveform visualization
                // Tap or drag on the wave to jump in the message.
                LayoutBuilder(
                  builder: (_, box) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) =>
                        _seekTo(d.localPosition.dx / box.maxWidth),
                    onHorizontalDragUpdate: (d) =>
                        _seekTo(d.localPosition.dx / box.maxWidth),
                    child: _WaveformBar(
                      progress: progress.clamp(0.0, 1.0),
                      isPlaying: _isPlaying,
                      accentColor: widget.accentColor,
                      bars: barsOf(widget.wave),
                    ),
                  ),
                ),

                const SizedBox(height: 4),

                // Time Display
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(_currentPosition),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      _formatDuration(_totalDuration),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Playback speed: 1x, 1.5x, 2x
          Semantics(
            button: true,
            label: 'Tempo ${speedLabel(_speed)}, tippen zum Ändern',
            child: InkWell(
              onTap: _cycleSpeed,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 44, minHeight: 36),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: _speed == 1.0
                          ? Colors.white.withValues(alpha: 0.08)
                          : widget.accentColor.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      speedLabel(_speed),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )),
            ),
          ),
        ],
      ),
    );
  }
}

/// Feature #13: Animated waveform bar visualization for voice messages.
/// Uses a seeded pseudo-random bar height profile. Played bars are accent-colored,
/// unplayed bars are dimmed. While playing, near-cursor bars animate with a subtle
/// breathing effect.
class _WaveformBar extends StatefulWidget {
  final double progress; // 0.0–1.0
  final bool isPlaying;
  final Color accentColor;

  /// Real loudness from 0 to 1, null = a drawn profile.
  final List<double>? bars;

  const _WaveformBar(
      {required this.progress,
      required this.isPlaying,
      required this.accentColor,
      this.bars});

  @override
  State<_WaveformBar> createState() => _WaveformBarState();
}

class _WaveformBarState extends State<_WaveformBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  // Fixed waveform profile (36 bars) — seeded so it looks consistent
  static final List<double> _profile = List.generate(36, (i) {
    final r = math.Random(i * 7 + 13);
    return 0.2 + r.nextDouble() * 0.8;
  });

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    if (widget.isPlaying) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_WaveformBar old) {
    super.didUpdateWidget(old);
    if (widget.isPlaying && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.isPlaying && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // As many bars as the bubble has room for: 4 px each, 2 of them drawn.
    return LayoutBuilder(
        builder: (_, box) => _bars(fitBars(
            widget.bars ?? _profile, math.max(8, box.maxWidth ~/ 4))));
  }

  Widget _bars(List<double> profile) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return SizedBox(
          height: 28,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(profile.length, (i) {
              final fraction = i / profile.length;
              final played = fraction <= widget.progress;
              final nearCursor =
                  widget.isPlaying && (fraction - widget.progress).abs() < 0.08;
              final breathe = nearCursor ? (1.0 + _ctrl.value * 0.3) : 1.0;
              final height = (profile[i] * 24 * breathe).clamp(4.0, 28.0);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Center(
                    child: Container(
                      height: height,
                      decoration: WBBoxDecoration(
                        color: played
                            ? widget.accentColor
                            : widget.accentColor.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
