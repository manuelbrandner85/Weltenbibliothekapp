import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/sigillen.dart';
import 'package:weltenbibliothek/services/energie/sigillen.dart';

/// Distance between two lines, 0 when they cross.
double _naehe(Strich a, Strich b) {
  var d = double.infinity;
  for (final p in a) {
    final n = abstand(p, b);
    if (n < d) d = n;
  }
  for (final p in b) {
    final n = abstand(p, a);
    if (n < d) d = n;
  }
  double kreuz(Offset o, Offset p, Offset q) =>
      (p.dx - o.dx) * (q.dy - o.dy) - (p.dy - o.dy) * (q.dx - o.dx);
  for (var i = 1; i < a.length; i++) {
    for (var j = 1; j < b.length; j++) {
      final p = a[i - 1], q = a[i], r = b[j - 1], s = b[j];
      if (kreuz(p, q, r) * kreuz(p, q, s) < 0 &&
          kreuz(r, s, p) * kreuz(r, s, q) < 0) {
        return 0;
      }
    }
  }
  return d;
}

bool _verbunden(List<Strich> z) {
  final da = {0};
  var neu = true;
  while (neu) {
    neu = false;
    for (var i = 0; i < z.length; i++) {
      if (!da.contains(i) && da.any((j) => _naehe(z[i], z[j]) < .004)) {
        da.add(i);
        neu = true;
      }
    }
  }
  return da.length == z.length;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('letters: once each, umlauts written out, vowels on request', () {
    expect(sigillenBuchstaben('Grün, 3 Süße!').join(), 'GRUENSUESSE');
    expect(sigillenRest('Mir geht es gut').join(), 'MIRGEHTSU');
    expect(sigillenRest('Mir geht es gut', ohneVokale: true).join(), 'MRGHTS');
    expect(sigillenRest('Au', ohneVokale: true).join(), 'AU');
    expect(sigillenRest('123'), isEmpty);
  });

  test('every single letter has a sign', () {
    for (final c in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('')) {
      for (final art in SigillenArt.values) {
        final z = sigillenZeichen([c], art, 1);
        expect(z, isNotEmpty, reason: '$c $art');
        expect(_verbunden(z), isTrue, reason: '$c $art');
      }
    }
  });

  test('signs are connected, fit in and differ', () {
    for (final satz in [
      'Ich finde eine Arbeit, die mir Freude macht',
      'Ich vertraue mir',
      'Quer durch Sylt fahren wir vergnügt',
    ]) {
      final b = sigillenRest(satz, ohneVokale: true);
      for (final art in SigillenArt.values) {
        final bilder = <String>{};
        for (var saat = 0; saat < 8; saat++) {
          final z = sigillenZeichen(b, art, saat);
          expect(_verbunden(z), isTrue, reason: '$satz $art $saat');
          for (final p in z.expand((s) => s)) {
            expect(p.dx, inInclusiveRange(-.001, 1.001));
            expect(p.dy, inInclusiveRange(-.001, 1.001));
          }
          bilder.add('$z');
        }
        expect(bilder.length, greaterThan(5), reason: '$satz $art');
        expect(
            '${sigillenZeichen(b, art, 3)}', '${sigillenZeichen(b, art, 3)}');
      }
    }
  });

  test('the mirrored sign is symmetrical', () {
    final z = sigillenZeichen(
        sigillenRest('Ich vertraue mir'), SigillenArt.spiegel, 2);
    for (final p in z.expand((s) => s)) {
      final q = Offset(1 - p.dx, p.dy);
      expect(z.any((s) => abstand(q, s) < .01), isTrue);
    }
  });

  test('free ends', () {
    const kreuz = [
      [Offset(.5, 0), Offset(.5, 1)],
      [Offset(.5, .5), Offset(1, .5)],
    ];
    expect(sigillenEnden(kreuz),
        [const Offset(.5, 0), const Offset(.5, 1), const Offset(1, .5)]);
  });

  test('keep, rest, look back, delete', () async {
    final am = DateTime(2026, 12, 21, 10);
    final s = Sigille(
      id: 'a',
      am: am,
      wunsch: 'Ich vertraue mir',
      striche: sigillenZeichen(['V', 'T'], SigillenArt.stab, 1),
      material: SigillenMaterial.wachs,
    );
    expect(s.ruht(am), isFalse);
    expect(s.faellig(am), isFalse);
    await SigillenBuch.sichere(s);
    await SigillenBuch.sichere(
        s.mit(geladenAm: am, ruhtBis: DateTime(2026, 12, 28)));
    var g = (await SigillenBuch.alle()).single;
    expect(g.wunsch, s.wunsch);
    expect(g.material, SigillenMaterial.wachs);
    expect(g.striche.length, s.striche.length);
    expect((g.striche.first.first - s.striche.first.first).distance,
        lessThan(.002));
    expect(g.ruht(DateTime(2026, 12, 27, 23)), isTrue);
    expect(g.faellig(DateTime(2026, 12, 28)), isTrue);
    await SigillenBuch.sichere(
        g.mit(ergebnis: SigillenErgebnis.teils, rueckblick: 'Fast'));
    g = (await SigillenBuch.alle()).single;
    expect(g.faellig(DateTime(2027)), isFalse);
    expect(g.rueckblick, 'Fast');
    await SigillenBuch.loesche('a');
    expect(await SigillenBuch.alle(), isEmpty);
  });

  test('sources are https', () {
    expect(sigillenBuchUrl, startsWith('https://'));
    for (final s in sigillenGeschichte) {
      expect(s.url, startsWith('https://'));
    }
  });
}
