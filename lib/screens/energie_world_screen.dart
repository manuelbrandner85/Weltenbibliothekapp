import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'energie/home_tab_v5.dart';
import 'energie/spirit_tab_modern.dart';
import 'energie/energie_community_tab_modern.dart';
import 'energie/energie_karte_tab_pro.dart';
import 'shared/unified_knowledge_tab.dart';
import 'shared/mediathek_screen.dart';
import 'shared/stats_dashboard_screen.dart';
import 'shared/unified_world_map_screen.dart';
import '../widgets/admin_dashboard_button.dart';
import '../services/haptic_service.dart';
import '../services/tabbar_service.dart';
import '../features/admin/state/admin_state.dart';
import '../theme/wb_cinematic_tokens.dart';
import '../widgets/cinematic/wb_glass_app_bar.dart';
import '../widgets/cinematic/wb_floating_nav.dart';
import '../widgets/cinematic/wb_vignette.dart';
import '../widgets/cinematic/wb_ambient_particles.dart';
import '../widgets/global_search_sheet.dart';
import '../widgets/notification_center_button.dart';
import '../widgets/onboarding/world_coachmarks.dart';
import '../config/wb_design.dart'; // 🎨 Welt-Theme (Feature B)
import '../config/day_phase.dart';
import 'profile_settings_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// 🌍 ENERGIE-WELT DASHBOARD — Cinematic Chrome
///
/// Glassmorphic AppBar + Floating Bottom-Nav statt Material-Defaults.
/// Tabs (Home/Spirit/Community/Karte/Wissen) bleiben unverändert.
class EnergieWorldScreen extends ConsumerStatefulWidget {
  const EnergieWorldScreen({super.key});

  @override
  ConsumerState<EnergieWorldScreen> createState() => _EnergieWorldScreenState();
}

