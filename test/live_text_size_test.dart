// The live area uses one reading size (kLiveTextSize) for chat and panels;
// small side info like time stamps stays smaller.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/incall_chat_service.dart';
import 'package:weltenbibliothek/services/live_schedule_service.dart';
import 'package:weltenbibliothek/widgets/incall_chat_panel.dart';
import 'package:weltenbibliothek/widgets/live/live_stream_header.dart';
import 'package:weltenbibliothek/widgets/live/live_text.dart';
import 'package:weltenbibliothek/widgets/live/live_world_panels.dart';

import '../test_shots/werkstatt/shot.dart' show werkstattSetUp;

double? _sizeOf(WidgetTester tester, String text) {
  final w = tester.widget(find.text(text, findRichText: true).first);
  if (w is Text) return w.style?.fontSize;
  if (w is RichText) return w.text.style?.fontSize;
  return null;
}

Widget _app(Widget child, {double width = 400}) => MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, height: 700, child: child),
        ),
      ),
    );

void main() {
  // Real Roboto metrics, so the small-phone check measures true widths.
  setUpAll(() => werkstattSetUp());

  test('sizes: reading 16, headings larger, side info smaller', () {
    expect(kLiveTextSize, 16);
    expect(kLiveTitleSize, greaterThan(kLiveTextSize));
    expect(kLiveMetaSize, lessThan(kLiveTextSize));
  });

  testWidgets('in-call chat uses the live reading size', (tester) async {
    final chat = InCallChatService.instance;
    addTearDown(chat.detachRoom);
    chat.handleIncomingData(
        {'text': 'Hallo zusammen', 'name': 'Anna', 'identity': 'a'}, null);
    await tester.pumpWidget(_app(
      InCallChatPanel(world: 'materie', service: chat, onClose: () {}),
    ));
    await tester.pump();

    expect(_sizeOf(tester, 'Call-Chat'), kLiveTextSize);
    expect(_sizeOf(tester, 'Anna'), kLiveTextSize);
    expect(_sizeOf(tester, 'Hallo zusammen'), kLiveTextSize);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.style?.fontSize, kLiveTextSize);
    expect(field.decoration?.hintStyle?.fontSize, kLiveTextSize);

    // Time stamp stays smaller.
    final time = find.byWidgetPredicate(
        (w) => w is Text && RegExp(r'^\d\d:\d\d$').hasMatch(w.data ?? ''));
    expect(tester.widget<Text>(time).style?.fontSize, kLiveMetaSize);
  });

  testWidgets('fact check panel uses the live reading size', (tester) async {
    await tester.pumpWidget(_app(const LiveFactPanel()));
    final intro = find.textContaining('Schreib eine Aussage');
    expect(tester.widget<Text>(intro).style?.fontSize, kLiveTextSize);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.style?.fontSize, kLiveTextSize);
  });

  testWidgets('live head fits a small phone at the larger size',
      (tester) async {
    final now = DateTime(2026, 12, 13, 18);
    await tester.pumpWidget(_app(
      SingleChildScrollView(
        child: LiveStreamHeader(
          world: 'energie',
          accent: Colors.purple,
          present: const ['Anna', 'Ben', 'Clara', 'David'],
          next: LiveSchedule(
            id: '1',
            when: now.add(const Duration(hours: 2)),
            topic: 'Gespräch',
            by: 'Anna',
            mine: false,
          ),
          now: now,
          onJoin: () {},
          onDates: () {},
          onReplays: () {},
        ),
      ),
      width: 320,
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    final label = tester.widget<DefaultTextStyle>(find
        .ancestor(
            of: find.text('Aufzeichnungen ansehen'),
            matching: find.byType(DefaultTextStyle))
        .first);
    expect(label.style.fontSize, kLiveTextSize);
  });
  testWidgets('button labels in the live area use the reading size',
      (tester) async {
    late ThemeData theme;
    await tester.pumpWidget(_app(LiveTextTheme(
      child: Builder(builder: (context) {
        theme = Theme.of(context);
        return const SizedBox();
      }),
    )));
    for (final style in [
      theme.textButtonTheme.style,
      theme.filledButtonTheme.style,
      theme.outlinedButtonTheme.style,
      theme.elevatedButtonTheme.style,
    ]) {
      expect(style?.textStyle?.resolve({})?.fontSize, kLiveTextSize);
    }
    expect(theme.chipTheme.labelStyle?.fontSize, kLiveTextSize);
    expect(theme.popupMenuTheme.textStyle?.fontSize, kLiveTextSize);
  });
}
