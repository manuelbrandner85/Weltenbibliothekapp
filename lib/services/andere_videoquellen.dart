// Other places to look for a video: the Wayback Machine for videos YouTube
// deleted, and the open platforms Odysee, Rumble and BitChute. The app only
// opens their search pages; it hosts and recommends nothing from them.

/// One video platform with its public search page.
class Videoquelle {
  const Videoquelle(this.name, this._suche);
  final String name;
  final String _suche;

  /// Search page for [begriff], encoded for the address line.
  String sucheNach(String begriff) =>
      '$_suche${Uri.encodeQueryComponent(begriff.trim())}';
}

const andereVideoquellen = <Videoquelle>[
  Videoquelle('Odysee', 'https://odysee.com/\$/search?q='),
  Videoquelle('Rumble', 'https://rumble.com/search/video?q='),
  Videoquelle('BitChute', 'https://www.bitchute.com/search?kind=video&query='),
];

/// All copies the Wayback Machine keeps of one YouTube page. A deleted video
/// can only be watched there if somebody saved it in time.
String webarchivFuerVideo(String youtubeId) =>
    'https://web.archive.org/web/*/https://www.youtube.com/watch?v='
    '${Uri.encodeComponent(youtubeId.trim())}';

// Searches that would mostly find Holocaust denial or terror propaganda,
// which is a crime in Germany (Section 130 StGB). Lowercase, no umlauts.
const _gesperrt = <String>[
  'holocaust luege',
  'holocaustluege',
  'holohoax',
  'auschwitz luege',
  'auschwitzluege',
  'gaskammer luege',
  'gaskammerluege',
  'leuchter report',
  'leuchter-report',
  'rudolf gutachten',
  'sechs millionen luege',
  '6 millionen luege',
  'judenfrage',
  'isis nasheed',
  'is nasheed',
  'dabiq',
];

String _einfach(String s) => s
    .toLowerCase()
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue')
    .replaceAll('ß', 'ss')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// False for empty searches and for searches aimed at content that is a
/// crime here; the buttons are hidden then.
bool sucheErlaubt(String begriff) {
  final b = _einfach(begriff);
  if (b.length < 2) return false;
  for (final g in _gesperrt) {
    if (b.contains(g)) return false;
  }
  return true;
}
