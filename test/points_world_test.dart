import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/leaderboard_screen.dart';
import 'package:weltenbibliothek/screens/shared/stats_dashboard_screen.dart';
import 'package:weltenbibliothek/services/leaderboard_service.dart';
import 'package:weltenbibliothek/services/points_service.dart';

void main() {
  group('PointsSnapshot', () {
    test('reads total, achievements, progress and worlds', () {
      final s = PointsSnapshot.fromJson({
        'total': 420,
        'achievements': ['first_read', 7, 'reader_25'],
        'progress': {'reader_100': 31, 'bad': 'x'},
        'worlds': {'materie': 120, 'energie': 80.0},
      });
      expect(s.total, 420);
      expect(s.achievements, ['first_read', 'reader_25']);
      expect(s.progress, {'reader_100': 31});
      expect(s.worlds, {'materie': 120, 'energie': 80});
    });

    test('an old server answer without worlds still works', () {
      final s = PointsSnapshot.fromJson({'total': 5, 'achievements': []});
      expect(s.total, 5);
      expect(s.worlds, isEmpty);
      expect(s.progress, isEmpty);
    });
  });

  group('Deine Zahlen', () {
    test('kinds of point events get plain names', () {
      expect(statsKind('visit').label, 'Besuche dieser Welt');
      expect(statsKind('search').label, 'Recherchen');
      expect(statsKind('materie').label, 'Lernen und Werkzeuge');
      expect(statsKind('irgendwas').label, 'Weiteres Mitmachen');
    });

    test('kinds with the same name are added up, biggest first', () {
      final g =
          groupKinds({'visit': 3, 'materie': 2, 'energie': 4, 'search': 1});
      expect(g.first.key.label, 'Lernen und Werkzeuge');
      expect(g.first.value, 6);
      expect(g.map((e) => e.value).toList(), [6, 3, 1]);
    });
  });

  group('Bestenliste', () {
    test('a row without a place is unplaced and keeps its total', () {
      final e = LeaderboardEntry.fromRow({
        'id': 'u1',
        'name': 'Mitglied AB12',
        'points': 0,
        'total': 900,
        'achievements': 3,
        'place': null,
        'me': true,
      });
      expect(e.unplaced, isTrue);
      expect(e.totalXp, 0);
      expect(e.allTimeXp, 900);
      expect(e.isCurrentUser, isTrue);
    });

    test('the period is said in words', () {
      expect(
          boardPeriodLabel(LeaderboardType.weekly), 'in den letzten 7 Tagen');
      expect(boardPeriodLabel(LeaderboardType.allTime), 'insgesamt');
    });

    test('lists of different worlds do not share a cache', () async {
      final s = LeaderboardService();
      final all = [
        LeaderboardEntry(
            userId: 'a',
            username: 'Anna',
            totalXp: 50,
            level: 2,
            achievementCount: 1,
            rank: 1),
      ];
      final materie = [
        LeaderboardEntry(
            userId: 'b',
            username: 'Ben',
            totalXp: 20,
            level: 1,
            achievementCount: 0,
            rank: 1),
      ];
      s.showForTest(LeaderboardType.weekly, all);
      s.showForTest(LeaderboardType.weekly, materie, world: 'materie');
      expect((await s.getLeaderboard(LeaderboardType.weekly)).single.username,
          'Anna');
      expect(
          (await s.getLeaderboard(LeaderboardType.weekly, world: 'materie'))
              .single
              .username,
          'Ben');
    });
  });
}
