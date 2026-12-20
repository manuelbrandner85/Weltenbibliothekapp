import 'package:weltenbibliothek/widgets/wb/wb_wide.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'energie/home_tab_v5.dart';
import 'energie/spirit_tab_modern.dart';
import 'energie/energie_community_tab_modern.dart';
import 'energie/energie_karte_tab_pro.dart';
import 'shared/unified_knowledge_tab.dart';
import 'shared/mediathek_screen.dart';
import 'shared/world_map_tab.dart';
import '../widgets/admin_dashboard_button.dart';
import '../services/haptic_service.dart';
import '../services/tabbar_service.dart';
import '../features/admin/state/admin_state.dart';
import '../theme/wb_cinematic_tokens.dart';
import '../widgets/cinematic/wb_glass_app_bar.dart';
import '../widgets/cinematic/wb_floating_nav.dart';
import '../widgets/wb/wb_back_home.dart';
import '../widgets/cinematic/wb_vignette.dart';
import '../widgets/cinematic/wb_ambient_particles.dart';
import '../widgets/global_search_sheet.dart';
import '../widgets/notification_center_button.dart';
import 'onboarding/world_intro.dart';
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
        WorldIntro.maybeShow(context, WBWorld.energie);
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
      const WorldMapTab(world: WBWorld.energie, child: EnergieKarteTabPro()),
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

    return WBBackHome(
      atHome: activeIndex == 0,
      onHome: () => _switchTab(0),
      child: Theme(
        data: WbDesign.themeFor(context, 'energie'),
        child: WBScaffold(
          world: WBWorld.energie,
          fullWidth: true,
          extendBody: true,
          appBar: WBGlassAppBar(
            world: WBWorld.energie,
            showWorldSwitcher: true,
            // On the start page the mentor has his own area at the top.
            showMentor: _currentIndex != 0,
            titleWidget: Text(
              'Energie',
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
              // Ambient particles (Phase 6)
              const Positioned.fill(
                child: WBAmbientParticles(world: WBWorld.energie, count: 35),
              ),

              // Tab content (admin crown sits in the title bar)
              Padding(
                padding: const EdgeInsets.only(bottom: 80),
                child: Column(
                  children: [
                    Expanded(
                      child: WBTabSwitcher(
                        index: activeIndex,
                        child: WbColumn(
                          // Start page and map use the whole window.
                          fullWidth: activeIndex == 0 || activeIndex == 3,
                          child: tabs[activeIndex],
                        ),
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
        icon: const Icon(Icons.search_rounded, color: Color(0xFFBB85FF)),
        iconSize: 22,
        onPressed: () => GlobalSearchSheet.open(context),
      ),
      const NotificationCenterButton(accent: Color(0xFF9E38FF)),
      if (kDebugMode) _DebugAdminBadge(adminState: adminState),
      // Admin area: small crown with open-work badge (staff only).
      AdminCrownButton(adminState: adminState, world: 'energie'),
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
