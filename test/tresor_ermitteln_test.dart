// The detective tools of the Tresor: investigating, questioning a witness,
// progress per room, money trail, who knew what, dossiers and panoramas.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/tresor/tresor_ermitteln.dart';
import 'package:weltenbibliothek/data/tresor/tresor_interaktiv.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';

const _jfk = TresorPerson(
    id: 'jfk', name: 'John F. Kennedy', rolle: 'Präsident der USA');
const _rfk = TresorPerson(
    id: 'rfk', name: 'Robert F. Kennedy', rolle: 'Justizminister der USA');
const _reagan =
    TresorPerson(id: 'reagan', name: 'Ronald Reagan', rolle: 'Präsident');

TresorBeweis _b(String id, String teil,
        {String titel = 'Titel',
        String text = 'Text',
        String zeit = '',
        String akte = 'a1',
        Map<String, Object?> data = const {}}) =>
    TresorBeweis.aus({
      'id': id,
      'entry_id': akte,
      'part': teil,
      'title': titel,
      'body': text,
      'date_text': zeit,
      'source_title': 'Quelle $id',
      'source_url': 'https://example.org/$id',
      'data': data,
    });

TresorAkte _akte(String id,
        {String beleg = 'belegt',
        String art = 'dokument',
        List<TresorPerson> personen = const []}) =>
    TresorAkte(
        id: id,
        welt: 'materie',
        rubrik: 'Attentate',
        art: art,
        titel: 'Akte $id',
        url: 'https://example.org/$id',
        kurz: 'Kurz zu $id',
        beleg: beleg,
        personen: personen);

List<TresorBeweis> _beweise() => [
      _b('z1', 'zeit',
          titel: 'Anfang', zeit: '1. Mai 1961', data: {'datum': '1961-05-01'}),
      _b('z2', 'zeit', titel: 'Mitte', zeit: '3. Juni 1962', data: {
        'datum': '1962-06-03',
        'wissen': [
          {'wer': 'CIA', 'ab': '1962-06-03', 'was': 'Der Plan'},
        ],
      }),
      _b('z3', 'zeit',
          titel: 'Ende', zeit: '9. Juli 1963', data: {'datum': '1963-07-09'}),
      _b('n1', 'nachricht',
          titel: 'Brief eins', data: {'von': 'Präsident Kennedy'}),
      _b('n2', 'nachricht',
          titel: 'Brief zwei',
          data: {'von': 'Robert F. Kennedy, Justizminister'}),
      _b('n3', 'nachricht', titel: 'Brief drei', data: {'von': 'Dean Rusk'}),
      _b('g1', 'geld', data: {
        'fluesse': [
          {
            'von': 'CIA',
            'an': 'Gruppe',
            'betrag': 3000000,
            'waehrung': 'Dollar'
          },
          {
            'von': 'CIA',
            'an': 'Zeitung',
            'betrag': 700000,
            'waehrung': 'Dollar'
          },
          {'von': '', 'an': 'Niemand', 'betrag': 5},
          {'von': 'X', 'an': 'Y', 'betrag': -1},
        ],
      }),
      _b('o1', 'offiziell', titel: 'Bericht'),
    ];

