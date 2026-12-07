// 🎬 CINEMATIC SPLASH SCREEN - Intro vor App-Start (nur APK)
//
// Film (tools/video/intro.py), passend zum Ton splash_intro.mp3:
//   0 - 5s: dunkle runde Bibliothek, Sonne bricht durch das Dachfenster
//   5 - 9s: Film wird dunkler, Titel erscheint, danach Fade-Out
//
// Liegt der Film noch nicht auf dem Geraet (erster Start nach einem
// OTA-Update), laeuft die gezeichnete Sequenz mit den 4 Welt-Orbs, und der
// Film wird fuer den naechsten Start geladen.
//
// User kann mit Tap ueberspringen (HapticFeedback).

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../services/splash_audio_service.dart';
import '../widgets/cinematic/wb_remote_asset.dart';

/// 4 Welt-Akzentfarben fuer die Konvergenz.
const _materieColor = Color(0xFFE53935); // Rot
const _energieColor = Color(0xFF7C4DFF); // Lila
const _vorhangColor = Color(0xFFC9A84C); // Gold
const _ursprungColor = Color(0xFF00D4AA); // Cyan
const _bgVoid = Color(0xFF02010A);
const _gold = Color(0xFFFFD700);

class CinematicSplashScreen extends StatefulWidget {
  final VoidCallback onComplete;
  final Duration totalDuration;

  const CinematicSplashScreen({
    super.key,
    required this.onComplete,
    this.totalDuration = const Duration(milliseconds: 7000),
  });

  @override
  State<CinematicSplashScreen> createState() => _CinematicSplashScreenState();
}

