import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode, debugPrint;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
// ✅ FÜR kDebugMode
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart'; // 🖥️ High-Refresh
import 'core/device/wb_quality.dart'; // 🎚️ Adaptive Qualitaet (Phase 5)
import 'widgets/cinematic/cinematic_settings.dart'; // 🎚️ Cinema-Settings-Store
import 'package:app_links/app_links.dart'; // 🔗 Native Deep-Links
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/sqlite_storage_service.dart'; // 🗄️ SQLITE LOCAL STORAGE (Mobile)
// 💾 SHARED PREFERENCES
// Firebase DEAKTIVIERT - Jetzt Cloudflare
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
import 'core/responsive.dart'; // 📐 Global text-scale clamp
import 'screens/shared/wb_3d_showcase_screen.dart'; // 🧊 3D-Schaufenster
import 'screens/cinematic_splash_screen.dart'; // 🎬 Cinematic Splash (Mobile only)
import 'screens/portal_home_screen.dart'; // 🌀 Portal (NACH Tutorial)
import 'services/live_room.dart';
import 'screens/energie/jahreslauf/raunaechte_screen.dart';
import 'services/nachrichten/mitteilung.dart';
import 'services/nachrichten/neues_im_bestand.dart';
import 'services/privacy_mode_service.dart';
import 'widgets/livekit_floating_button.dart'; // 🎈 Schwebender Zurück-zum-Call-Button
import 'core/app_navigator_key.dart'; // 🔑 Globaler Navigator-Key (geteilt)
import 'screens/energie_world_screen.dart'; // ✅ FIXED: Correct path
import 'screens/achievements_screen.dart';
import 'screens/daily_challenges_screen.dart'; // 🎯 Daily Challenges
import 'screens/leaderboard_screen.dart'; // 🏆 Leaderboard
import 'screens/shared/global_profile_dashboard.dart'; // 🏅 P5
import 'screens/shared/global_bookmarks_screen.dart'; // 📚 Welten-Lesezeichen
import 'screens/energie/jahreslauf/raunaechte_screen.dart';
import 'screens/energie/calculators/new_spirit_tool_screens.dart'
    show TarotDailyDrawScreen;
