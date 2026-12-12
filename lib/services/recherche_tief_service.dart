// "Tiefer graben": client for /api/recherche-tief/* (workers/src/routes/
// recherche_tief.js). Original sources first, contradictions, counter side,
// next leads, owners and funders, page versions, video chapters and the live
// summary. Every piece names its source, link and evidence strength.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'upload_auth.dart';

/// How well a piece of information is backed.
enum RtStrength { belegt, berichtet, umstritten, offen }

RtStrength rtStrengthOf(Object? s) => RtStrength.values
    .firstWhere((k) => k.name == '$s', orElse: () => RtStrength.offen);

const rtStrengthLabel = {
  RtStrength.belegt: 'belegt',
  RtStrength.berichtet: 'berichtet',
  RtStrength.umstritten: 'umstritten',
  RtStrength.offen: 'offen',
};

/// One sentence explaining each strength, shown under the badges.
const rtStrengthHelp = {
  RtStrength.belegt: 'steht in einer Originalquelle wie Gesetz, Urteil, '
      'Studie oder Archivdokument',
  RtStrength.berichtet: 'Medien oder Lexika berichten es',
  RtStrength.umstritten: 'Quellen widersprechen sich',
  RtStrength.offen: 'noch nicht belegt',
};

/// Kind of source in plain words.
const rtKindLabel = {
  'gesetz': 'Gesetz',
  'urteil': 'Urteil',
  'studie': 'Studie',
  'archiv': 'Archivdokument',
  'bericht': 'Bericht',
  'lexikon': 'Lexikon',
  'artikel': 'Artikel',
  'dokument': 'Dokument',
  'abstimmung': 'Abstimmung',
};

String _s(Object? v) => v == null ? '' : '$v';
List<Map<String, dynamic>> _maps(Object? v) =>
    v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];
List<String> _strings(Object? v) => v is List
    ? v.map((e) => '$e').where((e) => e.isNotEmpty).toList()
    : const [];

class RtSourceState {
  const RtSourceState(this.name, this.ok, this.count);
  final String name;
  final bool ok;
  final int count;

  static List<RtSourceState> list(Object? v) => [
        for (final s in _maps(v))
          RtSourceState(_s(s['name']), s['ok'] == true,
              (s['count'] as num?)?.toInt() ?? 0),
      ];
}

/// One found source with its excerpt.
class RtItem {
  const RtItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.excerpt,
    required this.date,
    required this.source,
    required this.url,
    required this.strength,
    this.note = '',
  });

  factory RtItem.fromJson(Map<String, dynamic> j) => RtItem(
        id: _s(j['id']),
        kind: _s(j['kind']),
        title: _s(j['title']),
        excerpt: _s(j['excerpt']),
        date: _s(j['date']),
        source: _s(j['source']),
        url: _s(j['url']),
        strength: rtStrengthOf(j['strength']),
        note: _s(j['note']),
      );

  final String id;
  final String kind;
  final String title;
  final String excerpt;
  final String date;
  final String source;
  final String url;
  final RtStrength strength;
  final String note;

  String get kindLabel => rtKindLabel[kind] ?? 'Quelle';
}

class RtEvidence {
  const RtEvidence(
      {required this.query, required this.items, required this.sources});

  factory RtEvidence.fromJson(Map<String, dynamic> j) => RtEvidence(
        query: _s(j['query']),
        items: _maps(j['items']).map(RtItem.fromJson).toList(),
        sources: RtSourceState.list(j['sources']),
      );

  final String query;
  final List<RtItem> items;
  final List<RtSourceState> sources;

  List<RtItem> get primary =>
      items.where((i) => i.strength == RtStrength.belegt).toList();
  List<RtItem> get reports =>
      items.where((i) => i.strength != RtStrength.belegt).toList();
}

/// A quoted passage and where it stands.
class RtQuote {
  const RtQuote({
    required this.quote,
    required this.source,
    required this.url,
    required this.strength,
    this.figure = '',
    this.kind = '',
  });

  factory RtQuote.fromJson(Map<String, dynamic> j) => RtQuote(
        quote: _s(j['quote']),
        source: _s(j['source']),
        url: _s(j['url']),
        strength: rtStrengthOf(j['strength']),
        figure: _s(j['figure']),
        kind: _s(j['kind']),
      );

