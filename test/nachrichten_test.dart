import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/config/enhanced_app_themes.dart';
import 'package:weltenbibliothek/screens/shared/notification_center_screen.dart';
import 'package:weltenbibliothek/services/nachrichten/mitteilung.dart';
import 'package:weltenbibliothek/services/nachrichten/neues_im_bestand.dart';

Widget _app(Widget seite) => MaterialApp(
      theme: EnhancedAppThemes.darkTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: seite,
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('die Welt kommt aus der Nachricht oder aus dem Chatraum', () {
    expect(weltDerMitteilung({'world': 'ursprung'}), 'ursprung');
    expect(weltDerMitteilung({'room_id': 'energie-allgemein'}), 'energie');
    expect(weltDerMitteilung(const {}), '');
  });

  test('Titel des Servers kommen ohne Bildzeichen und englische Wörter', () {
    const m = Mitteilung({
      'title': '👤 Neuer Follower',
      'data': {'type': 'follow'},
    });
    expect(m.titel, 'Jemand folgt dir');
    expect(ohneSymbole('🏆  Geschafft'), 'Geschafft');
  });

  test('Neues wird erst gelernt, dann einmal am Tag gemeldet', () async {
    var bestand = <BestandEintrag>[('a', 'Buch A', 'materie')];
    final gemeldet = <String>[];
    var jetzt = DateTime(2026, 12, 13, 9);
    final n = NeuesImBestand(
      bestand: {'neu_buch': () async => bestand},
      melde: (titel, text, _) async => gemeldet.add('$titel: $text'),
      jetzt: () => jetzt,
    );
    await n.pruefe();
    expect(await n.liste(), isEmpty);

    bestand = [...bestand, ('b', 'Buch B', 'materie')];
    await n.pruefe();
    expect(await n.ungelesen(), 1);
    expect(gemeldet, ['Neues Buch: Buch B']);

    bestand = [...bestand, ('c', 'Buch C', 'energie')];
    await n.pruefe();
    expect(await n.ungelesen(), 2);
    expect(gemeldet, hasLength(1), reason: 'am selben Tag keine zweite');

    jetzt = jetzt.add(const Duration(days: 1));
    await n.pruefe();
    expect(gemeldet, hasLength(2));

    await n.alsGelesen();
    expect(await n.ungelesen(), 0);
    await n.loesche();
    expect(await n.liste(), isEmpty);
  });

  test('ein Ausfall beim Nachsehen vergisst nichts', () async {
    var kaputt = false;
    var bestand = <BestandEintrag>[('a', 'A', '')];
    final n = NeuesImBestand(
      bestand: {
        'neu_video': () async => kaputt ? throw Exception('Netz') : bestand,
      },
      melde: (_, __, ___) async {},
    );
    await n.pruefe();
    kaputt = true;
    bestand = [...bestand, ('b', 'B', '')];
    await n.pruefe();
    expect(await n.ungelesen(), 0);
    kaputt = false;
    await n.pruefe();
    expect(await n.ungelesen(), 1);
  });

  testWidgets('die Liste zeigt Welt und Art und passt aufs Handy',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(NotificationCenterScreen(
      laden: () async => [
        {
          'id': '1',
          'title': 'Antwort auf deinen Beitrag über die Pyramiden von Gizeh',
          'body': 'Eine längere Antwort, die über mehrere Zeilen geht und '
              'trotzdem auf ein schmales Handy passen muss.',
          'created_at': DateTime.now().toUtc().toIso8601String(),
          'data': {'type': 'comment', 'world': 'vorhang', 'post_id': 'p'},
        },
      ],
    )));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Vorhang'), findsWidgets);
    expect(find.textContaining('Kommentar'), findsWidgets);
  });

  testWidgets('ein Ladefehler wird gesagt', (tester) async {
    await tester.pumpWidget(_app(NotificationCenterScreen(
      laden: () async => throw Exception('Netz'),
    )));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('konnten gerade nicht geladen werden'),
        findsOneWidget);
  });
}
