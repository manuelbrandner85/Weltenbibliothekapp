import 'package:weltenbibliothek/widgets/wb/wb_wide.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
// OpenClaw v2.0
import 'dart:math' as math;
import 'dart:ui';
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/responsive.dart';
import 'materie_world_wrapper.dart';
import 'energie_world_wrapper.dart';
import 'vorhang/vorhang_world_wrapper.dart';
import 'ursprung/ursprung_world_wrapper.dart';
import '../animations/world_transition_video.dart';
import '../services/sound_service.dart';
import '../services/haptic_service.dart';
import '../utils/responsive_helper.dart';
import '../widgets/daily_challenges_banner.dart'; // ⚔️ K2
import '../widgets/daily_streak_indicator.dart';
import '../widgets/live_world_badge.dart';
import '../widgets/animations/wb_tap_scale.dart';
import '../widgets/animations/wb_animated_entrance.dart';
import '../theme/wb_cinematic_tokens.dart';
import '../widgets/cinematic/wb_adaptive_backdrop.dart';
import '../widgets/cinematic/wb_turntable.dart';
import '../core/device/wb_quality.dart';
import '../widgets/profile_quest_banner.dart';
import '../widgets/pwa_install_hint.dart';
import 'mentor_tour_screen.dart';
import 'profile_settings_screen.dart';
// 🎨 NEW: Animation System
// 🎨 NEW: Enhanced Themes
import '../widgets/tutorial_overlay.dart';
import '../widgets/web_admin_button.dart'; // 👑 WEB ADMIN FAB
import '../widgets/web_logout_button.dart'; // 🚪 WEB LOGOUT BUTTON
import 'package:flutter/foundation.dart' show kIsWeb;
import '../data/hidden_facts.dart';
import '../data/achievement_data.dart';
import '../services/achievement_service.dart';
import 'easter_egg/easter_egg_sheet.dart';

import '../widgets/portal/today_for_you_panel.dart';
import '../widgets/wb/wb_emoji_icon.dart';

/// CINEMA-QUALITY Portal mit Nebula-Effekt und Advanced Particle System
class PortalHomeScreen extends StatefulWidget {
  const PortalHomeScreen({super.key});

  @override
  State<PortalHomeScreen> createState() => _PortalHomeScreenState();
}

