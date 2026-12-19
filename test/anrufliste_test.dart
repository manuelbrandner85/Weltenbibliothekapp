// Call list upgrade: day groups, missed counts, callback reminders,
// favourites with an offline queue, the reachability decision.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/calls/call_api.dart';
import 'package:weltenbibliothek/services/calls/call_favourites.dart';
import 'package:weltenbibliothek/services/calls/call_log_groups.dart';
import 'package:weltenbibliothek/services/calls/call_reach.dart';
import 'package:weltenbibliothek/services/calls/call_reminders.dart';

CallMember _m(String id, String name) =>
    CallMember(id: id, name: name, avatar: null, state: 'left');

CallLogEntry _e(String id, DateTime when,
        {bool outgoing = false,
        String state = 'left',
        int seconds = 60,
        List<CallMember>? others,
        bool video = false}) =>
    CallLogEntry(
        id: id,
        video: video,
        outgoing: outgoing,
        myState: state,
        seconds: seconds,
        when: when,
        others: others ?? [_m('a', 'Mira Sonnfeld')]);

class _FakeScheduler implements ReminderScheduler {
  final Map<int, DateTime> planned = {};
  bool allow = true;
  @override
  Future<bool> schedule(
      {required int id,
      required String title,
      required String body,
      required DateTime when}) async {
    if (!allow) return false;
    planned[id] = when;
    return true;
  }

  @override
  Future<void> cancel(int id) async => planned.remove(id);
}

class _FakeStore implements FavouriteStore {
  final Map<String, FavouritePerson> rows = {};
  bool online = true;
  @override
  Future<void> add(FavouritePerson p) async {
    if (!online) throw StateError('offline');
    rows[p.id] = p;
  }

  @override
  Future<List<FavouritePerson>?> fetch() async {
    if (!online) throw StateError('offline');
    return rows.values.toList();
  }

  @override
  Future<void> remove(String personId) async {
    if (!online) throw StateError('offline');
    rows.remove(personId);
  }
}

