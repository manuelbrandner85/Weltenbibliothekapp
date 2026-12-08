import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:video_player/video_player.dart';

import '../widgets/cinematic/wb_remote_asset.dart';
import '../widgets/live/live_picture.dart';
import '../widgets/wb/wb_remote_picture.dart';

/// 🎬 Übergang von jeder Welt in jede andere.
///
/// Spielt den Clip `wt_<von>_<nach>.mp4` (tools/video/world_transitions.py):
/// Flug durch die alte Welt, durch einen Strudel, Ankunft in der neuen. Erstes
/// und letztes Bild sind die Ladebilder der Welten, dadurch geht ein
/// Ladebildschirm nahtlos in den nächsten über.
/// Ist der Clip nicht verfügbar (offline), läuft der Ambient-Loop der
/// Ziel-Welt, danach die programmatische Animation.
class WorldTransitionVideo extends StatefulWidget {
  final Widget targetScreen;

  /// Ziel-Welt: 'materie', 'energie', 'vorhang', 'ursprung'
  final String targetWorld;

  /// Welt, die verlassen wird, oder 'portal'.
  final String fromWorld;

  // ── Legacy-API (Rückwärtskompatibilität für alten 2-Welten-Code) ──
  /// @deprecated — Benutze [targetWorld] stattdessen.
  final bool? isMaterieToEnergie;

  const WorldTransitionVideo({
    super.key,
    required this.targetScreen,
    this.targetWorld = '',
    this.fromWorld = 'portal',
    this.isMaterieToEnergie,
  });

  static const _worlds = ['materie', 'energie', 'vorhang', 'ursprung'];

  /// The portal shows the library hall, so its files are called "halle".
  static String _file(String place) => place == 'portal' ? 'halle' : place;

  static String still(String world) =>
      'assets/worlds/wt_${_file(world)}.webp';

  static String clip(String from, String to) =>
      'assets/worlds/wt_${_file(from)}_$to.mp4';

  /// Loads the clips that lead out of [from], so the next change starts
  /// without waiting. One after the other, errors (offline) are ignored.
  static Future<void> prefetch(String from) async {
    if (kIsWeb) return;
    for (final to in _worlds) {
      if (to == from) continue;
      try {
        await WBRemoteAsset.fileIfNotBundled(clip(from, to));
      } catch (_) {
        return;
      }
    }
  }

  @override
  State<WorldTransitionVideo> createState() => _WorldTransitionVideoState();
}

