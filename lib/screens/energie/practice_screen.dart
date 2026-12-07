// A short guided practice with clock, gong, voice and background sound.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/practice_audio.dart';
import '../../utils/wb_toast.dart';
import '../../widgets/wb/wb_ambient.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';

class PracticeStep {
  const PracticeStep(this.title, this.text, this.seconds);
  final String title;
  final String text;
  final int seconds;
}

class SpiritPracticeScreen extends StatefulWidget {
  const SpiritPracticeScreen({
    super.key,
    required this.title,
    required this.steps,
    required this.closing,
    this.picture,
    this.breath = false,
  });

  final String title;
  final List<PracticeStep> steps;

  /// Shown after the last step.
  final Widget closing;

  /// Stays on top, for example the shape to look at.
  final Widget? picture;

  /// Shows when to breathe in (4 seconds) and out (6 seconds).
  final bool breath;

  @override
  State<SpiritPracticeScreen> createState() => _SpiritPracticeScreenState();
}

class _SpiritPracticeScreenState extends State<SpiritPracticeScreen> {
  final PracticeAudio _audio = PracticeAudio();
  WBSound _sound = WBSound.stille;
  Timer? _ticker;
  Timer? _firstWords;
  PracticeClock? _clock;
  int _step = 0;
  bool _aloud = true;
  bool _finished = false;

  bool get _started => _clock != null;

  @override
  void dispose() {
    _ticker?.cancel();
    _firstWords?.cancel();
    _audio.dispose();
    super.dispose();
  }

  Future<void> _needsNet(Future<bool> sound) async {
    if (!await sound && mounted) {
      WBToast.error(context, 'Der Klang braucht beim ersten Mal Internet.');
    }
  }

  void _start() {
    _audio.begin();
    _needsNet(_audio.strike());
    _audio.loop(_sound).ignore();
    _go(0);
  }

  void _go(int step) {
    _firstWords?.cancel();
    if (step >= widget.steps.length) {
      _ticker?.cancel();
      _audio.finish().ignore();
      setState(() {
        _clock = null;
        _finished = true;
      });
      return;
    }
    final running = _clock?.running ?? true;
    setState(() {
      _finished = false;
      _step = step;
      _clock = PracticeClock(Duration(seconds: widget.steps[step].seconds));
      if (running) _clock!.start();
    });
    if (!running) return;
    _tick();
    if (step == 0) {
      // The gong first, then the voice.
      _firstWords = Timer(const Duration(seconds: 4), _speak);
    } else {
      _speak();
    }
  }

  void _tick() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_clock!.secondsLeft() == 0) {
        _go(_step + 1);
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _speak() async {
    if (!_aloud) return;
    final s = widget.steps[_step];
    final ok = await _audio.speak('${s.title}. ${s.text}');
    if (ok || !mounted) return;
    setState(() => _aloud = false);
    WBToast.info(context, 'Auf diesem Gerät gibt es keine Vorlesestimme.');
  }

  void _pause() {
    _ticker?.cancel();
    _firstWords?.cancel();
    _audio.hush();
    setState(() => _clock!.pause());
  }

  void _resume() {
    _audio.begin();
    _audio.loop(_sound).ignore();
    setState(() => _clock!.start());
    _tick();
    _speak();
  }

  void _pick(WBSound sound) {
    setState(() => _sound = sound);
    if (_clock?.running ?? false) _needsNet(_audio.loop(sound));
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final step = steps[_step];
    final minutes = (steps.fold(0, (s, e) => s + e.seconds) / 60).ceil();
    final running = _clock?.running ?? false;
    final left = _clock?.secondsLeft() ?? 0;
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.5);
    const grey = TextStyle(color: Colors.white60, fontSize: 14);
    return WBSubPage(
      world: WBWorld.energie,
      title: widget.title,
      children: [
        if (widget.picture != null) ...[
          SizedBox(height: 260, child: widget.picture),
          const SizedBox(height: 20),
        ],
        Text(
          _started
              ? step.title
              : _finished
                  ? 'Geschafft. Lass es kurz nachwirken.'
                  : '$minutes ${minutes == 1 ? 'Minute' : 'Minuten'}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (_started) ...[
          Text(step.text, style: text),
          if (widget.breath && running) ...[
            const SizedBox(height: 12),
            Text(
              _clock!.elapsed() % 10 < 4 ? 'Einatmen' : 'Ausatmen',
              style: const TextStyle(color: Color(0xFFC79AFF), fontSize: 20),
            ),
          ],
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: _clock!.progress(),
            backgroundColor: Colors.white12,
          ),
          const SizedBox(height: 8),
          Text(
            steps.length == 1
                ? 'Noch ${clockText(left)}'
                : 'Schritt ${_step + 1} von ${steps.length}, '
                    'noch ${clockText(left)}',
            style: grey,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: running ? _pause : _resume,
                  child: Text(running ? 'Pause' : 'Fortsetzen'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => _go(_step + 1),
                  child: Text(
                      _step == steps.length - 1 ? 'Abschließen' : 'Weiter'),
                ),
              ),
            ],
          ),
        ] else ...[
          if (_finished) ...[
            widget.closing,
            const SizedBox(height: 16),
          ] else ...[
            Text(
              steps.length == 1
                  ? step.text
                  : '${steps.length} Schritte. Ein Gong sagt dir Anfang und '
                      'Ende an, auch wenn der Bildschirm dunkel wird.',
              style: text,
            ),
            const SizedBox(height: 20),
          ],
          FilledButton(
            onPressed: _start,
            child: Text(_finished ? 'Noch einmal' : 'Starten'),
          ),
        ],
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Anleitung vorlesen',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          value: _aloud,
          onChanged: (on) {
            setState(() => _aloud = on);
            if (!on) {
              _audio.silenceVoice();
            } else if (running) {
              _speak();
            }
          },
        ),
        const SizedBox(height: 8),
        WBSoundPicker(
          world: WBWorld.energie,
          selected: _sound,
          onSelected: _pick,
        ),
      ],
    );
  }
}
