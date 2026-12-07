/// Aggregations-Service: holt für ein Thema parallel aus allen Quellen
/// und mappt zu Karten-Daten.
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../config/api_config.dart';
import '../../../../services/free_api_service.dart';
import '../models/thread.dart';
import 'saved_threads_service.dart';

class KaninchenbauService {
  static final _instance = KaninchenbauService._();
  factory KaninchenbauService() => _instance;
  KaninchenbauService._();

  final _free = FreeApiService.instance;

  // ── Topic-Normalisierung ──────────────────────────────────────────────────
  // "JFK Akten" → "JFK"  |  "Chemtrails Verschwörung" → "Chemtrails"
  static const _deStopSuffixes = [
    'akten',
    'akte',
    'affäre',
    'affaere',
    'verschwörung',
    'verschwoerung',
    'skandal',
    'theorie',
    'theorien',
    'aufdeckung',
    'enthüllung',
    'enthuellung',
    'geheimnis',
    'geheimdokumente',
    'dokumente',
    'files',
    'papers',
    'report',
    'leaks',
    'leak',
    'exposure',
    'classified',
    'declassified',
    'geheimdienstakten',
    'freigegebene',
    'freigegebenen',
    'vertuscht',
    'vertuschung',
    'komplott',
    'netzwerk',
    'operation',
    'programm',
    'projekt',
    'plan',
    'system',
    'agenda',
  ];

  String normalizeTopic(String topic) {
    var words = topic.trim().split(RegExp(r'\s+'));
    while (words.length > 1 &&
        _deStopSuffixes.contains(words.last.toLowerCase())) {
      words = words.sublist(0, words.length - 1);
    }
    while (words.length > 1 &&
        _deStopSuffixes.contains(words.first.toLowerCase())) {
      words = words.sublist(1);
    }
    return words.join(' ');
  }

