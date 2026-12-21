// Logic of the interactive Tresor: network, timeline, traffic light,
// versions, transcript, search, cases, pinboard and the AI answer.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/tresor/tresor_interaktiv.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';
import 'package:weltenbibliothek/services/nachrichten/mitteilung.dart';
import 'package:weltenbibliothek/services/tresor_service.dart';

/// A Tresor without a server: [darf] is its answer, [liste] its entries.
class _Tresor extends TresorService {
  _Tresor({required this.darf, this.liste = const [], this.kaputt = false});
  bool darf;
  final List<TresorAkte> liste;
  final bool kaputt;
  int gelesen = 0;

  @override
  Future<TresorStatus> status() async => TresorStatus(darf: darf);

  @override
  Future<List<TresorAkte>> eintraege({bool neu = false}) async {
    gelesen++;
    expect(neu, isTrue, reason: 'a new entry is not in the kept list');
    if (kaputt) throw const TresorFehler('kein Netz');
    return liste;
  }
}

TresorAkte _akte(String id,
        {String welt = 'materie',
        String rubrik = 'Machenschaften',
        DateTime? von,
        String beleg = 'belegt',
        List<TresorPerson> personen = const [],
        List<TresorQuelle> quellen = const [],
        String herkunft = '',
        int sortierung = 0}) =>
    TresorAkte(
      id: id,
      welt: welt,
      rubrik: rubrik,
      art: 'dokument',
      titel: 'Akte $id',
      url: 'https://example.org/$id',
      von: von,
      beleg: beleg,
      personen: personen,
      quellen: quellen,
      herkunft: herkunft,
      sortierung: sortierung,
    );

const _a = TresorPerson(id: 'a', name: 'Anna');
const _b = TresorPerson(id: 'b', name: 'Bert');
const _c = TresorPerson(id: 'c', name: 'Carl');
const _d = TresorPerson(id: 'd', name: 'Dora');