class _PortalHomeScreenState extends State<PortalHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late List<Particle> _particles;

  // Easter Egg: 10x tap counter
  int _portalTapCount = 0;
  DateTime? _lastTapTime;

  // Touch position for interactive particles
  Offset? _touchPosition;

  // GlobalKeys for button positions (v5.37 - for energy beams)
  final GlobalKey _materieButtonKey = GlobalKey();
  final GlobalKey _energieButtonKey = GlobalKey();

  // Tutorial overlay (v5.37 - Improvement 5.5)
  bool _showTutorial = false;

  // Gyroscope 3D Parallax (deaktiviert - sensors_plus Kompatibilität)
  // Kann reaktiviert werden, wenn gyroscopeEventStream() verfügbar ist
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  double _gyroX = 0.0; // ignore: prefer_final_fields
  double _gyroY = 0.0; // ignore: prefer_final_fields

  // Portal Color Scheme (v5.39) — only the scheme name is tracked now (drives
  // the 'farb_meister' achievement); the portal visual that consumed the
  // colors was removed in favor of the ambient video loop.
  String _currentColorScheme = 'Standard';

  // v5.40 - Easter Egg Improvements
  late AnimationController _tapPulseController;
  late AnimationController _progressRingController;
  late AnimationController _wordmarkController;

  // Achievement System (v5.40 - 2.3)
  int _totalPortalTaps = 0;
  final Set<String> _unlockedAchievements = {};
  final Set<String> _triedColorSchemes = {};
  int _worldSwitchCount = 0;

  // Secret Portal Variant (v5.40 - 3.2)
  bool _goldenPortalUnlocked = false;

  // Mini-Game State (v5.40 - 3.1)
  // UNUSED FIELD: bool _showMiniGame = false;

  // ✅ PORTAL READY STATE - default true für sofortigen Start
  bool _portalReady = true;

  @override
  void initState() {
    super.initState();

    // ✅ DELAYED INITIALIZATION für smooth display
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePortal();
      // First-Launch: Mentor-Tour anbieten. Guard ist intern, kein
      // wiederholtes Pop-Up nach dem ersten Durchlauf.
      MentorTour.maybeShow(context);
      WorldTransitionVideo.prefetch('portal');
    });
  }

  /// ✅ LAZY PORTAL INITIALIZATION - nicht blockierend
  Future<void> _initializePortal() async {
    try {
      // Particle Animation
      _particleController = AnimationController(
        duration: const Duration(seconds: 20),
        vsync: this,
      )..repeat();

      // v5.40 - Tap Pulse Animation (1.3)
      _tapPulseController = AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      );

      // v5.40 - Progress Ring Animation (1.1)
      _progressRingController = AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: this,
      );

      // Wordmark letter-by-letter reveal
      _wordmarkController = AnimationController(
        duration: const Duration(milliseconds: 2400),
        vsync: this,
      )..forward();

      // Phase 5: adaptive particle budget (device tier x user quality).
      // full=80, balanced=40, minimal=0 -> weak devices stay light.
      _particles =
          List.generate(_adaptiveParticleCount(), (i) => Particle(index: i));

      // Check if tutorial should be shown (v5.37 - Improvement 5.5)
      _checkTutorial();

      // Re-enable gyroscope parallax (CINEMA-MODE v6).
      _initGyroscope();

      // Portal ist bereit
      if (mounted) {
        setState(() {
          _portalReady = true;
        });
      }

      debugPrint('✅ Portal initialisiert und bereit');
    } catch (e) {
      debugPrint('⚠️ Portal initialization error: $e');
      // Fallback: Portal trotzdem anzeigen
      if (mounted) {
        setState(() {
          _portalReady = true;
        });
      }
    }
  }

  /// Gyroscope 3D parallax - CINEMA-MODE v6.
  void _initGyroscope() {
    try {
      _gyroscopeSubscription = gyroscopeEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen((GyroscopeEvent event) {
        if (mounted) {
          setState(() {
            _gyroX = (event.y * 8).clamp(-15.0, 15.0);
            _gyroY = (event.x * 8).clamp(-15.0, 15.0);
          });
        }
      });
    } catch (_) {
      // Gyroscope not available on this device/emulator - silent fail.
    }
  }

  Future<void> _checkTutorial() async {
    final show = await shouldShowTutorial();
    if (show && mounted) {
      // Delay to let animations start
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() => _showTutorial = true);
        }
      });
    }
  }

  /// Phase 5: particle budget scaled to the effective quality level
  /// (device tier x user CinematicQuality). Keeps weak devices light.
  int _adaptiveParticleCount() {
    switch (WbQuality.level) {
      case WbQualityLevel.full:
        return 40;
      case WbQualityLevel.balanced:
        return 20;
      case WbQualityLevel.minimal:
        return 0;
    }
  }

  /// OS "reduce motion" -- skip the animated particle layer when set.
  bool get _reduceMotion =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  @override
  void dispose() {
    _particleController.dispose();
    _tapPulseController.dispose();
    _progressRingController.dispose();
    _wordmarkController.dispose();
    _gyroscopeSubscription?.cancel();
    super.dispose();
  }

  // Easter Egg Handler (v5.40 - Enhanced with all improvements)
  Future<void> _handlePortalTap() async {
    final now = DateTime.now();
    if (_lastTapTime != null &&
        now.difference(_lastTapTime!) > const Duration(seconds: 2)) {
      _portalTapCount = 0;
    }
    _lastTapTime = now;
    _portalTapCount++;
    _totalPortalTaps++; // Achievement tracking

    // 1.2 - Haptic Feedback
    HapticService.lightImpact();

    // 1.3 - Portal Pulse Animation
    _tapPulseController.forward(from: 0.0);

    // 1.1 - Progress Ring Animation
    setState(() {
      _progressRingController.animateTo(
        _portalTapCount / 10.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    // 1.2 - Sound Feedback (pitch increases with taps)
    final pitch = 1.0 + (_portalTapCount * 0.1);
    SoundService.playTapSound(pitch: pitch);

    if (_portalTapCount >= 10) {
      // Heavy haptic for unlock
      HapticService.heavyImpact();

      // 1.2 - Unlock Sound
      SoundService.playUnlockSound();

      // v5.41 - FIX 1: Delay dialog to prevent accidental tap
      await Future.delayed(const Duration(milliseconds: 300));

      _showEasterEgg();
      _portalTapCount = 0;
      _progressRingController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 500),
      );

      // 2.3 - Achievement: Portal Entdecker
      _unlockAchievement('portal_entdecker');
    }

    // 3.2 - Check for Golden Portal unlock (50 total taps)
    if (_totalPortalTaps >= 50 && !_goldenPortalUnlocked) {
      _goldenPortalUnlocked = true;
      _unlockAchievement('golden_portal');
      _showGoldenPortalUnlock();
    }
  }

  void _showEasterEgg() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black.withValues(alpha: 0.6),
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => EasterEggSheet(
          onColorPicker: _showPortalColorPicker,
          onHiddenFacts: _showHiddenFacts,
          onAchievements: _showAchievements,
          onSharePortalStats: _sharePortalStats,
          onAbout: _showAboutPortal,
        ),
        transitionsBuilder: (_, anim, __, child) {
          // Tunnel-Zoom-In von 0.8 zu 1.0 + Fade
          return FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.85, end: 1.0).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  // Portal Color Picker (v5.38 - Vollständig)
  void _showPortalColorPicker() {
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: Colors.black.withValues(alpha: 0.95),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.palette, color: Color(0xFFFFD700)),
            SizedBox(width: 10),
            Text('Portal-Farben', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildColorSchemeOption(
              'Standard (Blau/Lila)',
              '🌀',
              const Color(0xFF2196F3),
              const Color(0xFF9C27B0),
            ),
            _buildColorSchemeOption(
              'Feuer (Rot/Orange)',
              '🔥',
              const Color(0xFFFF5722),
              const Color(0xFFFF9800),
            ),
            _buildColorSchemeOption(
              'Natur (Grün/Türkis)',
              '🌿',
              const Color(0xFF4CAF50),
              const Color(0xFF00BCD4),
            ),
            _buildColorSchemeOption(
              'Mystisch (Lila/Pink)',
              '✨',
              const Color(0xFF9C27B0),
              const Color(0xFFE91E63),
            ),
            _buildColorSchemeOption(
              'Cyber (Cyan/Magenta)',
              '⚡',
              const Color(0xFF00E5FF),
              const Color(0xFFFF00FF),
            ),
          ],
        ),
        actions: [
          // v5.41 - FIX 2: Zurück zum Easter Egg (Color Picker)
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showEasterEgg();
            },
            child: const Text(
              '← Easter Egg Menü',
              style: TextStyle(color: Color(0xFFFFD700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSchemeOption(
    String name,
    String emoji,
    Color color1,
    Color color2,
  ) {
    final isActive =
        _currentColorScheme == name.split(' ')[0]; // Extract first word

    return InkWell(
      onTap: () {
        Navigator.pop(context);
        // APPLY COLOR SCHEME (v5.39)
        setState(() {
          _currentColorScheme = name.split(' ')[0];

          // v5.40 - Track for achievements
          _triedColorSchemes.add(name.split(' ')[0]);
          if (_triedColorSchemes.length >= 5) {
            _unlockAchievement('farb_meister');
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$emoji ${name.split(" ")[0]}-Farbschema aktiviert'),
            backgroundColor: color1,
            duration: const Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              color1.withValues(alpha: 0.3),
              color2.withValues(alpha: 0.3),
            ],
          ),
          border: Border.all(
            color: isActive
                ? Colors.white.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.2),
            width: isActive ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            WBEmojiIcon(emoji, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (isActive)
                    const Text(
                      'Aktiv',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                ],
              ),
            ),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [color1, color2]),
                border:
                    isActive ? Border.all(color: Colors.white, width: 2) : null,
              ),
              child: isActive
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  // About Portal (v5.38 - Vollständig)
  void _showAboutPortal() {
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: Colors.black.withValues(alpha: 0.95),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Color(0xFFFFD700)),
            SizedBox(width: 10),
            Text('Über das Portal', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Weltenbibliothek',
                style: TextStyle(
                  color: Color(0xFF64B5F6),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Vier Welten · Deep Research',
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
              const SizedBox(height: 20),
              const Text(
                'Das Portal verbindet vier Welten:',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildWorldDescription(
                'Materie',
                'Die physische Realität. Forschung, Fakten, Geopolitik und Wissen.',
                const Color(0xFF2196F3),
              ),
              const SizedBox(height: 12),
              _buildWorldDescription(
                'Energie',
                'Die spirituelle Dimension. Spirit, Bewusstsein, Archetypen und Symbolik.',
                const Color(0xFF9C27B0),
              ),
              const SizedBox(height: 12),
              _buildWorldDescription(
                'Vorhang',
                'Die verborgene Dimension. Symbolik, Macht, Medienmanipulation und Psychologie.',
                const Color(0xFFC9A84C),
              ),
              const SizedBox(height: 12),
              _buildWorldDescription(
                'Ursprung',
                'Das grosse Geheimnis. Bewusstsein, CIA-Dokumente, Zeitleisten und Kosmologie.',
                const Color(0xFF00D4AA),
              ),
              const SizedBox(height: 20),
              const Text(
                'Bildquellen',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Erdtexturen: Solar System Scope (CC BY 4.0), basierend auf '
                'NASA-Daten. HDRI-Licht: Poly Haven (CC0).',
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ],
          ),
        ),
        actions: [
          // v5.41 - FIX 2: Zurück zum Easter Egg (About Portal)
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showEasterEgg();
            },
            child: const Text(
              '← Easter Egg Menü',
              style: TextStyle(color: Color(0xFFFFD700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorldDescription(String title, String description, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // 📱 NEW: Use context extension for responsive values

    // ✅ SMOOTH LOADING: Zeige Loader bis Portal bereit
    if (!_portalReady) {
      return Scaffold(
        backgroundColor: const Color(0xFF1A1614),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pulsierender Portal-Loader
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.8, end: 1.2),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeInOut,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: WBBoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF2196F3).withValues(alpha: 0.5),
                            const Color(0xFF9C27B0).withValues(alpha: 0.5),
                          ],
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_awesome,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
                onEnd: () {
                  // Loop animation
                  if (mounted && !_portalReady) {
                    setState(() {});
                  }
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Portal wird geladen...',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final wide = wbIsWide(context);
    Widget part(Widget row) => wide ? Expanded(child: row) : row;

    return Stack(
      children: [
        Scaffold(
          body: GestureDetector(
            // Touch-Interactive Particles (v5.37 - Improvement 1.2)
            onPanUpdate: (details) {
              setState(() {
                _touchPosition = details.localPosition;
              });
            },
            onPanEnd: (_) {
              setState(() {
                _touchPosition = null;
              });
            },
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const WBBoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, 0.3),
                  radius: 1.4,
                  colors: [
                    Color(0xFF0E0C0B),
                    Color(0xFF080706),
                    Color(0xFF000004),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  // CINEMATIC AMBIENT BACKDROP (Phase 1): adaptive, muted,
                  // seamless video loop with a still fallback. Degrades to the
                  // still on weak devices / reduce-motion / battery-saver / load
                  // error (handled inside WbAdaptiveBackdrop). Replaces the
                  // former Nebula + Starfield procedural painters.
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: WbAdaptiveBackdrop(
                        videoAsset: 'assets/videos/portal_ambient_loop.mp4',
                        fallbackImage:
                            'assets/images/portal_ambient_fallback.webp',
                        fit: BoxFit.cover,
                        // Portal-Home: always try the loop (the portal visual is
                        // gone, the video IS the centerpiece). Reduce-motion /
                        // load error / sustained jank still fall back to the
                        // still inside WbAdaptiveBackdrop.
                        forceVideo: true,
                        // Light scrim so text stays legible while the loop
                        // remains clearly visible.
                        overlayColor: Colors.black.withValues(alpha: 0.10),
                      ),
                    ),
                  ),

                  // ADVANCED PARTICLE SYSTEM (Phase 5: adaptive count via
                  // _adaptiveParticleCount(); whole layer skipped under OS
                  // reduce-motion).
                  if (!_reduceMotion)
                    ...List.generate(_particles.length, (index) {
                      return AnimatedBuilder(
                        animation: _particleController,
                        builder: (context, child) {
                          final particle = _particles[index];
                          final progress =
                              (_particleController.value + particle.offset) %
                                  1.0;

                          // Orbital movement around portal center
                          final angle =
                              progress * 2 * math.pi + particle.angleOffset;
                          final radius =
                              particle.orbitRadius * (0.3 + progress * 0.7);
                          var x = size.width / 2 + math.cos(angle) * radius;
                          var y = size.height / 2 + math.sin(angle) * radius;

                          // Touch-Interactive Particles (v5.37 - Improvement 1.2)
                          if (_touchPosition != null) {
                            final dx = x - _touchPosition!.dx;
                            final dy = y - _touchPosition!.dy;
                            final distance = math.sqrt(dx * dx + dy * dy);
                            const pushRadius =
                                150.0; // Particles flee within 150px

                            if (distance < pushRadius) {
                              final pushStrength =
                                  (1.0 - distance / pushRadius) * 60.0;
                              x += (dx / distance) * pushStrength;
                              y += (dy / distance) * pushStrength;
                            }
                          }

                          // Depth-based opacity and size
                          final depth = math.sin(progress * math.pi);
                          final opacity =
                              (0.2 + depth * 0.8) * particle.brightness;
                          final particleSize =
                              particle.size * (0.5 + depth * 1.5);

                          return Positioned(
                            left: x - particleSize / 2,
                            top: y - particleSize / 2,
                            child: Opacity(
                              opacity: opacity.clamp(0.0, 1.0),
                              child: Container(
                                width: particleSize,
                                height: particleSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      particle.color.withValues(alpha: 0.9),
                                      particle.color.withValues(alpha: 0.0),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: particle.color.withValues(
                                        alpha: 0.6,
                                      ),
                                      blurRadius: particleSize * 2,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),

                  // MAIN CONTENT — Cinematic Portal Design
                  // Scroll-safe: auf kleinen Geräten würde die Column mit den
                  // Spacern + Portal (280px) + Bannern + 2x2-Welt-Grid sonst
                  // vertikal überlaufen ("abgeschnitten"). LayoutBuilder +
                  // ConstrainedBox(minHeight) + IntrinsicHeight behält das
                  // luftige Layout auf hohen Screens und scrollt sonst.
                  SafeArea(
                    child: WbColumn(child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: IntrinsicHeight(
                              child: Column(
                                children: [
                                  // ── Top bar ──
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      16,
                                      24,
                                      0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  'Anno MMXXVI',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    letterSpacing: 0,
                                                    color:
                                                        Colors.white.withValues(
                                                      alpha: 0.42,
                                                    ),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                Container(
                                                  width: 5,
                                                  height: 5,
                                                  margin: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: Colors.white
                                                        .withValues(alpha: 0.5),
                                                  ),
                                                ),
                                                Text(
                                                  'Vol. V',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    letterSpacing: 0,
                                                    color:
                                                        Colors.white.withValues(
                                                      alpha: 0.42,
                                                    ),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Willkommen, Reisender',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.white.withValues(
                                                  alpha: 0.78,
                                                ),
                                                fontWeight: FontWeight.w300,
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const DailyStreakIndicator(),
                                            _buildIconBtn(Icons.settings, () {
                                              HapticService.lightImpact();
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const ProfileSettingsScreen(),
                                                ),
                                              );
                                            }),
                                            if (kIsWeb) ...const [
                                              WebAdminButton(),
                                              SizedBox(width: 8),
                                              WebLogoutButton(),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  // ── Schnellzugriff (kompakt, oben statt unten
                                  // -- haelt den unteren Bereich frei fuer den
                                  // Ambient-Loop). ──
                                  _buildTopQuickAccess(),

                                  const Spacer(),

                                  // ── Wordmark ──
                                  // Also the hidden easter-egg trigger now that
                                  // the portal visual is gone: 10 taps = easter
                                  // egg, long-press = direct. The ambient video
                                  // loop plays behind it.
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: _handlePortalTap,
                                    onLongPress: () {
                                      HapticService.heavyImpact();
                                      SoundService.playUnlockSound();
                                      _showEasterEgg();
                                    },
                                    child: AnimatedBuilder(
                                      animation: Listenable.merge([
                                        _wordmarkController,
                                        _tapPulseController,
                                      ]),
                                      builder: (context, child) {
                                        final tapScale = 1.0 +
                                            _tapPulseController.value * 0.06;
                                        return Transform.scale(
                                          scale: tapScale,
                                          child: Column(
                                            children: [
                                              _buildWordmarkRow(
                                                'Welten',
                                                _wordmarkController.value,
                                                0.0,
                                                isGradient: false,
                                              ),
                                              const SizedBox(height: 2),
                                              _buildWordmarkRow(
                                                'Bibliothek',
                                                _wordmarkController.value,
                                                0.12,
                                                isGradient: true,
                                              ),
                                              const SizedBox(height: 18),
                                              Opacity(
                                                opacity: ((_wordmarkController
                                                                .value -
                                                            0.7) /
                                                        0.3)
                                                    .clamp(0.0, 1.0),
                                                child: Text(
                                                  'Wähle deine Welt · vier Pfade, ein Ursprung',
                                                  style: TextStyle(
                                                    fontStyle: FontStyle.italic,
                                                    fontSize: 14,
                                                    color: Colors.white
                                                        .withValues(
                                                            alpha: 0.46),
                                                    letterSpacing: 0,
                                                    fontWeight: FontWeight.w300,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                              // Easter-egg tap progress (3+ taps).
                                              AnimatedOpacity(
                                                opacity: _portalTapCount >= 3
                                                    ? 1.0
                                                    : 0.0,
                                                duration: const Duration(
                                                    milliseconds: 200),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 14),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: List.generate(
                                                      10,
                                                      (i) => Container(
                                                        width: 5,
                                                        height: 5,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 2.5),
                                                        decoration:
                                                            BoxDecoration(
                                                          shape:
                                                              BoxShape.circle,
                                                          color: i <
                                                                  _portalTapCount
                                                              ? const Color(
                                                                  0xFFFFD479)
                                                              : Colors.white
                                                                  .withValues(
                                                                      alpha:
                                                                          0.15),
                                                          boxShadow:
                                                              i < _portalTapCount
                                                                  ? [
                                                                      const BoxShadow(
                                                                        color: Color(
                                                                            0xFFFFD479),
                                                                        blurRadius:
                                                                            8,
                                                                      ),
                                                                    ]
                                                                  : null,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),

                                  const Spacer(),

                                  // PWA-Tipp (nur Web, einmal pro User dismissbar).
                                  const PwaInstallHint(),
                                  // Profile-Quest-Banner — versteckt sich automatisch wenn
                                  // bereits ein Profil existiert (Materie/Energie).
                                  const ProfileQuestBanner(),
                                  // ⚔️ K2: Tages-Challenges (versteckt sich wenn keine
                                  // Challenges für heute angelegt).
                                  const DailyChallengesBanner(),

                                  // CINEMA-MODE v6: Heute entdecken — daily feature card.
                                  TodayForYouPanel(
                                    onOpenWorld: (i) =>
                                        _navigateWithCinematicTransition(
                                      const [
                                        MaterieWorldWrapper(),
                                        EnergieWorldWrapper(),
                                        VorhangWorldWrapper(),
                                        UrsprungWorldWrapper(),
                                      ][i],
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // ── World cards (2×2 Quad-Portal Grid) ──
                                  // Auf PC: max 800px breit damit Kacheln nicht riesig werden.
                                  // Mobile (Container.maxWidth ≤ 600) bleibt voll-breit.
                                  Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: kWbColumn,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        // On a wide window all four in a row.
                                        child: Flex(
                                          direction: wide
                                              ? Axis.horizontal
                                              : Axis.vertical,
                                          children: [
                                            part(Row(
                                              children: [
                                                Expanded(
                                                  child: _buildQuadWorldCard(
                                                    cardKey: _materieButtonKey,
                                                    index: 0,
                                                    eyebrow: 'Welt I',
                                                    title: 'MATERIE',
                                                    subtitle: 'Wissen · Fakten',
                                                    primaryColor: const Color(
                                                      0xFF3B82F6,
                                                    ),
                                                    deepColor: const Color(
                                                      0xFF040D1F,
                                                    ),
                                                    labelColor: const Color(
                                                      0xFF7DA7FF,
                                                    ),
                                                    icon: Icons.public,
                                                    onTap: () =>
                                                        _navigateWithCinematicTransition(
                                                      const MaterieWorldWrapper(),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: _buildQuadWorldCard(
                                                    cardKey: _energieButtonKey,
                                                    index: 1,
                                                    eyebrow: 'Welt II',
                                                    title: 'Energie',
                                                    subtitle: 'Spirit · Mystik',
                                                    primaryColor: const Color(
                                                      0xFFA855F7,
                                                    ),
                                                    deepColor: const Color(
                                                      0xFF0C0318,
                                                    ),
                                                    labelColor: const Color(
                                                      0xFFC79AFF,
                                                    ),
                                                    icon: Icons.auto_awesome,
                                                    onTap: () =>
                                                        _navigateWithCinematicTransition(
                                                      const EnergieWorldWrapper(),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )),
                                            const SizedBox(
                                                width: 10, height: 10),
                                            part(Row(
                                              children: [
                                                Expanded(
                                                  child: _buildQuadWorldCard(
                                                    index: 2,
                                                    eyebrow: 'Welt III',
                                                    title: 'Vorhang',
                                                    subtitle:
                                                        'Psychologie · Macht',
                                                    primaryColor: const Color(
                                                      0xFFC9A84C,
                                                    ),
                                                    deepColor: const Color(
                                                      0xFF0D0B00,
                                                    ),
                                                    labelColor: const Color(
                                                      0xFFE0C872,
                                                    ),
                                                    icon: Icons.psychology,
                                                    onTap: () =>
                                                        _navigateWithCinematicTransition(
                                                      const VorhangWorldWrapper(),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: _buildQuadWorldCard(
                                                    index: 3,
                                                    eyebrow: 'Welt IV',
                                                    title: 'Ursprung',
                                                    subtitle:
                                                        'Bewusstsein · CIA',
                                                    primaryColor: const Color(
                                                      0xFF00D4AA,
                                                    ),
                                                    deepColor: const Color(
                                                      0xFF050510,
                                                    ),
                                                    labelColor: const Color(
                                                      0xFF40E8C0,
                                                    ),
                                                    icon: Icons.all_inclusive,
                                                    onTap: () =>
                                                        _navigateWithCinematicTransition(
                                                      const UrsprungWorldWrapper(),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )),
                                          ],
                                        ),
                                      ),
                                    ), // ConstrainedBox close
                                  ), // Center close

                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    )),
                  ),
                ],
              ),
            ),
          ), // GestureDetector closing
        ), // Scaffold closing
        // TUTORIAL OVERLAY (v5.37 - Improvement 5.5)
        if (_showTutorial)
          TutorialOverlay(
            onComplete: () async {
              // ✅ KRITISCH: Tutorial-Abschluss speichern!
              await markTutorialAsShown();
              if (mounted) {
                setState(() => _showTutorial = false);
              }
            },
          ),
      ],
    );
  }

  // ── Schnellzugriff-Bar: 5 Icon-Buttons fuer haeufig genutzte Features ──
  // Compact quick-access row, placed near the top of the home area (icons only)
  // so the lower part of the screen stays free for the ambient loop.
  Widget _buildTopQuickAccess() {
    final items = [
      _QuickAccessItem(
        icon: Icons.search_rounded,
        label: 'Suche',
        color: const Color(0xFF7DA7FF),
        onTap: () =>
            _navigateWithCinematicTransition(const MaterieWorldWrapper()),
      ),
      _QuickAccessItem(
        icon: Icons.emoji_events_rounded,
        label: 'Erfolge',
        color: const Color(0xFFFFD700),
        onTap: () => Navigator.pushNamed(context, '/achievements'),
      ),
      _QuickAccessItem(
        icon: Icons.leaderboard_rounded,
        label: 'Rangliste',
        color: const Color(0xFFC79AFF),
        onTap: () => Navigator.pushNamed(context, '/leaderboard'),
      ),
      _QuickAccessItem(
        icon: Icons.notifications_none_rounded,
        label: 'Benachrichtigungen',
        color: const Color(0xFF40E8C0),
        onTap: () => Navigator.pushNamed(context, '/notifications'),
      ),
      _QuickAccessItem(
        icon: Icons.person_outline_rounded,
        label: 'Profil',
        color: const Color(0xFFFF9AB2),
        onTap: () => Navigator.pushNamed(context, '/profile_settings'),
      ),
      _QuickAccessItem(
        icon: Icons.view_in_ar_rounded,
        label: '3D',
        color: const Color(0xFF40E8C0),
        onTap: () => Navigator.pushNamed(context, '/showcase3d'),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children:
            items.map((item) => _buildTopQuickAccessButton(item)).toList(),
      ),
    );
  }

  Widget _buildTopQuickAccessButton(_QuickAccessItem item) {
    return GestureDetector(
      onTap: () {
        HapticService.selectionClick();
        item.onTap();
      },
      child: Tooltip(
        message: item.label,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: item.color.withValues(alpha: 0.12),
            border: Border.all(
              color: item.color.withValues(alpha: 0.28),
              width: 1,
            ),
          ),
          child: Icon(item.icon, color: item.color, size: 20),
        ),
      ),
    );
  }

  // ── CINEMA-MODE v6: Daily feature card ──

  // ── Design-bundle helpers ──

  Widget _buildIconBtn(IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.06),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Icon(
          icon,
          size: 16,
          color: Colors.white.withValues(alpha: 0.85),
        ),
      ),
    );
  }

  Widget _buildWordmarkRow(
    String text,
    double anim,
    double delayFrac, {
    required bool isGradient,
  }) {
    final letters = text.split('');
    final total = letters.length;
    // FittedBox: das Wordmark (fontSize 38 + letterSpacing 10) ist auf schmalen
    // Phones breiter als der Screen und würde sonst horizontal abgeschnitten.
    // scaleDown verkleinert nur wenn nötig, lässt es auf breiten Screens gleich.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(total, (i) {
          final start = delayFrac + i * (0.55 / total);
          final end = (start + 0.18).clamp(0.0, 1.0);
          final t = ((anim - start) / (end - start)).clamp(0.0, 1.0);
          final child = Transform.translate(
            offset: Offset(0, 40 * (1 - t)),
            child: Opacity(
              opacity: t,
              child: isGradient
                  ? ShaderMask(
                      shaderCallback: (b) => const LinearGradient(
                        colors: [
                          Color(0xFF5B8DEF),
                          Color(0xFFA78BFA),
                          Color(0xFFE879F9),
                        ],
                      ).createShader(
                        Rect.fromLTWH(0, 0, b.width * total, b.height),
                      ),
                      child: Text(
                        letters[i] == ' ' ? ' ' : letters[i],
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w300,
                          fontSize: 38,
                          letterSpacing: 0,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                    )
                  : Text(
                      letters[i] == ' ' ? ' ' : letters[i],
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w200,
                        fontSize: 38,
                        letterSpacing: 0,
                        color: Colors.white.withValues(alpha: 0.96),
                        height: 1,
                        shadows: [
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.18),
                            blurRadius: 40,
                          ),
                        ],
                      ),
                    ),
            ),
          );
          return child;
        }),
      ),
    );
  }

  Widget _buildQuadWorldCard({
    Key? cardKey,
    required String eyebrow,
    required String title,
    required String subtitle,
    required Color primaryColor,
    required Color deepColor,
    required Color labelColor,
    required IconData icon,
    required VoidCallback onTap,
    int index = 0,
  }) {
    // WbTapScale: einheitliches Scale-on-Press + Haptik (reduce-motion-bewusst).
    // WbAnimatedEntrance: gestaffelter Eintritt -- Welt I -> IV kaskadieren rein.
    return WbAnimatedEntrance(
      index: index,
      child: Semantics(
        button: true,
        label: 'Welt $title öffnen',
        hint: subtitle,
        child: WbTapScale(
          key: cardKey,
          haptic: WbHaptic.medium,
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                // Responsive Höhe: kleine Phones bekommen etwas mehr Höhe damit
                // Chip + Titel + Subtitle + Badge-Row nicht clippen; Tablets dürfen
                // moderat wachsen. Clamp hält es kompakt.
                height: context.isSmallPhone ? 158 : context.rw(150),
                decoration: WBBoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      // Translucent glass so the ambient loop shows through the
                      // BackdropFilter blur above.
                      deepColor.withValues(alpha: 0.55),
                      Color.lerp(deepColor, primaryColor, 0.14)!
                          .withValues(alpha: 0.55),
                    ],
                  ),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.24),
                    width: 1,
                  ),
                  // Token-Tiefe: farbiger Welt-Glow + Kontaktschatten (WBElevation).
                  boxShadow: WBElevation.glow(primaryColor, intensity: 0.9),
                ),
                child: Stack(
                  children: [
                    // B1: Cycles-rendered 3D world orb (drag to spin).
                    // Sits behind the text so labels stay readable; the
                    // radial glow doubles as placeholder while loading.
                    Positioned(
                      right: -10,
                      bottom: -10,
                      child: WBTurntable(
                        atlas: 'assets/models/turntables/orb_'
                            '${const [
                          'materie',
                          'energie',
                          'vorhang',
                          'ursprung'
                        ][index.clamp(0, 3)]}'
                            '.webp',
                        semanticLabel: '3D-Weltkugel $title',
                        size: 96,
                        initialTurn: index * 0.23,
                        secondsPerTurn: 24 + index * 3,
                        placeholder: Container(
                          decoration: WBBoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                primaryColor.withValues(alpha: 0.30),
                                primaryColor.withValues(alpha: 0.05),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Grid texture
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: CustomPaint(
                          painter: _GridLinePainter(
                            primaryColor.withValues(alpha: 0.04),
                          ),
                        ),
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Eyebrow chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: WBBoxDecoration(
                              color: primaryColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: primaryColor.withValues(alpha: 0.40),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              eyebrow,
                              style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 0,
                                color: labelColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Icon + Title
                          Row(
                            children: [
                              Icon(icon, color: primaryColor, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w200,
                                    letterSpacing: 0,
                                    color: Colors.white,
                                    height: 1,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Subtitle
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.48),
                              letterSpacing: 0.3,
                            ),
                          ),
                          const Spacer(),
                          // Live badge (the 3D orb is the visual call to action)
                          Row(
                            children: [
                              LiveWorldBadge(
                                world: title.toLowerCase(),
                                accent: primaryColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _navigateWithCinematicTransition(
    Widget screen, {
    String targetWorld = '',
  }) async {
    // Bestimme Welt-Typ automatisch wenn nicht explizit übergeben
    if (targetWorld.isEmpty) {
      if (screen is MaterieWorldWrapper) {
        targetWorld = 'materie';
      } else if (screen is EnergieWorldWrapper) {
        targetWorld = 'energie';
      } else if (screen is VorhangWorldWrapper) {
        targetWorld = 'vorhang';
      } else if (screen is UrsprungWorldWrapper) {
        targetWorld = 'ursprung';
      } else {
        targetWorld = 'materie'; // Fallback
      }
    }

    // 📳 HAPTIC: Medium Impact beim Start (v5.40)
    HapticService.mediumImpact();

    // Kurze Verzögerung für Haptic-Sync
    await Future.delayed(const Duration(milliseconds: 100));

    if (!mounted) return;

    // 📳 HAPTIC: Heavy Impact beim Warp-Start (v5.40)
    HapticService.heavyImpact();

    // 🎬 CINEMATIC ÜBERGANG — Alle 4 Welten unterstützt
    // Materie/Energie: echte MP4-Videos
    // Vorhang/Ursprung: programmatische Vortex-Animation mit Welt-Farben
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorldTransitionVideo(
          targetScreen: screen,
          targetWorld: targetWorld,
        ),
      ),
    );

    // Track world switch for achievements (v5.40)
    _worldSwitchCount++;
    if (_worldSwitchCount >= 10) {
      _unlockAchievement('welten_reisender');
    }
  }

  // v5.40 - 2.1: Hidden Facts Dialog
  void _showHiddenFacts() {
    int currentFactIndex = 0;
    final facts = HiddenFacts.getAllFacts();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final fact = facts[currentFactIndex];
          return WBAlertDialog(
            backgroundColor: Colors.black.withValues(alpha: 0.95),
            shape: WBSlabShape(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                const Icon(Icons.auto_stories, color: Color(0xFFFFD700)),
                const SizedBox(width: 10),
                Text(
                  '${fact['title']}',
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: WBBoxDecoration(
                      color: const Color(0xFF2196F3).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      fact['category']!,
                      style: const TextStyle(
                        color: Color(0xFF64B5F6),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    fact['fact']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      facts.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: currentFactIndex == index
                              ? const Color(0xFFFFD700)
                              : Colors.white24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Fact ${currentFactIndex + 1} von ${facts.length}',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              // v5.41 - FIX 2: Zurück zum Easter Egg statt schließen
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showEasterEgg();
                },
                child: const Text(
                  '← Easter Egg Menü',
                  style: TextStyle(color: Color(0xFFFFD700)),
                ),
              ),
              if (currentFactIndex > 0)
                TextButton(
                  onPressed: () {
                    setState(() {
                      currentFactIndex--;
                    });
                  },
                  child: const Text(
                    '← Zurück',
                    style: TextStyle(color: Color(0xFF64B5F6)),
                  ),
                ),
              if (currentFactIndex < facts.length - 1)
                TextButton(
                  onPressed: () {
                    setState(() {
                      currentFactIndex++;
                    });
                    if (currentFactIndex == facts.length - 1) {
                      _unlockAchievement('hidden_facts_scholar');
                    }
                  },
                  child: const Text(
                    'Weiter',
                    style: TextStyle(color: Color(0xFF64B5F6)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // v5.40 - 2.3: Achievements Dialog
  void _showAchievements() {
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: Colors.black.withValues(alpha: 0.95),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.emoji_events, color: Color(0xFFFFD700)),
            SizedBox(width: 10),
            Text('Achievements', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Achievement Stats
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: WBBoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF2196F3).withValues(alpha: 0.2),
                        const Color(0xFF9C27B0).withValues(alpha: 0.2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${_unlockedAchievements.length}/${AchievementData.getAllAchievements().length}',
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Freigeschaltete Achievements',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Achievement List
                ...AchievementData.getAllAchievements().map((achievement) {
                  final isUnlocked = _unlockedAchievements.contains(
                    achievement['id'],
                  );
                  final rarityColor = AchievementData.getRarityColor(
                    achievement['rarity'],
                  );

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: WBBoxDecoration(
                      color: isUnlocked
                          ? rarityColor.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isUnlocked ? rarityColor : Colors.white24,
                        width: isUnlocked ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Opacity(
                          opacity: isUnlocked ? 1.0 : 0.3,
                          child: WBEmojiIcon(achievement['icon'], size: 32),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                achievement['title'],
                                style: TextStyle(
                                  color:
                                      isUnlocked ? rarityColor : Colors.white38,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                achievement['description'],
                                style: TextStyle(
                                  color: isUnlocked
                                      ? Colors.white70
                                      : Colors.white24,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isUnlocked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: WBBoxDecoration(
                              color: rarityColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '+${achievement['points']}',
                              style: TextStyle(
                                color: rarityColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        actions: [
          // v5.41 - FIX 2: Zurück zum Easter Egg (Achievements)
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showEasterEgg();
            },
            child: const Text(
              '← Easter Egg Menü',
              style: TextStyle(color: Color(0xFFFFD700)),
            ),
          ),
        ],
      ),
    );
  }

  // v5.40 - 3.2: Show Golden Portal Unlock
  void _showGoldenPortalUnlock() {
    HapticService.heavyImpact();
    SoundService.playAchievementSound();

    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: Colors.black.withValues(alpha: 0.95),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.stars, color: Color(0xFFFFD700)),
            SizedBox(width: 10),
            Text(
              'Goldenes Portal freigeschaltet!',
              style: TextStyle(color: Color(0xFFFFD700), fontSize: 20),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFD700),
                    const Color(0xFFFF9800).withValues(alpha: 0.5),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: const Center(
                child: Text('👑', style: TextStyle(fontSize: 48)),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Du hast das Portal 50x getappt!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Das goldene Portal ist nun freigeschaltet. Es erscheint mit goldenen Partikeln und Effekten!',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Fantastisch!',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // v5.40 - 4.1: Share Portal Stats
  void _sharePortalStats() {
    final statsText = '''
🌀 WELTENBIBLIOTHEK - Meine Portal-Stats

📊 Statistiken:
• Portal-Taps: $_totalPortalTaps
• Welten-Wechsel: $_worldSwitchCount
• Achievements: ${_unlockedAchievements.length}/${AchievementData.getAllAchievements().length}
• Farbschema: $_currentColorScheme
${_goldenPortalUnlocked ? '• 👑 Goldenes Portal FREIGESCHALTET!' : ''}

🎮 Entdecke die Weltenbibliothek selbst!
''';

    // Show share dialog (web-compatible)
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: Colors.black.withValues(alpha: 0.95),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.share, color: Color(0xFFFFD700)),
            SizedBox(width: 10),
            Text('Stats teilen', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2196F3)),
              ),
              child: SelectableText(
                statsText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Kopiere den Text und teile ihn auf Social Media!',
              style: TextStyle(color: Colors.white54, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          // v5.41 - FIX 2: Zurück zum Easter Egg (Share Stats)
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showEasterEgg();
            },
            child: const Text(
              '← Easter Egg Menü',
              style: TextStyle(color: Color(0xFFFFD700)),
            ),
          ),
        ],
      ),
    );
  }

  // v5.40 - Achievement Unlock Handler (FIXED: Persistent Storage)
  Future<void> _unlockAchievement(String achievementId) async {
    final achievementService = AchievementService();

    // ✅ PERSISTENT UNLOCK via AchievementService
    final unlocked = await achievementService.incrementProgress(achievementId);

    if (unlocked && !_unlockedAchievements.contains(achievementId)) {
      setState(() {
        _unlockedAchievements.add(achievementId);
      });

      HapticService.mediumImpact();
      SoundService.playAchievementSound();

      final achievement = AchievementData.getAchievement(achievementId);
      if (achievement != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                WBEmojiIcon(achievement['icon'], size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Achievement freigeschaltet!',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        achievement['title'],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Text(
                  '+${achievement['points']}',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            backgroundColor: AchievementData.getRarityColor(
              achievement['rarity'],
            ).withValues(alpha: 0.9),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}

/// Particle Data Class
class Particle {
  final int index;
  late final double size;
  late final Color color;
  late final double orbitRadius;
  late final double angleOffset;
  late final double offset;
  late final double brightness;

  Particle({required this.index}) {
    final random = math.Random(index);
    size = 2 + random.nextDouble() * 4;

    // Color variety
    final colorType = random.nextInt(4);
    color = colorType == 0
        ? const Color(0xFF2196F3) // Blue
        : colorType == 1
            ? const Color(0xFF9C27B0) // Purple
            : colorType == 2
                ? const Color(0xFFFFD700) // Gold
                : const Color(0xFF64B5F6); // Light Blue

    orbitRadius = 100 + random.nextDouble() * 200;
    angleOffset = random.nextDouble() * 2 * math.pi;
    offset = random.nextDouble();
    brightness = 0.4 + random.nextDouble() * 0.6;
  }
}

/// Subtle grid-line texture for world cards.
class _GridLinePainter extends CustomPainter {
  final Color color;
  _GridLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.6;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridLinePainter old) => old.color != color;
}

// Data holder for quick-access bar items.
class _QuickAccessItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAccessItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}
