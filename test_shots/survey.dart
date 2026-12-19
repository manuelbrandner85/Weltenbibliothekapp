// Pictures of the main screens as they look right now, without a backend.
// Looking aid, not a check: flutter test test_shots/survey.dart || true
import 'dart:io';
import 'dart:ui' as ui;

import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_text.dart' show loadWBSymbols;
import 'package:weltenbibliothek/screens/energie/calculators/chakra_calculator_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/natal_chart_tool_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/numerology_calculator_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/runes_oracle_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/tarot_oracle_screen.dart';
import 'package:weltenbibliothek/screens/energie/energie_community_tab_modern.dart';
import 'package:weltenbibliothek/screens/energie/energie_karte_tab_pro.dart';
import 'package:weltenbibliothek/screens/energie/home_tab_v5.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tab_modern.dart';
import 'package:weltenbibliothek/screens/materie/home_tab_v5.dart';
import 'package:weltenbibliothek/screens/materie/recherche_screen.dart';
import 'package:weltenbibliothek/screens/materie/tools/osint_tools_hub.dart';
import 'package:weltenbibliothek/screens/portal_home_screen.dart';
import 'package:weltenbibliothek/services/remote_switches.dart';
import 'package:weltenbibliothek/widgets/wb/wb_remote_notice.dart';
import 'package:weltenbibliothek/screens/shared/livekit_group_call_screen.dart'
    show LiveControlBarPreview;
import 'package:weltenbibliothek/screens/shared/unified_knowledge_tab.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/ursprung_tools.dart';
import 'package:weltenbibliothek/screens/ursprung/ursprung_home_tab.dart';
import 'package:weltenbibliothek/screens/ursprung/ursprung_map_tab.dart';
import 'package:weltenbibliothek/screens/ursprung/ursprung_research_tab.dart';
import 'package:weltenbibliothek/screens/vorhang/tools/vorhang_tools.dart';
import 'package:weltenbibliothek/screens/vorhang/vorhang_home_tab.dart';

import 'memory_database.dart';

Future<void> _font(String family, String file) async {
  final bytes = File('${Platform.environment['FLUTTER_ROOT']}'
          '/bin/cache/artifacts/material_fonts/$file')
      .readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes))))
      .load();
}

void main() {
  final screens = <String, Widget Function()>{
    'portal': () => const PortalHomeScreen(),
    'live_leiste': () => const LiveControlBarPreview(),
    'materie': () => const MaterieHomeTabV5(),
    'energie': () => const EnergieHomeTabV5(),
    'spirit': () => const SpiritTabModern(),
    'vorhang': () => const VorhangHomeTab(),
    'ursprung': () => const UrsprungHomeTab(),
    'vorhang_werkzeuge': () => const VorhangToolsScreen(),
    'ursprung_werkzeuge': () => const UrsprungToolsScreen(),
    'ursprung_recherche': () =>
        UrsprungResearchTab(zusatz: () async => const []),
    'ursprung_karte': () => const UrsprungMapTab(vorschau: true),
    'recherche': () => const RechercheScreen(),
    'osint': () => const OsintToolsHub(),
    'community': () => const EnergieCommunityTabModern(),
    'karte': () => const EnergieKarteTabPro(),
    'wissen': () => const UnifiedKnowledgeTab(world: 'energie'),
    'numerologie': () => const NumerologyCalculatorScreen(),
    'tarot': () => const TarotOracleScreen(),
    'horoskop': () => const NatalChartToolScreen(),
    'chakra': () => const ChakraCalculatorScreen(),
    'runen': () => const RunesOracleScreen(),
    // Last on purpose: it switches the admin notice on for the picture.
    'hinweis_welt': () {
      RemoteSwitches.instance.debugSetRows([
        {
          'key': 'banner_materie',
          'enabled': true,
          'world': 'materie',
          'value': const NoticeValue(
                  text: 'Heute ab 20 Uhr Live-Fragestunde im Materie-Chat.',
                  kind: NoticeKind.good)
              .encode(),
        },
      ]);
      return const WbRemoteNotice(
          world: 'materie', child: MaterieHomeTabV5());
    },
  };

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    // Returning user: first-launch tour and tutorial already seen, so the
    // start screen itself is pictured.
    SharedPreferences.setMockInitialValues({
      'mentor_tour_completed': true,
      'tutorial_shown': true,
    });
    for (final family in [
      'Roboto',
      'Inter',
      'Inter_regular',
      'Ahem',
      'FlutterTest',
      for (var w = 100; w < 1000; w += 100) 'Inter_$w',
    ]) {
      await _font(family, 'Roboto-Regular.ttf');
    }
    await _font('MaterialIcons', 'MaterialIcons-Regular.otf');
    await loadWBSymbols();
    SqliteStorageService.instance.database = MemoryDatabase();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  screens.forEach((name, build) {
    testWidgets(name, (tester) async {
      final report = FlutterError.onError;
      FlutterError.onError = (_) {};
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      tester.view.padding = const FakeViewPadding(top: 88);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Scaffold(backgroundColor: Colors.black, body: build()),
        ),
      ));
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 250)));
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.runAsync(() async {
        final box =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await box.toImage(pixelRatio: 1.2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/shots/survey_$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
      FlutterError.onError = report;
    }, timeout: const Timeout(Duration(minutes: 1)));
  });
}
