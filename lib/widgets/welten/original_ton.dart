// Plays one original recording from an archive: play, pause, jump, with the
// German text beside it.

import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import 'wissen_bausteine.dart';

class OriginalTon extends StatefulWidget {
  const OriginalTon({
    super.key,
    required this.titel,
    required this.ton,
    required this.herkunft,
    required this.url,
    this.lizenz = '',
    this.text = '',
  });

  final String titel;

  /// Address of the recording (mp3, ogg or wav).
  final String ton;
  final String herkunft;
  final String url;
  final String lizenz;

  /// What is said or heard, in German.
  final String text;

  @override
  State<OriginalTon> createState() => _OriginalTonState();
}

class _OriginalTonState extends State<OriginalTon> {
  /// Only one recording at a time, however many are on the page.
  static _OriginalTonState? _active;

  AudioPlayer? _player;
  bool _loading = false;
  bool _failed = false;

  @override
  void dispose() {
    if (_active == this) _active = null;
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<void> _toggle() async {
    final known = _player;
    if (known != null && !_failed) {
      if (known.playing) return known.pause();
      if (known.processingState == ProcessingState.completed) {
        await known.seek(Duration.zero);
      }
      return _start(known);
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    final player = known ?? AudioPlayer();
    _player = player;
    try {
      await player
          .setUrl(widget.ton)
          .timeout(const Duration(seconds: 25));
      if (!mounted) return;
      setState(() => _loading = false);
      await _start(player);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _start(AudioPlayer player) async {
    final other = _active;
    if (other != null && other != this) await other._player?.pause();
    _active = this;
    await player.play();
  }

  String _time(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final player = _player;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (_loading)
            const SizedBox(
                width: 48,
                height: 48,
                child: Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(strokeWidth: 2)))
          else
            StreamBuilder<PlayerState>(
              stream: player?.playerStateStream,
              builder: (_, s) {
                final on = (s.data?.playing ?? false) &&
                    s.data?.processingState != ProcessingState.completed;
                return IconButton(
                  tooltip: on ? 'Pause' : '${widget.titel} abspielen',
                  onPressed: _toggle,
                  icon: Icon(on ? Icons.pause : Icons.play_arrow, size: 19),
                );
              },
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(widget.titel,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ),
        ]),
        if (player != null && !_loading && !_failed)
          StreamBuilder<Duration>(
            stream: player.positionStream,
            builder: (_, s) {
              final all = player.duration ?? Duration.zero;
              final at = s.data ?? Duration.zero;
              if (all <= Duration.zero) return const SizedBox.shrink();
              return Row(children: [
                Expanded(
                  child: Slider(
                    value: at.inMilliseconds
                        .clamp(0, all.inMilliseconds)
                        .toDouble(),
                    max: all.inMilliseconds.toDouble(),
                    semanticFormatterCallback: (v) =>
                        _time(Duration(milliseconds: v.round())),
                    onChanged: (v) =>
                        player.seek(Duration(milliseconds: v.round())),
                  ),
                ),
                Text('${_time(at)} / ${_time(all)}',
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 13)),
              ]);
            },
          ),
        if (_failed)
          const Text(
              'Die Aufnahme ließ sich nicht laden. Tippe noch einmal auf '
              'Abspielen.',
              style: TextStyle(color: Colors.white70, fontSize: 15)),
        if (widget.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(widget.text,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 15, height: 1.45)),
          ),
        QuelleLink(widget.herkunft, widget.url, lizenz: widget.lizenz),
      ]),
    );
  }
}
