import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/live_tools.dart';
import 'package:weltenbibliothek/services/live_tools_service.dart';
import 'package:weltenbibliothek/widgets/live/live_tools_panels.dart';

const _t0 = 1765500000000; // a fixed point in time, ms

LivePerson _p(String id, int joinedSec,
        {bool hand = false, int? handAt, String? name}) =>
    LivePerson(
      identity: id,
      name: name ?? id,
      joinedAtMs: _t0 + joinedSec * 1000,
      handUp: hand,
      handAtMs: handAt,
    );

LiveToolsService _room({String me = 'ana'}) => LiveToolsService.detached()
  ..preview(
    me: me,
    people: [
      _p('ana', 0, name: 'Ana'),
      _p('ben', 5, name: 'Ben'),
      _p('cem', 9, name: 'Cem'),
    ],
  );

void main() {
  group('text and links from others', () {
    test('clipText drops control characters and cuts to the limit', () {
      expect(clipText('  Hallo\u0000 Welt\u0007 ', 50), 'Hallo Welt');
      expect(clipText('x' * 200, 10), 'x' * 10);
      expect(clipText(42, 10), '');
      expect(clipText(null, 10), '');
    });

    test('safeLink only lets http and https through', () {
      expect(
          safeLink('https://example.org/a?b=1'), 'https://example.org/a?b=1');
      expect(safeLink('http://example.org'), 'http://example.org');
      expect(safeLink('javascript:alert(1)'), isNull);
      expect(safeLink('file:///etc/passwd'), isNull);
      expect(safeLink('intent://scan/#Intent;end'), isNull);
      expect(safeLink('https://user:pw@example.org'), isNull);
      expect(safeLink('https://exa mple.org'), isNull);
      expect(safeLink('example.org'), isNull);
      expect(safeLink('https://${'a' * 600}.org'), isNull);
      expect(safeLink(7), isNull);
    });

    test('cleanId accepts short plain ids only', () {
      expect(cleanId('abc_12-X'), 'abc_12-X');
      expect(cleanId('a' * 25), isNull);
      expect(cleanId('<b>'), isNull);
      expect(cleanId(''), isNull);
    });
  });

  group('wire packets', () {
    test('a source without a safe link or known strength is dropped', () {
      Map<String, Object> src(String url, String strength) => {
            'kind': 'source',
            'id': 'q1',
            'title': 'Bericht',
            'url': url,
            'strength': strength,
          };
      expect(LiveSource.fromWire(src('https://a.org', 'belegt'), 'x', 'X'),
          isNotNull);
      expect(
          LiveSource.fromWire(src('javascript:x', 'belegt'), 'x', 'X'), isNull);
      expect(
          LiveSource.fromWire(src('https://a.org', 'wahr'), 'x', 'X'), isNull);
    });

    test('a poll needs two answers and keeps at most four', () {
      expect(
          LivePoll.fromWire({
            'id': 'p1',
            'q': 'Frage?',
            'options': ['nur eine'],
          }, 'x', 'X'),
          isNull);
      final p = LivePoll.fromWire({
        'id': 'p1',
        'q': 'Frage?',
        'options': ['a', 'b', 'c', 'd', 'e', 'f'],
      }, 'x', 'X')!;
      expect(p.options, ['a', 'b', 'c', 'd']);
    });

    test('a reading position must point to a plain library id', () {
      expect(
          LiveReading.fromWire(
              {'lehre': 'tao_te_king', 'ch': 1, 'p': 2}, 'x', 'X'),
          isNotNull);
      expect(
          LiveReading.fromWire({'lehre': '../etc', 'ch': 1, 'p': 2}, 'x', 'X'),
          isNull);
      expect(
          LiveReading.fromWire(
              {'lehre': 'tao_te_king', 'ch': -1, 'p': 0}, 'x', 'X'),
          isNull);
    });

    test('a check is worked out on this phone; made-up AI quotes vanish', () {
      const text = 'Nur noch heute! Wer jetzt nicht kauft, verpasst alles. '
          'Experten sind sich einig.';
      final c = LiveCheck.fromWire({
        'id': 'c1',
        'text': text,
        'ai': [
          {'id': 'zeitdruck', 'quote': 'Nur noch heute', 'reason': 'Eile'},
          // Not in the text: must not show up.
          {'id': 'angst', 'quote': 'Sie werden sterben', 'reason': 'x'},
          // Unknown technique: must not show up.
          {'id': 'gibtsnicht', 'quote': 'Experten', 'reason': 'x'},
        ],
      }, 'x', 'X')!;
      final ids = c.result.findings.map((f) => f.technique.id).toSet();
      expect(ids, contains('zeitdruck'));
      expect(
          c.result.findings.where((f) => f.fromAi && f.technique.id == 'angst'),
          isEmpty);
      expect(ids, isNot(contains('gibtsnicht')));
    });

    test('readingPassages splits at empty lines', () {
      expect(readingPassages('Eins\nnoch eins\n\n  \nZwei\n\nDrei'),
          ['Eins\nnoch eins', 'Zwei', 'Drei']);
    });
  });

  group('leader and hands', () {
    test('the longest present person leads; ties go by identity', () {
      expect(liveLeader([_p('b', 3), _p('a', 1), _p('c', 2)]), 'a');
      // Same second: same rule as the worker.
      final x = LivePerson(identity: 'zz', name: 'z', joinedAtMs: _t0 + 100);
      final y = LivePerson(identity: 'aa', name: 'a', joinedAtMs: _t0 + 900);
      expect(liveLeader([x, y]), 'aa');
      expect(liveLeader(const []), isNull);
      // Guests never lead, even when they came first.
      expect(liveLeader([_p('guest-ab12', 0), _p('mia', 30)]), 'mia');
      expect(liveLeader([_p('guest-ab12', 0)]), isNull);
      // Anonymous accounts neither.
      final anon = LivePerson(
          identity: 'u-anon', name: 'Anon', joinedAtMs: _t0, guestLike: true);
      expect(liveLeader([anon, _p('mia', 30)]), 'mia');
    });

    test('hands are queued in the order they went up', () {
      final now = _t0 + 100000;
      final q = handQueue([
        _p('a', 0, hand: true, handAt: _t0 + 50000),
        _p('b', 0, hand: true, handAt: _t0 + 20000),
        _p('c', 0),
      ], now);
      expect(q.map((p) => p.identity), ['b', 'a']);
    });

    test('nobody gets in front by sending an old or future time', () {
      final now = _t0 + 100000;
      final q = handQueue([
        _p('early', 10, hand: true, handAt: _t0 + 30000),
        // Joined at 60 s but claims a hand time before joining.
        _p('cheat', 60, hand: true, handAt: _t0),
        // Claims a time in the future: counts as now.
        _p('future', 0, hand: true, handAt: now + 999999),
      ], now);
      expect(q.map((p) => p.identity), ['early', 'cheat', 'future']);
    });

    test('the turn is read from the room metadata only', () {
      expect(turnFromMetadata('{"turn":"ben","turnAt":1}'), 'ben');
      expect(turnFromMetadata('{"turn":""}'), isNull);
      expect(turnFromMetadata(null), isNull);
      expect(turnFromMetadata('kaputt'), isNull);
    });
  });

  group('connection watch', () {
    test('weak for 20 s switches to sound only, good for 30 s offers back', () {
      final w = NetWatch();
      final t = DateTime(2026, 12, 12, 10);
      w.update(NetGrade.weak, t);
      expect(w.shouldSwitch(t.add(const Duration(seconds: 19))), isFalse);
      expect(w.shouldSwitch(t.add(const Duration(seconds: 20))), isTrue);
      w.markSwitched();
      expect(w.shouldSwitch(t.add(const Duration(seconds: 40))), isFalse);
      final g = t.add(const Duration(seconds: 50));
      w.update(NetGrade.good, g);
      expect(w.recovered(g.add(const Duration(seconds: 29))), isFalse);
      expect(w.recovered(g.add(const Duration(seconds: 30))), isTrue);
    });

    test('a short dip does not switch', () {
      final w = NetWatch();
      final t = DateTime(2026, 12, 12, 10);
      w.update(NetGrade.weak, t);
      w.update(NetGrade.good, t.add(const Duration(seconds: 5)));
      w.update(NetGrade.weak, t.add(const Duration(seconds: 10)));
      expect(w.shouldSwitch(t.add(const Duration(seconds: 25))), isFalse);
      expect(w.shouldSwitch(t.add(const Duration(seconds: 30))), isTrue);
    });

    test('after "picture back" a weak line waits the full time again', () {
      final w = NetWatch();
      final t = DateTime(2026, 12, 12, 10);
      w.update(NetGrade.weak, t);
      w.markSwitched();
      final back = t.add(const Duration(seconds: 60));
      w.reset(now: back);
      expect(w.shouldSwitch(back.add(const Duration(seconds: 1))), isFalse);
      expect(w.shouldSwitch(back.add(const Duration(seconds: 20))), isTrue);
    });
  });

  group('shared tools service', () {
    test('sources: own ones can be added, bad links are refused', () {
      final s = _room();
      expect(
          s.addSource('Studie', 'https://example.org/s', SourceStrength.belegt),
          isNull);
      expect(s.addSource('Kaputt', 'javascript:alert(1)', SourceStrength.offen),
          isNotNull);
      expect(s.addSource('', 'https://example.org', SourceStrength.offen),
          isNotNull);
      expect(s.sources, hasLength(1));
      expect(s.sources.single.byIdentity, 'ana');
    });

    test('each person may put at most ten sources on the board', () {
      final s = _room();
      for (var i = 0; i < maxSourcesPerPerson; i++) {
        expect(s.addSource('Q$i', 'https://e.org/$i', SourceStrength.offen),
            isNull);
      }
      expect(s.addSource('zu viel', 'https://e.org/x', SourceStrength.offen),
          isNotNull);
    });

    test('a vote counts once per person, the last choice wins', () {
      final s = _room();
      expect(s.startPoll('Echt?', ['Ja', 'Nein', '']), isNull);
      final p = s.polls.single;
      expect(p.options, ['Ja', 'Nein']);
      s.vote(p, 0);
      s.vote(p, 1);
      s.previewVote('ben', 'ana', p.id, 1);
      s.previewVote('cem', 'ana', p.id, 0);
      expect(p.counts, [1, 2]);
      expect(p.total, 3);
      s.closePoll(p);
      s.previewVote('ben', 'ana', p.id, 0);
      expect(p.counts, [1, 2], reason: 'closed votes do not change');
    });

    test('only the reader or the leader moves the reading', () {
      // ana leads (joined first); cem reads.
      final s = LiveToolsService.detached()
        ..preview(me: 'ben', people: [
          _p('ana', 0),
          _p('ben', 5),
          _p('cem', 9),
        ], packets: [
          {
            '_from': 'cem',
            'kind': 'reading',
            'lehre': 'tao_te_king',
            'ch': 0,
            'p': 0
          },
          // ben is neither reader nor leader: ignored.
          {
            '_from': 'ben',
            'kind': 'reading',
            'lehre': 'gilgamesch',
            'ch': 2,
            'p': 3
          },
        ]);
      expect(s.reading!.lehreId, 'tao_te_king');
      expect(s.readAt('gilgamesch', 0, 0), isFalse);
      // The leader takes over.
      s.preview(me: 'ben', people: s.people, packets: [
        {
          '_from': 'ana',
          'kind': 'reading',
          'lehre': 'gilgamesch',
          'ch': 1,
          'p': 0
        },
      ]);
      expect(s.reading!.lehreId, 'gilgamesch');
      expect(s.reading!.byIdentity, 'ana');
    });

    test('what a person shared leaves with them', () {
      final s = LiveToolsService.detached()
        ..preview(me: 'ana', people: [
          _p('ana', 0),
          _p('ben', 5)
        ], packets: [
          {
            '_from': 'ben',
            'kind': 'source',
            'id': 's1',
            'title': 'Akte',
            'url': 'https://e.org',
            'strength': 'berichtet',
          },
          {
            '_from': 'ben',
            'kind': 'check',
            'id': 'c1',
            'text': 'Nur noch heute! Jetzt zugreifen, sonst ist alles weg.',
          },
        ]);
      expect(s.sources, hasLength(1));
      expect(s.check, isNotNull);
      s.onParticipantLeft('ben');
      expect(s.sources, isEmpty);
      expect(s.check, isNull);
    });

    test('leading without being in a live gives a clear message', () async {
      final s = _room();
      expect(await s.lead(LeadAction.kick, 'ben'),
          'Du bist gerade nicht im Live.');
    });
  });

  group('panels', () {
    Future<void> pump(WidgetTester tester, Widget child) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.black,
          body: LivePanelFrame(
            world: 'materie',
            icon: Icons.people_rounded,
            title: 'Test',
            child: child,
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('the board shows sources with strength and live votes',
        (tester) async {
      final s = _room();
      s.addSource('Bundestag-Drucksache', 'https://dserver.bundestag.de/x.pdf',
          SourceStrength.belegt);
      s.startPoll('Reicht der Beleg?', ['Ja', 'Nein']);
      s.previewVote('ben', 'ana', s.polls.single.id, 0);
      await pump(tester, LiveBoardPanel(tools: s, world: 'materie'));
      expect(find.text('Bundestag-Drucksache'), findsOneWidget);
      expect(find.text('belegt'), findsOneWidget);
      expect(find.text('Reicht der Beleg?'), findsOneWidget);
      expect(find.text('100 %'), findsOneWidget);
      // Voting updates the result at once.
      await tester.tap(find.text('Nein'));
      await tester.pump();
      expect(find.text('50 %'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the shared check shows marked places and techniques',
        (tester) async {
      final s = LiveToolsService.detached()
        ..preview(me: 'ana', people: [
          _p('ana', 0),
          _p('ben', 5, name: 'Ben')
        ], packets: [
          {
            '_from': 'ben',
            'kind': 'check',
            'id': 'c1',
            'text': 'Ihr Konto wurde GESPERRT!!! Bestätigen Sie sofort '
                'Ihre Daten, sonst droht eine Mahnung. Nur noch heute.',
          },
        ]);
      await pump(tester, LiveCheckPanel(tools: s, world: 'vorhang'));
      expect(find.text('Geteilt von Ben'), findsOneWidget);
      expect(find.textContaining('Druckmittel gefunden'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('readers follow the same passage', (tester) async {
      final s = LiveToolsService.detached()
        ..preview(me: 'ben', people: [
          _p('ana', 0, name: 'Ana'),
          _p('ben', 5)
        ], packets: [
          {
            '_from': 'ana',
            'kind': 'reading',
            'lehre': 'tao_te_king',
            'ch': 0,
            'p': 1
          },
        ]);
      Future<List<(String, String)>?> loader(String _) async => const [
            ('Kapitel 1', 'Erster Absatz.\n\nZweiter Absatz.\n\nDritter.'),
          ];
      await pump(tester,
          LiveReadingPanel(tools: s, world: 'ursprung', loader: loader));
      await tester.pump();
      expect(find.text('Zweiter Absatz.'), findsOneWidget);
      expect(find.text('Du folgst automatisch, wenn weitergelesen wird.'),
          findsOneWidget);
      // The reader moves on: this phone follows.
      s.preview(me: 'ben', people: s.people, packets: [
        {
          '_from': 'ana',
          'kind': 'reading',
          'lehre': 'tao_te_king',
          'ch': 0,
          'p': 2
        },
      ]);
      await tester.pump();
      await tester.pump();
      expect(find.text('Dritter.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('people list shows the hand queue and volume per person',
        (tester) async {
      final s = LiveToolsService.detached()
        ..preview(me: 'ana', people: [
          _p('ana', 0, name: 'Ana'),
          _p('ben', 5, name: 'Ben', hand: true, handAt: _t0 + 40000),
          _p('cem', 9, name: 'Cem', hand: true, handAt: _t0 + 20000),
        ]);
      final volumes = <String, double>{};
      await pump(
          tester,
          LivePeopleList(
            tools: s,
            world: 'materie',
            volumeOf: (id) => volumes[id] ?? 1.0,
            onVolume: (id, v) => volumes[id] = v,
          ));
      expect(find.text('1.'), findsOneWidget);
      expect(find.text('2.'), findsOneWidget);
      // Cem raised the hand first.
      final cem = tester.getTopLeft(find.text('Cem').first);
      final ben = tester.getTopLeft(find.text('Ben').first);
      expect(cem.dy, lessThan(ben.dy));
      // Ana leads, so she may give the turn.
      expect(find.text('Du bist dran'), findsNWidgets(2));
      expect(find.byType(Slider), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });
}
