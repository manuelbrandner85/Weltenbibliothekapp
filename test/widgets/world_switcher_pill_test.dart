import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_floating_nav.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_glass_app_bar.dart';
import 'package:weltenbibliothek/widgets/world_switcher_pill.dart';

const _worlds = {
  'materie': WBWorld.materie,
  'energie': WBWorld.energie,
  'vorhang': WBWorld.vorhang,
  'ursprung': WBWorld.ursprung,
};

const _fullNames = {
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};

const _shortNames = {
  'materie': 'Mat.',
  'energie': 'En.',
  'vorhang': 'Vor.',
  'ursprung': 'Ur.',
};

Widget _app(Widget child, {double width = 393}) => MaterialApp(
      theme: ThemeData.dark(),
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: Scaffold(body: Center(child: child)),
      ),
    );

Widget _bar(WBWorld world) => WBGlassAppBar(
      world: world,
      showWorldSwitcher: true,
      leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () {}),
      titleWidget: const Text('Welt'),
      actions: [
        IconButton(icon: const Icon(Icons.search_rounded), onPressed: () {}),
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {},
        ),
        IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {}),
      ],
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('current world gets its full name, the others a short one', () {
    for (final w in _fullNames.keys) {
      expect(worldPillLabel(w, isCurrent: true), _fullNames[w]);
      expect(worldPillLabel(w, isCurrent: false), _shortNames[w]);
    }
  });

  test('world names are clearly larger than before (7.5)', () {
    expect(kWorldPillCurrentFontSize, greaterThanOrEqualTo(10));
    expect(kWorldPillOtherFontSize, greaterThanOrEqualTo(10));
    expect(kNavLabelFontSize, greaterThanOrEqualTo(10));
    expect(kNavLabelActiveFontSize, greaterThanOrEqualTo(10));
    expect(kNavLabelAlpha, greaterThanOrEqualTo(0.7));
  });

  for (final w in _fullNames.keys) {
    testWidgets('pill in $w shows full name and three short names',
        (tester) async {
      await tester.pumpWidget(_app(WorldSwitcherPill(currentWorld: w)));
      expect(find.text(_fullNames[w]!), findsOneWidget);
      expect(find.text(_shortNames[w]!), findsNothing);
      for (final other in _shortNames.keys.where((o) => o != w)) {
        expect(find.text(_shortNames[other]!), findsOneWidget);
      }
      final current = tester.widget<Text>(find.text(_fullNames[w]!));
      expect(current.style!.fontSize, kWorldPillCurrentFontSize);
      expect(current.style!.fontWeight, FontWeight.w700);
      final other = tester.widget<Text>(
        find.text(_shortNames.entries.firstWhere((e) => e.key != w).value),
      );
      expect(other.style!.fontSize, kWorldPillOtherFontSize);
      expect(other.style!.color!.a, greaterThanOrEqualTo(0.7));
    });
  }

  for (final width in [393.0, 360.0, 320.0]) {
    testWidgets('head bar with switcher fits at $width dp', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final world in _worlds.values) {
        await tester.pumpWidget(_app(_bar(world), width: width));
        expect(tester.takeException(), isNull);
        expect(find.byType(WorldSwitcherPill), findsOneWidget);
      }
    });
  }

  testWidgets('tab bar with six labels fits at 360 dp', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        WBFloatingNav(
          world: WBWorld.energie,
          activeIndex: 2,
          onChanged: (_) {},
          items: const [
            WBFloatingNavItem(icon: Icons.home, label: 'Home'),
            WBFloatingNavItem(icon: Icons.search, label: 'Recherche'),
            WBFloatingNavItem(icon: Icons.people, label: 'Community'),
            WBFloatingNavItem(icon: Icons.map, label: 'Karte'),
            WBFloatingNavItem(icon: Icons.menu_book, label: 'Wissen'),
            WBFloatingNavItem(icon: Icons.movie, label: 'Videos'),
          ],
        ),
        width: 360,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Community'), findsOneWidget);
  });
}
