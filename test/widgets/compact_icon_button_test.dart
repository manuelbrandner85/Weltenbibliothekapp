// CompactIconButton: small visible body, full touch target, world hints.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/config/wb_design.dart';
import 'package:weltenbibliothek/widgets/live/compact_icon_button.dart';

Widget _host(Widget child) => MaterialApp(
      home: Scaffold(
        backgroundColor: const Color(0xFF0B0908),
        body: Center(child: child),
      ),
    );

void main() {
  testWidgets('36 px body, 1 px rim, 44 px touch target', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(CompactIconButton(
      icon: Icons.search_rounded,
      tooltip: 'Nachrichten durchsuchen',
      world: 'energie',
      onPressed: () => taps++,
    )));

    final target = tester.getSize(find.byType(InkWell));
    expect(target.width, greaterThanOrEqualTo(44));
    expect(target.height, greaterThanOrEqualTo(44));

    final body = tester.widget<Container>(find.descendant(
      of: find.byType(CompactIconButton),
      matching: find.byType(Container),
    ));
    final box = tester.getSize(find.byWidget(body));
    expect(box.height, lessThanOrEqualTo(36));
    final deco = body.decoration! as BoxDecoration;
    expect((deco.border! as Border).top.width, 1);

    // A tap at the very edge of the 44 px area still counts.
    final rect = tester.getRect(find.byType(InkWell));
    await tester.tapAt(rect.topLeft + const Offset(5, 22));
    expect(taps, 1);
  });

  testWidgets('hint waits 500 ms, stays 4 s, uses world colour',
      (tester) async {
    await tester.pumpWidget(_host(CompactIconButton(
      icon: Icons.add_rounded,
      tooltip: 'Bild, Stimmung oder Avatar',
      world: 'ursprung',
      onPressed: () {},
    )));
    final tip = tester.widget<Tooltip>(find.byType(Tooltip));
    expect(tip.waitDuration, const Duration(milliseconds: 500));
    expect(tip.showDuration, const Duration(seconds: 4));
    final deco = tip.decoration! as BoxDecoration;
    expect((deco.border! as Border).top.color, WbDesign.accent('ursprung'));

    await tester.longPress(find.byType(CompactIconButton));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Bild, Stimmung oder Avatar'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('screen reader reads the hint as button label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(CompactIconButton(
      icon: Icons.refresh_rounded,
      tooltip: 'Liste neu laden',
      onPressed: () {},
    )));
    final node = tester.getSemantics(find.bySemanticsLabel('Liste neu laden'));
    final data = node.getSemanticsData();
    expect(data.label, 'Liste neu laden');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  test('glyphs reach 4.5:1 in every world', () {
    for (final w in ['materie', 'energie', 'vorhang', 'ursprung']) {
      final accent = WbDesign.accent(w);
      for (final bg in [
        const Color(0xFF0B0908),
        WbDesign.surface(w),
        Color.alphaBlend(accent.withValues(alpha: 0.14), WbDesign.surface(w)),
        Color.lerp(accent, Colors.black, 0.25)!,
      ]) {
        for (final fg in [accent, Colors.white, Colors.white38]) {
          final c = Color.alphaBlend(ensureContrast(fg, bg), bg);
          expect(wcagContrast(c, bg), greaterThanOrEqualTo(4.5),
              reason: '$w $fg on $bg');
        }
      }
    }
  });

  test('contrast maths matches WCAG references', () {
    expect(wcagContrast(Colors.black, Colors.white), closeTo(21, 0.01));
    expect(wcagContrast(Colors.white, Colors.white), closeTo(1, 0.01));
  });

  testWidgets('LiveDeferred shows the part after the first frame',
      (tester) async {
    await tester.pumpWidget(_host(const LiveDeferred(
      placeholder: Text('wartet'),
      child: Text('fertig'),
    )));
    expect(find.text('wartet'), findsOneWidget);
    await tester.pump();
    await tester.pump();
    expect(find.text('fertig'), findsOneWidget);
  });
}
