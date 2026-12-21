import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/kaffeesatz.dart';
import 'package:weltenbibliothek/services/energie/kaffeesatz.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const tasse = Tasse(.5, .5, .4, 0);
  TassenMarke marke(String form, double x, double y, {bool deutlich = false}) =>
      TassenMarke(tassenForm(form)!, x, y, deutlich: deutlich);

  test('lexicon: more than 80 shapes, no word twice', () {
    expect(tassenFormen.length, greaterThanOrEqualTo(80));
    final worte = <String>{};
    for (final f in tassenFormen) {
      expect(f.sinn.endsWith('.'), isTrue, reason: f.name);
      for (final w in [
        f.name,
        if (f.auch.isNotEmpty) ...f.auch.split(' '),
      ]) {
        expect(worte.add(w.toLowerCase()), isTrue, reason: w);
        expect(tassenForm(w), f);
      }
    }
    expect(tassenForm(' vögel ')?.name, 'Vogel');
    expect(tassenForm(''), isNull);
    expect(tassenForm('Raumschiff'), isNull);
  });

  test('sources are https', () {
    for (final u in [...tassenQuellen.values, ...wachsQuellen.values]) {
      expect(u, startsWith('https://'));
    }
  });

  test('depth in the cup is time', () {
    expect(marke('Herz', .5, .5).hoehe(tasse, 1), TassenHoehe.boden);
    expect(marke('Herz', .74, .5).hoehe(tasse, 1), TassenHoehe.wand);
    expect(marke('Herz', .87, .5).hoehe(tasse, 1), TassenHoehe.rand);
    expect(marke('Herz', .99, .5).hoehe(tasse, 1), TassenHoehe.ausserhalb);
    // On a tall photo the same step down is longer.
    expect(marke('Herz', .5, .65).hoehe(tasse, 1), TassenHoehe.boden);
    expect(marke('Herz', .5, .65).hoehe(tasse, 1.5), TassenHoehe.wand);
  });

  test('beside the handle', () {
    expect(marke('Herz', .8, .55).amHenkel(tasse, 1), isTrue);
    expect(marke('Herz', .2, .5).amHenkel(tasse, 1), isFalse);
    final oben = tasse.mit(henkel: 1.5 * math.pi);
    expect(marke('Herz', .5, .15).amHenkel(oben, 1), isTrue);
    // The very middle belongs to no side.
    expect(marke('Herz', .52, .5).amHenkel(tasse, 1), isFalse);
  });

  test('the reading goes from soon to far', () {
    final d = TassenDeutung.von(
        SatzArt.kaffeesatz,
        [
          marke('Anker', .5, .5),
          marke('Vogel', .86, .5),
          marke('Wolke', .5, .75, deutlich: true),
        ],
        tasse,
        1);
    expect(d.saetze.map((s) => s.marke.form.name), ['Vogel', 'Wolke', 'Anker']);
    expect(d.saetze.first.wo, 'am Rand, beim Henkel');
    expect(d.saetze.first.text, contains('Das ist bald.'));
    expect(d.ganzes, contains('Die Wolken schwächen'));
    // The clear sign counts twice: 1 + 1 - 2.
    expect(d.ganzes, contains('halten sich die Waage'));
    expect(d.heisst, contains('Wolke'));
  });

  test('wax knows no cup', () {
    final d =
        TassenDeutung.von(SatzArt.wachs, [marke('Herz', .1, .1)], tasse, 1);
    expect(d.saetze.single.wo, '');
    expect(d.saetze.single.text, isNot(contains('Henkel')));
    expect(d.ganzes, startsWith('Du hast ein Zeichen gefunden.'));
  });

  test('keep, read, delete', () async {
    final l = TassenLesung(
      id: '1',
      am: DateTime(2026, 12, 21, 10),
      art: SatzArt.kaffeesatz,
      foto: '/x.jpg',
      seiten: 1.25,
      tasse: tasse,
      marken: [marke('Rose', .3, .4, deutlich: true)],
      frage: 'Wie geht es weiter?',
    );
    await TassenBuch.sichere(l);
    await TassenBuch.sichere(l);
    final g = (await TassenBuch.alle()).single;
    expect(g.marken.single.form.name, 'Rose');
    expect(g.marken.single.deutlich, isTrue);
    expect(g.seiten, 1.25);
    expect(g.tasse.r, .4);
    expect(g.frage, l.frage);
    await TassenBuch.loesche('1');
    expect(await TassenBuch.alle(), isEmpty);
  });

  group('picture help', () {
    http.Response antwort(Object m, [int code = 200]) =>
        http.Response.bytes(utf8.encode(jsonEncode(m)), code,
            headers: {'content-type': 'application/json'});

    test('sends the kind and sorts the answer', () async {
      late Map<String, dynamic> body;
      final h = await BildHilfe.frage(
        SatzArt.wachs,
        [1, 2, 3],
        'abc',
        client: MockClient((r) async {
          body = jsonDecode(r.body) as Map<String, dynamic>;
          expect(r.headers['Authorization'], 'Bearer abc');
          return antwort({
            'formen': [
              {'name': 'Vögel', 'x': .2, 'y': .3},
              {'name': 'Raumschiff', 'x': .5, 'y': .5},
            ],
          });
        }),
      );
      expect(body['art'], 'wachs');
      expect(body['imageBase64'], base64Encode([1, 2, 3]));
      expect(h.marken.single.form.name, 'Vogel');
      expect(h.unbekannt, ['Raumschiff']);
    });

    test('plain words when it does not work', () async {
      Future<String> text(http.Response r) async {
        try {
          await BildHilfe.frage(SatzArt.kaffeesatz, [1], '',
              client: MockClient((_) async => r));
        } on BildHilfeFehler catch (e) {
          return e.text;
        }
        return '';
      }

      expect(await text(antwort({}, 429)), contains('eine Minute'));
      expect(await text(antwort({}, 503)), contains('ausgelastet'));
      expect(await text(antwort({}, 500)), contains('selbst'));
      // A server that only knows stones.
      expect(await text(antwort({'name': 'Quarz'})), contains('nicht bereit'));
    });
  });
}