class _CinematicSplashScreenState extends State<CinematicSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _master;
  late final AnimationController _ambient;
  bool _completed = false;

  static const _filmAsset = 'assets/videos/intro_library.mp4';
  static const _filmDuration = Duration(milliseconds: 9000);
  VideoPlayerController? _film;

  /// False while we look for the film; the screen stays dark until then.
  bool _ready = false;

  Future<void> _start() async {
    VideoPlayerController? film;
    try {
      film = await WBRemoteAsset.videoIfOnDevice(_filmAsset)
          .timeout(const Duration(seconds: 2));
      // The intro sound is a separate player: the film must not stop it.
      await film?.initialize().timeout(const Duration(seconds: 2));
      await film?.setVolume(0);
    } catch (_) {
      film?.dispose();
      film = null;
    }
    if (!mounted || _completed) {
      film?.dispose();
      return;
    }
    if (film == null) {
      _loadOrbs();
      unawaited(WBRemoteAsset.fileIfNotBundled(_filmAsset)
          .then((_) {}, onError: (Object _) {}));
    } else {
      _master.duration = _filmDuration;
      unawaited(film.play());
    }
    // Fire-and-forget intro audio. The service is a singleton independent of
    // this widget, so the sound plays to its natural end even after the splash
    // is disposed / skipped. We intentionally do NOT stop it on dispose/skip.
    unawaited(SplashAudioService.instance.playOnce());
    setState(() {
      _film = film;
      _ready = true;
    });
    unawaited(_master.forward().orCancel.catchError((Object _) {}));
  }

  /// Photoreal orb turntable atlases (Blender renders). Until they are
  /// decoded, or if they are unavailable, the flat glow orbs are drawn.
  static const _orbAtlases = [
    'assets/models/turntables/orb_materie.webp',
    'assets/models/turntables/orb_energie.webp',
    'assets/models/turntables/orb_vorhang.webp',
    'assets/models/turntables/orb_ursprung.webp',
  ];
  final List<ui.Image?> _orbImages = List<ui.Image?>.filled(4, null);

  void _loadOrbs() {
    for (var i = 0; i < _orbAtlases.length; i++) {
      WBRemoteAsset.image(_orbAtlases[i]).then((img) {
        if (!mounted) {
          img.dispose();
          return;
        }
        setState(() => _orbImages[i] = img);
      }).catchError((Object _) {
        // keep the flat fallback orb
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _master = AnimationController(vsync: this, duration: widget.totalDuration);
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _master.addStatusListener((s) {
      if (s == AnimationStatus.completed && !_completed) {
        _completed = true;
        widget.onComplete();
      }
    });
    _start();
  }

  @override
  void dispose() {
    _master.dispose();
    _ambient.dispose();
    _film?.dispose();
    for (final img in _orbImages) {
      img?.dispose();
    }
    super.dispose();
  }

  void _skip() {
    if (_completed) return;
    HapticFeedback.lightImpact();
    _completed = true;
    _master.stop();
    widget.onComplete();
  }

  /// Film, title and fade-out.
  Widget _buildFilm(VideoPlayerController film) {
    return AnimatedBuilder(
      animation: _master,
      builder: (context, child) {
        final ms = _master.value * _filmDuration.inMilliseconds;
        final titleP = Curves.easeOut.transform(
          ((ms - 5600) / 1300).clamp(0.0, 1.0),
        );
        final fadeP = ((ms - 8300) / 700).clamp(0.0, 1.0);
        return Opacity(
          opacity: 1 - fadeP,
          child: Stack(fit: StackFit.expand, children: [
            child!,
            // Dim the film so the fine title stays readable on the light shaft.
            ColoredBox(color: Colors.black.withValues(alpha: 0.68 * titleP)),
            Align(
              alignment: const Alignment(0, 0.1),
              child: Opacity(opacity: titleP, child: const _FilmTitle()),
            ),
          ]),
        );
      },
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: film.value.size.width,
          height: film.value.size.height,
          child: VideoPlayer(film),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final film = _film;
    if (!_ready || film != null) {
      return Material(
        color: Colors.black,
        child: Semantics(
          label: 'Intro überspringen',
          button: true,
          child: GestureDetector(
            onTap: _skip,
            behavior: HitTestBehavior.opaque,
            child: film == null ? const SizedBox.expand() : _buildFilm(film),
          ),
        ),
      );
    }
    // Wall-time-Schwellen (in ms). Buildup laeuft genauso schnell wie vorher,
    // der Logo-Reveal wird nur ~2s laenger gehalten, bevor er ausfadet.
    final totalMs = widget.totalDuration.inMilliseconds;
    final size = MediaQuery.of(context).size;

    return Material(
      color: _bgVoid,
      child: GestureDetector(
        onTap: _skip,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _master,
          builder: (context, _) {
            final ms = _master.value * totalMs;
            // Lokale Phasenwerte (0..1).
            final particleAlpha = ((ms - 250) / 500).clamp(0.0, 0.4);
            final orbP = Curves.easeInOutCubic
                .transform(((ms - 750) / 2500).clamp(0.0, 1.0));
            final burstP = ((ms - 2000) / 1250).clamp(0.0, 1.0);
            final logoP = ((ms - 2750) / 1150).clamp(0.0, 1.0);
            final subtitleP = ((ms - 3900) / 1000).clamp(0.0, 1.0);
            final fadeP = ((ms - (totalMs - 500)) / 500).clamp(0.0, 1.0);

            return Stack(fit: StackFit.expand, children: [
              // Layer 1: Particles (subtil, ambient)
              if (particleAlpha > 0)
                Opacity(
                  opacity: particleAlpha,
                  child: AnimatedBuilder(
                    animation: _ambient,
                    builder: (_, __) => CustomPaint(
                      painter: _ParticleField(_ambient.value),
                      size: Size.infinite,
                    ),
                  ),
                ),

              // Layer 2: 4 Welt-Orbs Konvergenz (waehrend Buildup)
              if (ms > 750 && ms < 3250)
                CustomPaint(
                  painter: _WeltOrbsConverge(orbP, _orbImages),
                  size: Size.infinite,
                ),

              // Layer 3: Konvergenz-Burst (goldener Lichtblitz)
              if (ms > 2000 && ms < 3250)
                Center(child: _BurstFlash(progress: burstP)),

              // Layer 4: Logo + Title Reveal (haelt bis Fade beginnt)
              if (ms > 2750)
                SafeArea(
                  minimum: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(
                    child: _LogoReveal(
                      progress: logoP,
                      maxWidth: size.width - 48,
                    ),
                  ),
                ),

              // Layer 5: Subtitle
              if (ms > 3900)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 80 + MediaQuery.of(context).padding.bottom,
                  child: _Subtitle(progress: subtitleP),
                ),

              // Layer 6: Skip hint (waehrend Buildup + Hold)
              if (ms > 250 && ms < totalMs - 500)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 12,
                  right: 16,
                  child: Opacity(
                    opacity: 0.45,
                    child: Text(
                      'Tippen zum Überspringen',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                        letterSpacing: 0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

              // Layer 7: Final fade-out overlay
              if (fadeP > 0)
                IgnorePointer(
                  child: Container(color: _bgVoid.withValues(alpha: fadeP)),
                ),
            ]);
          },
        ),
      ),
    );
  }
}

/// Fine lettering with a very soft gradient of the world colours.
class _FilmTitle extends StatelessWidget {
  const _FilmTitle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            colors: [Color(0xFFEBD9B0), Color(0xFFCFC3E8), Color(0xFFB4DDD3)],
          ).createShader(rect),
          child: const Text(
            'Weltenbibliothek',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w300,
              letterSpacing: 0,
              color: Colors.white,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LAYER PAINTERS
// ─────────────────────────────────────────────────────────────────────────────

class _ParticleField extends CustomPainter {
  final double t;
  _ParticleField(this.t);
  static const _count = 80;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      final baseX = rng.nextDouble();
      final baseY = rng.nextDouble();
      final phase = rng.nextDouble() * 2 * math.pi;
      final speed = 0.05 + rng.nextDouble() * 0.15;
      final x = ((baseX + t * speed) % 1.0) * size.width;
      final y = ((baseY + t * speed * 0.6) % 1.0) * size.height;
      final alpha = 0.15 + 0.40 * math.sin(t * 2 * math.pi + phase).abs();
      final radius = 0.6 + rng.nextDouble() * 1.4;
      paint.color = const Color(0xFFFFD700).withValues(alpha: alpha * 0.5);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleField old) => old.t != t;
}

class _WeltOrbsConverge extends CustomPainter {
  final double progress; // 0..1
  final List<ui.Image?> atlases;
  _WeltOrbsConverge(this.progress, this.atlases);

  // Layout of the orb atlases written by tools/blender/world_orbs.py.
  static const _frames = 48;
  static const _cols = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final orbs = <(Color, Offset)>[
      (_materieColor, Offset.zero), // top-left
      (_energieColor, Offset(size.width, 0)), // top-right
      (_vorhangColor, Offset(0, size.height)), // bottom-left
      (_ursprungColor, Offset(size.width, size.height)), // bottom-right
    ];
    for (var i = 0; i < orbs.length; i++) {
      final (color, start) = orbs[i];
      final pos = Offset.lerp(start, center, progress)!;
      // Trailing light streak back to the start (drawn first, under the orb)
      final trail = Paint()
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: 0.0), color.withValues(alpha: 0.55)],
        ).createShader(Rect.fromPoints(start, pos))
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(start, pos, trail);
      // Glow halo
      final haloRadius = 60 + (1 - progress) * 40;
      canvas.drawCircle(
        pos,
        haloRadius,
        Paint()
          ..color = color.withValues(alpha: 0.25 + progress * 0.25)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, haloRadius * 0.6),
      );
      final atlas = atlases[i];
      if (atlas == null) {
        canvas.drawCircle(
          pos,
          14 + progress * 6,
          Paint()..color = color.withValues(alpha: 0.95),
        );
        continue;
      }
      // Photoreal orb, spinning while it flies in and shrinking into the
      // convergence point.
      final fw = atlas.width / _cols;
      final rows = (_frames / _cols).ceil();
      final fh = atlas.height / rows;
      final frame = ((progress * 1.5 + i * 0.25) * _frames).floor() % _frames;
      final src =
          Rect.fromLTWH((frame % _cols) * fw, (frame ~/ _cols) * fh, fw, fh);
      final d = 120.0 * (1 - progress * 0.55);
      canvas.drawImageRect(
        atlas,
        src,
        Rect.fromCenter(center: pos, width: d, height: d),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeltOrbsConverge old) =>
      old.progress != progress || !identical(old.atlases, atlases);
}

