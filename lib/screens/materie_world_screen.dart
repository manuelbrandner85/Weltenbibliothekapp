import 'package:weltenbibliothek/widgets/wb/wb_wide.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'materie/home_tab_v5.dart';
import 'materie/recherche_screen.dart';
import 'materie/community_tab_modern.dart';
import 'materie/materie_karte_tab_pro.dart';
import 'shared/unified_knowledge_tab.dart';
import 'shared/mediathek_screen.dart';
import 'shared/world_map_tab.dart';
import '../widgets/admin_dashboard_button.dart';
import '../services/haptic_service.dart';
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

/// 🌍 MATERIE-WELT DASHBOARD — Cinematic Chrome
///
/// Glassmorphic AppBar + Floating Bottom-Nav statt Material-Defaults.
/// Tabs (Home/Kaninchenbau/Community/Karte/Wissen) bleiben unverändert.
class MaterieWorldScreen extends ConsumerStatefulWidget {
  const MaterieWorldScreen({super.key});

  @override
  ConsumerState<MaterieWorldScreen> createState() => _MaterieWorldScreenState();
}

class _MaterieWorldScreenState extends ConsumerState<MaterieWorldScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  /// Pages that stay alive once opened, so typed words, filters, results and
  /// the place on the map are still there after a look at another tab.
  /// Not the community: an open chat marks messages as read and shows the
  /// person as present, so it may only run while it is on screen. Its draft
  /// is stored by the chat itself.
  static const _kept = [1, 3, 4, 5];
  final _opened = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(adminStateProvider('materie').notifier).load();
        if (kDebugMode) {
          debugPrint('✅ Materie Screen: Admin-State geladen');
        }
        // First-run coachmarks (one-time, guarded by SharedPreferences).
        WorldIntro.maybeShow(context, WBWorld.materie);
      }
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      HapticService.lightImpact();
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
      ref.read(adminStateProvider('materie').notifier).refresh();
    }
  }

  void _open(int index) {
    // A field of the tab that goes away must not keep the keyboard open.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    WBMaterialImages.current = WBWorld.materie;
    final kept = _kept.contains(_currentIndex);
    if (kept) _opened.add(_currentIndex);
    final adminState = ref.watch(adminStateProvider('materie'));

    final tabs = [
      MaterieHomeTabV5(
        key: ValueKey('home_${adminState.username}_${adminState.role}'),
        onSwitchTab: _open,
      ),
      const RechercheScreen(),
      const MaterieCommunityTabModern(),
      const WorldMapTab(world: WBWorld.materie, child: MaterieKarteTabPro()),
      const UnifiedKnowledgeTab(world: 'materie'),
      const MediathekScreen(world: 'materie', embedded: true),
    ];

    return WBBackHome(
      atHome: _currentIndex == 0,
      onHome: () => _open(0),
      child: Theme(
        data: WbDesign.themeFor(context, 'materie'),
        child: WBScaffold(
          world: WBWorld.materie,
          fullWidth: true,
          extendBody: true,
          appBar: WBGlassAppBar(
            world: WBWorld.materie,
            showWorldSwitcher: true,
            // On the start page the mentor has his own area at the top.
            showMentor: _currentIndex != 0,
            titleWidget: Text(
              'Materie',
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
                child: WBAmbientParticles(world: WBWorld.materie, count: 35),
              ),

              // Tab content (admin crown sits in the title bar)
              Padding(
                padding: const EdgeInsets.only(bottom: 80),
                child: Column(
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          for (final i in _kept)
                            Offstage(
                              key: ValueKey('tab_$i'),
                              offstage: _currentIndex != i,
                              child: TickerMode(
                                enabled: _currentIndex == i,
                                child: _opened.contains(i)
                                    // The map uses the whole window.
                                    ? WbColumn(
                                        fullWidth: i == 3, child: tabs[i])
                                    : const SizedBox.shrink(),
                              ),
                            ),
                          IgnorePointer(
                            ignoring: kept,
                            child: WBTabSwitcher(
                              index: _currentIndex,
                              child: kept
                                  ? const SizedBox.shrink()
                                  : WbColumn(
                                      // So does the start page.
                                      fullWidth: _currentIndex == 0,
                                      child: tabs[_currentIndex],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Vignette als oberster atmosphärischer Layer (15%)
              const Positioned.fill(child: IgnorePointer(child: WBVignette())),

              // Day-phase atmospheric scrim
              const Positioned.fill(
                child: IgnorePointer(child: TimeOfDayOverlay(world: 'materie')),
              ),

              // Floating Bottom-Nav
              Align(
                alignment: Alignment.bottomCenter,
                child: WBFloatingNav(
                  world: WBWorld.materie,
                  activeIndex: _currentIndex,
                  items: const [
                    WBFloatingNavItem(icon: Icons.home, label: 'Home'),
                    WBFloatingNavItem(icon: Icons.search, label: 'Recherche'),
                    WBFloatingNavItem(icon: Icons.people, label: 'Community'),
                    WBFloatingNavItem(icon: Icons.map, label: 'Karte'),
                    WBFloatingNavItem(icon: Icons.menu_book, label: 'Wissen'),
                    WBFloatingNavItem(
                      icon: Icons.play_circle_outline,
                      label: 'Videos',
                    ),
                  ],
                  onChanged: _open,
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
        icon: const Icon(Icons.search_rounded, color: Color(0xFF6395FF)),
        iconSize: 22,
        onPressed: () => GlobalSearchSheet.open(context),
      ),
      const NotificationCenterButton(accent: Color(0xFF2979FF)),
      // Debug-Indikator (nur Debug-Build)
      if (kDebugMode) _DebugAdminBadge(adminState: adminState),
      // Admin area: small crown with open-work badge (staff only).
      AdminCrownButton(adminState: adminState, world: 'materie'),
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
            ref.read(adminStateProvider('materie').notifier).refresh();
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
