// Link checks for the free tools (Weltenbibliothek 7.0, items 1-20).
//
// Links come from third-party answers (Open Library, DOAJ, MediathekViewWeb
// ...). Only web links are kept, and only pages of the known sources open
// inside the app; everything else goes to the normal browser.

/// Hosts whose pages may open in the in-app browser (subdomains included).
const kFreiImAppHosts = <String>{
  'archive.org',
  'gutenberg.org',
  'openlibrary.org',
  'arxiv.org',
  'doaj.org',
  'openalex.org',
  'unpaywall.org',
  'librivox.org',
  'wikidata.org',
  'wikipedia.org',
  'ardmediathek.de',
  'zdf.de',
  'arte.tv',
  '3sat.de',
  'phoenix.de',
  'kika.de',
  'br.de',
  'ndr.de',
  'wdr.de',
  'swr.de',
  'mdr.de',
  'hr.de',
  'rbb-online.de',
  'sr.de',
  'radiobremen.de',
  'srf.ch',
  'orf.at',
  'dw.com',
  'funk.net',
};

/// A web link as https, or null. Plain http is upgraded; every other
/// scheme (javascript:, file:, intent:, data: ...) is refused.
String? sichereUrl(String? roh) {
  final s = (roh ?? '').trim();
  if (s.isEmpty) return null;
  final uri = Uri.tryParse(s);
  if (uri == null || uri.host.isEmpty) return null;
  final schema = uri.scheme.toLowerCase();
  if (schema != 'https' && schema != 'http') return null;
  if (uri.userInfo.isNotEmpty) return null;
  return uri.replace(scheme: 'https').toString();
}

/// True for https links of a host in [hosts] or one of its subdomains.
bool hostErlaubt(String url, [Set<String> hosts = kFreiImAppHosts]) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme.toLowerCase() != 'https') return false;
  if (uri.userInfo.isNotEmpty) return false;
  final h = uri.host.toLowerCase();
  if (h.isEmpty) return false;
  return hosts.any((e) => h == e || h.endsWith('.$e'));
}

/// May the system browser open it? Only http and https.
bool externErlaubt(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.host.isEmpty) return false;
  final s = uri.scheme.toLowerCase();
  return s == 'https' || s == 'http';
}
