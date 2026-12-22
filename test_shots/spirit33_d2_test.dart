// Pictures for Spirit 33, package D2: the new Fortschritt page, the Ikigai
// result, Traumdeutung with its new tabs and the notice before the AI
// reading of dreams.
// flutter test test_shots/spirit33_d2_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/screens/energie/calculators/dream_interpretation_tool_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/dream_pattern_analysis_screen.dart';
import 'package:weltenbibliothek/screens/energie/fortschritt_screen.dart';
import 'package:weltenbibliothek/screens/energie/ikigai_screen.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';

import 'energie_shot.dart';
import 'memory_database.dart';

const _ikigai = {
  'liebe': 'Gärten, Musik, mit Kindern draußen sein',
  'koennen': 'Gartenarbeit, Kochen, gut erklären',
  'welt': 'Mehr Garten in der Stadt, gesundes Kochen für Familien',
  'leben': 'Kochkurse geben, Gartenplanung',
  'satz': 'Ich bringe Menschen zurück in den Garten.',
};

final _traeume = [
  for (final (tag, titel, text, zeichen) in [
    (20, 'Das alte Haus',
        'Ich war in einem alten Haus und suchte eine Tür, die es nicht gab.',
        ['haus', 'tuer']),
    (18, 'Wasser im Keller',
        'Wasser stieg im Keller, ich blieb ganz ruhig und schwamm hinaus.',
        ['wasser']),
    (15, 'Wieder das Haus',
        'Diesmal fand ich die Tür, dahinter war ein Garten.',
        ['haus', 'tuer', 'garten']),
  ])
    <String, dynamic>{
      'id': 'traum_$tag',
      'title': titel,
      'description': text,
      'dream_date': '2026-12-$tag',
      'created_at': '2026-12-${tag}T07:00:00',
      'mood': 'ruhig',
      'lucid': false,
      'recurring': tag != 18,
      'symbol_tags': zeichen,
    },
];

void main() {
  setUpAll(() async {
    await energieSetUp('spirit33_d2');
    SqliteStorageService.instance.database = MemoryDatabase();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  testWidgets('fortschritt',
      (t) => energieShot(t, 'spirit33_d2_fortschritt', const FortschrittScreen()));
  testWidgets(
      'fortschritt fotos',
      (t) => energieShot(t, 'spirit33_d2_fortschritt_fotos',
          const FortschrittScreen(start: FortschrittScreen.tabFotos)));
  testWidgets(
      'ikigai ergebnis',
      (t) => energieShot(
          t, 'spirit33_d2_ikigai', const IkigaiScreen(vorschau: _ikigai),
          height: 5200));
  testWidgets(
      'traumdeutung muster',
      (t) => energieShot(t, 'spirit33_d2_traum_muster',
          const DreamInterpretationToolScreen(
              start: DreamInterpretationToolScreen.tabMuster),
          height: 3600));
  testWidgets(
      'traumdeutung klartraum',
      (t) => energieShot(t, 'spirit33_d2_traum_klartraum',
          const DreamInterpretationToolScreen(
              start: DreamInterpretationToolScreen.tabKlartraum),
          height: 5200));
  testWidgets(
      'ki hinweis',
      (t) => energieShot(t, 'spirit33_d2_ki_hinweis',
          DreamPatternAnalysisScreen(vorschau: _traeume),
          height: 3200));
}