import 'screens/settings/push_preferences_screen.dart';
import 'screens/shared/notification_center_screen.dart';
import 'screens/shared/update_history_screen.dart';
import 'screens/onboarding/welcome_tour_screen.dart';
import 'screens/onboarding/whats_new_screen.dart';
import 'screens/profile_settings_screen.dart';
import 'screens/shared/backend_health_monitor_screen.dart'; // 🏥 HEALTH MONITOR // 🆕 SEARCH HISTORY
import 'screens/vorhang/vorhang_world_wrapper.dart'; // 🎭 VORHANG WORLD
import 'screens/ursprung/ursprung_world_wrapper.dart'; // 🌀 URSPRUNG WORLD
// REMOVED: Simple Voice Test Screen (deprecated)
// KI-ANALYSE-TOOLS (für Recherche-Tab)
import 'screens/materie/tools/propaganda_compare_screen.dart';
import 'screens/materie/tools/manipulation_analysis_screen.dart';
import 'screens/materie/power_network_mapper_screen.dart';
import 'screens/materie/event_predictor_screen.dart';
import 'screens/research/research_hub_screen.dart';
// 🔐 ADMIN-DASHBOARD (World-Based Admin System)
import 'screens/shared/world_admin_dashboard.dart';
// import 'screens/energie/notification_settings_screen.dart'; // FIREBASE - deaktiviert
// import 'screens/notification_settings_screen.dart' as new_notif; // FIREBASE - deaktiviert
import 'services/service_manager.dart'; // ✅ NEW: Centralized service initialization
import 'services/xp_retry_queue.dart'; // 2026-06-07: flush pending XP on app start
import 'services/user_presence_service.dart'; // 🟢 Online-Status
import 'services/privacy_analytics_service.dart'; // 📊 PRIVACY ANALYTICS
import 'services/analytics_service.dart'; // 📊 CLOUDFLARE ANALYTICS (NEW)
import 'services/error_reporting_service.dart'; // 🚨 ERROR REPORTING (NEW)
import 'services/image_cache_service.dart'; // 🖼️ IMAGE CACHE (NEW)
import 'services/haptic_feedback_service.dart'; // 📳 HAPTIC FEEDBACK (NEW Phase 3)
import 'services/offline_sync_service.dart'; // 📡 OFFLINE SYNC (NEW Phase 3)
import 'config/enhanced_app_themes.dart'; // 🎨 ENHANCED UI/UX THEMES
import 'services/achievement_service.dart'; // 🏆 Achievement System
import 'widgets/achievement_unlock_dialog.dart'; // 🏆 Achievement UI
import 'utils/error_boundary.dart'; // 🛡️ Error Boundary
import 'services/supabase_service.dart'; // 🟢 SUPABASE: Auth + Chat + Community
import 'services/profile_migration_service.dart'; // 👻 GHOST-USER-MIGRATION (v103)
import 'services/profile_restore_service.dart'; // 🔄 PROFIL-WIEDERHERSTELLUNG
import 'services/cloudflare_push_service.dart'; // 🧪 v103 Push-Test-Suite
import 'services/admin_auth_service.dart';
import 'screens/calls/anrufe_screen.dart';
import 'screens/calls/call_screen.dart';
import 'providers/livekit_call_provider.dart';
import 'services/calls/call_controller.dart';
import 'services/calls/in_app_ringing.dart';
import 'screens/calls/incoming_call_screen.dart';
import 'services/calls/livekit_call_media.dart' show callWorld;
import 'services/push_notification_manager.dart'; // 🔔 PUSH NOTIFICATIONS (FCM + in-app)
import 'config/api_config.dart'; // 🌐 Worker URL fuer Push-Test
import 'package:shared_preferences/shared_preferences.dart'; // 🧪 v103 Test-Flag
import 'package:http/http.dart' as http; // 🧪 v103 Push-Test
import 'dart:convert' show jsonEncode; // 🧪 v103 Push-Test
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'widgets/wb_offline_banner.dart';
import 'services/server_status.dart';
import 'widgets/wb/wb_box_decoration.dart';
import 'widgets/restriction_gate.dart';
import 'widgets/update_gate.dart'; // 🔔 In-App Update-Meldungen (Release + OTA-Patch)
import 'widgets/realtime_notification_host.dart'; // 🔔 v95 In-App Activity Banner
// 🔔 v95
import 'services/pip_service.dart'; // 📺 B10.3 PiP
import 'services/feature_flags.dart'; // 🚩 v5.44.2 Phase-2-Toggle-System

void main() => http.runWithClient(
      _startApp,
      () => ServerStatusClient(http.Client()),
    );