void main() {
  final now = DateTime(2026, 12, 20, 15, 0); // a Sunday

  group('day groups', () {
    test('labels read like a phone', () {
      expect(callDayLabel(DateTime(2026, 12, 20, 8), now), 'Heute');
      expect(callDayLabel(DateTime(2026, 12, 19, 23), now), 'Gestern');
      expect(callDayLabel(DateTime(2026, 12, 16, 10), now), 'Mittwoch');
      expect(callDayLabel(DateTime(2026, 12, 13, 10), now), '13. Dezember');
      expect(callDayLabel(DateTime(2025, 3, 2), now), '2. März 2025');
    });

    test('newest first, by day, alike calls in a row merged', () {
      final list = [
        _e('old', DateTime(2026, 12, 19, 9), outgoing: true),
        _e('m1', DateTime(2026, 12, 20, 14, 50), state: 'missed', seconds: 0),
        _e('m2', DateTime(2026, 12, 20, 14, 40), state: 'missed', seconds: 0),
        _e('talk', DateTime(2026, 12, 20, 10),
            others: [_m('b', 'Jonas'), _m('c', 'Elif')]),
        _e('m3', DateTime(2026, 12, 20, 9), state: 'missed', seconds: 0),
      ];
      final days = groupCallLog(list, now);
      expect(days.map((d) => d.label), ['Heute', 'Gestern']);
      final today = days.first.rows;
      expect(today.map((r) => r.ids), [
        ['m1', 'm2'],
        ['talk'],
        ['m3'],
      ]);
      expect(today.first.count, 2);
      expect(days.last.rows.single.ids, ['old']);
    });

    test('the same people in another order count as the same', () {
      final a = _e('1', now, others: [_m('b', 'Jonas'), _m('c', 'Elif')]);
      final b = _e('2', now.subtract(const Duration(minutes: 5)),
          others: [_m('c', 'Elif'), _m('b', 'Jonas')]);
      expect(groupCallLog([a, b], now).single.rows.single.count, 2);
    });

    test('a missed call stays open until the person was called back', () {
      final missed = _e('m', now.subtract(const Duration(hours: 2)),
          state: 'missed', seconds: 0);
      final other = _e('x', now, outgoing: true, others: [_m('b', 'Jonas')]);
      expect(openMissedCount([missed, other]), 1);
      final back = _e('back', now.subtract(const Duration(hours: 1)),
          outgoing: true, seconds: 0);
      expect(missedIsOpen(missed, [missed, back]), isFalse);
      // An earlier call does not settle a later missed one.
      final before =
          _e('before', now.subtract(const Duration(hours: 3)), outgoing: true);
      expect(missedIsOpen(missed, [missed, before]), isTrue);
    });

    test('titles name up to two people', () {
      expect(callTitle(_e('1', now)), 'Mira Sonnfeld');
      expect(
          callTitle(_e('1', now, others: [
            _m('a', 'Mira'),
            _m('b', 'Jonas'),
            _m('c', 'Elif'),
            _m('d', 'Ben'),
          ])),
          'Mira, Jonas und 2 weitere');
    });
  });

  group('callback reminders', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('plans a notification and cancels it when called back', () async {
      final s = _FakeScheduler();
      final r = CallReminders(scheduler: s, clock: () => now);
      final rem =
          await r.remind(_m('a', 'Mira Sonnfeld'), ReminderDelay.tenMinutes);
      expect(rem.at, now.add(const Duration(minutes: 10)));
      expect(s.planned[rem.id], rem.at);
      expect(
          rem.id,
          inInclusiveRange(CallReminders.firstId,
              CallReminders.firstId + CallReminders.slots - 1));
      expect(r.of('a'), isNotNull);

      await r.doneWith(['a']);
      expect(s.planned, isEmpty);
      expect(r.list.value, isEmpty);
    });

    test('one reminder per person: a new time replaces the old one', () async {
      final s = _FakeScheduler();
      final r = CallReminders(scheduler: s, clock: () => now);
      await r.remind(_m('a', 'Mira'), ReminderDelay.tenMinutes);
      final second = await r.remind(_m('a', 'Mira'), ReminderDelay.oneHour);
      expect(r.list.value.single.id, second.id);
      expect(s.planned.keys, [second.id]);
    });

    test('survives a restart and drops reminders older than a day', () async {
      final s = _FakeScheduler();
      await CallReminders(scheduler: s, clock: () => now)
          .remind(_m('a', 'Mira'), ReminderDelay.oneHour);
      final again = CallReminders(scheduler: s, clock: () => now);
      await again.load();
      expect(again.list.value.single.personId, 'a');
      final later = CallReminders(
          scheduler: s, clock: () => now.add(const Duration(hours: 30)));
      await later.load();
      expect(later.list.value, isEmpty);
    });

    test('without notification permission it still waits in the list',
        () async {
      final s = _FakeScheduler()..allow = false;
      final r = CallReminders(scheduler: s, clock: () => now);
      final rem = await r.remind(_m('a', 'Mira'), ReminderDelay.tenMinutes);
      expect(rem.notifies, isFalse);
      expect(r.list.value, hasLength(1));
      await r.cancel(rem);
      expect(r.list.value, isEmpty);
    });

    test('times read short', () {
      expect(reminderTime(DateTime(2026, 12, 20, 15, 10), now), '15:10');
      expect(reminderTime(DateTime(2026, 12, 21, 0, 5), now), 'morgen 00:05');
    });
  });

  group('favourites', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('star and unstar go to the server', () async {
      final store = _FakeStore();
      final f = CallFavourites(store: store);
      expect(
          await f.toggle(const FavouritePerson(id: 'a', name: 'Mira')), isTrue);
      expect(store.rows.keys, ['a']);
      expect(f.isFavourite('a'), isTrue);
      expect(await f.toggle(const FavouritePerson(id: 'a', name: 'Mira')),
          isFalse);
      expect(store.rows, isEmpty);
    });

    test('offline changes wait and go out on the next refresh', () async {
      final store = _FakeStore()..online = false;
      final f = CallFavourites(store: store);
      await f.toggle(const FavouritePerson(id: 'a', name: 'Mira'));
      expect(f.isFavourite('a'), isTrue);
      expect(f.pendingCount, 1);

      // A restart offline keeps both the list and the queue.
      final again = CallFavourites(store: store);
      await again.refresh();
      expect(again.isFavourite('a'), isTrue);
      expect(again.pendingCount, 1);

      store.online = true;
      await again.refresh();
      expect(again.pendingCount, 0);
      expect(store.rows.keys, ['a']);
    });

    test('the server list wins once it is reachable', () async {
      final store = _FakeStore()
        ..rows['b'] = const FavouritePerson(id: 'b', name: 'Jonas');
      final f = CallFavourites(store: store);
      await f.refresh();
      expect(f.people.value.map((p) => p.id), ['b']);
    });

    test('at most 60', () async {
      final f = CallFavourites(store: _FakeStore());
      f.seed([
        for (var i = 0; i < CallFavourites.max; i++)
          FavouritePerson(id: 'p$i', name: 'P$i'),
      ]);
      expect(() => f.toggle(const FavouritePerson(id: 'x', name: 'X')),
          throwsA(isA<CallError>()));
    });
  });

  group('reachability', () {
    test('states from the server', () {
      expect(reachKindOf('dnd'), ReachKind.dnd);
      expect(reachKindOf('live'), ReachKind.live);
      expect(reachKindOf('free'), ReachKind.free);
      expect(reachKindOf('nonsense'), ReachKind.free);
    });

    test('only a call to one person is checked, only busy states ask', () {
      expect(shouldCheckReach([_m('a', 'Mira')]), isTrue);
      expect(shouldCheckReach([_m('a', 'Mira'), _m('b', 'Jonas')]), isFalse);
      expect(shouldCheckReach([_m('', 'Mira')]), isFalse);
      expect(mustAskBeforeCalling(ReachKind.free), isFalse);
      expect(mustAskBeforeCalling(ReachKind.dnd), isTrue);
      expect(mustAskBeforeCalling(ReachKind.live), isTrue);
    });

    test('calm titles with the first name', () {
      expect(reachTitle(ReachKind.dnd, 'Mira Sonnfeld'),
          'Mira hat gerade Nicht stören an');
      expect(reachTitle(ReachKind.live, 'Jonas Albrecht'),
          'Jonas ist gerade im Live');
    });
  });
}
