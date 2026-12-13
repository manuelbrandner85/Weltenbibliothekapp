import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/buecher/buch_katalog.dart';
import 'package:weltenbibliothek/screens/wissen/buecher/regal.dart';

double _kontrast(Buch b) {
  final a = b.praegung.computeLuminance() + 0.05;
  final c = b.grund.computeLuminance() + 0.05;
  return a > c ? a / c : c / a;
}

void main() {
  test('every book has its own id that fits into an address', () {
    final ids = buchKatalog.map((b) => b.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    for (final id in ids) {
      expect(id, matches(r'^[a-z0-9_]+$'));
      expect(buchMitId(id)!.id, id);
    }
    expect(buchMitId('mat_book_001'), isNull);
  });

  test('every field is filled in', () {
    for (final b in buchKatalog) {
      for (final t in [b.titel, b.ruecken, b.autor, b.jahr, b.gruppe]) {
        expect(t.trim(), isNotEmpty, reason: b.id);
        expect(t, t.trim(), reason: b.id);
      }
      expect(
        const ['materie', 'energie', 'vorhang', 'ursprung'],
        contains(b.welt),
      );
      expect(b.zeichen, greaterThan(10000), reason: b.id);
      expect(b.ruecken.length, lessThan(40), reason: b.id);
      // Exactly one source, and an address that can be opened.
      final quellen = [b.gutenberg, b.wikisource, b.zeno].nonNulls;
      expect(quellen, hasLength(1), reason: b.id);
      expect(Uri.parse(b.quelleUrl).scheme, startsWith('http'), reason: b.id);
      expect(b.quelleUrl, isNot(contains('null')));
      expect(b.einordnung.length, inInclusiveRange(80, 700), reason: b.id);
    }
  });

  test('no world is without books, the groups keep all of them', () {
    for (final w in const ['materie', 'energie', 'vorhang', 'ursprung']) {
      final alle = buecherDerWelt(w);
      expect(alle, isNotEmpty);
      expect(
        buecherNachGruppe(w).values.expand((l) => l).toSet(),
        alle.toSet(),
      );
    }
  });

  test('title and author stand out from the binding', () {
    for (final b in buchKatalog) {
      expect(_kontrast(b), greaterThanOrEqualTo(3), reason: b.id);
    }
  });

  test('every spine is wide enough for a thumb, long books are thicker', () {
    for (final b in buchKatalog) {
      expect(rueckendicke(b, 360 / RegalBild.breite), greaterThanOrEqualTo(48));
    }
    final sortiert = [...buchKatalog]
      ..sort((a, b) => a.zeichen.compareTo(b.zeichen));
    expect(
      rueckendicke(sortiert.last, 0.3),
      greaterThan(rueckendicke(sortiert.first, 0.3)),
    );
  });

  test('search finds title and author together', () {
    final b = buchMitId('darwin_arten')!;
    expect(b.passtZu('darwin'), isTrue);
    expect(b.passtZu('  ARTEN Darwin '), isTrue);
    expect(b.passtZu('darwin zauberberg'), isFalse);
  });
}