Future<void> _startApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadWBSymbols();

  // 🚩 v5.44.2: Feature-Flags fruehzeitig laden (vor allem UI-Code)
  // damit getSync() ueberall funktioniert.
  await FeatureFlags.instance.init();

  // 🔔 FIREBASE — nur auf Mobile initialisieren (nicht auf Web)
  // Fail-safe: Wenn keine google-services.json vorhanden ist oder Play Services
  // fehlen, läuft die App auf den In-App-Polling-Kanal zurück (kein Crash).
  if (!kIsWeb) {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(fcmBackgroundHandler);
    } catch (e) {
      debugPrint('⚠️ Firebase init skipped (no config / no Play Services): $e');
    }
  }

  // 🟢 SUPABASE - Muss als ERSTES initialisiert werden (vor allen anderen Services)
  await initSupabase();

  // 🗄️ SQLITE LOCAL STORAGE - Initialize SQLite database (nur auf Mobile)
  if (!kIsWeb) {
    await SqliteStorageService.instance.init();
  } else {
    // Web: SharedPreferences-basierter Storage
    // Wird lazy initialisiert wenn benötigt (kein sqflite auf Web)
  }

  // 🛡️ ERROR BOUNDARY - Verhindert App-Crashes
  ErrorBoundary.initialize();

  if (!kIsWeb) {
    // 📊 ANALYTICS - Track app start (Mobile only)
    final analytics = PrivacyAnalyticsService();
    await analytics.trackEvent(PrivacyAnalyticsService.eventAppOpen);

    // 📊 CLOUDFLARE ANALYTICS - Initialize (Mobile only)
    final cloudflareAnalytics = CloudflareAnalyticsService();
    cloudflareAnalytics.initialize();

    // 🚨 ERROR REPORTING - Initialize (Mobile only)
    await ErrorReportingService().initialize();

    // 🖼️ IMAGE CACHE - Initialize (Mobile only)
    ImageCacheService().initialize();
    await ImageCacheService().cleanupOnStart();

    // 📳 HAPTIC FEEDBACK - Initialize (Mobile only)
    await HapticFeedbackService().initialize();

    // 📡 OFFLINE SYNC - Initialize (Mobile only — sqflite nicht auf Web)
    await OfflineSyncService().initialize();
  }

  // 📺 PiP-SERVICE - MethodChannel-Handler registrieren (nur auf Mobile)
  if (!kIsWeb) {
    await PipService.instance.init();
  }

  // 🔔 PUSH NOTIFICATION MANAGER - Auto-Register + in-app polling (nur Mobile)
  // (fire-and-forget; init itself is awaitable but non-critical)
  if (!kIsWeb) {
    unawaited(PushNotificationManager.instance.init(
      onDeepLink: (data) {
        final nav = appNavigatorKey.currentState;
        if (nav == null) return;
        // What cannot be opened directly is explained in the list.
        unawaited(oeffneMitteilung(nav.context, data).then((ok) {
          if (!ok) nav.pushNamed('/notification_center');
        }));
      },
    ));
    // 📞 Calls: ringing screen buttons, call screen, "busy" while live.
    unawaited(CallController.instance.init(
      builder: (request) => CallScreen(request: request),
    ));
    InAppRinging.instance.builder = (call) => IncomingCallScreen(call: call);
    CallController.instance.isTalking = () {
      final ctx = appNavigatorKey.currentContext;
      if (ctx == null) return false;
      final svc = ProviderScope.containerOf(ctx, listen: false)
          .read(livekitCallServiceProvider);
      return svc.isConnected && svc.world != callWorld;
    };
    unawaited(PrivacyModeService.instance.load());
    // After the first pages are up: has the library grown since last time?
    Timer(const Duration(seconds: 20), NeuesImBestand.instance.start);
  }

  // 🔗 NATIVE DEEP-LINKS: weltenbibliothek://live?room=...&world=... → Live-Call
  if (!kIsWeb) {
    try {
      _appLinks = AppLinks();
      // Cold start
      unawaited(_appLinks!.getInitialLink().then((uri) {
        if (uri != null) _handleIncomingUri(uri);
      }));
      // Warm / running
      _linkSub = _appLinks!.uriLinkStream.listen(
        (uri) => _handleIncomingUri(uri),
        onError: (_) {},
      );
    } catch (_) {
      // app_links not available -> ignore
    }
  }

  // ═══════════════════════════════════════════════════════════
  // MOBILE SYSTEM UI OPTIMIERUNGEN (SYNC - SCHNELL) — nur auf Mobile
  // ═══════════════════════════════════════════════════════════

  if (!kIsWeb) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    // 🖥️ HIGH-REFRESH (Phase 5): request the panel's highest refresh mode so
    // 90/120 Hz animations run smoothly. Coupled to the adaptive quality
    // system: skipped on low-tier devices or when the user disabled effects
    // (CinematicQuality.off) to preserve battery. No-op / caught on devices
    // without the display-mode API (older Android, iOS, emulators).
    try {
      await KbCinemaSettings.instance.load();
      if (WbQuality.level != WbQualityLevel.minimal) {
        await FlutterDisplayMode.setHighRefreshRate();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('ℹ️ High-refresh not applied: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // KRITISCHE SERVICES (SYNC - NUR DIESE BLOCKIEREN START)
  // ═══════════════════════════════════════════════════════════

  // ═══════════════════════════════════════════════════════════
  // KRITISCHE SERVICES (SYNC - BLOCKING)
  // Managed by ServiceManager - NO arbitrary delays!
  // ═══════════════════════════════════════════════════════════

  // 🌐 Web + Mobile: Critical Services laufen jetzt auf BEIDEN Plattformen.
  // Hard-Timeout 10s: wenn auf Web ein Service hängt (z.B. SharedPreferences
  // bei IndexedDB-Block, Supabase-Lookup ohne Antwort), läuft die App
  // trotzdem an statt im Ladezustand zu erfrieren.
  // Never block runApp: on error/timeout the app starts in degraded mode and
  // shows a friendly hint instead of hanging on the splash screen.
  var startDegraded = false;
  try {
    await ServiceManager()
        .initializeCriticalServices()
        .timeout(const Duration(seconds: 30));
    startDegraded = ServiceManager().isDegraded;
    debugPrint('✅ Critical services ready (Storage + Theme + Auth)');
  } catch (e) {
    debugPrint('⚠️ Critical service init error / timeout: $e');
    startDegraded = true;
  }

  // 🔄 PROFIL-WIEDERHERSTELLUNG (Mobile only — Cloud-Sync schreibt in Hive)
  // Web nutzt SharedPreferences (web_user_name), kein Profile-Restore nötig.
  if (!kIsWeb) {
    ProfileRestoreService().checkAndRestoreProfiles().then((result) {
      if (result.anyRestored) {
        debugPrint('✅ Profile wiederhergestellt: ${result.toString()}');
      } else if (!result.anyProfilePresent) {
        debugPrint('ℹ️ Kein Profil vorhanden – normaler Onboarding-Flow');
      }
    }).catchError((e) {
      debugPrint('⚠️ Profile-Restore Fehler (ignoriert): $e');
    });
  }

  // 👻 GHOST-USER-MIGRATION (v103): Altnutzer ohne Supabase-Eintrag
  // einmalig nachsynchronisieren. Idempotent, mit Flag in Prefs.
  unawaited(ProfileMigrationService.migrateIfNeeded());

  // 🧪 EINMALIGE PUSH-TEST-SUITE (v103, nach Verifikation entfernbar)
  // Triggert serverseitig 18 Test-Pushes ueber den Worker. App kann nach
  // dem Trigger geschlossen werden -- der Worker drained alle Pushes
  // selbst via FCM. Flag 'push_test_suite_v1_done' verhindert
  // Wiederholung.
  if (!kIsWeb) {
    unawaited(_triggerPushTestSuiteOnce());
  }

  // 2026-06-07: Hat der letzte Lauf XP-Inkremente nicht durchgekriegt
  // (offline, Backend kurz weg), liegen sie in SharedPreferences in der
  // XpRetryQueue. Fire-and-forget Flush beim Start -- erfolgreiche Eintraege
  // werden entfernt, der Rest bleibt fuer den naechsten Versuch.
  unawaited(XpRetryQueue.flush());

  // ═══════════════════════════════════════════════════════════
  // APP STARTEN (NICHT BLOCKIEREND)
  // ═══════════════════════════════════════════════════════════

  runApp(
    // 🆕 RIVERPOD: ProviderScope für Admin-System
    const ProviderScope(
      child: WeltenbibliothekApp(),
    ),
  );

  if (startDegraded) _showDegradedStartHint();

  // ═══════════════════════════════════════════════════════════
  // NICHT-KRITISCHE SERVICES (ASYNC - IM HINTERGRUND)
  // Managed by ServiceManager - Priority-based loading
  // ═══════════════════════════════════════════════════════════

  if (!kIsWeb) {
    ServiceManager().initializeBackgroundServices();
  }
}

/// Shows a friendly hint once the first screen is up when local storage could
/// not be prepared in time. Retries a few times until a navigator exists.
void _showDegradedStartHint([int attempt = 0]) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final ctx = appNavigatorKey.currentContext;
    final messenger = ctx == null ? null : ScaffoldMessenger.maybeOf(ctx);
    if (messenger == null) {
      if (attempt < 10) {
        Future<void>.delayed(const Duration(seconds: 1),
            () => _showDegradedStartHint(attempt + 1));
      }
      return;
    }
    messenger.showSnackBar(const SnackBar(
      duration: Duration(seconds: 8),
      content: Text('Der lokale Speicher ist noch nicht bereit. '
          'Einige Daten werden eventuell erst nach einem Neustart angezeigt.'),
    ));
  });
}

