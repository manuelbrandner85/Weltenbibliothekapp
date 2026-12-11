/// Datenmodelle der Recherche-Quellen vom 11.12.2026: Nebentätigkeiten und
/// Abstimmungen (abgeordnetenwatch.de), EU-Abgeordnete, EU-Aufträge (TED),
/// amtliche Statistik, Archiv-Verlauf (Wayback Machine) und offene Studien
/// (CORE). Jedes Feld darf in der Antwort fehlen.
library;

import '../services/kb_result.dart';
import 'thread.dart';

num? _number(Object? v) => v is num ? v : num.tryParse(kbText(v));

/// Bezahlte oder ehrenamtliche Tätigkeit neben dem Mandat.
class AwSidejob {
  final String title;
  final String organization;
  final String category;
  final num? income;
  final String incomeLevel;
  final String city;
  final String country;
  final List<String> topics;
  final String date;
  final String url;

  const AwSidejob({
    required this.title,
    this.organization = '',
    this.category = '',
    this.income,
    this.incomeLevel = '',
    this.city = '',
    this.country = '',
    this.topics = const [],
    this.date = '',
    this.url = '',
  });

  factory AwSidejob.fromJson(Map<String, dynamic> j) => AwSidejob(
        title: kbText(j['title']).trim(),
        organization: kbText(j['organization']).trim(),
        category: kbText(j['category']).trim(),
        income: _number(j['income']),
        incomeLevel: kbText(j['incomeLevel']).trim(),
        city: kbText(j['city']).trim(),
        country: kbText(j['country']).trim(),
        topics: kbTexts(j['topics']).where((t) => t.isNotEmpty).toList(),
        date: kbText(j['date']),
        url: kbText(j['url']),
      );

  /// Ort, Themen und Einkünfte in einer Zeile.
  String get meta => [
        if (city.isNotEmpty) city else if (country.isNotEmpty) country,
        if (income != null && income! > 0)
          'Einkünfte ${kbMoney(income!, 'EUR')}'
        else if (incomeLevel.isNotEmpty && incomeLevel != '0')
          'Einkommensstufe $incomeLevel',
        if (topics.isNotEmpty) topics.take(3).join(', '),
      ].join(' · ');
}

/// Stimme eines Abgeordneten bei einer namentlichen Abstimmung.
class AwVote {
  final String title;

  /// "Ja", "Nein", "Enthaltung" oder "Nicht abgestimmt".
  final String vote;
  final String voteRaw;
  final String fraction;
  final String mandate;
  final String url;

  const AwVote({
    required this.title,
    this.vote = '',
    this.voteRaw = '',
    this.fraction = '',
    this.mandate = '',
    this.url = '',
  });

  factory AwVote.fromJson(Map<String, dynamic> j) => AwVote(
        title: kbText(j['title']).trim(),
        vote: kbText(j['vote']).trim(),
        voteRaw: kbText(j['voteRaw']).trim(),
        fraction: kbText(j['fraction']).trim(),
        mandate: kbText(j['mandate']).trim(),
        url: kbText(j['url']),
      );

  String get meta => [
        if (vote.isNotEmpty) 'Stimme: $vote',
        if (fraction.isNotEmpty) fraction,
        if (mandate.isNotEmpty) mandate,
      ].join(' · ');
}

/// Mitglied des Europäischen Parlaments.
class EuAbgeordneter {
  final String id;
  final String name;
  final String country;
  final String group;
  final String url;

  const EuAbgeordneter({
    required this.id,
    required this.name,
    this.country = '',
    this.group = '',
    this.url = '',
  });

  factory EuAbgeordneter.fromJson(Map<String, dynamic> j) => EuAbgeordneter(
        id: kbText(j['id']),
        name: kbText(j['name']).trim(),
        country: kbText(j['country']).trim(),
        group: kbText(j['group']).trim(),
        url: kbText(j['url']),
      );

  String get meta => [
        if (country.isNotEmpty) 'Land: $country',
        if (group.isNotEmpty) 'Fraktion: $group',
      ].join(' · ');
}

/// Bekanntmachung einer öffentlichen Ausschreibung in der EU (TED).
class TedNotice {
  final String id;
  final String title;
  final String buyer;
  final String winner;
  final String date;
  final String type;
  final String url;

  const TedNotice({
    required this.id,
    required this.title,
    this.buyer = '',
    this.winner = '',
    this.date = '',
    this.type = '',
    this.url = '',
  });

  factory TedNotice.fromJson(Map<String, dynamic> j) => TedNotice(
        id: kbText(j['id']),
        title: kbText(j['title']).trim(),
        buyer: kbText(j['buyer']).trim(),
        winner: kbText(j['winner']).trim(),
        date: kbText(j['date']),
        type: kbText(j['type']).trim(),
        url: kbText(j['url']),
      );

