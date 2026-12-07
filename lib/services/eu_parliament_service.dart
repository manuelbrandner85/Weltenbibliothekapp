// EU-Parlament-Service: Holt letzte Plenar-Abstimmungen + MEP-Listen.
// Nutzt HowTheyVote.eu (offene Public-API, basiert auf EP-Open-Data).
//
// API-Docs: https://howtheyvote.eu/api/

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class EuVote {
  final int id;
  final String title;
  final String? description;
  final DateTime? date;
  final String result; // 'ADOPTED' | 'REJECTED' | etc.
  final int? forVotes;
  final int? againstVotes;
  final int? abstainVotes;
  final List<String> categories;
  final String? referenceText;

  const EuVote({
    required this.id,
    required this.title,
    this.description,
    this.date,
    required this.result,
    this.forVotes,
    this.againstVotes,
    this.abstainVotes,
    required this.categories,
    this.referenceText,
  });

  bool get isAdopted => result.toUpperCase() == 'ADOPTED';
  String get resultLabel => isAdopted
      ? '✅ ANGENOMMEN'
      : (result.toUpperCase() == 'REJECTED'
          ? '❌ ABGELEHNT'
          : (result.isEmpty ? 'OHNE ERGEBNIS' : result));
  String get resultColor => isAdopted
      ? 'green'
      : (result.toUpperCase() == 'REJECTED' ? 'red' : 'amber');

  int? get total {
    if (forVotes == null && againstVotes == null && abstainVotes == null) {
      return null;
    }
    return (forVotes ?? 0) + (againstVotes ?? 0) + (abstainVotes ?? 0);
  }

  double get forRatio {
    final t = total;
    if (t == null || t == 0) return 0;
    return (forVotes ?? 0) / t;
  }

  String get fmtDate {
    if (date == null) return '?';
    final d = date!.toLocal();
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  }
}

class EuMep {
  final int id;
  final String firstName;
  final String lastName;
  final String? country;
  final String? group; // EP-Gruppe: EPP, S&D, Renew, Greens, ID, ECR, Left, NI
  final String? imageUrl;

  const EuMep({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.country,
    this.group,
    this.imageUrl,
  });

  String get fullName => '$firstName $lastName'.trim();
}

/// Eine Seite der Abstimmungsliste.
class EuVotePage {
  final List<EuVote> votes;
  final int total;
  final bool hasNext;
  const EuVotePage({
    required this.votes,
    required this.total,
    required this.hasNext,
  });
}

/// Alle Methoden werfen, wenn die Quelle nicht antwortet. Eine leere Liste
/// heißt: wirklich keine Treffer.
class EuParliamentService {
  static const String _site = 'https://howtheyvote.eu';
  static const Duration _timeout = Duration(seconds: 25);

  Future<Map<String, dynamic>> _get(String path,
      [Map<String, String>? query]) async {
    final res = await http.get(
      Uri.parse('$_site/api/$path').replace(queryParameters: query),
      headers: const {'Accept': 'application/json'},
    ).timeout(_timeout);
    if (res.statusCode != 200) {
      throw http.ClientException('HowTheyVote HTTP ${res.statusCode}');
    }
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  /// Neueste Abstimmungen, mit [query] die Suche in den (englischen) Titeln.
  Future<EuVotePage> getVotes({
    String query = '',
    int page = 1,
    int pageSize = 50,
  }) async =>
      parseVotePage(await _get(query.isEmpty ? 'votes' : 'votes/search', {
        if (query.isNotEmpty) 'q': query,
        'page': '$page',
        'page_size': '$pageSize',
      }));

  /// Abstimmung mit Stimmenzahlen. Die Liste nennt nur das Ergebnis.
  Future<EuVote> getVoteDetail(int voteId) async =>
      parseVote(await _get('votes/$voteId'));

  /// Abgeordnete, wie sie in der neuesten Abstimmung geführt werden.
  Future<List<EuMep>> getMembers() async {
    final newest = await getVotes(pageSize: 1);
    if (newest.votes.isEmpty) return const [];
    return parseMembers(await _get('votes/${newest.votes.first.id}'));
  }

  static EuVotePage parseVotePage(Map<String, dynamic> data) {
    final votes = (data['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(parseVote)
        .toList();
    return EuVotePage(
      votes: votes,
      total: _int(data['total']) ?? votes.length,
      hasNext: data['has_next'] == true,
    );
  }

  static List<EuMep> parseMembers(Map<String, dynamic> vote) {
    final out = [
      for (final v in (vote['member_votes'] as List? ?? const []))
        if (v is Map && v['member'] is Map) _parseMember(v['member'] as Map),
    ];
    out.sort((a, b) => a.lastName.compareTo(b.lastName));
    return out;
  }

  static EuMep _parseMember(Map<dynamic, dynamic> m) {
    final country = m['country'];
    final group = m['group'];
    final photo = m['photo_url']?.toString() ?? '';
    return EuMep(
      id: _int(m['id']) ?? 0,
      firstName: m['first_name']?.toString() ?? '',
      lastName: m['last_name']?.toString() ?? '',
      country: country is Map ? country['label']?.toString() : null,
      group: group is Map
          ? (group['short_label'] ?? group['label'])?.toString()
          : null,
      imageUrl: photo.isEmpty
          ? null
          : photo.startsWith('/')
              ? '$_site$photo'
              : photo,
    );
  }

  static EuVote parseVote(Map<String, dynamic> raw) {
    final stats = raw['stats'];
    final total = stats is Map ? stats['total'] : null;
    final counts = total is Map ? total : const <dynamic, dynamic>{};
    return EuVote(
      id: _int(raw['id']) ?? 0,
      title: (raw['display_title'] ?? raw['title'] ?? 'Abstimmung').toString(),
      description: raw['description']?.toString(),
      date:
          DateTime.tryParse((raw['timestamp'] ?? raw['date'] ?? '').toString()),
      result: raw['result']?.toString() ?? '',
      forVotes: _int(counts['FOR']),
      againstVotes: _int(counts['AGAINST']),
      abstainVotes: _int(counts['ABSTENTION']),
      categories: [
        for (final key in const ['topics', 'geo_areas'])
          for (final c in (raw[key] as List? ?? const []))
            if (c is Map && c['label'] != null) c['label'].toString(),
      ],
      referenceText: raw['reference']?.toString(),
    );
  }

  static int? _int(Object? v) =>
      v is num ? v.toInt() : int.tryParse(v?.toString() ?? '');
}
