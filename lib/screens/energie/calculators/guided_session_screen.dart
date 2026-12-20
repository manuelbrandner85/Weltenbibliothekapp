import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import '../../../data/guided_sessions.dart';
import '../../../data/spirit_practice.dart';
import '../../../services/practice_audio.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_ambient.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/restriction_gate.dart';

/// Plays one guided session: recorded voice, silence, next step.
/// Without the recordings the voice of the device reads the same text.
class GuidedSessionScreen extends StatefulWidget {
  const GuidedSessionScreen({
    super.key,
    required this.session,
    required this.photo,
  });

  final GuidedSession session;
  final String photo;

  @override
  State<GuidedSessionScreen> createState() => _GuidedSessionScreenState();
}

class _GuidedSessionScreenState extends State<GuidedSessionScreen> {
  final AudioPlayer _voice = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  final PracticeAudio _audio = PracticeAudio();
  WBSound _sound = WBSound.stille;
  Timer? _ticker;
  bool _running = false;
  bool _finished = false;
  int _step = 0;
  PracticeClock _clock = PracticeClock(Duration.zero);

  /// Goes up with every step, so a slow download never talks into the next.
  int _turn = 0;

  GuidedSession get _s => widget.session;

  @override
  void dispose() {
    _turn++;
    _ticker?.cancel();
    _voice.dispose().ignore();
    _tts.stop().ignore();
    _audio.dispose();
    super.dispose();
  }

  Future<void> _playSound(WBSound sound) async {
    // Struck and drummed sounds stay below the voice.
    final ok = await _audio.loop(
      sound,
      volume: sound == WBSound.trommel ? 0.3 : 0.5,
    );
    if (!ok && mounted) {
      WBToast.error(context, 'Der Klang braucht beim ersten Mal Internet.');
    }
  }

  void _pick(WBSound sound) {
    setState(() => _sound = sound);
    if (_running) _playSound(sound);
  }

  void _start() {
    _audio.begin();
    _playSound(_sound);
    _go(0);
  }

  void _go(int step) {
    _ticker?.cancel();
    if (step >= _s.steps.length) {
      _end(finished: true);
      return;
    }
    setState(() {
      _running = true;
      _finished = false;
      _step = step;
      _clock = PracticeClock(Duration(seconds: _s.stepSeconds))..start();
    });
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_clock.secondsLeft() == 0) {
        _go(_step + 1);
      } else {
        setState(() {});
      }
    });
    _speak(step);
    if (step + 1 < _s.steps.length) _preload(step + 1);
  }

  void _preload(int step) =>
      WBRemoteAsset.fileIfNotBundled(_s.recording(step)).ignore();

  Future<void> _speak(int step) async {
    final turn = ++_turn;
    try {
      await _voice.stop();
      await _tts.stop();
    } catch (_) {
      // Nothing was playing.
    }
    if (turn != _turn) return;
    try {
      await wbSetAudio(_voice, _s.recording(step))
          .timeout(const Duration(seconds: 6));
      if (turn != _turn) return;
      _voice.play().ignore();
    } catch (_) {
      if (turn != _turn) return;
      try {
        await _tts.setLanguage('de-DE');
        await _tts.setSpeechRate(0.42);
        if (turn != _turn) return;
        await _tts.speak(_s.steps[step].text);
      } catch (_) {
        // No voice on this device: the text stays on the screen.
      }
    }
  }

  void _end({bool finished = false}) {
    _turn++;
    _ticker?.cancel();
    _voice.stop().ignore();
    _tts.stop().ignore();
    if (finished) {
      _audio.finish().ignore();
    } else {
      _audio.hush();
    }
    setState(() {
      _running = false;
      _finished = finished;
      _step = 0;
    });
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final step = _s.steps[_step];
    final last = _step == _s.steps.length - 1;
    final words = guidedWords[_s.key];
    const grey = TextStyle(color: Colors.white60, fontSize: 14);
    return WBSubPage(
      world: WBWorld.energie,
      title: _s.title,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: WBRemotePicture(
            widget.photo,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
            fallback: const ColoredBox(color: Color(0xFF1A1B1F)),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _running
              ? step.title
              : _finished
                  ? 'Schön, dass du dir Zeit genommen hast.'
                  : _s.subtitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (_finished && words != null)
          SpiritForYou(
            meaning: words.meaning,
            today: words.today,
            question: words.question,
            source: _s.title,
          )
        else
          Text(
            _running
                ? step.text
                : '${_s.minutes} Minuten, ${_s.steps.length} Schritte. Mach '
                    'es dir bequem und hör einfach zu. Ein Gong sagt dir, '
                    'wann es vorbei ist.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        const SizedBox(height: 24),
        if (_running) ...[
          LinearProgressIndicator(
            value: (_step + _clock.progress()) / _s.steps.length,
            backgroundColor: Colors.white12,
          ),
          const SizedBox(height: 8),
          Text(
            'Schritt ${_step + 1} von ${_s.steps.length}, '
            'noch ${clockText(_clock.secondsLeft())}',
            style: grey,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _end,
                  child: const Text('Stoppen'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => _go(_step + 1),
                  child: Text(last ? 'Abschließen' : 'Weiter'),
                ),
              ),
            ],
          ),
        ] else
          FilledButton(
            onPressed: _start,
            child: Text(_finished ? 'Noch einmal' : 'Starten'),
          ),
        const SizedBox(height: 28),
        WBSoundPicker(
          world: WBWorld.energie,
          selected: _sound,
          onSelected: _pick,
        ),
        const SizedBox(height: 20),
        const Text('Gesprochen von einer KI-Stimme.', style: grey),
      ],
    );
  }
}
