import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/symbole/symbol_lexikon.dart';
import 'package:weltenbibliothek/screens/vorhang/symbole/symbol_datenbank.dart';
import 'package:weltenbibliothek/services/symbole_service.dart';
import 'package:weltenbibliothek/services/vorhang_symbols_service.dart';
import 'package:weltenbibliothek/services/welten_wissen_service.dart'
    show WissenNetError;

void main() {
  group('Daten', () {
    test('mindestens 300 Symbole in 32 Gruppen', () {
      expect(symbolGruppen, hasLength(32));
      expect(alleSymbole.length, greaterThanOrEqualTo(300));
      for (final g in symbolGruppen) {
        expect(g.symbole, isNotEmpty, reason: g.id);
        for (final s in g.symbole) {
          expect(s.gruppe, g.id, reason: s.id);
        }
      }
    });

    test('ids sind eindeutig', () {
      final ids = [for (final s in alleSymbole) s.id];
      expect(ids.toSet(), hasLength(ids.length));
      for (final id in ids) {
        expect(id, matches(RegExp(r'^[a-z0-9_]+$')));
      }
    });

    test('Pflichtfelder sind gefüllt', () {
      for (final s in alleSymbole) {
        expect(s.name.trim(), isNotEmpty, reason: s.id);
        expect(s.herkunft.trim(), isNotEmpty, reason: s.id);
        expect(s.bedeutung.length, greaterThan(40), reason: s.id);
        expect(s.heute.trim(), isNotEmpty, reason: s.id);
        expect(s.wo.trim(), isNotEmpty, reason: s.id);
        expect(s.such, isNotEmpty, reason: s.id);
        // What is told never stands alone.
        if (s.erzaehlt.isNotEmpty) {
          expect(s.bekannt, isNotEmpty, reason: s.id);
        }
      }
    });

    test('ähnliche Symbole gibt es und sie zeigen nicht auf sich selbst', () {
      for (final s in alleSymbole) {
        expect(s.aehnlich, isNotEmpty, reason: s.id);
        for (final a in s.aehnlich) {
          expect(symbolNachId(a), isNotNull, reason: '${s.id} -> $a');
          expect(a, isNot(s.id));
        }
      }
    });

    test('Wikidata-Nummern und Artikel sind gültig', () {
      for (final s in alleSymbole) {
        expect(s.wikidata, matches(RegExp(r'^Q[1-9]\d*$')), reason: s.id);
        if (s.wiki.isEmpty) continue;
        expect(s.wiki, isNot(contains(RegExp(r'[|#<>\[\]_]'))), reason: s.id);
        expect(Uri.parse(s.wikiUrl).host, 'de.wikipedia.org');
      }
    });

    test('Bilder haben Urheber, freie Lizenz und eine Seite', () {
      final frei = RegExp(
          r'^(Public domain|No restrictions|CC0|CC BY|CC SA|GFDL|FAL|GPL|Attribution|Copyrighted free use)');
      for (final s in alleSymbole) {
        for (final b in [s.bild, s.zeichnung]) {
          if (b == null) continue;
          expect(b.urheber.trim(), isNotEmpty, reason: s.id);
          if (b.eigen) {
            expect(File('pages_extra/${b.datei}').existsSync(), isTrue,
                reason: s.id);
            expect(b.voll, startsWith('https://'), reason: s.id);
            expect(b.seite, isEmpty, reason: s.id);
            expect(b.zeigt, isNotEmpty, reason: s.id);
            continue;
          }
          expect(b.lizenz, matches(frei), reason: s.id);
          expect(b.lizenz, isNot(matches(RegExp(r'\b(NC|ND)\b'))));
          for (final url in [b.klein, b.vorschau, b.voll]) {
            expect(Uri.parse(url).scheme, 'https', reason: s.id);
            expect(Uri.parse(url).host, endsWith('.wikimedia.org'));
          }
          expect(
              b.seite, startsWith('https://commons.wikimedia.org/wiki/File'));
        }
        // A drawing only stands next to the photo of an original.
        if (s.zeichnung != null) {
          expect(s.bild?.foto, isTrue, reason: s.id);
        }
      }
    });

    test('Bilder in der App sind vorhanden', () {
      final assets = [
        for (final s in alleSymbole) s.asset,
        for (final g in symbolGruppen) g.asset,
      ];
      for (final a in assets) {
        if (a.isEmpty) continue;
        expect(File(a).existsSync(), isTrue, reason: a);
      }
    });

    test('verbotene Kennzeichen nur als Foto mit Beschreibung und Hinweis', () {
      for (final id in [
        'extrem_hakenkreuz', 'extrem_ss', 'extrem_sonne', 'extrem_odal', //
        'extrem_keltenkreuz', 'extrem_is', 'wolfsangel', 'extrem_zahlen',
        'extrem_reichsflagge', 'extrem_hamas', 'extrem_pkk',
      ]) {
        expect(symbolNachId(id)!.rechtshinweis, isTrue, reason: id);
      }
      for (final s in alleSymbole) {
        // A photo of a real thing with its story first; a clear drawing
        // may stand next to it, never a bare font sign.
        if (!s.rechtshinweis && !s.id.startsWith('extrem_')) continue;
        expect(s.bild!.foto, isTrue, reason: s.id);
        expect(s.bild!.zeigt, isNotEmpty, reason: s.id);
        expect(s.zeichen, isEmpty, reason: s.id);
        expect(s.asset, isEmpty, reason: s.id);
      }
      final alt = symbolNachId('swastika')!;
      expect(alt.rechtshinweis, isTrue);
      expect(alt.zeichen + alt.asset, isEmpty);
      expect(alt.zeichnung, isNull);
      expect(alt.bild!.zeigt, contains('v. Chr.'));
      for (final h in [symbolRechtshinweis, symbolRechtshinweisAlt]) {
        expect(h, contains('§ 86a StGB'));
      }
    });

    test('Firmenzeichen nur als Foto mit Beschreibung, nie als Logodatei', () {
      for (final s in symbolGruppe('marken')!.symbole) {
        // The Bavarian lozenges are a coat of arms, not a logo.
        if (s.id == 'raute_bayern') continue;
        expect(s.zeichnung, isNull, reason: s.id);
        final b = s.bild;
        if (b == null) continue;
        expect(b.foto, isTrue, reason: s.id);
        expect(b.zeigt, isNotEmpty, reason: s.id);
      }
    });

    test('die meisten Symbole zeigen ein Foto oder Original', () {
      final fotos = alleSymbole.where((s) => s.bild?.foto ?? false);
      expect(fotos.length, greaterThanOrEqualTo(400));
    });

    test('die alten Irrtümer sind richtiggestellt', () {
      expect(symbolNachId('auge_vorsehung')!.bekannt, contains('Eule'));
      expect(symbolNachId('eule')!.bekannt, isNotEmpty);
      expect(symbolNachId('pyramide_dollar')!.bekannt, contains('Vergil'));
    });
  });

  group('Suche', () {
    List<String> ids(String q) => [for (final s in sucheSymbole(q)) s.id];

    test('findet Namen, andere Namen, Umlaute und Zeichen', () {
      expect(ids('Ankh').first, 'ankh');
      expect(ids('allsehendes auge'), contains('auge_vorsehung'));
      expect(ids('aegypten'), contains('ankh'));
      expect(ids('Ägypten'), ids('aegypten'));
      expect(ids('☯'), contains('yin_yang'));
      expect(ids('qwertzuiop'), isEmpty);
      expect(ids('  '), isEmpty);
    });

    test('kein Treffer kommt doppelt', () {
      final hits = ids('kreuz');
      expect(hits.toSet(), hasLength(hits.length));
      expect(hits.length, greaterThan(5));
    });
  });

  test('Symbol des Tages wechselt und ist nie ein verbotenes Zeichen', () {
    final tage = [
      for (var i = 0; i < 400; i++) symbolDesTages(DateTime(2026, 12, 13 + i)),
    ];
    expect(tage.any((s) => s.ohneBild || s.rechtshinweis), isFalse);
    expect(tage.take(60).map((s) => s.id).toSet(), hasLength(60));
    expect(symbolDesTages(DateTime(2026, 12, 13, 1)).id,
        symbolDesTages(DateTime(2026, 12, 13, 23)).id);
  });

  test('Datenbank: bekannte Einträge geben Querverweise, neue kommen dazu', () {
    for (final id in symbolSlugs.values) {
      expect(symbolNachId(id), isNotNull, reason: id);
    }
    final db = SymbolDatenbank.aus(const [
      VorhangSymbol(
        id: '1',
        slug: 'ouroboros',
        name: 'Ouroboros',
        crossWorldRefs: {'energie': 'Wiedergeburt'},
      ),
      VorhangSymbol(
        id: '2',
        slug: 'neu',
        name: 'Neues Zeichen',
        shortMeaning: 'Kurz',
        meanings: ['Lang'],
      ),
    ]);
    expect(db.verweise['ouroboros'], {'energie': 'Wiedergeburt'});
    expect(db.weitere.single.id, 'db_neu');
    expect(db.weitere.single.bedeutung, 'Kurz\nLang');
    expect(
        sucheSymbole('Neues Zeichen', weitere: db.weitere).first.id, 'db_neu');
  });

  group('Live-Suche', () {
    SymboleService dienst(Object body, [int status = 200]) => SymboleService(
        client: MockClient((_) async =>
            http.Response.bytes(utf8.encode(jsonEncode(body)), status)));

    test('liest Treffer und zeigt verbotene Zeichen nie als Bild', () async {
      final r = await dienst({
        'weiter': true,
        'treffer': [
          {
            'id': 'Q1',
            'name': 'Triskele',
            'bild': {'url': 'https://x.org/a.png', 'lizenz': 'CC0'},
          },
          {
            'id': 'Q2',
            'name': 'Verboten',
            'verboten': true,
            'bild': {'url': 'https://x.org/b.png'},
          },
          {'id': '', 'name': 'ohne Nummer'},
        ],
      }).suche('Triskele');
      expect(r.weiter, isTrue);
      expect(r.treffer, hasLength(2));
      expect(r.treffer.first.bild!.lizenz, 'CC0');
      expect(r.treffer.last.bild, isNull);
    });

    test('Fehler des Servers kommen als verständliche Meldung an', () async {
      await expectLater(
        dienst({'error': 'Bitte später.'}).suche('Rune'),
        throwsA(isA<WissenNetError>()
            .having((e) => e.message, 'message', 'Bitte später.')),
      );
      await expectLater(
          dienst('kaputt', 500).detail('Q1'), throwsA(isA<WissenNetError>()));
    });
  });

  test('Merkliste speichert, zeigt und entfernt', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await SymbolMerkliste.umschalten('ankh'), isTrue);
    expect(await SymbolMerkliste.umschalten('Q12', name: 'A|B'), isTrue);
    expect(await SymbolMerkliste.laden(), ['Q12|A B', 'ankh']);
    expect(await SymbolMerkliste.istGemerkt('Q12'), isTrue);
    expect(await SymbolMerkliste.umschalten('Q12'), isFalse);
    expect(await SymbolMerkliste.laden(), ['ankh']);
  });
}
