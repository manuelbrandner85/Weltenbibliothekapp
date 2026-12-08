import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;

import '../../core/auth/admin_resolver.dart';
import 'vorhang_world_screen.dart';
import '../../services/achievement_service.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_adaptive_backdrop.dart';

import '../onboarding/world_onboarding_screen.dart';
import '../../services/points_service.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// 🎭 Vorhang-Welt-Wrapper
/// Admin-Check direkt über Supabase profiles.role (nicht OpenClaw).
class VorhangWorldWrapper extends StatefulWidget {
  const VorhangWorldWrapper({super.key});

  @override
  State<VorhangWorldWrapper> createState() => _VorhangWorldWrapperState();
}

class _VorhangWorldWrapperState extends State<VorhangWorldWrapper> {
  bool _isLoading = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkAdminAndLoad();
    _trackWorldVisit();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowOnboarding());
  }

  Future<void> _maybeShowOnboarding() async {
    final done = await WorldOnboardingScreen.isCompleted('vorhang');
    if (done || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorldOnboardingScreen.vorhang(
          onComplete: () => Navigator.of(context).pop(),
        ),
        fullscreenDialog: true,
      ),
    );
  }

  Future<void> _checkAdminAndLoad() async {
    try {
      _isAdmin = await AdminResolver.isCurrentUserAdmin();
      if (kDebugMode) debugPrint('👑 VORHANG ADMIN-CHECK: $_isAdmin');
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Vorhang Admin-Check error: $e');
      _isAdmin = false;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _trackWorldVisit() async {
    try {
      PointsService.instance
          .add('activity', 'visit_vorhang', 2, world: 'vorhang')
          .ignore();
      await AchievementService().countDifferent('world_explorer', 'vorhang');
    } catch (e) {
      if (kDebugMode) debugPrint('vorhang_world_wrapper: silent catch -> $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return WBScaffold(
        fullWidth: true,
        world: WBWorld.vorhang,
        backgroundColor: const Color(0xFF000000),
        appBar: WBGlassAppBar(
          world: WBWorld.vorhang,
          title: 'Vorhang',
          leading: IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.arrow_back, color: Color(0xFFC9A84C)),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        // Phase-1 backdrop: world still as the empty/loading state.
        body: WbAdaptiveBackdrop(
          fallbackImage: 'assets/images/world_vorhang.webp',
          // Same still as the last frame of the world change clip.
          remoteStill: 'assets/worlds/wt_vorhang.webp',
          videoAsset: 'assets/worlds/wt_load_vorhang.mp4',
          overlayColor: Colors.black.withValues(alpha: 0.35),
          child: const WBLoading(world: WBWorld.vorhang),
        ),
      );
    }

    // Admin-Zugang läuft ausschließlich über das prominente Banner
    // (AdminDashboardButton) oben im World-Screen — kein FAB-Doppel.
    if (kDebugMode) debugPrint('👑 VORHANG → admin=$_isAdmin');
    return const VorhangWorldScreen();
  }
}
