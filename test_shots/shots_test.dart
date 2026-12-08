// Renders real screens to build/shots/*.png so that changes can be looked at
// before they go live. Run on GitHub: flutter test test_shots
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_text.dart' show loadWBSymbols;
import 'package:weltenbibliothek/screens/energie/crystal_library_screen.dart';
import 'package:weltenbibliothek/screens/leaderboard_screen.dart';
import 'package:weltenbibliothek/screens/settings/push_preferences_screen.dart';
import 'package:weltenbibliothek/services/leaderboard_service.dart';
import 'package:weltenbibliothek/services/server_status.dart';
import 'package:weltenbibliothek/widgets/wb_offline_banner.dart';

Future<void> _font(String family, String file) async {
  final path = '${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts/$file';
  final bytes = File(path).readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes))))
      .load();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await _font('Roboto', 'Roboto-Regular.ttf');
    await _font('MaterialIcons', 'MaterialIcons-Regular.otf');
    await loadWBSymbols();
  });

  testWidgets('offline', (tester) => _shot(tester, 'offline', online: false));

  testWidgets('server', (tester) async {
    WBOfflineBanner.offline.value = false; // left over from the shot before
    ServerStatus.report(ok: false);
    await _shot(tester, 'server', online: true);
    ServerStatus.reset();
  });

  testWidgets('ranking', (tester) async {
    LeaderboardService().showForTest(LeaderboardType.allTime, [
      for (final (i, name) in ['Anna', 'Cem', 'Mira', 'Jonas', 'Lea'].indexed)
        LeaderboardEntry(
          userId: '$i',
          username: name,
          totalXp: 900 - i * 170,
          level: 4 - i ~/ 2,
          achievementCount: 9 - i,
          rank: i + 1,
          isCurrentUser: i == 3,
        ),
    ]);
    await _shot(tester, 'ranking',
        online: true, home: const LeaderboardScreen());
  });

  testWidgets(
      'notifications',
      (tester) => _shot(tester, 'notifications',
          online: true, home: const PushPreferencesScreen()));
}

Future<void> _shot(WidgetTester tester, String name,
    {required bool online, Widget home = const CrystalLibraryScreen()}) async {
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
        builder: (_, child) => WBOfflineBanner(
          online: Stream.value(online),
          child: child!,
        ),
        home: home,
      ),
    ));
    // Real time for requests and image decoding, test time for animations.
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.runAsync(() async {
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
}