/// ScrollBehavior für Web: ermöglicht Touch- und Maus-Drag zum Scrollen.
class _WebScrollBehavior extends MaterialScrollBehavior {
  const _WebScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

/// Top-level references keep the AppLinks instance and its stream subscription
/// alive for the whole app lifetime (prevents GC of the deep-link listener).
AppLinks? _appLinks;
StreamSubscription<Uri>? _linkSub;

/// Parses an incoming weltenbibliothek:// deep link and joins a live room.
void _handleIncomingUri(Uri uri) {
  if (uri.scheme != 'weltenbibliothek' || uri.host != 'live') return;
  final world = uri.queryParameters['world'] ?? 'materie';
  if (!worldNames.containsKey(world)) return;
  void go() {
    final nav = appNavigatorKey.currentState;
    if (nav == null) {
      // Navigator not ready yet (cold start) -> retry next frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => go());
      return;
    }
    openLive(nav.context, world);
  }

  go();
}

class WeltenbibliothekApp extends StatefulWidget {
  const WeltenbibliothekApp({super.key});

  @override
  State<WeltenbibliothekApp> createState() => _WeltenbibliothekAppState();
}

class _WeltenbibliothekAppState extends State<WeltenbibliothekApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // 🏆 Achievement Unlock Listener
    _setupAchievementListeners();

