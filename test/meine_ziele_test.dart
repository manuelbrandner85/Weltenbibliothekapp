// Own goals: change, delete with a question, and an honest load error.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/reality_architect_screen.dart';
import 'package:weltenbibliothek/services/manifestation_service.dart';

ManifestationGoal _ziel(String id, String titel, {bool schritte = false}) =>
    schritte
        ? ManifestationGoal.ausMuster({
            'id': id,
            'goal_text': titel,
            'present_tense': 'Ich male jeden Tag.',
            'target_date': '2020-01-31',
            'status': 'active',
            'created_at': DateTime.now().toIso8601String(),
          })
        : ManifestationGoal.fromJson({
            'id': id,
            'title': titel,
            'created_at': DateTime.now().toIso8601String(),
          });

class _Dienst extends ManifestationService {
  _Dienst(this.ziele) : super.fuerTest();

  List<ManifestationGoal> ziele;
  bool offline = false;
  final log = <String>[];

  @override
  Future<List<ManifestationGoal>> alle() async =>
      offline ? throw Exception('offline') : ziele;

  @override
  Future<bool> aendern(ManifestationGoal g,
      {required String title,
      String? description,
      DateTime? targetDate}) async {
    if (offline) return false;
    log.add('${g.id}:$title:$description:${targetDate?.year}');
    ziele = [
      for (final z in ziele)
        z.id == g.id ? _ziel(g.id, title, schritte: g.ausSchritten) : z,
    ];
    return true;
  }

  @override
  Future<bool> loesche(ManifestationGoal g) async {
    if (offline) return false;
    log.add('weg:${g.id}');
    ziele = [
      for (final z in ziele)
        if (z.id != g.id) z,
    ];
    return true;
  }
}

Future<void> _zeige(WidgetTester t, _Dienst dienst) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 900);
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(
          size: Size(360, 900), textScaler: TextScaler.linear(1.3)),
      child: MeineZieleScreen(dienst: dienst),
    ),
  ));
  await _warte(t);
}

Future<void> _warte(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
  expect(t.takeException(), isNull);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('ein Ziel bearbeiten, auch aus den sechs Schritten', (t) async {
    final d = _Dienst([_ziel('a', 'Malen lernen', schritte: true)]);
    await _zeige(t, d);
    await t.tap(find.byTooltip('Ziel bearbeiten'));
    await _warte(t);
    expect(find.text('Ziel bearbeiten'), findsOneWidget);
    expect(find.text('31.1.2020'), findsWidgets);
    await t.enterText(find.byType(TextField).first, 'Jeden Tag malen');
    await t.tap(find.text('Ohne Termin'));
    await t.pump();
    await t.tap(find.text('Speichern'));
    await _warte(t);
    expect(d.log, ['a:Jeden Tag malen:Ich male jeden Tag.:null']);
    expect(find.text('Jeden Tag malen'), findsOneWidget);
  });

  testWidgets('löschen erst nach Rückfrage', (t) async {
    final d = _Dienst([_ziel('a', 'Malen lernen'), _ziel('b', 'Wandern')]);
    await _zeige(t, d);
    await t.tap(find.byTooltip('Ziel löschen').first);
    await _warte(t);
    await t.tap(find.text('Abbrechen'));
    await _warte(t);
    expect(d.log, isEmpty);

    await t.tap(find.byTooltip('Ziel löschen').first);
    await _warte(t);
    await t.tap(find.text('Löschen'));
    await _warte(t);
    expect(d.log, ['weg:a']);
    expect(find.text('Malen lernen'), findsNothing);
    expect(find.text('Wandern'), findsOneWidget);
    expect(find.text('Ziel gelöscht.'), findsOneWidget);
  });

  testWidgets('klappt es nicht, bleibt das Ziel stehen', (t) async {
    final d = _Dienst([_ziel('a', 'Malen lernen')]);
    await _zeige(t, d);
    d.offline = true;
    await t.tap(find.byTooltip('Ziel löschen'));
    await _warte(t);
    await t.tap(find.text('Löschen'));
    await _warte(t);
    expect(find.text('Malen lernen'), findsOneWidget);
    expect(find.textContaining('nicht löschen'), findsOneWidget);
  });

  testWidgets('ein Ladefehler heißt nicht „noch keine Ziele“', (t) async {
    final d = _Dienst([_ziel('a', 'Malen lernen')])..offline = true;
    await _zeige(t, d);
    expect(
        find.text('Deine Ziele konnten nicht geladen werden'), findsOneWidget);
    expect(find.textContaining('Noch keine Ziele'), findsNothing);
  });
}
