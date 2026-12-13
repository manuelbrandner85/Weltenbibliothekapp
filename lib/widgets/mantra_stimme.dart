// Plays how a mantra sounds. Only there when a recording exists.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:just_audio/just_audio.dart';

import '../data/mantras_extended.dart';
import '../data/voice_lines.dart';
import 'wb/wb_ambient.dart';

/// Recordings of mantras are stored under their id, not under their text.
String mantraStimme(MantraEntry m) => 'mantra:${m.id}';

class MantraStimmeButton extends StatefulWidget {
  const MantraStimmeButton(this.mantra, {super.key});

  final MantraEntry mantra;

  @override
  State<MantraStimmeButton> createState() => _MantraStimmeButtonState();
}

class _MantraStimmeButtonState extends State<MantraStimmeButton> {
  AudioPlayer? _player;
  bool _laedt = false;
  String? _fehler;

  @override
  void dispose() {
    _player?.dispose().ignore();
    super.dispose();
  }

  Future<void> _spiele() async {
    if (_laedt) return;
    setState(() {
      _laedt = true;
      _fehler = null;
    });
    final player = _player ??= AudioPlayer();
    try {
      await player.stop();
      await wbSetAudio(player, voiceFile(mantraStimme(widget.mantra)))
          .timeout(const Duration(seconds: 20));
      if (!mounted) return;
      player.play().ignore();
    } catch (_) {
      if (mounted) {
        setState(() => _fehler =
            'Die Aufnahme ließ sich nicht laden. Prüf deine Verbindung.');
      }
    } finally {
      if (mounted) setState(() => _laedt = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!hasVoice(mantraStimme(widget.mantra))) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: _laedt ? null : _spiele,
          icon: const Icon(Icons.volume_up_rounded),
          label: Text(_laedt ? 'Lädt …' : 'Aussprache anhören'),
        ),
        Text(
          _fehler ?? 'Gesprochen von einer KI-Stimme.',
          style: const TextStyle(color: Colors.white60, fontSize: 14),
        ),
      ],
    );
  }
}