    // 🟢 Online-Status: Heartbeat alle 90s während App im Foreground.
    UserPresenceService.instance.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    UserPresenceService.instance.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      UserPresenceService.instance.start();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      UserPresenceService.instance.stop();
    }
  }

  /// 🏆 Setup Achievement Listeners
  void _setupAchievementListeners() {
    final achievementService = AchievementService();

    // Listen for achievement unlocks
    achievementService.addUnlockListener((achievement, progress) {
      Future.delayed(Duration.zero, () {
        if (mounted) {
          // Show animated unlock dialog
          AchievementUnlockDialog.show(
            context,
            achievement,
            progress,
          );
        }
      });
    });

    // Listen for level ups
    achievementService.addLevelUpListener((userLevel) {
      Future.delayed(Duration.zero, () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.emoji_events, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '⬆️ LEVEL UP! Du bist jetzt Level ${userLevel.level}!',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.amber,
              duration: const Duration(seconds: 4),
              behavior: SnackBarBehavior.floating,
              shape: WBSlabShape(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      });
    });
  }

  /// Höre auf Achievement-Unlocks (DISABLED - Toast notifications used instead)
  // void _listenToAchievementUnlocks() {
  //   AchievementService().unlockStream.listen((achievement) {
  //     Future.delayed(const Duration(milliseconds: 500), () {
  //       if (mounted) {
  //         showDialog(
  //           context: context,
  //           barrierDismissible: true,
  //           builder: (context) => AchievementUnlockPopup(
  //             achievement: achievement,
  //             onDismiss: () => Navigator.of(context).pop(),
  //           ),
  //         );
  //       }
  //     });
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return MaterialApp(
          title: 'Weltenbibliothek',
          debugShowCheckedModeBanner: false,
          navigatorKey: appNavigatorKey,

          // Always dark, whatever the phone is set to: every screen is drawn
          // for a dark background.
          themeMode: ThemeMode.dark,
          theme: EnhancedAppThemes.darkTheme,
          darkTheme: EnhancedAppThemes.darkTheme,

          // ═══════════════════════════════════════════════════════════
          // SCROLL PERFORMANCE (angepasst für Web und Mobile)
          // ═══════════════════════════════════════════════════════════
          scrollBehavior: kIsWeb
              ? const _WebScrollBehavior()
              : const MaterialScrollBehavior().copyWith(
                  physics: const BouncingScrollPhysics(),
                  scrollbars: false, // Keine Scrollbars auf Mobile
                ),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('de', 'DE'), // Deutsch
            Locale('en', 'US'), // Englisch als Fallback
          ],
          locale: const Locale('de', 'DE'),
          // Mini-Bar für aktiven Sprach-Anruf wird ÜBER allen Screens injiziert
          builder: (context, child) {
            WBMaterialImages.enabled =
                Theme.of(context).brightness == Brightness.dark;
            // RealtimeNotificationHost umhuellt alles -- in-app Banner
            // werden ueber allen Screens gezeigt.
            final hosted = RealtimeNotificationHost(
              child: child ?? const SizedBox.shrink(),
            );
            final content = Stack(
              children: [
                hosted,
                // Schwebender, frei verschiebbarer Live-Call-Button. Liegt
                // ueber jedem Screen und ist die primaere Rueckkehr in einen
                // minimierten Call (loest die alte, leicht uebersehene
                // Bottom-Mini-Bar ab). Positioniert sich selbst intern.
                const Positioned.fill(
                  child: LiveKitFloatingButton(),
                ),
              ],
            );
            // Clamp oversized OS font settings app-wide so huge accessibility
            // text sizes can't break layouts.
            // Closed accounts and areas (RestrictionGuard) cover everything.
            return clampTextScale(context,
                AccountBlockHost(child: WBOfflineBanner(child: content)));
          },
          // Film, dann Web: Anmeldung, Handy: UpdateGate fuer OTA-Patches
          home: const _EntryGate(),
          routes: {
            '/home': (context) => const _EntryGate(),
            '/showcase3d': (context) => const Wb3DShowcaseScreen(), // 🧊 3D

            '/dashboard': (context) => const EnergieWorldScreen(), // ✅ FIXED
            '/achievements': (context) => const AchievementsScreen(),
            '/daily_challenges': (context) =>
                const DailyChallengesScreen(), // 🎯 Daily Challenges
            '/leaderboard': (context) =>
                const LeaderboardScreen(), // 🏆 Leaderboard
            '/global_profile': (context) =>
                const GlobalProfileDashboard(), // 🏅 P5: Welten-Fortschritt
            '/global_bookmarks': (context) =>
                const GlobalBookmarksScreen(), // 📚 Welten-Lesezeichen

            '/notifications': (context) => const PushPreferencesScreen(),
            '/anrufe': (context) => const AnrufeScreen(),
            '/notification_center': (context) =>
                const NotificationCenterScreen(),
            'tarot_daily': (context) => const TarotDailyDrawScreen(),
            'raunaechte': (context) => const RaunaechteScreen(),
            '/health': (context) =>
                const BackendHealthMonitorScreen(), // 🏥 HEALTH MONITOR
            UpdateHistoryScreen.routeName: (context) =>
                const UpdateHistoryScreen(),
            '/profile_settings': (context) => const ProfileSettingsScreen(),
            // REMOVED: '/simple_voice_test' route (deprecated Simple Voice Test)
            // 🔐 ADMIN-DASHBOARD (v101 unified, default ueber alle Welten)
            // Per Welt-Pfad bleiben fuer Rueckwaerts-Kompatibilitaet erhalten
            // -- alle laden das gleiche welt-uebergreifende Dashboard.
            '/admin': (context) => const WorldAdminDashboard(world: 'materie'),
            '/admin/materie': (context) =>
                const WorldAdminDashboard(world: 'materie'),
            '/admin/energie': (context) =>
                const WorldAdminDashboard(world: 'energie'),
            '/admin/vorhang': (context) =>
                const WorldAdminDashboard(world: 'vorhang'),
            '/admin/ursprung': (context) =>
                const WorldAdminDashboard(world: 'ursprung'),
            // 🌍 NEUE WELTEN
            '/vorhang': (context) => const VorhangWorldWrapper(),
            '/ursprung': (context) => const UrsprungWorldWrapper(),
            // KI-ANALYSE-TOOLS (für Recherche-Tab)
            '/propaganda-detector': (context) =>
                const PropagandaCompareScreen(),
            '/manipulation-analysis': (context) =>
                const ManipulationAnalysisScreen(),
            '/power-network-mapper': (context) =>
                const PowerNetworkMapperScreen(),
            '/event-predictor': (context) => const EventPredictorScreen(),
            '/research-hub': (context) => const ResearchHubScreen(),
            // 🌐 WEB-ADMIN (Web-Zugänge verwalten)
          },
        );
      },
    );
  }
}