class _WorldTransitionVideoState extends State<WorldTransitionVideo>
    with TickerProviderStateMixin {
  VideoPlayerController? _controller;
  bool _isVideoInitialized = false;
  bool _hasNavigated = false;
  bool _hasError = false;
  Timer? _errorRescueTimer;

  // Programmatische Animation (für Welten ohne Video-Asset)
  late AnimationController _animController;
  late Animation<double> _progress;
  bool _useProceduralAnimation = false;

  /// Bestimme die effektive Ziel-Welt aus neuer oder alter API.
  String get _effectiveTargetWorld {
    if (widget.targetWorld.isNotEmpty) return widget.targetWorld;
    // Legacy-Fallback
    if (widget.isMaterieToEnergie == true) return 'energie';
    return 'materie';
  }

  /// Welt-Farb-Palette für die Ziel-Welt.
  _WorldColors get _targetColors {
    switch (_effectiveTargetWorld) {
      case 'materie':
        return const _WorldColors(
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFF7DA7FF),
          deep: Color(0xFF040D1F),
          glow: Color(0xFF0D47A1),
        );
      case 'energie':
        return const _WorldColors(
          primary: Color(0xFFA855F7),
          secondary: Color(0xFFC79AFF),
          deep: Color(0xFF0C0318),
          glow: Color(0xFF4A148C),
        );
      case 'vorhang':
        return const _WorldColors(
          primary: Color(0xFFC9A84C),
          secondary: Color(0xFFE0C872),
          deep: Color(0xFF0D0B00),
          glow: Color(0xFF8B7532),
        );
      case 'ursprung':
        return const _WorldColors(
          primary: Color(0xFF00D4AA),
          secondary: Color(0xFF40E8C0),
          deep: Color(0xFF050510),
          glow: Color(0xFF008866),
        );
      default:
        return const _WorldColors(
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFF7DA7FF),
          deep: Color(0xFF040D1F),
          glow: Color(0xFF0D47A1),
        );
    }
  }

  @override
  void initState() {
    super.initState();

    // Programmatische Animation (2.5s Dauer — fühlt sich genauso an wie die Videos)
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _progress = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOutCubic,
    );

    _initializeAndPlayVideo();

    // 🛡️ SAFETY NET: Falls weder Video noch Animation abschließt,
    // navigieren wir nach 12s trotzdem weiter.
    _errorRescueTimer = Timer(const Duration(seconds: 12), () {
      if (!mounted || _hasNavigated) return;
      if (kDebugMode) {
        debugPrint('⏱️ Transition Rescue-Timeout → navigiere zum Target');
      }
      _navigateToTarget();
    });
  }

  // ── Video-basierter Übergang ──

  Future<void> _initializeAndPlayVideo() async {
    final target = _effectiveTargetWorld;
    final sources = <Future<VideoPlayerController> Function()>[
      () => WBRemoteAsset.video(
          WorldTransitionVideo.clip(widget.fromWorld, target)),
      () async =>
          VideoPlayerController.asset('assets/videos/world_${target}_loop.mp4'),
    ];
    for (final open in sources) {
      VideoPlayerController? controller;
      try {
        controller = await open().timeout(const Duration(seconds: 3));
        await controller.initialize().timeout(const Duration(seconds: 3));
        await controller.setVolume(0);
        if (!mounted || _hasNavigated) {
          await controller.dispose();
          return;
        }
        setState(() {
          _controller = controller;
          _isVideoInitialized = true;
        });
        controller.addListener(_checkVideoProgress);
        await controller.play();
        return;
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Transition-Video Fehler: $e');
        if (_controller == controller) {
          _controller = null;
          _isVideoInitialized = false;
        }
        await controller?.dispose();
        if (!mounted || _hasNavigated) return;
      }
    }
    // Fallback: programmatische Animation
    setState(() {
      _hasError = true;
      _useProceduralAnimation = true;
    });
    _startProceduralAnimation();
  }

  void _checkVideoProgress() {
    final c = _controller;
    if (c == null) return;
    if (c.value.isInitialized && c.value.position >= c.value.duration) {
      _navigateToTarget();
    }
  }

  // ── Programmatische Animation (Vorhang, Ursprung, Fallback) ──

  void _startProceduralAnimation() {
    _animController.forward();
    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToTarget();
      }
    });
  }

  // ── Navigation ──

  void _navigateToTarget() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;
    unawaited(WorldTransitionVideo.prefetch(_effectiveTargetWorld));

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.targetScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  void dispose() {
    _errorRescueTimer?.cancel();
    _animController.dispose();
    final c = _controller;
    if (c != null) {
      c.removeListener(_checkVideoProgress);
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _targetColors;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Haupt-Transition ──
          if (_useProceduralAnimation)
            _ProceduralTransition(
              animation: _progress,
              colors: colors,
              worldName: _effectiveTargetWorld,
            )
          else ...[
            // Ladebild der alten Welt, bis der Clip läuft (gleiches Bild).
            Positioned.fill(
              child: WBRemotePicture(
                WorldTransitionVideo.still(widget.fromWorld),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                fallback: ColoredBox(color: colors.deep),
              ),
            ),
            if (_isVideoInitialized && _controller != null)
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: _controller!.value.size.width,
                    height: _controller!.value.size.height,
                    child: VideoPlayer(_controller!),
                  ),
                ),
              ),
          ],

          // ⏭️ SKIP-BUTTON
          Positioned(
            top: 50,
            right: 20,
            child: SafeArea(
              child: ElevatedButton.icon(
                onPressed: _navigateToTarget,
                icon: const Icon(Icons.skip_next, size: 20),
                label: Text(_hasError ? 'Fortfahren' : 'Überspringen'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  foregroundColor: Colors.black87,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PROGRAMMATISCHE CINEMATIC TRANSITION
// ═══════════════════════════════════════════════════════════════════════════

/// Ersetzt den Clip, wenn er nicht laeuft.
/// Titelbild der Ziel-Welt blendet ein, Name erscheint, dann Schwarz.
class _ProceduralTransition extends StatelessWidget {
  final Animation<double> animation;
  final _WorldColors colors;
  final String worldName;

  const _ProceduralTransition({
    required this.animation,
    required this.colors,
    required this.worldName,
  });

  String get _worldDisplayName {
    switch (worldName) {
      case 'materie':
        return 'MATERIE';
      case 'energie':
        return 'ENERGIE';
      case 'vorhang':
        return 'VORHANG';
      case 'ursprung':
        return 'URSPRUNG';
      default:
        return worldName.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;

        // Phase-Berechnungen
        final appear = (t / 0.6).clamp(0.0, 1.0); // 0→1 über Phase 1+2
        final nameOpacity = t < 0.25
            ? 0.0
            : t < 0.7
                ? ((t - 0.25) / 0.15).clamp(0.0, 1.0)
                : 1.0 - ((t - 0.7) / 0.15).clamp(0.0, 1.0);
        final fadeToBlack =
            t < 0.85 ? 0.0 : ((t - 0.85) / 0.15).clamp(0.0, 1.0);

        return Stack(
          children: [
            // Hintergrund: Deep-Color der Ziel-Welt
            Container(color: colors.deep),

            // Titelbild der Ziel-Welt, kommt langsam naeher.
            Positioned.fill(
              child: Opacity(
                opacity: appear,
                child: Transform.scale(
                  scale: 1 + t * 0.08,
                  child: LivePicture(
                    'assets/backdrops/world_$worldName.webp',
                    shade: 0.2,
                  ),
                ),
              ),
            ),

            // Welt-Name
            if (nameOpacity > 0)
              Center(
                child: Opacity(
                  opacity: nameOpacity.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.8 + appear * 0.4,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _worldDisplayName,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w200,
                            letterSpacing: 12,
                            color: Colors.white.withValues(alpha: 0.95),
                            shadows: [
                              Shadow(
                                color: colors.primary.withValues(alpha: 0.8),
                                blurRadius: 30,
                              ),
                              Shadow(
                                color: colors.glow.withValues(alpha: 0.5),
                                blurRadius: 60,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Fade to black (Ende)
            if (fadeToBlack > 0)
              Container(
                color: Colors.black.withValues(alpha: fadeToBlack),
              ),
          ],
        );
      },
    );
  }

}

// ═══════════════════════════════════════════════════════════════════════════
// HELPER
// ═══════════════════════════════════════════════════════════════════════════

class _WorldColors {
  final Color primary;
  final Color secondary;
  final Color deep;
  final Color glow;

  const _WorldColors({
    required this.primary,
    required this.secondary,
    required this.deep,
    required this.glow,
  });
}
