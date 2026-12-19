// Free and legal sources for books, studies, PDFs, archive items and
// audiobooks (Weltenbibliothek 7.0, items 1-3 and 6-9).
//
// Only open access: no paywall bypass, no shadow libraries. Every hit links
// to the place that is allowed to give it away (publisher, repository,
// Project Gutenberg, Internet Archive, Open Library lending, LibriVox).
// Parsing lives in top-level functions so tests can feed recorded answers.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import 'frei_links.dart';

/// What a hit is, for the label in the list.
enum FreiArt { buch, studie, artikel, archiv, hoerbuch, film, audio }

class FreiTreffer {
  const FreiTreffer({
    required this.titel,
    required this.quelle,
    required this.link,
    required this.art,
    this.autor = '',
    this.jahr = '',
    this.pdf,
    this.lesen,
    this.hinweis,
  });

  final String titel;
  final String autor;
  final String jahr;

  /// Name of the source, shown under the title.
  final String quelle;

  /// Page of the item at the source.
  final String link;

  /// Direct link to a free PDF, if there is one.
  final String? pdf;

  /// Page to read it in the app (HTML), if there is one.
  final String? lesen;

  /// Short note, e.g. "Ausleihen mit kostenlosem Konto".
  final String? hinweis;
  final FreiArt art;
}

/// Thrown when a source does not answer usable data.
class FreiQuelleFehler implements Exception {
  const FreiQuelleFehler(this.quelle);
  final String quelle;
  @override
  String toString() => 'FreiQuelleFehler($quelle)';
}

/// Result of a search over several sources: what came back and which
/// sources failed, so the screen can say so honestly.
class FreiErgebnis {
  const FreiErgebnis(this.treffer, this.ausgefallen);
  final List<FreiTreffer> treffer;
  final List<String> ausgefallen;
}

const _mail = 'app@weltenbibliothek.de';
const _agent = 'Weltenbibliothek/7.0 (open access search; $_mail)';

String _text(Object? v) {
  if (v == null) return '';
  if (v is List) return v.isEmpty ? '' : _text(v.first);
  return v.toString().trim();
}

/// https link or '' (see frei_links.dart).
String _web(Object? v) => sichereUrl(_text(v)) ?? '';

/// https link or null.
String? _webOder(Object? v) => sichereUrl(_text(v));

final _sichereId = RegExp(r'^[A-Za-z0-9._-]+$');

