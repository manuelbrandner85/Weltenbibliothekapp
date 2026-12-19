import 'package:weltenbibliothek/widgets/wb/wb_remote_notice.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;

import '../core/auth/admin_resolver.dart';
import 'energie_world_screen.dart';
import '../services/achievement_service.dart';
import '../widgets/cinematic/wb_glass_app_bar.dart';
import '../widgets/cinematic/wb_adaptive_backdrop.dart';
import '../services/points_service.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// Energie-Welt-Wrapper
/// Admin-Check direkt über Supabase profiles.role (nicht OpenClaw).
class EnergieWorldWrapper extends StatefulWidget {
  const EnergieWorldWrapper({super.key});

  @override
  State<EnergieWorldWrapper> createState() => _EnergieWorldWrapperState();
}

class _EnergieWorldWrapperState extends State<EnergieWorldWrapper> {
  bool _isLoading = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkAdminAndLoad();
    _trackWorldVisit();
  }

  Future<void> _checkAdminAndLoad() async {
    try {
      // AdminResolver: Supabase Session + InvisibleAuth + Web SharedPref —
      // Root-Admin wird über alle 3 Pfade erkannt.
      _isAdmin = await AdminResolver.isCurrentUserAdmin();
      if (kDebugMode) debugPrint('👑 ENERGIE ADMIN-CHECK: $_isAdmin');
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Energie Admin-Check error: $e');
      _isAdmin = false;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _trackWorldVisit() async {
    try {
      PointsService.instance
          .add('activity', 'visit_energie', 2, world: 'energie')
          .ignore();
      await AchievementService().countDifferent('world_explorer', 'energie');
    } catch (e) {
      if (kDebugMode) debugPrint('energie_world_wrapper: silent catch -> $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return WBScaffold(
        fullWidth: true,
        world: WBWorld.energie,
        backgroundColor: const Color(0xFF070608),
        appBar: WBGlassAppBar(
          world: WBWorld.energie,
          title: 'Energie',
          leading: IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.arrow_back, color: Colors.purple),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        // Phase-1 backdrop: world still as the empty/loading state.
        body: WbAdaptiveBackdrop(
          fallbackImage: 'assets/images/world_energie.webp',
          // Same still as the last frame of the world change clip.
          remoteStill: 'assets/worlds/wt_energie.webp',
          videoAsset: 'assets/worlds/wt_load_energie.mp4',
          overlayColor: Colors.black.withValues(alpha: 0.35),
          child: const WBLoading(world: WBWorld.energie),
        ),
      );
    }

    // Admin-Zugang läuft ausschließlich über das prominente Banner
    // (AdminDashboardButton) oben im World-Screen — kein FAB-Doppel.
    if (kDebugMode) debugPrint('👑 ENERGIE → admin=$_isAdmin');
    // Admin notice (maintenance or this world's banner) on top.
    return const WbRemoteNotice(world: 'energie', child: EnergieWorldScreen());
  }
}
