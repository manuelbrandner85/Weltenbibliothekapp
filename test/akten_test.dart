import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_katalog.dart';
import 'package:weltenbibliothek/data/akten/akten_modell.dart';
import 'package:weltenbibliothek/screens/shared/akten/akten_screen.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

Iterable<AktenThema> get _themen =>
    alleAktenBereiche.expand((b) => b.themen);

Iterable<AktenBild> _bilder(AktenThema t) => [
      if (t.titelbild != null) t.titelbild!,
      for (final a in t.abschnitte) ...a.bilder,
    ];

Iterable<AktenQuelle> _quellen(AktenThema t) => [
      ...t.quellen,
      for (final a in t.abschnitte) ...a.quellen,
    ];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Kennungen sind eindeutig, jedes Thema hat Text und Quellen', () {
    final ids = [
      for (final b in alleAktenBereiche) b.id,
      for (final t in _themen) t.id,
    ];
    expect(ids.toSet(), hasLength(ids.length));
    for (final t in _themen) {
      expect(t.kurz.trim(), isNotEmpty, reason: t.id);
      expect(t.erzaehlt.trim(), isNotEmpty, reason: t.id);
      expect(t.unterlagen.trim(), isNotEmpty, reason: t.id);
      expect(_quellen(t), isNotEmpty, reason: t.id);
      for (final q in _quellen(t)) {
        expect(q.url, startsWith('https://'), reason: t.id);
      }
    }
  });

  test('jedes Bild ist da, klein genug und nennt die Herkunft', () {
    for (final t in _themen) {
      for (final b in _bilder(t)) {
        final datei = File('pages_extra/${b.datei}');
        expect(datei.existsSync(), isTrue, reason: b.datei);
        expect(datei.lengthSync(), lessThan(260 * 1024), reason: b.datei);
        expect(b.herkunft.trim(), isNotEmpty, reason: b.datei);
        expect(b.text.trim(), isNotEmpty, reason: b.datei);
      }
    }
  });

  testWidgets('jede Seite passt auf ein schmales Handy', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 6000);
    addTearDown(tester.view.reset);
    Future<void> zeige(Widget seite) async {
      await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: seite));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    }

    await zeige(const AktenUebersichtScreen(
        world: WBWorld.vorhang, title: 'Akten', bereiche: aktenVorhang));
    expect(find.text('Geheimbünde'), findsOneWidget);
    for (final b in alleAktenBereiche) {
      await zeige(AktenBereichScreen(world: WBWorld.vorhang, bereich: b));
      for (final t in b.themen) {
        await zeige(AktenThemaScreen(world: WBWorld.vorhang, thema: t));
        expect(find.text(t.titel), findsWidgets);
      }
    }
  });
}
