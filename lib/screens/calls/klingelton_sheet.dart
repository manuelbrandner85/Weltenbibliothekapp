// Choosing the ringtone for incoming calls, with a button to listen to each.
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../services/calls/call_tones.dart';
import 'call_sheets.dart' show CallInk;

/// Plays a tone in the settings. Swapped for a quiet one in tests.
abstract class TonePlayer {
  Future<void> play(String asset);
  Future<void> stop();
  Future<void> dispose();
}

class _AudioTonePlayer implements TonePlayer {
  AudioPlayer? _p;

  @override
  Future<void> play(String asset) async {
    final p = _p ??= AudioPlayer();
    await p.stop();
    await p.play(AssetSource(asset));
  }

  @override
  Future<void> stop() async => _p?.stop();

  @override
  Future<void> dispose() async => _p?.dispose();
}

class KlingeltonSheet extends StatefulWidget {
  const KlingeltonSheet({super.key, this.player, this.initial});

  final TonePlayer? player;

  /// For previews; otherwise the saved choice is read.
  final CallTone? initial;

  @override
  State<KlingeltonSheet> createState() => _KlingeltonSheetState();
}

class _KlingeltonSheetState extends State<KlingeltonSheet> {
  late final TonePlayer _player = widget.player ?? _AudioTonePlayer();
  CallTone? _chosen;
  String? _playing;
  String? _problem;

  @override
  void initState() {
    super.initState();
    _chosen = widget.initial;
    if (_chosen == null) {
      CallTones.chosen().then((t) {
        if (mounted) setState(() => _chosen = t);
      });
    }
  }

  @override
  void dispose() {
    unawaited(_player.stop().then((_) => _player.dispose()));
    super.dispose();
  }

  Future<void> _choose(CallTone t) async {
    setState(() {
      _chosen = t;
      _problem = null;
    });
    try {
      await CallTones.choose(t);
    } catch (_) {
      if (mounted) {
        setState(() => _problem = 'Konnte nicht gespeichert werden.');
      }
    }
  }

  Future<void> _listen(CallTone t) async {
    final asset = t.asset;
    if (asset == null) return;
    if (_playing == t.id) {
      setState(() => _playing = null);
      await _player.stop();
      return;
    }
    setState(() {
      _playing = t.id;
      _problem = null;
    });
    try {
      await _player.play(asset);
    } catch (_) {
      if (mounted) {
        setState(() {
          _playing = null;
          _problem = 'Der Ton lässt sich gerade nicht abspielen.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Klingelton',
                style: TextStyle(
                    color: CallInk.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
                'So klingelt es, wenn dich jemand anruft – auch bei '
                'gesperrtem Handy.',
                style: TextStyle(
                    color: CallInk.text3, fontSize: 13.5, height: 1.4)),
          ),
        ),
        for (final t in CallTones.all) _row(t),
        if (_problem != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Text(_problem!,
                style: const TextStyle(color: CallInk.missed, fontSize: 13.5)),
          ),
      ]),
    );
  }

  Widget _row(CallTone t) {
    final on = _chosen?.id == t.id;
    final playing = _playing == t.id;
    return Semantics(
      selected: on,
      button: true,
      label: '${t.name}${on ? ', gewählt' : ''}',
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _choose(t),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
            child: Row(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: on ? CallInk.gold : CallInk.text3, width: 2),
                ),
                child: on
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                              color: CallInk.gold, shape: BoxShape.circle),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Text(t.name,
                            style: TextStyle(
                                color: on ? CallInk.gold : CallInk.text,
                                fontSize: 16,
                                fontWeight:
                                    on ? FontWeight.w600 : FontWeight.w500)),
                      ),
                      const SizedBox(height: 2),
                      Text(t.note,
                          style: const TextStyle(
                              color: CallInk.text3, fontSize: 13)),
                    ]),
              ),
              if (!t.phone)
                IconButton(
                  tooltip: playing ? '${t.name} anhalten' : '${t.name} anhören',
                  onPressed: () => _listen(t),
                  style: IconButton.styleFrom(
                    backgroundColor:
                        playing ? CallInk.goldSoft : CallInk.raised,
                    foregroundColor: playing ? CallInk.gold : CallInk.text2,
                    minimumSize: const Size(48, 48),
                  ),
                  icon: Icon(
                      playing ? Icons.stop_rounded : Icons.play_arrow_rounded),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
