import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/data/tresor/tresor_archiv.dart';
import 'package:weltenbibliothek/services/tresor_archiv_service.dart';
import 'package:weltenbibliothek/services/tresor_service.dart';

http.Response _json(Object o, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(o)), status);

void main() {
  test('only the archive itself opens inside the page', () {
    expect(tresorArchivEigen('https://jmail.world/drive'), isTrue);
    expect(tresorArchivEigen('http://jmail.world/'), isFalse);
    expect(tresorArchivEigen('https://jmail.world.example.org/'), isFalse);
    expect(tresorArchivEigen('https://www.justice.gov/x.pdf'), isFalse);
    expect({for (final t in tresorArchivTeile) t.id}.length,
        tresorArchivTeile.length);
  });

  test('only the own script of the page load is heard, within bounds', () {
    Map<String, Object?> m(Object? z, Object? texte) =>
        {'z': z, 'id': 1, 'texte': texte};
    expect(tresorSeitenTexte(m('k', ['Hi']), 'k'), ['Hi']);
    expect(tresorSeitenTexte(m('x', ['Hi']), 'k'), isNull);
    expect(tresorSeitenTexte(m(null, ['Hi']), 'k'), isNull);
    expect(tresorSeitenTexte(m('k', [1]), 'k'), isNull);
    expect(tresorSeitenTexte(m('k', List.filled(21, 'a')), 'k'), isNull);
    expect(tresorSeitenTexte(m('k', ['a' * 60001]), 'k'), isNull);
    expect(tresorUebersetzerFuer('abc'), contains("zeichen = 'abc'"));
  });

  test('long passages are cut without losing a word', () {
    final text = List.generate(400, (i) => 'Satz Nummer $i endet.').join(' ');
    final teile = tresorTeileText(text);
    expect(teile.length, greaterThan(3));
    expect(teile.every((t) => t.length <= 1500), isTrue);
    expect(teile.join(' '), text);
    expect(tresorTeileText('x' * 3200).join(), 'x' * 3200);
    expect(tresorTeileText('😀' * 1600).join(), '😀' * 1600);
    expect(tresorTeileText('  '), isEmpty);
  });

  test('groups stay within the limits of the worker', () {
    final g = tresorGruppiere([for (var i = 0; i < 50; i++) 'a' * 1400]);
    expect(g.expand((x) => x).length, 50);
    for (final x in g) {
      expect(x.length, lessThanOrEqualTo(20));
      expect(x.fold<int>(0, (n, t) => n + t.length), lessThanOrEqualTo(5500));
    }
  });

  test('passages are asked for once and put together again', () async {
    final gefragt = <String>[];
    final s = TresorArchivService(
      kopf: () async => {'X-Supabase-Token': 't'},
      client: MockClient((r) async {
        expect(r.headers['X-Supabase-Token'], 't');
        final texte = (jsonDecode(r.body)['texte'] as List).cast<String>();
        gefragt.addAll(texte);
        return _json({
          'deutsch': [for (final t in texte) t == 'Bad' ? null : 'DE $t']
        });
      }),
    );
    final lang = '${'a' * 1400}. ${'b' * 1400}.';
    final de = await s.uebersetzen(['Hello', 'Bad', lang]);
    expect(de[0], 'DE Hello');
    expect(de[1], isNull);
    expect(de[2], 'DE ${'a' * 1400}. DE ${'b' * 1400}.');
    final vorher = gefragt.length;
    expect(await s.uebersetzen(['Hello']), ['DE Hello']);
    expect(gefragt.length, vorher);
  });

  test('a closed Tresor is told in the words of the worker', () async {
    final s = TresorArchivService(
      kopf: () async => {},
      client: MockClient((_) async =>
          _json({'error': 'Der Tresor ist für dich verschlossen.'}, 403)),
    );
    await expectLater(
        s.uebersetzen(['Hello']),
        throwsA(isA<TresorFehler>().having(
            (e) => e.text, 'text', 'Der Tresor ist für dich verschlossen.')));
  });

  test('an answer names its files', () async {
    final s = TresorArchivService(
      kopf: () async => {},
      client: MockClient((_) async => _json({
            'antwort': 'So war es [2].',
            'quellen': [
              {'nr': 2, 'id': 'b', 'titel': 'Zwei'}
            ]
          })),
    );
    final a = await s.fragen('Was war?');
    expect(a.text, 'So war es [2].');
    expect(a.quellen.single.id, 'b');
  });
}
