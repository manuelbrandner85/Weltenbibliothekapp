import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:audioplayers/audioplayers.dart'
    if (dart.library.html) '../stubs/audioplayers_stub.dart';
import 'dart:async';

import '../services/practice_audio.dart';
import 'spirit_for_you.dart';

/// 🎵 FREQUENCY AUDIO PLAYER WIDGET
/// Plays healing frequency audio files (432 Hz, 528 Hz, etc.)
class FrequencyAudioPlayer extends StatefulWidget {
  final String frequencyHz;
  final Color accentColor;
  final int durationMinutes;

  const FrequencyAudioPlayer({
    super.key,
    required this.frequencyHz,
    required this.accentColor,
    required this.durationMinutes,
  });

  @override
  State<FrequencyAudioPlayer> createState() => _FrequencyAudioPlayerState();
}

class _FrequencyAudioPlayerState extends State<FrequencyAudioPlayer>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isPlaying = false;
  bool _isLoading = false;
  bool _finished = false;
  double _volume = 0.7;

  final PracticeAudio _awake = PracticeAudio();
  Timer? _sessionTimer;
  late PracticeClock _clock = _newClock();

  PracticeClock _newClock() =>
      PracticeClock(Duration(minutes: widget.durationMinutes));

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for playing state
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _audioPlayer.dispose();
    _awake.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    if (!_isPlaying) return _playFrequency();
    _sessionTimer?.cancel();
    _pulseController.stop();
    _awake.hush();
    setState(() {
      _clock.pause();
      _isPlaying = false;
    });
    await _audioPlayer.pause();
  }

  Future<void> _playFrequency() async {
    setState(() => _isLoading = true);
    try {
      await _audioPlayer.setVolume(_volume);
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer
          .play(AssetSource('audio/frequency_${widget.frequencyHz}hz.mp3'));
      if (!mounted) return;
      _awake.begin();
      _pulseController.repeat(reverse: true);
      _sessionTimer?.cancel();
      _sessionTimer =
          Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
      setState(() {
        _clock.start();
        _isPlaying = true;
        _isLoading = false;
        _finished = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Abspielen. Bitte erneut versuchen.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _tick() {
    final left = _clock.secondsLeft();
    if (left == 0) {
      _stopSession(finished: true);
      return;
    }
    if (left < 15) {
      _audioPlayer.setVolume(fadedVolume(_volume, left)).ignore();
    }
    setState(() {});
  }

  Future<void> _stopSession({bool finished = false}) async {
    _sessionTimer?.cancel();
    _pulseController.stop();
    _awake.hush();
    setState(() {
      _isPlaying = false;
      _finished = finished;
      _clock = _newClock();
    });
    await _audioPlayer.stop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        color: widget.accentColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: widget.accentColor.withValues(alpha: 0.3), width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Frequency Visualization
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _isPlaying ? _pulseAnimation.value : 1.0,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.accentColor.withValues(alpha: 0.2),
                    border: Border.all(color: widget.accentColor, width: 3),
                    boxShadow: _isPlaying
                        ? [
                            BoxShadow(
                              color: widget.accentColor.withValues(alpha: 0.5),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.frequencyHz,
                          style: TextStyle(
                            color: widget.accentColor,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Hz',
                          style: TextStyle(
                            color: widget.accentColor.withValues(alpha: 0.8),
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          // Session Timer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: WBBoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.timer, color: widget.accentColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  clockText(_clock.secondsLeft()),
                  style: TextStyle(
                    color: widget.accentColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Play/Pause Button
          _isLoading
              ? CircularProgressIndicator(color: widget.accentColor)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Play/Pause Button
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: widget.accentColor.withValues(alpha: 0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: IconButton(
                        iconSize: 48,
                        icon: Icon(
                          _isPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          color: widget.accentColor,
                        ),
                        onPressed: _togglePlayPause,
                      ),
                    ),

                    const SizedBox(width: 24),

                    // Stop Button
                    if (_isPlaying)
                      IconButton(
                        tooltip: 'Stopp',
                        iconSize: 36,
                        icon: Icon(
                          Icons.stop_circle,
                          color: Colors.red.withValues(alpha: 0.8),
                        ),
                        onPressed: _stopSession,
                      ),
                  ],
                ),

          const SizedBox(height: 16),

          // Volume Slider
          Row(
            children: [
              Icon(Icons.volume_down,
                  color: widget.accentColor.withValues(alpha: 0.7), size: 20),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: widget.accentColor,
                    inactiveTrackColor:
                        widget.accentColor.withValues(alpha: 0.2),
                    thumbColor: widget.accentColor,
                    overlayColor: widget.accentColor.withValues(alpha: 0.2),
                  ),
                  child: Slider(
                    value: _volume,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (value) async {
                      setState(() => _volume = value);
                      await _audioPlayer.setVolume(value);
                    },
                  ),
                ),
              ),
              Icon(Icons.volume_up, color: widget.accentColor, size: 20),
            ],
          ),
          if (_finished) ...[
            const SizedBox(height: 16),
            SpiritForYou(
              meaning: 'Du hast ${widget.durationMinutes} Minuten lang '
                  '${widget.frequencyHz} Hz gehört. Wichtig ist, ob es dir '
                  'jetzt besser geht als vorher.',
              today: 'Bleib noch eine Minute still sitzen, bevor du wieder '
                  'zum Handy greifst.',
              question: 'Was hat sich beim Zuhören verändert?',
              source: 'Frequenzen',
            ),
          ],
        ],
      ),
    );
  }
}
