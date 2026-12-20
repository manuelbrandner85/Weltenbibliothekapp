import 'package:weltenbibliothek/widgets/wb/wb_wide.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'ursprung_home_tab.dart';
import 'ursprung_research_tab.dart';
import 'ursprung_community_tab.dart';
import 'ursprung_map_tab.dart';
import '../shared/unified_knowledge_tab.dart';
import '../shared/mediathek_screen.dart';
import '../shared/world_map_tab.dart';
import '../../widgets/admin_dashboard_button.dart';
import '../../services/haptic_service.dart';
import '../../features/admin/state/admin_state.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_floating_nav.dart';
import '../../widgets/wb/wb_back_home.dart';
import '../../widgets/cinematic/wb_vignette.dart';
import '../../widgets/cinematic/wb_ambient_particles.dart';
import '../profile_settings_screen.dart';
import '../../widgets/global_search_sheet.dart';
import '../../widgets/notification_center_button.dart';
import '../onboarding/world_intro.dart';
import '../../config/wb_design.dart'; // 🎨 Welt-Theme (Feature B)
import '../../config/day_phase.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// 🌀 URSPRUNG-WELT DASHBOARD — Cinematic Chrome
///
/// Glassmorphic AppBar + Floating Bottom-Nav.
/// Tabs: Home / Recherche / Community / Karte / Wissen / Videos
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
        WorldIntro.maybeShow(context, WBWorld.ursprung);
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
      const WorldMapTab(world: WBWorld.ursprung, child: UrsprungMapTab()),
      const UnifiedKnowledgeTab(world: 'ursprung'),
      const MediathekScreen(world: 'ursprung', embedded: true),
    ];

    return WBBackHome(
      atHome: _currentIndex == 0,
      onHome: () => setState(() => _currentIndex = 0),
      child: Theme(
        data: WbDesign.themeFor(context, 'ursprung'),
        child: WBScaffold(
          world: WBWorld.ursprung,
          fullWidth: true,
          extendBody: true,
          appBar: WBGlassAppBar(
            world: WBWorld.ursprung,
            showWorldSwitcher: true,
            // On the start page the mentor has his own area at the top.
            showMentor: _currentIndex != 0,
            titleWidget: Text(
              'Ursprung',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w300,
                fontSize: 20,
                letterSpacing: 0,
                color: Colors.white,
              ),
            ),
            actions: _buildAppBarActions(context, adminState),
          ),
          body: Stack(
            children: [
              // Ambient particles
              const Positioned.fill(
                child: WBAmbientParticles(world: WBWorld.ursprung, count: 35),
              ),

              // Tab content (admin crown sits in the title bar)
              Padding(
                padding: const EdgeInsets.only(bottom: 80),
                child: Column(
                  children: [
                    // Responsive: keep tab content centered + width-bounded on
                    // tablet/desktop; phones (<= 600 px) render unchanged.
                    Expanded(
                      child: WBTabSwitcher(
                        index: _currentIndex,
                        child: WbColumn(
                          // Start page and map use the whole window.
                          fullWidth: _currentIndex == 0 || _currentIndex == 3,
                          child: tabs[_currentIndex],
                        ),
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
                    WBFloatingNavItem(icon: Icons.search, label: 'Recherche'),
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
      ),
    );
  }

  List<Widget> _buildAppBarActions(
      BuildContext context, AdminState adminState) {
    return [
      IconButton(
        tooltip: 'Suchen',
        icon: const Icon(Icons.search_rounded, color: Color(0xFF00E9BB)),
        iconSize: 22,
        onPressed: () => GlobalSearchSheet.open(context),
      ),
      const NotificationCenterButton(accent: Color(0xFF00E9BB)),
      // Debug-Indikator (nur Debug-Build)
      if (kDebugMode) _DebugAdminBadge(adminState: adminState),
      // Admin area: small crown with open-work badge (staff only).
      AdminCrownButton(adminState: adminState, world: 'ursprung'),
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
        tooltip: 'Profil und Einstellungen',
      ),
    ];
  }
}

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
            title: const Text('Admin Status'),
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
