import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/config/enhanced_app_themes.dart';
import 'package:weltenbibliothek/widgets/portal/today_for_you_panel.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('TodayForYouPanel survives IntrinsicHeight portal layout',
      (tester) async {
    final opened = <int>[];
    await tester.pumpWidget(MaterialApp(
      theme: EnhancedAppThemes.darkTheme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: IntrinsicHeight(
            child: Column(children: [
              TodayForYouPanel(onOpenWorld: opened.add),
            ]),
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text('Mond'), findsOneWidget);
    expect(find.textContaining('Heute in'), findsOneWidget);
    await tester.tap(find.text('Mond'));
    expect(opened, [1]);
  });
}
