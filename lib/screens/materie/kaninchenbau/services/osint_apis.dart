/// 🕵️ OSINT-Quellen für die Recherche-Karten, alle ohne eigenen Schlüssel.
///
///  • OpenAlex            — wissenschaftliche Arbeiten
///  • UN-Sanktionsliste   — Personen und Organisationen
///  • SEC EDGAR           — US-Firmen-Filings
///  • OpenCorporates      — Firmen (nur mit Zugang, sonst leer)
///  • LittleSis           — Beziehungen zwischen Personen und Firmen
///  • Wayback Machine     — archivierte Fassungen
///  • CourtListener       — Suchlinks zu US-Gerichtsakten
///  • Faktenchecks        — über unseren Server, sonst Suchlinks
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../../config/api_config.dart';
import '../models/thread.dart';
import 'kb_result.dart';

class OsintApis {
  static final OsintApis instance = OsintApis._();
  OsintApis._();

  Future<List<AcademicPaper>> fetchOpenAlexPapers(String topic) => loadKb(
        'openalex',
        topic,
        (m) => AcademicPaper(
          title: kbText(m['title']),
          doi: kbText(m['doi']),
          authors: kbTexts(m['authors']),
          year: kbInt(m['year']),
          citations: kbInt(m['citations']) ?? 0,
          url: kbText(m['url']),
          source: 'OpenAlex',
        ),
        list: 'results',
      );

  /// Geprüft wird die UN-Liste. Für EU, USA und UK gibt es Suchlinks.
  Future<List<SanctionEntry>> fetchSanctions(String topic) => loadKb(
        'opensanctions',
        topic,
        (m) => SanctionEntry(
          name: kbText(m['name']),
          type: kbText(m['schema']),
          sanctioningAuthorities: const ['UN'],
          country: kbTexts(m['countries']).join(', '),
          reason: kbText(m['notes']),
          url: kbTextOrNull(m['url']),
        ),
        list: 'results',
      );

