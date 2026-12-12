// A deity that seems present: the light-being portrait breathes with a calm
// glow and a few drifting light motes, and reacts to the conversation:
// resting, listening while the reader types, thinking while the answer is
// on its way, and speaking while its voice plays (the glow follows the
// rhythm of the words).
//
// Stage 2: if the Pages site lists video loops for this deity in
// goetter/videos/manifest.json ({"<gott_id>": ["ruhe","zuhoeren","sprechen"]}),
// they play muted and loop inside the portrait and cross-fade on a change of
// state. Without manifest, file or network it simply stays stage 1.
//
// With "reduce motion" switched on in the system, nothing moves; the glow
// only changes softly with the state.

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

import '../cinematic/wb_remote_asset.dart';
import '../god_aura_avatar.dart';
import '../wb/wb_emoji_icon.dart';

enum GottZustand { ruhe, zuhoeren, nachdenken, sprechen }

/// Video loop name for a state; thinking uses the listening loop.
String videoZustand(GottZustand z) => switch (z) {
      GottZustand.ruhe => 'ruhe',
      GottZustand.zuhoeren => 'zuhoeren',
      GottZustand.nachdenken => 'zuhoeren',
      GottZustand.sprechen => 'sprechen',
    };

String goetterVideoUrl(String gottId, String zustand) =>
    '${WBRemoteAsset.pagesBase}/goetter/videos/${gottId}_$zustand.mp4';

/// Video loops per deity from the Pages manifest. Empty when it is missing.
class GoetterVideos {
  GoetterVideos._();

  static Future<Map<String, Set<String>>>? _manifest;

  /// Overrides the manifest, e.g. in tests. Null resets.
  static Map<String, Set<String>>? testManifest;

  static Future<Map<String, Set<String>>> manifest({http.Client? client}) {
    final fixed = testManifest;
    if (fixed != null) return Future.value(fixed);
    return _manifest ??= _load(client ?? http.Client());
  }

  static Future<Map<String, Set<String>>> _load(http.Client client) async {
    try {
      final res = await client
          .get(Uri.parse(
              '${WBRemoteAsset.pagesBase}/goetter/videos/manifest.json'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return const {};
      return parseManifest(utf8.decode(res.bodyBytes));
    } catch (_) {
      return const {};
    }
  }

  /// Reads {"zeus": ["ruhe","sprechen"]}; unknown states are ignored.
  static Map<String, Set<String>> parseManifest(String raw) {
    try {
      final data = jsonDecode(raw);
      if (data is! Map) return const {};
      const known = {'ruhe', 'zuhoeren', 'sprechen'};
      return {
        for (final e in data.entries)
          if (e.value is List)
            '${e.key}': {
              for (final s in e.value as List)
                if (known.contains('$s')) '$s',
            },
      };
    } catch (_) {
      return const {};
    }
  }
}

/// Loudness 0..1 of speech at [t] since it began, derived from the words of
/// [text]: one pulse per syllable, a short pause between words. Used when no
/// real amplitude is available.
double sprechRhythmus(String text, Duration t) {
  final words =
      text.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).toList();
  if (words.isEmpty) return 0;
  const syllableMs = 190.0;
  const gapMs = 90.0;
  var ms = t.inMilliseconds.toDouble();
  // Loop over the text so a longer recording keeps moving.
  var total = 0.0;
  final spans = <double>[];
  for (final w in words) {
    final syl = math.max(
        1, RegExp(r'[aeiouyäöü]+', caseSensitive: false).allMatches(w).length);
    spans.add(syl * syllableMs);
    total +=
        syl * syllableMs + gapMs + (RegExp(r'[.,;:!?]$').hasMatch(w) ? 220 : 0);
  }
  ms %= total;
  for (var i = 0; i < words.length; i++) {
    final span = spans[i];
    if (ms < span) {
      final syl = span / syllableMs;
      final phase = (ms / span) * syl;
      final inSyl = phase - phase.floor();
      return 0.45 + 0.55 * math.sin(math.pi * inSyl);
    }
    ms -= span;
    final pause = gapMs + (RegExp(r'[.,;:!?]$').hasMatch(words[i]) ? 220 : 0);
    if (ms < pause) return 0.15;
    ms -= pause;
  }
  return 0.15;
}

class LebendigerGott extends StatefulWidget {
  const LebendigerGott({
    super.key,
    required this.name,
    required this.gottId,
    required this.accent,
    required this.fallbackEmoji,
    this.zustand = GottZustand.ruhe,
    this.sprechText,
    this.size = 140,
    this.videos = true,
  });