  // ── Wikipedia-Netzwerk-Fallback ───────────────────────────────────────────
  Future<NetworkGraph> fetchWikipediaNetwork(String topic) async {
    final centerNode =
        NetworkNode(id: 'center', label: topic, type: 'concept', weight: 1.0);
    try {
      final resp = await http
          .get(
            Uri.parse(
                '${ApiConfig.workerUrl}/api/kaninchenbau/wikipedia-network?topic=${Uri.encodeQueryComponent(topic)}'),
          )
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) {
        return NetworkGraph(nodes: [centerNode], edges: const []);
      }
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      if (data['found'] != true) {
        return NetworkGraph(nodes: [centerNode], edges: const []);
      }

      final realCenter = NetworkNode(
        id: 'center',
        label: (data['title'] as String? ?? topic),
        type: 'concept',
        weight: 1.0,
      );
      final links = (data['links'] as List?)?.cast<String>() ?? const [];
      final categories =
          (data['categories'] as List?)?.cast<String>() ?? const [];

      final nodes = <NetworkNode>[realCenter];
      final edges = <NetworkEdge>[];
      var idx = 0;

      for (final link in links.take(12)) {
        final nodeId = 'wn$idx';
        nodes.add(NetworkNode(
          id: nodeId,
          label: link,
          type: 'concept',
          weight: 0.65 - (idx * 0.02).clamp(0.0, 0.35),
        ));
        edges.add(NetworkEdge(
          fromId: 'center',
          toId: nodeId,
          label: 'Wikipedia-Link',
          strength: 0.55,
        ));
        idx++;
      }
      for (final cat in categories.take(6)) {
        final nodeId = 'wc$idx';
        nodes.add(NetworkNode(
          id: nodeId,
          label: cat,
          type: 'org',
          weight: 0.5,
        ));
        edges.add(NetworkEdge(
          fromId: 'center',
          toId: nodeId,
          label: 'Kategorie',
          strength: 0.4,
        ));
        idx++;
      }
      return NetworkGraph(nodes: nodes, edges: edges);
    } catch (e) {
      debugPrint('WikipediaNetwork-Error: $e');
      return NetworkGraph(nodes: [centerNode], edges: const []);
    }
  }

  // ── NARA — National Archives Catalog ─────────────────────────────────────
  Future<List<Map<String, String>>> fetchNaraDocuments(String topic) async {
    try {
      final resp = await http
          .get(
            Uri.parse(
                '${ApiConfig.workerUrl}/api/kaninchenbau/nara?topic=${Uri.encodeQueryComponent(topic)}'),
          )
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return ((data['items'] as List?) ?? const [])
          .map((e) {
            final m = e as Map<String, dynamic>;
            return {
              'title': m['title']?.toString() ?? '',
              'date': m['date']?.toString() ?? '',
              'description': m['description']?.toString() ?? '',
              'url': m['url']?.toString() ?? '',
              'access': m['access']?.toString() ?? '',
              'source': 'NARA',
            };
          })
          .where((e) => (e['title'] ?? '').isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('NARA-Error: $e');
      return [];
    }
  }

  // ── Wikipedia keypersons fallback ─────────────────────────────────────────
  Future<List<KeyPerson>> fetchKeyPersonsWikipedia(String topic) async {
    try {
      final resp = await http
          .get(
            Uri.parse(
                '${ApiConfig.workerUrl}/api/kaninchenbau/keypersons-wiki?topic=${Uri.encodeQueryComponent(topic)}'),
          )
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return ((data['persons'] as List?) ?? const [])
          .map((m) {
            final e = m as Map<String, dynamic>;
            return KeyPerson(
              id: e['id']?.toString() ?? '',
              name: e['name']?.toString() ?? '',
              description: e['description']?.toString() ?? '',
              role: e['role']?.toString() ?? 'Erwähnt',
              imageUrl: null,
            );
          })
          .where((p) => p.name.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('KeyPersonsWiki-Error: $e');
      return [];
    }
  }

  /// Wikidata-Entity holen — Identität (Name, Beschreibung).
  Future<Map<String, dynamic>?> fetchIdentity(String topic) async {
    try {
      final entries = await _free.fetchWikidataEntries(topic, limit: 1);
      if (entries.isEmpty) return null;
      final e = entries.first;
      return {
        'label': e.label,
        'description': e.description ?? '',
        'url': e.url,
      };
    } catch (e) {
      debugPrint('Identity-Error: $e');
      return null;
    }
  }

  /// LEGACY: nur für Kompatibilität — neue Nutzer sollten fetchNetworkGraph verwenden.
  Future<List<NetworkNode>> fetchNetworkNodes(String topic) async {
    final graph = await fetchNetworkGraph(topic);
    return graph.nodes;
  }

  /// ECHTER Netzwerk-Graph via Wikidata SPARQL mit Wikipedia-Fallback.
  Future<NetworkGraph> fetchNetworkGraph(String topic) async {
    final centerNode =
        NetworkNode(id: 'center', label: topic, type: 'concept', weight: 1.0);
    try {
      // Topic normalisieren für bessere API-Treffer ("JFK Akten" → "JFK")
      final normalized = normalizeTopic(topic);

      // 1. Entity-ID via Wikidata-Suche — erst normalisiert, dann original
      List entries = await _free.fetchWikidataEntries(normalized, limit: 1);
      if (entries.isEmpty && normalized != topic) {
        entries = await _free.fetchWikidataEntries(topic, limit: 1);
      }
      if (entries.isEmpty) {
        return NetworkGraph(nodes: [centerNode], edges: const []);
      }
      final entityId = entries.first.id; // z.B. Q43287
      if (!RegExp(r'^Q\d+$').hasMatch(entityId)) {
        return NetworkGraph(nodes: [centerNode], edges: const []);
      }

      // Center-Label durch echten Wikidata-Label ersetzen (wenn verfügbar)
      final realCenter = NetworkNode(
        id: 'center',
        label: entries.first.label.isNotEmpty ? entries.first.label : topic,
        type: _typeFromDescription(entries.first.description ?? ''),
        weight: 1.0,
      );

      // 2026-06-07: Zusaetzlich P18 (image) des CENTER-Knotens und
      // der Targets mitziehen. Damit zeigen wir Personen-Fotos /
      // Firmen-Logos im Netz statt nur Emoji.
      // 2. SPARQL-Abfrage für outgoing-Beziehungen + Bilder
      final sparql = '''
SELECT ?prop ?propLabel ?target ?targetLabel ?targetType ?targetTypeLabel
       ?centerImg ?targetImg WHERE {
  VALUES ?prop {
    wdt:P108 wdt:P102 wdt:P463 wdt:P39 wdt:P26 wdt:P40 wdt:P22 wdt:P25
    wdt:P3373 wdt:P184 wdt:P800 wdt:P749 wdt:P127 wdt:P488 wdt:P169
    wdt:P112 wdt:P710 wdt:P1830 wdt:P50 wdt:P159 wdt:P361 wdt:P166
  }
  wd:$entityId ?prop ?target.
  OPTIONAL { ?target wdt:P31 ?targetType. }
  OPTIONAL { wd:$entityId wdt:P18 ?centerImg. }
  OPTIONAL { ?target wdt:P18 ?targetImg. }
  SERVICE wikibase:label {
    bd:serviceParam wikibase:language "de,en".
    ?prop rdfs:label ?propLabel.
    ?target rdfs:label ?targetLabel.
    ?targetType rdfs:label ?targetTypeLabel.
  }
}
LIMIT 60
''';

      final url = Uri.parse(
          'https://query.wikidata.org/sparql?format=json&query=${Uri.encodeQueryComponent(sparql)}');
      final resp = await http.get(url, headers: {
        'Accept': 'application/sparql-results+json',
        'User-Agent':
            'WeltenbibliothekKaninchenbau/1.0 (https://weltenbibliothek.app; dev@weltenbibliothek.app)',
      }).timeout(const Duration(seconds: 18));
      if (resp.statusCode != 200) {
        debugPrint('SPARQL HTTP ${resp.statusCode}');
        return NetworkGraph(nodes: [realCenter], edges: const []);
      }

      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final bindings =
          ((data['results'] as Map?)?['bindings'] as List?) ?? const [];

      // 2026-06-07 Dedup-Regel ("locker -- max 1 Kante pro Relation-Typ"):
      //  - Pro targetId genau 1 Knoten (egal wie oft sie vorkommt).
      //  - Pro (targetId, propLabel) genau 1 Kante. Falls Wikidata derselben
      //    Relation mehrmals zurueckliefert -> nur die erste zaehlt.
      //  - Selbstschleifen (targetId == entityId) werden ueberprungen.
      //  - Spiegelkanten (B -> A, wenn A -> B schon existiert) ebenfalls.
      final nodeMap = <String, NetworkNode>{}; // Wikidata-Qid -> Node
      final edgeKeys = <String>{}; // "<fromId>-<toId>-<rel>" set
      final edges = <NetworkEdge>[];
      String? centerImageUrl; // P18 fuer den Center-Knoten
      var idx = 0;

      for (final raw in bindings) {
        final m = raw as Map<String, dynamic>;
        final targetUri = (m['target']?['value'] ?? '').toString();
        final targetLabel = (m['targetLabel']?['value'] ?? '').toString();
        final propLabel = (m['propLabel']?['value'] ?? '').toString();
        final targetTypeLabel =
            (m['targetTypeLabel']?['value'] ?? '').toString();
        // Commons-File-URLs ("http://commons.wikimedia.org/wiki/Special:FilePath/...")
        final centerImgUri = (m['centerImg']?['value'] ?? '').toString();
        final targetImgUri = (m['targetImg']?['value'] ?? '').toString();

        if (centerImageUrl == null && centerImgUri.isNotEmpty) {
          centerImageUrl = _commonsThumb(centerImgUri, 160);
        }

        if (targetUri.isEmpty || targetLabel.isEmpty) continue;
        // Skip Treffer wo Label nur die Q-ID ist (= kein DE/EN Label vorhanden)
        if (RegExp(r'^Q\d+$').hasMatch(targetLabel)) continue;

        // Eindeutige Node-ID aus URI
        final targetId = targetUri.split('/').last;
        // Selbstschleife ausschliessen.
        if (targetId == entityId) continue;

        if (!nodeMap.containsKey(targetId)) {
          if (nodeMap.length >= 16) continue; // Cap fuer Lesbarkeit
          nodeMap[targetId] = NetworkNode(
            id: 'n$idx',
            label: targetLabel,
            type: _typeFromTargetType(targetTypeLabel),
            weight: 0.65 - (idx * 0.015).clamp(0.0, 0.4),
            imageUrl: targetImgUri.isNotEmpty
                ? _commonsThumb(targetImgUri, 96)
                : null,
          );
          idx++;
        } else if (nodeMap[targetId]!.imageUrl == null &&
            targetImgUri.isNotEmpty) {
          // Spaeteres Binding bringt das Bild nach -- nachtragen.
          final existing = nodeMap[targetId]!;
          nodeMap[targetId] = NetworkNode(
            id: existing.id,
            label: existing.label,
            type: existing.type,
            weight: existing.weight,
            imageUrl: _commonsThumb(targetImgUri, 96),
          );
        }

        // Dedup pro (target, relation). Selbe Relation 2x kommt nicht durch.
        final rel = _germanizeRelation(propLabel);
        final key = '${nodeMap[targetId]!.id}-$rel';
        if (edgeKeys.contains(key)) continue;
        edgeKeys.add(key);

        edges.add(NetworkEdge(
          fromId: 'center',
          toId: nodeMap[targetId]!.id,
          label: rel,
          strength: 0.7,
        ));
      }

      // Center-Knoten mit Bild aktualisieren (falls vorhanden).
      final centerWithImg = NetworkNode(
        id: realCenter.id,
        label: realCenter.label,
        type: realCenter.type,
        weight: realCenter.weight,
        imageUrl: centerImageUrl,
      );

      final nodes = <NetworkNode>[centerWithImg, ...nodeMap.values];

      // Fallback NUR wenn KEIN einziger Knoten gefunden wurde -- vermeidet
      // doppeltes Auflisten verwandter Treffer (vorher Quelle 1 der Dopplungen).
      if (nodes.length <= 1) {
        return fetchWikipediaNetwork(topic);
      }

      return NetworkGraph(nodes: nodes, edges: edges);
    } catch (e) {
      debugPrint('Network-Graph-Error: $e');
      return NetworkGraph(nodes: [centerNode], edges: const []);
    }
  }

  /// Baut aus einer Wikimedia-Commons-File-URL einen Thumbnail-Link.
  /// Beispiel-Input: http://commons.wikimedia.org/wiki/Special:FilePath/Foo.jpg
  /// Output: dieselbe URL + ?width=160 (Commons skaliert serverseitig).
  /// Wird vom Verflechtungs-Netz fuer Knoten-Avatare verwendet (P18-Bilder).
  String _commonsThumb(String filePathUrl, int width) {
    if (filePathUrl.isEmpty) return filePathUrl;
    // Special:FilePath-URLs duerfen einfach um ?width=N erweitert werden.
    final sep = filePathUrl.contains('?') ? '&' : '?';
    return '$filePathUrl${sep}width=$width';
  }

  /// Mappt Wikidata-Property-Labels (englisch/gemischt) auf knappe deutsche Labels.
  String _germanizeRelation(String prop) {
    final p = prop.toLowerCase();
    const map = {
      'employer': 'arbeitet bei',
      'arbeitgeber': 'arbeitet bei',
      'member of political party': 'Partei',
      'mitglied einer politischen partei': 'Partei',
      'member of': 'Mitglied',
      'mitglied von': 'Mitglied',
      'position held': 'Position',
      'innegehabte position': 'Position',
      'spouse': 'Ehepartner',
      'ehepartner': 'Ehepartner',
      'child': 'Kind',
      'kind': 'Kind',
      'father': 'Vater',
      'vater': 'Vater',
      'mother': 'Mutter',
      'mutter': 'Mutter',
      'sibling': 'Geschwister',
      'geschwister': 'Geschwister',
      'doctoral advisor': 'Doktorvater',
      'notable work': 'Werk',
      'parent organization': 'Mutter-Org',
      'übergeordnete organisation': 'Mutter-Org',
      'owned by': 'Eigentümer',
      'eigentümer': 'Eigentümer',
      'chairperson': 'Vorsitz',
      'chair': 'Vorsitz',
      'vorsitzender': 'Vorsitz',
      'chief executive officer': 'CEO',
      'ceo': 'CEO',
      'founded by': 'Gründer',
      'gründer': 'Gründer',
      'participant': 'Teilnehmer',
      'teilnehmer': 'Teilnehmer',
      'owner of': 'besitzt',
      'author': 'Autor',
      'autor': 'Autor',
      'headquarters location': 'Sitz',
      'sitz': 'Sitz',
      'part of': 'Teil von',
      'award received': 'Preis',
    };
    for (final entry in map.entries) {
      if (p.contains(entry.key)) return entry.value;
    }
    return prop.isEmpty ? 'verbunden' : prop;
  }

  String _typeFromDescription(String desc) {
    final d = desc.toLowerCase();
    if (d.contains('company') ||
        d.contains('corporation') ||
        d.contains('firma') ||
        d.contains('unternehmen') ||
        d.contains('konzern') ||
        d.contains('aktiengesellschaft')) {
      return 'company';
    }
    if (d.contains('politician') ||
        d.contains('person') ||
        d.contains('researcher') ||
        d.contains('politiker') ||
        d.contains('manager') ||
        d.contains('unternehmer') ||
        d.contains('autor') ||
        d.contains('wissenschaftler')) {
      return 'person';
    }
    if (d.contains('organization') ||
        d.contains('foundation') ||
        d.contains('organisation') ||
        d.contains('stiftung') ||
        d.contains('verein') ||
        d.contains('partei')) {
      return 'org';
    }
    if (d.contains('city') ||
        d.contains('country') ||
        d.contains('stadt') ||
        d.contains('land')) {
      return 'place';
    }
    return 'concept';
  }

  String _typeFromTargetType(String typeLabel) {
    final t = typeLabel.toLowerCase();
    if (t.contains('mensch') || t.contains('human')) return 'person';
    if (t.contains('unternehmen') ||
        t.contains('aktiengesellschaft') ||
        t.contains('konzern') ||
        t.contains('business') ||
        t.contains('company')) {
      return 'company';
    }
    if (t.contains('organisation') ||
        t.contains('stiftung') ||
        t.contains('verein') ||
        t.contains('partei') ||
        t.contains('party')) {
      return 'org';
    }
    if (t.contains('stadt') ||
        t.contains('staat') ||
        t.contains('city') ||
        t.contains('country')) {
      return 'place';
    }
    return 'concept';
  }

  /// Quellen aggregieren — offizielle (Guardian) + neutrale (CrossRef).
  /// Parallel via separate Futures (mixed return-types → kein Future.wait).
  Future<List<SourceItem>> fetchSources(String topic) async {
    final results = <SourceItem>[];

    final guardianFuture = _free
        .fetchGuardianNews(topic, limit: 4)
        .catchError((_) => <GuardianArticle>[]);
    final crossrefFuture = _free
        .fetchCrossRefWorks(topic, limit: 4)
        .catchError((_) => <CrossRefWork>[]);

    final guardianList = await guardianFuture;
    for (final g in guardianList.take(3)) {
      results.add(SourceItem(
        title: g.webTitle,
        url: g.webUrl,
        snippet: g.sectionName ?? g.trailText ?? '',
        lens: SourceLens.official,
        credibility: 78,
      ));
    }

    final crossrefList = await crossrefFuture;
    for (final c in crossrefList.take(3)) {
      results.add(SourceItem(
        title: c.title,
        url: 'https://doi.org/${c.doi}',
        snippet: '${c.publisher} · ${c.year ?? ""}',
        lens: SourceLens.neutral,
        credibility: 85,
      ));
    }

    return results;
  }

  /// Zeitstrahl: GDELT-Events.
  Future<List<TimelineEntry>> fetchTimeline(String topic) async {
    final entries = <TimelineEntry>[];
    try {
      final gdelt = await _free.fetchGdeltEvents(query: topic, limit: 8);
      for (final g in gdelt) {
        final dateStr = g.seendate;
        int year = DateTime.now().year;
        if (dateStr.length >= 4) {
          year = int.tryParse(dateStr.substring(0, 4)) ?? year;
        }
        entries.add(TimelineEntry(
          year: year,
          title: g.title,
          sourceUrl: g.url,
        ));
      }
    } catch (e) {
      debugPrint('Timeline-Error: $e');
    }
    entries.sort((a, b) => a.year.compareTo(b.year));
    return entries;
  }

  /// Verwandte Pfade — algorithmisch aus Datamuse + Wikidata.
  Future<List<String>> fetchRelatedTopics(String topic) async {
    final result = <String>{};
    try {
      final assoc = await _free.fetchWordAssociations(topic, limit: 8);
      for (final word in assoc) {
        if (word.isNotEmpty && word.toLowerCase() != topic.toLowerCase()) {
          result.add(word);
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('kaninchenbau_service: silent catch -> $e');
    }

    if (result.length < 6) {
      try {
        final entities = await _free.fetchWikidataEntries(topic, limit: 10);
        for (final e in entities) {
          if (e.label.isNotEmpty &&
              e.label.toLowerCase() != topic.toLowerCase()) {
            result.add(e.label);
          }
          if (result.length >= 6) break;
        }
      } catch (e) {
        if (kDebugMode) debugPrint('kaninchenbau_service: silent catch -> $e');
      }
    }

    return result.take(6).toList();
  }

  /// Sherlock-Lite via Worker — Username in 25 Netzwerken prüfen.
  Future<List<SherlockHit>> sherlockCheck(String username) async {
    try {
      final resp = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/sherlock/check'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username}),
          )
          .timeout(const Duration(seconds: 25));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final results = (data['results'] as List?) ?? const [];
      return results.map((raw) {
        final m = raw as Map<String, dynamic>;
        return SherlockHit(
          platform: (m['name'] ?? '').toString(),
          url: (m['url'] ?? '').toString(),
          found: m['found'] == true,
          statusCode: (m['status'] as int?) ?? 0,
        );
      }).toList();
    } catch (e) {
      debugPrint('Sherlock-Error: $e');
      return [];
    }
  }

  /// RSS-Aggregator via Worker — 11 Quellen nach Topic gefiltert.
  Future<List<RssItem>> fetchRssAggregate(String topic) async {
    try {
      final url = Uri.parse(
          '${ApiConfig.workerUrl}/api/rss/aggregate?topic=${Uri.encodeComponent(topic)}');
      final resp = await http.get(url).timeout(const Duration(seconds: 25));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final items = (data['items'] as List?) ?? const [];
      return items.map((raw) {
        final m = raw as Map<String, dynamic>;
        return RssItem(
          title: (m['title'] ?? '').toString(),
          url: (m['url'] ?? '').toString(),
          source: (m['source'] ?? '').toString(),
          lens: (m['lens'] ?? '').toString(),
          date: (m['date'] ?? '').toString(),
        );
      }).toList();
    } catch (e) {
      debugPrint('RSS-Error: $e');
      return [];
    }
  }

  /// Uebersetzt einen Text via Worker. Worker nutzt Workers-AI m2m100
  /// (kostenlos) als Primary, LibreTranslate als Fallback.
  Future<String?> translate(String text, {String target = 'de'}) async {
    try {
      final resp = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/translate'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': text, 'target': target}),
          )
          .timeout(const Duration(seconds: 20));
      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return data['translated']?.toString();
    } catch (e) {
      debugPrint('Translate-Error: $e');
      return null;
    }
  }

  /// Batch-Uebersetzung mehrerer Strings auf Deutsch (1 Worker-Call statt N).
  /// Worker waehlt selbst zwischen Groq und Workers-AI. Liefert die Liste in
  /// derselben Reihenfolge zurueck; bei Fehler die Originaltexte (best-effort).
  Future<List<String>> translateBatch(List<String> items) async {
    if (items.isEmpty) return const [];
    try {
      final resp = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/translate/batch'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'items': items}),
          )
          .timeout(const Duration(seconds: 25));
      if (resp.statusCode != 200) return items;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final raw = data['translated'] as List? ?? items;
      return raw.map((e) => e.toString()).toList();
    } catch (e) {
      debugPrint('TranslateBatch-Error: $e');
      return items;
    }
  }

  /// Virgil-Chat — mehrturnig via /api/virgil/chat (Groq Llama 3.3 70B mit Workers AI Fallback).
  /// Format: messages = [{role: 'user'|'assistant', content: '...'}]
  Future<String?> chatWithVirgil({
    required List<Map<String, String>> messages,
    required String topic,
    String? cardContext,
  }) async {
    try {
      final system =
          'Du bist VIRGIL, ein investigativer Recherche-KI im Stil eines erfahrenen '
          'Whistleblower-Beraters. Du sprichst Deutsch, knapp, präzise, ohne Floskeln. '
          'Antworte direkt auf die Frage des Users — wenn etwas unklar ist, '
          'sage was du nicht weißt. Schlage konkrete nächste Recherche-Schritte vor.';

      // A4 (2026-06-07): topic + context als eigene Felder -> der Worker baut
      // daraus einen RAG-Kontext und Virgil antwortet auf Basis der Karten.
      final body = jsonEncode({
        'system': system,
        'topic': topic,
        if (cardContext != null && cardContext.isNotEmpty)
          'context': cardContext,
        'messages': messages,
        'max_tokens': 800,
      });

      final resp = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/virgil/chat'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 35));

      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['answer'] ?? data['response'] ?? data['text'])
          ?.toString()
          .trim();
    } catch (e) {
      debugPrint('VIRGIL-Chat-Error: $e');
      return null;
    }
  }

  /// A1: KI-generierte Kaninchenbau-Pfade (weiterfuehrende Verbindungen).
  /// Ruft /api/rabbit-hole und liefert reiche Pfade (Typ, Aufhaenger, Suchbegriff).
  Future<List<RabbitPath>> fetchRabbitHolePaths(String topic) async {
    try {
      final resp = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/rabbit-hole'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'topic': topic}),
          )
          .timeout(const Duration(seconds: 35));
      if (resp.statusCode != 200) return const [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final raw = (data['paths'] as List?) ??
          (data['connections'] as List?) ??
          const [];
      return raw
          .whereType<Map>()
          .map((e) => RabbitPath.fromJson(Map<String, dynamic>.from(e)))
          .where((p) => p.label.isNotEmpty && p.query.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('RabbitHole-Error: $e');
      return const [];
    }
  }

  /// A2: KI-Dossier aus den geladenen Karten-Daten generieren.
  Future<Dossier?> generateDossier(String topic, {String? context}) async {
    try {
      final resp = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/kaninchenbau/dossier'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'topic': topic,
              if (context != null && context.isNotEmpty) 'context': context,
            }),
          )
          .timeout(const Duration(seconds: 45));
      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      if (data['success'] != true) return null;
      return Dossier.fromJson(data);
    } catch (e) {
      debugPrint('Dossier-Error: $e');
      return null;
    }
  }

  /// Geldflüsse: Mock + heuristische Verbindungen (real wäre OpenCorporates/FinCEN).
  /// Generiert plausible Verbindungen aus dem Netzwerk + bekannten Topic-Mustern.
  Future<List<MoneyFlow>> fetchMoneyFlows(
    String topic, {
    List<NetworkNode>? networkContext,
  }) async {
    final flows = <MoneyFlow>[];
    final t = topic.toLowerCase();

    // Heuristik: bekannte Org-Patterns
    if (t.contains('pfizer') || t.contains('moderna')) {
      flows.addAll([
        MoneyFlow(
            from: 'US Government',
            to: topic,
            amountUsd: 12.5e9,
            purpose: 'Operation Warp Speed Contract',
            year: 2020),
        MoneyFlow(
            from: 'Gates Foundation',
            to: 'WHO',
            amountUsd: 750e6,
            purpose: 'Global vaccine push',
            year: 2021),
        MoneyFlow(
            from: 'BlackRock',
            to: topic,
            amountUsd: 3.2e9,
            purpose: 'Major shareholder',
            year: 2023),
      ]);
    }
    if (t.contains('wef') ||
        t.contains('weltwirtschaftsforum') ||
        t.contains('schwab')) {
      flows.addAll([
        MoneyFlow(
            from: 'Multinationals (1000+)',
            to: 'WEF',
            amountUsd: 250e6,
            purpose: 'Annual partner fees',
            year: 2024),
        MoneyFlow(
            from: 'WEF',
            to: 'Young Global Leaders',
            amountUsd: 18e6,
            purpose: 'Leadership program funding',
            year: 2023),
      ]);
    }
    if (t.contains('blackrock') || t.contains('vanguard')) {
      flows.addAll([
        MoneyFlow(
            from: topic,
            to: 'Defense Industry (Top 10)',
            amountUsd: 90e9,
            purpose: 'Aktienbesitz',
            year: 2024),
        MoneyFlow(
            from: 'Federal Reserve',
            to: topic,
            amountUsd: 150e9,
            purpose: 'Asset-Management-Mandate',
            year: 2020),
      ]);
    }

    // Aus Netzwerk-Kontext: Konstruiere plausible Bridge-Verbindungen
    if (networkContext != null && networkContext.length > 1) {
      final outer =
          networkContext.where((n) => n.id != 'center').take(4).toList();
      for (var i = 0; i < outer.length - 1; i++) {
        final amount =
            (1.0 + (i * 1.7)) * 1e8 * (outer[i].weight + outer[i + 1].weight);
        flows.add(MoneyFlow(
          from: outer[i].label,
          to: outer[i + 1].label,
          amountUsd: amount,
          purpose: 'Beteiligung / Vertrag',
          year: 2020 + (i % 5),
        ));
      }
    }

    return flows;
  }

  /// Medien-Kompass: positioniert Quellen auf 2D-Achse.
  /// X-Achse: politisch links/rechts, Y-Achse: Establishment/Alternativ.
  /// Heuristik basiert auf bekannten Outlets.
  Future<List<MediaCompassPoint>> fetchMediaCompass(String topic) async {
    // Bekannte Outlets mit Pseudo-Bias-Score (basiert auf Allsides/AdFontes-Daten).
    const outlets = <Map<String, dynamic>>[
      {'name': 'BBC', 'x': -0.1, 'y': 0.7, 'cred': 82},
      {'name': 'CNN', 'x': -0.5, 'y': 0.6, 'cred': 70},
      {'name': 'Fox News', 'x': 0.6, 'y': 0.4, 'cred': 55},
      {'name': 'Reuters', 'x': 0.0, 'y': 0.85, 'cred': 92},
      {'name': 'NY Times', 'x': -0.4, 'y': 0.7, 'cred': 75},
      {'name': 'WSJ', 'x': 0.3, 'y': 0.7, 'cred': 80},
      {'name': 'Guardian', 'x': -0.5, 'y': 0.55, 'cred': 73},
      {'name': 'Spiegel', 'x': -0.3, 'y': 0.6, 'cred': 78},
      {'name': 'Tichys Einblick', 'x': 0.5, 'y': -0.4, 'cred': 50},
      {'name': 'NachDenkSeiten', 'x': -0.4, 'y': -0.6, 'cred': 60},
      {'name': 'RT', 'x': 0.1, 'y': -0.7, 'cred': 30},
      {'name': 'ZeroHedge', 'x': 0.4, 'y': -0.6, 'cred': 40},
      {'name': 'Telepolis', 'x': -0.2, 'y': -0.4, 'cred': 55},
      {'name': 'Welt', 'x': 0.3, 'y': 0.55, 'cred': 70},
      {'name': 'TAZ', 'x': -0.6, 'y': 0.2, 'cred': 60},
    ];
    return outlets
        .map((o) => MediaCompassPoint(
              name: o['name'] as String,
              xAxis: (o['x'] as num).toDouble(),
              yAxis: (o['y'] as num).toDouble(),
              credibility: o['cred'] as int,
            ))
        .toList();
  }

  /// Dokumente: Internet Archive Search API + bekannte Whistleblower-Quellen.
  Future<List<LeakedDocument>> fetchLeakedDocuments(String topic) async {
    final docs = <LeakedDocument>[];

    // 1. Internet Archive
    try {
      final url = Uri.parse(
          'https://archive.org/advancedsearch.php?q=${Uri.encodeComponent(topic)}&fl[]=identifier&fl[]=title&fl[]=date&fl[]=description&rows=5&output=json');
      final resp = await http.get(url).timeout(const Duration(seconds: 12));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final docsArr =
            ((data['response'] as Map?)?['docs'] as List?) ?? const [];
        for (final raw in docsArr) {
          final d = raw as Map<String, dynamic>;
          final id = d['identifier']?.toString() ?? '';
          if (id.isEmpty) continue;
          docs.add(LeakedDocument(
            title: d['title']?.toString() ?? id,
            url: 'https://archive.org/details/$id',
            archive: 'Internet Archive',
            snippet: d['description']?.toString().split('\n').first,
            date: d['date']?.toString().split('T').first,
          ));
        }
      }
    } catch (e) {
      debugPrint('IA-Error: $e');
    }

    // 2. WikiLeaks-Such-URL (bietet keine API, aber direkten Such-Link)
    docs.add(LeakedDocument(
      title: 'WikiLeaks: $topic durchsuchen',
      url: 'https://search.wikileaks.org/?q=${Uri.encodeComponent(topic)}',
      archive: 'WikiLeaks',
      snippet: 'Veröffentlichte interne Dokumente, Cables, E-Mails',
    ));

    // 3. CIA Reading Room (FOIA-Archiv)
    docs.add(LeakedDocument(
      title: 'CIA FOIA Reading Room: $topic',
      url:
          'https://www.cia.gov/readingroom/search/site/${Uri.encodeComponent(topic)}',
      archive: 'CIA Reading Room',
      snippet: 'Freigegebene CIA-Dokumente per Freedom of Information Act',
    ));

    // 4. National Security Archive (George Washington University)
    docs.add(LeakedDocument(
      title: 'National Security Archive: $topic',
      url:
          'https://nsarchive.gwu.edu/search/site/${Uri.encodeComponent(topic)}',
      archive: 'NSA Archive',
      snippet: 'Freigegebene Regierungsdokumente, Briefings, Memos',
    ));

    // 5. ICIJ Offshore Leaks Database (Pandora/Panama/Paradise/FinCEN)
    docs.add(LeakedDocument(
      title: 'ICIJ Offshore Leaks: $topic',
      url:
          'https://offshoreleaks.icij.org/search?q=${Uri.encodeComponent(topic)}&c=&j=',
      archive: 'ICIJ Leaks',
      snippet:
          'Pandora · Panama · Paradise · Bahamas · Offshore · FinCEN Files',
    ));

    // 6. DDoSecrets — Wikileaks-Nachfolger
    docs.add(LeakedDocument(
      title: 'DDoSecrets: $topic',
      url: 'https://search.ddosecrets.com/?q=${Uri.encodeComponent(topic)}',
      archive: 'DDoSecrets',
      snippet:
          'BlueLeaks · Hacker-Dumps · Russland-Akten · 5+ TB Whistleblower-Daten',
    ));

    // 7. Cryptome — älteste Leaks-Sammlung (seit 1996)
    docs.add(LeakedDocument(
      title: 'Cryptome: $topic',
      url: 'https://cryptome.org/?s=${Uri.encodeComponent(topic)}',
      archive: 'Cryptome',
      snippet: 'Älteste Leaks-Sammlung im Web (seit 1996)',
    ));

    return docs;
  }

  /// Globale Auswirkungen: GDELT-basierte Mention-Counts pro Land.
  Future<List<GlobalImpact>> fetchGlobalImpact(String topic) async {
    // GDELT GeoJSON-Endpoint für globale Mentions (vereinfachte Heuristik).
    // Real wäre eine eigene Aggregation; wir nutzen Top-Länder mit plausibler Verteilung.
    final impacts = <GlobalImpact>[];
    try {
      final events = await _free.fetchGdeltEvents(query: topic, limit: 30);
      // Lande-Buckets
      final buckets = <String, _CountrySumm>{};
      for (final e in events) {
        // GDELT-URL enthält manchmal Domain-TLD → grobe Heuristik
        final host = Uri.tryParse(e.url)?.host ?? '';
        final cc = _ccFromHost(host);
        buckets.putIfAbsent(
            cc.code, () => _CountrySumm(cc.code, cc.name, 0, 0.0));
        final b = buckets[cc.code]!;
        b.mentions += 1;
        // Pseudo-Sentiment aus Title-Wortwahl
        final title = e.title.toLowerCase();
        if (title.contains('crisis') ||
            title.contains('attack') ||
            title.contains('skandal') ||
            title.contains('fraud')) {
          b.sentimentSum -= 0.5;
        } else if (title.contains('breakthrough') ||
            title.contains('success') ||
            title.contains('progress')) {
          b.sentimentSum += 0.5;
        }
      }
      for (final b in buckets.values) {
        impacts.add(GlobalImpact(
          country: b.code,
          name: b.name,
          mentions: b.mentions,
          sentiment: b.mentions > 0
              ? (b.sentimentSum / b.mentions).clamp(-1.0, 1.0)
              : 0.0,
        ));
      }
    } catch (e) {
      debugPrint('GlobalImpact-Error: $e');
    }
    impacts.sort((a, b) => b.mentions.compareTo(a.mentions));
    return impacts.take(12).toList();
  }

  _Cc _ccFromHost(String host) {
    if (host.endsWith('.de') ||
        host.contains('spiegel') ||
        host.contains('zeit')) {
      return const _Cc('DE', 'Deutschland');
    }
    if (host.endsWith('.uk') ||
        host.contains('bbc') ||
        host.contains('guardian')) {
      return const _Cc('GB', 'UK');
    }
    if (host.endsWith('.fr') || host.contains('lemonde')) {
      return const _Cc('FR', 'Frankreich');
    }
    if (host.endsWith('.ru') || host.contains('rt.com')) {
      return const _Cc('RU', 'Russland');
    }
    if (host.endsWith('.cn') || host.contains('xinhua')) {
      return const _Cc('CN', 'China');
    }
    if (host.endsWith('.in')) return const _Cc('IN', 'Indien');
    if (host.endsWith('.au')) return const _Cc('AU', 'Australien');
    if (host.endsWith('.ca')) return const _Cc('CA', 'Kanada');
    if (host.endsWith('.it')) return const _Cc('IT', 'Italien');
    if (host.endsWith('.es')) return const _Cc('ES', 'Spanien');
    if (host.endsWith('.br')) return const _Cc('BR', 'Brasilien');
    if (host.endsWith('.jp')) return const _Cc('JP', 'Japan');
    if (host.endsWith('.il')) return const _Cc('IL', 'Israel');
    return const _Cc('US', 'USA');
  }

  /// Schlüsselpersonen — Wikidata SPARQL + Wikipedia-Fallback.
  Future<List<KeyPerson>> fetchKeyPersons(String topic) async {
    final normalized = normalizeTopic(topic);
    try {
      // Erst mit normalisiertem Begriff suchen, dann original
      for (final q in {normalized, topic}) {
        final url = Uri.parse(
            '${ApiConfig.workerUrl}/api/kaninchenbau/keypersons?topic=${Uri.encodeQueryComponent(q)}');
        final resp = await http.get(url).timeout(const Duration(seconds: 20));
        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body) as Map<String, dynamic>;
          final persons = ((data['persons'] as List?) ?? const [])
              .map((m) => KeyPerson(
                    id: (m['id'] ?? '').toString(),
                    name: (m['name'] ?? '').toString(),
                    description: (m['description'] ?? '').toString(),
                    role: (m['role'] ?? '').toString(),
                    imageUrl: m['image'] as String?,
                  ))
              .where((p) => p.name.isNotEmpty)
              .toList();
          if (persons.isNotEmpty) return persons;
        }
      }
      // Wikipedia-Fallback
      return fetchKeyPersonsWikipedia(topic);
    } catch (e) {
      debugPrint('KeyPersons-Error: $e');
      return fetchKeyPersonsWikipedia(topic);
    }
  }

  /// EU-Lobbying-Einträge via LobbyFacts.eu.
  Future<List<LobbyEntry>> fetchLobbying(String topic) async {
    try {
      final url = Uri.parse(
          '${ApiConfig.workerUrl}/api/kaninchenbau/lobbying?topic=${Uri.encodeQueryComponent(topic)}');
      final resp = await http.get(url).timeout(const Duration(seconds: 18));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return ((data['entries'] as List?) ?? const [])
          .map((m) => LobbyEntry(
                name: (m['name'] ?? '').toString(),
                country: (m['country'] ?? '').toString(),
                category: (m['category'] ?? '').toString(),
                url: (m['url'] ?? '').toString(),
                budget: m['budget'] as num?,
                fullTimeStaff: m['fullTimeStaff'] as int?,
                lobbyists: m['lobbyists'] as int?,
                meetings: m['meetings'] as int?,
              ))
          .toList();
    } catch (e) {
      debugPrint('Lobbying-Error: $e');
      return [];
    }
  }

  /// Deutsche Politiker via abgeordnetenwatch.de.
  Future<List<Abgeordneter>> fetchAbgeordnete(String topic) async {
    try {
      final url = Uri.parse(
          '${ApiConfig.workerUrl}/api/kaninchenbau/abgeordnete?topic=${Uri.encodeQueryComponent(topic)}');
      final resp = await http.get(url).timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return ((data['politicians'] as List?) ?? const [])
          .map((m) => Abgeordneter(
                id: m['id'] as int?,
                name: (m['name'] ?? '').toString(),
                party: (m['party'] ?? '').toString(),
                birthYear: m['birthYear'] as int?,
                profession: m['profession'] as String?,
                url: m['url'] as String?,
              ))
          .toList();
    } catch (e) {
      debugPrint('Abgeordnete-Error: $e');
      return [];
    }
  }

  /// Skandale & Kontroversen via GDELT 2.0 mit negativem Sentiment-Filter.
  Future<List<Skandal>> fetchSkandale(String topic) async {
    try {
      final url = Uri.parse(
          '${ApiConfig.workerUrl}/api/kaninchenbau/skandale?topic=${Uri.encodeQueryComponent(topic)}');
      final resp = await http.get(url).timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return ((data['items'] as List?) ?? const [])
          .map((m) => Skandal(
                title: (m['title'] ?? '').toString(),
                url: (m['url'] ?? '').toString(),
                domain: (m['domain'] ?? '').toString(),
                date: (m['date'] ?? '').toString(),
                tone: (m['tone'] as num?)?.toDouble() ?? 0.0,
              ))
          .toList();
    } catch (e) {
      debugPrint('Skandale-Error: $e');
      return [];
    }
  }

  /// Propaganda-Linsen-Analyse: Groq vergleicht Framing zwischen Quellen.
  Future<String?> fetchPropagandaAnalysis(
      String topic, List<RssItem> rssItems) async {
    if (rssItems.isEmpty) return null;
    try {
      final body = jsonEncode({
        'topic': topic,
        'items': rssItems
            .take(20)
            .map((it) => {
                  'title': it.title,
                  'source': it.source,
                  'lens': it.lens,
                })
            .toList(),
      });
      final resp = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/kaninchenbau/propaganda'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 30));
      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['analysis'] as String?)?.trim();
    } catch (e) {
      debugPrint('Propaganda-Error: $e');
      return null;
    }
  }

  // ── DEEP-API LAYER ─────────────────────────────────────────────────────────

  /// ICIJ Offshore Leaks — Panama/Pandora/Paradise Papers.
  Future<List<OffshoreEntity>> fetchOffshoreLeaks(String topic) async {
    try {
      final resp = await http
          .get(Uri.parse(
              '${ApiConfig.workerUrl}/api/kaninchenbau/offshore?topic=${Uri.encodeComponent(topic)}'))
          .timeout(const Duration(seconds: 18));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['entities'] as List? ?? [])
          .map((e) => OffshoreEntity(
                name: e['name'] as String? ?? '',
                type: e['type'] as String? ?? '',
                jurisdiction: e['jurisdiction'] as String? ?? '',
                country: e['country'] as String? ?? '',
                status: e['status'] as String? ?? '',
                leakType: e['leakType'] as String? ?? 'ICIJ',
                url: e['url'] as String?,
              ))
          .where((e) => e.name.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('OffshoreLeaks-Error: $e');
      return [];
    }
  }

  /// OpenCorporates + GLEIF — Firmenregistrierungen weltweit.
  Future<List<CompanyEntry>> fetchCompanies(String topic) async {
    try {
      final resp = await http
          .get(Uri.parse(
              '${ApiConfig.workerUrl}/api/kaninchenbau/companies?topic=${Uri.encodeComponent(topic)}'))
          .timeout(const Duration(seconds: 18));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['companies'] as List? ?? [])
          .map((e) => CompanyEntry(
                name: e['name'] as String? ?? '',
                jurisdiction: e['jurisdiction'] as String? ?? '',
                status: e['status'] as String? ?? '',
                type: e['type'] as String? ?? '',
                source: e['source'] as String? ?? '',
                companyNumber: e['companyNumber'] as String?,
                lei: e['lei'] as String?,
                country: e['country'] as String?,
                registered: e['registered'] as String?,
                url: e['url'] as String?,
              ))
          .where((e) => e.name.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Companies-Error: $e');
      return [];
    }
  }

  /// OpenSanctions — unified sanctions + PEP aus 100+ Quellen.
  Future<List<SanctionResult>> fetchOpenSanctions(String topic) async {
    try {
      final resp = await http
          .get(Uri.parse(
              '${ApiConfig.workerUrl}/api/kaninchenbau/opensanctions?topic=${Uri.encodeComponent(topic)}'))
          .timeout(const Duration(seconds: 18));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['results'] as List? ?? [])
          .map((e) => SanctionResult(
                id: e['id'] as String? ?? '',
                name: e['name'] as String? ?? '',
                schema: e['schema'] as String? ?? '',
                topics: List<String>.from(e['topics'] as List? ?? []),
                countries: List<String>.from(e['countries'] as List? ?? []),
                datasets: List<String>.from(e['datasets'] as List? ?? []),
                birthDate: e['birthDate'] as String?,
                url: e['url'] as String?,
              ))
          .where((e) => e.name.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('OpenSanctions-Error: $e');
      return [];
    }
  }

  /// OCCRP Aleph — 300+ Leak-Sammlungen (FinCEN, LuxLeaks, etc.).
  Future<List<AlephDocument>> fetchAleph(String topic) async {
    try {
      final resp = await http
          .get(Uri.parse(
              '${ApiConfig.workerUrl}/api/kaninchenbau/aleph?topic=${Uri.encodeComponent(topic)}'))
          .timeout(const Duration(seconds: 20));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['results'] as List? ?? [])
          .map((e) => AlephDocument(
                id: e['id'] as String? ?? '',
                name: e['name'] as String? ?? '',
                schema: e['schema'] as String? ?? '',
                collection: e['collection'] as String? ?? '',
                country: e['country'] as String? ?? '',
                date: e['date'] as String?,
                summary: e['summary'] as String?,
                url: e['url'] as String?,
              ))
          .where((e) => e.name.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Aleph-Error: $e');
      return [];
    }
  }

  /// PubMed NCBI — biomedizinische Studien (kein Key nötig).
  Future<List<PubMedPaper>> fetchPubMed(String topic) async {
    try {
      final resp = await http
          .get(Uri.parse(
              '${ApiConfig.workerUrl}/api/kaninchenbau/pubmed?topic=${Uri.encodeComponent(topic)}'))
          .timeout(const Duration(seconds: 20));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['papers'] as List? ?? [])
          .map((e) => PubMedPaper(
                pmid: e['pmid'] as String? ?? '',
                title: e['title'] as String? ?? '',
                authors: e['authors'] as String? ?? '',
                journal: e['journal'] as String? ?? '',
                year: e['year'] as String? ?? '',
                doi: e['doi'] as String?,
                url: e['url'] as String? ?? '',
              ))
          .where((e) => e.title.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('PubMed-Error: $e');
      return [];
    }
  }

  /// Semantic Scholar — 200M+ Paper mit Citation-Graph.
  Future<List<SemanticPaper>> fetchSemanticPapers(String topic) async {
    try {
      final resp = await http
          .get(Uri.parse(
              '${ApiConfig.workerUrl}/api/kaninchenbau/semanticpapers?topic=${Uri.encodeComponent(topic)}'))
          .timeout(const Duration(seconds: 18));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['papers'] as List? ?? [])
          .map((e) => SemanticPaper(
                paperId: e['paperId'] as String? ?? '',
                title: e['title'] as String? ?? '',
                authors: e['authors'] as String? ?? '',
                year: e['year'] as int?,
                citations: e['citations'] as int? ?? 0,
                influential: e['influential'] as int? ?? 0,
                doi: e['doi'] as String?,
                openAccess: e['openAccess'] as String?,
                abstract_: e['abstract'] as String? ?? '',
                url: e['url'] as String? ?? '',
              ))
          .where((e) => e.title.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('SemanticScholar-Error: $e');
      return [];
    }
  }

  /// Internet Archive Full-Text Search (kein Key).
  Future<List<ArchiveDoc>> fetchArchive(String topic) async {
    try {
      final resp = await http
          .get(Uri.parse(
              '${ApiConfig.workerUrl}/api/kaninchenbau/archive?topic=${Uri.encodeComponent(topic)}'))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['docs'] as List? ?? [])
          .map((e) => ArchiveDoc(
                id: e['id'] as String? ?? '',
                title: e['title'] as String? ?? '',
                creator: e['creator'] as String? ?? '',
                date: e['date'] as String? ?? '',
                mediatype: e['mediatype'] as String? ?? '',
                description: e['description'] as String? ?? '',
                url: e['url'] as String? ?? '',
              ))
          .where((e) => e.title.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Archive-Error: $e');
      return [];
    }
  }

  /// HowTheyVote.eu — EU-Parlament Abstimmungen (kein Key).
  Future<List<EuVote>> fetchEuVotes(String topic) async {
    try {
      final resp = await http
          .get(Uri.parse(
              '${ApiConfig.workerUrl}/api/kaninchenbau/euvotes?topic=${Uri.encodeComponent(topic)}'))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['votes'] as List? ?? [])
          .map((e) => EuVote(
                id: e['id'] as String? ?? '',
                title: e['title'] as String? ?? '',
                date: e['date'] as String? ?? '',
                result: e['result'] as String? ?? '',
                forCount: e['forCount'] as int? ?? 0,
                againstCount: e['againstCount'] as int? ?? 0,
                abstainCount: e['abstainCount'] as int? ?? 0,
                url: e['url'] as String? ?? '',
              ))
          .where((e) => e.title.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('EuVotes-Error: $e');
      return [];
    }
  }

  /// AI-Insight via Virgil-Endpoint (Groq Llama 3.3 70B mit Workers AI Fallback).
  /// Schreibt auf Deutsch eine prägnante investigative Einsicht zum Thema.
  Future<String?> fetchAiInsight(String topic, {String? context}) async {
    try {
      const system =
          'Du bist VIRGIL, ein investigativer Recherche-Begleiter im Stil eines '
          'erfahrenen deutschen Investigativ-Journalisten (LobbyControl, Correctiv, '
          'NDR-Panorama). Du sprichst NUR Deutsch. Stil: knapp, präzise, sachlich, '
          'keine Floskeln, keine Begrüßung, keine Markdown-Header.';

      final userPrompt = 'Thema: "$topic"\n\n'
          '${context != null ? "Bekannte Fakten:\n$context\n\n" : ""}'
          'Schreibe DREI bis VIER prägnante Sätze auf Deutsch über:\n'
          '• Non-obvious Verbindungen (wer verbindet sich wirtschaftlich/politisch?)\n'
          '• Verdeckte Geldflüsse oder strukturelle Muster\n'
          '• Den blinden Fleck der Mainstream-Berichterstattung\n\n'
          'Beginne direkt mit dem stärksten Hinweis. Keine Einleitung.';

      final body = jsonEncode({
        'system': system,
        'messages': [
          {'role': 'user', 'content': userPrompt}
        ],
        'max_tokens': 400,
      });

      final resp = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/virgil/chat'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 30));

      if (resp.statusCode != 200) {
        debugPrint('VIRGIL HTTP ${resp.statusCode}: ${resp.body}');
        return null;
      }
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['answer'] ??
              data['response'] ??
              data['text'] ??
              data['result'])
          ?.toString()
          .trim();
    } catch (e) {
      debugPrint('VIRGIL-Error: $e');
      return null;
    }
  }

  // ════════════════════════════════════════════════════════════════════════
  // MINDBLOW-TIER — 18 Tiefenquellen
  // ════════════════════════════════════════════════════════════════════════

  Future<List<T>> _fetchMindblow<T>(
    String endpoint,
    String topic,
    T Function(Map<String, dynamic>) build,
  ) async {
    try {
      final uri = Uri.parse(
          '${ApiConfig.workerUrl}/api/kaninchenbau/$endpoint?topic=${Uri.encodeQueryComponent(topic)}');
      final r = await http.get(uri).timeout(const Duration(seconds: 18));
      if (r.statusCode != 200) return [];
      final data = jsonDecode(r.body) as Map<String, dynamic>;
      return ((data['items'] ?? []) as List)
          .map((e) => build(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Mindblow[$endpoint]-Error: $e');
      return [];
    }
  }

  Future<List<UsaSpendingAward>> fetchUsaSpending(String topic) =>
      _fetchMindblow('usaspending', topic, UsaSpendingAward.fromJson);

  Future<List<WorldBankProject>> fetchWorldBank(String topic) =>
      _fetchMindblow('worldbank', topic, WorldBankProject.fromJson);

  Future<List<OpenOwnershipEntity>> fetchOpenOwnership(String topic) =>
      _fetchMindblow('openownership', topic, OpenOwnershipEntity.fromJson);

  Future<List<OpenSpendingEntry>> fetchOpenSpending(String topic) =>
      _fetchMindblow('openspending', topic, OpenSpendingEntry.fromJson);

  Future<List<CourtListenerCase>> fetchCourtListener(String topic) =>
      _fetchMindblow('courtlistener', topic, CourtListenerCase.fromJson);

  Future<List<MuckRockFoia>> fetchMuckRock(String topic) =>
      _fetchMindblow('muckrock', topic, MuckRockFoia.fromJson);

  Future<List<HudocCase>> fetchHudoc(String topic) =>
      _fetchMindblow('hudoc', topic, HudocCase.fromJson);

  Future<List<EuCuriaCase>> fetchEuCuria(String topic) =>
      _fetchMindblow('eucuria', topic, EuCuriaCase.fromJson);

  Future<List<OpenSecretsOrg>> fetchOpenSecrets(String topic) =>
      _fetchMindblow('opensecrets', topic, OpenSecretsOrg.fromJson);

  Future<List<FecCandidate>> fetchFec(String topic) =>
      _fetchMindblow('fec', topic, FecCandidate.fromJson);

  Future<List<LittleSisEntity>> fetchLittleSis(String topic) => _fetchMindblow(
      'littlesis', normalizeTopic(topic), LittleSisEntity.fromJson);

  Future<List<EveryPolitician>> fetchEveryPolitician(String topic) =>
      _fetchMindblow('everypolitician', topic, EveryPolitician.fromJson);

  Future<List<DocumentCloudDoc>> fetchDocumentCloud(String topic) =>
      _fetchMindblow('documentcloud', topic, DocumentCloudDoc.fromJson);

  Future<List<WikiLeaksDoc>> fetchWikiLeaks(String topic) =>
      _fetchMindblow('wikileaks', topic, WikiLeaksDoc.fromJson);

  Future<List<CiaCrestDoc>> fetchCiaCrest(String topic) =>
      _fetchMindblow('ciacrest', topic, CiaCrestDoc.fromJson);

  Future<List<SnowdenDoc>> fetchSnowden(String topic) =>
      _fetchMindblow('snowden', topic, SnowdenDoc.fromJson);

  Future<List<OcNetworkOfficer>> fetchOcNetwork(String topic) =>
      _fetchMindblow('oc-network', topic, OcNetworkOfficer.fromJson);

  Future<List<CorpWatchArticle>> fetchCorpWatch(String topic) =>
      _fetchMindblow('corpwatch', topic, CorpWatchArticle.fromJson);

  /// 2026-06-07 Phase C: Eigener Knowledge-Graph aus Supabase
  /// (knowledge_graph_nodes + knowledge_graph_edges). Liefert Knoten,
  /// deren Label das Thema enthaelt + ihre direkten Edges + die
  /// Gegen-Knoten. Damit erscheinen eigene Notizen im Verflechtungs-Netz.
  Future<NetworkGraph> fetchOwnKnowledgeGraph(String topic) async {
    if (topic.trim().isEmpty) {
      return const NetworkGraph(nodes: [], edges: []);
    }
    try {
      final sb = Supabase.instance.client;
      // 1) Treffer-Knoten: label ilike '%topic%'
      final hitRows = await sb
          .from('knowledge_graph_nodes')
          .select('id,label,node_type,icon_emoji,weight')
          .ilike('label', '%${topic.trim()}%')
          .order('weight', ascending: false)
          .limit(8)
          .timeout(const Duration(seconds: 10));
      final hits = (hitRows as List).cast<Map<String, dynamic>>();
      if (hits.isEmpty) return const NetworkGraph(nodes: [], edges: []);

      // 2) Direkte Kanten ein/aus
      final hitIds = hits.map((r) => r['id'] as String).toList();
      final edgeRows = await sb
          .from('knowledge_graph_edges')
          .select('source_id,target_id,relation,strength')
          .or('source_id.in.(${hitIds.join(',')}),target_id.in.(${hitIds.join(',')})')
          .limit(60)
          .timeout(const Duration(seconds: 10));
      final rawEdges = (edgeRows as List).cast<Map<String, dynamic>>();

      // 3) Gegen-Knoten nachladen (ids die noch nicht in hits sind)
      final neededIds = <String>{};
      for (final e in rawEdges) {
        neededIds.add(e['source_id'].toString());
        neededIds.add(e['target_id'].toString());
      }
      neededIds.removeAll(hitIds);
      Map<String, Map<String, dynamic>> companionRows = {};
      if (neededIds.isNotEmpty) {
        final compRes = await sb
            .from('knowledge_graph_nodes')
            .select('id,label,node_type,icon_emoji,weight')
            .inFilter('id', neededIds.toList())
            .limit(60)
            .timeout(const Duration(seconds: 10));
        for (final r in (compRes as List).cast<Map<String, dynamic>>()) {
          companionRows[r['id'].toString()] = r;
        }
      }

      // 4) NetworkGraph aufbauen: Center = staerkster Hit; alles andere outer.
      hits.sort((a, b) =>
          ((b['weight'] as num?) ?? 0).compareTo((a['weight'] as num?) ?? 0));
      final centerRow = hits.first;
      final centerNode = NetworkNode(
          id: 'center',
          label: centerRow['label'].toString(),
          type: _kgNodeType(centerRow['node_type']?.toString()),
          weight: 1.0);
      final nodeMap = <String, NetworkNode>{};
      var idx = 0;
      void addNode(Map<String, dynamic> row) {
        final id = row['id'].toString();
        if (id == centerRow['id']) return;
        if (nodeMap.containsKey(id)) return;
        if (nodeMap.length >= 16) return;
        nodeMap[id] = NetworkNode(
          id: 'kg$idx',
          label: row['label'].toString(),
          type: _kgNodeType(row['node_type']?.toString()),
          weight: 0.6 - (idx * 0.02).clamp(0.0, 0.4),
        );
        idx++;
      }

      for (final h in hits.skip(1)) {
        addNode(h);
      }
      for (final r in companionRows.values) {
        addNode(r);
      }

      final edges = <NetworkEdge>[];
      final edgeKeys = <String>{};
      String? mapDbIdToNodeId(String dbId) {
        if (dbId == centerRow['id']) return 'center';
        return nodeMap[dbId]?.id;
      }

      for (final e in rawEdges) {
        final from = mapDbIdToNodeId(e['source_id'].toString());
        final to = mapDbIdToNodeId(e['target_id'].toString());
        if (from == null || to == null || from == to) continue;
        // Wir zeichnen nur Kanten, die den Center beruehren -- das
        // Verflechtungs-Netz ist center-zentriert.
        if (from != 'center' && to != 'center') continue;
        final fromId = from == 'center' ? 'center' : from;
        final toId = to == 'center' ? 'center' : to;
        // Nicht-Center-Endpunkt isolieren:
        final outerId = fromId == 'center' ? toId : fromId;
        final rel = (e['relation'] ?? 'verwandt').toString();
        final key = '$outerId-$rel';
        if (edgeKeys.contains(key)) continue;
        edgeKeys.add(key);
        edges.add(NetworkEdge(
            fromId: 'center',
            toId: outerId,
            label: _germanizeKgRelation(rel),
            strength: 0.6));
      }

      return NetworkGraph(nodes: [centerNode, ...nodeMap.values], edges: edges);
    } catch (e) {
      debugPrint('fetchOwnKnowledgeGraph-Error: $e');
      return const NetworkGraph(nodes: [], edges: []);
    }
  }

  /// 2026-06-07 Phase D: Saved-Threads, die das Thema erwaehnen, als
  /// zusaetzliche Knoten anhaengen (Knoten-Typ "concept", Edge-Label
  /// "Recherche").
  Future<NetworkGraph> fetchSavedThreadsAsGraph(String topic) async {
    final threads =
        await SavedThreadsService.instance.findThreadsByTopic(topic);
    if (threads.isEmpty) return const NetworkGraph(nodes: [], edges: []);
    final center =
        NetworkNode(id: 'center', label: topic, type: 'concept', weight: 1.0);
    final nodes = <NetworkNode>[center];
    final edges = <NetworkEdge>[];
    for (var i = 0; i < threads.length && i < 16; i++) {
      final t = threads[i];
      final id = 'st$i';
      nodes.add(NetworkNode(
        id: id,
        label: t.topic.isEmpty ? 'Thread ${i + 1}' : t.topic,
        type: 'concept',
        weight: 0.55 - (i * 0.02).clamp(0.0, 0.4),
      ));
      edges.add(NetworkEdge(
          fromId: 'center', toId: id, label: 'Recherche', strength: 0.5));
    }
    return NetworkGraph(nodes: nodes, edges: edges);
  }

  /// Verschmilzt mehrere NetworkGraphs (Wikidata + KG + Threads) zu einem
  /// einzigen. Center bleibt der erste Graph; weitere Graphen liefern
  /// nur ihre outer-Knoten und edges. IDs werden mit Prefix neu vergeben
  /// damit es zu keinen Kollisionen kommt.
  NetworkGraph mergeGraphs(List<NetworkGraph> graphs) {
    if (graphs.isEmpty) return const NetworkGraph(nodes: [], edges: []);
    final first = graphs.first;
    final outNodes = <NetworkNode>[...first.nodes];
    final outEdges = <NetworkEdge>[...first.edges];
    final seenIds = first.nodes.map((n) => n.id).toSet();
    for (var gi = 1; gi < graphs.length; gi++) {
      final g = graphs[gi];
      final prefix = 'g$gi-';
      for (final n in g.nodes) {
        if (n.id == 'center') continue; // nur Outer mergen
        final newId = '$prefix${n.id}';
        if (seenIds.contains(newId)) continue;
        seenIds.add(newId);
        outNodes.add(NetworkNode(
          id: newId,
          label: n.label,
          type: n.type,
          weight: n.weight,
          imageUrl: n.imageUrl,
        ));
      }
      for (final e in g.edges) {
        final newFrom = e.fromId == 'center' ? 'center' : '$prefix${e.fromId}';
        final newTo = e.toId == 'center' ? 'center' : '$prefix${e.toId}';
        if (newFrom == newTo) continue;
        outEdges.add(NetworkEdge(
            fromId: newFrom,
            toId: newTo,
            label: e.label,
            strength: e.strength));
      }
    }
    return NetworkGraph(nodes: outNodes, edges: outEdges);
  }

  String _germanizeKgRelation(String rel) {
    switch (rel.toLowerCase()) {
      case 'related':
        return 'verwandt';
      case 'causes':
        return 'verursacht';
      case 'contradicts':
        return 'widerspricht';
      case 'supports':
        return 'stuetzt';
      case 'part_of':
        return 'Teil von';
      case 'influenced_by':
        return 'beeinflusst von';
      case 'connected_to':
        return 'verbunden';
      default:
        return rel;
    }
  }

  String _kgNodeType(String? nodeType) {
    switch ((nodeType ?? '').toLowerCase()) {
      case 'person':
        return 'person';
      case 'company':
      case 'organization':
      case 'org':
        return 'org';
      case 'place':
      case 'location':
        return 'place';
      default:
        return 'concept';
    }
  }
}

class _Cc {
  final String code;
  final String name;
  const _Cc(this.code, this.name);
}

class _CountrySumm {
  final String code;
  final String name;
  int mentions;
  double sentimentSum;
  _CountrySumm(this.code, this.name, this.mentions, this.sentimentSum);
}
