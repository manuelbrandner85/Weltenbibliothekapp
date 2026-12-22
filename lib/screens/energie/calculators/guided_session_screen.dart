import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import '../../../data/guided_sessions.dart';
import '../../../data/spirit_practice.dart';
import '../../../services/practice_audio.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/spirit/uebung_player.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_ambient.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/restriction_gate.dart';

/// Plays one guided session: recorded voice, silence, next step.
/// Without the recordings the voice of the device reads the same text.
/// Pause keeps the place: "Weiter" goes on in the same step.
class GuidedSessionScreen extends StatefulWidget {
  const GuidedSessionScreen({
    super.key,
    required this.session,
    required this.photo,
    this.werkzeug = 'Geführte Meditation',
    this.vorschauPausiert,
  });

  final GuidedSession session;
  final String photo;

  /// Name in "Deine Praxis".
  final String werkzeug;

  /// Opens paused at this step, for preview pictures.
  final int? vorschauPausiert;

  @override
  State<GuidedSessionScreen> createState() => _GuidedSessionScreenState();
}

class _GuidedSessionScreenState extends State<GuidedSessionScreen> {
  final AudioPlayer _voice = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  final PracticeAudio _audio = PracticeAudio();
  WBSound _sound = WBSound.stille;
  bool _running = false;
  bool _finished = false;

  /// The recording of this step is loaded and can go on after a pause.
  bool _recorded = false;

  /// Goes up with every step, so a slow download never talks into the next.
  int _turn = 0;

  GuidedSession get _s => widget.session;

  late final List<UebungSchritt> _schritte = [
    for (final st in _s.steps) UebungSchritt(st.title, st.text, _s.stepSeconds),
  ];

  @override
  void dispose() {
    _turn++;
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

  /// Called by the player: the time runs or stands.
  void _laeuft(bool an) {
    if (an) {
      final weiter = _recorded;
      _audio.begin();
      _playSound(_sound);
      if (weiter) _voice.play().ignore();
    } else {
      _voice.pause().ignore();
      _tts.stop().ignore();
      _audio.hush();
    }
    if (mounted) {
      setState(() {
        _running = an;
        if (an) _finished = false;
      });
    }
  }

  void _schritt(int step) {
    _speak(step);
    if (step + 1 < _s.steps.length) _preload(step + 1);
  }

  void _preload(int step) =>
      WBRemoteAsset.fileIfNotBundled(_s.recording(step)).ignore();

  Future<void> _speak(int step) async {
    final turn = ++_turn;
    _recorded = false;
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
      _recorded = true;
      if (_running) _voice.play().ignore();
    } catch (_) {
      if (turn != _turn) return;
      try {
        await _tts.setLanguage('de-DE');
        await _tts.setSpeechRate(0.42);
        if (turn != _turn || !_running) return;
        await _tts.speak(_s.steps[step].text);
      } catch (_) {
        // No voice on this device: the text stays on the screen.
      }
    }
  }

  void _fertig() {
    _turn++;
    _voice.stop().ignore();
    _tts.stop().ignore();
    _audio.finish().ignore();
    if (mounted) {
      setState(() {
        _running = false;
        _finished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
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
        const SizedBox(height: 20),
        Text(
          _finished ? 'Schön, dass du dir Zeit genommen hast.' : _s.subtitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Mach es dir bequem und hör einfach zu. Mit Pause hältst du an, '
          'Weiter geht an derselben Stelle weiter. Ein Gong sagt dir, wann '
          'es vorbei ist.',
          style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 16),
        UebungPlayer(
          werkzeug: widget.werkzeug,
          schritte: _schritte,
          vorleseSchalter: false,
          klangWahl: false,
          onSchritt: _schritt,
          onLaeuft: _laeuft,
          onFertig: _fertig,
          vorschauPausiert: widget.vorschauPausiert,
        ),
        if (_finished && words != null) ...[
          const SizedBox(height: 16),
          SpiritForYou(
            meaning: words.meaning,
            today: words.today,
            question: words.question,
            source: _s.title,
          ),
        ],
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
