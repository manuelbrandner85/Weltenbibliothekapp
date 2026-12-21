// Previews of calls: ringing, talking, a group call, the end, the call log.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/calls/anrufe_screen.dart';
import 'package:weltenbibliothek/screens/calls/call_detail_screen.dart';
import 'package:weltenbibliothek/screens/calls/call_list_parts.dart';
import 'package:weltenbibliothek/screens/calls/call_people_sheet.dart';
import 'package:weltenbibliothek/screens/calls/call_screen.dart';
import 'package:weltenbibliothek/screens/calls/call_sheets.dart';
import 'package:weltenbibliothek/services/calls/call_favourites.dart';
import 'package:weltenbibliothek/services/calls/call_quiet.dart';
import 'package:weltenbibliothek/services/calls/call_reach.dart';
import 'package:weltenbibliothek/services/calls/call_reminders.dart';
import 'package:weltenbibliothek/services/livestream_invite_service.dart';
import 'package:weltenbibliothek/services/calls/call_api.dart';
import 'package:weltenbibliothek/services/calls/call_session.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

CallMember _m(String id, String name, String state) =>
    CallMember(id: id, name: name, avatar: null, state: state);

class _NoServer implements FavouriteStore {
  @override
  Future<void> add(FavouritePerson p) async {}
  @override
  Future<List<FavouritePerson>?> fetch() async => null;
  @override
  Future<void> remove(String personId) async {}
}

class _QuietHere implements QuietStore {
  @override
  Future<DateTime?> fetch() async => null;
  @override
  Future<void> save(DateTime? until) async {}
}

