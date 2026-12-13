/// Ergebnisliste einer Recherche-Quelle.
///
/// Trennt "0 Treffer" von "Quelle gerade nicht erreichbar" und kennt
/// Gesamtzahl, weitere Seiten und Suchlinks. Verhält sich wie eine normale
/// Liste, damit Karten und Export sie unverändert lesen können.
library;

import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../../config/api_config.dart';
import '../../../../services/privacy_mode_service.dart';

class KbLink {
  final String title;
  final String url;
  final String description;
  const KbLink(this.title, this.url, [this.description = '']);
}

class KbResult<T> extends ListBase<T> {
  KbResult(
    Iterable<T> items, {
    this.total,
    this.failed = false,
    this.linksOnly = false,
    this.links = const [],
    this.note,
    this.reload,
    this.more,
  }) : _items = List<T>.unmodifiable(items);

  KbResult._(
    this._items, {
    required this.total,
    required this.failed,
    required this.linksOnly,
    required this.links,
    required this.note,
    required this.reload,
    required this.more,
  });

  /// Die Quelle hat nicht geantwortet. Das ist kein leeres Ergebnis.
  KbResult.failed({
    this.reload,
    this.links = const [],
  })  : _items = List<T>.unmodifiable(const []),
        total = null,
        failed = true,
        linksOnly = false,
        note = null,
        more = null;

  /// Dasselbe Ergebnis mit festen Suchlinks darunter.
  KbResult<T> withLinks(List<KbLink> next) {
    final again = reload;
    return KbResult<T>._(
      _items,
      total: total,
      failed: failed,
      linksOnly: linksOnly,
      links: next,
      note: note,
      reload:
          again == null ? null : () async => (await again()).withLinks(next),
      more: more,
    );
  }

  final List<T> _items;

  /// Treffer insgesamt, null = unbekannt.
  final int? total;
  final bool failed;

  /// Quelle ohne offene Daten: Es gibt nur Suchlinks.
  final bool linksOnly;
  final List<KbLink> links;
  final String? note;

  /// Lädt dieselbe Seite noch einmal.
  final Future<KbResult<T>> Function()? reload;

  /// Lädt die nächste Seite, null = keine weitere.
  final Future<KbResult<T>> Function()? more;

  @override
  int get length => _items.length;

  @override
  set length(int value) => throw UnsupportedError('KbResult ist fest');

  @override
  T operator [](int index) => _items[index];

  @override
  void operator []=(int index, T value) =>
      throw UnsupportedError('KbResult ist fest');
}

/// Eine Quelle hat nicht oder mit einem Fehler geantwortet.
class KbSourceException implements Exception {
  final String message;
  final int? status;
  const KbSourceException(this.message, [this.status]);

  @override
  String toString() => message;
}

/// Macht aus einem Fehler in [fetch] ein ausgefallenes Ergebnis mit
/// Wiederholung.
Future<KbResult<T>> guardKb<T>(
  Future<KbResult<T>> Function() fetch, {
  List<KbLink> links = const [],
}) async {
  try {
    return await fetch();
  } catch (e) {
    debugPrint('Recherche-Quelle: $e');
    return KbResult<T>.failed(
      reload: () => guardKb(fetch, links: links),
      links: links,
    );
  }
}

/// GET mit Textantwort. Wirft bei jedem Fehler.
Future<String> kbGetText(
  Uri uri, {
  int seconds = 20,
  Map<String, String> headers = const {},
}) async {
  final resp = await http.get(uri, headers: {
    // Browser setzen ihre eigene Kennung.
    if (!kIsWeb)
      'User-Agent':
          'WeltenbibliothekApp/1.0 (+https://weltenbibliothek-web.pages.dev)',
    ...headers,
  }).timeout(Duration(seconds: seconds));
  if (resp.statusCode != 200) {
    throw KbSourceException('HTTP ${resp.statusCode}', resp.statusCode);
  }
  final text = utf8.decode(resp.bodyBytes, allowMalformed: true);
  return text.startsWith('\uFEFF') ? text.substring(1) : text;
}

/// GET mit JSON-Antwort. Wirft bei jedem Fehler.
Future<dynamic> kbGetJson(
  Uri uri, {
  int seconds = 20,
  Map<String, String> headers = const {},
}) async =>
    jsonDecode(await kbGetText(uri, seconds: seconds, headers: headers));

/// Datum aus einem RSS-Feed, z. B. "Mon, 07 Dec 2026 15:05:01 GMT".
DateTime? kbFeedDate(String text) {
  final iso = DateTime.tryParse(text.trim());
  if (iso != null) return iso;
  final m = RegExp(r'(\d{1,2}) ([A-Za-z]{3})[a-z]* (\d{4}) '
          r'(\d{2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4})?')
      .firstMatch(text);
  if (m == null) return null;
  const months = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec'
  ];
  final month = months.indexOf(m[2]!.toLowerCase()) + 1;
  if (month == 0) return null;
  final utc = DateTime.utc(int.parse(m[3]!), month, int.parse(m[1]!),
      int.parse(m[4]!), int.parse(m[5]!), int.parse(m[6] ?? '0'));
  final zone = m[7];
  if (zone == null) return utc;
  final offset = Duration(
      hours: int.parse(zone.substring(1, 3)),
      minutes: int.parse(zone.substring(3)));
  return zone.startsWith('-') ? utc.add(offset) : utc.subtract(offset);
}

