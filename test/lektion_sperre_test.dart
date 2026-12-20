// Closed lessons and the final test say what is still missing.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/shared/abschluss_pruefung_screen.dart';
import 'package:weltenbibliothek/screens/shared/world_learn_screen.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/lektion/lektion_sperre.dart';

Map<String, dynamic> _l(String code, String titel,
        {bool fertig = false,
        bool offen = true,
        List<String>? basis,
        String branch = 'focus_levels'}) =>
    {
      'module_code': code,
      'branch': branch,
      'title': titel,
      'subtitle': '',
      'xp_reward': 50,
      'prerequisites': basis,
      'is_completed': fertig,
      'is_unlocked': offen,
    };

Future<void> _zeige(WidgetTester t, Widget seite) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 3000);
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(
          size: Size(360, 3000), textScaler: TextScaler.linear(1.3)),
      child: seite,
    ),
  ));
  await t.pump(const Duration(milliseconds: 400));
  expect(t.takeException(), isNull);
}

/// Lets a page or dialog finish opening or closing.
Future<void> _ruhig(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('was davor fehlt: die genannte Grundlage oder die früheren', () {
    final a = _l('A', 'Erste', fertig: true);
    final b = _l('B', 'Zweite');
    final c = _l('C', 'Dritte');
    final zu = _l('D', 'Vierte', offen: false);
    expect(offenDavor(zu, [a, b, c, zu]), [b, c]);
    final mitBasis = _l('D', 'Vierte', offen: false, basis: ['A', 'C']);
    expect(offenDavor(mitBasis, [a, b, c, mitBasis]), [c]);
    final fremd = _l('X', 'Fremd', branch: 'energy_tools');
    expect(offenDavor(zu, [fremd, a, zu]), isEmpty);
  });

  test('nur geschlossen und nicht geschafft ist gesperrt', () {
    expect(lektionGesperrt(_l('A', 'A', offen: false)), isTrue);
    expect(lektionGesperrt(_l('A', 'A', offen: false, fertig: true)), isFalse);
    expect(lektionGesperrt(_l('A', 'A')), isFalse);
  });

  test('die Sätze nennen Namen und Zahl', () {
    final l = [for (final n in 'ABCD'.split('')) _l(n, n)];
    expect(lektionsNamen(l.take(1).toList()), '„A“');
    expect(lektionsNamen(l.take(2).toList()), '„A“ und „B“');
    expect(lektionsNamen(l.take(3).toList()), '„A“, „B“ und eine weitere');
    expect(lektionsNamen(l), '„A“, „B“ und 2 weitere');
    expect(pruefungFehlt(l.take(1).toList(), 5),
        'Dir fehlt noch eine Lektion: „A“.');
    expect(pruefungFehlt(l, 5), startsWith('Dir fehlen noch 4 von 5'));
    expect(sperrZeile(_l('A', 'A', offen: false), const []),
        contains('Freigabe vom Team'));
  });

  testWidgets('die Prüfung nennt fehlende Lektionen und führt hin', (t) async {
    final auf = <String>[];
    await _zeige(
      t,
      Scaffold(
        body: AbschlussKarte.fuer(
          world: WBWorld.ursprung,
          branch: 'focus_levels',
          titel: 'Fokus-Stufen',
          module: [_l('A', 'Erste', fertig: true), _l('B', 'Zweite')],
          oeffnen: (m) => auf.add('${m['module_code']}'),
        ),
      ),
    );
    expect(find.text('Dir fehlt noch eine Lektion: „Zweite“.'), findsOneWidget);
    await t.tap(find.text('Abschlussprüfung'));
    await _ruhig(t);
    expect(find.text('Abschlussprüfung „Fokus-Stufen“'), findsOneWidget);
    await t.tap(find.text('Zweite'));
    await _ruhig(t);
    expect(auf, ['B']);
    expect(find.text('Abschlussprüfung „Fokus-Stufen“'), findsNothing);
  });

  testWidgets('Lernen in Ursprung zeigt Prüfung und Grund der Sperre',
      (t) async {
    await _zeige(
      t,
      WorldLearnScreen(
        world: WBWorld.ursprung,
        laden: (w) async => WorldModules.von(w, {
          'focus_levels': [
            _l('A', 'Erste'),
            _l('B', 'Zweite', offen: false),
          ],
        }),
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Abschlussprüfung'), findsOneWidget);
    expect(find.textContaining('Freigabe vom Team fehlt'), findsOneWidget);
    await t.tap(find.text('Zweite'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Noch geschlossen'), findsOneWidget);
    expect(find.textContaining('Punkte oder andere Lektionen'), findsOneWidget);
    await t.tap(find.text('Schließen'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Noch geschlossen'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
