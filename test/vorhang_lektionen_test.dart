import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/vorhang_lektionen.dart';

Map<String, dynamic> _lektion(String code, String titel,
        {bool fertig = false, bool offen = true}) =>
    {
      'module_code': code,
      'title': titel,
      'subtitle': 'Worum es geht',
      'xp_reward': 50,
      'is_completed': fertig,
      'is_unlocked': offen,
    };

/// Lets a page or dialog finish opening or closing.
Future<void> _ruhig(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Suche, Bereiche und A bis Z passen auf 360 px', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 2400);
    addTearDown(t.view.reset);
    final geoeffnet = <String>[];
    await t.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(
            size: Size(360, 2400), textScaler: TextScaler.linear(1.3)),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: VorhangLektionen(
              offen: 'Machtpsychologie',
              lektionen: {
                'Machtpsychologie': [
                  _lektion('V-01', 'Was Macht ist'),
                  _lektion('V-02', 'Geschlossen', offen: false),
                ],
                'Strategisches Denken': [
                  _lektion('V-31', 'Der eigene Schatten')
                ],
              },
              oeffnen: (m) => geoeffnet.add('${m['module_code']}'),
            ),
          ),
        ),
      ),
    ));
    await t.pump(const Duration(milliseconds: 400));
    expect(t.takeException(), isNull);
    expect(find.text('Was Macht ist'), findsOneWidget);
    expect(find.text('Der eigene Schatten'), findsNothing);
    expect(find.textContaining('Branche'), findsNothing);

    await t.tap(find.text('Was Macht ist'));
    expect(find.textContaining('Freigabe vom Team fehlt'), findsOneWidget);
    await t.tap(find.text('Geschlossen'));
    await _ruhig(t);
    expect(find.text('Noch geschlossen'), findsOneWidget);
    await t.tap(find.text('Schließen'));
    await _ruhig(t);
    expect(geoeffnet, ['V-01']);

    // The final test stands there before it is open and says what is missing.
    expect(find.text('Abschlussprüfung'), findsOneWidget);
    expect(find.textContaining('Dir fehlen noch 2 von 2'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'schatten');
    await t.pump();
    expect(find.text('Der eigene Schatten'), findsOneWidget);
    expect(find.text('Was Macht ist'), findsNothing);

    await t.enterText(find.byType(TextField), '');
    await t.tap(find.text('Von A bis Z'));
    await t.pump();
    expect(find.text('Der eigene Schatten'), findsOneWidget);
    expect(find.text('Was Macht ist'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
