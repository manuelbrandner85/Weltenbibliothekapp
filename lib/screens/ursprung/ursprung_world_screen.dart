import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'ursprung_home_tab.dart';
import 'ursprung_research_tab.dart';
import 'ursprung_community_tab.dart';
import 'ursprung_map_tab.dart';
import '../shared/unified_knowledge_tab.dart';
import '../shared/mediathek_screen.dart';
import '../shared/stats_dashboard_screen.dart';
import '../shared/unified_world_map_screen.dart';
import '../../widgets/admin_dashboard_button.dart';
import '../../services/haptic_service.dart';
import '../../features/admin/state/admin_state.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_floating_nav.dart';
import '../../widgets/cinematic/wb_vignette.dart';
import '../../widgets/cinematic/wb_ambient_particles.dart';
import '../profile_settings_screen.dart';
import '../../widgets/global_search_sheet.dart';
import '../../widgets/notification_center_button.dart';
import '../../widgets/responsive_web_container.dart';
import '../../widgets/onboarding/world_coachmarks.dart';
import '../../config/wb_design.dart'; // 🎨 Welt-Theme (Feature B)
import '../../config/day_phase.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// 🌀 URSPRUNG-WELT DASHBOARD — Cinematic Chrome
///
/// Glassmorphic AppBar + Floating Bottom-Nav.
/// Tabs: Home / Kaninchenbau / Community / Karte / Wissen
class UrsprungWorldScreen extends ConsumerStatefulWidget {
  const UrsprungWorldScreen({super.key});

  @override
  ConsumerState<UrsprungWorldScreen> createState() =>
      _UrsprungWorldScreenState();
}

