import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/lehre/lehre_48_gesetze.dart';
import 'package:weltenbibliothek/data/lehre/lehre_katalog.dart';
import 'package:weltenbibliothek/screens/shared/lehre_screens.dart';

void main() {
  test('every teaching has a unique id and a known world', () {
    final ids = alleLehren.map((l) => l.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final l in alleLehren) {
      expect(['materie', 'energie', 'vorhang', 'ursprung'], contains(l.world));
      expect(l.intro.trim(), isNotEmpty, reason: l.id);
      expect(l.lessons, isNotEmpty, reason: l.id);
    }
  });

  test('every lesson is complete', () {
    for (final l in alleLehren) {
      for (final k in l.lessons) {
        final where = '${l.id}: ${k.title}';
        expect(k.title.trim(), isNotEmpty, reason: where);
        expect(k.kern.trim(), isNotEmpty, reason: where);
        expect(k.erklaerung.length, greaterThan(80), reason: where);
        expect(k.schritte.length, inInclusiveRange(2, 6), reason: where);
        expect(k.beispiel.trim(), isNotEmpty, reason: where);
        expect(k.uebung.trim(), isNotEmpty, reason: where);
      }
    }
  });

  test('every lesson about power and influence says how to protect yourself',
      () {
    for (final l in lehrenDerWelt('vorhang')) {
      for (final k in l.lessons) {
        expect(k.schutz?.trim(), isNotEmpty, reason: '${l.id}: ${k.title}');
      }
    }
  });

  test('the 48 laws are all there, in order', () {
    expect(lehre48Gesetze.lessons.length, 48);
    for (var i = 0; i < 48; i++) {
      expect(lehre48Gesetze.lessons[i].title, startsWith('Gesetz ${i + 1}:'));
    }
  });

  test('each world has its own shelf, nothing twice', () {
    final seen = <String>{};
    for (final w in ['materie', 'energie', 'vorhang', 'ursprung']) {
      final ls = lehrenDerWelt(w);
      expect(ls, isNotEmpty, reason: w);
      for (final l in ls) {
        expect(seen.add(l.title), isTrue, reason: l.title);
      }
    }
  });

  test('full text parser reads chapters and skips broken ones', () {
    final k = parseVolltext(
        '{"chapters":[{"title":"Erstes","text":"A"},{"title":"x"},'
        '{"text":"B"}]}');
    expect(k.length, 2);
    expect(k.first.title, 'Erstes');
    expect(k.last.title, '');
    expect(parseVolltext('{"x":1}'), isEmpty);
  });

  test('old copies of corrected texts are recognised', () {
    expect(istKorrigiert('{"title": "A", "rev": 2}'), isTrue);
    expect(istKorrigiert('{"title": "A", "rev": 1}'), isFalse);
    expect(istKorrigiert('{"title": "A"}'), isFalse);
  });

  test('corrected texts are in the project without remains of the scan', () {
    for (final id in korrigierteTexte) {
      final raw = File('assets/bibliothek/$id.json').readAsStringSync();
      expect(istKorrigiert(raw), isTrue, reason: id);
      final text = parseVolltext(raw).map((k) => k.text).join('\n');
      for (final rest in [RegExp('[|~•■\\\\]'), RegExp(r'\bvnd\b')]) {
        expect(rest.firstMatch(text)?[0], isNull, reason: id);
      }
      expect(RegExp(r'\b(Theile?|giebt|seyn)\b').allMatches(text).length,
          lessThan(3),
          reason: id);
    }
  });
}
