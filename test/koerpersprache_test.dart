import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/vorhang/koerpersprache.dart';
import 'package:weltenbibliothek/screens/vorhang/tools/koerpersprache_decoder_screen.dart';

Future<void> _zeige(WidgetTester t, Widget seite) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 5000);
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    key: UniqueKey(),
    home: MediaQuery(
      data: const MediaQueryData(
          size: Size(360, 5000), textScaler: TextScaler.linear(1.3)),
      child: seite,
    ),
  ));
  await t.pump(const Duration(milliseconds: 400));
  expect(t.takeException(), isNull);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('18 Zeichen mit Quelle, Grenze und sauberer Sprache', () {
    expect(koerperZeichen, hasLength(18));
    expect({for (final z in koerperZeichen) z.id}, hasLength(18));
    final verboten = RegExp(r'–|—|--|verbäpfeln|Käfer|bodenwarts|Sympatie'
        r'|erhöhrt|erhohte|Gewoohnheit|Prasentation|Abwartsint|Grosse|Fuss\b'
        r'|30 %|Dominanzposition|Rapport');
    for (final z in koerperZeichen) {
      expect(koerperGruppen, contains(z.gruppe));
      expect(z.kann, isNotEmpty, reason: z.id);
      expect(z.grenze.length, greaterThan(30), reason: z.id);
      expect(Uri.parse(z.quelle.url).scheme, 'https', reason: z.id);
      expect(
          verboten.hasMatch(
              '${z.name} ${z.kurz} ${z.kann} ${z.grenze} ${z.tipp}'),
          isFalse,
          reason: z.id);
      if (z.bild case final b?) {
        expect(File('pages_extra/${b.datei}').existsSync(), isTrue);
      } else {
        expect(z.kiText, startsWith('Nachgestellt mit KI: '), reason: z.id);
      }
    }
    for (final g in koerperGruppen) {
      expect(koerperZeichen.any((z) => z.gruppe == g), isTrue, reason: g);
    }
    for (final l in landZeichen) {
      expect(Uri.parse(l.quelle.url).scheme, 'https');
    }
  });

  test('jedes Bild im Quiz ist da', () {
    for (final f in gesichtFragen) {
      expect(File('pages_extra/${f.datei}').existsSync(), isTrue,
          reason: f.datei);
      expect(f.richtig, inInclusiveRange(0, f.antworten.length - 1));
    }
  });

  testWidgets('Liste, Suche und Zeichen passen auf 360 px', (t) async {
    await _zeige(t, const KoerperspracheDecoderScreen());
    await t.enterText(find.byType(TextField), 'pupille');
    await t.pump();
    expect(find.text('Große Pupillen'), findsOneWidget);
    expect(find.text('Blickkontakt'), findsNothing);
    for (final z in koerperZeichen) {
      await _zeige(t, KoerperZeichenScreen(z));
      expect(find.text(z.grenze), findsOneWidget);
    }
  });

  testWidgets('das Quiz zählt richtige Antworten', (t) async {
    await _zeige(t, const GesichterQuizScreen());
    for (final f in gesichtFragen) {
      await t.tap(find.text(f.antworten[f.richtig]));
      await t.pump();
      expect(find.text(f.erklaerung), findsOneWidget);
      await t.tap(find.text('Weiter'));
      await t.pump();
    }
    final n = gesichtFragen.length;
    expect(find.textContaining('$n von $n'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