  final String name;

  /// Stable id, see gottId() in goetter_kontext.dart.
  final String gottId;
  final Color accent;
  final String fallbackEmoji;
  final GottZustand zustand;

  /// What is being said, for the rhythm of the glow.
  final String? sprechText;
  final double size;

  /// False keeps it at stage 1 (no network).
  final bool videos;

  @override
  State<LebendigerGott> createState() => _LebendigerGottState();
}

class _LebendigerGottState extends State<LebendigerGott>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tick;
  final Stopwatch _speech = Stopwatch();
  bool _still = false;

  Set<String> _loops = const {};
  VideoPlayerController? _video;
  VideoPlayerController? _leaving;
  String? _videoState;
  String? _shownState;
  bool _videoShown = false;

  @override
  void initState() {
    super.initState();
    _tick =
        AnimationController(vsync: this, duration: const Duration(seconds: 6));
    if (widget.zustand == GottZustand.sprechen) _speech.start();
    if (widget.videos) _loadManifest();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_still) {
      _tick.stop();
    } else if (!_tick.isAnimating) {
      _tick.repeat();
    }
  }

  @override
  void didUpdateWidget(LebendigerGott old) {
    super.didUpdateWidget(old);
    if (old.zustand != widget.zustand) {
      if (widget.zustand == GottZustand.sprechen) {
        _speech
          ..reset()
          ..start();
      } else {
        _speech.stop();
      }
      _switchVideo();
    }
  }

  Future<void> _loadManifest() async {
    final m = await GoetterVideos.manifest();
    if (!mounted) return;
    _loops = m[widget.gottId] ?? const {};
    _switchVideo();
  }

  /// Loads the loop for the current state and fades it in; keeps the
  /// painted portrait if anything fails.
  Future<void> _switchVideo() async {
    if (!widget.videos || _loops.isEmpty) return;
    var want = videoZustand(widget.zustand);
    if (!_loops.contains(want)) want = 'ruhe';
    if (!_loops.contains(want) || want == _videoState) return;
    _videoState = want;
    final c = VideoPlayerController.networkUrl(
      Uri.parse(goetterVideoUrl(widget.gottId, want)),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await c.initialize().timeout(const Duration(seconds: 12));
      await c.setVolume(0);
      await c.setLooping(true);
      await c.play();
    } catch (_) {
      await c.dispose();
      if (_videoState == want) _videoState = _shownState;
      return;
    }
    if (!mounted || _videoState != want) {
      await c.dispose();
      return;
    }
    final old = _video;
    _shownState = want;
    setState(() {
      _leaving = old;
      _video = c;
      _videoShown = false;
    });
    // Next frame: start the cross-fade.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _videoShown = true);
    });
    Timer(const Duration(milliseconds: 600), () {
      if (_leaving == old) {
        old?.dispose();
        if (mounted) setState(() => _leaving = null);
      }
    });
  }

  @override
  void dispose() {
    _tick.dispose();
    _video?.dispose();
    _leaving?.dispose();
    super.dispose();
  }

  double _energy(double t) {
    switch (widget.zustand) {
      case GottZustand.ruhe:
        return 0.35 + 0.2 * (0.5 + 0.5 * math.sin(t * 2 * math.pi));
      case GottZustand.zuhoeren:
        return 0.55 + 0.1 * (0.5 + 0.5 * math.sin(t * 2 * math.pi));
      case GottZustand.nachdenken:
        return 0.5 + 0.25 * (0.5 + 0.5 * math.sin(t * 6 * math.pi));
      case GottZustand.sprechen:
        final text = widget.sprechText;
        final r = text == null || text.isEmpty
            ? 0.5 + 0.5 * math.sin(t * 24 * math.pi).abs()
            : sprechRhythmus(text, _speech.elapsed);
        return 0.45 + 0.5 * r;
    }
  }

  double _stillEnergy() => switch (widget.zustand) {
        GottZustand.ruhe => 0.4,
        GottZustand.zuhoeren => 0.6,
        GottZustand.nachdenken => 0.55,
        GottZustand.sprechen => 0.8,
      };

  String get _label => switch (widget.zustand) {
        GottZustand.ruhe => '${widget.name} ist bei dir.',
        GottZustand.zuhoeren => '${widget.name} hört zu.',
        GottZustand.nachdenken => '${widget.name} denkt nach.',
        GottZustand.sprechen => '${widget.name} spricht.',
      };

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final inner = s * 0.78;
    final picture = ClipOval(
      child: SizedBox(
        width: inner,
        height: inner,
        child: Stack(fit: StackFit.expand, children: [
          GodPicture(
            widget.name,
            size: inner,
            fallback: Container(
              alignment: Alignment.center,
              color: widget.accent.withValues(alpha: 0.25),
              child: WBEmojiIcon(widget.fallbackEmoji, size: inner * 0.45),
            ),
          ),
          if (_leaving != null) _videoLayer(_leaving!, 1),
          if (_video != null) _videoLayer(_video!, _videoShown ? 1 : 0),
        ]),
      ),
    );
    final body = _still
        ? TweenAnimationBuilder<double>(
            tween: Tween(end: _stillEnergy()),
            duration: const Duration(milliseconds: 500),
            builder: (_, e, child) => _frame(e, 0, child!),
            child: picture,
          )
        : AnimatedBuilder(
            animation: _tick,
            builder: (_, child) =>
                _frame(_energy(_tick.value), _tick.value, child!),
            child: picture,
          );
    return Semantics(
      label: _label,
      liveRegion: true,
      child: SizedBox(width: s, height: s, child: body),
    );
  }

  Widget _videoLayer(VideoPlayerController c, double opacity) =>
      AnimatedOpacity(
        opacity: opacity,
        duration: const Duration(milliseconds: 500),
        child: c.value.isInitialized
            ? FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: c.value.size.width,
                  height: c.value.size.height,
                  child: VideoPlayer(c),
                ),
              )
            : const SizedBox.shrink(),
      );

  Widget _frame(double energy, double t, Widget picture) {
    final scale = _still ? 1.0 : 0.985 + 0.03 * energy;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _GlowPainter(
          accent: widget.accent,
          energy: energy,
          t: t,
          motes: !_still,
          thinking: widget.zustand == GottZustand.nachdenken,
        ),
        child: Center(child: Transform.scale(scale: scale, child: picture)),
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter({
    required this.accent,
    required this.energy,
    required this.t,
    required this.motes,
    required this.thinking,
  });

  final Color accent;
  final double energy;
  final double t;
  final bool motes;
  final bool thinking;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final glow = Paint()
      ..shader = RadialGradient(colors: [
        accent.withValues(alpha: 0.10 + 0.30 * energy),
        accent.withValues(alpha: 0.0),
      ], stops: const [
        0.55,
        1.0
      ]).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, glow);

    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = accent.withValues(alpha: 0.30 + 0.35 * energy);
    canvas.drawCircle(c, r * 0.80, rim);

    if (thinking && motes) {
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = accent.withValues(alpha: 0.55);
      canvas.drawArc(Rect.fromCircle(center: c, radius: r * 0.86),
          t * 2 * math.pi, 0.9, false, arc);
    }

    if (!motes) return;
    // Seven slow light motes rising around the portrait.
    final dot = Paint();
    for (var i = 0; i < 7; i++) {
      final seed = i * 0.6180339;
      final p = (t + seed) % 1.0;
      final angle =
          (seed * 2 * math.pi) + math.sin((t + seed) * 2 * math.pi) * 0.3;
      final dist = r * (0.62 + 0.3 * p);
      final pos = c +
          Offset(math.cos(angle) * dist, math.sin(angle) * dist - p * r * 0.25);
      final fade = math.sin(p * math.pi);
      dot.color = accent.withValues(alpha: 0.5 * fade * (0.5 + energy / 2));
      canvas.drawCircle(pos, 1.2 + 1.3 * fade, dot);
    }
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.energy != energy ||
      old.t != t ||
      old.accent != accent ||
      old.motes != motes ||
      old.thinking != thinking;
}
