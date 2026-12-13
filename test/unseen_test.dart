import 'package:flutter_test/flutter_test.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:weltenbibliothek/data/unseen.dart';
import 'package:weltenbibliothek/data/unseen_archive.dart';
import 'package:weltenbibliothek/data/unseen_world.dart';
import 'package:weltenbibliothek/data/vorhang/haunted_texts.dart';
import 'package:weltenbibliothek/data/vorhang/raetsel.dart';
import 'package:weltenbibliothek/widgets/karten/karten_ort_seite.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_archive_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_people_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_world_screen.dart';

void main() {
  test('search finds places, beings and reports', () {
    expect(
        findUnseen('untersberg').map((e) => e.title), contains('Untersberg'));
    expect(findUnseen('Banshee').first.photo, 'assets/ghosts/banshee.webp');
    expect(findUnseen('gibtesnicht'), isEmpty);
  });

  test('every place has a position on the map', () {
    for (final p in unseenPlaces) {
      expect(p.lat, inInclusiveRange(-90, 90), reason: p.title);
      expect(p.lon, inInclusiveRange(-180, 180), reason: p.title);
    }
  });

  test('questions find fitting entries, unknown words find none', () {
    expect(askUnseen('Was ist eine Banshee?').first.title, 'Banshee');
    expect(askUnseen('Warum kommt der Rattenfänger?').first.title,
        'Rattenfänger von Hameln');
    expect(askUnseen('Quantencomputer'), isEmpty);
  });

  test('every haunted place has its own words', () {
    for (final p in hauntedPins) {
      expect((hauntedTexts[p.article] ?? '').length, greaterThan(50),
          reason: p.article);
    }
    expect(hauntedTexts, hasLength(hauntedPins.length));
  });

  test('riddles lie on the map and the case changes every week', () {
    final ids = [
      for (final b in raetselBereiche)
        for (final t in b.themen) t.id,
    ];
    expect(raetselOrte.map((o) => o.id).toList(), ids);
    expect(ids.every((id) => aktenThema(id) != null), isTrue);
    final monday = DateTime(2026, 12, 14);
    expect(caseOfTheWeek(monday), caseOfTheWeek(DateTime(2026, 12, 20)));
    expect(caseOfTheWeek(monday), isNot(caseOfTheWeek(DateTime(2026, 12, 21))));
    final year = {
      for (var w = 0; w < 30; w++)
        caseOfTheWeek(monday.add(Duration(days: 7 * w))),
    };
    expect(year.length, greaterThan(25));
  });

  test('cases of Materie are found by name', () {
    for (final n in const [
      'Roswell UFO Crash - New Mexico',
      'Betty & Barney Hill UFO-Entführung - New Hampshire',
      'Area 51 Gründung - Nevada',
    ]) {
      expect(kartenOrtFinden('materie', n), isNotNull, reason: n);
    }
  });

  test('ghost hour is on Friday at ten', () {
    // Tuesday, Friday before, during and after the talk.
    expect(nextGhostHour(DateTime(2026, 12, 8)), DateTime(2026, 12, 11, 22));
    expect(
        nextGhostHour(DateTime(2026, 12, 11, 9)), DateTime(2026, 12, 11, 22));
    expect(nextGhostHour(DateTime(2026, 12, 11, 22, 30)),
        DateTime(2026, 12, 11, 22));
    expect(nextGhostHour(DateTime(2026, 12, 11, 23, 30)),
        DateTime(2026, 12, 18, 22));
  });

  test('reads the newest Kp value in both formats of NOAA', () {
    expect(
        latestKp([
          {'time_tag': 'a', 'Kp': 1.0},
          {'time_tag': 'b', 'Kp': 4.33},
        ]),
        4.33);
    expect(
        latestKp([
          ['time_tag', 'Kp'],
          ['b', '2.67'],
        ]),
        2.67);
  });

  test('each title stands once, only shared legends are in two lists', () {
    final titles = findUnseen('').map((e) => e.title).toList();
    expect(titles.toSet().length, titles.length);
    for (final e in unseenLegendPlaces) {
      expect(unseenPlaces, contains(e));
      expect(unseenLegends, contains(e));
    }
  });

  test('related entries and dossiers exist', () {
    final titles = findUnseen('').map((e) => e.title).toSet();
    for (final g in unseenVerwandt) {
      for (final t in g) {
        expect(titles, contains(t));
      }
    }
    unseenAkte.forEach((t, id) {
      expect(titles, contains(t));
      expect(aktenThema(id), isNotNull, reason: id);
    });
  });

  test('every being and every case has exactly one kind', () {
    void check(Map<String, List<String>> kinds, List<UnseenEntry> entries) {
      final all = [for (final k in kinds.values) ...k];
      expect(all.toSet().length, all.length);
      expect(all.toSet(), entries.map((e) => e.title).toSet());
    }

    check(unseenArten, unseenBeings);
    check(unseenFallArten, unseenCases);
  });

  test('sources are https and no text passes a verdict', () {
    final verdict = RegExp(
        r'\b(belegt|unbelegt|umstritten|widerlegt|Gerücht)\b',
        caseSensitive: false);
    for (final e in findUnseen('')) {
      for (final q in e.quellen) {
        expect(q.url, startsWith('https://'), reason: e.title);
      }
      final text = '${e.told} ${e.known} ${e.pro ?? ''}';
      expect(verdict.hasMatch(text.replaceAll('das Gerücht durch ganz', '')),
          isFalse,
          reason: e.title);
    }
    for (final e in [...unseenNearDeath, ...unseenMore, ...unseenCalm]) {
      expect(e.quellen, isNotEmpty, reason: e.title);
    }
  });

  test('quiz, files and sounds of the archive', () {
    expect(
        archivePictures.where((p) => p.quiz).length, greaterThanOrEqualTo(25));
    expect(archiveFiles.length, 20);
    expect({for (final f in archiveFiles) f.seite(0)}.length, 20);
    for (final p in archivePictures) {
      if (p.asset.startsWith('vorhang/')) {
        final f = File('pages_extra/${p.asset}');
        expect(f.existsSync(), isTrue, reason: p.asset);
        expect(f.lengthSync(), lessThan(260 * 1024), reason: p.asset);
      }
    }
  });

  for (final (name, screen) in <(String, Widget)>[
    (
      'beings',
      const UnseenListScreen(
          title: 'Lexikon der Wesen', entries: unseenBeings, arten: unseenArten)
    ),
    ('file', ArchiveReadScreen(item: archiveFiles.first)),
    ('entry', UnseenEntryScreen(entry: unseenMore.first)),
  ]) {
    testWidgets('$name fits 360 px and large type', (t) async {
      t.view.physicalSize = const Size(360, 780);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
              size: Size(360, 780), textScaler: TextScaler.linear(1.3)),
          child: screen,
        ),
      ));
      await t.pump(const Duration(seconds: 1));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 20));
    });
  }

  test('beings in the comparison lie on the map', () {
    for (final g in sameBeings) {
      for (final b in g.beings) {
        expect(b.$2, inInclusiveRange(-90, 90), reason: b.$1);
        expect(b.$3, inInclusiveRange(-180, 180), reason: b.$1);
      }
    }
  });
}