  /// Art der Bekanntmachung in Alltagssprache, leer wenn unbekannt.
  String get kind {
    final t = type.toLowerCase();
    if (t.startsWith('can')) return 'Auftrag vergeben';
    if (t.startsWith('cn')) return 'Ausschreibung';
    if (t.startsWith('pin')) return 'Vorankündigung';
    if (t.startsWith('veat')) return 'Vergabe ohne Ausschreibung';
    return '';
  }

  String get meta => [
        if (kind.isNotEmpty) kind,
        if (kbDay(DateTime.tryParse(date)).isNotEmpty)
          kbDay(DateTime.tryParse(date)),
        if (buyer.isNotEmpty) 'Auftraggeber: $buyer',
        if (winner.isNotEmpty) 'Zuschlag: $winner',
      ].join(' · ');
}

/// Statistik-Tabelle (Destatis oder Eurostat), nur Titel und Code.
class StatTable {
  final String code;
  final String title;
  final String period;
  final String updated;
  final String url;
  final String source;
  final String license;

  const StatTable({
    required this.code,
    required this.title,
    this.period = '',
    this.updated = '',
    this.url = '',
    this.source = '',
    this.license = '',
  });

  factory StatTable.fromJson(Map<String, dynamic> j) => StatTable(
        code: kbText(j['code']).trim(),
        title: kbText(j['title']).replaceAll(RegExp(r'\s+'), ' ').trim(),
        period: kbText(j['period']).trim(),
        updated: kbText(j['updated']).trim(),
        url: kbText(j['url']),
        source: kbText(j['source']).trim(),
        license: kbText(j['license']).trim(),
      );

  String get meta => [
        if (code.isNotEmpty) 'Tabelle $code',
        if (period.isNotEmpty) 'Zeitraum $period',
        if (updated.isNotEmpty) 'Stand $updated',
      ].join(' · ');
}

/// Offen zugängliche Studie aus CORE.
class CorePaper {
  final String id;
  final String title;
  final List<String> authors;
  final int? year;
  final int citations;
  final String doi;
  final String summary;
  final String url;

  const CorePaper({
    required this.id,
    required this.title,
    this.authors = const [],
    this.year,
    this.citations = 0,
    this.doi = '',
    this.summary = '',
    this.url = '',
  });

  factory CorePaper.fromJson(Map<String, dynamic> j) => CorePaper(
        id: kbText(j['paperId']),
        title: kbText(j['title']).trim(),
        authors: j['authors'] is List
            ? kbTexts(j['authors']).where((a) => a.isNotEmpty).toList()
            : kbText(j['authors'])
                .split(', ')
                .where((a) => a.trim().isNotEmpty)
                .toList(),
        year: kbInt(j['year']),
        citations: kbInt(j['citations']) ?? 0,
        doi: kbText(j['doi']),
        summary: kbText(j['abstractFull']).isNotEmpty
            ? kbText(j['abstractFull'])
            : kbText(j['abstract']),
        url: kbText(j['url']).isNotEmpty
            ? kbText(j['url'])
            : kbText(j['openAccess']),
      );

  String get meta => [
        if (authors.isNotEmpty)
          authors.length > 3
              ? '${authors.take(3).join(', ')} und weitere'
              : authors.join(', '),
        if (year != null) '$year',
        if (citations > 0) '$citations-mal zitiert',
      ].join(' · ');
}

/// Gespeicherte Fassung einer Webadresse in der Wayback Machine.
WaybackSnapshot waybackFromJson(Map<String, dynamic> j) {
  final timestamp = kbText(j['timestamp']);
  final url = kbText(j['url']);
  final archiveUrl = kbText(j['archiveUrl']);
  return WaybackSnapshot(
    url: url,
    archiveUrl: archiveUrl.isNotEmpty || timestamp.isEmpty
        ? archiveUrl
        : 'https://web.archive.org/web/$timestamp/$url',
    timestamp: timestamp,
    statusCode: kbInt(j['statusCode']) ?? 200,
  );
}

/// "bundestag.de" oder "https://www.spiegel.de/x" ergibt die Webadresse
/// ohne https://, sonst null. Wie asWebAddress auf dem Server.
String? kbWebAddress(String topic) {
  final m = RegExp(
    r'^(?:https?://)?((?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,63})(/\S*)?$',
    caseSensitive: false,
  ).firstMatch(topic.trim());
  if (m == null) return null;
  return '${m[1]!.toLowerCase()}${m[2] ?? ''}';
}
