// Pictures of the first question, the settings with their tabs, everything
// saved, and what waits for the internet.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/screens/gespeichert/gespeichert_quellen.dart';
import 'package:weltenbibliothek/screens/gespeichert/gespeichert_screen.dart';
import 'package:weltenbibliothek/screens/onboarding/konto_wahl_screen.dart';
import 'package:weltenbibliothek/screens/profile_settings_screen.dart';
import 'package:weltenbibliothek/screens/shared/noch_nicht_gesendet_screen.dart';
import 'package:weltenbibliothek/services/gespeichert.dart';
import 'package:weltenbibliothek/services/mitnahme/mitnahme_dienst.dart';
import 'package:weltenbibliothek/services/offline_sync_service.dart';
import 'package:weltenbibliothek/services/sende_status.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:weltenbibliothek/services/username_availability_service.dart';
import 'package:weltenbibliothek/widgets/sende_leiste.dart';

import 'memory_database.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

GespeicherterEintrag _e(
        GespeichertArt art, String welt, String titel, String unter) =>
    GespeicherterEintrag(
      art: art,
      welt: welt,
      titel: titel,
      unter: unter,
      oeffnen: (_) async {},
      entfernen: () async {},
    );

final _quellen = [
  GespeichertQuelle(
      'a',
      () async => [
            _e(GespeichertArt.wissen, 'energie', 'Die sieben Chakren',
                'Lehre · Yoga'),
            _e(GespeichertArt.wissen, 'vorhang', 'Auge der Vorsehung',
                'Symbol'),
            _e(GespeichertArt.buch, 'ursprung', 'Walden',
                'Henry David Thoreau'),
            _e(
                GespeichertArt.stelle,
                'ursprung',
                'Ich ging in die Wälder, weil ich bewusst leben wollte.',
                'Walden · Für den Abend'),
            _e(GespeichertArt.ort, 'materie', 'Göbekli Tepe', 'Türkei'),
            _e(GespeichertArt.ort, 'ursprung', 'Stonehenge', 'England'),
          ]),
  GespeichertQuelle('b', () async => throw Exception('offline'),
      netz: 'Deine gemerkten Beiträge'),
];

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SqliteStorageService.instance.database = MemoryDatabase();
    MitnahmeDienst.instance.zeige(MitnahmeLage.aktuell);
    SendeStatus.instance.zeige();
    UsernameAvailabilityService.instance
      ..findNames = ((_) async => ['Mondlicht'])
      ..ownName = (() async => null);
  });

  testWidgets('first question', (tester) async {
    await werkstattShot(
        tester, 'v36_erster_start', KontoWahlScreen(onFertig: (_) {}),
        folder: '', check: () {
      expect(find.text('Neu hier'), findsOneWidget);
      expect(find.text('Ich habe schon ein Konto'), findsOneWidget);
    });
  });

  testWidgets('old account found', (tester) async {
    await werkstattShot(
        tester, 'v36_konto_gefunden', const KontoFindenScreen(), folder: '',
        open: () async {
      await tester.enterText(find.byType(TextField), 'Mondlicht');
      await tester.tap(find.text('Weiter'));
    }, check: () => expect(find.text('Das bin ich'), findsOneWidget));
  });

  testWidgets('request with the team', (tester) async {
    await werkstattShot(tester, 'v36_konto_anfrage',
        const KontoFindenScreen(angefragt: 'Mondlicht'),
        folder: '');
  });

  for (final t in EinstellungsTeil.values) {
    testWidgets('settings ${t.name}', (tester) async {
      await werkstattShot(tester, 'v36_einstellungen_${t.name}',
          ProviderScope(child: ProfileSettingsScreen(teil: t)),
          height: 3400, folder: '', check: () {
        expect(find.text('Profil und Einstellungen'), findsOneWidget);
        expect(find.text(t.titel), findsWidgets);
      });
    });
  }

  testWidgets('everything saved', (tester) async {
    await werkstattShot(
        tester, 'v36_gespeichert', GespeichertScreen(quellen: _quellen),
        height: 3400, folder: '', check: () {
      expect(find.text('Göbekli Tepe'), findsOneWidget);
    });
  });

  testWidgets('saved, with the question about a new phone', (tester) async {
    MitnahmeDienst.instance.zeige(MitnahmeLage.ungefragt);
    await werkstattShot(
        tester,
        'v36_mitnehmen_frage',
        GespeichertScreen(quellen: _quellen, art: GespeichertArt.ort),
        folder: '', check: () {
      expect(find.text('In Ordnung'), findsOneWidget);
      expect(find.text('Lieber nicht'), findsOneWidget);
    });
  });

  testWidgets('not sent yet', (tester) async {
    SendeStatus.instance.zeige(warten: 1, fehler: 1);
    final zeit = DateTime(2026, 12, 20, 19, 42);
    await werkstattShot(
        tester,
        'v36_noch_nicht_gesendet',
        SendeLeiste(
          child: NochNichtGesendetScreen(start: [
            WartenderEintrag(
                id: '1',
                type: OfflineActionType.sendMessage,
                zeit: zeit,
                welt: 'ursprung',
                text: 'Wer kommt morgen mit an den See?'),
            WartenderEintrag(
                id: '2',
                type: OfflineActionType.editMessage,
                zeit: zeit,
                welt: 'energie',
                text: 'Danke für den Tipp mit dem Salbei.',
                fehler: 'Das lässt sich nicht mehr ändern.'),
          ]),
        ),
        folder: '', check: () {
      expect(find.text('Nochmal senden'), findsOneWidget);
      expect(find.text('Etwas von dir wurde nicht gesendet'), findsOneWidget);
    });
  });
}