  final String quote;
  final String source;
  final String url;
  final RtStrength strength;
  final String figure;
  final String kind;
}

class RtConflict {
  const RtConflict(
      {required this.kind,
      required this.about,
      required this.a,
      required this.b,
      required this.checkedByMachine});

  factory RtConflict.fromJson(Map<String, dynamic> j) => RtConflict(
        kind: _s(j['kind']),
        about: _s(j['about']),
        a: RtQuote.fromJson(j['a'] is Map<String, dynamic>
            ? j['a'] as Map<String, dynamic>
            : const {}),
        b: RtQuote.fromJson(j['b'] is Map<String, dynamic>
            ? j['b'] as Map<String, dynamic>
            : const {}),
        checkedByMachine: j['method'] == 'ki-geprueft',
      );

  /// 'zahl', 'datum' or 'aussage'.
  final String kind;
  final String about;
  final RtQuote a;
  final RtQuote b;
  final bool checkedByMachine;

  String get kindLabel => switch (kind) {
        'zahl' => 'Zahlen',
        'datum' => 'Daten',
        _ => 'Aussagen',
      };
}

class RtCounter {
  const RtCounter(
      {required this.argument, required this.points, required this.note});

  factory RtCounter.fromJson(Map<String, dynamic> j) => RtCounter(
        argument: _s(j['argument']),
        points: _maps(j['points']).map(RtQuote.fromJson).toList(),
        note: _s(j['note']),
      );

  final String argument;
  final List<RtQuote> points;
  final String note;

  bool get isEmpty => argument.isEmpty && points.isEmpty;
}

class RtLead {
  const RtLead(
      {required this.label,
      required this.query,
      required this.why,
      required this.sources});

  factory RtLead.fromJson(Map<String, dynamic> j) => RtLead(
        label: _s(j['label']),
        query: _s(j['query']),
        why: _s(j['why']),
        sources: _maps(j['sources']).map(RtQuote.fromJson).toList(),
      );

  final String label;
  final String query;
  final String why;
  final List<RtQuote> sources;
}

/// "from" owns, controls or funds "to".
class RtEdge {
  const RtEdge({
    required this.from,
    required this.to,
    required this.relation,
    required this.level,
    required this.share,
    required this.ended,
    required this.proofName,
    required this.proofUrl,
  });

  factory RtEdge.fromJson(Map<String, dynamic> j) {
    final p = j['proof'] is Map ? j['proof'] as Map : const {};
    return RtEdge(
      from: _s(j['from']),
      to: _s(j['to']),
      relation: _s(j['relation']),
      level: (j['level'] as num?)?.toInt() ?? 1,
      share: (j['share'] as num?)?.toDouble(),
      ended: j['ended'] == null ? null : _s(j['ended']),
      proofName: _s(p['name']),
      proofUrl: _s(p['url']),
    );
  }

  final String from;
  final String to;
  final String relation;
  final int level;
  final double? share;
  final String? ended;
  final String proofName;
  final String proofUrl;
}

class RtChain {
  const RtChain(
      {required this.rootName,
      required this.rootUrl,
      required this.edges,
      required this.levels,
      this.error = ''});

  factory RtChain.fromJson(Map<String, dynamic> j) {
    final r = j['root'] is Map ? j['root'] as Map : const {};
    return RtChain(
      rootName: _s(r['name']).isEmpty ? _s(j['topic']) : _s(r['name']),
      rootUrl: _s(r['url']),
      edges: _maps(j['edges']).map(RtEdge.fromJson).toList(),
      levels: (j['levels'] as num?)?.toInt() ?? 0,
      error: _s(j['error']),
    );
  }

  final String rootName;
  final String rootUrl;
  final List<RtEdge> edges;
  final int levels;
  final String error;

  List<RtEdge> onLevel(int level) =>
      edges.where((e) => e.level == level).toList();
}

class RtDiffOp {
  const RtDiffOp(this.op, this.before, this.after);
  final String op; // entfernt, neu, geaendert
  final String before;
  final String after;
}

class RtDiff {
  const RtDiff({
    required this.url,
    required this.fromUrl,
    required this.toUrl,
    required this.ops,
    required this.same,
    this.error = '',
    this.truncated = false,
    this.totals = const {},
  });

