// Meditating or breathing together: the same clock and gong for everybody.

import 'dart:async';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/live_room.dart';
import '../../services/shared_answers.dart';
import '../../services/spirit_sound.dart';
import '../../services/world_today.dart' show two;
import '../../widgets/live/live_picture.dart';

/// Everybody has a minute to join.
const togetherWait = Duration(seconds: 60);

class TogetherScreen extends StatefulWidget {
  const TogetherScreen({
    super.key,
    required this.world,
    required this.start,
    required this.minutes,
    required this.topic,
    this.breathing = false,
  });

  final String world;
  final DateTime start;
  final int minutes;

  /// Topic of the people taking part.
  final String topic;
  final bool breathing;

  @override
  State<TogetherScreen> createState() => _TogetherScreenState();
}

class _TogetherScreenState extends State<TogetherScreen> {
  final _sound = SpiritSound();
  late final _people = SharedAnswers(widget.topic);
  late final Timer _tick;
  late bool _started = _left <= _length;
  late bool _ended = _left <= Duration.zero;

  Duration get _length => Duration(minutes: widget.minutes);
  Duration get _left => widget.start.add(_length).difference(DateTime.now());

  @override
  void initState() {
    super.initState();
    if (!_ended) {
      _people.give('dabei');
      _sound.stayAwake();
    }
    _tick = Timer.periodic(const Duration(milliseconds: 200), (_) => _step());
  }

  void _step() {
    if (_ended) return;
    if (!_started && _left <= _length) {
      _started = true;
      _sound.strike();
    }
    if (_left <= Duration.zero) {
      _ended = true;
      _sound.strike();
      _sound.sleep();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _tick.cancel();
    _sound.dispose();
    _people.dispose();
    super.dispose();
  }

  Widget _middle() {
    const big = TextStyle(
        color: Colors.white, fontSize: 48, fontWeight: FontWeight.w300);
    const text = TextStyle(color: Colors.white, fontSize: 20, height: 1.4);
    if (_ended) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Das war es. Schön, dass du dabei warst.',
              textAlign: TextAlign.center, style: text),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                minimumSize: const Size(160, 52)),
            onPressed: () {
              Navigator.of(context).pop();
              openLive(context, widget.world);
            },
            child: const Text('Jetzt reden'),
          ),
        ],
      );
    }
    if (!_started) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Es geht gleich los. Setz dich bequem hin.',
              textAlign: TextAlign.center, style: text),
          const SizedBox(height: 16),
          PlainText('${(_left - _length).inSeconds + 1}', style: big),
        ],
      );
    }
    final left = _left + const Duration(milliseconds: 999);
    final clock = '${left.inMinutes}:${two(left.inSeconds % 60)}';
    if (!widget.breathing) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PlainText(clock, style: big),
          const SizedBox(height: 16),
          const Text('Atme ruhig. Am Ende hörst du den Gong.',
              textAlign: TextAlign.center, style: text),
        ],
      );
    }
    // Ten seconds per breath, taken from the shared clock: 4 in, 6 out.
    final s = (_length - _left).inMilliseconds / 1000 % 10;
    final breathingIn = s < 4;
    final full = breathingIn ? s / 4 : 1 - (s - 4) / 6;
    final size = 110 + 110 * (1 - math.cos(full * math.pi)) / 2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 230,
          child: Center(
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
                border: Border.all(color: Colors.white70),
              ),
              child: Text(breathingIn ? 'Ein' : 'Aus', style: text),
            ),
          ),
        ),
        const SizedBox(height: 16),
        PlainText(clock, style: text),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: LivePicture.room(
          widget.world,
          shade: 0.45,
          child: SafeArea(
            child: Stack(
              children: [
                Positioned(
                  left: 4,
                  top: 4,
                  child: IconButton(
                    tooltip: 'Zurück',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: _middle(),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ListenableBuilder(
                      listenable: _people,
                      builder: (_, __) => Text(
                        _people.all.length <= 1
                            ? 'Mikrofone sind aus.'
                            : '${_people.all.length} sind dabei. Mikrofone sind aus.',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