String _ohneHtml(String s) => s
    .replaceAll(RegExp(r'<[^>]+>'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

// ---------------------------------------------------------------------------
// DOI helpers
// ---------------------------------------------------------------------------

final _doiRe = RegExp(r'10\.\d{4,9}/[^\s"<>?#]+', caseSensitive: false);

/// Finds a DOI in a link or text ("https://doi.org/10.1038/x" -> "10.1038/x").
String? doiAus(String text) {
  final m = _doiRe.firstMatch(Uri.decodeFull(text.trim()));
  if (m == null) return null;
  // Trailing punctuation from copied sentences is not part of the DOI.
  return m[0]!.replaceFirst(RegExp(r'[.,;:)\]]+$'), '');
}

// ---------------------------------------------------------------------------
// Parsers (pure, tested with recorded answers)
// ---------------------------------------------------------------------------

/// Project Gutenberg OPDS search feed. Only book entries count, not the
/// "authors" or "subjects" sub-catalogues.
List<FreiTreffer> parseGutenbergOpds(String body) {
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(body);
  } on XmlException {
    throw const FreiQuelleFehler('Project Gutenberg');
  }
  final buch = RegExp(r'/ebooks/(\d+)\.opds$');
  final out = <FreiTreffer>[];
  for (final e in doc.findAllElements('entry')) {
    final id = e.getElement('id')?.innerText.trim() ?? '';
    final nr = buch.firstMatch(id)?.group(1);
    if (nr == null) continue;
    final titel = e.getElement('title')?.innerText.trim() ?? '';
    if (titel.isEmpty) continue;
    final autor = e.getElement('content')?.innerText.trim() ?? '';
    out.add(FreiTreffer(
      titel: titel,
      autor: autor.endsWith('downloads') ? '' : autor,
      quelle: 'Project Gutenberg',
      link: 'https://www.gutenberg.org/ebooks/$nr',
      lesen: 'https://www.gutenberg.org/ebooks/$nr.html.images',
      art: FreiArt.buch,
      hinweis: 'Gemeinfrei, ganz lesbar',
    ));
  }
  return out;
}

/// Open Library search. "public" books can be read freely at the Internet
/// Archive, "borrowable" ones can be borrowed with a free account. Others
/// have no free e-book and are left out.
List<FreiTreffer> parseOpenLibrary(String body) {
  final data = jsonDecode(body);
  if (data is! Map || data['docs'] is! List) {
    throw const FreiQuelleFehler('Open Library');
  }
  final out = <FreiTreffer>[];
  for (final d in data['docs'] as List) {
    if (d is! Map) continue;
    final zugang = _text(d['ebook_access']);
    if (zugang != 'public' && zugang != 'borrowable') continue;
    final iaRoh = _text(d['ia']);
    final ia = _sichereId.hasMatch(iaRoh) ? iaRoh : '';
    final key = _text(d['key']);
    if (!RegExp(r'^/(works|books)/[A-Za-z0-9]+$').hasMatch(key)) continue;
    final frei = zugang == 'public';
    out.add(FreiTreffer(
      titel: _text(d['title']),
      autor: (d['author_name'] as List? ?? const []).take(2).join(', '),
      jahr: _text(d['first_publish_year']),
      quelle: 'Open Library',
      link: frei && ia.isNotEmpty
          ? 'https://archive.org/details/$ia'
          : 'https://openlibrary.org$key',
      pdf: frei && ia.isNotEmpty
          ? 'https://archive.org/download/$ia/$ia.pdf'
          : null,
      art: FreiArt.buch,
      hinweis: frei
          ? 'Frei lesbar im Internet Archive'
          : 'Kostenlos ausleihen mit einem Konto bei Open Library',
    ));
  }
  return out;
}

/// OpenAlex works filtered to open access.
List<FreiTreffer> parseOpenAlexOa(String body) {
  final data = jsonDecode(body);
  if (data is! Map || data['results'] is! List) {
    throw const FreiQuelleFehler('OpenAlex');
  }
  final out = <FreiTreffer>[];
  for (final w in data['results'] as List) {
    if (w is! Map) continue;
    final oa = w['open_access'];
    final best = w['best_oa_location'];
    final oaUrl = oa is Map ? _web(oa['oa_url']) : '';
    final pdf = best is Map ? _web(best['pdf_url']) : '';
    final landing = best is Map ? _web(best['landing_page_url']) : '';
    final link = [landing, oaUrl, _web(w['doi'])]
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');
    if (link.isEmpty) continue;
    final autoren = <String>[
      for (final a in (w['authorships'] as List? ?? const []).take(3))
        if (a is Map && a['author'] is Map)
          _text((a['author'] as Map)['display_name']),
    ];
    final titel = _text(w['title']);
    if (titel.isEmpty) continue;
    out.add(FreiTreffer(
      titel: titel,
      autor: autoren.where((s) => s.isNotEmpty).join(', '),
      jahr: _text(w['publication_year']),
      quelle: 'OpenAlex',
      link: link,
      pdf: pdf.isEmpty ? null : pdf,
      art: FreiArt.studie,
      hinweis: oa is Map && _text(oa['oa_status']).isNotEmpty
          ? 'Frei zugänglich (${_text(oa['oa_status'])})'
          : 'Frei zugänglich',
    ));
  }
  return out;
}

/// Directory of Open Access Journals, article search.
List<FreiTreffer> parseDoaj(String body) {
  final data = jsonDecode(body);
  if (data is! Map || data['results'] is! List) {
    throw const FreiQuelleFehler('DOAJ');
  }
  final out = <FreiTreffer>[];
  for (final r in data['results'] as List) {
    if (r is! Map || r['bibjson'] is! Map) continue;
    final b = r['bibjson'] as Map;
    final titel = _text(b['title']);
    if (titel.isEmpty) continue;
    String link = '';
    String? pdf;
    for (final l in b['link'] as List? ?? const []) {
      if (l is! Map) continue;
      final url = _web(l['url']);
      if (url.isEmpty) continue;
      if (link.isEmpty) link = url;
      if (_text(l['content_type']).toLowerCase() == 'pdf' ||
          url.toLowerCase().endsWith('.pdf')) {
        pdf ??= url;
      }
    }
    String doi = '';
    for (final i in b['identifier'] as List? ?? const []) {
      if (i is Map && _text(i['type']).toLowerCase() == 'doi') {
        doi = _text(i['id']);
      }
    }
    if (link.isEmpty && doi.isNotEmpty) {
      link = sichereUrl(
              'https://doi.org/${Uri.encodeComponent(doi).replaceAll('%2F', '/')}') ??
          '';
    }
    if (link.isEmpty) continue;
    final journal =
        b['journal'] is Map ? _text((b['journal'] as Map)['title']) : '';
    out.add(FreiTreffer(
      titel: titel,
      autor: [
        for (final a in (b['author'] as List? ?? const []).take(3))
          if (a is Map) _text(a['name']),
      ].where((s) => s.isNotEmpty).join(', '),
      jahr: _text(b['year']),
      quelle: journal.isEmpty ? 'DOAJ' : 'DOAJ · $journal',
      link: link,
      pdf: pdf,
      art: FreiArt.artikel,
      hinweis: 'Offene Fachzeitschrift',
    ));
  }
  return out;
}

/// arXiv Atom feed.
List<FreiTreffer> parseArxiv(String body) {
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(body);
  } on XmlException {
    throw const FreiQuelleFehler('arXiv');
  }
  final out = <FreiTreffer>[];
  for (final e in doc.findAllElements('entry')) {
    final id = e.getElement('id')?.innerText.trim() ?? '';
    final titel = (e.getElement('title')?.innerText ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (id.isEmpty || titel.isEmpty) continue;
    final nr = id.split('/abs/').last;
    if (!RegExp(r'^[A-Za-z0-9./-]+$').hasMatch(nr) || nr.contains('..')) {
      continue;
    }
    final autoren = [
      for (final a in e.findElements('author').take(3))
        a.getElement('name')?.innerText.trim() ?? '',
    ];
    final jahr = (e.getElement('published')?.innerText ?? '');
    out.add(FreiTreffer(
      titel: titel,
      autor: autoren.where((s) => s.isNotEmpty).join(', '),
      jahr: jahr.length >= 4 ? jahr.substring(0, 4) : '',
      quelle: 'arXiv',
      link: 'https://arxiv.org/abs/$nr',
      pdf: 'https://arxiv.org/pdf/$nr',
      art: FreiArt.studie,
      hinweis: 'Vorabdruck, noch nicht immer begutachtet',
    ));
  }
  return out;
}

/// Internet Archive advanced search.
List<FreiTreffer> parseArchive(String body) {
  final data = jsonDecode(body);
  final docs = data is Map && data['response'] is Map
      ? (data['response'] as Map)['docs']
      : null;
  if (docs is! List) throw const FreiQuelleFehler('Internet Archive');
  final out = <FreiTreffer>[];
  for (final d in docs) {
    if (d is! Map) continue;
    final id = _text(d['identifier']);
    final titel = _text(d['title']);
    if (!_sichereId.hasMatch(id) || titel.isEmpty) continue;
    final typ = _text(d['mediatype']);
    final art = switch (typ) {
      'texts' => FreiArt.buch,
      'movies' => FreiArt.film,
      'audio' => FreiArt.audio,
      _ => FreiArt.archiv,
    };
    out.add(FreiTreffer(
      titel: titel,
      autor: _text(d['creator']),
      jahr: _text(d['year']).isNotEmpty
          ? _text(d['year'])
          : (_text(d['date']).length >= 4
              ? _text(d['date']).substring(0, 4)
              : ''),
      quelle: 'Internet Archive',
      link: 'https://archive.org/details/$id',
      lesen: 'https://archive.org/details/$id',
      art: art,
      hinweis: switch (art) {
        FreiArt.film => 'Film im Archiv',
        FreiArt.audio => 'Ton im Archiv',
        FreiArt.buch => 'Text im Archiv',
        _ => null,
      },
    ));
  }
  return out;
}

/// LibriVox: public domain audiobooks read by volunteers.
List<FreiTreffer> parseLibrivox(String body) {
  final data = jsonDecode(body);
  // LibriVox answers {"error": "..."} when nothing matches.
  if (data is Map && data.containsKey('error')) return const [];
  if (data is! Map || data['books'] is! List) {
    throw const FreiQuelleFehler('LibriVox');
  }
  final out = <FreiTreffer>[];
  for (final b in data['books'] as List) {
    if (b is! Map) continue;
    final titel = _text(b['title']);
    final link = _web(b['url_librivox']);
    if (titel.isEmpty || link.isEmpty) continue;
    final autoren = [
      for (final a in b['authors'] as List? ?? const [])
        if (a is Map)
          '${_text(a['first_name'])} ${_text(a['last_name'])}'.trim(),
    ];
    final sprache = _text(b['language']);
    final zeit = _text(b['totaltime']);
    out.add(FreiTreffer(
      titel: titel,
      autor: autoren.join(', '),
      jahr: _text(b['copyright_year']),
      quelle: 'LibriVox',
      link: link,
      art: FreiArt.hoerbuch,
      hinweis: [
        if (sprache.isNotEmpty) sprache,
        if (zeit.isNotEmpty) zeit,
        'gemeinfrei',
      ].join(' · '),
    ));
  }
  return out;
}

/// Free copy of one DOI, found by Unpaywall.
class FreieFassung {
  const FreieFassung({
    required this.titel,
    required this.frei,
    this.link,
    this.pdf,
    this.ort,
    this.lizenz,
    this.fassung,
  });

  final String titel;
  final bool frei;
  final String? link;
  final String? pdf;

  /// "Verlag" or "Sammlung einer Hochschule".
  final String? ort;
  final String? lizenz;

  /// Which version: published, accepted or submitted.
  final String? fassung;
}

FreieFassung parseUnpaywall(String body) {
  final data = jsonDecode(body);
  if (data is! Map || !data.containsKey('is_oa')) {
    throw const FreiQuelleFehler('Unpaywall');
  }
  final best = data['best_oa_location'];
  String? s(Object? v) => _text(v).isEmpty ? null : _text(v);
  final host = best is Map ? _text(best['host_type']) : '';
  final version = best is Map ? _text(best['version']) : '';
  return FreieFassung(
    titel: _text(data['title']),
    frei: data['is_oa'] == true && best is Map,
    link: best is Map
        ? _webOder(best['url_for_landing_page']) ?? _webOder(best['url'])
        : null,
    pdf: best is Map ? _webOder(best['url_for_pdf']) : null,
    ort: switch (host) {
      'publisher' => 'beim Verlag',
      'repository' => best is Map && s(best['repository_institution']) != null
          ? 'in der Sammlung: ${_text(best['repository_institution'])}'
          : 'in einer öffentlichen Sammlung',
      _ => null,
    },
    lizenz: best is Map ? s(best['license']) : null,
    fassung: switch (version) {
      'publishedVersion' => 'Gedruckte Fassung',
      'acceptedVersion' => 'Angenommene Fassung (Text wie gedruckt, ohne Satz)',
      'submittedVersion' => 'Eingereichte Fassung (vor der Begutachtung)',
      _ => null,
    },
  );
}

/// Closest existing Wayback Machine copy of a page, or null.
class ArchivKopie {
  const ArchivKopie(this.url, this.zeit);
  final String url;
  final DateTime? zeit;
}

ArchivKopie? parseWayback(String body) {
  final data = jsonDecode(body);
  if (data is! Map) throw const FreiQuelleFehler('Wayback Machine');
  final snap = data['archived_snapshots'];
  final c = snap is Map ? snap['closest'] : null;
  if (c is! Map || c['available'] != true) return null;
  final url = _web(c['url']);
  if (url.isEmpty) return null;
  final ts = _text(c['timestamp']);
  DateTime? zeit;
  if (ts.length >= 8) {
    zeit = DateTime.tryParse(
        '${ts.substring(0, 4)}-${ts.substring(4, 6)}-${ts.substring(6, 8)}');
  }
  return ArchivKopie(url, zeit);
}

// ---------------------------------------------------------------------------
// Service
// ---------------------------------------------------------------------------

class FreiQuellenService {
  FreiQuellenService({http.Client? client}) : _client = client ?? http.Client();

  static FreiQuellenService instance = FreiQuellenService();

  final http.Client _client;
  static const _timeout = Duration(seconds: 20);

  /// With [leerBei404] an unknown entry gives '' instead of an error.
  Future<String> _get(String quelle, Uri uri, {bool leerBei404 = false}) async {
    try {
      final r = await _client
          .get(uri, headers: {'User-Agent': _agent}).timeout(_timeout);
      if (leerBei404 && r.statusCode == 404) return '';
      if (r.statusCode != 200) throw FreiQuelleFehler(quelle);
      return utf8.decode(r.bodyBytes, allowMalformed: true);
    } on FreiQuelleFehler {
      rethrow;
    } catch (e) {
      debugPrint('$quelle: ${e.runtimeType}');
      throw FreiQuelleFehler(quelle);
    }
  }

  Future<List<FreiTreffer>> gutenberg(String q) async =>
      parseGutenbergOpds(await _get(
          'Project Gutenberg',
          Uri.https(
              'www.gutenberg.org', '/ebooks/search.opds/', {'query': q})));

  Future<List<FreiTreffer>> openLibrary(String q) async =>
      parseOpenLibrary(await _get(
          'Open Library',
          Uri.https('openlibrary.org', '/search.json', {
            'q': q,
            'limit': '40',
            'fields':
                'key,title,author_name,first_publish_year,ebook_access,ia',
          })));

  Future<List<FreiTreffer>> openAlex(String q, {bool nurPdf = false}) async =>
      parseOpenAlexOa(await _get(
          'OpenAlex',
          Uri.https('api.openalex.org', '/works', {
            'search': q,
            'filter': nurPdf
                ? 'is_oa:true,best_oa_location.has_pdf:true'
                : 'is_oa:true',
            'per-page': '25',
            'mailto': _mail,
            'select': 'id,doi,title,publication_year,authorships,'
                'open_access,best_oa_location',
          })));

  Future<List<FreiTreffer>> doaj(String q) async => parseDoaj(await _get(
      'DOAJ',
      Uri.https('doaj.org', '/api/search/articles/${Uri.encodeComponent(q)}',
          {'pageSize': '20'})));

  Future<List<FreiTreffer>> arxiv(String q) async => parseArxiv(await _get(
      'arXiv',
      Uri.https('export.arxiv.org', '/api/query', {
        'search_query': 'all:$q',
        'max_results': '20',
      })));

  /// [typ]: texts, movies, audio or null for everything.
  Future<List<FreiTreffer>> archiv(String q,
      {String? typ, String? sammlung}) async {
    final teile = [
      '($q)',
      if (typ != null) 'mediatype:$typ',
      if (sammlung != null) 'collection:$sammlung',
    ];
    return parseArchive(await _get(
        'Internet Archive',
        Uri.parse('https://archive.org/advancedsearch.php')
            .replace(queryParameters: {
          'q': teile.join(' AND '),
          'fl[]': [
            'identifier',
            'title',
            'creator',
            'year',
            'date',
            'mediatype'
          ],
          'rows': '30',
          'output': 'json',
        })));
  }

  Future<List<FreiTreffer>> librivox(String q) async =>
      parseLibrivox(await _get(
          'LibriVox',
          Uri.https('librivox.org', '/api/feed/audiobooks/', {
            'title': '^$q',
            'format': 'json',
            'limit': '25',
            'extended': '1',
          })));

  /// A DOI Unpaywall does not know counts as "no free version known".
  Future<FreieFassung> unpaywall(String doi) async {
    final body = await _get('Unpaywall',
        Uri.https('api.unpaywall.org', '/v2/$doi', {'email': _mail}),
        leerBei404: true);
    if (body.isEmpty) return const FreieFassung(titel: '', frei: false);
    return parseUnpaywall(body);
  }

  Future<ArchivKopie?> wayback(String url) async => parseWayback(await _get(
      'Wayback Machine',
      Uri.https('archive.org', '/wayback/available', {'url': url})));

  /// Runs several sources side by side; one failing does not stop the rest.
  Future<FreiErgebnis> zusammen(
      Map<String, Future<List<FreiTreffer>> Function()> quellen) async {
    final aus = <String>[];
    final teile = await Future.wait(quellen.entries.map((e) async {
      try {
        return await e.value();
      } catch (_) {
        aus.add(e.key);
        return const <FreiTreffer>[];
      }
    }));
    // Mix the sources so the first screen shows a bit of each, in the order
    // they were given.
    final treffer = <FreiTreffer>[];
    final laenge = teile.fold<int>(0, (m, t) => t.length > m ? t.length : m);
    for (var i = 0; i < laenge; i++) {
      for (final t in teile) {
        if (i < t.length) treffer.add(t[i]);
      }
    }
    return FreiErgebnis(treffer, aus..sort());
  }
}
