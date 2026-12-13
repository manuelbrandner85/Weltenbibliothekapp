import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_modell.dart';
import 'package:weltenbibliothek/data/erklaert/erklaert_katalog.dart';
import 'package:weltenbibliothek/data/erklaert/erklaert_modell.dart';
import 'package:weltenbibliothek/screens/materie/verstehen_screen.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/erklaert_screen.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/geld_rechner.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/magnetpol_verlauf.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/pendel_versuch.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/verweis_zeile.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/zeit_rechner.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

Iterable<ErklaertThema> get _themen =>
    alleErklaertBereiche.expand((b) => b.themen);

Iterable<AktenBild> _bilder(ErklaertThema t) => [
      if (t.titelbild != null) t.titelbild!,
      for (final a in t.abschnitte) ...a.bilder,
    ];

String _text(ErklaertThema t) => [
      t.titel,
      t.kurz,
      t.frage,
      for (final a in t.abschnitte) '${a.titel} ${a.text}',
      for (final s in t.stationen) '${s.wann} ${s.text}',
    ].join(' ');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Kennungen sind eindeutig, jedes Thema hat Text und Quellen', () {
    final ids = [
      for (final b in alleErklaertBereiche) ...[
        b.id,
        for (final t in b.themen) '${b.id}/${t.id}',
      ],
    ];
    expect(ids.toSet(), hasLength(ids.length));
    for (final t in _themen) {
      expect(t.abschnitte, isNotEmpty, reason: t.id);
      final quellen = t.abschnitte.expand((a) => a.quellen);
      expect(quellen, isNotEmpty, reason: t.id);
      for (final q in quellen) {
        expect(q.url, startsWith('https://'), reason: t.id);
      }
    }
  });

  test('die Texte sind ruhig geschrieben und ohne Stempel', () {
    final stempel =
        RegExp(r'\s[–—]\s|\b(belegt|unbelegt|Mythos|Gerücht)\b|Blutlinie');
    for (final t in _themen) {
      expect(_text(t), isNot(matches(stempel)), reason: t.id);
    }
  });

  test('jedes Bild ist da, klein genug und nennt die Herkunft', () {
    for (final b in _themen.expand(_bilder)) {
      final datei = File('pages_extra/${b.datei}');
      expect(datei.existsSync(), isTrue, reason: b.datei);
      expect(datei.lengthSync(), lessThan(260 * 1024), reason: b.datei);
      expect(b.herkunft.trim(), isNotEmpty, reason: b.datei);
      expect(b.text.trim(), isNotEmpty, reason: b.datei);
    }
  });

  test('Wege in die App führen zu Seiten, die es gibt', () {
    // Other areas can still be missing in the catalogue; then the way hides.
    final wege = [
      for (final b in alleErklaertBereiche) ...b.verweise,
      for (final t in _themen) ...t.verweise,
    ];
    for (final v in wege) {
      if (v.id.startsWith('deutschland') || v.id.startsWith('akten_schrank')) {
        continue;
      }
      expect(verweisGibtEs(v), isTrue, reason: '${v.quelle}/${v.id}');
    }
  });

  test('Zinseszins und Kaufkraft rechnen richtig', () {
    expect(mitZinseszins(1000, 3, 30), closeTo(2427.26, 0.01));
    expect(ohneZinseszins(1000, 3, 30), closeTo(1900, 0.001));
    expect(geldText(1234567.5), '1.234.568');
    expect(geldText(2427.26), '2.427,26');
    expect(geldText(100), '100,00');
    expect(kaufkraftWerte, hasLength(2025 - kaufkraftVon + 1));
    double w(int jahr) => kaufkraftWerte[jahr - kaufkraftVon];
    expect(w(1913), 6.6);
    expect(w(1923), 0);
    expect(w(1949), 3.16);
    expect(w(2001), 0.81);
    expect(w(2002), 1.56);
    expect(w(2025), 1);
  });

  test('die bewegte Uhr geht nach wie in der Relativitätstheorie', () {
    const jahr = 365.25 * 86400;
    expect(nachgangProJahr(0.99 * lichtKmProSekunde) / jahr,
        closeTo(1 - 0.141067, 1e-5));
    // About a hundredth of a second on the space station.
    expect(nachgangProJahr(7.66), closeTo(0.0103, 0.0002));
  });

  test('das Doppelpendel behält seine Energie und wird unberechenbar', () {
    final a = DoppelPendel(2, 2);
    final b = DoppelPendel(2.001, 2);
    final vorher = a.energie;
    for (var i = 0; i < 480 * 20; i++) {
      a.schritt(1 / 480);
      b.schritt(1 / 480);
    }
    expect(a.energie, closeTo(vorher, 0.01));
    expect((a.a - b.a).abs(), greaterThan(0.1));
  });

  test('der Magnetpol wandert seit 1990 schneller', () {
    int i(int jahr) => magnetpolOrte.indexWhere((p) => p.$1 == jahr);
    expect(polTempo(i(1970)), lessThan(15));
    expect(polTempo(i(2010)), greaterThan(45));
    expect(abstandKm(90, 0, 0, 0), closeTo(10007.5, 1));
  });

  testWidgets('jede Seite passt auf ein schmales Handy', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 9000);
    addTearDown(tester.view.reset);
    Future<void> zeige(Widget seite, {double schrift = 1}) async {
      await tester.pumpWidget(MaterialApp(
        key: UniqueKey(),
        home: MediaQuery(
          data: MediaQueryData(
              size: const Size(360, 9000),
              textScaler: TextScaler.linear(schrift)),
          child: seite,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    }

    await zeige(const VerstehenScreen());
    for (final b in alleErklaertBereiche) {
      await zeige(ErklaertBereichScreen(world: WBWorld.materie, bereich: b),
          schrift: 1.3);
      for (final t in b.themen) {
        await zeige(
            ErklaertThemaScreen(world: WBWorld.materie, bereich: b, thema: t),
            schrift: 1.3);
        expect(find.text(t.titel), findsWidgets);
      }
    }
  });
}
