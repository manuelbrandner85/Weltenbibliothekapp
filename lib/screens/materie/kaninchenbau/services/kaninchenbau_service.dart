/// Aggregations-Service: holt für ein Thema parallel aus allen Quellen
/// und mappt zu Karten-Daten.
library;

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../config/api_config.dart';
import '../../../../services/free_api_service.dart';
import '../models/kb_sources.dart';
import '../models/thread.dart';
import 'kb_result.dart';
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

  // ── Gemeinsame Abrufe ─────────────────────────────────────────────────────
  final _running = <String, Future<Object?>>{};
  final _startedAt = <String, DateTime>{};

  /// Ein Abruf für mehrere Karten, zehn Minuten gültig. Fehler werden nicht
  /// behalten, damit "Erneut versuchen" wirklich neu lädt.
  Future<T> _shared<T>(String key, Future<T> Function() load) {
    final now = DateTime.now();
    _startedAt.removeWhere((k, at) {
      final old = now.difference(at).inMinutes >= 10;
      if (old) _running.remove(k);
      return old;
    });
    final known = _running[key];
    if (known is Future<T>) return known;
    final future = load();
    _running[key] = future;
    _startedAt[key] = now;
    unawaited(future.then<void>((_) {}, onError: (Object _) {
      _running.remove(key);
      _startedAt.remove(key);
    }));
    return future;
  }

  /// JSON von unserem Server. Wirft, wenn keine Quelle geantwortet hat.
  Future<Map<String, dynamic>> _workerJson(String path, String topic,
      {String extra = ''}) async {
    final data = await kbGetJson(
      Uri.parse('${ApiConfig.workerUrl}$path'
          '?topic=${Uri.encodeQueryComponent(topic)}$extra'),
      seconds: 40,
    ) as Map<String, dynamic>;
    if (data['unavailable'] == true) {
      throw const KbSourceException('nicht erreichbar');
    }
    return data;
  }

  /// Wikipedia, Nachrichten, arXiv und Europeana in einem Abruf.
  Future<Map<String, dynamic>> fetchDeep(String topic, {bool refresh = false}) {
    final key = 'deep:$topic';
    if (refresh) unawaited(_running.remove(key));
    return _shared(key, () => _workerJson('/api/kaninchenbau/deep', topic));
  }

  /// Große Medien, andere Stimmen und Archive: je Gruppe ein Abruf, weil der
  /// Server die Zahl der Quellen je Anfrage klein hält.
  static const _rssGruppen = {
    'medien': 'große Medien',
    'stimmen': 'andere Stimmen',
    'archive': 'Archive',
  };

  Future<Map<String, dynamic>> _fetchRss(String topic) =>
      _shared('rss:$topic', () async {
        final answers = await Future.wait([
          for (final gruppe in _rssGruppen.keys)
            _workerJson('/api/rss/aggregate', topic, extra: '&gruppe=$gruppe')
                .then<Map<String, dynamic>?>((data) => data)
                .catchError((Object e) {
              debugPrint('RSS $gruppe: $e');
              return null;
            }),
        ]);
        return mergeRss(answers);
      });

  /// Führt die Gruppen zusammen, neueste zuerst. Wirft, wenn keine antwortet.
  @visibleForTesting
  static Map<String, dynamic> mergeRss(List<Map<String, dynamic>?> answers) {
    if (answers.every((a) => a == null)) {
      throw const KbSourceException('nicht erreichbar');
    }
    final items = [
      for (final a in answers)
        ...(a?['items'] as List? ?? const []).cast<Map<dynamic, dynamic>>(),
    ]..sort((a, b) => kbText(b['date']).compareTo(kbText(a['date'])));
    final namen = _rssGruppen.values.toList();
    return {
      'items': items,
      'total': items.length,
      'failed': [
        for (var i = 0; i < answers.length; i++)
          if (answers[i] == null)
            namen[i]
          else
            ...kbTexts(answers[i]!['failed']),
      ],
    };
  }

  // ── Thema -> Wikidata-Eintrag ─────────────────────────────────────────────
  Future<_Entity?> _resolveEntity(String topic) =>
      _shared<_Entity?>('entity:$topic', () => _findEntity(topic));

  /// Erst der deutsche Wikipedia-Artikel (trifft die bekannte Bedeutung),
  /// dann die Wikidata-Suche. Wirft, wenn die Quellen nicht antworten.
  Future<_Entity?> _findEntity(String topic) async {
    final names = {normalizeTopic(topic), topic};
    for (final name in names) {
      try {
        final page = await kbGetJson(
            Uri.parse('https://de.wikipedia.org/api/rest_v1/page/summary/'
                '${Uri.encodeComponent(name.replaceAll(' ', '_'))}')) as Map;
        final id = kbText(page['wikibase_item']);
        if (page['type'] == 'disambiguation' || !_isQid(id)) continue;
        final description = kbText(page['description']);
        final thumbnail = page['thumbnail'];
        return _Entity(
          id: id,
          label: kbText(page['title']),
          description:
              description.isEmpty ? kbText(page['extract']) : description,
          url: 'https://www.wikidata.org/wiki/$id',
          image: thumbnail is Map ? kbTextOrNull(thumbnail['source']) : null,
        );
      } catch (e) {
        debugPrint('Wikipedia-Eintrag: $e');
      }
    }
    for (final name in names) {
      final found = await kbGetJson(
          Uri.parse('https://www.wikidata.org/w/api.php?action=wbsearchentities'
              '&search=${Uri.encodeQueryComponent(name)}'
              '&language=de&uselang=de&limit=1&format=json&origin=*')) as Map;
      for (final hit in (found['search'] as List? ?? const []).cast<Map>()) {
        final id = kbText(hit['id']);
        if (!_isQid(id)) continue;
        return _Entity(
          id: id,
          label: kbText(hit['label']),
          description: kbText(hit['description']),
          url: 'https://www.wikidata.org/wiki/$id',
        );
      }
    }
    return null;
  }

  static bool _isQid(String id) => RegExp(r'^Q\d+$').hasMatch(id);

  // ── Wikipedia-Netzwerk-Fallback ───────────────────────────────────────────
  Future<NetworkGraph> fetchWikipediaNetwork(String topic) async {
    final centerNode =
        NetworkNode(id: 'center', label: topic, type: 'concept', weight: 1.0);
    try {
      final data =
          await _workerJson('/api/kaninchenbau/wikipedia-network', topic);
      if (data['found'] != true) {
        return NetworkGraph(nodes: [centerNode], edges: const []);
      }
      final title = kbText(data['title']);
      final nodes = <NetworkNode>[
        NetworkNode(
          id: 'center',
          label: title.isEmpty ? topic : title,
          type: 'concept',
          weight: 1.0,
        ),
      ];
      final edges = <NetworkEdge>[];
      void add(String label, String type, String relation, double strength) {
        final id = 'w${nodes.length}';
        nodes.add(
            NetworkNode(id: id, label: label, type: type, weight: strength));
        edges.add(NetworkEdge(
            fromId: 'center', toId: id, label: relation, strength: strength));
      }

      for (final link in kbTexts(data['links'])) {
        add(link, 'concept', 'Wikipedia-Link', 0.55);
      }
      for (final category in kbTexts(data['categories'])) {
        add(category, 'org', 'Kategorie', 0.4);
      }
      return NetworkGraph(nodes: nodes, edges: edges);
    } catch (e) {
      debugPrint('WikipediaNetwork-Error: $e');
      return NetworkGraph(nodes: [centerNode], edges: const [], failed: true);
    }
  }

  // ── NARA — National Archives Catalog ─────────────────────────────────────
  Future<List<Map<String, String>>> fetchNaraDocuments(String topic) => loadKb(
        'nara',
        topic,
        (m) => {
          'title': kbText(m['title']),
          'date': kbText(m['date']),
          'description': kbText(m['description']),
          'url': kbText(m['url']),
          'access': kbText(m['access']),
          'source': 'NARA',
        },
      );

  /// Identität (Name, Beschreibung, Bild). null = kein Eintrag, wirft bei
  /// nicht erreichbarer Quelle.
  Future<Map<String, dynamic>?> fetchIdentity(String topic) async {
    final e = await _resolveEntity(topic);
    if (e == null) return null;
    return {
      'label': e.label,
      'description': e.description,
      'url': e.url,
      'image': e.image,
    };
  }

  /// LEGACY: nur für Kompatibilität — neue Nutzer sollten fetchNetworkGraph verwenden.
  Future<List<NetworkNode>> fetchNetworkNodes(String topic) async {
    final graph = await fetchNetworkGraph(topic);
    return graph.nodes;
  }

  /// Wikidata-Eigenschaften im Netzwerk und ihre Beschriftung.
  static const _relations = {
    'P108': 'arbeitet bei',
    'P102': 'Partei',
    'P463': 'Mitglied',
    'P39': 'Position',
    'P26': 'Ehepartner',
    'P40': 'Kind',
    'P22': 'Vater',
    'P25': 'Mutter',
    'P3373': 'Geschwister',
    'P184': 'Promotion bei',
    'P800': 'Werk',
    'P749': 'Mutter-Org',
    'P355': 'Tochter-Org',
    'P127': 'Eigentümer',
    'P488': 'Vorsitz',
    'P169': 'CEO',
    'P112': 'Gründer',
    'P710': 'Teilnehmer',
    'P1830': 'besitzt',
    'P50': 'Autor',
    'P159': 'Sitz',
    'P361': 'Teil von',
    'P166': 'Preis',
  };

  /// Netzwerk-Graph aus Wikidata mit Wikipedia-Fallback.
  Future<NetworkGraph> fetchNetworkGraph(String topic) async {
    final _Entity? entity;
    final List<Map<dynamic, dynamic>> rows;
    try {
      entity = await _resolveEntity(topic);
      if (entity == null) return fetchWikipediaNetwork(topic);
      final sparql = '''
SELECT ?prop ?target ?targetLabel ?targetTypeLabel ?centerImg ?targetImg WHERE {
  VALUES ?prop { ${_relations.keys.map((p) => 'wdt:$p').join(' ')} }
  wd:${entity.id} ?prop ?target.
  OPTIONAL { ?target wdt:P31 ?targetType. }
  OPTIONAL { wd:${entity.id} wdt:P18 ?centerImg. }
  OPTIONAL { ?target wdt:P18 ?targetImg. }
  SERVICE wikibase:label { bd:serviceParam wikibase:language "de,mul,en". }
}
LIMIT 1000
''';
      final data = await kbGetJson(
        Uri.parse('https://query.wikidata.org/sparql?format=json'
            '&query=${Uri.encodeQueryComponent(sparql)}'),
        headers: const {'Accept': 'application/sparql-results+json'},
        seconds: 30,
      ) as Map;
      final results = data['results'] as Map;
      rows = (results['bindings'] as List).cast<Map<dynamic, dynamic>>();
    } catch (e) {
      debugPrint('Network-Graph-Error: $e');
      final fallback = await fetchWikipediaNetwork(topic);
      return fallback.nodes.length > 1
          ? fallback
          : NetworkGraph(nodes: fallback.nodes, edges: const [], failed: true);
    }

    String value(Map<dynamic, dynamic> row, String key) {
      final cell = row[key];
      return cell is Map ? kbText(cell['value']) : '';
    }

    // Je Ziel ein Knoten, je Ziel und Beziehung eine Kante.
    final nodes = <String, NetworkNode>{}; // Wikidata-ID -> Knoten
    final edgeKeys = <String>{};
    final edges = <NetworkEdge>[];
    String? centerImage;
    for (final row in rows) {
      final centerImg = value(row, 'centerImg');
      if (centerImage == null && centerImg.isNotEmpty) {
        centerImage = _commonsThumb(centerImg, 250);
      }
      final id = value(row, 'target').split('/').last;
      final label = value(row, 'targetLabel');
      if (!_isQid(id) || id == entity.id || label.isEmpty || _isQid(label)) {
        continue;
      }
      final type = _typeFromTargetType(value(row, 'targetTypeLabel'));
      final img = value(row, 'targetImg');
      final known = nodes[id];
      nodes[id] = NetworkNode(
        id: known?.id ?? 'n${nodes.length}',
        label: label,
        type: known == null || known.type == 'concept' ? type : known.type,
        weight: known?.weight ?? 0.65 - (nodes.length * 0.015).clamp(0.0, 0.4),
        imageUrl:
            known?.imageUrl ?? (img.isEmpty ? null : _commonsThumb(img, 120)),
      );
      final relation =
          _relations[value(row, 'prop').split('/').last] ?? 'verbunden';
      if (edgeKeys.add('$id-$relation')) {
        edges.add(NetworkEdge(
          fromId: 'center',
          toId: nodes[id]!.id,
          label: relation,
          strength: 0.7,
        ));
      }
    }
    if (nodes.isEmpty) return fetchWikipediaNetwork(topic);

    final center = NetworkNode(
      id: 'center',
      label: entity.label.isEmpty ? topic : entity.label,
      type: _typeFromDescription(entity.description),
      weight: 1.0,
      imageUrl: centerImage,
    );
    return NetworkGraph(nodes: [center, ...nodes.values], edges: edges);
  }

  /// Baut aus einer Wikimedia-Commons-File-URL einen Thumbnail-Link.
  /// Beispiel-Input: http://commons.wikimedia.org/wiki/Special:FilePath/Foo.jpg
  /// Output: dieselbe URL + ?width=250 (Commons allows only 120, 250, 330, 500, 960 …).
  /// Wird vom Verflechtungs-Netz fuer Knoten-Avatare verwendet (P18-Bilder).
  String _commonsThumb(String filePathUrl, int width) {
    if (filePathUrl.isEmpty) return filePathUrl;
    // Special:FilePath-URLs duerfen einfach um ?width=N erweitert werden.
    final sep = filePathUrl.contains('?') ? '&' : '?';
    final secure = filePathUrl.replaceFirst('http://', 'https://');
    return '$secure${sep}width=$width';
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

  /// Quellen: Guardian (Nachrichten) und CrossRef (Fachartikel).
  Future<List<SourceItem>> fetchSources(String topic) => guardKb(() async {
        final q = Uri.encodeQueryComponent(topic);
        final failed = <String>[];
        Future<List<SourceItem>> part(
            String name, Future<List<SourceItem>> Function() load) async {
          try {
            return await load();
          } catch (e) {
            debugPrint('$name: $e');
            failed.add(name);
            return const [];
          }
        }

        final parts = await Future.wait([
          part('Guardian', () async {
            final data = await kbGetJson(Uri.parse(
                'https://content.guardianapis.com/search?q=$q&api-key=test'
                '&show-fields=trailText&page-size=20&order-by=newest')) as Map;
            final response = data['response'] as Map;
            return (response['results'] as List)
                .map((r) => GuardianArticle.fromJson(r as Map<String, dynamic>))
                .map((g) => SourceItem(
                      title: g.webTitle,
                      url: g.webUrl,
                      snippet: [
                        'Guardian',
                        if (g.sectionName != null) g.sectionName!
                      ].join(' · '),
                      lens: SourceLens.official,
                    ))
                .toList();
          }),
          part('CrossRef', () async {
            final data = await kbGetJson(
                Uri.parse('https://api.crossref.org/works?query=$q&rows=20'
                    '&select=title,author,published-print,DOI,publisher,'
                    'is-referenced-by-count')) as Map;
            final message = data['message'] as Map;
            return (message['items'] as List)
                .map((r) => CrossRefWork.fromJson(r as Map<String, dynamic>))
                .where((c) => c.title.isNotEmpty)
                .map((c) => SourceItem(
                      title: c.title,
                      url: 'https://doi.org/${c.doi}',
                      snippet: [c.publisher, if (c.year != null) '${c.year}']
                          .join(' · '),
                      lens: SourceLens.neutral,
                    ))
                .toList();
          }),
        ]);
        if (failed.length == parts.length) {
          throw const KbSourceException('nicht erreichbar');
        }
        return KbResult(
          parts.expand((p) => p),
          note: failed.isEmpty
              ? null
              : 'Gerade nicht erreichbar: ${failed.join(', ')}',
        );
      });

  /// Zeitstrahl: datierte Nachrichten aus GDELT und den RSS-Quellen.
  Future<List<TimelineEntry>> fetchTimeline(String topic) => guardKb(() async {
        final news = <Map<dynamic, dynamic>>[];
        var answered = false;
        try {
          final deep = await fetchDeep(topic);
          answered = !kbTexts(deep['failed']).contains('GDELT');
          news.addAll((deep['gdelt_news_de'] as List? ?? const []).cast<Map>());
        } catch (e) {
          debugPrint('Timeline GDELT: $e');
        }
        try {
          final rss = await _fetchRss(topic);
          answered = true;
          news.addAll((rss['items'] as List? ?? const []).cast<Map>());
        } catch (e) {
          debugPrint('Timeline RSS: $e');
        }
        if (!answered && news.isEmpty) {
          throw const KbSourceException('nicht erreichbar');
        }
        final seen = <String>{};
        final dated = <MapEntry<DateTime, TimelineEntry>>[];
        for (final m in news) {
          final at = DateTime.tryParse(kbText(m['date']))?.toLocal();
          final title = kbText(m['title']);
          if (at == null || title.isEmpty || !seen.add(title)) continue;
          String two(int n) => n.toString().padLeft(2, '0');
          dated.add(MapEntry(
            at,
            TimelineEntry(
              year: at.year,
              date: '${two(at.day)}.${two(at.month)}.${at.year}',
              title: title,
              sourceUrl: kbTextOrNull(m['url']),
            ),
          ));
        }
        dated.sort((a, b) => a.key.compareTo(b.key));
        return KbResult(dated.map((e) => e.value));
      });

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
  Future<KbResult<SherlockHit>> sherlockCheck(String username) =>
      guardKb(() async {
        final resp = await http
            .post(
              Uri.parse('${ApiConfig.workerUrl}/api/sherlock/check'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'username': username}),
            )
            .timeout(const Duration(seconds: 25));
        if (resp.statusCode != 200) {
          throw KbSourceException('HTTP ${resp.statusCode}', resp.statusCode);
        }
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        return KbResult((data['results'] as List? ?? const [])
            .cast<Map<dynamic, dynamic>>()
            .map((m) => SherlockHit(
                  platform: kbText(m['name']),
                  url: kbText(m['url']),
                  found: m['found'] == true,
                  statusCode: kbInt(m['status']) ?? 0,
                )));
      });

  /// RSS-Aggregator via Worker: über 20 Quellen in drei Gruppen,
  /// nach Thema gefiltert.
  Future<List<RssItem>> fetchRssAggregate(String topic) => guardKb(() async {
        final data = await _fetchRss(topic);
        final failed = kbTexts(data['failed']);
        return KbResult(
          (data['items'] as List? ?? const [])
              .cast<Map<dynamic, dynamic>>()
              .map((m) => RssItem(
                    title: kbText(m['title']),
                    url: kbText(m['url']),
                    source: kbText(m['source']),
                    lens: kbText(m['lens']),
                    date: kbText(m['date']),
                  )),
          total: kbInt(data['total']),
          note: failed.isEmpty
              ? null
              : 'Gerade nicht erreichbar: ${failed.join(', ')}',
        );
      });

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

  /// Geldflüsse: nur belegte Zahlungen (Spenden, Aufträge) mit Link zur Quelle.
  Future<List<MoneyFlow>> fetchMoneyFlows(String topic) => loadKb(
        'moneyflows',
        topic,
        (m) => MoneyFlow(
          from: kbText(m['from']),
          to: kbText(m['to']),
          amount: double.tryParse(kbText(m['amount'])) ?? 0,
          currency: kbTextOrNull(m['currency']) ?? 'USD',
          purpose: kbTextOrNull(m['purpose']),
          year: kbInt(m['year']),
          source: kbText(m['source']),
          url: kbText(m['url']),
        ),
      );

  /// Medien-Kompass: grobe redaktionelle Einordnung bekannter Medien.
  /// X-Achse: politisch links/rechts, Y-Achse: alternativ/etabliert.
  Future<List<MediaCompassPoint>> fetchMediaCompass(String topic) async =>
      const [
        MediaCompassPoint(name: 'BBC', xAxis: -0.1, yAxis: 0.7),
        MediaCompassPoint(name: 'CNN', xAxis: -0.5, yAxis: 0.6),
        MediaCompassPoint(name: 'Fox News', xAxis: 0.6, yAxis: 0.4),
        MediaCompassPoint(name: 'Reuters', xAxis: 0.0, yAxis: 0.85),
        MediaCompassPoint(name: 'NY Times', xAxis: -0.4, yAxis: 0.7),
        MediaCompassPoint(name: 'WSJ', xAxis: 0.3, yAxis: 0.7),
        MediaCompassPoint(name: 'Guardian', xAxis: -0.5, yAxis: 0.55),
        MediaCompassPoint(name: 'Spiegel', xAxis: -0.3, yAxis: 0.6),
        MediaCompassPoint(name: 'Tichys Einblick', xAxis: 0.5, yAxis: -0.4),
        MediaCompassPoint(name: 'NachDenkSeiten', xAxis: -0.4, yAxis: -0.6),
        MediaCompassPoint(name: 'RT', xAxis: 0.1, yAxis: -0.7),
        MediaCompassPoint(name: 'ZeroHedge', xAxis: 0.4, yAxis: -0.6),
        MediaCompassPoint(name: 'Telepolis', xAxis: -0.2, yAxis: -0.4),
        MediaCompassPoint(name: 'Welt', xAxis: 0.3, yAxis: 0.55),
        MediaCompassPoint(name: 'TAZ', xAxis: -0.6, yAxis: 0.2),
      ];

  /// Dokumente: Treffer aus dem Internet Archive, dazu Suchlinks zu Archiven,
  /// die keine offenen Daten liefern.
  Future<List<LeakedDocument>> fetchLeakedDocuments(String topic) async {
    final q = Uri.encodeComponent(topic);
    final result = await loadKb(
      'archive',
      topic,
      (m) => LeakedDocument(
        title: kbText(m['title']),
        url: kbText(m['url']),
        archive: 'Internet Archive',
        snippet: kbTextOrNull(m['description']),
        date: kbText(m['date']).split('T').first,
      ),
      list: 'docs',
    );
    return result.withLinks([
      KbLink('Suchlink WikiLeaks', 'https://search.wikileaks.org/?q=$q',
          'interne Dokumente, Cables, E-Mails'),
      KbLink(
          'Suchlink CIA Reading Room',
          'https://www.cia.gov/readingroom/search/site/$q',
          'freigegebene CIA-Dokumente'),
      KbLink(
          'Suchlink National Security Archive',
          'https://nsarchive.gwu.edu/virtual-reading-room?search_api_fulltext=$q',
          'freigegebene Regierungsdokumente'),
      KbLink(
          'Suchlink The Black Vault',
          'https://www.theblackvault.com/documentarchive/?s=$q',
          'freigegebene US-Akten nach Thema'),
      KbLink('Suchlink FBI Vault',
          'https://vault.fbi.gov/search?SearchableText=$q', 'Akten des FBI'),
      KbLink('Suchlink MuckRock', 'https://www.muckrock.com/search/?q=$q',
          'Anfragen an US-Behörden und ihre Antworten'),
      KbLink(
          'Suchlink Mary Ferrell Foundation',
          'https://www.maryferrell.org/search?q=$q',
          'Akten zu den Morden an John F. Kennedy, Robert F. Kennedy und '
              'Martin Luther King'),
      KbLink(
          'Suchlink ICIJ Offshore Leaks',
          'https://offshoreleaks.icij.org/search?q=$q&c=&j=',
          'Pandora, Panama, Paradise Papers'),
      KbLink('Suchlink DDoSecrets', 'https://search.ddosecrets.com/?q=$q',
          'Datensätze von Hinweisgebern'),
      KbLink('Suchlink Cryptome', 'https://cryptome.org/?s=$q',
          'Dokumentensammlung seit 1996'),
    ]);
  }

  /// Berichte je Land (Herkunftsland des Mediums laut GDELT).
  Future<List<GlobalImpact>> fetchGlobalImpact(String topic) =>
      guardKb(() async {
        final resp = await http
            .get(Uri.parse('https://api.gdeltproject.org/api/v2/doc/doc'
                '?query=${Uri.encodeQueryComponent(topic)}'
                '&mode=ArtList&maxrecords=250&format=json&sort=DateDesc'))
            .timeout(const Duration(seconds: 25));
        if (resp.statusCode != 200) {
          throw KbSourceException('HTTP ${resp.statusCode}', resp.statusCode);
        }
        final body = utf8.decode(resp.bodyBytes).trim();
        // Sehr kurze Begriffe lehnt GDELT mit einem Hinweistext ab.
        if (body.contains('too short')) return KbResult(const []);
        return KbResult(countByCountry(
            ((jsonDecode(body) as Map)['articles'] as List? ?? const [])
                .cast<Map<dynamic, dynamic>>()));
      });

  /// Zählt Artikel je Herkunftsland. Ohne Angabe heißt das Land "unbekannt".
  @visibleForTesting
  static List<GlobalImpact> countByCountry(
      Iterable<Map<dynamic, dynamic>> articles) {
    final mentions = <String, int>{};
    final tone = <String, double>{};
    for (final a in articles) {
      final country = kbText(a['sourcecountry']);
      mentions[country] = (mentions[country] ?? 0) + 1;
      final title = kbText(a['title']).toLowerCase();
      final bad = ['crisis', 'attack', 'skandal', 'fraud'].any(title.contains);
      final good = ['breakthrough', 'success', 'progress'].any(title.contains);
      tone[country] = (tone[country] ?? 0.0) +
          (bad
              ? -0.5
              : good
                  ? 0.5
                  : 0.0);
    }
    final out = [
      for (final e in mentions.entries)
        GlobalImpact(
          country: _countries[e.key]?.first ?? '–',
          name: _countries[e.key]?.last ??
              (e.key.isEmpty ? 'Land unbekannt' : e.key),
          mentions: e.value,
          sentiment: (tone[e.key]! / e.value).clamp(-1.0, 1.0),
        ),
    ];
    out.sort((a, b) => b.mentions.compareTo(a.mentions));
    return out;
  }

  static const _countries = {
    'United States': ['US', 'USA'],
    'United Kingdom': ['GB', 'Vereinigtes Königreich'],
    'Germany': ['DE', 'Deutschland'],
    'Austria': ['AT', 'Österreich'],
    'Switzerland': ['CH', 'Schweiz'],
    'France': ['FR', 'Frankreich'],
    'Italy': ['IT', 'Italien'],
    'Spain': ['ES', 'Spanien'],
    'Portugal': ['PT', 'Portugal'],
    'Netherlands': ['NL', 'Niederlande'],
    'Belgium': ['BE', 'Belgien'],
    'Luxembourg': ['LU', 'Luxemburg'],
    'Ireland': ['IE', 'Irland'],
    'Denmark': ['DK', 'Dänemark'],
    'Sweden': ['SE', 'Schweden'],
    'Norway': ['NO', 'Norwegen'],
    'Finland': ['FI', 'Finnland'],
    'Poland': ['PL', 'Polen'],
    'Czech Republic': ['CZ', 'Tschechien'],
    'Slovakia': ['SK', 'Slowakei'],
    'Slovak Republic': ['SK', 'Slowakei'],
    'Hungary': ['HU', 'Ungarn'],
    'Romania': ['RO', 'Rumänien'],
    'Bulgaria': ['BG', 'Bulgarien'],
    'Greece': ['GR', 'Griechenland'],
    'Croatia': ['HR', 'Kroatien'],
    'Serbia': ['RS', 'Serbien'],
    'Slovenia': ['SI', 'Slowenien'],
    'Ukraine': ['UA', 'Ukraine'],
    'Russia': ['RU', 'Russland'],
    'Turkey': ['TR', 'Türkei'],
    'Israel': ['IL', 'Israel'],
    'Iran': ['IR', 'Iran'],
    'Egypt': ['EG', 'Ägypten'],
    'Saudi Arabia': ['SA', 'Saudi-Arabien'],
    'United Arab Emirates': ['AE', 'Ver. Arab. Emirate'],
    'India': ['IN', 'Indien'],
    'Pakistan': ['PK', 'Pakistan'],
    'China': ['CN', 'China'],
    'Taiwan': ['TW', 'Taiwan'],
    'Hong Kong': ['HK', 'Hongkong'],
    'Japan': ['JP', 'Japan'],
    'South Korea': ['KR', 'Südkorea'],
    'Indonesia': ['ID', 'Indonesien'],
    'Malaysia': ['MY', 'Malaysia'],
    'Philippines': ['PH', 'Philippinen'],
    'Singapore': ['SG', 'Singapur'],
    'Thailand': ['TH', 'Thailand'],
    'Vietnam': ['VN', 'Vietnam'],
    'Australia': ['AU', 'Australien'],
    'New Zealand': ['NZ', 'Neuseeland'],
    'Canada': ['CA', 'Kanada'],
    'Mexico': ['MX', 'Mexiko'],
    'Brazil': ['BR', 'Brasilien'],
    'Argentina': ['AR', 'Argentinien'],
    'Chile': ['CL', 'Chile'],
    'Colombia': ['CO', 'Kolumbien'],
    'Peru': ['PE', 'Peru'],
    'South Africa': ['ZA', 'Südafrika'],
    'Nigeria': ['NG', 'Nigeria'],
    'Kenya': ['KE', 'Kenia'],
    'Ghana': ['GH', 'Ghana'],
  };

  /// Schlüsselpersonen — Wikidata, dann im Wikipedia-Artikel verlinkte Personen.
  Future<KbResult<KeyPerson>> fetchKeyPersons(String topic) async {
    KeyPerson build(Map<String, dynamic> m) => KeyPerson(
          id: kbText(m['id']),
          name: kbText(m['name']),
          description: kbText(m['description']),
          role: kbTextOrNull(m['role']) ?? 'Erwähnt',
          imageUrl: kbTextOrNull(m['image']),
        );
    var failed = false;
    for (final q in {normalizeTopic(topic), topic}) {
      final found = await loadKb('keypersons', q, build, list: 'persons');
      if (found.isNotEmpty) return found;
      failed = failed || found.failed;
    }
    final linked =
        await loadKb('keypersons-wiki', topic, build, list: 'persons');
    if (linked.isNotEmpty) return linked;
    return failed || linked.failed
        ? KbResult.failed(reload: () => fetchKeyPersons(topic))
        : linked;
  }

  /// Interessenvertreter aus dem Lobbyregister des Deutschen Bundestages.
  Future<List<LobbyEntry>> fetchLobbying(String topic) => loadKb(
        'lobbying',
        topic,
        (m) => LobbyEntry(
          name: kbText(m['name']),
          country: kbText(m['country']),
          category: kbText(m['category']),
          url: kbText(m['url']),
          budget: num.tryParse(kbText(m['budget'])),
          fullTimeStaff: kbInt(m['fullTimeStaff']),
          lobbyists: kbInt(m['lobbyists']),
          meetings: kbInt(m['meetings']),
        ),
        list: 'entries',
      );

  /// Deutsche Politiker via abgeordnetenwatch.de.
  Future<List<Abgeordneter>> fetchAbgeordnete(String topic) => loadKb(
        'abgeordnete',
        topic,
        (m) => Abgeordneter(
          id: kbInt(m['id']),
          name: kbText(m['name']),
          party: kbText(m['party']),
          birthYear: kbInt(m['birthYear']),
          profession: kbTextOrNull(m['profession']),
          url: kbTextOrNull(m['url']),
        ),
        list: 'politicians',
      );

  /// Berichte mit kritischem Tonfall.
  Future<List<Skandal>> fetchSkandale(String topic) => loadKb(
        'skandale',
        topic,
        (m) => Skandal(
          title: kbText(m['title']),
          url: kbText(m['url']),
          domain: kbText(m['domain']),
          date: kbText(m['date']),
          tone: double.tryParse(kbText(m['tone'])),
        ),
      );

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
  Future<List<OffshoreEntity>> fetchOffshoreLeaks(String topic) => loadKb(
        'offshore',
        topic,
        (m) => OffshoreEntity(
          name: kbText(m['name']),
          type: kbText(m['type']),
          jurisdiction: kbText(m['jurisdiction']),
          country: kbText(m['country']),
          status: kbText(m['status']),
          leakType: kbTextOrNull(m['leakType']) ?? 'ICIJ',
          url: kbTextOrNull(m['url']),
        ),
        list: 'entities',
      );

  /// GLEIF — Firmenregistrierungen weltweit.
  Future<List<CompanyEntry>> fetchCompanies(String topic) => loadKb(
        'companies',
        topic,
        (m) => CompanyEntry(
          name: kbText(m['name']),
          jurisdiction: kbText(m['jurisdiction']),
          status: kbText(m['status']),
          type: kbText(m['type']),
          source: kbText(m['source']),
          companyNumber: kbTextOrNull(m['companyNumber']),
          lei: kbTextOrNull(m['lei']),
          country: kbTextOrNull(m['country']),
          registered: kbTextOrNull(m['registered']),
          url: kbTextOrNull(m['url']),
        ),
        list: 'companies',
      );

  /// OCCRP Aleph — Suchlinks, die Daten brauchen einen Zugang.
  Future<List<AlephDocument>> fetchAleph(String topic) => loadKb(
        'aleph',
        topic,
        (m) => AlephDocument(
          id: kbText(m['id']),
          name: kbText(m['name']),
          schema: kbText(m['schema']),
          collection: kbText(m['collection']),
          country: kbText(m['country']),
          date: kbTextOrNull(m['date']),
          summary: kbTextOrNull(m['summary']),
          url: kbTextOrNull(m['url']),
        ),
        list: 'results',
      );

  /// PubMed NCBI — biomedizinische Studien (kein Key nötig).
  Future<List<PubMedPaper>> fetchPubMed(String topic) => loadKb(
        'pubmed',
        topic,
        (m) => PubMedPaper(
          pmid: kbText(m['pmid']),
          title: kbText(m['title']),
          authors: kbText(m['authors']),
          journal: kbText(m['journal']),
          year: kbText(m['year']),
          doi: kbTextOrNull(m['doi']),
          url: kbText(m['url']),
        ),
        list: 'papers',
      );

  /// Fachartikel mit Zitationen und Zusammenfassung.
  Future<List<SemanticPaper>> fetchSemanticPapers(String topic) => loadKb(
        'semanticpapers',
        topic,
        (m) => SemanticPaper(
          paperId: kbText(m['paperId']),
          title: kbText(m['title']),
          authors: kbText(m['authors']),
          year: kbInt(m['year']),
          citations: kbInt(m['citations']) ?? 0,
          influential: kbInt(m['influential']) ?? 0,
          doi: kbTextOrNull(m['doi']),
          openAccess: kbTextOrNull(m['openAccess']),
          abstract_: kbTextOrNull(m['abstractFull']) ?? kbText(m['abstract']),
          url: kbText(m['url']),
        ),
        list: 'papers',
      );

  /// Internet Archive Full-Text Search (kein Key).
  Future<List<ArchiveDoc>> fetchArchive(String topic) => loadKb(
        'archive',
        topic,
        (m) => ArchiveDoc(
          id: kbText(m['id']),
          title: kbText(m['title']),
          creator: kbText(m['creator']),
          date: kbText(m['date']),
          mediatype: kbText(m['mediatype']),
          description: kbText(m['description']),
          url: kbText(m['url']),
        ),
        list: 'docs',
      );

  /// HowTheyVote.eu — EU-Parlament Abstimmungen (kein Key).
  Future<List<EuVote>> fetchEuVotes(String topic) => loadKb(
        'euvotes',
        topic,
        (m) => EuVote(
          id: kbText(m['id']),
          title: kbText(m['title']),
          date: kbText(m['date']),
          result: kbText(m['result']),
          forCount: kbInt(m['forCount']),
          againstCount: kbInt(m['againstCount']),
          abstainCount: kbInt(m['abstainCount']),
          url: kbText(m['url']),
        ),
        list: 'votes',
      );

  /// AI-Insight via Virgil-Endpoint (Groq Llama 3.3 70B mit Workers AI Fallback).
  /// Schreibt auf Deutsch eine prägnante investigative Einsicht zum Thema.
  Future<String?> fetchAiInsight(String topic, {String? context}) async {
    try {
      const system =
          'Du bist VIRGIL, ein investigativer Recherche-Begleiter im Stil eines '
          'erfahrenen deutschen Investigativ-Journalisten (LobbyControl, Correctiv, '
          'NDR-Panorama). Du sprichst NUR Deutsch. Stil: knapp, präzise, sachlich, '
          'keine Floskeln, keine Begrüßung, keine Markdown-Header. '
          'Erfinde nichts: keine Beträge, Verbindungen oder Vorwürfe ohne '
          'öffentlich bekannte Belege. Was unklar ist, nennst du unklar.';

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

  Future<List<UsaSpendingAward>> fetchUsaSpending(String topic) =>
      loadKb('usaspending', topic, UsaSpendingAward.fromJson);

  Future<List<WorldBankProject>> fetchWorldBank(String topic) =>
      loadKb('worldbank', topic, WorldBankProject.fromJson);

  Future<List<OpenOwnershipEntity>> fetchOpenOwnership(String topic) =>
      loadKb('openownership', topic, OpenOwnershipEntity.fromJson);

  Future<List<OpenSpendingEntry>> fetchOpenSpending(String topic) =>
      loadKb('openspending', topic, OpenSpendingEntry.fromJson);

  Future<List<CourtListenerCase>> fetchCourtListener(String topic) =>
      loadKb('courtlistener', topic, CourtListenerCase.fromJson);

  Future<List<MuckRockFoia>> fetchMuckRock(String topic) =>
      loadKb('muckrock', topic, MuckRockFoia.fromJson);

  Future<List<HudocCase>> fetchHudoc(String topic) =>
      loadKb('hudoc', topic, HudocCase.fromJson);

  Future<List<EuCuriaCase>> fetchEuCuria(String topic) =>
      loadKb('eucuria', topic, EuCuriaCase.fromJson);

  Future<List<OpenSecretsOrg>> fetchOpenSecrets(String topic) =>
      loadKb('opensecrets', topic, OpenSecretsOrg.fromJson);

  Future<List<FecCandidate>> fetchFec(String topic) =>
      loadKb('fec', topic, FecCandidate.fromJson);

  Future<List<LittleSisEntity>> fetchLittleSis(String topic) =>
      loadKb('littlesis', normalizeTopic(topic), LittleSisEntity.fromJson);

  Future<List<EveryPolitician>> fetchEveryPolitician(String topic) =>
      loadKb('everypolitician', topic, EveryPolitician.fromJson);

  Future<List<DocumentCloudDoc>> fetchDocumentCloud(String topic) =>
      loadKb('documentcloud', topic, DocumentCloudDoc.fromJson);

  Future<List<WikiLeaksDoc>> fetchWikiLeaks(String topic) =>
      loadKb('wikileaks', topic, WikiLeaksDoc.fromJson);

  Future<List<CiaCrestDoc>> fetchCiaCrest(String topic) =>
      loadKb('ciacrest', topic, CiaCrestDoc.fromJson);

  Future<List<SnowdenDoc>> fetchSnowden(String topic) =>
      loadKb('snowden', topic, SnowdenDoc.fromJson);

  Future<List<OcNetworkOfficer>> fetchOcNetwork(String topic) =>
      loadKb('oc-network', topic, OcNetworkOfficer.fromJson);

  Future<List<CorpWatchArticle>> fetchCorpWatch(String topic) =>
      loadKb('corpwatch', topic, CorpWatchArticle.fromJson);

  // ── Quellen vom 11.12.2026 ────────────────────────────────────────────────

  /// Nebentätigkeiten eines Abgeordneten (abgeordnetenwatch.de, CC0).
  Future<List<AwSidejob>> fetchNebentaetigkeiten(String topic) async =>
      awProfileLink(await loadKb(
        'nebentaetigkeiten',
        topic,
        AwSidejob.fromJson,
        list: 'sidejobs',
      ));

  /// Namentliche Abstimmungen eines Abgeordneten (abgeordnetenwatch.de).
  /// Jede Abstimmung hat ihren eigenen Link; die Profilsuche steht schon
  /// bei "Abgeordnete".
  Future<List<AwVote>> fetchAbstimmungen(String topic) async {
    final r =
        await loadKb('abstimmungen', topic, AwVote.fromJson, list: 'votes');
    return r.failed ? r : r.withLinks(const []);
  }

  /// Heutige Mitglieder des Europäischen Parlaments (CC BY 4.0).
  Future<List<EuAbgeordneter>> fetchEuAbgeordnete(String topic) =>
      loadKb('eu-abgeordnete', topic, EuAbgeordneter.fromJson, list: 'meps');

  /// Öffentliche Aufträge in der EU (TED).
  Future<List<TedNotice>> fetchTed(String topic) =>
      loadKb('ted', topic, TedNotice.fromJson);

  /// Tabellen von Destatis und Eurostat, nur Titel und Code.
  Future<List<StatTable>> fetchStatistik(String topic) =>
      loadKb('statistik', topic, StatTable.fromJson);

  /// Gespeicherte Fassungen einer Webadresse. Ohne Webadresse im Thema gibt
  /// es nichts zu fragen.
  Future<List<WaybackSnapshot>> fetchArchivVerlauf(String topic) async {
    if (kbWebAddress(topic) == null) {
      return KbResult<WaybackSnapshot>(const []);
    }
    return loadKb('wayback', topic, waybackFromJson);
  }

  /// Offene Studien aus CORE.
  Future<List<CorePaper>> fetchCore(String topic) =>
      loadKb('core', topic, CorePaper.fromJson, list: 'papers');

  /// Leitungsgremien, Eigentümer, Beteiligungen, Partei, Ämter und
  /// Arbeitgeber aus Wikidata als Kanten, auch eingehende.
  Future<List<OpenOwnershipEntity>> fetchWikidataNetwork(String topic) =>
      loadKb('wikidata-network', topic, OpenOwnershipEntity.fromJson);

  /// Führen alle Nebentätigkeiten zum selben Profil, steht dieses Profil
  /// einmal als Link unter der Liste statt der allgemeinen Suche.
  @visibleForTesting
  static KbResult<AwSidejob> awProfileLink(KbResult<AwSidejob> r) {
    if (r.failed) return r;
    final urls = {
      for (final s in r)
        if (s.url.isNotEmpty) s.url
    };
    if (urls.length != 1) return r.withLinks(const []);
    return r.withLinks([
      KbLink('Ganzes Profil bei abgeordnetenwatch.de', urls.single),
    ]);
  }

  /// Fügt dem Netzwerk Kanten aus GLEIF und Wikidata hinzu: Mutter- und
  /// Tochterfirmen, Eigentümer, Leitungsgremien, Arbeitgeber. Ein Name, der
  /// schon im Netzwerk steht, bekommt keinen zweiten Knoten. LittleSis-
  /// Einträge bleiben in ihrer eigenen Karte.
  @visibleForTesting
  static NetworkGraph withEdges(
    NetworkGraph base,
    Iterable<OpenOwnershipEntity> extra,
    String topic, {
    int maxNew = 40,
  }) {
    final nodes = [...base.nodes];
    final center = nodes.where((n) => n.id == 'center').firstOrNull;
    if (center == null) {
      final start =
          NetworkNode(id: 'center', label: topic, type: 'concept', weight: 1.0);
      nodes.insert(0, start);
    }
    final centerNames = {
      topic.trim().toLowerCase(),
      if (center != null) center.label.trim().toLowerCase(),
    };
    final edges = [...base.edges];
    final idByName = {
      for (final n in nodes)
        if (n.id != 'center') n.label.trim().toLowerCase(): n.id
    };
    final keys = {for (final e in edges) '${e.toId}|${e.label}'};
    var added = 0;
    for (final e in extra) {
      final other = e.name.trim();
      final key = other.toLowerCase();
      if (other.isEmpty || e.from.isEmpty || e.to.isEmpty || e.from == e.to) {
        continue;
      }
      if (centerNames.contains(key)) continue;
      final incoming = e.from.trim() == other;
      final label = _edgeLabel(e, incoming);
      if (label == null) continue;
      var id = idByName[key];
      if (id == null) {
        if (added >= maxNew) continue;
        id = 'own${nodes.length}';
        nodes.add(NetworkNode(
          id: id,
          label: other,
          type: _edgeNodeType(e, incoming),
          weight: 0.6,
        ));
        idByName[key] = id;
        added++;
      }
      if (keys.add('$id|$label')) {
        edges.add(NetworkEdge(
            fromId: 'center', toId: id, label: label, strength: 0.7));
      }
    }
    return NetworkGraph(
      nodes: nodes,
      edges: edges,
      failed: base.failed && edges.isEmpty,
    );
  }

  /// Beschriftung aus Sicht des Themas, gleich wie im Wikidata-Netzwerk.
  static String? _edgeLabel(OpenOwnershipEntity e, bool incoming) {
    if (e.source == 'GLEIF') return e.type.isEmpty ? null : e.type;
    if (e.source != 'Wikidata') return null;
    switch (e.property) {
      case 'P127':
        return incoming ? 'besitzt' : 'Eigentümer';
      case 'P1830':
        return incoming ? 'Eigentümer' : 'besitzt';
      case 'P3320':
        return incoming ? 'im Leitungsgremium von' : 'Leitungsgremium';
      case 'P108':
        return incoming ? 'Mitarbeiter' : 'arbeitet bei';
      case 'P102':
        return incoming ? null : 'Partei';
      case 'P39':
        return incoming ? null : 'Position';
    }
    return null;
  }

  static String _edgeNodeType(OpenOwnershipEntity e, bool incoming) {
    if (e.source == 'GLEIF') return 'company';
    switch (e.property) {
      case 'P102':
        return 'org';
      case 'P39':
        return 'concept';
      case 'P108':
        return incoming ? 'person' : 'org';
      case 'P3320':
        return incoming ? 'company' : 'person';
      default:
        return 'company';
    }
  }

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

/// Wikidata-Eintrag zu einem Thema.
class _Entity {
  final String id;
  final String label;
  final String description;
  final String url;
  final String? image;
  const _Entity({
    required this.id,
    required this.label,
    required this.description,
    required this.url,
    this.image,
  });
}
