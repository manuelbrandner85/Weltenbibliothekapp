import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/models/kb_sources.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/models/thread.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/services/kaninchenbau_service.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/services/kb_result.dart';

// Antworten wie von workers/src/routes/kb-sources.js (Stand 11.12.2026).
void main() {
  group('Nebentätigkeiten', () {
    test('liest einen vollständigen Eintrag', () {
      final r = parseKb(
        {
          'sidejobs': [
            {
              'id': 9,
              'title': 'Mitglied des Kuratoriums',
              'organization': 'Stiftung X',
              'income': 1200,
              'incomeLevel': null,
              'city': 'Hamburg',
              'topics': ['Bildung', 'Kultur'],
              'date': '2026-01-14',
              'url': 'https://www.abgeordnetenwatch.de/profile/karl',
            }
          ],
          'total': 3,
          'hasMore': true,
          'politician': {'name': 'Karl Lauterbach'},
          'license': 'CC0 1.0',
        },
        AwSidejob.fromJson,
        list: 'sidejobs',
        more: () async => KbResult<AwSidejob>(const []),
      );
      final s = r.single;
      expect(s.organization, 'Stiftung X');
      expect(s.topics, ['Bildung', 'Kultur']);
      expect(s.meta, contains('Hamburg'));
      expect(s.meta, contains('Einkünfte'));
      expect(kbCount(r), '3');
      expect(r.more, isNotNull);
    });

    test('fehlende Felder führen nicht zum Absturz', () {
      final s = AwSidejob.fromJson(const {'title': 'Beirat'});
      expect(s.income, isNull);
      expect(s.topics, isEmpty);
      expect(s.meta, isEmpty);
      expect(
          AwSidejob.fromJson(const {'topics': 'kein Array'}).topics, isEmpty);
    });

    test('ein gemeinsames Profil steht einmal als Link da', () {
      const url = 'https://www.abgeordnetenwatch.de/profile/karl';
      final r = KaninchenbauService.awProfileLink(KbResult(
        const [
          AwSidejob(title: 'A', url: url),
          AwSidejob(title: 'B', url: url),
        ],
        links: const [KbLink('Direkt bei der Quelle suchen', 'https://x')],
      ));
      expect(r.links.single.url, url);
      expect(
          KaninchenbauService.awProfileLink(KbResult(const [])).links, isEmpty);
      final failed = KbResult<AwSidejob>.failed(
          links: const [KbLink('Suche', 'https://x')]);
      expect(KaninchenbauService.awProfileLink(failed).links, hasLength(1));
    });
  });

  test('Nachrichten: drei Gruppen, neueste zuerst, Ausfall wird genannt', () {
    final r = KaninchenbauService.mergeRss([
      {
        'items': [
          {'title': 'alt', 'date': '2026-12-01T00:00:00.000Z'},
        ],
        'failed': ['Welt'],
      },
      null,
      {
        'items': [
          {'title': 'neu', 'date': '2026-12-02T00:00:00.000Z'},
        ],
      },
    ]);
    expect([for (final i in r['items'] as List) (i as Map)['title']],
        ['neu', 'alt']);
    expect(r['failed'], ['Welt', 'andere Stimmen']);
    expect(() => KaninchenbauService.mergeRss([null, null, null]),
        throwsA(isA<KbSourceException>()));
  });

  test('Abstimmungen: Stimme, Fraktion und Mandat', () {
    final v = AwVote.fromJson(const {
      'title': 'Reform',
      'vote': 'Nicht abgestimmt',
      'voteRaw': 'no_show',
      'fraction': 'SPD',
      'mandate': 'Bundestag 2025 - 2029',
      'url':
          'https://www.abgeordnetenwatch.de/bundestag/21/abstimmungen/reform',
    });
    expect(v.meta, 'Stimme: Nicht abgestimmt · SPD · Bundestag 2025 - 2029');
    expect(AwVote.fromJson(const {}).title, isEmpty);
  });

  test('EU-Abgeordnete aus der Liste meps', () {
    final r = parseKb(
      {
        'meps': [
          {
            'id': '1909',
            'name': 'Bernd Lange',
            'country': 'DE',
            'group': 'S&D',
            'url': 'https://www.europarl.europa.eu/meps/de/1909',
          },
          'kein Eintrag',
        ],
        'total': 1,
      },
      EuAbgeordneter.fromJson,
      list: 'meps',
    );
    expect(r.single.name, 'Bernd Lange');
    expect(r.single.meta, 'Land: DE · Fraktion: S&D');
  });

  test('TED: Art, Datum, Auftraggeber und Zuschlag', () {
    final n = TedNotice.fromJson(const {
      'id': '864220-2026',
      'title': 'Lieferung',
      'buyer': 'ÖBB',
      'winner': 'Siemens',
      'date': '2026-12-11',
      'type': 'can-standard',
      'url': 'https://ted.europa.eu/de/notice/-/detail/864220-2026',
    });
    expect(n.kind, 'Auftrag vergeben');
    expect(n.meta,
        'Auftrag vergeben · 11.12.2026 · Auftraggeber: ÖBB · Zuschlag: Siemens');
    expect(TedNotice.fromJson(const {'date': 'kaputt'}).meta, isEmpty);
  });

  test('Amtliche Zahlen mit Quelle, Lizenz und Teilausfall', () {
    final r = parseKb(
      {
        'items': [
          {
            'code': 'tgs00010',
            'title': '  Arbeitslosenquote\nnach Region',
            'period': '2014–2025',
            'source': 'Eurostat',
            'license': 'CC BY 4.0',
            'url': 'https://ec.europa.eu/eurostat/databrowser/view/tgs00010',
          }
        ],
        'total': 1,
        'failedSources': ['Destatis'],
      },
      StatTable.fromJson,
    );
    expect(r.single.title, 'Arbeitslosenquote nach Region');
    expect(r.single.meta, 'Tabelle tgs00010 · Zeitraum 2014–2025');
    expect(r.note, contains('Destatis'));
  });

  test('Archiv-Verlauf nur für Webadressen', () {
    expect(kbWebAddress('https://www.Bundestag.de/presse'),
        'www.bundestag.de/presse');
    expect(kbWebAddress('bundestag.de'), 'bundestag.de');
    expect(kbWebAddress('Angela Merkel'), isNull);
    final s = waybackFromJson(const {
      'timestamp': '20261210030358',
      'url': 'https://bundestag.de/',
    });
    expect(s.archiveUrl,
        'https://web.archive.org/web/20261210030358/https://bundestag.de/');
    expect(s.date, DateTime(2026, 12, 10));
    expect(waybackFromJson(const {}).statusCode, 200);
  });

  test('CORE: Autoren als Liste, Jahr und Link', () {
    final p = CorePaper.fromJson(const {
      'paperId': '1',
      'title': 'Microplastics',
      'year': 2023,
      'authors': ['A', 'B', 'C', 'D'],
      'citations': 5,
      'abstractFull': 'Langer Text',
      'url': 'https://core.ac.uk/works/1',
    });
    expect(p.meta, 'A, B, C und weitere · 2023 · 5-mal zitiert');
    expect(p.summary, 'Langer Text');
    final translated = CorePaper.fromJson(const {
      'title': 'Mikroplastik',
      'authors': 'A, B',
      'openAccess': 'https://core.ac.uk/download/1.pdf',
    });
    expect(translated.authors, ['A', 'B']);
    expect(translated.url, 'https://core.ac.uk/download/1.pdf');
  });

  group('Netzwerk mit GLEIF und Wikidata', () {
    const base = NetworkGraph(nodes: [
      NetworkNode(id: 'center', label: 'Muster AG', type: 'company'),
      NetworkNode(id: 'n0', label: 'BlackRock', type: 'company'),
    ], edges: [
      NetworkEdge(fromId: 'center', toId: 'n0', label: 'Eigentümer'),
    ]);

    test('Kanten kommen dazu, Namen und Kanten nur einmal', () {
      final extra = [
        OpenOwnershipEntity.fromJson(const {
          'name': 'Holding GmbH',
          'type': 'Direkte Muttergesellschaft',
          'from': 'Holding GmbH',
          'to': 'Muster AG',
          'source': 'GLEIF',
          'url': 'https://search.gleif.org/#/record/P1',
        }),
        OpenOwnershipEntity.fromJson(const {
          'name': 'Tochter GmbH',
          'type': 'Tochtergesellschaft',
          'from': 'Muster AG',
          'to': 'Tochter GmbH',
          'source': 'GLEIF',
        }),
        // Schon im Netzwerk: kein zweiter Knoten, keine zweite Kante.
        OpenOwnershipEntity.fromJson(const {
          'name': 'BlackRock',
          'relation': 'gehört (teilweise) zu',
          'property': 'P127',
          'from': 'Muster AG',
          'to': 'BlackRock',
          'source': 'Wikidata',
        }),
        // Eingehend: Anna arbeitet für die Muster AG.
        OpenOwnershipEntity.fromJson(const {
          'name': 'Anna Beispiel',
          'property': 'P108',
          'from': 'Anna Beispiel',
          'to': 'Muster AG',
          'source': 'Wikidata',
        }),
        // LittleSis bleibt in der eigenen Karte.
        OpenOwnershipEntity.fromJson(const {
          'name': 'Fonds',
          'from': 'Fonds',
          'to': 'Muster AG',
          'source': 'LittleSis',
        }),
        OpenOwnershipEntity.fromJson(const {}),
      ];
      final g = KaninchenbauService.withEdges(base, extra, 'Muster AG');
      expect(g.nodes.map((n) => n.label), [
        'Muster AG',
        'BlackRock',
        'Holding GmbH',
        'Tochter GmbH',
        'Anna Beispiel',
      ]);
      expect(g.edges.map((e) => e.label), [
        'Eigentümer',
        'Direkte Muttergesellschaft',
        'Tochtergesellschaft',
        'Mitarbeiter',
      ]);
      expect(g.edges.every((e) => e.fromId == 'center'), isTrue);
      expect(
          g.nodes.firstWhere((n) => n.label == 'Anna Beispiel').type, 'person');
    });

    test('ein ausgefallenes Netzwerk zeigt die neuen Kanten', () {
      const failed = NetworkGraph(nodes: [], edges: [], failed: true);
      final g = KaninchenbauService.withEdges(
          failed,
          [
            OpenOwnershipEntity.fromJson(const {
              'name': 'Holding GmbH',
              'type': 'Oberste Muttergesellschaft',
              'from': 'Holding GmbH',
              'to': 'Muster AG',
              'source': 'GLEIF',
            }),
          ],
          'Muster AG');
      expect(g.failed, isFalse);
      expect(g.nodes.first.id, 'center');
      expect(g.nodes, hasLength(2));
      expect(
          KaninchenbauService.withEdges(failed, const [], 'X').failed, isTrue);
    });
  });
}