void main() {
  group('Geldströme', () {
    test('Beträge lesbar auf Deutsch', () {
      expect(tresorGeldText(1.92e9, 'Dollar'), '1,92 Mrd. Dollar');
      expect(tresorGeldText(386486, 'Dollar'), '386.486 Dollar');
      expect(tresorGeldText(59.5e6, 'Pfund'), '59,5 Mio. Pfund');
      expect(tresorGeldText(600, 'Mark'), '600 Mark');
    });

    test('nur Zahlungen mit Zahler, Empfänger und Summe', () {
      final g = _beweise().firstWhere((b) => b.stueck.teil == 'geld');
      expect(g.fluesse, hasLength(2));
      expect(g.fluesse.first.quelleUrl, 'https://example.org/g1');
    });

    test('Bänder liegen in ihren Knoten und lassen sich antippen', () {
      final g = _beweise().firstWhere((b) => b.stueck.teil == 'geld');
      final l = tresorGeldLayout(g.fluesse, mindest: 40);
      expect(l.links, hasLength(1));
      expect(l.rechts, hasLength(2));
      expect(l.baender, hasLength(2));
      final groesser = l.baender.first;
      expect(groesser.dicke, greaterThan(l.baender.last.dicke));
      final cia = l.links.single;
      for (final b in l.baender) {
        expect(b.links - b.dicke / 2, greaterThanOrEqualTo(cia.oben - 0.01));
        expect(b.links + b.dicke / 2,
            lessThanOrEqualTo(cia.oben + cia.hoehe + 0.01));
      }
      final mitte = tresorBandMitte(groesser, 100, 0, 200);
      expect(tresorGeldBandBei(l, 100, mitte, 0, 200), same(groesser));
      expect(tresorGeldBandBei(l, 500, mitte, 0, 200), isNull);
      expect(cia.summe, '3,7 Mio. Dollar');
    });

    test('nach Akten, die mit den meisten zuerst', () {
      final m = tresorGeldNachAkte([
        _b('x', 'geld', akte: 'b', data: {
          'fluesse': [
            {'von': 'A', 'an': 'B', 'betrag': 1},
          ]
        }),
        ..._beweise(),
      ]);
      expect(m.keys.toList(), ['a1', 'b']);
    });
  });

  group('Wer wusste was wann', () {
    test('Daten werden zu Jahren', () {
      expect(tresorDatumWert('1961'), 1961);
      expect(tresorDatumWert('1962-07')!, closeTo(1962.5, 0.01));
      expect(tresorDatumWert('1976-07-14')!, greaterThan(1976.5));
      expect(tresorDatumWert('kein Datum'), isNull);
      expect(tresorDatumWert('1990-13'), isNull);
    });

    test('Spuren sortiert, wer zuerst wusste oben', () {
      const s = TresorWissen(wer: 'Später', ab: '1970', was: 'b');
      const f = TresorWissen(wer: 'Früher', ab: '1960-02', was: 'a');
      const f2 = TresorWissen(wer: 'Früher', ab: '1965', was: 'c');
      final bild = tresorWissensBild([s, f2, f], stationen: ['1975-01-01']);
      expect(bild.spuren.map((x) => x.wer), ['Früher', 'Später']);
      expect(bild.spuren.first.eintraege.first.was, 'a');
      expect(bild.bis, greaterThan(1975));
      expect(bild.anteil(bild.von), 0);
      expect(bild.jahre(), isNotEmpty);
    });

    test('Wissen ohne Datum fällt weg', () {
      final b = _b('w', 'zeit', data: {
        'wissen': [
          {'wer': 'A', 'ab': 'irgendwann', 'was': 'x'},
          {'wer': 'B', 'ab': '1999', 'was': 'y'},
        ]
      });
      expect(b.wissen.map((w) => w.wer), ['B']);
    });
  });

  group('Selbst ermitteln', () {
    final akte = _akte('a1', beleg: 'umstritten', personen: const [
      TresorPerson(
          id: 'jfk', name: 'John F. Kennedy', rolleHier: 'Auftraggeber'),
    ]);
    final andere = [
      _akte('a2', personen: const [
        TresorPerson(id: 'p2', name: 'Fidel Castro'),
        TresorPerson(id: 'p3', name: 'Nikita Chruschtschow'),
      ]),
    ];
    const fall = TresorFall(
      id: 'f1',
      welt: 'materie',
      titel: 'Fall',
      einleitung: '',
      schritte: [
        TresorFallSchritt('Von Hand?', ['ja', 'nein'], 0, 'Weil.', 'a1'),
        TresorFallSchritt('Andere Akte?', ['ja', 'nein'], 1, 'Weil.', 'zz'),
      ],
      loesung: '',
      beleg: 'a1',
    );

    test('gleiche Akte, gleiche Ermittlung, Urteil am Ende', () {
      final x =
          tresorErmittlungBauen(akte, _beweise(), faelle: [fall], alle: andere);
      final y =
          tresorErmittlungBauen(akte, _beweise(), faelle: [fall], alle: andere);
      expect(x.schritte.length, y.schritte.length);
      expect(
          x.fragen.map((f) => f.antworten), y.fragen.map((f) => f.antworten));
      expect(x.schritte.last.istUrteil, isTrue);
      expect(x.schritte.where((s) => s.istUrteil), hasLength(1));
      expect(x.spuren.first.art, 'Ausgangslage');
    });

    test('jede Frage hat genau eine richtige Antwort aus den Daten', () {
      final e =
          tresorErmittlungBauen(akte, _beweise(), faelle: [fall], alle: andere);
      expect(e.fragen.where((f) => f.vonHand), hasLength(1));
      for (final f in e.fragen) {
        expect(f.richtig, inInclusiveRange(0, f.antworten.length - 1));
        expect(f.antworten.toSet(), hasLength(f.antworten.length));
      }
      final wer = e.fragen.firstWhere((f) => f.frage.contains('Auftraggeber'));
      expect(wer.antworten[wer.richtig], 'John F. Kennedy');
      final wann = e.fragen.firstWhere((f) => f.frage.startsWith('Wann'));
      expect(['1. Mai 1961', '3. Juni 1962', '9. Juli 1963'],
          contains(wann.antworten[wann.richtig]));
    });

    test('ohne Beweisstücke trägt die Akte selbst', () {
      final e = tresorErmittlungBauen(
          const TresorAkte(
              id: 'leer',
              welt: 'materie',
              rubrik: 'X',
              art: 'dokument',
              titel: 'Leer',
              url: 'https://example.org',
              kurz: 'Kurz',
              auszug: 'Wortlaut'),
          const []);
      expect(e.spuren, hasLength(2));
      expect(e.fragen, isEmpty);
      expect(e.wertungen, 1);
    });

    test('eine Antwort zählt einmal, das Urteil entscheidet mit', () {
      final e =
          tresorErmittlungBauen(akte, _beweise(), faelle: [fall], alle: andere);
      final lauf = TresorErmittlungsLauf(e);
      var sicher = 0;
      while (!lauf.aktuell.istUrteil && sicher++ < 50) {
        final f = lauf.aktuell.frage;
        if (f != null) {
          expect(lauf.kannWeiter, isFalse);
          expect(lauf.antworten(f.richtig), isTrue);
          // A second answer is ignored.
          expect(lauf.antworten((f.richtig + 1) % f.antworten.length), isFalse);
        }
        lauf.weiter();
      }
      lauf.urteilen('quatsch');
      expect(lauf.fertig, isFalse);
      lauf.urteilen('umstritten');
      lauf.urteilen('belegt');
      expect(lauf.urteil, 'umstritten');
      expect(lauf.urteilRichtig, isTrue);
      expect(lauf.richtige, e.wertungen);
      expect(lauf.bestanden, isTrue);
      expect(lauf.punkte, 10 * e.wertungen);
      expect(lauf.geloesteFaelle, {'f1'});
    });

    test('zu wenig richtig besteht nicht', () {
      final e =
          tresorErmittlungBauen(akte, _beweise(), faelle: [fall], alle: andere);
      final lauf = TresorErmittlungsLauf(e);
      var sicher = 0;
      while (!lauf.aktuell.istUrteil && sicher++ < 50) {
        final f = lauf.aktuell.frage;
        if (f != null) lauf.antworten((f.richtig + 1) % f.antworten.length);
        lauf.weiter();
      }
      lauf.urteilen('faelschung');
      expect(lauf.richtige, 0);
      expect(lauf.bestanden, isFalse);
      expect(lauf.geloesteFaelle, isEmpty);
    });

    test('Samen ist fest', () {
      expect(tresorSamen('abc'), tresorSamen('abc'));
      expect(tresorSamen('abc'), isNot(tresorSamen('abd')));
    });
  });

  group('Zeugenbefragung', () {
    test('Absender werden der richtigen Person zugeordnet', () {
      expect(tresorIstVon(_reagan, 'Präsident Ronald Reagan'), isTrue);
      expect(tresorIstVon(_jfk, 'Robert F. Kennedy, Justizminister'), isFalse);
      expect(tresorIstVon(_rfk, 'Robert F. Kennedy, Justizminister'), isTrue);
      expect(tresorIstVon(_jfk, 'John F. Kennedy'), isTrue);
      // Only the surname: the title decides between the two brothers.
      expect(tresorIstVon(_jfk, 'Präsident Kennedy', andere: [_jfk, _rfk]),
          isTrue);
      expect(tresorIstVon(_rfk, 'Präsident Kennedy', andere: [_jfk, _rfk]),
          isFalse);
      expect(tresorIstVon(_jfk, 'Kennedy', andere: [_jfk, _rfk]), isFalse);
      expect(tresorIstVon(_jfk, 'Kennedy'), isTrue);
      expect(tresorIstVon(_reagan, 'Nancy Reagan'), isFalse);
      expect(tresorIstVon(_reagan, ''), isFalse);
    });

    test('Organisationen nur als ganzes Wort', () {
      const cia = TresorPerson(id: 'cia', name: 'CIA', art: 'organisation');
      expect(tresorIstVon(cia, 'Vermerk der CIA'), isTrue);
      expect(tresorIstVon(cia, 'Sociale Partei'), isFalse);
    });

    test('Zitate einer Person und passende zur Frage', () {
      final alle = [
        _b('q1', 'nachricht',
            titel: 'Über Kuba',
            text: 'Wir werden die Raketen auf Kuba nicht hinnehmen.',
            data: {'von': 'John F. Kennedy'}),
        _b('q2', 'nachricht',
            titel: 'Über Berlin',
            text: 'Ich bin ein Berliner.',
            data: {'von': 'Präsident Kennedy'}),
        _b('q3', 'nachricht',
            text: 'Kuba ist frei.', data: {'von': 'Fidel Castro'}),
        _b('q4', 'zeit', text: 'Kuba', data: {'von': 'John F. Kennedy'}),
      ];
      final z = tresorZitateVon(_jfk, alle, andere: [_jfk, _rfk]);
      expect(z.map((b) => b.stueck.id), ['q1', 'q2']);
      final passt =
          tresorZitateZurFrage('Was war mit den Raketen auf Kuba?', z);
      expect(passt.map((b) => b.stueck.id), ['q1']);
      expect(tresorZitateZurFrage('Wie war das Wetter?', z), isEmpty);
      expect(tresorZitateZurFrage('', z), isEmpty);
    });

    test('die KI darf nur Nummern nennen, die es gibt', () {
      expect(tresorZeugenNummern('2, 1', 3), [1, 0]);
      expect(tresorZeugenNummern('0', 3), isEmpty);
      expect(tresorZeugenNummern('7 und 2 und 2', 3), [1]);
      expect(tresorZeugenNummern('1,2,3,1', 5), [0, 1, 2]);
      expect(tresorZeugenNummern('keine', 3), isEmpty);
      final auftrag = tresorZeugenAuftrag(_jfk, 'Kuba?', [
        _b('q1', 'nachricht', titel: 'A', text: 'B'),
      ]);
      expect(auftrag, contains('1. A: B'));
      expect(auftrag, contains('ausschließlich mit den Nummern'));
    });

    test('Suchname ist der Nachname', () {
      expect(tresorSuchname(_jfk), 'Kennedy');
      expect(
          tresorSuchname(
              const TresorPerson(id: 'x', name: 'Martin Luther King Jr.')),
          'King');
      expect(
          tresorSuchname(const TresorPerson(
              id: 'o', name: 'Crypto AG', art: 'organisation')),
          'Crypto AG');
    });
  });

  group('Fortschritt je Raum', () {
    test('gelesen, gelöst, ermittelt und was offen ist', () {
      final akten = [_akte('a1'), _akte('a2'), _akte('a3')];
      const faelle = [
        TresorFall(
            id: 'f1',
            welt: 'materie',
            titel: 'F1',
            einleitung: '',
            schritte: [],
            loesung: '',
            beleg: 'a2'),
        TresorFall(
            id: 'f2',
            welt: 'materie',
            titel: 'F2',
            einleitung: '',
            schritte: [
              TresorFallSchritt('?', ['a'], 0, '', 'a3')
            ],
            loesung: '',
            beleg: 'anderswo'),
        TresorFall(
            id: 'f3',
            welt: 'materie',
            titel: 'F3',
            einleitung: '',
            schritte: [],
            loesung: '',
            beleg: 'anderswo'),
      ];
      final stand = TresorFortschritt.aus({
        'read': ['a1', 'a2'],
        'solved': ['f1'],
        'investigated': ['a1'],
      });
      final s = tresorRaumStand(akten, stand, faelle: faelle);
      expect(s.akten, 3);
      expect(s.gelesen, 2);
      expect(s.faelle, 2);
      expect(s.geloest, 1);
      expect(s.ermittelt, 1);
      expect(s.offeneAkten.map((a) => a.id), ['a3']);
      expect(s.offeneFaelle.map((f) => f.id), ['f2']);
      expect(s.nichtErmittelt.map((a) => a.id), ['a2', 'a3']);
      expect(s.anteil, closeTo(4 / 8, 0.001));
      expect(s.fertig, isFalse);
    });

    test('eine Ermittlung zählt zwei Punkte', () {
      final f = TresorFortschritt.aus({
        'read': ['a'],
        'solved': ['f'],
        'investigated': ['a', 'b'],
      });
      expect(f.ermittelt, {'a', 'b'});
      expect(f.punkte, 1 + 3 + 4);
      final g = f.mit(ermittelt: {'c'});
      expect(g.ermittelt, {'a', 'b', 'c'});
      expect(g.gelesen, {'a'});
    });
  });

  group('Archivräume zum Umsehen', () {
    test('jeder Raum hat seine Lichter im Bild', () {
      for (final r in tresorRaeume) {
        final p = tresorRaumPunkte(r);
        expect(p, hasLength(4), reason: r);
        for (final x in p) {
          expect(x.x, inInclusiveRange(0.05, 0.95), reason: r);
          expect(x.y, inInclusiveRange(0.1, 0.9), reason: r);
          expect(x.name, isNotEmpty);
        }
      }
      expect(tresorPanoramaBild('ufo'), 'pages:tresor/panorama/raum_ufo.webp');
      expect(tresorPanoramaBild('raum'), 'pages:tresor/panorama/raum.webp');
      for (final k in tresorPanoramaPunkte.keys) {
        final f = File(
            'pages_extra/tresor/panorama/${k == 'raum' ? 'raum' : 'raum_$k'}.webp');
        expect(f.existsSync(), isTrue, reason: k);
      }
      expect(tresorRaumPunkte('gibtsnicht'), tresorRaumPunkte('raum'));
    });

    test('jede Akte liegt in genau einem Regal', () {
      final akten = [
        for (var i = 0; i < 7; i++) _akte('d$i'),
        _akte('b1', art: 'buch'),
        _akte('u1', art: 'ganz_neu'),
      ];
      final regale = tresorAufRegale(akten, 4);
      expect(regale, hasLength(4));
      final ids = [for (final r in regale) ...r.map((a) => a.id)];
      expect(ids.toSet(), hasLength(akten.length));
      expect(ids, hasLength(akten.length));
      expect(regale.every((r) => r.isNotEmpty), isTrue);
      expect(tresorAufRegale([_akte('x')], 4).where((r) => r.isEmpty),
          hasLength(3));
    });
  });

  group('Personen-Dossier', () {
    test('ein Foto nur mit Nachweis und von erlaubter Stelle', () {
      final mit = TresorDossier.aus({
        'id': 'p',
        'name': 'P',
        'image_url': 'https://upload.wikimedia.org/x.jpg',
        'image_credit': 'Foto: Archiv, gemeinfrei',
        'bio': 'Lebenslauf',
      });
      expect(mit.hatBild, isTrue);
      expect(mit.bio, 'Lebenslauf');
      expect(
          TresorDossier.aus({
            'id': 'p',
            'name': 'P',
            'image_url': 'https://upload.wikimedia.org/x.jpg',
          }).hatBild,
          isFalse);
      expect(
          TresorDossier.aus({
            'id': 'p',
            'name': 'P',
            'image_url': 'https://irgendwo.example/x.jpg',
            'image_credit': 'X',
          }).hatBild,
          isFalse);
    });

    test('Dossier liest Lebensdaten, Ämter, Quellen und Zitate', () {
      final d = TresorDossier.aus({
        'id': 'kennedy',
        'name': 'John F. Kennedy',
        'life': '1917–1963',
        'bio': 'Lebenslauf',
        'photo_url': 'https://upload.wikimedia.org/k.jpg',
        'photo_credit': 'Foto: Archiv, gemeinfrei',
        'roles': [
          {'von': '1961', 'bis': '1963', 'rolle': 'Präsident'},
          {'von': '1953', 'bis': '', 'rolle': 'Senator'},
          {'von': '', 'bis': '', 'rolle': ''},
        ],
        'bio_sources': [
          {
            'titel': 'Wikipedia',
            'url': 'https://de.wikipedia.org/wiki/K',
            'lizenz': 'CC BY-SA 4.0'
          },
          {'titel': 'Kaputt', 'url': 'http://unsicher.example'},
        ],
        'quotes': [
          {
            'de': 'Fragt nicht',
            'original': 'Ask not',
            'sprache': 'en',
            'quelle': 'Rede 1961',
            'url': 'https://en.wikiquote.org/wiki/K',
            'datum': '1961'
          },
          {'de': 'Ohne Quelle', 'url': ''},
        ],
      });
      expect(d.leben, '1917–1963');
      expect(d.hatBild, isTrue);
      expect([for (final r in d.rollen) r.zeitraum], ['1961–1963', 'ab 1953']);
      expect(d.quellen, hasLength(1));
      expect(d.bioQuelle, 'https://de.wikipedia.org/wiki/K');
      expect(d.zitate, hasLength(1));
      final z = d.zitate.single.stueck;
      expect(z.teil, 'nachricht');
      expect(z.text, 'Fragt nicht');
      expect(z.original, 'Ask not');
      expect(z.von, 'John F. Kennedy');
      expect(z.quelleUrl, 'https://en.wikiquote.org/wiki/K');
    });

    test('ohne Dossier nur Name und Rolle, kein Foto, kein Lebenslauf', () {
      final d = TresorDossier.aus({
        'id': 'v',
        'name': 'V',
        'dossier': false,
        'bio': 'privat',
        'life': '* 1990',
        'photo_url': 'https://upload.wikimedia.org/v.jpg',
        'photo_credit': 'Foto',
        'roles': [
          {'von': '2000', 'bis': '2001', 'rolle': 'X'}
        ],
        'quotes': [
          {'de': 'Satz', 'url': 'https://en.wikiquote.org/wiki/V'}
        ],
      });
      expect(d.offen, isFalse);
      expect(d.hatBild, isFalse);
      expect(d.bio, isEmpty);
      expect(d.leben, isEmpty);
      expect(d.rollen, isEmpty);
      expect(d.zitate, isEmpty);
    });

    test('Akten einer Person nach Zeit, Rolle je Akte', () {
      final a = TresorAkte(
          id: 'spaet',
          welt: 'materie',
          rubrik: 'X',
          art: 'dokument',
          titel: 'Spät',
          url: 'https://example.org',
          von: DateTime(1990),
          personen: const [
            TresorPerson(id: 'p', name: 'P', rolleHier: 'Zeuge'),
          ]);
      final b = TresorAkte(
          id: 'frueh',
          welt: 'materie',
          rubrik: 'X',
          art: 'dokument',
          titel: 'Früh',
          url: 'https://example.org',
          von: DateTime(1960),
          personen: const [TresorPerson(id: 'p', name: 'P')]);
      final c = _akte('ohne');
      final l = tresorAktenVon('p', [a, c, b]);
      expect(l.map((x) => x.id), ['frueh', 'spaet']);
      expect(tresorRolleIn('p', a), 'Zeuge');
      expect(tresorRolleIn('p', b), '');
    });
  });

  group('Migrationen', () {
    String lies(String name) =>
        File('supabase/migrations/$name').readAsStringSync();

    List<Object?> werte(String sql) => [
          for (final m in RegExp(r"\('([a-z0-9-]+)', \$j\$(.*?)\$j\$::jsonb\)")
              .allMatches(sql))
            jsonDecode(m.group(2)!),
        ];

    test('Geldströme sind vollständig und eindeutig', () {
      final sql = lies('20261223_v306_tresor_geldstroeme.sql');
      final w = werte(sql);
      expect(w.length, greaterThan(30));
      for (final liste in w) {
        for (final f in liste! as List) {
          final m = f as Map;
          expect('${m['von']}', isNotEmpty);
          expect('${m['an']}', isNotEmpty);
          expect(m['betrag'] as num, greaterThan(0));
          expect('${m['waehrung']}', isNotEmpty);
        }
      }
      expect(sql, contains("t.part = 'geld'"));
      expect(sql, contains('IS DISTINCT FROM'));
    });

    test('Wissen hat Wer, Ab und Was', () {
      final sql = lies('20261223_v307_tresor_wissen.sql');
      final w = werte(sql);
      expect(w.length, greaterThan(30));
      for (final liste in w) {
        for (final f in liste! as List) {
          final m = f as Map;
          expect('${m['wer']}', isNotEmpty);
          expect(tresorDatumWert('${m['ab']}'), isNotNull, reason: '$m');
          expect('${m['was']}', isNotEmpty);
        }
      }
      expect(sql, contains("t.part = 'zeit'"));
    });

    test('Ermittlungen mit Zugriffsschutz und wiederholbar', () {
      final sql = lies('20261223_v305_tresor_ermitteln.sql');
      expect(sql,
          contains('CREATE TABLE IF NOT EXISTS public.tresor_investigations'));
      expect(sql, contains('ENABLE ROW LEVEL SECURITY'));
      expect(sql, contains('DROP POLICY IF EXISTS'));
      expect(sql, contains('public.tresor_allowed()'));
      expect(sql, contains("'investigated'"));
      expect(sql, isNot(contains('DROP TABLE')));
    });
  });
}
