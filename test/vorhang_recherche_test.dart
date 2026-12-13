import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/vorhang/begriffe.dart';
import 'package:weltenbibliothek/data/vorhang/gespraeche.dart';
import 'package:weltenbibliothek/data/vorhang/mappen.dart';
import 'package:weltenbibliothek/screens/vorhang/gespraech_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/vorhang_research_tab.dart';

final _verboten =
    RegExp(r'–|—|--|reclaim|belegt|umstritten|Gerücht|garantiert|heilt');

Future<void> _zeige(WidgetTester t, Widget seite) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 3000);
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    key: UniqueKey(),
    home: MediaQuery(
      data: const MediaQueryData(
          size: Size(360, 3000), textScaler: TextScaler.linear(1.3)),
      child: seite,
    ),
  ));
  await t.pump(const Duration(milliseconds: 400));
  expect(t.takeException(), isNull);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('24 Begriffe zeigen auf Lektionen, die es gibt', () {
    expect(vorhangBegriffe, hasLength(24));
    expect({for (final b in vorhangBegriffe) b.name}, hasLength(24));
    final sql = [
      for (final n in const [
        '57_lektionen_vorhang_1',
        '58_lektionen_vorhang_2'
      ])
        File('supabase/migrations/20261213_v1$n.sql').readAsStringSync(),
    ].join();
    for (final b in vorhangBegriffe) {
      expect(sql, contains('"code": "${b.lektion}"'), reason: b.name);
      expect(_verboten.hasMatch(b.text), isFalse, reason: b.name);
    }
    expect(vorhangBegriffe.map((b) => b.text).join(), contains('siebten'));
  });

  test('sieben Mappen mit Bild, Schutz und Frage', () {
    expect(vorhangMappen.themen, hasLength(7));
    for (final m in vorhangMappen.themen) {
      expect(m.titelbild, isNotNull, reason: m.id);
      expect(m.frage, isNotEmpty, reason: m.id);
      expect([for (final a in m.abschnitte) a.titel],
          contains('So schützt du dich'));
      for (final text in [
        m.erzaehlt,
        m.unterlagen,
        for (final a in m.abschnitte) a.text,
      ]) {
        expect(_verboten.hasMatch(text), isFalse, reason: m.id);
      }
    }
  });

  test('jedes Gespräch hat je Schritt genau eine klare Antwort', () {
    expect({for (final g in vorhangGespraeche) g.id},
        hasLength(vorhangGespraeche.length));
    for (final g in vorhangGespraeche) {
      expect(g.schritte.length, greaterThanOrEqualTo(2), reason: g.id);
      for (final s in g.schritte) {
        expect(s.antworten, hasLength(3), reason: s.satz);
        expect(s.antworten.where((a) => a.klar), hasLength(1), reason: s.satz);
        for (final a in s.antworten) {
          expect(
              _verboten.hasMatch('${s.satz} ${a.sagen} ${a.folge}'), isFalse);
        }
      }
    }
  });

  testWidgets('ein Gespräch lässt sich bis zum Ende spielen', (t) async {
    final g = vorhangGespraeche.first;
    await _zeige(t, const GespraecheScreen());
    await _zeige(t, GespraechScreen(g));
    for (final s in g.schritte) {
      expect(find.text('Weiter'), findsNothing);
      await t.tap(find.text(s.antworten.first.sagen));
      await t.pump();
      expect(find.textContaining(s.antworten.first.folge), findsOneWidget);
      await t.tap(find.text('Weiter'));
      await t.pump();
    }
    expect(find.text(g.merke), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('ein Begriff passt auf ein schmales Handy', (t) async {
    await _zeige(t, BegriffScreen(vorhangBegriffe.first));
    expect(find.text('Zur Lektion mit Beispielen und Quellen'), findsOneWidget);
  });
}
