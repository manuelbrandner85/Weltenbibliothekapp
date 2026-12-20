// Preview pictures: log, livestreams, report, quiz form, planned messages and
// the last look before sending. No backend.
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

Map<String, dynamic> _log(String action, String at,
        {String? target, Map<String, dynamic> values = const {}}) =>
    {
      'log_id': '$action$at',
      'action': action,
      'admin_username': 'Weltenbibliothek',
      'target_username': target,
      'values': values,
      'timestamp': at,
    };

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  testWidgets('log', (tester) async {
    await werkstattShot(
        tester,
        'protokoll',
        adminLogPreview([
          _log('mute', '2026-12-20T09:12:00Z', target: 'tom_r', values: {
            'reason': 'Werbung im Chat',
            'expires_at': '2026-12-21T09:12:00Z',
          }),
          _log('warning', '2026-12-20T08:40:00Z',
              target: 'lena_licht', values: {'reason': 'Beleidigung'}),
          _log('delete_message', '2026-12-20T08:38:00Z',
              target: 'lena_licht', values: {'text': 'Das ist doch Unsinn'}),
          _log('push_broadcast', '2026-12-19T18:00:00Z',
              values: {'title': 'Neue Videos', 'recipients': 24}),
          _log('article_ai_create', '2026-12-19T17:20:00Z',
              values: {'title': 'Göbekli Tepe', 'world': 'ursprung'}),
          _log('role_change', '2026-12-19T12:00:00Z',
              target: 'mira', values: {'new_role': 'moderator'}),
        ]));
  });

  testWidgets('livestreams', (tester) async {
    final now = DateTime.now().toUtc();
    await werkstattShot(
        tester,
        'livestreams',
        adminLivesPreview([
          {
            'room': 'energie',
            'world': 'energie',
            'title': '',
            'host': 'Mira',
            'started_at':
                now.subtract(const Duration(minutes: 25)).toIso8601String(),
            'people': [
              {'name': 'Mira'},
              {'name': 'Tom'},
              {'name': 'Lena'},
            ],
          },
          {
            'room': 'privat',
            'world': 'vorhang',
            'private': true,
            'title': 'Lesekreis',
            'host': 'Jonas',
            'started_at':
                now.subtract(const Duration(minutes: 130)).toIso8601String(),
            'people': [
              {'name': 'Jonas'},
              {'name': 'Ana'},
            ],
          },
        ]));
  });

  testWidgets('report', (tester) async {
    await werkstattShot(
        tester,
        'meldung',
        adminReportsPreview([
          {
            'id': 'r1',
            'type': 'content',
            'status': 'open',
            'priority': 'high',
            'title': 'Nachricht gemeldet',
            'body': 'Kauft hier günstige Uhren!',
            'reporter_username': 'lena_licht',
            'target_id': 'm1',
            'created_at': '2026-12-20T08:00:00Z',
            'context': {
              'kind': 'chat_message',
              'world': 'energie',
              'room_id': 'energie-allgemein',
              'author': 'tom_r',
              'author_id': 'x',
              'reason': 'spam',
            },
          },
        ]),
        open: () => tester.tap(find.text('Nachricht gemeldet')),
        check: () {
      expect(find.text('Nachricht löschen'), findsOneWidget);
      expect(find.text('Grund: Werbung'), findsOneWidget);
    });
  });

  testWidgets('quiz form', (tester) async {
    await werkstattShot(
        tester,
        'quiz_formular',
        adminQuizPreview(quizQuestions([
          {
            'question': 'Wie alt ist Göbekli Tepe ungefähr?',
            'options': ['2.000 Jahre', '5.000 Jahre', '11.000 Jahre'],
            'correct_index': 2,
          },
        ])));
  });

  testWidgets('planned messages', (tester) async {
    await werkstattShot(
        tester,
        'ankuendigungen',
        adminAnnouncementsPreview([
          {
            'id': '1',
            'title': 'Vollmond-Abend',
            'body': 'Heute um 20 Uhr im Livestream.',
            'run_at': '2026-12-23T18:00:00Z',
            'world': 'energie',
            'push': true,
            'sent': false,
            'state': 'planned',
          },
          {
            'id': '2',
            'title': 'Neue Bücher',
            'body': 'Schau in die Bibliothek.',
            'run_at': '2026-12-18T18:00:00Z',
            'sent': false,
            'state': 'missed',
          },
        ]));
  });

  testWidgets('before sending', (tester) async {
    await werkstattShot(tester, 'vor_dem_senden', adminSendPreview());
  });

  testWidgets('errors of the phones', (tester) async {
    await werkstattShot(
        tester,
        'handy_fehler',
        adminAppErrorsPreview({
          'total': 9,
          'groups': [
            {
              'error': 'RangeError (index): Invalid value: 3',
              'place': 'screens/shared/mediathek_screen.dart:124',
              'count': 7,
              'last': '2026-12-20T10:15:00Z',
              'versions': ['5.81.0'],
            },
            {
              'error': 'Null check operator used on a null value',
              'place': 'widgets/chat/chat_tools.dart:88',
              'count': 2,
              'last': '2026-12-19T21:02:00Z',
              'versions': ['5.81.0', '5.80.0'],
            },
          ],
        }));
  });
}
