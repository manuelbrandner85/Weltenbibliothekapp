import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/live_show_service.dart';

LiveShowService _svc({String me = 'me', String leader = 'lead'}) {
  final s = LiveShowService.detached()..leaderOf = () => leader;
  s.previewAs(me, 'vorhang');
  return s;
}

void main() {
  test('anyone asks, at most three open questions each', () {
    final s = _svc();
    for (var i = 0; i < 4; i++) {
      s.applyForTest(
          {'kind': 'q_ask', 'id': 'q$i', 'text': 'Frage $i?'}, 'anna', 'Anna',
          nowMs: i);
    }
    expect(s.questions.length, maxQuestionsPerPerson);
    expect(s.questions.first.byName, 'Anna');
  });

  test('only the leader highlights, pins, sets the welcome', () {
    final s = _svc();
    expect(s.applyForTest({'kind': 'q_show', 'text': 'Hallo?'}, 'anna', 'A'),
        isFalse);
    expect(
        s.applyForTest({'kind': 'pin', 'text': 'Thema'}, 'anna', 'A'), isFalse);
    expect(
        s.applyForTest(
            {'kind': 'q_show', 'text': 'Hallo?', 'name': 'Anna'}, 'lead', 'L'),
        isTrue);
    expect(s.shownQuestion, 'Hallo?');
    s.applyForTest({'kind': 'pin', 'text': 'Thema: Poveglia'}, 'lead', 'L');
    expect(s.pin, 'Thema: Poveglia');
    s.applyForTest({'kind': 'welcome', 'text': 'Hallo zusammen'}, 'lead', 'L');
    expect(s.welcomeText, 'Hallo zusammen');
    s.applyForTest({'kind': 'welcome', 'text': ''}, 'lead', 'L');
    expect(s.welcomeText, defaultWelcome('vorhang'));
  });

  test('quiz: first answer counts, reveal gives points to the right ones', () {
    final s = _svc();
    final ends = DateTime.now().millisecondsSinceEpoch + 30000;
    expect(
        s.applyForTest({
          'kind': 'quiz',
          'id': 'z1',
          'q': 'Wie alt ist Göbekli Tepe?',
          'options': ['500 Jahre', 'rund 11.000 Jahre'],
          'ends': ends,
        }, 'anna', 'A'),
        isFalse,
        reason: 'only the leader starts a quiz');
    s.applyForTest({
      'kind': 'quiz',
      'id': 'z1',
      'q': 'Wie alt ist Göbekli Tepe?',
      'options': ['500 Jahre', 'rund 11.000 Jahre'],
      'ends': ends,
    }, 'lead', 'L');
    s.applyForTest({'kind': 'quiz_ans', 'id': 'z1', 'option': 1}, 'anna', 'A');
    s.applyForTest({'kind': 'quiz_ans', 'id': 'z1', 'option': 0}, 'anna', 'A');
    s.applyForTest({'kind': 'quiz_ans', 'id': 'z1', 'option': 0}, 'ben', 'B');
    expect(s.quiz!.answers, {'anna': 1, 'ben': 0});
    expect(
        s.applyForTest(
            {'kind': 'quiz_reveal', 'id': 'z1', 'correct': 1}, 'anna', 'A'),
        isFalse);
    s.applyForTest(
        {'kind': 'quiz_reveal', 'id': 'z1', 'correct': 1}, 'lead', 'L');
    expect(s.quiz!.revealed, isTrue);
    expect(s.scores, {'anna': 1});
    expect(
        s.applyForTest(
            {'kind': 'quiz_ans', 'id': 'z1', 'option': 1}, 'carl', 'C'),
        isFalse);
  });

  test('leader removes any question, others only their own', () {
    final s = _svc();
    s.applyForTest(
        {'kind': 'q_ask', 'id': 'a1', 'text': 'Frage eins'}, 'anna', 'A');
    expect(
        s.applyForTest({'kind': 'q_del', 'id': 'a1', 'of': 'anna'}, 'ben', 'B'),
        isFalse);
    expect(
        s.applyForTest(
            {'kind': 'q_del', 'id': 'a1', 'of': 'anna'}, 'lead', 'L'),
        isTrue);
    expect(s.questions, isEmpty);
  });
}
