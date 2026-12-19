import 'package:weltenbibliothek/widgets/wb/wb_remote_notice.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;

import '../core/auth/admin_resolver.dart';
import 'materie_world_screen.dart';
import '../services/achievement_service.dart';
import '../widgets/cinematic/wb_glass_app_bar.dart';
import '../widgets/cinematic/wb_adaptive_backdrop.dart';
import '../services/points_service.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// Materie-Welt-Wrapper
/// Admin-Check direkt über Supabase profiles.role (nicht OpenClaw).
class MaterieWorldWrapper extends StatefulWidget {
  const MaterieWorldWrapper({super.key});

  @override
  State<MaterieWorldWrapper> createState() => _MaterieWorldWrapperState();
}

class _MaterieWorldWrapperState extends State<MaterieWorldWrapper> {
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
      // AdminResolver kennt 3 Auth-Pfade: Supabase Session, lokales
      // InvisibleAuth-Profile, Web-SharedPref. Root-Admin ('Weltenbibliothek')
      // wird in JEDEM Pfad erkannt → Dashboard erscheint in allen 4 Welten.
      _isAdmin = await AdminResolver.isCurrentUserAdmin();
      if (kDebugMode) debugPrint('👑 MATERIE ADMIN-CHECK: $_isAdmin');
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Materie Admin-Check error: $e');
      _isAdmin = false;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _trackWorldVisit() async {
    try {
      PointsService.instance
          .add('activity', 'visit_materie', 2, world: 'materie')
          .ignore();
      await AchievementService().countDifferent('world_explorer', 'materie');
    } catch (e) {
      if (kDebugMode) debugPrint('materie_world_wrapper: silent catch -> $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return WBScaffold(
        fullWidth: true,
        world: WBWorld.materie,
        backgroundColor: const Color(0xFF070808),
        appBar: WBGlassAppBar(
          world: WBWorld.materie,
          title: 'MATERIE',
          leading: IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.arrow_back, color: Colors.blue),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        // Phase-1 backdrop: world still as the empty/loading state.
        body: WbAdaptiveBackdrop(
          fallbackImage: 'assets/images/world_materie.webp',
          // Same still as the last frame of the world change clip.
          remoteStill: 'assets/worlds/wt_materie.webp',
          videoAsset: 'assets/worlds/wt_load_materie.mp4',
          overlayColor: Colors.black.withValues(alpha: 0.35),
          child: const WBLoading(world: WBWorld.materie),
        ),
      );
    }

    // Admin-Zugang läuft ausschließlich über das prominente Banner
    // (AdminDashboardButton) oben im World-Screen — kein FAB-Doppel.
    if (kDebugMode) debugPrint('👑 MATERIE → admin=$_isAdmin');
    // Admin notice (maintenance or this world's banner) on top.
    return const WbRemoteNotice(world: 'materie', child: MaterieWorldScreen());
  }
}