class _UrsprungWorldScreenState extends ConsumerState<UrsprungWorldScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(adminStateProvider('ursprung').notifier).load();
        if (kDebugMode) {
          debugPrint('✅ Ursprung Screen: Admin-State geladen');
        }
        // First-run coachmarks (one-time, guarded by SharedPreferences).
        WorldCoachmarks.maybeShow(
          context,
          world: 'ursprung',
          accent: const Color(0xFF00D4AA),
        );
      }
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      HapticService.selectionClick();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(adminStateProvider('ursprung').notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    WBMaterialImages.current = WBWorld.ursprung;
    final adminState = ref.watch(adminStateProvider('ursprung'));

    final tabs = [
      UrsprungHomeTab(
        key: ValueKey('home_${adminState.username}_${adminState.role}'),
        onSwitchTab: (idx) => setState(() => _currentIndex = idx),
      ),
      const UrsprungResearchTab(),
      const UrsprungCommunityTab(),
      const UrsprungMapTab(),
      const UnifiedKnowledgeTab(world: 'ursprung'),
      const MediathekScreen(world: 'ursprung', embedded: true),
    ];

    return Theme(
      data: WbDesign.themeFor(context, 'ursprung'),
      child: WBScaffold(
        world: WBWorld.ursprung,
        extendBody: true,
        backgroundColor: const Color(0xFF090705),
        appBar: WBGlassAppBar(
          world: WBWorld.ursprung,
          showWorldSwitcher: true,
          titleWidget: Text(
            'URSPRUNG',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w300,
              fontSize: 18,
              letterSpacing: 4.0,
              color: Colors.white,
            ),
          ),
          actions: _buildAppBarActions(context, adminState),
        ),
        body: Stack(
          children: [
            // Cosmic-Hintergrund + Welt-Ambient
            const Positioned.fill(child: _CosmicBackground()),

            // Ambient particles
            const Positioned.fill(
              child: WBAmbientParticles(world: WBWorld.ursprung, count: 35),
            ),

            // Tab-Content + Admin-Button (über Tabs, nur wenn isAdmin)
            Padding(
              padding: const EdgeInsets.only(bottom: 80),
              child: Column(
                children: [
                  AdminDashboardButton(
                      adminState: adminState, world: 'ursprung'),
                  // Responsive: keep tab content centered + width-bounded on
                  // tablet/desktop; phones (<= 600 px) render unchanged.
                  Expanded(
                    child: WBTabSwitcher(
                      index: _currentIndex,
                      child: ResponsiveWebContainer(child: tabs[_currentIndex]),
                    ),
                  ),
                ],
              ),
            ),

            // Vignette als oberster atmosphärischer Layer
            const Positioned.fill(
              child: IgnorePointer(child: WBVignette()),
            ),

            // Day-phase atmospheric scrim
            const Positioned.fill(
              child: IgnorePointer(
                child: TimeOfDayOverlay(world: 'ursprung'),
              ),
            ),

            // Floating Bottom-Nav
            Align(
              alignment: Alignment.bottomCenter,
              child: WBFloatingNav(
                world: WBWorld.ursprung,
                activeIndex: _currentIndex,
                items: const [
                  WBFloatingNavItem(icon: Icons.home, label: 'Home'),
                  WBFloatingNavItem(
                      icon: Icons.auto_awesome, label: 'Kaninchenbau'),
                  WBFloatingNavItem(icon: Icons.people, label: 'Community'),
                  WBFloatingNavItem(icon: Icons.map, label: 'Karte'),
                  WBFloatingNavItem(icon: Icons.menu_book, label: 'Wissen'),
                  WBFloatingNavItem(
                      icon: Icons.play_circle_outline, label: 'Videos'),
                ],
                onChanged: (i) => setState(() => _currentIndex = i),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAppBarActions(
      BuildContext context, AdminState adminState) {
    return [
      IconButton(
        tooltip: 'Suchen',
        icon: const Icon(Icons.search_rounded, color: Color(0xFF00D4AA)),
        iconSize: 22,
        onPressed: () => GlobalSearchSheet.open(context),
      ),
      const NotificationCenterButton(accent: Color(0xFF00D4AA)),
      // Overflow menu (declutter): holds Map / Stats / Portal-Switch.
      IconButton(
        tooltip: 'Mehr',
        icon: const Icon(Icons.more_vert, color: Color(0xFF00D4AA)),
        iconSize: 22,
        onPressed: () => _showMoreMenu(context, adminState),
      ),
      // Debug-Indikator (nur Debug-Build)
      if (kDebugMode) _DebugAdminBadge(adminState: adminState),
      // (Admin-Dashboard-Zugang ist jetzt prominenter Banner unter AppBar.)
      // Profil-Einstellungen
      IconButton(
        icon: const Icon(Icons.settings_outlined, color: Colors.white),
        iconSize: 22,
        onPressed: () async {
          HapticService.selectionClick();
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProfileSettingsScreen(),
            ),
          );
          if (mounted) {
            ref.read(adminStateProvider('ursprung').notifier).refresh();
          }
        },
        tooltip: 'Profil-Einstellungen',
      ),
    ];
  }

  /// Overflow bottom sheet with the less-frequent navigation actions.
  void _showMoreMenu(BuildContext context, AdminState adminState) {
    const accent = Color(0xFF00D4AA);
    HapticService.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF100C09),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  world: WBWorld.ursprung,
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.layers_outlined, color: accent),
                title: const Text('Vier-Welten-Karte',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const UnifiedWorldMapScreen(world: 'ursprung'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.analytics_outlined, color: accent),
                title: const Text('Statistik',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const StatsDashboardScreen(world: 'ursprung'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.swap_horiz, color: accent),
                title: const Text('Welt wechseln',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

/// Cosmic-Hintergrund mit Cyan-Atmosphäre für Ursprung-Welt.
class _CosmicBackground extends StatelessWidget {
  const _CosmicBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Tief-dunkler Gradient (Cyan/Tiefes Dunkel)
          const DecoratedBox(
            decoration: WBBoxDecoration(
              world: WBWorld.ursprung,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0F0B08),
                  Color(0xFF090705),
                  Color(0xFF040303),
                ],
              ),
            ),
          ),
          // Cyan-Ambient (radial vom oberen Drittel)
          DecoratedBox(
            decoration: WBBoxDecoration(
              world: WBWorld.ursprung,
              gradient: RadialGradient(
                center: const Alignment(0, -0.7),
                radius: 1.2,
                colors: [
                  const Color(0xFF00D4AA).withValues(alpha: 0.08),
                  Colors.transparent,
                ],
                stops: const [0.0, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Debug-Badge (nur in Debug-Builds).
class _DebugAdminBadge extends StatelessWidget {
  final AdminState adminState;
  const _DebugAdminBadge({required this.adminState});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        adminState.isAdmin ? Icons.check_circle : Icons.cancel,
        color: adminState.isAdmin ? Colors.green : Colors.redAccent,
      ),
      iconSize: 20,
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => WBAlertDialog(
            title: const Text('🐛 ADMIN STATUS'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('isAdmin: ${adminState.isAdmin}'),
                Text('isRootAdmin: ${adminState.isRootAdmin}'),
                Text('World: ${adminState.world}'),
                Text('Backend Verified: ${adminState.backendVerified}'),
                Text('Username: ${adminState.username ?? "null"}'),
                Text('Role: ${adminState.role ?? "null"}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      },
      tooltip: 'Debug: Admin-Status',
    );
  }
}
