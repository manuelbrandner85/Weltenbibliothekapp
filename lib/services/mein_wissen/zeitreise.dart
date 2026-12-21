// "Zeitreise": pick an epoch or a year and see what the four worlds of the
// app hold for that time. Uses what ships with the app: the timeline of
// mankind (Ursprung), the files with their time span (all worlds) and the
// complete books with the year they were written. "An diesem Tag" comes from
// Wikipedia through the worker and is optional.
//
// Reading years from German text is pure Dart and tested:
//   leseZeit('12. bis 14. Jahrhundert') -> 1100 .. 1399
//   leseZeit('3. Jh. v. Chr. bis heute') -> -300 .. this year

import '../../data/akten/akten_katalog.dart';
import '../../data/buecher/buch_katalog.dart';
import '../../data/ursprung/zeitleiste.dart';
import '../app_suche/app_suche_quellen.dart' show weltDerAkte;

class Zeitspanne {
  const Zeitspanne(this.von, this.bis);

  /// Years, negative before our era.
  final int von;
  final int bis;

  bool ueberlappt(int a, int b) => von <= b && bis >= a;
}

class Epoche {
  const Epoche(this.name, this.von, this.bis, this.kurz);

  final String name;
  final int von;
  final int bis;
  final String kurz;
}

/// Epochs to pick from; the last one ends with this year.
List<Epoche> epochen([int? heute]) {
  final jahr = heute ?? DateTime.now().year;
  return [
    const Epoche('Urzeit', -14000000000, -3001,
        'Vom Urknall bis zu den ersten Schriften'),
    const Epoche(
        'Altertum', -3000, 499, 'Erste Städte, Pyramiden, Griechen und Römer'),
    const Epoche('Mittelalter', 500, 1499, 'Klöster, Burgen, Kreuzzüge'),
    const Epoche(
        'Frühe Neuzeit', 1500, 1799, 'Buchdruck, Reformation, Aufklärung'),
    const Epoche('19. Jahrhundert', 1800, 1899,
        'Dampfmaschine, Revolutionen, Okkultismus'),
    const Epoche(
        '20. Jahrhundert', 1900, 1999, 'Weltkriege, Raumfahrt, Geheimdienste'),
    Epoche('Gegenwart', 2000, jahr, 'Unsere Zeit'),
  ];
}

/// "1776", "um 380 v. Chr.", "12. bis 14. Jahrhundert". Null when no time
/// can be read.
Zeitspanne? leseZeit(String text, {int? heute}) {
  final jetzt = heute ?? DateTime.now().year;
  final s = text.toLowerCase().replaceAll(' ', ' ').trim();
  if (s.isEmpty) return null;
  if (s == 'heute') return Zeitspanne(jetzt, jetzt);

  final vor = RegExp(r'^(vor|über|ueber)\s+([\d.]+)\s+jahr').firstMatch(s);
  if (vor != null) {
    final n = int.tryParse(vor.group(2)!.replaceAll('.', ''));
    if (n == null) return null;
    final bisHeute = s.contains('bis heute') ||
        s.startsWith('über') ||
        s.startsWith('ueber');
    return Zeitspanne(jetzt - n, bisHeute ? jetzt : jetzt - n);
  }

  final teile = s.split(RegExp(r'\s+(bis|und)\s+'));
  final links = _seite(teile.first, jetzt);
  final rechts = teile.length > 1 ? _seite(teile[1], jetzt) : null;
  if (links == null && rechts == null) return null;
  if (links == null) return Zeitspanne(rechts!.von, rechts.bis);

  // "1. bis 4. Jahrhundert": the left side takes the unit of the right.
  var l = links;
  if (l.nurZahl && rechts != null && rechts.einheit > 1) {
    final n = l.zahl;
    l = _Seite.aus(n, rechts.einheit, rechts.vChr);
  }
  if (rechts == null) return Zeitspanne(l.von, l.bis);
  return Zeitspanne(l.von, rechts.bis);
}

class _Seite {
  const _Seite(this.von, this.bis, this.einheit, this.vChr, this.zahl,
      {this.nurZahl = false});

  final int von;
  final int bis;

  /// 1 year, 100 century, 1000 millennium.
  final int einheit;
  final bool vChr;
  final int zahl;
  final bool nurZahl;

  static _Seite aus(int n, int einheit, bool vChr) {
    if (einheit == 1) {
      final j = vChr ? -n : n;
      return _Seite(j, j, 1, vChr, n);
    }
    return vChr
        ? _Seite(-n * einheit, -(n - 1) * einheit - 1, einheit, true, n)
        : _Seite((n - 1) * einheit, n * einheit - 1, einheit, false, n);
  }
}

