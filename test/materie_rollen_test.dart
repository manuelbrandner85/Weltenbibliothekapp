// Materie: the skipped intro still shows the search, bookmarks of posts survive
// a page without a connection, phone numbers written the German way.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/widgets/cinematic_intro.dart';
import 'package:weltenbibliothek/screens/materie/tools/phone_osint_tool.dart';
import 'package:weltenbibliothek/screens/shared/world_posts_screen.dart';
import 'package:weltenbibliothek/widgets/wb/wb_back_home.dart';

void main() {
  testWidgets('a tap during the intro brings up the search field',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        // Reduced motion: the still picture instead of the film.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(body: CinematicIntro(onSubmit: (_) {})),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TextField), findsNothing);

    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('a bookmark is added to the stored ones, never instead of them',
      () async {
    SharedPreferences.setMockInitialValues({
      'materie_bookmarks': ['a', 'b'],
    });
    expect(await togglePostBookmark('materie', 'c'), {'a', 'b', 'c'});
    expect(await togglePostBookmark('materie', 'a'), {'b', 'c'});
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('materie_bookmarks'), ['b', 'c']);
  });

  test('a German number gets its country code', () {
    expect(phoneWithCountry('0171 1234567'), '+491711234567');
    expect(phoneWithCountry('0043 660 1234567'), '+436601234567');
    expect(phoneWithCountry('+49 (0)171 1234567'), '+491711234567');
  });

  testWidgets('back goes to the start page, one step for each press',
      (tester) async {
    var home = false;
    var open = true;
    late StateSetter set;
    await tester.pumpWidget(MaterialApp(
      home: StatefulBuilder(builder: (context, setState) {
        set = setState;
        return WBBackHome(
          atHome: home,
          onHome: () => set(() => home = true),
          child: Builder(
            builder: (context) => PopScope(
              canPop: !open,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop || !open) return;
                WBBackHome.taken(context);
                set(() => open = false);
              },
              child: const SizedBox(),
            ),
          ),
        );
      }),
    ));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(open, isFalse);
    expect(home, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(home, isTrue);
  });
}
