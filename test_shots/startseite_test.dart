// Start screen: the four worlds must be reachable without scrolling.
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
import 'package:weltenbibliothek/screens/portal_home_screen.dart';

import 'memory_database.dart';

Future<void> _font(String family, String file) async {
  final bytes = File('${Platform.environment['FLUTTER_ROOT']}'
          '/bin/cache/artifacts/material_fonts/$file')
      .readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes))))
      .load();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    // Returning user: first-launch tour and tutorial already seen.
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

  testWidgets('startseite: vier Welten ohne Scrollen', (tester) async {
    final report = FlutterError.onError;
    FlutterError.onError = (_) {};
    // Common phone: 1080 x 2340 px at 2.75 -> about 393 x 851 logical.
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
        home: const Scaffold(
            backgroundColor: Colors.black, body: PortalHomeScreen()),
      ),
    ));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)));
      await tester.pump(const Duration(milliseconds: 500));
    }
    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    for (final world in ['Materie', 'Energie', 'Vorhang', 'Ursprung']) {
      final rect = tester.getRect(find.text(world).first);
      expect(rect.bottom, lessThan(screenHeight),
          reason: '$world muss ohne Scrollen sichtbar sein');
    }
    await tester.runAsync(() async {
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 1.2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/shots/startseite.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
    FlutterError.onError = report;
  }, timeout: const Timeout(Duration(minutes: 2)));
}