final _vChr = RegExp(r'v\.\s*chr');

_Seite? _seite(String raw, int jetzt) {
  final s = raw.trim();
  if (s.startsWith('heute')) return _Seite(jetzt, jetzt, 1, false, jetzt);
  final vChr = _vChr.hasMatch(s);
  final ordnung =
      RegExp(r'^(?:um\s+)?(\d+)\.\s*(jahrtausend|jt|jahrhundert|jh)?\.?')
          .firstMatch(s);
  if (ordnung != null &&
      (ordnung.group(2) != null || RegExp(r'^\d+\.$').hasMatch(s))) {
    final n = int.parse(ordnung.group(1)!);
    final einheit = switch (ordnung.group(2)) {
      'jahrtausend' || 'jt' => 1000,
      'jahrhundert' || 'jh' => 100,
      _ => 0,
    };
    if (einheit == 0) {
      return _Seite(n, n, 0, vChr, n, nurZahl: true);
    }
    return _Seite.aus(n, einheit, vChr);
  }
  final jahr = RegExp(r'^(?:um\s+|ca\.\s+)?(\d{1,4})(?!\d)').firstMatch(s);
  if (jahr != null) return _Seite.aus(int.parse(jahr.group(1)!), 1, vChr);
  return null;
}

/// "um 380 v. Chr.", "1776", "13. Jahrhundert" for a year to show.
String jahrText(int jahr) {
  if (jahr < -100000) {
    final mio = -jahr / 1000000;
    if (mio >= 1000) {
      return 'vor ${(mio / 1000).toStringAsFixed(1).replaceAll('.', ',')} Mrd. Jahren';
    }
    if (mio >= 1) return 'vor ${mio.round()} Mio. Jahren';
    return 'vor ${(-jahr / 1000).round()}.000 Jahren';
  }
  if (jahr < 0) return '${-jahr} v. Chr.';
  return '$jahr';
}

/// One thing of the chosen time.
class ZeitFund {
  const ZeitFund({
    required this.titel,
    required this.wann,
    required this.welt,
    required this.art,
    required this.jahr,
    this.text = '',
    this.quelle = '',
    this.id = '',
    this.url = '',
    this.reichtBisHeute = false,
  });

  final String titel;
  final String wann;
  final String welt;

  /// 'Zeitleiste', 'Akte', 'Buch' or 'An diesem Tag'.
  final String art;
  final int jahr;
  final String text;

  /// Entry of the search register to open.
  final String quelle;
  final String id;

  /// Link of a Wikipedia article.
  final String url;
  final bool reichtBisHeute;
}

/// Everything of the app that starts in [von]..[bis], oldest first.
List<ZeitFund> zeitFunde(int von, int bis, {int? heute}) {
  final jetzt = heute ?? DateTime.now().year;
  final out = <ZeitFund>[];
  for (final e in zeitleiste) {
    final j = e.jahr.round();
    if (j < von || j > bis) continue;
    out.add(ZeitFund(
      titel: e.titel,
      wann: e.wann,
      welt: 'ursprung',
      art: 'Zeitleiste',
      jahr: j,
      text: e.kurz,
      quelle: 'urzeit',
      id: e.id,
    ));
  }
  for (final b in alleAktenBereiche) {
    final welt = weltDerAkte(b);
    for (final t in b.themen) {
      final z = leseZeit(t.zeit, heute: jetzt);
      if (z == null || z.von < von || z.von > bis) continue;
      out.add(ZeitFund(
        titel: t.titel,
        wann: t.zeit,
        welt: welt,
        art: 'Akte',
        jahr: z.von,
        text: t.kurz,
        quelle: 'akte',
        id: aktenKennung(b, t),
        reichtBisHeute: z.bis >= jetzt && z.von < jetzt,
      ));
    }
  }
  for (final b in buchKatalog) {
    final z = leseZeit(b.jahr, heute: jetzt);
    if (z == null || z.von < von || z.von > bis) continue;
    out.add(ZeitFund(
      titel: b.titel,
      wann: 'geschrieben ${b.jahr}',
      welt: b.welt,
      art: 'Buch',
      jahr: z.von,
      text: b.autor.isEmpty || b.autor.toLowerCase().startsWith('überliefert')
          ? 'Überliefertes Buch, Verfasser unbekannt'
          : 'Buch von ${b.autor}',
      quelle: 'buch',
      id: b.id,
    ));
  }
  out.sort((a, b) => a.jahr.compareTo(b.jahr));
  return out;
}