  factory RtDiff.fromJson(Map<String, dynamic> j) {
    final f = j['from'] is Map ? j['from'] as Map : const {};
    final t = j['to'] is Map ? j['to'] as Map : const {};
    final sum = j['summary'] is Map ? j['summary'] as Map : const {};
    return RtDiff(
      url: _s(j['url']),
      fromUrl: _s(f['archiveUrl']),
      toUrl: _s(t['archiveUrl']),
      ops: [
        for (final o in _maps(j['ops']))
          RtDiffOp(_s(o['op']), _s(o['old']), _s(o['new'])),
      ],
      same: (sum['gleich'] as num?)?.toInt() ?? 0,
      error: _s(j['error']),
      truncated: j['truncated'] == true,
      totals: {
        for (final k in const ['entfernt', 'neu', 'geaendert'])
          if (sum[k] is num) k: (sum[k] as num).toInt(),
      },
    );
  }

  final String url;
  final String fromUrl;
  final String toUrl;
  final List<RtDiffOp> ops;
  final int same;
  final String error;
  final bool truncated;

  /// Counts over the whole page; the list itself holds at most 200 changes.
  final Map<String, int> totals;

  int count(String op) => totals[op] ?? ops.where((o) => o.op == op).length;
}

class RtChapter {
  const RtChapter(this.start, this.clock, this.title, this.points);
  final int start;
  final String clock;
  final String title;
  final List<String> points;
}

class RtClaim {
  const RtClaim(this.start, this.clock, this.quote, this.claim);
  final int start;
  final String clock;
  final String quote;
  final String claim;
}

class RtVideo {
  const RtVideo(
      {required this.title,
      required this.chapters,
      required this.claims,
      required this.from,
      required this.note});

  factory RtVideo.fromJson(Map<String, dynamic> j) => RtVideo(
        title: _s(j['title']),
        chapters: [
          for (final c in _maps(j['chapters']))
            RtChapter((c['start'] as num?)?.toInt() ?? 0, _s(c['clock']),
                _s(c['title']), _strings(c['points'])),
        ],
        claims: [
          for (final c in _maps(j['claims']))
            RtClaim((c['start'] as num?)?.toInt() ?? 0, _s(c['clock']),
                _s(c['quote']), _s(c['claim'])),
        ],
        from: _s(j['from']),
        note: _s(j['note']),
      );

  final String title;
  final List<RtChapter> chapters;
  final List<RtClaim> claims;

  /// eingefuegt, archiv, beschreibung or keine.
  final String from;
  final String note;

  String get fromLabel => switch (from) {
        'eingefuegt' => 'aus dem eingefügten Transkript',
        'archiv' => 'aus den Untertiteln im Internet Archive',
        'beschreibung' => 'aus der Videobeschreibung',
        'untertitel' || 'untertitel-ohne-ki' => 'aus den Untertiteln',
        _ => '',
      };
}

class RtShared {
  const RtShared(this.url, this.host, this.by);
  final String url;
  final String host;
  final String by;
}

class RtLive {
  const RtLive({
    required this.summary,
    required this.themes,
    required this.questions,
    required this.sources,
    required this.count,
    required this.note,
  });

  factory RtLive.fromJson(Map<String, dynamic> j) => RtLive(
        summary: _s(j['summary']),
        themes: _strings(j['themes']),
        questions: _strings(j['questions']),
        sources: [
          for (final s in _maps(j['sources']))
            RtShared(_s(s['url']), _s(s['host']), _s(s['by'])),
        ],
        count: (j['count'] as num?)?.toInt() ?? 0,
        note: _s(j['note']),
      );

  final String summary;
  final List<String> themes;
  final List<String> questions;
  final List<RtShared> sources;
  final int count;
  final String note;
}

/// A chat line for the live summary.
class RtChatLine {
  const RtChatLine(this.name, this.text, this.time);
  final String name;
  final String text;
  final DateTime time;
}

class RtNewsItem {
  const RtNewsItem(this.kind, this.title, this.date, this.url, this.source);
  final String kind;
  final String title;
  final String date;
  final String url;
  final String source;
}

class RtNetError implements Exception {
  const RtNetError(this.message);
  final String message;
  @override
  String toString() => message;
}

class RechercheTiefService {
  RechercheTiefService(
      {http.Client? client, Map<String, String> Function()? auth})
      : _client = client ?? http.Client(),
        _auth = auth ?? uploadAuthHeaders;

