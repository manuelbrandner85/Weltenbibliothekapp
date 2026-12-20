import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/live_schedule_service.dart';
import 'package:weltenbibliothek/services/live_transcript.dart';
import 'package:weltenbibliothek/widgets/live/live_stream_header.dart';
import 'package:weltenbibliothek/widgets/live/live_world_panels.dart';

void main() {
  final now = DateTime(2026, 12, 13, 18, 0);

  group('startsInText', () {
    test('minutes, hours and days', () {
      expect(startsInText(now.add(const Duration(seconds: 30)), now),
          'Beginnt in 1 Min.');
      expect(startsInText(now.add(const Duration(minutes: 15)), now),
          'Beginnt in 15 Min.');
      expect(startsInText(now.add(const Duration(hours: 2)), now),
          'Beginnt in 2 Std.');
      expect(startsInText(now.add(const Duration(hours: 2, minutes: 15)), now),
          'Beginnt in 2 Std. 15 Min.');
      expect(startsInText(now.add(const Duration(hours: 30)), now),
          'Beginnt in 1 Tag');
      expect(startsInText(now.add(const Duration(days: 3)), now),
          'Beginnt in 3 Tagen');
    });

    test('started talks begin now', () {
      expect(startsInText(now, now), 'Beginnt jetzt');
      expect(startsInText(now.subtract(const Duration(minutes: 20)), now),
          'Beginnt jetzt');
    });
  });

  test('breathing follows the clock', () {
    expect(breathAt(0).$1, 'Einatmen');
    expect(breathAt(0).$2, 0);
    expect(breathAt(breathIn * 1000 + 500).$1, 'Halten');
    expect(breathAt((breathIn + breathHold) * 1000).$2, 1);
    expect(breathAt(breathCycle * 1000 - 1).$1, 'Ausatmen');
    expect(breathAt(breathCycle * 1000).$1, 'Einatmen');
  });

  group('transcript', () {
    test('edit, empty edit removes, text form', () {
      final t = LiveTranscript();
      t.add('a', 'Anna', ' Hallo  ', now);
      t.add('b', 'Ben', '', now); // empty lines are dropped
      t.add('b', 'Ben', 'Guten Abend', now);
      expect(t.lines.length, 2);
      expect(t.asText(), 'Anna: Hallo\nBen: Guten Abend');
      t.edit(t.lines.first, 'Hallo zusammen');
      expect(t.lines.first.text, 'Hallo zusammen');
      t.edit(t.lines.last, '  ');
      expect(t.asText(), 'Anna: Hallo zusammen');
    });

    test('only own lines, or all for the leader', () {
      final line = TranscriptLine(
          identity: 'a', name: 'Anna', text: 'x', time: DateTime(2026));
      expect(mayChangeLine(line, 'a', false), isTrue);
      expect(mayChangeLine(line, 'b', false), isFalse);
      expect(mayChangeLine(line, null, false), isFalse);
      expect(mayChangeLine(line, 'b', true), isTrue);
    });
  });

  group('live head', () {
    LiveSchedule date(DateTime when) => LiveSchedule(
        id: '1', when: when, topic: 'Wasser', by: 'Anna', mine: false);

    Future<void> pump(WidgetTester tester, Widget w) async {
      await tester.pumpWidget(MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(body: Column(children: [w]))));
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('countdown, labels and 48 px buttons', (tester) async {
      final handle = tester.ensureSemantics();
      var joined = 0;
      await pump(
        tester,
        LiveStreamHeader(
          world: 'energie',
          accent: const Color(0xFFEBBE3A),
          present: const [],
          next: date(now.add(const Duration(hours: 2, minutes: 15))),
          now: now,
          onJoin: () => joined++,
          onDates: () {},
          onReplays: () {},
        ),
      );
      expect(find.text('Beginnt in 2 Std. 15 Min.'), findsOneWidget);
      expect(find.text('LIVE'), findsNothing);
      expect(find.byIcon(Icons.auto_awesome_rounded), findsOneWidget);
      expect(find.bySemanticsLabel('Live starten'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Termine ansehen')), findsOneWidget);
      expect(find.bySemanticsLabel('Aufzeichnungen ansehen'), findsOneWidget);
      for (final b in tester
          .widgetList(find.byWidgetPredicate((w) => w is ButtonStyleButton))) {
        final size = tester.getSize(find.byWidget(b));
        expect(size.height, greaterThanOrEqualTo(48));
        expect(size.width, greaterThanOrEqualTo(48));
      }
      await tester.tap(find.text('Live starten'));
      expect(joined, 1);
      handle.dispose();
    });

    testWidgets('slim line keeps the button while writing', (tester) async {
      var joined = 0;
      Widget head({required bool compact}) => LiveStreamHeader(
            world: 'energie',
            accent: const Color(0xFFEBBE3A),
            present: const [],
            next: null,
            now: now,
            compact: compact,
            onJoin: () => joined++,
            onDates: () {},
          );
      await pump(tester, head(compact: false));
      final full = tester.getSize(find.byType(LiveStreamHeader)).height;
      await pump(tester, head(compact: true));
      final slim = tester.getSize(find.byType(LiveStreamHeader)).height;
      expect(slim, lessThan(full * 0.6));
      expect(tester.getSize(find.byType(FilledButton)).height,
          greaterThanOrEqualTo(48));
      await tester.tap(find.text('Live starten'));
      expect(joined, 1);
      expect(find.text('Termin planen'), findsNothing);
    });

    testWidgets('LIVE sign when people are there', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        LiveStreamHeader(
          world: 'vorhang',
          accent: const Color(0xFFEBBE3A),
          present: const ['Anna', 'Ben'],
          next: date(now.add(const Duration(hours: 1))),
          now: now,
          onJoin: () {},
          onDates: () {},
        ),
      );
      // No recordings yet: the link is hidden instead of leading nowhere.
      expect(find.text('Aufzeichnungen ansehen'), findsNothing);
      expect(find.text('LIVE'), findsOneWidget);
      expect(find.text('Live: Anna, Ben'), findsOneWidget);
      expect(find.textContaining('Beginnt in'), findsNothing);
      expect(find.byIcon(Icons.nights_stay_rounded), findsOneWidget);
      expect(find.bySemanticsLabel('Live beitreten'), findsOneWidget);
      handle.dispose();
    });
  });

  testWidgets('subtitle panel: own lines editable, leader shares',
      (tester) async {
    final t = LiveTranscript()
      ..add('me', 'Ich', 'Erste Zeile', now)
      ..add('other', 'Ben', 'Zweite Zeile', now);
    String? shared;
    Future<void> build(bool lead) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: LiveTranscriptPanel(
            world: 'materie',
            transcript: t,
            localIdentity: 'me',
            canLead: lead,
            share: (title, body) async => shared = '$title|$body',
          ),
        ),
      ));
    }

    await build(false);
    expect(find.byTooltip('Zeile bearbeiten'), findsOneWidget);
    expect(find.text('Untertitel teilen'), findsNothing);

    await build(true);
    expect(find.byTooltip('Zeile löschen'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Zeile löschen').last);
    await tester.pump();
    expect(find.text('Zweite Zeile'), findsNothing);

    await tester.tap(find.text('Untertitel teilen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teilen'));
    await tester.pumpAndSettle();
    expect(shared, 'Lesesaal|Ich: Erste Zeile');
  });
}
