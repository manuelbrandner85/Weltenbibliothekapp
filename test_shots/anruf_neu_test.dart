// Previews of the new call screens: speaking ring, video with the own
// picture, ringing with "Mit Nachricht ablehnen", hold, the muted hint, weak
// network, the summary question and the summary after the call.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/calls/call_screen.dart';
import 'package:weltenbibliothek/screens/calls/call_summary_sheet.dart';
import 'package:weltenbibliothek/screens/calls/incoming_call_screen.dart';
import 'package:weltenbibliothek/services/calls/call_extras.dart';
import 'package:weltenbibliothek/services/calls/call_extras_controller.dart';
import 'package:weltenbibliothek/services/calls/call_session.dart';
import 'package:weltenbibliothek/services/calls/in_app_ringing.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _mira = 'assets/images/avatars3d/avatar_materie_07.webp';
const _ben = 'assets/images/avatars3d/avatar_energie_03.webp';

CallStageData _talk({
  double level = 0,
  bool micOn = true,
  bool onHold = false,
  bool peerOnHold = false,
  CallNotice notice = CallNotice.none,
  SummaryConsentState summary = SummaryConsentState.off,
  int bars = 3,
}) =>
    CallStageData(
      title: 'Mira Sonnfeld',
      avatar: _mira,
      status: '04:37',
      phase: CallPhase.talking,
      micOn: micOn,
      level: level,
      onHold: onHold,
      peerOnHold: peerOnHold,
      notice: notice,
      summary: summary,
      summaryPossible: true,
      netBars: bars,
    );

final _incoming = IncomingCall(
  callId: 'c1',
  callerId: '',
  callerName: 'Mira Sonnfeld',
  callerAvatar: null,
  ringUntil: DateTime(2030),
);