void main() {
  group('Personennetz', () {
    final akten = [
      _akte('x', personen: const [_a, _c]),
      _akte('y', personen: const [_b]),
    ];
    const links = [
      TresorVerbindung(
          'a', 'b', 'Kollegen', 'Bericht 1999', 'https://example.org/b'),
      TresorVerbindung(
          'd', 'a', 'Geschwister', 'Urkunde', 'https://example.org/u'),
    ];
    final verz = tresorPersonenVerzeichnis(const [_a, _b, _d], akten);

    test('directory has people of the list and of the entries', () {
      expect(verz.keys.toSet(), {'a', 'b', 'c', 'd'});
    });

    test('neighbours come from links and shared entries, each with proof', () {
      final n = tresorNachbarn('a', links, akten);
      expect(n.keys.toSet(), {'b', 'c', 'd'});
      expect(n['b']!.single.text, 'Bericht 1999');
      expect(n['c']!.single.art, 'gemeinsam in einer Akte');
      expect(n['c']!.single.akteId, 'x');
      expect(n['d']!.single.url, 'https://example.org/u');
    });

    test('layout puts the centre in the middle and others on a circle', () {
      final netz =
          tresorNetzBauen('a', verz, links, akten, breite: 400, hoehe: 400);
      expect(netz.knoten.first.mitte, isTrue);
      expect(netz.knoten.first.x, 200);
      expect(netz.knoten.first.y, 200);
      expect(netz.knoten.length, 4);
      expect(netz.kanten.length, 3);
      // Sorted by name: Bert first, straight above the centre.
      expect(netz.knoten[1].person.id, 'b');
      expect(netz.knoten[1].x, closeTo(200, 0.001));
      expect(netz.knoten[1].y, closeTo(200 - 144, 0.001));
      for (final k in netz.knoten.skip(1)) {
        final r = (k.x - 200) * (k.x - 200) + (k.y - 200) * (k.y - 200);
        expect(r, closeTo(144 * 144, 0.01));
      }
    });

    test('unknown person gives an empty network', () {
      expect(tresorNetzBauen('zz', verz, links, akten).knoten, isEmpty);
    });

    test('taps find the node and the line', () {
      final netz =
          tresorNetzBauen('a', verz, links, akten, breite: 400, hoehe: 400);
      expect(tresorKnotenBei(netz, 203, 198)!.person.id, 'a');
      expect(tresorKnotenBei(netz, 10, 10), isNull);
      // Half way between the centre and Bert.
      expect(tresorKanteBei(netz, 202, 128)!.zu, 'b');
      expect(tresorKanteBei(netz, 390, 390), isNull);
    });

    test('people in the network: most linked first, isolated left out', () {
      final p = tresorPersonenImNetz(verz, links, akten);
      expect(p.first.id, 'a');
      expect(p.map((x) => x.id).toSet(), {'a', 'b', 'c', 'd'});
      final ohne = tresorPersonenImNetz(
          tresorPersonenVerzeichnis(const [_a], const []), const [], const []);
      expect(ohne, isEmpty);
    });
  });

  group('Zeitleiste', () {
    final akten = [
      _akte('n', von: DateTime(1962, 3, 13)),
      _akte('m',
          von: DateTime(1953, 4, 13), welt: 'energie', rubrik: 'Bewusstsein'),
      _akte('p', von: DateTime(1903, 8, 26), rubrik: 'Bücher'),
      _akte('alt', von: DateTime(1776), rubrik: 'Bücher'),
      _akte('j', von: DateTime(1965), sortierung: 2),
      _akte('k', von: DateTime(1965), sortierung: 1),
      _akte('ohne'),
    ];

    test('decades in order, centuries before 1900, undated left out', () {
      final z = tresorZeitleiste(akten);
      expect(z.map((e) => e.jahrzehnt).toList(), [1700, 1900, 1950, 1960]);
      expect(z.first.name, '1700 bis 1799');
      expect(z.last.name, '1960er Jahre');
      expect(z.last.akten.map((a) => a.id).toList(), ['n', 'k', 'j']);
      expect(z.expand((e) => e.akten).any((a) => a.id == 'ohne'), isFalse);
    });

    test('filters by world and section', () {
      expect(
          tresorZeitleiste(akten, welt: 'energie').single.akten.single.id, 'm');
      expect(
          tresorZeitleiste(akten, rubrik: 'Bücher')
              .map((e) => e.jahrzehnt)
              .toList(),
          [1700, 1900]);
      expect(tresorRubrikenMitZeit(akten),
          ['Bücher', 'Bewusstsein', 'Machenschaften']);
      expect(tresorRubrikenMitZeit(akten, welt: 'materie'),
          ['Bücher', 'Machenschaften']);
    });
  });

  group('Beleg-Ampel', () {
    test('green with the original first and no doubled source', () {
      final e = _akte('g', herkunft: 'Nationalarchiv', quellen: const [
        TresorQuelle('Gleich', 'https://example.org/g'),
        TresorQuelle('Bericht', 'https://example.org/bericht'),
      ]);
      final a = tresorAmpel(e);
      expect(a.stufe, 'belegt');
      expect(a.titel, 'Akten liegen vor');
      expect(a.quellen.length, 2);
      expect(a.quellen.first.titel, 'Original: Nationalarchiv');
      expect(a.quellen.first.url, e.url);
      expect(a.satz, contains('2 Quellen'));
    });

    test('yellow and red', () {
      expect(tresorAmpel(_akte('u', beleg: 'umstritten')).titel,
          'Mehrere Versionen');
      final r = tresorAmpel(_akte('w', beleg: 'widerlegt'));
      expect(r.titel, 'Offiziell bestritten');
      expect(r.satz, contains('eine Quelle'));
      expect(r.quellen.single.titel, 'Das Original');
    });

    test('proven forgeries are always named', () {
      for (final id in tresorFaelschungen) {
        final e = TresorAkte.aus({
          'id': id,
          'world': 'materie',
          'section': 'Leaks',
          'kind': 'dokument',
          'title': 'Papier',
          'url': 'https://example.org/',
          'evidence': 'widerlegt',
        });
        expect(tresorAmpel(e).titel, 'Nachgewiesene Fälschung', reason: id);
      }
    });
  });

  test('versions grouped per document and sorted by release', () {
    final g = tresorVersionGruppen(const [
      TresorVersion('A', 'https://e.org/3', '2025', 'ohne Schwärzung'),
      TresorVersion('B', 'https://e.org/b', '2017'),
      TresorVersion('A', 'https://e.org/1', '2017', 'mit Schwärzungen'),
      TresorVersion('A', 'https://e.org/2', '2022', 'mit Schwärzungen'),
    ]);
    expect(g.keys.toList(), ['A', 'B']);
    expect(g['A']!.map((v) => v.datum).toList(), ['2017', '2022', '2025']);
    expect(g['A']!.last.stand, 'ohne Schwärzung');
  });

  group('Hinweis antippen', () {
    test('opens the entry with access', () async {
      final s = _Tresor(darf: true, liste: [_akte('a'), _akte('b')]);
      expect((await s.akteFuerHinweis('b'))?.id, 'b');
      expect(await s.akteFuerHinweis('weg'), isNull);
      expect(await s.akteFuerHinweis(''), isNull);
    });

    test('nothing without access, asked anew on every tap', () async {
      final s = _Tresor(darf: true, liste: [_akte('a')]);
      expect(await s.akteFuerHinweis('a'), isNotNull);
      s.darf = false;
      expect(await s.akteFuerHinweis('a'), isNull);
      expect(s.gelesen, 1, reason: 'no reading without access');
    });

    test('no crash without internet', () async {
      final s = _Tresor(darf: true, kaputt: true);
      expect(await s.akteFuerHinweis('a'), isNull);
    });

    test('the list knows the kind', () {
      const m = Mitteilung({
        'title': 'Neu im Tresor',
        'data': {'type': 'tresor', 'entry_id': 'a'}
      });
      expect(m.artName, 'Neu im Tresor');
      expect(m.hatZiel, isTrue);
    });
  });

  group('Mitlesen', () {
    const teile = [
      TresorAbschnitt(0.7, 'eins'),
      TresorAbschnitt(6.6, 'zwei'),
      TresorAbschnitt(18.8, 'drei'),
      TresorAbschnitt(33.1, 'vier'),
    ];

    test('German first, original on demand', () {
      final t = TresorAbschnitt.ausListe([
        {'t': 1.5, 'text': 'our security.', 'de': 'unsere Sicherheit.'},
        {'t': 3, 'text': 'and concealment.'},
      ]);
      expect(t.first.anzeige(), 'unsere Sicherheit.');
      expect(t.first.anzeige(original: true), 'our security.');
      expect(t.last.anzeige(), 'and concealment.',
          reason: 'without a translation the original shows');
    });

    test('piece at a second', () {
      expect(tresorAbschnittBei(teile, 0), -1);
      expect(tresorAbschnittBei(teile, 0.7), 0);
      expect(tresorAbschnittBei(teile, 6.5), 0);
      expect(tresorAbschnittBei(teile, 6.6), 1);
      expect(tresorAbschnittBei(teile, 20), 2);
      expect(tresorAbschnittBei(teile, 999), 3);
      expect(tresorAbschnittBei(const [], 5), -1);
    });

    test('time text', () {
      expect(tresorZeitText(0), '0:00');
      expect(tresorZeitText(75.4), '1:15');
      expect(tresorZeitText(846), '14:06');
    });
  });

  group('Volltextsuche', () {
    test('excerpt split at the marks', () {
      final t = tresorAusschnitt(
          '… ein Schiff in «Guantanamo» sprengen und «Kuba» …');
      expect(t.map((x) => x.text).toList(),
          ['… ein Schiff in ', 'Guantanamo', ' sprengen und ', 'Kuba', ' …']);
      expect(
          t.map((x) => x.treffer).toList(), [false, true, false, true, false]);
    });

    test('no marks, open mark and empty text', () {
      expect(tresorAusschnitt('nur Text').single.treffer, isFalse);
      final offen = tresorAusschnitt('vorne «hinten');
      expect(offen.last.text, 'hinten');
      expect(offen.last.treffer, isTrue);
      expect(tresorAusschnitt(''), isEmpty);
      expect(tresorAusschnitt('«»x').single.text, 'x');
    });

    test('hit from the server row', () {
      final f = TresorFund.aus({
        'id': 'n',
        'world': 'materie',
        'section': 'Machenschaften',
        'kind': 'dokument',
        'title': 'Northwoods',
        'snippet': 'a «b» c',
      });
      expect(f.id, 'n');
      expect(f.titel, 'Northwoods');
    });
  });

  group('Fälle lösen', () {
    final fall = TresorFall.aus({
      'id': 'f',
      'world': 'materie',
      'title': 'Test',
      'intro': 'Los',
      'steps': [
        {
          'frage': '1?',
          'antworten': ['a', 'b', 'c'],
          'richtig': 1,
          'erklaerung': 'b',
          'akte': 'x'
        },
        {
          'frage': 'kaputt',
          'antworten': ['a'],
          'richtig': 3,
          'akte': 'x'
        },
        {
          'frage': '2?',
          'antworten': ['a', 'b'],
          'richtig': 0,
          'erklaerung': 'a',
          'akte': 'y'
        },
      ],
      'solution': 'So war es',
      'proof': 'x',
      'points': 60,
    });

    test('steps with a wrong answer index are left out', () {
      expect(fall.schritte.length, 2);
      expect(fall.punkte, 60);
      expect(fall.beleg, 'x');
    });

    test('a run without mistakes gives all points', () {
      final l = TresorFallLauf(fall);
      expect(l.aktuell!.frage, '1?');
      l.weiter(); // not before the right answer
      expect(l.schritt, 0);
      expect(l.antworten(1), isTrue);
      expect(l.schrittGeloest, isTrue);
      expect(l.antworten(0), isFalse); // solved steps take no answers
      l.weiter();
      expect(l.antworten(0), isTrue);
      l.weiter();
      expect(l.fertig, isTrue);
      expect(l.aktuell, isNull);
      expect(l.punkte, 60);
    });

    test('each wrong answer counts once, never below ten points', () {
      final l = TresorFallLauf(fall);
      expect(l.antworten(0), isFalse);
      expect(l.antworten(0), isFalse);
      expect(l.antworten(2), isFalse);
      expect(l.falsch, {0, 2});
      expect(l.fehler, 2);
      expect(l.punkte, 40);
      l.antworten(1);
      l.weiter();
      expect(l.falsch, isEmpty);
      for (var i = 0; i < 9; i++) {
        l.antworten(1);
      }
      expect(l.fehler, 3);
      final k = TresorFallLauf(TresorFall(
          id: 'k',
          welt: 'materie',
          titel: '',
          einleitung: '',
          schritte: const [
            TresorFallSchritt(
                '?', ['a', 'b', 'c', 'd', 'e', 'f', 'g'], 6, '', 'x')
          ],
          loesung: '',
          beleg: 'x',
          punkte: 40));
      for (var i = 0; i < 6; i++) {
        k.antworten(i);
      }
      expect(k.punkte, 10);
    });
  });

  group('Pinnwand', () {
    test('cards stay on the board', () {
      expect(tresorAufBrett(-20), 0);
      expect(tresorAufBrett(5000), tresorBrettGroesse - tresorZettelBreite);
      expect(tresorAufBrett(300), 300);
    });

    test('a new card goes right of the last, then to a new row', () {
      expect(tresorNeuerPlatz(const []), [40, 40]);
      expect(
          tresorNeuerPlatz(
              const [TresorZettel(id: '1', art: 'notiz', x: 40, y: 40)]),
          [220, 40]);
      expect(
          tresorNeuerPlatz(
              const [TresorZettel(id: '1', art: 'notiz', x: 600, y: 40)]),
          [40, 164]);
    });

    test('pictures only over https from trusted places', () {
      expect(
          tresorBildErlaubt(
              'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a9/X.jpg/200px-X.jpg'),
          isTrue);
      expect(tresorBildErlaubt('https://commons.wikimedia.org/wiki/File:X.jpg'),
          isTrue);
      expect(
          tresorBildErlaubt(
              'https://weltenbibliothek-web.pages.dev/bilder/a.webp'),
          isTrue);
      expect(tresorBildErlaubt('https://archive.org/download/x/x.jpg'), isTrue);
      expect(
          tresorBildErlaubt('https://ia800300.us.archive.org/1/items/x/x.jpg'),
          isTrue);
      expect(
          tresorBildErlaubt(
              'https://adtviduaftdquvfjpojb.supabase.co/storage/v1/object/public/bilder/a.png'),
          isTrue);
      expect(tresorBildErlaubt('http://upload.wikimedia.org/x.jpg'), isFalse);
      expect(
          tresorBildErlaubt('https://tracker.example.com/pixel.png'), isFalse);
      expect(
          tresorBildErlaubt('https://upload.wikimedia.org.evil.example/x.png'),
          isFalse);
      expect(tresorBildErlaubt('https://notarchive.org/x.png'), isFalse);
      expect(tresorBildErlaubt('https://archive.org/services/img/x'), isTrue);
      expect(tresorBildErlaubt('https://archive.org/details/x'), isFalse);
      expect(
          tresorBildErlaubt(
              'https://web.archive.org/web/2020/https://tracker.example/p.png'),
          isFalse);
      expect(tresorBildErlaubt('https://scholar.archive.org/x.png'), isFalse);
      expect(tresorBildErlaubt('https://iax.us.archive.org/x.png'), isFalse);
      expect(tresorBildErlaubt('https://evil@upload.wikimedia.org/x.png'),
          isFalse);
      expect(tresorBildErlaubt('https://upload.wikimedia.org:8443/x.png'),
          isFalse);
      expect(
          tresorBildErlaubt(
              'https://adtviduaftdquvfjpojb.supabase.co/rest/v1/profiles'),
          isFalse);
      expect(tresorBildErlaubt(''), isFalse);
    });

    test('no thread to itself or twice', () {
      const f = [TresorFaden('1', 'a', 'b')];
      expect(tresorFadenErlaubt(f, 'a', 'a'), isFalse);
      expect(tresorFadenErlaubt(f, 'b', 'a'), isFalse);
      expect(tresorFadenErlaubt(f, 'a', 'c'), isTrue);
    });

    test('card titles and rows from the server', () {
      final akten = {'x': _akte('x')};
      final personen = {'a': _a};
      expect(
          tresorZettelTitel(const TresorZettel(id: '1', art: 'akte', ref: 'x'),
              akten, personen),
          'Akte x');
      expect(
          tresorZettelTitel(const TresorZettel(id: '1', art: 'akte', ref: 'q'),
              akten, personen),
          'Akte nicht mehr da');
      expect(
          tresorZettelTitel(
              const TresorZettel(id: '1', art: 'person', ref: 'a'),
              akten,
              personen),
          'Anna');
      expect(
          tresorZettelTitel(
              const TresorZettel(id: '1', art: 'notiz'), akten, personen),
          'Leere Notiz');
      final z = TresorZettel.aus(
          {'id': 'z', 'kind': 'unbekannt', 'body': 'hi', 'x': 12.5, 'y': '30'});
      expect(z.art, 'notiz');
      expect(z.x, 12.5);
      expect(z.y, 30);
      final b = TresorBrett.aus(
          {'id': 'b', 'title': 'T', 'owner': 'o', 'shared': true});
      expect(b.geteilt, isTrue);
      expect(TresorFaden.aus({'id': 'f', 'from_item': 'a', 'to_item': 'b'}).zu,
          'b');
    });
  });

  test('chat rows and topic names', () {
    final n = TresorNachricht.aus({
      'id': 7,
      'author': 'p',
      'author_name': '',
      'body': 'Hallo',
      'entry_id': 'x',
      'created_at': '2026-12-20T18:00:00Z',
    });
    expect(n.id, 7);
    expect(n.autorName, 'Jemand');
    expect(n.akteId, 'x');
    expect(n.zeit, isNotNull);
    expect(tresorThemaName(tresorThemaAlles), 'Der ganze Tresor');
    expect(tresorThemaName(tresorThemaWelt('energie')), startsWith('Welt '));
    expect(tresorThemaName(tresorThemaRubrik('Leaks')), 'Leaks');
  });

  group('KI-Dokumentanalyse', () {
    test('question asks for the three parts and keeps the limit', () {
      final e = TresorAkte(
          id: 'x',
          welt: 'materie',
          rubrik: 'r',
          art: 'dokument',
          titel: 'Titel',
          url: 'https://example.org/x',
          analyse: 'a' * 20000);
      final f = tresorAnalyseFrage(e, grenze: 500);
      expect(f, contains('KERNAUSSAGEN'));
      expect(f, contains('GESCHWÄRZT ODER OFFEN'));
      expect(f, contains('GEGENBELEGE'));
      expect(f, contains('Opfern'));
      expect(f.length, lessThan(2000));
    });

    test('answer split into its parts', () {
      final a = tresorAnalyseTeile(
          '**KERNAUSSAGEN:** - eins\n- zwei\n**GESCHWÄRZT ODER OFFEN:** nichts\nGEGENBELEGE: keine');
      expect(a.kern, '- eins\n- zwei');
      expect(a.offen, 'nichts');
      expect(a.gegen, 'keine');
      final frei = tresorAnalyseTeile('Nur ein Satz.');
      expect(frei.kern, 'Nur ein Satz.');
      expect(frei.offen, isEmpty);
      expect(tresorAnalyseTeile('').leer, isTrue);
    });
  });
}
