// Preview pictures for order 478: larger, clearer world names in the world
// switcher of the head bar and in the tab bar at the bottom of every world.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_floating_nav.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_glass_app_bar.dart';

import 'shot.dart';

const _worlds = [
  (WBWorld.materie, 'Materie', Color(0xFF6395FF)),
  (WBWorld.energie, 'Energie', Color(0xFFB57BFF)),
  (WBWorld.vorhang, 'Vorhang', Color(0xFFEBBE3A)),
  (WBWorld.ursprung, 'Ursprung', Color(0xFF00E9BB)),
];

const _tabs = [
  WBFloatingNavItem(icon: Icons.home, label: 'Home'),
  WBFloatingNavItem(icon: Icons.search, label: 'Recherche'),
  WBFloatingNavItem(icon: Icons.people, label: 'Community'),
  WBFloatingNavItem(icon: Icons.map, label: 'Karte'),
  WBFloatingNavItem(icon: Icons.menu_book, label: 'Wissen'),
  WBFloatingNavItem(icon: Icons.play_circle_outline, label: 'Videos'),
];

/// Head bar as the world screens build it: back, search, bell, settings,
/// mentor and the world switcher.
Widget _head(WBWorld world, String name, Color accent) => SizedBox(
      height: kToolbarHeight,
      child: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute(
          builder: (_) => const SizedBox.shrink(),
        ),
        onGenerateInitialRoutes: (nav, _) => [
          MaterialPageRoute(builder: (_) => const SizedBox.shrink()),
          MaterialPageRoute(
            builder: (_) => MediaQuery.removePadding(
              context: nav.context,
              removeTop: true,
              child: WBGlassAppBar(
                world: world,
                showWorldSwitcher: true,
                titleWidget: Text(
                  name,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w300,
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
                actions: [
                  IconButton(
                    tooltip: 'Suchen',
                    icon: Icon(Icons.search_rounded, color: accent),
                    iconSize: 22,
                    onPressed: () {},
                  ),
                  IconButton(
                    tooltip: 'Mitteilungen',
                    icon: Icon(Icons.notifications_outlined, color: accent),
                    onPressed: () {},
                  ),
                  IconButton(
                    tooltip: 'Profil-Einstellungen',
                    icon: const Icon(Icons.settings_outlined,
                        color: Colors.white),
                    iconSize: 22,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

Widget _nav(WBWorld world, int active) => WBFloatingNav(
      world: world,
      activeIndex: active,
      items: _tabs,
      onChanged: (_) {},
    );

/// The world switcher and the tab bar use Google Fonts (Inter), which a test cannot
/// download. Serve Roboto under the Inter file names as a bundled asset so
/// google_fonts finds it locally; every other asset is read as usual.
void _serveInterFromRoboto() {
  final roboto = File('${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf');
  if (!roboto.existsSync()) return;
  final robotoBytes = ByteData.sublistView(roboto.readAsBytesSync());
  const weights = [
    'Thin', 'ExtraLight', 'Light', 'Regular', 'Medium', 'SemiBold', 'Bold',
    'ExtraBold', 'Black', //
  ];
  final fonts = [for (final w in weights) 'google_fonts/Inter-$w.ttf'];
  const codec = StandardMessageCodec();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (message) async {
    final key = Uri.decodeFull(utf8.decode(message!.buffer.asUint8List()));
    if (fonts.contains(key)) return robotoBytes;
    final file = File('build/unit_test_assets/$key');
    if (!file.existsSync()) return null;
    final bytes = ByteData.sublistView(file.readAsBytesSync());
    if (key != 'AssetManifest.bin') return bytes;
    final manifest = Map<Object?, Object?>.from(
        codec.decodeMessage(bytes)! as Map<Object?, Object?>);
    for (final f in fonts) {
      manifest[f] = <Object?>[];
    }
    return codec.encodeMessage(manifest);
  });
  addTearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', null));
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
  });

  testWidgets('head bar with world switcher in all four worlds',
      (tester) async {
    _serveInterFromRoboto();
    await werkstattShot(
      tester,
      'auftrag_478_kopfzeile',
      Scaffold(
        backgroundColor: const Color(0xFF0B0908),
        body: SafeArea(
          child: Column(
            children: [
              for (final w in _worlds) ...[
                _head(w.$1, w.$2, w.$3),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
      height: 1400,
    );
  });

  testWidgets('tab bar at the bottom in all four worlds', (tester) async {
    _serveInterFromRoboto();
    await werkstattShot(
      tester,
      'auftrag_478_untere_leiste',
      Scaffold(
        backgroundColor: const Color(0xFF0B0908),
        body: SafeArea(
          child: Column(
            children: [
              for (var i = 0; i < _worlds.length; i++) _nav(_worlds[i].$1, i),
            ],
          ),
        ),
      ),
      height: 1400,
    );
  });
}
