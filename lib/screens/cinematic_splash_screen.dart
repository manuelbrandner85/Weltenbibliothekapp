// 🎬 CINEMATIC SPLASH SCREEN - Intro vor App-Start (nur APK)
//
// Film (tools/video/intro.py), passend zum Ton splash_intro.mp3:
//   0 - 5s: dunkle runde Bibliothek, Sonne bricht durch das Dachfenster
//   5 - 9s: Film wird dunkler, Titel erscheint, danach Fade-Out
//
// Liegt der Film noch nicht auf dem Geraet (erster Start nach einem
// OTA-Update), steht dort das Foto der Bibliothek, und der Film wird fuer den
// naechsten Start geladen.
//
// User kann mit Tap ueberspringen (HapticFeedback).

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../services/splash_audio_service.dart';
import '../widgets/cinematic/wb_remote_asset.dart';
import '../widgets/live/live_picture.dart';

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
    with SingleTickerProviderStateMixin {
  late final AnimationController _master;
  bool _completed = false;

  static const _filmAsset = 'assets/videos/intro_library.mp4';
  static const _filmDuration = Duration(milliseconds: 9000);
  VideoPlayerController? _film;

  /// False while we look for the film; the screen stays dark until then.
  bool _ready = false;

  Future<void> _start() async {
    VideoPlayerController? film;
    try {
      film = kIsWeb
          ? VideoPlayerController.asset(_filmAsset)
          : await WBRemoteAsset.videoIfOnDevice(_filmAsset)
              .timeout(const Duration(seconds: 2));
      // The intro sound is a separate player: the film must not stop it.
      await film?.initialize().timeout(const Duration(seconds: kIsWeb ? 8 : 2));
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

  @override
  void initState() {
    super.initState();
    _master = AnimationController(vsync: this, duration: widget.totalDuration);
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
    _film?.dispose();
    super.dispose();
  }

  void _skip() {
    if (_completed) return;
    HapticFeedback.lightImpact();
    _completed = true;
    _master.stop();
    widget.onComplete();
  }

  /// Film (or the photo of the hall), title and fade-out.
  Widget _buildFilm(VideoPlayerController? film) {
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
      child: film == null
          ? const LivePicture('assets/hall/tall.webp', shade: 0.1)
          : FittedBox(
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
    return Material(
      color: Colors.black,
      child: Semantics(
        label: 'Intro überspringen',
        button: true,
        child: GestureDetector(
          onTap: _skip,
          behavior: HitTestBehavior.opaque,
          child: _ready ? _buildFilm(_film) : const SizedBox.expand(),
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
