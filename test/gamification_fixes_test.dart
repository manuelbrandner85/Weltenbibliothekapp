import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/daily_challenges_service.dart';
import 'package:weltenbibliothek/services/portal_spiel_lohn.dart';
import 'package:weltenbibliothek/services/streak_tracking_service.dart';
import 'package:weltenbibliothek/utils/calendar_days.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('calendar days', () {
    test('late evening to next morning is one day', () {
      expect(
          calendarDaysBetween(
              DateTime(2026, 12, 18, 23, 30), DateTime(2026, 12, 19, 8)),
          1);
    });

    test('a daylight-saving switch does not lose a day', () {
      expect(
          calendarDaysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 29)), 1);
      expect(
          calendarDaysBetween(DateTime(2026, 10, 24), DateTime(2026, 10, 26)),
          2);
    });

    test('run counts from today', () {
      final today = DateTime(2026, 12, 19, 10);
      expect(
          runOfDays([
            DateTime(2026, 12, 19, 9),
            DateTime(2026, 12, 18, 22),
            DateTime(2026, 12, 17, 7),
            DateTime(2026, 12, 15),
          ], today),
          3);
    });

    test('run still counts when nothing was written today yet', () {
      final today = DateTime(2026, 12, 19, 10);
      expect(
          runOfDays(
              [DateTime(2026, 12, 18, 23), DateTime(2026, 12, 17)], today),
          2);
    });

    test('run is over after a day without entry', () {
      final today = DateTime(2026, 12, 19);
      expect(runOfDays([DateTime(2026, 12, 17)], today), 0);
      expect(runOfDays(const [], today), 0);
    });

    test('several entries on one day count once', () {
      final today = DateTime(2026, 12, 19, 20);
      expect(
          runOfDays([
            DateTime(2026, 12, 19, 8),
            DateTime(2026, 12, 19, 12),
            DateTime(2026, 12, 19, 19),
          ], today),
          1);
    });
  });

  group('streak steps', () {
    final today = DateTime(2026, 12, 19, 9);

    test('first lesson starts the run', () {
      final s =
          advanceStreak(current: 0, lastDay: null, today: today, freezes: 0);
      expect(s.days, 1);
      expect(s.changed, isTrue);
    });

    test('second lesson on the same day changes nothing', () {
      final s = advanceStreak(
          current: 4,
          lastDay: DateTime(2026, 12, 19, 7),
          today: today,
          freezes: 0);
      expect(s.days, 4);
      expect(s.changed, isFalse);
    });

    test('lesson the next day adds one, even under 24 hours later', () {
      final s = advanceStreak(
          current: 4,
          lastDay: DateTime(2026, 12, 18, 23),
          today: today,
          freezes: 0);
      expect(s.days, 5);
    });

    test('one missed day uses a freeze', () {
      final s = advanceStreak(
          current: 4,
          lastDay: DateTime(2026, 12, 17),
          today: today,
          freezes: 1);
      expect(s.days, 5);
      expect(s.freezes, 0);
    });

    test('two missed days start again', () {
      final s = advanceStreak(
          current: 9,
          lastDay: DateTime(2026, 12, 16),
          today: today,
          freezes: 1);
      expect(s.days, 1);
    });

    test('shown run drops to 0 once a day passed without lesson', () {
      expect(
          liveStreak(
              days: 5,
              lastDay: DateTime(2026, 12, 18),
              today: today,
              freezes: 0),
          5);
      expect(
          liveStreak(
              days: 5,
              lastDay: DateTime(2026, 12, 17),
              today: today,
              freezes: 0),
          0);
      expect(
          liveStreak(
              days: 5,
              lastDay: DateTime(2026, 12, 17),
              today: today,
              freezes: 1),
          5);
    });
  });

  group('daily challenges', () {
    final service = DailyChallengesService();
    var now = DateTime(2026, 12, 19, 10);

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      now = DateTime(2026, 12, 19, 10);
      DailyChallengesService.clock = () => now;
      service.resetForTest();
    });

    tearDown(() => DailyChallengesService.clock = DateTime.now);

    int progress(ChallengeCategory c) =>
        service.getChallengeByCategory(c)!.currentProgress;

    test('progress is saved after every step, not only when done', () async {
      await service.incrementProgress(ChallengeCategory.read,
          distinctKey: 'a1');
      await service.incrementProgress(ChallengeCategory.community);
      expect(progress(ChallengeCategory.read), 1);

      // Like a restart of the app.
      service.resetForTest();
      await service.ready();
      expect(progress(ChallengeCategory.read), 1);
      expect(progress(ChallengeCategory.community), 1);
    });

    test('the same article counts once per day', () async {
      await service.incrementProgress(ChallengeCategory.read,
          distinctKey: 'a1');
      await service.incrementProgress(ChallengeCategory.read,
          distinctKey: 'a1');
      await service.incrementProgress(ChallengeCategory.read,
          distinctKey: 'a2');
      expect(progress(ChallengeCategory.read), 2);
    });

    test('three articles complete the reading challenge', () async {
      for (final id in ['a', 'b', 'c', 'd']) {
        await service.incrementProgress(ChallengeCategory.read,
            distinctKey: id);
      }
      final c = service.getChallengeByCategory(ChallengeCategory.read)!;
      expect(c.isCompleted, isTrue);
      expect(c.currentProgress, c.targetValue);
      expect(service.completedToday, 1);
    });

    test('app start completes "Jeden Tag da" once', () async {
      await service.init();
      await service.init();
      expect(
          service.getChallengeByCategory(ChallengeCategory.streak)!.isCompleted,
          isTrue);
      expect(service.completedToday, 1);
    });

    test('a new day brings fresh challenges', () async {
      await service.incrementProgress(ChallengeCategory.community);
      now = DateTime(2026, 12, 20, 0, 5);
      await service.incrementProgress(ChallengeCategory.search);
      expect(progress(ChallengeCategory.community), 0);
      expect(progress(ChallengeCategory.search), 1);
      expect(service.completedToday, 0);
    });

    test('screens hear about changes', () async {
      var heard = 0;
      void listener() => heard++;
      service.changes.addListener(listener);
      await service.incrementProgress(ChallengeCategory.search);
      service.changes.removeListener(listener);
      expect(heard, greaterThan(0));
    });
  });

  group('tool points', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('once per tool and day', () async {
      final day = DateTime(2026, 12, 19, 9);
      expect(
          await StreakTrackingService.claimToolPointsToday('tarot', now: day),
          isTrue);
      expect(
          await StreakTrackingService.claimToolPointsToday('tarot', now: day),
          isFalse);
      expect(
          await StreakTrackingService.claimToolPointsToday('crystal', now: day),
          isTrue);
      expect(
          await StreakTrackingService.claimToolPointsToday('tarot',
              now: DateTime(2026, 12, 20, 9)),
          isTrue);
    });
  });

  group('portal game points', () {
    final sent = <String, int>{};

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      sent.clear();
      PortalSpielLohn.senden = (ref, points) async => sent[ref] = points;
    });

    test('points grow with the wave, with a cap', () {
      expect(PortalSpielLohn.punkteFuer(score: 30, wave: 3), 0);
      expect(PortalSpielLohn.punkteFuer(score: 120, wave: 1), 2);
      expect(PortalSpielLohn.punkteFuer(score: 900, wave: 3), 6);
      expect(PortalSpielLohn.punkteFuer(score: 99999, wave: 40),
          PortalSpielLohn.maxProRunde);
    });

    test('only a few rounds a day earn points', () async {
      final day = DateTime(2026, 12, 19, 18);
      for (var i = 0; i < 5; i++) {
        await PortalSpielLohn.belohne(score: 500, wave: 3, now: day);
      }
      expect(sent.length, PortalSpielLohn.rundenProTag);
      expect(sent.keys, contains('portal_spiel_1'));
      expect(await PortalSpielLohn.rundenHeute(now: day),
          PortalSpielLohn.rundenProTag);
      expect(await PortalSpielLohn.belohne(score: 500, wave: 3, now: day), 0);

      final next = DateTime(2026, 12, 20, 8);
      expect(await PortalSpielLohn.belohne(score: 500, wave: 3, now: next), 6);
    });

    test('a short round earns nothing and uses no round', () async {
      final day = DateTime(2026, 12, 19, 18);
      expect(await PortalSpielLohn.belohne(score: 10, wave: 1, now: day), 0);
      expect(await PortalSpielLohn.rundenHeute(now: day), 0);
      expect(sent, isEmpty);
    });
  });
}