  Future<List<Shareholding>> fetchSecHoldings(String topic,
      {int limit = 5}) async {
    try {
      // Full-text search von EDGAR (gibt Filings-Treffer zurück)
      final data = await kbGetJson(Uri.parse(
              'https://efts.sec.gov/LATEST/search-index?q=${Uri.encodeComponent(topic)}&forms=13F-HR&hits=$limit'))
          as Map<String, dynamic>;
      final hits = ((data['hits'] as Map?)?['hits'] as List?) ?? const [];
      return hits.map((raw) {
        final m = raw as Map<String, dynamic>;
        final src = (m['_source'] as Map?) ?? {};
        final displayNames = kbTexts(src['display_names']);
        return Shareholding(
          holder: displayNames.isNotEmpty ? displayNames.first : 'Unknown',
          company: topic,
          source: 'SEC EDGAR',
          url:
              'https://www.sec.gov/cgi-bin/browse-edgar?action=getcompany&CIK=${kbTexts(src['ciks']).firstOrNull ?? ''}',
        );
      }).toList();
    } catch (e) {
      debugPrint('SEC-Error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchOpenCorporates(String topic,
      {int limit = 5}) async {
    try {
      final url = Uri.parse(
          'https://api.opencorporates.com/v0.4.5/companies/search?q=${Uri.encodeComponent(topic)}&per_page=$limit&format=json');
      final resp = await http.get(url).timeout(const Duration(seconds: 12));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final results =
          ((data['results'] as Map?)?['companies'] as List?) ?? const [];
      return results.map((raw) {
        final r = raw as Map<String, dynamic>;
        final c = (r['company'] as Map?) ?? {};
        return {
          'name': c['name']?.toString() ?? '',
          'jurisdiction': c['jurisdiction_code']?.toString() ?? '',
          'status': c['current_status']?.toString() ?? '',
          'created': c['incorporation_date']?.toString() ?? '',
          'url': c['opencorporates_url']?.toString() ?? '',
        };
      }).toList();
    } catch (e) {
      debugPrint('OpenCorporates-Error: $e');
      return [];
    }
  }

  Future<List<PowerRelation>> fetchLittleSisRelations(String topic) => loadKb(
        'relations',
        topic,
        (m) => PowerRelation(
          entity1: kbText(m['entity1']),
          entity2: kbText(m['entity2']),
          relationType: kbText(m['relationType']),
          description: kbText(m['description']),
          amount: kbInt(m['amount']),
          currency: kbTextOrNull(m['currency']) ?? 'USD',
          url: kbTextOrNull(m['url']),
        ),
      );

  /// Archivierte Fassungen des deutschen Wikipedia-Artikels, neueste zuerst.
  Future<List<WaybackSnapshot>> fetchWaybackSnapshots(String topic,
          {int limit = 100}) =>
      guardKb(() async {
        final page =
            'de.wikipedia.org/wiki/${Uri.encodeComponent(topic.trim().replaceAll(' ', '_'))}';
        // Ein negatives Limit liefert die neuesten Einträge.
        final data = await kbGetJson(
          kbSourceUri('https://web.archive.org/cdx/search/cdx'
              '?url=${Uri.encodeQueryComponent(page)}&output=json'
              '&limit=-$limit&filter=statuscode:200'
              '&fl=timestamp,original,statuscode'),
          seconds: 30,
        ) as List;
        final rows = data.skip(1).map(kbTexts).where((r) => r.length >= 3);
        final snapshots = [
          for (final row in rows)
            WaybackSnapshot(
              url: row[1],
              archiveUrl: 'https://web.archive.org/web/${row[0]}/${row[1]}',
              timestamp: row[0],
              statusCode: int.tryParse(row[2]) ?? 200,
            ),
        ]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return KbResult(
          snapshots,
          links: [
            KbLink('Alle Fassungen im Archiv',
                'https://web.archive.org/web/*/https://$page'),
          ],
        );
      });

  Future<List<CourtCase>> fetchCourtCases(String topic) => loadKb(
        'courtlistener',
        topic,
        (m) => CourtCase(
          caseName: kbText(m['caseName']),
          court: kbText(m['court']),
          snippet: kbText(m['snippet']),
          date: kbText(m['dateFiled']),
          url: kbTextOrNull(m['url']),
        ),
      );

  /// Faktenchecks über unseren Server. Ohne Datenzugang bleiben Suchlinks.
  Future<List<FactCheck>> fetchFactChecks(String topic) {
    final q = Uri.encodeQueryComponent(topic);
    final links = [
      KbLink('Suchlink Correctiv', 'https://correctiv.org/?s=$q'),
      KbLink('Suchlink Snopes', 'https://www.snopes.com/?s=$q'),
      KbLink('Suchlink Politifact', 'https://www.politifact.com/search/?q=$q'),
    ];
    return guardKb<FactCheck>(() async {
      final data = await kbGetJson(
              Uri.parse('${ApiConfig.workerUrl}/api/factcheck/search?q=$q'))
          as Map<String, dynamic>;
      if (data['fallback'] == true) {
        return KbResult(const [], linksOnly: true, links: links);
      }
      final checks = [
          for (final c in (data['claims'] as List? ?? const []).cast<Map>())
            for (final r in (c['claimReview'] as List? ?? const []).cast<Map>())
              FactCheck(
                claim: kbText(c['text']),
                claimant: kbText(c['claimant']),
                verdict: kbText(r['textualRating']),
                publisher: r['publisher'] is Map
                    ? kbText((r['publisher'] as Map)['name'])
                    : '',
                url: kbTextOrNull(r['url']),
                date: kbText(r['reviewDate']),
              ),
      ];
      return KbResult(
        checks,
        note: checks.any((c) => c.publisher == 'KI-Analyse')
            ? 'KI-Analyse: automatische Einschätzung ohne geprüfte Quelle. '
                'Bitte selbst nachprüfen.'
            : null,
        links: links,
      );
    }, links: links);
  }
}
