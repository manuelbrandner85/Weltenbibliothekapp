// Real oracle throws (tools/blender/oracle_motion.py): plays once and then
// holds the last frame, where card, rune or coins lie still.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../cinematic/wb_remote_asset.dart';
import 'wb_remote_picture.dart';

class WBOracleClip extends StatefulWidget {
  WBOracleClip(
    this.name, {
    Object? run,
    required this.surface,
    required this.fallback,
    required this.semanticLabel,
    this.reversed = false,
    this.onDone,
  }) : super(key: ValueKey('$name-$run'));

  /// File name without ending, e.g. 'tarot_3', 'rune_fehu', 'coins_0_7'.
  final String name;

  /// The empty table, shown until the clip is ready: 'wood' or 'leather'.
  final String surface;

  /// Lies on [surface] if the clip cannot be loaded.
  final Widget fallback;
  final String semanticLabel;
  final bool reversed;
  final VoidCallback? onDone;

  static String _asset(String name) => 'assets/videos/oracle/$name.mp4';

  /// Fetches a clip in advance so that the throw starts without waiting.
  static void preload(String name) =>
      WBRemoteAsset.fileIfNotBundled(_asset(name)).ignore();

  @override
  State<WBOracleClip> createState() => _WBOracleClipState();
}

class _WBOracleClipState extends State<WBOracleClip> {
  VideoPlayerController? _video;
  Timer? _limit;
  bool _failed = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _limit = Timer(const Duration(milliseconds: 3500), _giveUp);
    _load();
  }

  Future<void> _load() async {
    VideoPlayerController? video;
    try {
      video = await WBRemoteAsset.video(WBOracleClip._asset(widget.name));
      await video.initialize();
      if (!mounted || _failed) {
        await video.dispose();
        return;
      }
      _limit?.cancel();
      await video.setVolume(0);
      if (!mounted) {
        await video.dispose();
        return;
      }
      video.addListener(_watch);
      setState(() => _video = video);
      if (MediaQuery.disableAnimationsOf(context)) {
        await video.seekTo(video.value.duration);
        _finish();
      } else {
        await video.play();
      }
    } catch (_) {
      if (_video == null) await video?.dispose();
      _giveUp();
    }
  }

  void _watch() {
    final v = _video?.value;
    if (v == null) return;
    if (v.hasError) {
      _giveUp();
    } else if (v.isCompleted) {
      _finish();
    }
  }

  void _giveUp() {
    if (!mounted || _failed) return;
    _limit?.cancel();
    setState(() => _failed = true);
    _limit = Timer(const Duration(milliseconds: 700), _finish);
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone?.call();
  }

  @override
  void dispose() {
    _limit?.cancel();
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = _failed ? null : _video;
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                alignment: Alignment.center,
                children: [
                  LayoutBuilder(
                    builder: (_, box) => WBRemotePicture(
                      'assets/images/spirit/table_${widget.surface}.webp',
                      width: box.maxWidth,
                      height: box.maxHeight,
                      fit: BoxFit.cover,
                      fallback: const ColoredBox(color: Color(0xFF1C100A)),
                    ),
                  ),
                  if (video != null)
                    Transform.rotate(
                      angle: widget.reversed ? math.pi : 0,
                      child: VideoPlayer(video),
                    ),
                  if (_failed) Center(child: widget.fallback),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
