// The friends area in one place: missed calls in the list of chats, the
// number of new missed calls, one search for everything and the record of
// accepted friendships.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/calls/call_api.dart';
import 'package:weltenbibliothek/services/chat/freunde_zaehler.dart';
import 'package:weltenbibliothek/services/chat/friend_service.dart';

CallMember _m(String id, String name) =>
    CallMember(id: id, name: name, avatar: null, state: 'left');

CallLogEntry _call(String id, DateTime when, String who,
        {bool missed = false, bool out = false, int seconds = 0}) =>
    CallLogEntry(
        id: id,
        video: false,
        outgoing: out,
        myState: missed ? 'missed' : 'left',
        seconds: seconds,
        when: when,
        others: [_m(who, 'Person $who')]);

DirectChat _chat(String id, String who, DateTime at, {String text = 'Hallo'}) =>
    DirectChat.fromJson({
      'id': id,
      'kind': 'direct',
      'other': {'id': who, 'name': 'Person $who', 'state': 'friend'},
      'members': const <Object>[],
      'receipts': const <Object>[],
      'last': {
        'text': text,
        'type': 'text',
        'at': at.toUtc().toIso8601String()
      },
      'unread': 0,
    });

FriendPerson _p(String id, String name, {String state = 'friend'}) =>
    FriendPerson(id: id, name: name, state: state);

void main() {
  final day = DateTime(2026, 12, 22);

  group('chats with missed calls', () {
    test('an open missed call stands between the chats by time', () {
      final rows = chatsWithMissedCalls([
        _chat('c1', 'a', day.add(const Duration(hours: 15))),
        _chat('c2', 'b', day.add(const Duration(hours: 9))),
      ], [
        _call('x', day.add(const Duration(hours: 12)), 'k', missed: true),
      ]);
      expect(rows.map((r) => r.chat?.id ?? r.call!.id), ['c1', 'x', 'c2']);
    });

    test('a call back closes the missed call', () {
      final rows = chatsWithMissedCalls(const [], [
        _call('x', day.add(const Duration(hours: 10)), 'k', missed: true),
        _call('y', day.add(const Duration(hours: 11)), 'k',
            out: true, seconds: 30),
      ]);
      expect(rows, isEmpty);
    });

    test('a newer message of the same person hides the missed call', () {
      final rows = chatsWithMissedCalls([
        _chat('c1', 'k', day.add(const Duration(hours: 14))),
      ], [
        _call('x', day.add(const Duration(hours: 10)), 'k', missed: true),
      ]);
      expect(rows.length, 1);
      expect(rows.single.chat?.id, 'c1');
    });

    test('two missed calls of one person make one line', () {
      final rows = chatsWithMissedCalls(const [], [
        _call('x', day.add(const Duration(hours: 10)), 'k', missed: true),
        _call('y', day.add(const Duration(hours: 12)), 'k', missed: true),
      ]);
      expect(rows.map((r) => r.call!.id), ['y']);
    });
  });

  test('missed calls are counted after the last look only', () {
    final calls = [
      _call('1', day.add(const Duration(hours: 8)), 'a', missed: true),
      _call('2', day.add(const Duration(hours: 13)), 'b', missed: true),
      _call('3', day.add(const Duration(hours: 14)), 'c'),
    ];
    expect(missedSince(calls, day), 2);
    expect(missedSince(calls, day.add(const Duration(hours: 12))), 1);
    expect(missedSince(calls, day.add(const Duration(hours: 15))), 0);
  });

  test('the missed-call number is kept and cleared', () async {
    SharedPreferences.setMockInitialValues({});
    final badge = CallMissedBadge();
    final calls = [
      _call('1', DateTime.now().add(const Duration(minutes: 1)), 'a',
          missed: true),
    ];
    await badge.update(calls);
    expect(badge.count.value, 1);
    await badge.markSeen(DateTime.now().add(const Duration(minutes: 2)));
    expect(badge.count.value, 0);
    await badge.update(calls);
    expect(badge.count.value, 0);
  });

  test('one search finds friends, chats and calls', () {
    final r = searchFriends(
      'mir',
      [_p('a', 'Mira Sonnfeld'), _p('j', 'Jonas Albrecht')],
      [
        _chat('c1', 'a', day, text: 'Bis morgen'),
        _chat('c2', 'j', day, text: 'Frag Miriam'),
      ],
      [
        _call('1', day, 'a'),
        _call('2', day.add(const Duration(hours: 1)), 'a'),
      ]
          .map((e) => CallLogEntry(
              id: e.id,
              video: false,
              outgoing: false,
              myState: 'left',
              seconds: 10,
              when: e.when,
              others: [_m('a', 'Mira Sonnfeld')]))
          .toList(),
    );
    expect(r.friends.map((f) => f.id), ['a']);
    expect(r.chats.map((c) => c.id), ['c2']);
    expect(r.calls.length, 1, reason: 'one line per person');
    expect(searchFriends('  ', const [], const [], const []).isEmpty, isTrue);
  });

  group('accepted friendships', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('my request that became a friendship is noted once', () async {
      final log = FriendAcceptLog();
      await log
          .compare(FriendLists(outgoing: [_p('l', 'Lena', state: 'asked')]));
      expect(log.list.value, isEmpty);
      await log.compare(FriendLists(friends: [_p('l', 'Lena')]));
      expect(log.list.value.single.name, 'Lena');
      expect(log.list.value.single.byMe, isFalse);
      await log.compare(FriendLists(friends: [_p('l', 'Lena')]));
      expect(log.list.value.length, 1);
    });

    test('what I accept comes first and survives a restart', () async {
      final log = FriendAcceptLog();
      await log.accepted(_p('k', 'Karim'), DateTime(2026, 12, 22, 9));
      await log.accepted(_p('m', 'Mira'), DateTime(2026, 12, 22, 10));
      expect(log.list.value.map((a) => a.id), ['m', 'k']);
      final again = FriendAcceptLog();
      await again.load();
      expect(again.list.value.map((a) => a.id), ['m', 'k']);
      expect(again.list.value.first.byMe, isTrue);
    });

    test('another account on the phone sees nothing of the first',
        () async {
      var who = 'anna';
      final log = FriendAcceptLog(account: () => who);
      await log.accepted(_p('k', 'Karim'));
      expect(log.list.value.length, 1);
      who = 'bernd';
      await log.load();
      expect(log.list.value, isEmpty);
      who = 'anna';
      await log.load();
      expect(log.list.value.single.name, 'Karim');
      await log.clear('anna');
      await log.load();
      expect(log.list.value, isEmpty);
    });

    test('only the newest are kept', () async {
      final log = FriendAcceptLog(keep: 3);
      for (var i = 0; i < 5; i++) {
        await log.accepted(_p('$i', 'P$i'));
      }
      expect(log.list.value.map((a) => a.id), ['4', '3', '2']);
    });
  });
}
