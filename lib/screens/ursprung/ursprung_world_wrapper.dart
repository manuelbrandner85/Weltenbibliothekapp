import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;

import '../../core/auth/admin_resolver.dart';
import 'ursprung_world_screen.dart';
import '../../services/achievement_service.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_adaptive_backdrop.dart';

import '../onboarding/world_onboarding_screen.dart';
import '../../services/points_service.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// 🌀 Ursprung-Welt-Wrapper
/// Admin-Check direkt über Supabase profiles.role (nicht OpenClaw).
class UrsprungWorldWrapper extends StatefulWidget {
  const UrsprungWorldWrapper({super.key});

  @override
  State<UrsprungWorldWrapper> createState() => _UrsprungWorldWrapperState();
}

class _UrsprungWorldWrapperState extends State<UrsprungWorldWrapper> {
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
    final done = await WorldOnboardingScreen.isCompleted('ursprung');
    if (done || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorldOnboardingScreen.ursprung(
          onComplete: () => Navigator.of(context).pop(),
        ),
        fullscreenDialog: true,
      ),
    );
  }

  Future<void> _checkAdminAndLoad() async {
    try {
      _isAdmin = await AdminResolver.isCurrentUserAdmin();
      if (kDebugMode) debugPrint('👑 URSPRUNG ADMIN-CHECK: $_isAdmin');
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Ursprung Admin-Check error: $e');
      _isAdmin = false;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _trackWorldVisit() async {
    try {
      PointsService.instance
          .add('activity', 'visit_ursprung', 2, world: 'ursprung')
          .ignore();
      await AchievementService().countDifferent('world_explorer', 'ursprung');
    } catch (e) {
      if (kDebugMode) debugPrint('ursprung_world_wrapper: silent catch -> $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return WBScaffold(
        fullWidth: true,
        world: WBWorld.ursprung,
        backgroundColor: const Color(0xFF090705),
        appBar: WBGlassAppBar(
          world: WBWorld.ursprung,
          title: 'Ursprung',
          leading: IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.arrow_back, color: Color(0xFF00D4AA)),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        // Phase-1 backdrop: world still as the empty/loading state.
        body: WbAdaptiveBackdrop(
          fallbackImage: 'assets/images/world_ursprung.webp',
          // Same still as the last frame of the world change clip.
          remoteStill: 'assets/worlds/wt_ursprung.webp',
          videoAsset: 'assets/worlds/wt_load_ursprung.mp4',
          overlayColor: Colors.black.withValues(alpha: 0.35),
          child: const WBLoading(world: WBWorld.ursprung),
        ),
      );
    }

    // Admin-Zugang läuft ausschließlich über das prominente Banner
    // (AdminDashboardButton) oben im World-Screen — kein FAB-Doppel.
    if (kDebugMode) debugPrint('👑 URSPRUNG → admin=$_isAdmin');
    return const UrsprungWorldScreen();
  }
}
