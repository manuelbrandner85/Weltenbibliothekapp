import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/live_community_service.dart';

void main() {
  test('loyalty levels grow with minutes', () {
    expect(loyaltyFor(0).name, 'Neu dabei');
    expect(loyaltyFor(10).name, 'Gast');
    expect(loyaltyFor(299).name, 'Stammgast');
    expect(loyaltyFor(5000).name, 'Hüter der Welt');
    expect(nextLoyalty(70)!.name, 'Kenner');
    expect(nextLoyalty(1000), isNull);
  });

  test('only the leader sets a goal; hearts fill it', () {
    final c = LiveCommunityService.detached()..leaderOf = () => 'lead';
    c.previewAs('me', 'energie');
    expect(c.applyForTest({'kind': 'goal', 'target': 3}, 'anna'), isFalse);
    expect(c.applyForTest({'kind': 'goal', 'target': 3, 'text': ''}, 'lead'),
        isTrue);
    expect(c.goal!.text, 'Gemeinsam 3 Herzen');
    for (var i = 0; i < 5; i++) {
      c.noteReaction('anna');
    }
    expect(c.goal!.done, 3);
    expect(c.goal!.reached, isTrue);
    expect(c.goalJustReached, isTrue);
  });

  test('leaderboard counts taking part, hearts are capped', () {
    final c = LiveCommunityService.detached()..leaderOf = () => 'lead';
    c.previewAs('me', 'materie');
    for (var i = 0; i < 50; i++) {
      c.noteReaction('anna');
    }
    c.noteQuestion('ben');
    c.noteQuizAnswer('ben', right: true);
    c.noteQuizAnswer('carl', right: false);
    final b = c.leaderboard;
    expect(b.first.key, 'anna');
    expect(b.first.value, maxReactionPoints);
    expect(b[1].key, 'ben');
    expect(b[1].value, pointsQuestion + pointsQuizRight);
    expect(b.last.value, pointsQuizAnswer);
  });

  test('asking again and again earns nothing extra', () {
    final c = LiveCommunityService.detached();
    c.previewAs('me', 'materie');
    for (var i = 0; i < 30; i++) {
      c.noteQuestion('anna');
    }
    expect(c.leaderboard.first.value, maxQuestionPoints);
  });

  test('levels told by others are only valid ranks', () {
    final c = LiveCommunityService.detached();
    c.previewAs('me', 'vorhang', minutes: 65);
    expect(c.applyForTest({'kind': 'level', 'rank': 9}, 'anna'), isFalse);
    expect(c.applyForTest({'kind': 'level', 'rank': 3}, 'anna'), isTrue);
    expect(c.levelOf('anna'), 3);
    expect(c.levelOf('me'), 2);
  });
}
