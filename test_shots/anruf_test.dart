// Previews of calls: ringing, talking, a group call, the end, the call log.
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/calls/anrufe_screen.dart';
import 'package:weltenbibliothek/screens/calls/call_screen.dart';
import 'package:weltenbibliothek/services/calls/call_api.dart';
import 'package:weltenbibliothek/services/calls/call_session.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

CallMember _m(String id, String name, String state) =>
    CallMember(id: id, name: name, avatar: null, state: state);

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
    final now = DateTime.now();
    await werkstattShot(
        tester,
        'anrufe_liste',
        AnrufeScreen(initial: [
          CallLogEntry(
              id: '1',
              video: false,
              outgoing: false,
              myState: 'missed',
              seconds: 0,
              when: now.subtract(const Duration(minutes: 12)),
              others: [_m('a', 'Mira Sonnfeld', 'calling')]),
          CallLogEntry(
              id: '2',
              video: true,
              outgoing: true,
              myState: 'left',
              seconds: 754,
              when: now.subtract(const Duration(hours: 3)),
              others: [_m('b', 'Jonas Albrecht', 'left'), _m('c', 'Elif', 'left')]),
          CallLogEntry(
              id: '3',
              video: false,
              outgoing: true,
              myState: 'left',
              seconds: 0,
              when: now.subtract(const Duration(days: 1, hours: 2)),
              others: [_m('b', 'Jonas Albrecht', 'busy')]),
          CallLogEntry(
              id: '4',
              video: false,
              outgoing: false,
              myState: 'left',
              seconds: 1932,
              when: now.subtract(const Duration(days: 4)),
              others: [_m('a', 'Mira Sonnfeld', 'left')]),
        ]),
        folder: 'anruf');
  });
}
