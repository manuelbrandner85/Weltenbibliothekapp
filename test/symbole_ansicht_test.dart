import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/symbole/symbol_lexikon.dart';
import 'package:weltenbibliothek/screens/vorhang/symbole/symbol_bild.dart';
import 'package:weltenbibliothek/screens/vorhang/symbole/symbol_detail_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/symbole/symbol_liste_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/symbole/symbol_start_screen.dart';
import 'package:weltenbibliothek/services/symbole_service.dart';

Future<void> _zeig(WidgetTester tester, Widget seite,
    {Size size = const Size(360, 5000), double schrift = 1}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(schrift)),
      child: seite,
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

SymboleService _dienst(Object body) => SymboleService(
    client: MockClient(
        (_) async => http.Response.bytes(utf8.encode(jsonEncode(body)), 200)));

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    symbolBilderAusNetz = false;
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  tearDown(() => symbolBilderAusNetz = true);

  testWidgets('Startseite passt auf 360 px und zeigt alle Gruppen',
      (tester) async {
    await _zeig(tester, SymbolStartScreen(heute: DateTime(2026, 12, 13)));
    expect(find.text('Symbol des Tages'), findsOneWidget);
    for (final g in symbolGruppen) {
      expect(find.text(g.name), findsWidgets, reason: g.id);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Suche zeigt Treffer der App und darunter die aus dem Netz',
      (tester) async {
    await _zeig(
      tester,
      SymbolStartScreen(
        heute: DateTime(2026, 12, 13),
        service: _dienst({
          'weiter': false,
          'treffer': [
            {'id': 'Q999999999', 'name': 'Netztreffer', 'kurz': 'Beispiel'},
          ],
        }),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Ouroboros');
    await tester.pump();
    expect(find.text('Ouroboros'), findsWidgets);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Netztreffer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Detailseite mit Mythos und Aufklärung, ohne Stempel',
      (tester) async {
    await _zeig(
        tester, SymbolDetailScreen(symbol: symbolNachId('auge_vorsehung')!));
    for (final t in [
      'Bedeutung', 'Herkunft', 'Was darüber erzählt wird', //
      'Was dazu bekannt ist', 'Ähnliche Symbole', 'Ursprung ansehen', 'Quellen',
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    for (final t in ['belegt', 'umstritten', 'überliefert']) {
      expect(find.text(t), findsNothing);
    }
    await tester.tap(find.byTooltip('Merken'));
    await tester.pump();
    await tester.pump();
    expect(find.byTooltip('Nicht mehr merken'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verbotenes Zeichen mit Foto, Hinweis und ohne Bildersuche',
      (tester) async {
    await _zeig(tester, SymbolDetailScreen(symbol: symbolNachId('extrem_ss')!));
    expect(find.textContaining('§ 86a StGB'), findsWidgets);
    expect(find.textContaining('dienen allein der Aufklärung'), findsOneWidget);
    expect(
        find.textContaining('Schreibmaschine im Kriegsmuseum'), findsWidgets);
    expect(find.text('Ursprung ansehen'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('neue verbotene Zeichen: Hamas und PKK mit Hinweis',
      (tester) async {
    for (final id in ['extrem_hamas', 'extrem_pkk']) {
      await _zeig(tester, SymbolDetailScreen(symbol: symbolNachId(id)!));
      expect(find.textContaining('§ 86a StGB'), findsWidgets, reason: id);
      expect(tester.takeException(), isNull, reason: id);
    }
  });

  testWidgets('Liste lässt sich nach Kultur filtern und umschalten',
      (tester) async {
    final g = symbolGruppe('tiere')!;
    await _zeig(tester, SymbolListeScreen(titel: g.name, symbole: g.symbole));
    expect(find.text('${g.symbole.length} Symbole'), findsOneWidget);
    final kultur = g.symbole.first.kultur;
    final n = g.symbole.where((s) => s.kultur == kultur).length;
    final chip = find.text(kultur.label);
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pump();
    expect(find.text(n == 1 ? '1 Symbol' : '$n Symbole'), findsOneWidget);
    await tester.tap(find.byTooltip('Als Liste zeigen'));
    await tester.pump();
    expect(find.byTooltip('Als Bilder zeigen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('große Schrift läuft nicht über', (tester) async {
    await _zeig(tester, SymbolStartScreen(heute: DateTime(2026, 12, 13)),
        schrift: 1.6, size: const Size(360, 9000));
    expect(tester.takeException(), isNull);
    await _zeig(
        tester, SymbolDetailScreen(symbol: symbolNachId('zirkel_winkel')!),
        schrift: 1.6, size: const Size(360, 5000));
    expect(tester.takeException(), isNull);
  });
}