/// Same start on the phone and in the browser: the intro, then the app.
class _EntryGate extends StatefulWidget {
  const _EntryGate();

  @override
  State<_EntryGate> createState() => _EntryGateState();
}

enum _FirstPage { pending, tour, news, app }

class _EntryGateState extends State<_EntryGate> {
  bool _splashDone = false;
  _FirstPage _first = _FirstPage.pending;

  @override
  void initState() {
    super.initState();
    _decide();
  }

  /// New readers get the welcome tour, everyone else the news of an
  /// update they have not seen yet, once.
  Future<void> _decide() async {
    var first = _FirstPage.app;
    if (await shouldShowWelcome()) {
      first = _FirstPage.tour;
    } else if (!kIsWeb && await hasUnseenNews()) {
      first = _FirstPage.news;
    }
    if (mounted) setState(() => _first = first);
  }

  void _toApp() => setState(() => _first = _FirstPage.app);

  @override
  Widget build(BuildContext context) {
    if (!_splashDone || _first == _FirstPage.pending) {
      return CinematicSplashScreen(
        onComplete: () {
          if (mounted) setState(() => _splashDone = true);
        },
      );
    }
    return switch (_first) {
      _FirstPage.tour => WelcomeTourScreen(onDone: _toApp),
      _FirstPage.news => WhatsNewScreen(onDone: _toApp),
      _ => const UpdateGate(child: PortalHomeScreen()),
    };
  }
}

