import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/config/enhanced_app_themes.dart';
import 'package:weltenbibliothek/screens/gespeichert/gespeichert_quellen.dart';
import 'package:weltenbibliothek/screens/gespeichert/gespeichert_screen.dart';
import 'package:weltenbibliothek/services/gespeichert.dart';

GespeicherterEintrag _e(GespeichertArt art, String welt, String titel,
        {Future<void> Function()? weg}) =>
    GespeicherterEintrag(
      art: art,
      welt: welt,
      titel: titel,
      oeffnen: (_) async {},
      entfernen: weg ?? () async {},
    );

void main() {
  final alle = [
    _e(GespeichertArt.ort, 'ursprung', 'Stonehenge'),
    _e(GespeichertArt.buch, 'vorhang', 'Das Buch der Symbole'),
    _e(GespeichertArt.ort, 'materie', 'Gizeh'),
    _e(GespeichertArt.quelle, '', 'Ohne Welt'),
  ];

  test('nach Welt, Art und Wort', () {
    List<String> namen(List<GespeicherterEintrag> l) =>
        [for (final e in l) e.titel];
    expect(namen(gespeichertFilter(alle)), hasLength(4));
    expect(namen(gespeichertFilter(alle, welt: 'materie')),
        ['Gizeh', 'Ohne Welt']);
    expect(namen(gespeichertFilter(alle, art: GespeichertArt.ort)),
        ['Stonehenge', 'Gizeh']);
    expect(namen(gespeichertFilter(alle, suche: 'symbole')),
        ['Das Buch der Symbole']);
  });

  test('ein Favorit gehört zu seiner Welt und Art', () {
    expect(favoritEinordnen('map_vorhang_Rom', null, istArtikel: false),
        ('vorhang', GespeichertArt.ort));
    expect(favoritEinordnen('map_Rom', null, istArtikel: false),
        ('materie', GespeichertArt.ort));
    expect(favoritEinordnen('spirit_tool_Tarot', null, istArtikel: false),
        ('energie', GespeichertArt.werkzeug));
    expect(favoritEinordnen('123', {'world': 'ursprung'}, istArtikel: true),
        ('ursprung', GespeichertArt.artikel));
  });

  testWidgets('die Seite filtert, entfernt und nennt einen Ausfall',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1600);
    addTearDown(tester.view.reset);
    final liste = [
      _e(GespeichertArt.buch, 'vorhang', 'Das Buch der Symbole'),
    ];
    liste.add(_e(GespeichertArt.ort, 'materie', 'Gizeh',
        weg: () async => liste.removeLast()));
    await tester.pumpWidget(MaterialApp(
      theme: EnhancedAppThemes.darkTheme,
      builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!),
      home: GespeichertScreen(quellen: [
        GespeichertQuelle('a', () async => [...liste]),
        GespeichertQuelle('b', () async => throw Exception('weg'),
            netz: 'Deine gemerkten Beiträge'),
      ]),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('Das Buch der Symbole'), findsOneWidget);
    expect(find.text('Gizeh'), findsOneWidget);
    expect(find.textContaining('Deine gemerkten Beiträge laden gerade nicht'),
        findsOneWidget);

    await tester.enterText(find.byType(TextField), 'giz');
    await tester.pump();
    expect(find.text('Das Buch der Symbole'), findsNothing);
    expect(find.text('Gizeh'), findsOneWidget);

    await tester.tap(find.byTooltip('Nicht mehr speichern'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Gizeh'), findsNothing);
    expect(find.textContaining('Dazu ist nichts gespeichert'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
