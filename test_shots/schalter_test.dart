// Preview pictures of the admin "Schalter" page, the notice editor and the
// notice card users see, one per kind. No backend.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show adminFlagsPreview, adminFlagEditorPreview;
import 'package:weltenbibliothek/services/remote_switches.dart';
import 'package:weltenbibliothek/widgets/wb/wb_remote_notice.dart';

import 'werkstatt/shot.dart';

Widget _cards() {
  final now = DateTime.now();
  final samples = <RemoteNotice?>[
    RemoteNotice.fromValue(
        'banner_materie',
        const NoticeValue(text: 'Heute ab 20 Uhr Live-Fragestunde im Chat.')
            .encode()),
    RemoteNotice.fromValue(
        'banner_materie',
        const NoticeValue(
                text: 'Die Karte lädt gerade langsamer.', kind: NoticeKind.warn)
            .encode()),
    RemoteNotice.fromValue(
        'banner_energie',
        const NoticeValue(
                text: 'Neue Meditationen sind da.', kind: NoticeKind.good)
            .encode()),
    RemoteNotice.fromValue(
        'maintenance',
        NoticeValue(
                text: 'Wir ziehen auf einen neuen Server um.',
                end: now.add(const Duration(hours: 2)))
            .encode()),
  ];
  return Scaffold(
    backgroundColor: Colors.black,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final n in samples)
            if (n != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: WbRemoteNoticeCard(notice: n, onClose: () {}),
              ),
        ],
      ),
    ),
  );
}

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('admin schalter page', (tester) async {
    await werkstattShot(tester, 'admin_schalter', adminFlagsPreview(),
        height: 4200, folder: 'admin');
  });

  testWidgets('admin schalter editor', (tester) async {
    await werkstattShot(tester, 'admin_schalter_editor',
        adminFlagEditorPreview(),
        height: 3000, folder: 'admin');
  });

  testWidgets('admin schalter editor maintenance', (tester) async {
    await werkstattShot(tester, 'admin_schalter_editor_wartung',
        adminFlagEditorPreview(maintenance: true),
        height: 3400, folder: 'admin');
  });

  testWidgets('admin schalter editor with AI suggestions', (tester) async {
    await werkstattShot(
        tester,
        'admin_schalter_ki',
        adminFlagEditorPreview(suggestions: const [
          'Die Karte lädt gerade etwas langsamer. Wir kümmern uns darum, '
              'danke für deine Geduld.',
          'Achtung: Die Karte in Materie braucht im Moment länger zum Laden. '
              'Bitte kurz warten.',
          'Kleine Verzögerung: Kartenbilder erscheinen gerade langsamer als '
              'gewohnt.',
        ]),
        height: 4000,
        folder: 'admin');
  });

  testWidgets('admin schalter editor, AI not reachable', (tester) async {
    await werkstattShot(
        tester,
        'admin_schalter_ki_fehler',
        adminFlagEditorPreview(
            aiError: 'Keine Verbindung. Du kannst den Text trotzdem selbst '
                'schreiben.'),
        height: 3400,
        folder: 'admin');
  });

  testWidgets('user notice cards of each kind', (tester) async {
    await werkstattShot(tester, 'hinweis_arten', _cards(),
        height: 1800, folder: 'admin');
  });
}
