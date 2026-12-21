// Preview pictures for Werkstatt builds. A build adds
// test_shots/werkstatt/auftrag_<nr>_test.dart and calls [werkstattShot] for
// every screen it changed; the workflow shows the pictures in the app before
// anything goes live. Runs without a backend.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_text.dart' show loadWBSymbols;

import 'kartennetz.dart';

Future<void> _font(String family, String file) async {
  final path = '${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts/$file';
  final f = File(path);
  if (!f.existsSync()) return;
  final bytes = f.readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes))))
      .load();
}

/// Call once in `setUpAll`.
Future<void> werkstattSetUp({Map<String, Object> prefs = const {}}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  kartenOhneNetz();
  SharedPreferences.setMockInitialValues(prefs);
  await _font('Roboto', 'Roboto-Regular.ttf');
  await _font('MaterialIcons', 'MaterialIcons-Regular.otf');
  await loadWBSymbols();
}

/// For pages with cached network pictures: call after [werkstattSetUp].
void bilderOrdner() {
  // Pictures are cached on disk; tests have no real folders.
  final tmp = Directory.systemTemp.createTempSync('shots');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tmp.path);
}

/// Renders [screen] on a phone-sized view and writes
/// build/shots/[folder]/[name].png (folder '' = build/shots/[name].png).
/// [check] runs while the screen is still there; [around] puts something
/// around the whole app, such as a ProviderScope.
Future<void> werkstattShot(WidgetTester tester, String name, Widget screen,
    {double height = 2340,
    String folder = 'werkstatt',
    Future<void> Function()? open,
    Widget Function(Widget app)? around,
    void Function()? check}) async {
  final safe = name.replaceAll(RegExp(r'[^a-z0-9_]'), '_');
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 2.75;
  tester.view.padding = const FakeViewPadding(top: 88);
  addTearDown(tester.view.reset);

  final key = GlobalKey();
  final app = MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: screen,
  );
  await tester.pumpWidget(
      RepaintBoundary(key: key, child: around?.call(app) ?? app));
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump(const Duration(milliseconds: 400));
  }
  if (open != null) {
    await open();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }
  await tester.runAsync(() async {
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 1.5);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(folder.isEmpty
        ? 'build/shots/$safe.png'
        : 'build/shots/$folder/$safe.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
  check?.call();
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 30));
}
