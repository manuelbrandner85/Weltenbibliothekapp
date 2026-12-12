import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/wissen/buecher/seitenumbruch.dart';
import 'package:weltenbibliothek/services/buecher_service.dart';

const _satz = 'Es war im Herbst des Jahres, als der Wanderer das alte Haus am '
    'Rande des Waldes fand, und niemand wusste, wer dort gewohnt hatte. ';

/// Every kind of block, short and long ones, marks and a verse with breaks.
BuchKapitel _kapitel({bool mitTitel = true, int absaetze = 12}) {
  final bloecke = [
    BuchBlock('p', (_satz * 6).trim(), const [3, 6, 60, 72]),
    for (var i = 0; i < absaetze; i++)
      BuchBlock('p', '$i ${(_satz * (1 + i % 5)).trim()}'),
    const BuchBlock('h', 'Vom Wege durch den Wald'),
    BuchBlock('p', (_satz * 3).trim()),
    const BuchBlock(
      'v',
      'Über allen Gipfeln\nIst Ruh,\nIn allen Wipfeln\nSpürest du\n'
          'Kaum einen Hauch;',
    ),
    BuchBlock('q', (_satz * 2).trim()),
    const BuchBlock('p', 'Ja.'),
    BuchBlock('n', '* ${(_satz * 2).trim()}'),
  ];
  return BuchKapitel(
    titel: mitTitel ? 'Erstes Kapitel\nDas alte Haus' : '',
    ebene: 1,
    bloecke: bloecke,
    start: 0,
    zeichen: bloecke.fold(0, (n, b) => n + b.text.length + 1),
  );
}

void _pruefe(KapitelSatz satz) {
  final k = satz.kapitel;
  // Without a gap and without an overlap from the first to the last character.
  expect(satz.seiten.first.start, 0);
  for (var i = 1; i < satz.seiten.length; i++) {
    expect(satz.seiten[i].start, satz.seiten[i - 1].ende, reason: 'page $i');
  }
  expect(satz.seiten.last.ende, k.zeichen);

  String ohneUmbruch(Iterable<String> t) => t.join().replaceAll('\n', '');
  expect(
    ohneUmbruch([
      for (var i = 0; i < satz.seiten.length; i++) satz.seitentext(i),
    ]),
    ohneUmbruch(k.bloecke.map((b) => b.text)),
  );

  for (final s in satz.seiten) {
    expect(s.zeilen, greaterThan(0));
    expect(s.unterkante, lessThanOrEqualTo(satz.spiegel.hoehe + 0.5));
  }

  // Every character is really painted, inside the page it belongs to.
  final ganz = k.bloecke.map((b) => b.text).join('\n');
  for (var c = 2; c < ganz.length; c += 5) {
    if (ganz[c].trim().isEmpty) continue;
    final seite = satz.seiten[satz.seiteMit(c)];
    expect(c, inInclusiveRange(seite.start, seite.ende - 1));
    final rahmen = seite.rahmen(satz, c, c + 1);
    expect(rahmen, isNotEmpty, reason: 'character $c "${ganz[c]}"');
    for (final r in rahmen) {
      expect(r.top, greaterThanOrEqualTo(-1));
      expect(r.bottom, lessThanOrEqualTo(satz.spiegel.hoehe + 1.5));
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final groesse in LeseEinstellung.groessen) {
    for (final (breite, hoehe) in [(306.0, 560.0), (600.0, 900.0)]) {
      test('complete at size $groesse on $breite x $hoehe', () {
        _pruefe(
          KapitelSatz.jetzt(
            _kapitel(),
            Satzspiegel(breite: breite, hoehe: hoehe, groesse: groesse),
          ),
        );
      });
    }
  }

  test('a very small page and a chapter without title', () {
    _pruefe(
      KapitelSatz.jetzt(
        _kapitel(mitTitel: false),
        const Satzspiegel(breite: 220, hoehe: 160, groesse: 16),
      ),
    );
  });

  test('a heading never stands alone at the foot of a page', () {
    for (var n = 1; n < 14; n++) {
      final k = _kapitel(absaetze: n);
      final satz = KapitelSatz.jetzt(
        k,
        const Satzspiegel(breite: 306, hoehe: 560, groesse: 16),
      );
      final h = k.bloecke.indexWhere((b) => b.art == 'h');
      final ende = k.bloecke
          .take(h + 1)
          .fold<int>(0, (a, b) => a + b.text.length + 1);
      expect(satz.seiten.map((s) => s.ende), isNot(contains(ende)));
    }
  });

  test('a place is found again with other letters', () {
    final k = _kapitel();
    for (final g in [16.0, 23.5, 30.0]) {
      final satz = KapitelSatz.jetzt(
        k,
        Satzspiegel(breite: 306, hoehe: 560, groesse: g),
      );
      for (final c in [0, 400, 1500, k.zeichen - 1]) {
        final s = satz.seiten[satz.seiteMit(c)];
        expect(c, inInclusiveRange(s.start, math.max(s.start, s.ende - 1)));
      }
    }
  });

  test('a chapter with a heading only has one page', () {
    final satz = KapitelSatz.jetzt(
      const BuchKapitel(
        titel: 'Zweiter Teil',
        ebene: 1,
        bloecke: [],
        start: 0,
        zeichen: 0,
      ),
      const Satzspiegel(breite: 306, hoehe: 560, groesse: 19),
    );
    expect(satz.seiten, hasLength(1));
    expect(satz.seitentext(0), '');
  });

  test('set in portions the result is the same', () async {
    const spiegel = Satzspiegel(breite: 306, hoehe: 560, groesse: 19);
    final k = _kapitel(absaetze: 60);
    final ganz = KapitelSatz.jetzt(k, spiegel);
    final teile = await KapitelSatz.nachUndNach(k, spiegel);
    expect(
      teile!.seiten.map((s) => s.start),
      ganz.seiten.map((s) => s.start),
    );
  });
}
