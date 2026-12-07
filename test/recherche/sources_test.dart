import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/services/kaninchenbau_service.dart';
import 'package:weltenbibliothek/screens/materie/tools/country_compare_tool.dart';
import 'package:weltenbibliothek/screens/materie/tools/cyber_threat_feed_screen.dart';
import 'package:weltenbibliothek/screens/materie/tools/email_osint_tool.dart';
import 'package:weltenbibliothek/services/eu_parliament_service.dart';
import 'package:weltenbibliothek/services/free_api_service.dart';
import 'package:weltenbibliothek/services/power_network_service.dart';
import 'package:weltenbibliothek/services/study_analyst_service.dart';
import 'package:weltenbibliothek/services/version_watcher_service.dart';

void main() {
  test('EU-Abstimmung mit und ohne Stimmenzahlen', () {
    final page = EuParliamentService.parseVotePage({
      'results': [
        {
          'id': 7,
          'display_title': 'Budget',
          'timestamp': '2026-11-26T12:00:00',
          'result': 'ADOPTED',
        },
      ],
      'total': 300,
      'has_next': true,
    });
    expect(page.total, 300);
    expect(page.hasNext, isTrue);
    expect(page.votes.single.total, isNull);

    final vote = EuParliamentService.parseVote({
      'id': 7,
      'stats': {
        'total': {'FOR': 300, 'AGAINST': 100, 'ABSTENTION': 0}
      },
    });
    expect(vote.total, 400);
    expect(vote.forRatio, 0.75);
  });

  test('Wayback-Versionen, neueste zuerst', () {
    expect(VersionWatcherService.parseSnapshots(''), isEmpty);
    final snaps = VersionWatcherService.parseSnapshots(
        '[["urlkey","timestamp","original","mimetype","statuscode","digest","length"],'
        '["k","20200101000000","https://nasa.gov","text/html","200","A","10"],'
        '["k","20260101000000","https://nasa.gov","text/html","200","B","20"]]');
    expect(snaps.map((s) => s.digest), ['B', 'A']);
  });

  test('E-Mail-Leaks: kein Treffer und Ausfall sind verschieden', () {
    expect(parseBreaches(404, ''), isEmpty);
    expect(parseBreaches(200, '{"breaches":[["B","A"]]}'), ['A', 'B']);
    expect(() => parseBreaches(503, ''), throwsA(isA<Exception>()));
    expect(() => parseBreaches(200, '{}'), throwsA(isA<Exception>()));
  });

  test('Ransomware-Feed', () {
    final item = parseRansomwareFeed('<rss><channel><item>'
            '<title>gruppe has just published a new victim : Beispiel GmbH</title>'
            '<category>DE</category>'
            '<pubDate>Mon, 07 Dec 2026 12:00:00 GMT</pubDate>'
            '<description>Ein &lt;b&gt;Text&lt;/b&gt;</description>'
            '</item></channel></rss>')
        .single;
    expect(item['group'], 'gruppe');
    expect(item['victim'], 'Beispiel GmbH');
    expect(item['published'], '07.12.2026');
    expect(item['description'], 'Ein Text');
  });

  test('Land nach deutschem Namen und Code', () {
    final countries = [
      {
        'name': {
          'common': 'Germany',
          'official': 'Federal Republic of Germany'
        },
        'translations': {
          'deu': {'common': 'Deutschland'}
        },
        'cca2': 'DE',
        'cca3': 'DEU',
      },
    ];
    expect(findCountry(countries, 'deutschland'), isNotNull);
    expect(findCountry(countries, 'DE'), isNotNull);
    expect(findCountry(countries, 'Atlantis'), isNull);
  });

  test('Artikel je Land werden gezählt', () {
    final impacts = KaninchenbauService.countByCountry([
      {'sourcecountry': 'Germany', 'title': 'a'},
      {'sourcecountry': 'Germany', 'title': 'b'},
      {'sourcecountry': 'France', 'title': 'c'},
    ]);
    expect(impacts, hasLength(2));
  });

  test('Power-Network: Beziehung mit Betrag und Quelle', () {
    final hit = PowerNetworkService.relationHit({
      'id': '1',
      'entity1': 'Siemens AG',
      'entity2': 'NASA',
      'relationType': 'Geschäft',
      'amount': 2000000,
      'currency': 'USD',
      'url': 'https://littlesis.org/relationships/1',
    });
    expect(hit.name, 'Siemens AG → NASA');
    expect(hit.details['Betrag'], r'2 Mio. $');
    expect(hit.sourceUrl, isNotNull);
  });

  test('LittleSis nennt die Gegenseite', () {
    final r = LittleSisRelation.fromJson({
      'entity1Id': '5',
      'entity2Id': '9',
      'entity1': 'A',
      'entity2': 'B',
      'entity1Type': 'person',
      'entity2Type': 'org',
      'relationType': 'Position',
    }, '9', 'B');
    expect(r.targetName, 'A');
    expect(r.targetType, 'person');
  });

  test('Ausfall: strict wirft, sonst leere Liste', () async {
    await http.runWithClient(() async {
      final api = FreeApiService.instance;
      expect(await api.fetchEarthquakes(), isEmpty);
      await expectLater(api.fetchEarthquakes(strict: true),
          throwsA(isA<http.ClientException>()));
      await expectLater(StudyAnalystService().search('NASA'),
          throwsA(isA<http.ClientException>()));
    }, () => MockClient((_) async => http.Response('', 503)));
  });
}
