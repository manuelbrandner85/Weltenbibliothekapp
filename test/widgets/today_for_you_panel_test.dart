import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/config/enhanced_app_themes.dart';
import 'package:weltenbibliothek/data/symbole/symbol_lexikon.dart';
import 'package:weltenbibliothek/widgets/portal/today_for_you_panel.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('the cards of the day name real content and fit a small phone',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'lehre_done_v1': ['gilgamesch#0'],
    });
    tester.view.devicePixelRatio = 1;
    // Wide enough that the list builds all cards.
    tester.view.physicalSize = const Size(2600, 780);
    addTearDown(tester.view.reset);
    final tag = DateTime(2026, 12, 13);
    await tester.pumpWidget(MaterialApp(
      theme: EnhancedAppThemes.darkTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(children: [TodayForYouPanel(heute: tag)]),
        ),
      ),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(tester.takeException(), isNull);
    for (final kopf in const [
      'Weiterlernen',
      'Akte des Tages',
      'Symbol des Tages',
      'Ort des Tages',
      'Mantra des Tages',
      'Mond',
    ]) {
      expect(find.text(kopf), findsOneWidget, reason: kopf);
    }
    expect(find.text('Freundschaft'), findsOneWidget);
    expect(find.text(symbolDesTages(tag).name), findsOneWidget);
  });
}
