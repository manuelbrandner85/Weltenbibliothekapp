// Spurensuche-Zeitleiste: loads everything with a date about one person or
// company from /api/spurensuche and turns it into a timeline.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// What a point on the line is about.
enum SpurKind { leben, amt, firma, partei, geld, abstimmung, artikel, ereignis }

SpurKind spurKindOf(String? s) => SpurKind.values
    .firstWhere((k) => k.name == s, orElse: () => SpurKind.ereignis);

/// Short German name of a kind, used on the filter chips.
const spurKindLabel = {
  SpurKind.leben: 'Leben',
  SpurKind.amt: 'Ämter',
  SpurKind.firma: 'Firmen',
  SpurKind.partei: 'Partei',
  SpurKind.geld: 'Geld',
  SpurKind.abstimmung: 'Abstimmungen',
  SpurKind.artikel: 'Artikel',
  SpurKind.ereignis: 'Ereignisse',
};

class SpurSource {
  const SpurSource(this.name, this.url);
  final String name;
  final String url;
}

class SpurEvent {
  const SpurEvent({
    required this.id,
    required this.date,
    required this.end,
    required this.kind,
    required this.title,
    required this.detail,
    required this.source,
  });

  factory SpurEvent.fromJson(Map<String, dynamic> j) {
    final s = j['source'] is Map ? j['source'] as Map : const {};
    return SpurEvent(
      id: '${j['id'] ?? ''}',
      date: j['date'] as String?,
      end: j['end'] as String?,
      kind: spurKindOf(j['kind'] as String?),
      title: '${j['title'] ?? ''}',
      detail: '${j['detail'] ?? ''}',
      source: SpurSource('${s['name'] ?? 'Quelle'}', '${s['url'] ?? ''}'),
    );
  }

  final String id;

  /// 'YYYY', 'YYYY-MM' or 'YYYY-MM-DD'; null for points without a date.
  final String? date;
  final String? end;
  final SpurKind kind;
  final String title;
  final String detail;
  final SpurSource source;

  int? get year => int.tryParse((date ?? '').split('-').first);
}

class SpurEntity {
  const SpurEntity({
    required this.name,
    required this.description,
    required this.isPerson,
    required this.image,
    required this.imagePage,
    required this.url,
  });

  final String name;
  final String description;
  final bool isPerson;
  final String? image;
  final String? imagePage;
  final String url;
}

class SpurSourceState {
  const SpurSourceState(this.name, this.ok, this.count);
  final String name;
  final bool ok;
  final int count;
}

class SpurResult {
  const SpurResult({
    required this.topic,
    required this.entity,
    required this.events,
    required this.undated,
    required this.sources,
  });

  factory SpurResult.fromJson(Map<String, dynamic> j) {
    List<SpurEvent> events(Object? v) => v is List
        ? v.whereType<Map<String, dynamic>>().map(SpurEvent.fromJson).toList()
        : const [];
    final e = j['entity'];
    return SpurResult(
      topic: '${j['topic'] ?? ''}',
      entity: e is Map<String, dynamic>
          ? SpurEntity(
              name: '${e['name'] ?? ''}',
              description: '${e['description'] ?? ''}',
              isPerson: e['kind'] == 'person',
              image: e['image'] as String?,
              imagePage: e['imagePage'] as String?,
              url: '${e['url'] ?? ''}',
            )
          : null,
      events: events(j['events']).where((x) => x.year != null).toList(),
      undated: events(j['undated']),
      sources: j['sources'] is List
          ? (j['sources'] as List)
              .whereType<Map<String, dynamic>>()
              .map((s) => SpurSourceState('${s['name'] ?? ''}', s['ok'] == true,
                  (s['count'] as num?)?.toInt() ?? 0))
              .toList()
          : const [],
    );
  }

  final String topic;
  final SpurEntity? entity;
  final List<SpurEvent> events;
  final List<SpurEvent> undated;
  final List<SpurSourceState> sources;

  bool get isEmpty => events.isEmpty && undated.isEmpty;
}

const _months = [
  'Jan.', 'Feb.', 'März', 'Apr.', 'Mai', 'Juni', //
  'Juli', 'Aug.', 'Sep.', 'Okt.', 'Nov.', 'Dez.',
];

/// '2007-11-21' → '21. Nov. 2007', '1847-10' → 'Okt. 1847', '1990' → '1990'.
String spurDate(String? d) {
  if (d == null || d.isEmpty) return '';
  final p = d.split('-');
  final m = p.length > 1 ? int.tryParse(p[1]) : null;
  if (m == null || m < 1 || m > 12) return p.first;
  final month = _months[m - 1];
  final day = p.length > 2 ? int.tryParse(p[2]) : null;
  return day == null ? '$month ${p.first}' : '$day. $month ${p.first}';
}

/// Date of a point, with its end when it lasted: '2007 – 2009', 'seit 2021'.
String spurSpan(SpurEvent e) {
  final from = spurDate(e.date);
  if (e.end != null) return '$from – ${spurDate(e.end)}';
  return from;
}

/// Points grouped by year, in the order given.
List<MapEntry<int, List<SpurEvent>>> spurByYear(List<SpurEvent> events) {
  final out = <MapEntry<int, List<SpurEvent>>>[];
  for (final e in events) {
    final y = e.year!;
    if (out.isEmpty || out.last.key != y) {
      out.add(MapEntry(y, [e]));
    } else {
      out.last.value.add(e);
    }
  }
  return out;
}

class SpurNetError implements Exception {
  const SpurNetError(this.message);
  final String message;
  @override
  String toString() => message;
}

class SpurensucheService {
  SpurensucheService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<SpurResult> load(String name) async {
    final http.Response res;
    try {
      res = await _client
          .get(Uri.parse('${ApiConfig.workerUrl}/api/spurensuche')
              .replace(queryParameters: {'topic': name.trim()}))
          .timeout(const Duration(seconds: 45));
    } on TimeoutException {
      throw const SpurNetError(
          'Die Quellen antworten gerade langsam. Bitte versuch es gleich noch einmal.');
    } catch (_) {
      throw const SpurNetError(
          'Keine Verbindung. Die Spurensuche braucht Internet.');
    }
    Map<String, dynamic> data;
    try {
      data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw const SpurNetError(
          'Die Antwort war unlesbar. Bitte versuch es noch einmal.');
    }
    if (res.statusCode != 200) {
      throw SpurNetError(
          '${data['error'] ?? 'Die Spurensuche ist gerade nicht erreichbar.'}');
    }
    if (data['unavailable'] == true) {
      throw const SpurNetError(
          'Gerade antwortet keine der Quellen. Bitte versuch es später noch einmal.');
    }
    return SpurResult.fromJson(data);
  }
}