  final http.Client _client;

  /// Sign-in header for the worker; the POST routes need a member.
  final Map<String, String> Function() _auth;

  Uri _uri(String name, [Map<String, String>? q]) =>
      Uri.parse('${ApiConfig.workerUrl}/api/recherche-tief/$name')
          .replace(queryParameters: q);

  Future<Map<String, dynamic>> _call(String name,
      {Map<String, String>? query,
      Map<String, Object?>? body,
      int seconds = 45}) async {
    final http.Response res;
    try {
      final f = body == null
          ? _client.get(_uri(name, query), headers: _auth())
          : _client.post(_uri(name),
              headers: {'Content-Type': 'application/json', ..._auth()},
              body: jsonEncode(body));
      res = await f.timeout(Duration(seconds: seconds));
    } on TimeoutException {
      throw const RtNetError(
          'Die Quellen antworten gerade langsam. Bitte versuch es gleich noch einmal.');
    } catch (_) {
      throw const RtNetError('Keine Verbindung. Dafür braucht es Internet.');
    }
    Map<String, dynamic> data;
    try {
      data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw const RtNetError(
          'Die Antwort war unlesbar. Bitte versuch es noch einmal.');
    }
    if (res.statusCode != 200) {
      throw RtNetError(_s(data['error']).isEmpty
          ? 'Das ist gerade nicht erreichbar.'
          : _s(data['error']));
    }
    if (data['unavailable'] == true) {
      throw RtNetError(_s(data['error']).isEmpty
          ? 'Gerade antwortet keine der Quellen. Bitte versuch es später noch einmal.'
          : _s(data['error']));
    }
    return data;
  }

  Future<RtEvidence> belege(String q) async =>
      RtEvidence.fromJson(await _call('belege', query: {'q': q.trim()}));

  Future<List<RtConflict>> widersprueche(String topic) async {
    final d = await _call('widersprueche',
        body: {'topic': topic.trim()}, seconds: 60);
    return _maps(d['conflicts']).map(RtConflict.fromJson).toList();
  }

  Future<RtCounter> gegenseite(String topic, {String? claim}) async =>
      RtCounter.fromJson(await _call('gegenseite',
          body: {'topic': topic.trim(), 'claim': claim ?? topic.trim()},
          seconds: 60));

  Future<List<RtLead>> naechste(String topic,
      {List<String> seen = const []}) async {
    final d = await _call('naechste',
        body: {'topic': topic.trim(), 'seen': seen}, seconds: 60);
    return _maps(d['leads']).map(RtLead.fromJson).toList();
  }

  Future<RtChain> geldgeber(String topic) async => RtChain.fromJson(
      await _call('geldgeber', query: {'topic': topic.trim(), 'tiefe': '3'}));

  Future<RtDiff> vergleich(String url, String from, String to) async =>
      RtDiff.fromJson(await _call('vergleich',
          query: {'url': url, 'von': from, 'bis': to}, seconds: 60));

  Future<RtVideo> video({
    String youtubeId = '',
    String archiveId = '',
    String transcript = '',
    String title = '',
    String description = '',
  }) async =>
      RtVideo.fromJson(await _call('video',
          body: {
            'youtubeId': youtubeId,
            'archiveId': archiveId,
            'transcript': transcript,
            'title': title,
            'description': description,
          },
          seconds: 60));

  Future<RtLive> liveRueckblick(
          String world, String topic, List<RtChatLine> lines) async =>
      RtLive.fromJson(await _call('live-rueckblick',
          body: {
            'world': world,
            'topic': topic,
            'messages': [
              for (final l in lines)
                {
                  'name': l.name,
                  'text': l.text,
                  'time':
                      '${l.time.hour}:${l.time.minute.toString().padLeft(2, '0')}',
                },
            ],
          },
          seconds: 60));

  Future<List<RtNewsItem>> neu(String topic, {bool person = false}) async {
    final d = await _call('neu',
        query: {'topic': topic, 'art': person ? 'person' : 'thema'});
    return [
      for (final i in _maps(d['items']))
        RtNewsItem(_s(i['kind']), _s(i['title']), _s(i['date']), _s(i['url']),
            _s(i['source'])),
    ];
  }
}
