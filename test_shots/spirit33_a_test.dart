// Preview pictures of Spirit 33, Paket A: the Spirit page with "Mein
// Spirit-Tag" and the one diary with filters, a partly failed load and an
// opened entry.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/screens/energie/spirit_diary_screen.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tab_modern.dart';
import 'package:weltenbibliothek/services/spirit_diary.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';

import 'memory_database.dart';
import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

final _profil = EnergieProfile(
  username: 'maria',
  firstName: 'Maria',
  lastName: 'Muster',
  birthDate: DateTime(1990, 6, 15),
  birthPlace: 'Berlin',
  birthTime: '12:30',
  birthLatitude: 52.52,
  birthLongitude: 13.405,
);

SpiritDiaryEntry _e(String id, DateTime when, String tool, String text,
        {String note = '', bool canDelete = true, String? werkzeug}) =>
    SpiritDiaryEntry(
      id: id,
      when: when,
      tool: tool,
      text: text,
      note: note,
      canDelete: canDelete,
      werkzeug: werkzeug,
      delete: () async {},
    );

final _tagebuch = [
  _e('1', DateTime(2026, 12, 22, 7, 40), 'Traum',
      'Ein Haus am Meer\nIch ging durch viele Zimmer, jedes heller als das '
          'davor.',
      note: 'Fühlt sich nach Aufbruch an.'),
  _e('2', DateTime(2026, 12, 22, 7, 5), 'Tageskarte', 'Der Stern'),
  _e('3', DateTime(2026, 12, 21, 20, 15), 'Lenormand',
      'Drei Karten\nFrage: Wie wird die Woche?\nReiter, Klee, Schiff',
      canDelete: false, werkzeug: 'Lenormand-Karten'),
  _e('4', DateTime(2026, 12, 21, 18, 0), 'Numerologie-Tagebuch',
      'Heute viel geschafft, die Zahl 4 passt.\nStimmung: froh',
      canDelete: false, werkzeug: 'Numerologie'),
  _e('5', DateTime(2026, 12, 20, 16, 30), 'Zeichen im Alltag',
      'Feder: Eine weiße Feder\nStimmung: Ruhig\nAm Fenster',
      canDelete: false, werkzeug: 'Zeichen im Alltag'),
  _e('6', DateTime(2026, 12, 19, 21, 0), 'Traum', 'Ein Fluss im Wald'),
  _e('7', DateTime(2026, 12, 18, 11, 0), 'Kraftort',
      'Besucht: Externsteine\nSehr still',
      canDelete: false, werkzeug: 'Kraftort in deiner Nähe'),
];

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SqliteStorageService.instance.database = MemoryDatabase();
    await werkstattSetUp(prefs: {
      'mentor_tour_completed': true,
      'tutorial_shown': true,
      'sp_energie_profile': jsonEncode(_profil.toJson()),
    });
    bilderOrdner();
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

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340, Future<void> Function()? open}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'spirit33_a_$name', w,
          folder: '', height: height, open: open);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets(
      'spirit_tag',
      (t) => shot(
          t,
          'spirit_tag',
          Scaffold(
            body: SpiritTabModern(jetzt: DateTime(2026, 12, 22, 10, 30)),
          ),
          height: 3400));

  testWidgets(
      'tagebuch',
      (t) => shot(
          t,
          'tagebuch',
          SpiritDiaryScreen(
              laden: () async => SpiritDiaryLoad(_tagebuch, ['sigillen'])),
          height: 2600));

  testWidgets(
      'tagebuch_eintrag',
      (t) => shot(
            t,
            'tagebuch_eintrag',
            SpiritDiaryScreen(laden: () async => SpiritDiaryLoad(_tagebuch, [])),
            open: () async {
              await t.tap(find.textContaining('Ein Haus am Meer').first);
            },
          ));
}
