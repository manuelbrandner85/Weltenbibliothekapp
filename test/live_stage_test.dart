import 'dart:convert';

import 'package:flutter/material.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/services/live_assist_service.dart';
import 'package:weltenbibliothek/services/live_stage.dart';
import 'package:weltenbibliothek/services/live_stage_service.dart';
import 'package:weltenbibliothek/services/live_transcript.dart';
import 'package:weltenbibliothek/widgets/live/live_circle_stage.dart';

LiveStageService _svc({String me = 'me', String? metadata}) {
  final s = LiveStageService.detached()
    ..leaderOf = (() => 'lead')
    ..nameOf = ((id) => id.toUpperCase());
  s.previewAs(me, 'vorhang', metadata: metadata);
  return s;
}

void main() {
  group('stage from room metadata', () {
    test('broken or missing metadata is an open round', () {
      expect(LiveStage.fromMetadata(null).open, isTrue);
      expect(LiveStage.fromMetadata('{nope').open, isTrue);
      expect(LiveStage.fromMetadata('[1,2]').open, isTrue);
    });

    test('talk show keeps at most four unique guests', () {
      final s = LiveStage.fromMetadata(jsonEncode({
        'mode': 'talk',
        'topic': 'Spuk\nin Prag',
        'guests': ['a', 'b', 'a', 'c', 'd', 'e', 7],
      }));
      expect(s.mode, stageTalk);
      expect(s.topic, 'Spuk in Prag');
      expect(s.guests, ['a', 'b', 'c', 'd']);
      expect(s.maySpeak('a', 'lead'), isTrue);
      expect(s.maySpeak('lead', 'lead'), isTrue);
      expect(s.maySpeak('z', 'lead'), isFalse);
      expect(s.maySpeak('z', 'lead', staff: true), isTrue);
    });

    test('an unknown mode falls back to open and drops guests', () {
      final s = LiveStage.fromMetadata(
          jsonEncode({'mode': 'battle', 'guests': ['a']}));
      expect(s.open, isTrue);
      expect(s.guests, isEmpty);
    });
  });

  group('speaker focus', () {
    test('a short cough does not take the focus', () {
      final f = SpeakerFocus();
      expect(f.update(['anna'], 0), 'anna');
      // Anna stops, Ben coughs briefly after the hold time.
      expect(f.update(['ben'], 3000), 'anna');
      expect(f.update([], 3300), 'anna');
    });

    test('a steady new speaker takes over after hold and take time', () {
      final f = SpeakerFocus();
      f.update(['anna'], 0);
      f.update(['ben'], 1000);
      expect(f.update(['ben'], 2000), 'anna', reason: 'hold time');
      expect(f.recheckIn(['ben'], 2000), 500);
      expect(f.update(['ben'], 2600), 'ben');
    });

    test('focus moves at once when the person left', () {
      final f = SpeakerFocus();
      f.update(['anna'], 0);
      expect(f.update(['ben'], 100, present: {'ben'}), 'ben');
    });
  });

  group('whiteboard strokes', () {
    test('round trip and range checks', () {
      final s = BoardStroke(
          id: 's1', by: 'me', color: 1, width: 4, points: [0, 0, 0.5, 0.25]);
      final again = BoardStroke.fromWire(s.toWire(), 'me')!;
      expect(again.points, [0, 0, 0.5, 0.25]);
      expect(again.color, 1);
      expect(BoardStroke.fromWire({...s.toWire(), 'c': 99}, 'x'), isNull);
      expect(
          BoardStroke.fromWire({
            ...s.toWire(),
            'p': [0, 0, 2, 0]
          }, 'x'),
          isNull);
      expect(BoardStroke.fromWire({...s.toWire(), 'id': 'a b'}, 'x'), isNull);
    });

    test('long lines are thinned, ends kept', () {
      final pts = [for (var i = 0; i < 1000; i++) i / 1000];
      final out = thinPoints(pts);
      expect(out.length, maxStrokePoints * 2);
      expect(out.first, pts.first);
      expect(out.last, pts.last);
    });
  });

  group('stage service rules', () {
    test('only the leader shows a fact check, a forward or a tour', () {
      final s = _svc();
      final fact = {'kind': 'fact', 'claim': 'X', 'summary': '1 widerspricht'};
      expect(s.applyForTest(fact, 'anna'), isFalse);
      expect(s.applyForTest(fact, 'lead'), isTrue);
      expect(s.fact!.claim, 'X');
      expect(s.applyForTest({'kind': 'forward', 'world': 'vorhang'}, 'lead'),
          isFalse,
          reason: 'not into the own world');
      expect(s.applyForTest({'kind': 'forward', 'world': 'mars'}, 'lead'),
          isFalse);
      expect(s.applyForTest({'kind': 'forward', 'world': 'energie'}, 'lead'),
          isTrue);
      expect(s.forward, 'energie');
      expect(s.applyForTest({'kind': 'tour', 'tour': 'spuk', 'index': 0}, 'x'),
          isFalse);
      expect(
          s.applyForTest({'kind': 'tour', 'tour': 'spuk', 'index': 99999},
              'lead'),
          isFalse);
    });

    test('fact links must be https', () {
      final s = _svc();
      s.applyForTest({
        'kind': 'fact',
        'claim': 'X',
        'summary': 'Y',
        'url': 'javascript:alert(1)'
      }, 'lead');
      expect(s.fact!.url, isNull);
    });

    test('thanks are counted and rate limited per sender', () {
      final s = _svc();
      final t = {'kind': 'thanks', 'to': 'lead', 'gesture': 'danke'};
      expect(s.applyForTest(t, 'anna', nowMs: 1000), isTrue);
      expect(s.applyForTest(t, 'anna', nowMs: 2000), isFalse);
      expect(s.applyForTest(t, 'anna', nowMs: 1000 + thanksGapMs), isTrue);
      expect(s.applyForTest({...t, 'to': 'anna'}, 'anna'), isFalse,
          reason: 'not to oneself');
      expect(s.applyForTest({...t, 'gesture': 'geld'}, 'ben'), isFalse);
      expect(s.thanksFor('lead'), 2);
      expect(s.recentThanks.last.fromName, 'ANNA');
    });

    test('in a talk show only the stage draws', () {
      final s = _svc(
          metadata: jsonEncode({
        'mode': 'talk',
        'guests': ['gast']
      }));
      final line = BoardStroke(
              id: 'a1', by: '', color: 0, width: 4, points: [0, 0, 1, 1])
          .toWire();
      expect(s.applyForTest(line, 'zuschauer'), isFalse);
      expect(s.applyForTest(line, 'gast'), isTrue);
      expect(s.applyForTest(line, 'gast'), isFalse, reason: 'no doubles');
      expect(s.strokes.length, 1);
      expect(s.applyForTest({'kind': 'board_clear'}, 'gast'), isFalse);
      expect(s.applyForTest({'kind': 'board_clear'}, 'lead'), isTrue);
      expect(s.strokes, isEmpty);
      expect(s.mayDraw, isFalse);
      expect(s.micBlockedReason, isNotNull);
    });

    test('stage changes go to the worker with the live token', () async {
      final s = _svc();
      s.previewAs('lead', 'vorhang', token: () => 'tok');
      Map<String, dynamic>? sent;
      s.httpClient = MockClient((req) async {
        sent = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(
            jsonEncode({
              'ok': true,
              'stage': {
                'mode': 'talk',
                'topic': '',
                'guests': ['anna']
              }
            }),
            200);
      });
      expect(await s.addGuest('anna'), isNull);
      expect(sent!['token'], 'tok');
      expect(sent!['action'], 'stage');
      expect(sent!['stage'], {'addGuest': 'anna'});
      expect(s.stage.guests, ['anna']);
    });

    test('a refused change shows the server message', () async {
      final s = _svc();
      s.previewAs('anna', 'vorhang', token: () => 'tok');
      s.httpClient = MockClient((_) async =>
          http.Response(jsonEncode({'error': 'Nur wer leitet.'}), 403));
      expect(await s.setMode('talk'), 'Nur wer leitet.');
    });
  });

  group('tours', () {
    test('every tour has stops and the time line is sorted', () {
      for (final t in liveTours) {
        expect(tourStops(t.id), isNotEmpty, reason: t.id);
      }
      final years = [for (final s in tourStops('zeit')) s.year!];
      final sorted = [...years]..sort();
      expect(years, sorted);
    });

    test('years are read from the texts', () {
      expect(yearIn(['Seit 1888 erzählt man']), 1888);
      expect(yearIn(['keine Zahl, nur 42']), isNull);
    });
  });

  group('circle stage layout', () {
    test('focus is largest and every slot fits in the box', () {
      const size = Size(400, 700);
      final slots = layoutStage(size, 3, 12);
      expect(slots.length, greaterThanOrEqualTo(3));
      for (final s in slots.skip(1)) {
        expect(s.size, lessThan(slots.first.size));
      }
      for (final s in slots) {
        expect(s.center.dx - s.size / 2, greaterThanOrEqualTo(-0.01));
        expect(s.center.dx + s.size / 2, lessThanOrEqualTo(size.width + 0.01));
      }
    });

    test('an empty box places nothing', () {
      expect(layoutStage(Size.zero, 2, 2), isEmpty);
    });
  });

  group('AI helper', () {
    List<TranscriptLine> talk(int n) => [
          for (var i = 0; i < n; i++)
            TranscriptLine(
                identity: 'a',
                name: 'Anna',
                text: 'Satz Nummer $i über die alte Burg und ihre Geschichte.',
                time: DateTime(2026))
        ];

    test('summary needs some talk first and sends nothing before', () async {
      var calls = 0;
      final ai = LiveAssistService(
          client: MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      }));
      final r = await ai.summarize(talk(1));
      expect(r.error, isNotNull);
      expect(calls, 0);
    });

    test('summary sends the subtitles and returns the answer', () async {
      String? question;
      final ai = LiveAssistService(
          client: MockClient((req) async {
        question = (jsonDecode(req.body) as Map)['question'] as String;
        return http.Response(jsonEncode({'answer': '- Punkt'}), 200);
      }));
      final r = await ai.summarize(talk(5));
      expect(r.text, '- Punkt');
      expect(question, contains('Anna: Satz Nummer 4'));
    });

    test('translation is cached per line and language', () async {
      var calls = 0;
      final ai = LiveAssistService(
          client: MockClient((_) async {
        calls++;
        return http.Response(jsonEncode({'translated': 'Hello'}), 200);
      }));
      expect((await ai.translate('Hallo', 'en')).text, 'Hello');
      expect((await ai.translate('Hallo', 'en')).text, 'Hello');
      expect(calls, 1);
      expect((await ai.translate('Hallo', 'xx')).error, isNotNull);
    });

    test('long talks keep the newest lines', () {
      final tail = transcriptTail(talk(500), maxChars: 300);
      expect(tail.length, lessThanOrEqualTo(300));
      expect(tail, contains('Nummer 499'));
    });
  });
}
