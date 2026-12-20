// The Tresor: who sees the door, how entries are read, filtered and grouped.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';

TresorAkte _akte(String id, String welt, String rubrik, String art, int sort,
        {String sprache = 'en', String url = 'https://example.org/a'}) =>
    TresorAkte(
        id: id,
        welt: welt,
        rubrik: rubrik,
        art: art,
        titel: id,
        url: url,
        sprache: sprache,
        sortierung: sort);

void main() {
  group('door on the start page', () {
    test('hidden without an answer of the server', () {
      expect(zeigeTresorTuer(null), isFalse);
      expect(zeigeTresorTuer(TresorStatus.zu), isFalse);
      expect(zeigeTresorTuer(TresorStatus.aus('kaputt')), isFalse);
    });

    test('ordinary members stay outside', () {
      expect(
          zeigeTresorTuer(TresorStatus.aus({'allowed': false, 'root': false})),
          isFalse);
    });

    test('root admin and unlocked people see it', () {
      expect(zeigeTresorTuer(TresorStatus.aus({'root': true})), isTrue);
      expect(zeigeTresorTuer(TresorStatus.aus({'allowed': true})), isTrue);
      expect(TresorStatus.aus({'allowed': true}).root, isFalse);
    });
  });

  group('rows of the database', () {
    test('every field for timeline, map and network is read', () {
      final a = TresorAkte.aus({
        'id': 'epstein-abkommen',
        'world': 'materie',
        'section': 'Epstein-Akten',
        'kind': 'dokument',
        'title': 'Das Abkommen von 2007',
        'url': 'https://www.justice.gov/opr',
        'lang': 'en',
        'date_from': '2007-09-24',
        'date_text': '2007',
        'place_name': 'Miami',
        'place_lat': 25.77,
        'place_lng': -80.19,
        'evidence': 'belegt',
        'sources': [
          {'titel': 'Bericht', 'url': 'https://www.justice.gov/x.pdf'},
          {'titel': 'kaputt', 'url': 'http://unsicher.example'},
        ],
        'versions': [
          {
            'titel': 'Fassung 2020',
            'url': 'https://a.example/1',
            'datum': '2020'
          },
        ],
        'transcript': [
          {'t': 12.5, 'text': 'Erster Satz'},
        ],
        'tresor_entry_people': [
          {
            'role': 'Staatsanwalt',
            'tresor_people': {
              'id': 'acosta',
              'name': 'Alexander Acosta',
              'kind': 'person'
            },
          },
        ],
        'sort': 60,
      });
      expect(a.von, DateTime(2007, 9, 24));
      expect(a.hatOrt, isTrue);
      expect(a.quellen.length, 1, reason: 'only https sources');
      expect(a.versionen.single.datum, '2020');
      expect(a.transkript.single.sekunde, 12.5);
      expect(a.personen.single.rolleHier, 'Staatsanwalt');
      expect(a.kopfzeile, 'Dokument · 2007');
    });

    test('unknown evidence falls back to backed', () {
      final a =
          TresorAkte.aus({'id': 'x', 'evidence': 'egal', 'url': 'https://x'});
      expect(a.beleg, 'belegt');
      expect(a.hatOrt, isFalse);
    });
  });

  group('filter and groups', () {
    final alle = [
      _akte('c', 'vorhang', 'Netzwerke', 'nachricht', 30),
      _akte('a', 'materie', 'Epstein-Akten', 'dokument', 10),
      _akte('b', 'materie', 'Leaks', 'archiv', 20),
      _akte('d', 'materie', 'Epstein-Akten', 'video', 15),
      _akte('e', 'ursprung', 'UFO-Akten', 'dokument', 40),
    ];

    test('by world and kind', () {
      expect(tresorFiltern(alle).map((e) => e.id), ['a', 'd', 'b', 'c', 'e']);
      expect(tresorFiltern(alle, welt: 'materie').length, 3);
      expect(tresorFiltern(alle, art: 'dokument').map((e) => e.id), ['a', 'e']);
      expect(tresorFiltern(alle, welt: 'materie', art: 'video').single.id, 'd');
    });

    test('kinds in a fixed order', () {
      expect(tresorArtenIn(alle), ['dokument', 'video', 'nachricht', 'archiv']);
    });

    test('sections follow the worlds', () {
      final g = tresorGruppen(tresorFiltern(alle));
      expect(g.map((x) => x.rubrik),
          ['Epstein-Akten', 'Leaks', 'Netzwerke', 'UFO-Akten']);
      expect(g.first.eintraege.length, 2);
    });
  });

  group('translated page', () {
    test('web pages in another language', () {
      final u = tresorSeiteUebersetzt(_akte('a', 'materie', 'r', 'archiv', 1,
          url: 'https://cryptome.org/'));
      expect(u, startsWith('https://translate.google.com/translate?'));
      expect(Uri.parse(u!).queryParameters['u'], 'https://cryptome.org/');
    });

    test('not for German pages and PDF files', () {
      expect(
          tresorSeiteUebersetzt(_akte('a', 'materie', 'r', 'dokument', 1,
              sprache: 'de', url: 'https://dserver.bundestag.de/x')),
          isNull);
      expect(
          tresorSeiteUebersetzt(_akte('a', 'materie', 'r', 'dokument', 1,
              url: 'https://www.justice.gov/a/B.PDF')),
          isNull);
    });
  });
}
