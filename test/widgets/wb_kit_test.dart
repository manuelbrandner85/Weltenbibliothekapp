import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/config/enhanced_app_themes.dart';
import 'package:weltenbibliothek/widgets/wb/wb.dart';

Widget _host(Widget child) => MaterialApp(
      theme: EnhancedAppThemes.darkTheme,
      home: Scaffold(body: child),
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('WBLoading fits a tiny 20x20 slot without overflow',
      (tester) async {
    await tester.pumpWidget(_host(const Center(
      child: SizedBox(width: 20, height: 20, child: WBLoading()),
    )));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byType(WBLoading), findsOneWidget);
  });

  testWidgets('WBLoading works in unbounded column and with label',
      (tester) async {
    await tester.pumpWidget(_host(const SingleChildScrollView(
      child: Column(children: [
        WBLoading(world: WBWorld.materie),
        WBLoading(label: 'Lade Daten', world: WBWorld.energie),
      ]),
    )));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('Lade Daten'), findsOneWidget);
  });

  testWidgets('WBToolTile is tappable and exposes semantics', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(ListView(children: [
      WBToolTile(
        title: 'Numerologie',
        subtitle: 'Zahlen deines Lebens',
        emoji: '1',
        world: WBWorld.energie,
        onTap: () => taps++,
      ),
    ])));
    await tester.tap(find.byType(WBToolTile));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(WBToolTile)).label,
      contains('Numerologie'),
    );
  });

  testWidgets('WBGlassCard renders with tap and no layout errors',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(Center(
      child: WBGlassCard(
        world: WBWorld.vorhang,
        onTap: () => taps++,
        child: const Text('Karte'),
      ),
    )));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Karte'));
    expect(taps, 1);
  });

  testWidgets('WBErrorState shows friendly text and retries', (tester) async {
    var retries = 0;
    await tester.pumpWidget(_host(WBErrorState(onRetry: () => retries++)));
    await tester.tap(find.text('Erneut versuchen'));
    expect(retries, 1);
  });
}