class _EnergieWorldScreenState extends ConsumerState<EnergieWorldScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  /// Switches to [index], clamped into the valid tab range so a stray index
  /// (e.g. from a Home-shortcut) can never crash navigation.
  void _switchTab(int index) {
    final safe = TabBarService.clampIndex(index, TabBarService.energieTabs);
    if (safe == _currentIndex) return;
    setState(() => _currentIndex = safe);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(adminStateProvider('energie').notifier).load();
        if (kDebugMode) {
          debugPrint('✅ Energie Screen: Admin-State geladen');
        }
        // First-run coachmarks (one-time, guarded by SharedPreferences).
        WorldCoachmarks.maybeShow(
          context,
          world: 'energie',
          accent: const Color(0xFFC79AFF),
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
      ref.read(adminStateProvider('energie').notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    WBMaterialImages.current = WBWorld.energie;
    final adminState = ref.watch(adminStateProvider('energie'));

    final tabs = [
      EnergieHomeTabV5(
        key: ValueKey('home_${adminState.username}_${adminState.role}'),
        onSwitchTab: _switchTab,
      ),
      const SpiritTabModern(),
      const EnergieCommunityTabModern(),
      const EnergieKarteTabPro(),
      const UnifiedKnowledgeTab(world: 'energie'),
      const MediathekScreen(world: 'energie', embedded: true),
    ];

    // Page list and nav config must stay one-to-one; guard in debug so a
    // future desync is caught before it can RangeError in release.
    assert(
      tabs.length == TabBarService.energieTabs.length,
      'Tab page count (${tabs.length}) != nav item count '
      '(${TabBarService.energieTabs.length}) - keep them in sync.',
    );

    // Clamp defensively: if the lists ever drift apart, navigation stays
    // usable instead of throwing on tabs[_currentIndex].
    final activeIndex = TabBarService.clampIndex(
      _currentIndex,
      TabBarService.energieTabs,
    );

    return Theme(
      data: WbDesign.themeFor(context, 'energie'),
      child: WBScaffold(
        world: WBWorld.energie,
        extendBody: true,
        backgroundColor: const Color(0xFF000004),
        appBar: WBGlassAppBar(
          world: WBWorld.energie,
          showWorldSwitcher: true,
          titleWidget: Text(
            'ENERGIE',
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
            const Positioned.fill(
              child: _CosmicBackground(world: WBWorld.energie),
            ),

            // Ambient particles (Phase 6)
            const Positioned.fill(
              child: WBAmbientParticles(world: WBWorld.energie, count: 35),
            ),

            // Tab-Content + Admin-Button (über Tabs, nur wenn isAdmin)
            Padding(
              padding: const EdgeInsets.only(bottom: 80),
              child: Column(
                children: [
                  AdminDashboardButton(
                    adminState: adminState,
                    world: 'energie',
                  ),
                  Expanded(
                    child: WBTabSwitcher(
                      index: activeIndex,
                      child: tabs[activeIndex],
                    ),
                  ),
                ],
              ),
            ),

            // Vignette als oberster atmosphärischer Layer
            const Positioned.fill(child: IgnorePointer(child: WBVignette())),

            // Day-phase atmospheric scrim
            const Positioned.fill(
              child: IgnorePointer(child: TimeOfDayOverlay(world: 'energie')),
            ),

            // Floating Bottom-Nav
            Align(
              alignment: Alignment.bottomCenter,
              child: WBFloatingNav(
                world: WBWorld.energie,
                activeIndex: activeIndex,
                items: [
                  for (final t in TabBarService.energieTabs)
                    WBFloatingNavItem(icon: t.icon, label: t.label),
                ],
                onChanged: _switchTab,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAppBarActions(
    BuildContext context,
    AdminState adminState,
  ) {
    return [
      IconButton(
        tooltip: 'Suchen',
        icon: const Icon(Icons.search_rounded, color: Color(0xFFC79AFF)),
        iconSize: 22,
        onPressed: () => GlobalSearchSheet.open(context),
      ),
      const NotificationCenterButton(accent: Color(0xFFA855F7)),
      // Overflow menu (declutter): holds Map / Stats / Portal-Switch.
      IconButton(
        tooltip: 'Mehr',
        icon: const Icon(Icons.more_vert, color: Color(0xFFC79AFF)),
        iconSize: 22,
        onPressed: () => _showMoreMenu(context, adminState),
      ),
      if (kDebugMode) _DebugAdminBadge(adminState: adminState),
      // (Admin-Dashboard-Zugang ist jetzt prominenter Banner unter AppBar.)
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
            ref.read(adminStateProvider('energie').notifier).refresh();
          }
        },
        tooltip: 'Profil-Einstellungen',
      ),
    ];
  }

  /// Overflow bottom sheet with the less-frequent navigation actions.
  void _showMoreMenu(BuildContext context, AdminState adminState) {
    const accent = Color(0xFFC79AFF);
    HapticService.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0C0C14),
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
                  world: WBWorld.energie,
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.layers_outlined, color: accent),
                title: const Text(
                  'Vier-Welten-Karte',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const UnifiedWorldMapScreen(world: 'energie'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.analytics_outlined, color: accent),
                title: const Text(
                  'Statistik',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const StatsDashboardScreen(world: 'energie'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.swap_horiz, color: accent),
                title: const Text(
                  'Welt wechseln',
                  style: TextStyle(color: Colors.white),
                ),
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

/// Cosmic-Hintergrund mit subtiler Welt-Atmosphäre.
class _CosmicBackground extends StatelessWidget {
  final WBWorld world;
  const _CosmicBackground({required this.world});

  @override
  Widget build(BuildContext context) {
    final palette = context.wb.palette(world);
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0D0A1A),
                  Color(0xFF050310),
                  Color(0xFF000004),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: RadialGradient(
                center: const Alignment(0, -0.7),
                radius: 1.2,
                colors: [
                  palette.primary.withValues(alpha: 0.10),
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
