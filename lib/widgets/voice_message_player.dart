import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import 'dart:math' as math;

/// Chat Voice Message Player Widget
/// Displays and plays voice messages in chat
class ChatVoicePlayer extends StatefulWidget {
  final String audioUrl;
  final Duration duration;
  final Color accentColor;

  const ChatVoicePlayer({
    super.key,
    required this.audioUrl,
    required this.duration,
    this.accentColor = const Color(0xFFA951FB),
  });

  @override
  State<ChatVoicePlayer> createState() => _ChatVoicePlayerState();
}

class _ChatVoicePlayerState extends State<ChatVoicePlayer> {
  // Only one voice message plays at a time, as in common messengers.
  static _ChatVoicePlayerState? _active;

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
  }

  @override
  void dispose() {
    if (identical(_active, this)) _active = null;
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
      }
    });
  }

  Future<void> _togglePlayPause() async {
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
          await _audioPlayer
              .play(UrlSource(widget.audioUrl))
              .timeout(const Duration(seconds: 20));
        } else {
          await _audioPlayer.resume().timeout(const Duration(seconds: 20));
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
            backgroundColor: Colors.red,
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
          GestureDetector(
            onTap: _togglePlayPause,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: widget.accentColor,
                shape: BoxShape.circle,
              ),
              child: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 24,
                    ),
            ),
          ),

          const SizedBox(width: 12),

          // Waveform + Duration
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Feature #13: Waveform visualization
                _WaveformBar(
                  progress: progress.clamp(0.0, 1.0),
                  isPlaying: _isPlaying,
                  accentColor: widget.accentColor,
                ),

                const SizedBox(height: 4),

                // Time Display
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(_currentPosition),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      _formatDuration(_totalDuration),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Voice Icon
          Icon(
            Icons.graphic_eq,
            color: widget.accentColor,
            size: 20,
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

  const _WaveformBar(
      {required this.progress,
      required this.isPlaying,
      required this.accentColor});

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
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return SizedBox(
          height: 28,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(_profile.length, (i) {
              final fraction = i / _profile.length;
              final played = fraction <= widget.progress;
              final nearCursor =
                  widget.isPlaying && (fraction - widget.progress).abs() < 0.08;
              final breathe = nearCursor ? (1.0 + _ctrl.value * 0.3) : 1.0;
              final height = (_profile[i] * 24 * breathe).clamp(4.0, 28.0);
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
