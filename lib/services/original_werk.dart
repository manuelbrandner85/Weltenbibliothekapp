// Original works as page scans, read straight from the archive that keeps
// them (IIIF, the common interface of libraries) or from a fixed page list.

import 'dart:convert';

import 'package:http/http.dart' as http;

/// One scanned page.
class OriginalSeite {
  const OriginalSeite(this.bild, {this.label = '', this.dienst, this.breite});

  /// Address of the picture when there is no image service.
  final String bild;
  final String label;

  /// Base address of the IIIF image service: pictures in any size.
  final String? dienst;

  /// Width of the scan itself, when the archive names it.
  final int? breite;

  /// The page about [pixel] wide, never wider than the scan: archive.org
  /// answers a larger request with an error.
  String inBreite(int pixel) {
    if (dienst == null) return bild;
    final scan = breite;
    final width = scan != null && scan > 0 && scan < pixel ? scan : pixel;
    return '$dienst/full/$width,/0/default.jpg';
  }
}

/// A work to open in the reader.
class OriginalWerk {
  const OriginalWerk({
    required this.titel,
    required this.herkunft,
    required this.url,
    this.manifest = '',
    this.seiten = const [],
    this.start = 0,
    this.satz = '',
    this.erklaerungen = const {},
  });

  final String titel;

  /// Archive and licence, for example "Bayerische Staatsbibliothek, gemeinfrei".
  final String herkunft;

  /// The archive's own page about the work.
  final String url;

  /// IIIF manifest (version 2 or 3). Empty when [seiten] is given.
  final String manifest;
  final List<OriginalSeite> seiten;

  /// First page to show, counted from 0.
  final int start;

  /// One sentence on what this is.
  final String satz;

  /// Checked German explanations by page index.
  final Map<int, String> erklaerungen;
}

/// Pages of a IIIF manifest, version 2 and 3.
List<OriginalSeite> seitenAusManifest(Map<String, dynamic> m) {
  final pages = <OriginalSeite>[];
  final sequences = m['sequences'];
  if (sequences is List && sequences.isNotEmpty) {
    for (final c in (sequences.first as Map)['canvases'] as List? ?? const []) {
      final images = (c as Map)['images'];
      if (images is! List || images.isEmpty) continue;
      _add(pages, (images.first as Map)['resource'], c);
    }
    return pages;
  }
  for (final c in m['items'] as List? ?? const []) {
    final annotationPages = (c as Map)['items'];
    if (annotationPages is! List || annotationPages.isEmpty) continue;
    final notes = (annotationPages.first as Map)['items'];
    if (notes is! List || notes.isEmpty) continue;
    _add(pages, (notes.first as Map)['body'], c);
  }
  return pages;
}

void _add(List<OriginalSeite> pages, Object? resource, Map canvas) {
  if (resource is! Map) return;
  final picture = '${resource['id'] ?? resource['@id'] ?? ''}';
  var service = resource['service'];
  if (service is List) service = service.isEmpty ? null : service.first;
  final base = service is Map ? '${service['id'] ?? service['@id'] ?? ''}' : '';
  if (picture.isEmpty && base.isEmpty) return;
  // archive.org names the width of the scan only on the canvas.
  final width = (service is Map ? service['width'] : null) ??
      resource['width'] ??
      canvas['width'];
  pages.add(OriginalSeite(
    picture,
    label: _label(canvas['label']),
    dienst: base.isEmpty ? null : base.replaceFirst(RegExp(r'/+$'), ''),
    breite: width is num ? width.toInt() : null,
  ));
}

String _label(Object? label) {
  if (label is String) return label;
  if (label is List) return label.isEmpty ? '' : _label(label.first);
  if (label is Map) {
    final value = label['de'] ??
        label['none'] ??
        label['@value'] ??
        (label.isEmpty ? null : label.values.first);
    return _label(value);
  }
  return '';
}

class OriginalWerkService {
  OriginalWerkService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;
  static final Map<String, List<OriginalSeite>> _seen = {};

  /// All pages of [werk]. Throws when the archive does not answer.
  Future<List<OriginalSeite>> seiten(OriginalWerk werk) async {
    if (werk.seiten.isNotEmpty) return werk.seiten;
    final known = _seen[werk.manifest];
    if (known != null) return known;
    final res = await _client
        .get(Uri.parse(werk.manifest))
        .timeout(const Duration(seconds: 25));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final pages = seitenAusManifest(
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
    if (pages.isEmpty) throw const FormatException('no pages');
    return _seen[werk.manifest] = pages;
  }
}