void _no() {}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  testWidgets('voice call, the other person speaks', (tester) async {
    await werkstattShot(tester, 'neu_sprechen',
        CallStageView(
            onHangUp: _no,
            onMic: _no,
            onSpeaker: _no,
            onCamera: _no,
            onAdd: _no,
            onHold: _no,
            onSummary: _no,
            onAcceptSummary: _no,
            onDeclineSummary: _no,
            onUnmuteHint: _no,
            onVideoBack: _no,
            onDismissNotice: _no,
            data: _talk(level: 0.32)),
        folder: 'anruf');
  });

  testWidgets('video call with the own picture in the corner', (tester) async {
    await werkstattShot(
        tester,
        'neu_video',
        CallStageView(onHangUp: _no, onMic: _no, onSpeaker: _no, onCamera: _no, onAdd: _no, onHold: _no, onSummary: _no, onAcceptSummary: _no, onDeclineSummary: _no, onUnmuteHint: _no, onVideoBack: _no, onDismissNotice: _no, 
          data: const CallStageData(
            title: 'Mira Sonnfeld',
            status: '12:05',
            phase: CallPhase.talking,
            video: true,
            cameraOn: true,
            speakerOn: true,
            netBars: 2,
            localVideoStandIn: _ben,
            tiles: [CallTileData(name: 'Mira Sonnfeld', videoStandIn: _mira)],
          ),
        ),
        folder: 'anruf');
  });

  testWidgets('ringing inside the app', (tester) async {
    await werkstattShot(
        tester, 'neu_klingelt', IncomingCallView(
                call: _incoming, onAccept: _no, onDecline: _no, onMessage: _no),
        folder: 'anruf');
  });

  testWidgets('decline with a message', (tester) async {
    await werkstattShot(
        tester,
        'neu_nachricht',
        Stack(
          children: [
            IncomingCallView(
                call: _incoming, onAccept: _no, onDecline: _no, onMessage: _no),
            const ModalBarrier(color: Color(0x8C000000), dismissible: false),
            Align(
              alignment: Alignment.bottomCenter,
              child: Material(
                color: const Color(0xFF17121F),
                shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24))),
                child: QuickReplySheet(
                    callerName: 'Mira Sonnfeld', onPick: (_) {}),
              ),
            ),
          ],
        ),
        folder: 'anruf');
  });

  testWidgets('on hold', (tester) async {
    await werkstattShot(
        tester, 'neu_halten', CallStageView(
            onHangUp: _no,
            onMic: _no,
            onSpeaker: _no,
            onCamera: _no,
            onAdd: _no,
            onHold: _no,
            onSummary: _no,
            onAcceptSummary: _no,
            onDeclineSummary: _no,
            onUnmuteHint: _no,
            onVideoBack: _no,
            onDismissNotice: _no,
            data: _talk(onHold: true, micOn: false)),
        folder: 'anruf');
  });

  testWidgets('held by the other person', (tester) async {
    await werkstattShot(tester, 'neu_gehalten',
        CallStageView(
            onHangUp: _no,
            onMic: _no,
            onSpeaker: _no,
            onCamera: _no,
            onAdd: _no,
            onHold: _no,
            onSummary: _no,
            onAcceptSummary: _no,
            onDeclineSummary: _no,
            onUnmuteHint: _no,
            onVideoBack: _no,
            onDismissNotice: _no,
            data: _talk(peerOnHold: true)),
        folder: 'anruf');
  });

  testWidgets('speaking while muted', (tester) async {
    await werkstattShot(tester, 'neu_stumm',
        CallStageView(
            onHangUp: _no,
            onMic: _no,
            onSpeaker: _no,
            onCamera: _no,
            onAdd: _no,
            onHold: _no,
            onSummary: _no,
            onAcceptSummary: _no,
            onDeclineSummary: _no,
            onUnmuteHint: _no,
            onVideoBack: _no,
            onDismissNotice: _no,
            data: _talk(micOn: false, notice: CallNotice.muted)),
        folder: 'anruf');
  });

  testWidgets('weak network turned the own video off', (tester) async {
    await werkstattShot(
        tester,
        'neu_netz',
        CallStageView(
            onHangUp: _no,
            onMic: _no,
            onSpeaker: _no,
            onCamera: _no,
            onAdd: _no,
            onHold: _no,
            onSummary: _no,
            onAcceptSummary: _no,
            onDeclineSummary: _no,
            onUnmuteHint: _no,
            onVideoBack: _no,
            onDismissNotice: _no,
            data: _talk(notice: CallNotice.netVideoOff, bars: 1)),
        folder: 'anruf');
  });

  testWidgets('the other person asks for a summary', (tester) async {
    await werkstattShot(
        tester,
        'neu_zustimmung',
        CallStageView(onHangUp: _no, onMic: _no, onSpeaker: _no, onCamera: _no, onAdd: _no, onHold: _no, onSummary: _no, onAcceptSummary: _no, onDeclineSummary: _no, onUnmuteHint: _no, onVideoBack: _no, onDismissNotice: _no, 
            data: _talk(
                notice: CallNotice.summaryAsk,
                summary: SummaryConsentState.peerAsks)),
        folder: 'anruf');
  });

  testWidgets('summary is on during the call', (tester) async {
    await werkstattShot(
        tester,
        'neu_zusammenfassung_an',
        CallStageView(onHangUp: _no, onMic: _no, onSpeaker: _no, onCamera: _no, onAdd: _no, onHold: _no, onSummary: _no, onAcceptSummary: _no, onDeclineSummary: _no, onUnmuteHint: _no, onVideoBack: _no, onDismissNotice: _no, 
            data: _talk(level: 0.12, summary: SummaryConsentState.on)),
        folder: 'anruf');
  });

  testWidgets('summary after the call', (tester) async {
    await werkstattShot(
        tester,
        'neu_zusammenfassung',
        Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xFF0E0B16))),
            const ModalBarrier(color: Color(0x8C000000), dismissible: false),
            Align(
              alignment: Alignment.bottomCenter,
              child: Material(
                color: const Color(0xFF17121F),
                shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24))),
                child: CallSummarySheet(
                  peerName: 'Mira Sonnfeld',
                  store: (_, __) async {},
                  work: Future.value(
                      'Worum ging es?\n'
                      '- Lesekreis am Samstag im Gemeindehaus\n'
                      '- Mira hat das Kapitel über die Hanse fertig gelesen\n'
                      '- Ben sucht noch die alten Stadtpläne\n\n'
                      'Was ist zu tun?\n'
                      '- Ben bringt die Stadtpläne mit, bis Freitag\n'
                      '- Mira schickt die Seitenzahlen in den Chat'),
                ),
              ),
            ),
          ],
        ),
        folder: 'anruf');
  });
}