class _BurstFlash extends StatelessWidget {
  final double progress;
  const _BurstFlash({required this.progress});

  @override
  Widget build(BuildContext context) {
    final scale = 0.4 + progress * 3.0;
    final opacity =
        progress < 0.5 ? (progress * 2) : (1.0 - (progress - 0.5) * 2);
    return IgnorePointer(
      child: Transform.scale(
        scale: scale,
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _gold.withValues(alpha: 0.95),
                  _gold.withValues(alpha: 0.55),
                  _gold.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                    color: _gold.withValues(alpha: 0.6),
                    blurRadius: 80,
                    spreadRadius: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoReveal extends StatelessWidget {
  final double progress; // 0..1
  final double maxWidth;
  const _LogoReveal({required this.progress, required this.maxWidth});

  @override
  Widget build(BuildContext context) {
    final scale =
        0.7 + Curves.easeOutBack.transform(progress.clamp(0.0, 1.0)) * 0.45;
    final fade = (progress * 1.8).clamp(0.0, 1.0);
    // Responsive logo size: max 220 auf grossen Bildschirmen, sonst 55% Breite.
    final logoSize = math.min(220.0, maxWidth * 0.55);
    return Opacity(
      opacity: fade,
      child: Transform.scale(
        scale: scale,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo image with cinematic glow
            Container(
              width: logoSize,
              height: logoSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _gold.withValues(alpha: 0.45 * fade),
                    blurRadius: 60,
                    spreadRadius: 10,
                  ),
                  BoxShadow(
                    color: _energieColor.withValues(alpha: 0.30 * fade),
                    blurRadius: 90,
                    spreadRadius: 15,
                  ),
                ],
              ),
              child: ClipOval(
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset(
                    'assets/images/intro_weltenbibliothek_new.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Image.asset(
                      'assets/images/intro_weltenbibliothek.webp',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: _bgVoid,
                        alignment: Alignment.center,
                        child: Text(
                          'W',
                          style: TextStyle(
                            fontSize: 120,
                            fontWeight: FontWeight.w900,
                            color: _gold.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Subtle vignette inside the circle
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Colors.transparent, Color(0x55000000)],
                        stops: [0.6, 1.0],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 24),
            // Title with shader gradient -- skaliert sich auf schmalen Screens
            FittedBox(
              fit: BoxFit.scaleDown,
              child: ShaderMask(
                shaderCallback: (rect) => const LinearGradient(
                  colors: [_gold, _energieColor, _ursprungColor],
                ).createShader(rect),
                child: Text(
                  'Weltenbibliothek',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0 * fade,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  final double progress;
  const _Subtitle({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: progress,
      child: Transform.translate(
        offset: Offset(0, 20 * (1 - progress)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              'Wo die Wahrheit aus 4 Perspektiven ans Licht kommt',
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.fade,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            // 4 mini dots in welt colors
            Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                _MiniDot(color: _materieColor),
                SizedBox(width: 12),
                _MiniDot(color: _energieColor),
                SizedBox(width: 12),
                _MiniDot(color: _vorhangColor),
                SizedBox(width: 12),
                _MiniDot(color: _ursprungColor),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}

class _MiniDot extends StatelessWidget {
  final Color color;
  const _MiniDot({required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8)
        ],
      ),
    );
  }
}
