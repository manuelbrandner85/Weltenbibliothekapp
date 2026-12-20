// Preview pictures: groups of "Übernatürliches", exercises, negotiating with
// the AI, final test and closed lessons, own goals, new names.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/data/vorhang/verhandlungen.dart';
import 'package:weltenbibliothek/screens/shared/lehre_screens.dart';
import 'package:weltenbibliothek/screens/shared/world_learn_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/breath_hold_timer_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/reality_architect_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/tools/vorhang_tools.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/verhandlung_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/vorhang_home_tab.dart';
import 'package:weltenbibliothek/services/manifestation_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

Map<String, dynamic> _l(String code, String titel, String sub,
        {bool fertig = false, bool offen = true}) =>
    {
      'module_code': code,
      'branch': 'gateway_foundation',
      'title': titel,
      'subtitle': sub,
      'xp_reward': 50,
      'is_completed': fertig,
      'is_unlocked': offen,
    };

Future<WorldModules> _module(WBWorld w) async => WorldModules.von(w, {
      'gateway_foundation': [
        _l('U-01', 'Was das Gateway ist', 'Woher die Methode kommt',
            fertig: true),
        _l('U-02', 'Ruhig werden', 'Körper und Atem vorbereiten'),
        _l('U-03', 'Die Vorbereitung', 'Schritt für Schritt', offen: false),
      ],
    });

class _Ziele extends ManifestationService {
  _Ziele() : super.fuerTest();

  @override
  Future<List<ManifestationGoal>> alle() async => [
        ManifestationGoal.ausMuster({
          'id': 'a',
          'goal_text': 'Jeden Tag eine halbe Stunde malen',
          'present_tense': 'Ich male jeden Tag und freue mich darauf.',
          'target_date': '2027-03-01',
          'status': 'active',
          'created_at': DateTime.now().toIso8601String(),
        }),
        ManifestationGoal.fromJson({
          'id': 'b',
          'title': 'Im Sommer über die Alpen wandern',
          'created_at': DateTime.now()
              .subtract(const Duration(days: 30))
              .toIso8601String(),
        }),
      ];
}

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

  Future<void> shot(WidgetTester t, String name, Widget w,
          {double height = 2340, Future<void> Function()? open}) =>
      werkstattShot(t, name, w, height: height, folder: '', open: open);

  testWidgets('home of Vorhang',
      (t) => shot(t, 'v36_vorhang_start', const VorhangHomeTab(), height: 6000));

  testWidgets(
      'supernatural',
      (t) =>
          shot(t, 'v36_uebernatuerliches', const UnseenScreen(), height: 9000));

  testWidgets('exercises',
      (t) => shot(t, 'v36_uebungen', const VorhangUebungenScreen()));

  testWidgets('tools',
      (t) => shot(t, 'v36_werkzeuge', const VorhangToolsScreen()));

  testWidgets('negotiating list',
      (t) => shot(t, 'v36_verhandeln', const VerhandlungenScreen()));

  testWidgets('negotiating start',
      (t) => shot(t, 'v36_verhandeln_lage', VerhandlungScreen(verhandlungen.first)));

  testWidgets('negotiating with the AI',
      (t) => shot(t, 'v36_verhandeln_ki', const VerhandlungKiWahl()));

  testWidgets(
      'learning in Ursprung',
      (t) => shot(t, 'v36_ursprung_lernen',
          const WorldLearnScreen(world: WBWorld.ursprung, laden: _module),
          height: 3600));

  testWidgets(
      'final test says what is missing',
      (t) => shot(t, 'v36_pruefung_fehlt',
              const WorldLearnScreen(world: WBWorld.ursprung, laden: _module),
              height: 3600, open: () async {
            await t.tap(find.text('Abschlussprüfung'));
          }));

  testWidgets(
      'closed lesson',
      (t) => shot(t, 'v36_lektion_gesperrt',
              const WorldLearnScreen(world: WBWorld.ursprung, laden: _module),
              height: 3600, open: () async {
            await t.tap(find.text('Die Vorbereitung'));
          }));

  testWidgets('own goals',
      (t) => shot(t, 'v36_ziele', MeineZieleScreen(dienst: _Ziele())));

  testWidgets(
      'edit a goal',
      (t) => shot(t, 'v36_ziel_bearbeiten', MeineZieleScreen(dienst: _Ziele()),
              open: () async {
            await t.tap(find.byTooltip('Ziel bearbeiten').first);
          }));

  testWidgets(
      'delete a goal',
      (t) => shot(t, 'v36_ziel_loeschen', MeineZieleScreen(dienst: _Ziele()),
              open: () async {
            await t.tap(find.byTooltip('Ziel löschen').first);
          }));

  testWidgets(
      'teachings of Ursprung',
      (t) => shot(t, 'v36_ursprung_lehren',
          const LehreBibliothekScreen(world: WBWorld.ursprung)));

  testWidgets('holding the breath',
      (t) => shot(t, 'v36_atem_anhalten', const BreathHoldTimerScreen()));
}