class _People implements LivestreamInviteService {
  @override
  Future<List<InviteUser>> getOnlineUsers({String? excludeUserId}) async =>
      const [
        InviteUser(userId: 'j', username: 'Jonas Albrecht', isOnline: true),
        InviteUser(userId: 'e', username: 'Elif Demir', isOnline: true),
        InviteUser(userId: 'k', username: 'Karim Haddad', isOnline: true),
        InviteUser(userId: 'l', username: 'Lena Brandt', isOnline: true),
      ];
  @override
  Future<List<InviteUser>> searchUsers(String query,
          {String? excludeUserId}) async =>
      const [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

CallFavourites _favs() => CallFavourites(store: _NoServer())
  ..seed(const [
    FavouritePerson(id: 'a', name: 'Mira Sonnfeld'),
    FavouritePerson(id: 'j', name: 'Jonas Albrecht'),
    FavouritePerson(id: 'o', name: 'Oma Ruth'),
    FavouritePerson(id: 't', name: 'Theo Kranz'),
  ]);

/// A sheet as it sits over the page.
Widget _overPage(Widget sheet) => Scaffold(
      backgroundColor: const Color(0xFF07050C),
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: CallInk.sheet,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: SafeArea(top: false, child: sheet),
        ),
      ),
    );

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  testWidgets('outgoing ringing', (tester) async {
    await werkstattShot(
        tester,
        'anruf_klingelt',
        const CallStageView(
          data: CallStageData(
              title: 'Mira Sonnfeld',
              status: 'Klingelt …',
              phase: CallPhase.ringing),
        ),
        folder: 'anruf');
  });

  testWidgets('talking', (tester) async {
    await werkstattShot(
        tester,
        'anruf_gespraech',
        const CallStageView(
          data: CallStageData(
              title: 'Mira Sonnfeld',
              status: '04:37',
              phase: CallPhase.talking,
              micOn: false,
              speakerOn: true),
        ),
        folder: 'anruf');
  });

  testWidgets('group call with one ringing', (tester) async {
    await werkstattShot(
        tester,
        'anruf_gruppe',
        const CallStageView(
          data: CallStageData(
            title: 'Mira, Jonas und 1 weitere',
            status: '12:05',
            phase: CallPhase.talking,
            tiles: [
              CallTileData(name: 'Mira Sonnfeld', speaking: true),
              CallTileData(name: 'Jonas Albrecht'),
              CallTileData(name: 'Elif', note: 'Klingelt …'),
            ],
          ),
        ),
        folder: 'anruf');
  });

  testWidgets('ended busy', (tester) async {
    await werkstattShot(
        tester,
        'anruf_besetzt',
        const CallStageView(
          data: CallStageData(
              title: 'Jonas Albrecht',
              status: 'Besetzt – Jonas Albrecht telefoniert gerade.',
              phase: CallPhase.ended),
        ),
        folder: 'anruf');
  });

  testWidgets('call log', (tester) async {
    final now = DateTime(2026, 12, 20, 15, 0);
    final reminders = CallReminders(scheduler: null, clock: () => now)
      ..seed([
        CallReminder(
            id: CallReminders.firstId,
            personId: 'k',
            name: 'Karim Haddad',
            avatar: null,
            video: false,
            at: DateTime(2026, 12, 20, 15, 40),
            notifies: true),
      ]);
    await werkstattShot(
        tester,
        'anrufe_liste',
        AnrufeScreen(
          now: now,
          favourites: _favs(),
          reminders: reminders,
          quiet: CallQuiet(store: _QuietHere())
            ..until.value = DateTime(2026, 12, 21, 8),
          initial: [
            CallLogEntry(
                id: '1',
                video: false,
                outgoing: false,
                myState: 'missed',
                seconds: 0,
                when: DateTime(2026, 12, 20, 14, 48),
                others: [_m('a', 'Mira Sonnfeld', 'calling')]),
            CallLogEntry(
                id: '1b',
                video: false,
                outgoing: false,
                myState: 'missed',
                seconds: 0,
                when: DateTime(2026, 12, 20, 14, 31),
                others: [_m('a', 'Mira Sonnfeld', 'calling')]),
            CallLogEntry(
                id: '2',
                video: true,
                outgoing: true,
                myState: 'left',
                seconds: 754,
                when: DateTime(2026, 12, 20, 11, 5),
                others: [
                  _m('b', 'Jonas Albrecht', 'left'),
                  _m('c', 'Elif', 'left')
                ]),
            CallLogEntry(
                id: '2b',
                video: false,
                outgoing: false,
                myState: 'missed',
                seconds: 0,
                when: DateTime(2026, 12, 20, 9, 12),
                others: [_m('k', 'Karim Haddad', 'calling')]),
            CallLogEntry(
                id: '3',
                video: false,
                outgoing: true,
                myState: 'left',
                seconds: 0,
                when: DateTime(2026, 12, 19, 18, 40),
                others: [_m('b', 'Jonas Albrecht', 'busy')]),
            CallLogEntry(
                id: '3b',
                video: false,
                outgoing: false,
                myState: 'left',
                seconds: 412,
                when: DateTime(2026, 12, 19, 8, 2),
                others: [_m('o', 'Oma Ruth', 'left')]),
            CallLogEntry(
                id: '4',
                video: false,
                outgoing: false,
                myState: 'left',
                seconds: 1932,
                when: DateTime(2026, 12, 16, 20, 15),
                others: [_m('a', 'Mira Sonnfeld', 'left')]),
          ],
        ),
        height: 3600,
        folder: 'anruf');
  });

  testWidgets('one person and the quiet sheet', (tester) async {
    final now = DateTime(2026, 12, 20, 15, 0);
    CallLogEntry call(String id, DateTime when, int seconds,
            {bool out = false, bool video = false, String my = 'left'}) =>
        CallLogEntry(
            id: id,
            video: video,
            outgoing: out,
            myState: my,
            seconds: seconds,
            when: when,
            others: [_m('a', 'Mira Sonnfeld', 'left')]);
    await werkstattShot(
        tester,
        'anrufe_person',
        CallDetailScreen(
          now: now,
          favourites: _favs(),
          onFavourite: (_) {},
          calls: [
            call('1', DateTime(2026, 12, 20, 14, 48), 0, my: 'missed'),
            call('2', DateTime(2026, 12, 19, 20, 5), 2412, out: true),
            call('3', DateTime(2026, 12, 16, 20, 15), 1932, video: true),
          ],
        ),
        folder: 'anruf');
    await werkstattShot(
        tester, 'anrufe_ruhe', _overPage(QuietChoiceSheet(now: now)),
        folder: 'anruf');
  });

  testWidgets('reminder choice', (tester) async {
    await werkstattShot(
        tester,
        'anruf_erinnerung_wahl',
        _overPage(ReminderChoiceSheet(
            name: 'Mira Sonnfeld', now: DateTime(2026, 12, 20, 15, 0))),
        folder: 'anruf');
  });

  testWidgets('people picker with favourites', (tester) async {
    await werkstattShot(
        tester,
        'anruf_personen_favoriten',
        _overPage(CallPeopleSheet(
          title: 'Anrufen',
          exclude: const {},
          multiple: true,
          people: _People(),
          favourites: _favs(),
        )),
        folder: 'anruf');
  });

  testWidgets('reach: Nicht stoeren', (tester) async {
    await werkstattShot(
        tester,
        'anruf_erreichbar_ruhe',
        _overPage(const ReachSheet(
            kind: ReachKind.dnd,
            person: CallMember(
                id: 'a', name: 'Mira Sonnfeld', avatar: null, state: 'ringing'))),
        folder: 'anruf');
  });

  testWidgets('reach: im Live', (tester) async {
    await werkstattShot(
        tester,
        'anruf_erreichbar_live',
        _overPage(const ReachSheet(
            kind: ReachKind.live,
            person: CallMember(
                id: 'j', name: 'Jonas Albrecht', avatar: null, state: 'ringing'))),
        folder: 'anruf');
  });
}