/// Einmaliger Trigger der serverseitigen Push-Test-Suite (v103).
///
/// Schickt einen POST-Request an den Worker -- der sendet daraufhin alle
/// 18 Test-Pushes nacheinander via FCM. Die App kann waehrend dessen
/// geschlossen werden, der Worker arbeitet selbststaendig durch.
///
/// Nur fuer Admins (ohne Admin-Header wird nichts gesendet).
/// Flag 'push_test_suite_v1_done' in SharedPreferences verhindert dass
/// der Trigger jemals wieder feuert. Bei 4xx wird das Flag ebenfalls
/// gesetzt; nur bei Serverfehlern (5xx) / Netzfehlern wird erneut versucht.
Future<void> _triggerPushTestSuiteOnce() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('push_test_suite_v1_done') == true) return;

    // 5 Sekunden warten damit Push-Service sicher initialisiert ist.
    await Future.delayed(const Duration(seconds: 5));

    final pushService = CloudflarePushService();
    if (pushService.getUserId() == null) await pushService.initialize();
    final userId = pushService.getUserId();
    if (userId == null) {
      debugPrint('❌ Push-Test-Suite: Keine user_id vorhanden');
      return;
    }

    // Admin-only endpoint: regular users have no admin headers, so the
    // request would always be rejected. Skip it entirely for them.
    final adminHeaders = await AdminAuthService.instance.headers();
    if (adminHeaders.isEmpty) return;

    debugPrint(
        '🧪 Push-Test-Suite: Triggere 18 serverseitige Tests für $userId...');
    debugPrint(
        '🧪 App kann jetzt geschlossen werden — Worker sendet eigenständig!');

    final response = await http
        .post(
          Uri.parse('${ApiConfig.workerUrl}/api/push/test-suite'),
          headers: {
            'Content-Type': 'application/json',
            ...adminHeaders,
          },
          body: jsonEncode({'user_id': userId}),
        )
        .timeout(const Duration(seconds: 60));

    if (response.statusCode == 200) {
      try {
        final body = response.body;
        // Light parse to log -- not strict.
        debugPrint('✅ Push-Test-Suite Response: $body');
      } catch (e) {
        if (kDebugMode) debugPrint('main: silent catch -> $e');
      }
      // Flag setzen → passiert nie wieder
      await prefs.setBool('push_test_suite_v1_done', true);
    } else {
      debugPrint(
          '❌ Push-Test-Suite: HTTP ${response.statusCode} — ${response.body}');
      // 4xx (rejected / not allowed / unknown route) will never succeed on
      // retry -> mark as done. Only server errors are retried next start.
      if (response.statusCode >= 400 && response.statusCode < 500) {
        await prefs.setBool('push_test_suite_v1_done', true);
      }
    }
  } catch (e) {
    debugPrint('❌ Push-Test-Suite Fehler: $e');
    // Kein Flag-Set → nächster App-Start versucht erneut
  }
}
