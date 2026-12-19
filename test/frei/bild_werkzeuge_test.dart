// Image workshop on the device (Weltenbibliothek 7.0, items 11-14).

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:weltenbibliothek/services/frei/bild_werkzeuge.dart';

/// White picture with a red square in the middle.
Rgba _testBild({int w = 40, int h = 30}) {
  final b = Rgba.leer(w, h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = b.index(x, y);
      final mitte = x >= 15 && x < 25 && y >= 10 && y < 20;
      b.daten[i] = 255;
      b.daten[i + 1] = mitte ? 0 : 255;
      b.daten[i + 2] = mitte ? 0 : 255;
      b.daten[i + 3] = 255;
    }
  }
  return b;
}

List<int> _px(Rgba b, int x, int y) =>
    b.daten.sublist(b.index(x, y), b.index(x, y) + 4);

void main() {
  test('load and save round trip keeps the pixels', () {
    final png = alsPng(_testBild());
    final b = bildLaden(png);
    expect(b.breite, 40);
    expect(b.hoehe, 30);
    expect(_px(b, 20, 15), [255, 0, 0, 255]);
    expect(_px(b, 2, 2), [255, 255, 255, 255]);
  });

  test('large photos are made smaller for the workshop', () {
    final gross = img.Image(width: 3200, height: 800);
    final b = bildLaden(Uint8List.fromList(img.encodePng(gross)));
    expect(b.breite, kArbeitsSeite);
    expect(b.hoehe, 400);
  });

  test('broken files give a German error', () {
    expect(() => bildLaden(Uint8List.fromList([1, 2, 3])),
        throwsA(isA<BildFehler>()));
  });

  test('sliders, filters and geometry', () {
    final b = _testBild();
    expect(anpassen(b, const Anpassung()).daten, b.daten);
    final heller = anpassen(b, const Anpassung(helligkeit: 50));
    expect(_px(heller, 20, 15)[1], greaterThan(0));
    final grau = filtern(b, BildFilter.schwarzweiss);
    final p = _px(grau, 20, 15);
    expect(p[0], p[1]);
    expect(p[1], p[2]);
    expect(_px(filtern(b, BildFilter.negativ), 2, 2), [0, 0, 0, 255]);

    final gedreht = drehen(b);
    expect(gedreht.breite, 30);
    expect(gedreht.hoehe, 40);
    expect(spiegeln(spiegeln(b)).daten, b.daten);
    final q = zuschneiden(b, 1, 1);
    expect(q.breite, 30);
    expect(q.hoehe, 30);
    final klein = verkleinernRgba(b, 20);
    expect(klein.breite, 20);
    expect(klein.hoehe, 15);
  });

  test('shrinking reports real sizes', () {
    final png = alsPng(_testBild(w: 400, h: 300));
    final r = verkleinern(VerkleinerAuftrag(png, 200, 70, BildFormat.jpg));
    expect(r.breite, 200);
    expect(r.hoehe, 150);
    expect(r.bytes.take(2), [0xFF, 0xD8]); // JPEG starts with FF D8
    expect(groesseText(1536), contains('KB'));
  });

  test('cut out removes the even background and keeps the object', () {
    final r = freistellen(FreistellAuftrag(_testBild(), 30));
    expect(_px(r, 1, 1)[3], 0);
    expect(_px(r, 20, 15)[3], 255);
    expect(durchsichtigAnteil(r), closeTo(1 - 100 / 1200, 0.05));
  });

  test('tapping removes only the touched area', () {
    final r =
        freistellen(FreistellAuftrag(_testBild(), 30, punktX: 20, punktY: 15));
    expect(_px(r, 20, 15)[3], 0);
    expect(_px(r, 1, 1)[3], 255);
  });

  test('paint away fills the marked spot from its surroundings', () {
    final b = _testBild();
    final maske = maskeAusPunkten(40, 30, [20, 15], 8);
    final r = wegmalen(WegmalAuftrag(b, maske));
    final p = _px(r, 20, 15);
    expect(p[1], greaterThan(200)); // red spot is now (almost) white
    expect(p[2], greaterThan(200));
    expect(() => wegmalen(WegmalAuftrag(b, Uint8List(5))),
        throwsA(isA<BildFehler>()));
  });
}