/// "07.12.2026" in Ortszeit, ohne Datum leer.
String kbDay(DateTime? date) {
  if (date == null) return '';
  final d = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year}';
}

/// "1,2 Mrd. $", "450 €".
String kbMoney(num value, String currency) {
  const signs = {'USD': r'$', 'EUR': '€', 'GBP': '£'};
  final sign = signs[currency] ?? currency;
  String short(num v) =>
      v.toStringAsFixed(1).replaceFirst('.0', '').replaceFirst('.', ',');
  if (value >= 1e9) return '${short(value / 1e9)} Mrd. $sign';
  if (value >= 1e6) return '${short(value / 1e6)} Mio. $sign';
  if (value >= 1e3) return '${short(value / 1e3)} Tsd. $sign';
  return '${value.toStringAsFixed(0)} $sign';
}

/// Anzahl für den Kartenkopf: Gesamtzahl der Quelle, sonst "20+" oder "7".
String kbCount(List<Object?> items) {
  if (items is KbResult) {
    final total = items.total;
    if (total != null && total > items.length) return '$total';
    if (total == null && items.more != null) return '${items.length}+';
  }
  return '${items.length}';
}

int? kbInt(Object? v) =>
    v is num ? v.round() : int.tryParse(v?.toString() ?? '');

String kbText(Object? v) => v?.toString() ?? '';

/// Leerer Text wird null.
String? kbTextOrNull(Object? v) {
  final s = kbText(v);
  return s.isEmpty ? null : s;
}

List<String> kbTexts(Object? v) =>
    v is List ? v.map((e) => e.toString()).toList() : const [];

/// Holt eine Seite von GET /api/kaninchenbau/[name]. Wirft nie.
Future<KbResult<T>> loadKb<T>(
  String name,
  String topic,
  T Function(Map<String, dynamic>) build, {
  String list = 'items',
  int page = 1,
}) async {
  Future<KbResult<T>> load(int p) =>
      loadKb(name, topic, build, list: list, page: p);
  final uri = Uri.parse('${ApiConfig.workerUrl}/api/kaninchenbau/$name'
      '?topic=${Uri.encodeQueryComponent(topic)}&page=$page');
  try {
    final resp = await http.get(uri).timeout(const Duration(seconds: 40));
    if (resp.statusCode != 200) throw 'HTTP ${resp.statusCode}';
    return parseKb(
      jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>,
      build,
      list: list,
      reload: () => load(page),
      more: () => load(page + 1),
    );
  } catch (e) {
    debugPrint('kaninchenbau/$name: $e');
    return KbResult<T>.failed(reload: () => load(page));
  }
}

KbResult<T> parseKb<T>(
  Map<String, dynamic> data,
  T Function(Map<String, dynamic>) build, {
  String list = 'items',
  Future<KbResult<T>> Function()? reload,
  Future<KbResult<T>> Function()? more,
}) {
  final searchUrl = kbText(data['searchUrl']);
  final links = [
    for (final l in (data['links'] as List? ?? const []).whereType<Map>())
      KbLink(kbText(l['title']), kbText(l['url']), kbText(l['description'])),
  ];
  if (links.isEmpty && searchUrl.isNotEmpty) {
    links.add(KbLink('Direkt bei der Quelle suchen', searchUrl));
  }
  if (data['kind'] == 'links') {
    return KbResult<T>(const [], total: 0, linksOnly: true, links: links);
  }
  final raw = data[list];
  if (data['unavailable'] == true || raw is! List) {
    return KbResult<T>.failed(reload: reload, links: links);
  }
  final failedSources = kbTexts(data['failedSources']);
  final notes = [
    if (kbText(data['note']).isNotEmpty) kbText(data['note']),
    if (failedSources.isNotEmpty)
      'Gerade nicht erreichbar: ${failedSources.join(', ')}',
  ];
  return KbResult<T>(
    raw.whereType<Map>().map((e) => build(Map<String, dynamic>.from(e))),
    total: kbInt(data['total']),
    links: links,
    note: notes.isEmpty ? null : notes.join('\n'),
    reload: reload,
    more: data['hasMore'] == true ? more : null,
  );
}

/// Adresse für Quellen, die Browser nicht direkt abrufen dürfen: In der
/// Web-App und bei „Über unseren Server recherchieren“ läuft der Abruf über
/// unseren Server, sonst direkt.
Uri kbSourceUri(String url, {bool always = false}) => kIsWeb ||
        always ||
        PrivacyModeService.instance.enabled
    ? Uri.parse('${ApiConfig.workerUrl}/api/osint/proxy'
        '?url=${Uri.encodeQueryComponent(url)}')
    : Uri.parse(url);
