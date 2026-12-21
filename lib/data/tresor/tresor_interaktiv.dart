// Logic for the interactive parts of the Tresor: the network of people, the
// timeline, cases, the search excerpts, the traffic light of evidence, the
// pinboards, the chat and the transcript. Pure Dart, no Flutter, so all of
// it can be tested on its own.

import 'dart:math' as math;

import 'tresor_modell.dart';

String _s(Object? v) => v == null ? '' : '$v';

double _d(Object? v, double fallback) =>
    v is num ? v.toDouble() : double.tryParse(_s(v)) ?? fallback;

List<Map> _liste(Object? v) => v is List ? v.whereType<Map>().toList() : [];

// ── Network of people ──────────────────────────────────────────────────────

/// One proof for a line in the network.
class TresorNetzBeleg {
  const TresorNetzBeleg(this.art, this.text, this.url, {this.akteId});

  /// What links the two, for example "Vorgesetzter bei MKUltra".
  final String art;

  /// Where it is written.
  final String text;
  final String url;

  /// Set when the proof is an entry in which both appear.
  final String? akteId;
}

/// A person or organisation placed on the drawing.
class TresorKnoten {
  const TresorKnoten(this.person, this.x, this.y, {this.mitte = false});
  final TresorPerson person;
  final double x;
  final double y;
  final bool mitte;
}

/// The line between the person in the middle and one other.
class TresorKante {
  const TresorKante(this.von, this.zu, this.belege);
  final String von;
  final String zu;
  final List<TresorNetzBeleg> belege;

  /// The first proof names the line on the drawing.
  String get art => belege.isEmpty ? '' : belege.first.art;
}

class TresorNetz {
  const TresorNetz(this.knoten, this.kanten);
  final List<TresorKnoten> knoten;
  final List<TresorKante> kanten;

  static const leer = TresorNetz([], []);

  TresorKnoten? knotenVon(String id) {
    for (final k in knoten) {
      if (k.person.id == id) return k;
    }
    return null;
  }
}

/// Everybody known: the list of people plus those read with the entries.
Map<String, TresorPerson> tresorPersonenVerzeichnis(
    List<TresorPerson> personen, List<TresorAkte> akten) {
  final alle = <String, TresorPerson>{};
  for (final a in akten) {
    for (final p in a.personen) {
      alle.putIfAbsent(p.id, () => p);
    }
  }
  for (final p in personen) {
    alle[p.id] = p;
  }
  return alle;
}

/// All proofs between [mitte] and each other person: links of the database
/// and entries in which both appear.
Map<String, List<TresorNetzBeleg>> tresorNachbarn(
    String mitte, List<TresorVerbindung> verbindungen, List<TresorAkte> akten) {
  final out = <String, List<TresorNetzBeleg>>{};
  for (final v in verbindungen) {
    final ander = v.von == mitte
        ? v.zu
        : v.zu == mitte
            ? v.von
            : null;
    if (ander == null || ander == mitte) continue;
    out
        .putIfAbsent(ander, () => [])
        .add(TresorNetzBeleg(v.art, v.beleg, v.belegUrl));
  }
  for (final a in akten) {
    if (!a.personen.any((p) => p.id == mitte)) continue;
    for (final p in a.personen) {
      if (p.id == mitte) continue;
      out.putIfAbsent(p.id, () => []).add(TresorNetzBeleg(
          'gemeinsam in einer Akte', a.titel, a.url,
          akteId: a.id));
    }
  }
  return out;
}

/// The person in the middle, the others on a circle around, sorted by name
/// so the picture stays the same on every visit.
TresorNetz tresorNetzBauen(
  String mitte,
  Map<String, TresorPerson> verzeichnis,
  List<TresorVerbindung> verbindungen,
  List<TresorAkte> akten, {
  double breite = 360,
  double hoehe = 360,
}) {
  final ich = verzeichnis[mitte];
  if (ich == null) return TresorNetz.leer;
  final nachbarn = tresorNachbarn(mitte, verbindungen, akten);
  final ids = nachbarn.keys.where(verzeichnis.containsKey).toList()
    ..sort((a, b) => verzeichnis[a]!.name.compareTo(verzeichnis[b]!.name));
  final cx = breite / 2;
  final cy = hoehe / 2;
  final r = math.max(40.0, math.min(breite, hoehe) / 2 - 56);
  final knoten = <TresorKnoten>[TresorKnoten(ich, cx, cy, mitte: true)];
  final kanten = <TresorKante>[];
  for (var i = 0; i < ids.length; i++) {
    final w = -math.pi / 2 + 2 * math.pi * i / ids.length;
    knoten.add(TresorKnoten(
        verzeichnis[ids[i]]!, cx + r * math.cos(w), cy + r * math.sin(w)));
    kanten.add(TresorKante(mitte, ids[i], nachbarn[ids[i]]!));
  }
  return TresorNetz(knoten, kanten);
}

/// People with at least one line, the most linked first.
List<TresorPerson> tresorPersonenImNetz(Map<String, TresorPerson> verzeichnis,
    List<TresorVerbindung> verbindungen, List<TresorAkte> akten) {
  final zahl = <String, int>{
    for (final id in verzeichnis.keys)
      id: tresorNachbarn(id, verbindungen, akten).length,
  };
  final liste = [
    for (final p in verzeichnis.values)
      if ((zahl[p.id] ?? 0) > 0) p,
  ]..sort((a, b) {
      final z = zahl[b.id]!.compareTo(zahl[a.id]!);
      return z != 0 ? z : a.name.compareTo(b.name);
    });
  return liste;
}

/// The point on the drawing closest to [x], [y], within [radius].
TresorKnoten? tresorKnotenBei(TresorNetz netz, double x, double y,
    {double radius = 34}) {
  TresorKnoten? best;
  var bestD = radius * radius;
  for (final k in netz.knoten) {
    final d = (k.x - x) * (k.x - x) + (k.y - y) * (k.y - y);
    if (d <= bestD) {
      best = k;
      bestD = d;
    }
  }
  return best;
}

/// The line closest to [x], [y], measured to the segment.
TresorKante? tresorKanteBei(TresorNetz netz, double x, double y,
    {double abstand = 18}) {
  TresorKante? best;
  var bestD = abstand;
  for (final k in netz.kanten) {
    final a = netz.knotenVon(k.von);
    final b = netz.knotenVon(k.zu);
    if (a == null || b == null) continue;
    final d = _abstandZurStrecke(x, y, a.x, a.y, b.x, b.y);
    if (d <= bestD) {
      best = k;
      bestD = d;
    }
  }
  return best;
}

double _abstandZurStrecke(
    double px, double py, double ax, double ay, double bx, double by) {
  final dx = bx - ax;
  final dy = by - ay;
  final l2 = dx * dx + dy * dy;
  var t = l2 == 0 ? 0.0 : ((px - ax) * dx + (py - ay) * dy) / l2;
  t = t.clamp(0.0, 1.0);
  final qx = ax + t * dx;
  final qy = ay + t * dy;
  return math.sqrt((px - qx) * (px - qx) + (py - qy) * (py - qy));
}

// ── Timeline ───────────────────────────────────────────────────────────────

/// Entries of one decade, oldest first.
class TresorEpoche {
  const TresorEpoche(this.jahrzehnt, this.akten);
  final int jahrzehnt;
  final List<TresorAkte> akten;

  String get name => jahrzehnt < 1900
      ? '$jahrzehnt bis ${jahrzehnt + 99}'
      : '${jahrzehnt}er Jahre';
}

/// Decades with their entries; before 1900 whole centuries.
List<TresorEpoche> tresorZeitleiste(List<TresorAkte> akten,
    {String? welt, String? rubrik}) {
  final mitZeit = [
    for (final a in akten)
      if (a.von != null &&
          (welt == null || a.welt == welt) &&
          (rubrik == null || a.rubrik == rubrik))
        a,
  ]..sort((a, b) {
      final z = a.von!.compareTo(b.von!);
      return z != 0 ? z : a.sortierung.compareTo(b.sortierung);
    });
  final gruppen = <int, List<TresorAkte>>{};
  for (final a in mitZeit) {
    final j = a.von!.year;
    final schritt = j < 1900 ? (j ~/ 100) * 100 : (j ~/ 10) * 10;
    gruppen.putIfAbsent(schritt, () => []).add(a);
  }
  final keys = gruppen.keys.toList()..sort();
  return [for (final k in keys) TresorEpoche(k, gruppen[k]!)];
}

/// Sections that have at least one dated entry, in order of the first.
List<String> tresorRubrikenMitZeit(List<TresorAkte> akten, {String? welt}) {
  final out = <String>[];
  for (final e in tresorZeitleiste(akten, welt: welt)) {
    for (final a in e.akten) {
      if (!out.contains(a.rubrik)) out.add(a.rubrik);
    }
  }
  return out;
}

// ── Traffic light of evidence ──────────────────────────────────────────────

class TresorAmpel {
  const TresorAmpel(this.stufe, this.titel, this.satz, this.quellen);

  /// belegt, umstritten, widerlegt or faelschung.
  final String stufe;
  final String titel;
  final String satz;

  /// Original first, then the further sources.
  final List<TresorQuelle> quellen;
}

const _bestritten = 'Behörden, Gerichte oder Fachleute kommen zu einem '
    'anderen Schluss als diese Erzählung.';

TresorAmpel tresorAmpel(TresorAkte e) {
  final quellen = <TresorQuelle>[
    TresorQuelle(
        e.herkunft.isEmpty ? 'Das Original' : 'Original: ${e.herkunft}', e.url),
    for (final q in e.quellen)
      if (q.url != e.url) q,
  ];
  final n = quellen.length;
  final zahl = n == 1 ? 'eine Quelle' : '$n Quellen';
  return switch (e.beleg) {
    'faelschung' => TresorAmpel(
        'faelschung',
        'Nachgewiesene Fälschung',
        '${e.einordnung.isEmpty ? 'Dieses Papier ist gefälscht. Die Akte '
                'zeigt, wie es entstand und wie es aufflog.' : e.einordnung} '
            'Nachlesen kannst du es in $zahl.',
        quellen),
    'widerlegt' => TresorAmpel(
        'widerlegt',
        'Offiziell bestritten',
        '${e.einordnung.isEmpty ? _bestritten : e.einordnung} '
            'Nachlesen kannst du es in $zahl.',
        quellen),
    'umstritten' => TresorAmpel(
        'umstritten',
        'Mehrere Versionen',
        'Es gibt Unterlagen, aber sie werden verschieden gedeutet. Lies '
            'beide Versionen und mach dir selbst ein Bild. Nachlesen kannst '
            'du es in $zahl.',
        quellen),
    _ => TresorAmpel('belegt', 'Akten liegen vor',
        'Das Original liegt vor. Nachlesen kannst du es in $zahl.', quellen),
  };
}

// ── Versions of a blackened file ───────────────────────────────────────────

/// Versions grouped by document, each group in the order of release.
Map<String, List<TresorVersion>> tresorVersionGruppen(
    List<TresorVersion> versionen) {
  final out = <String, List<TresorVersion>>{};
  for (final v in versionen) {
    out.putIfAbsent(v.titel, () => []).add(v);
  }
  for (final l in out.values) {
    l.sort((a, b) => a.datum.compareTo(b.datum));
  }
  return out;
}

// ── Transcript ────────────────────────────────────────────────────────────

/// Index of the piece spoken at [sekunde]; -1 before the first.
int tresorAbschnittBei(List<TresorAbschnitt> teile, double sekunde) {
  var lo = 0;
  var hi = teile.length - 1;
  var treffer = -1;
  while (lo <= hi) {
    final mid = (lo + hi) ~/ 2;
    if (teile[mid].sekunde <= sekunde) {
      treffer = mid;
      lo = mid + 1;
    } else {
      hi = mid - 1;
    }
  }
  return treffer;
}

/// 75.4 seconds as "1:15".
String tresorZeitText(double sekunden) {
  final s = sekunden.floor();
  final m = s ~/ 60;
  final r = (s % 60).toString().padLeft(2, '0');
  return '$m:$r';
}

// ── Full text search ──────────────────────────────────────────────────────

/// A piece of an excerpt; [treffer] marks the searched words.
class TresorTextTeil {
  const TresorTextTeil(this.text, this.treffer);
  final String text;
  final bool treffer;
}

/// Splits an excerpt of the server, where hits stand between « and ».
List<TresorTextTeil> tresorAusschnitt(String s) {
  final out = <TresorTextTeil>[];
  var rest = s;
  while (rest.isNotEmpty) {
    final a = rest.indexOf('«');
    if (a < 0) {
      out.add(TresorTextTeil(rest, false));
      break;
    }
    if (a > 0) out.add(TresorTextTeil(rest.substring(0, a), false));
    final b = rest.indexOf('»', a + 1);
    if (b < 0) {
      out.add(TresorTextTeil(rest.substring(a + 1), true));
      break;
    }
    if (b > a + 1) out.add(TresorTextTeil(rest.substring(a + 1, b), true));
    rest = rest.substring(b + 1);
  }
  return out;
}

class TresorFund {
  const TresorFund(
      this.id, this.welt, this.rubrik, this.art, this.titel, this.ausschnitt);
  final String id;
  final String welt;
  final String rubrik;
  final String art;
  final String titel;
  final String ausschnitt;

  factory TresorFund.aus(Map m) => TresorFund(_s(m['id']), _s(m['world']),
      _s(m['section']), _s(m['kind']), _s(m['title']), _s(m['snippet']));
}

// ── Cases ─────────────────────────────────────────────────────────────────

class TresorFallSchritt {
  const TresorFallSchritt(
      this.frage, this.antworten, this.richtig, this.erklaerung, this.akte);
  final String frage;
  final List<String> antworten;
  final int richtig;
  final String erklaerung;

  /// The entry that proves the answer.
  final String akte;
}

class TresorFall {
  const TresorFall({
    required this.id,
    required this.welt,
    required this.titel,
    required this.einleitung,
    required this.schritte,
    required this.loesung,
    required this.beleg,
    this.punkte = 50,
    this.sortierung = 0,
  });

  final String id;
  final String welt;
  final String titel;
  final String einleitung;
  final List<TresorFallSchritt> schritte;
  final String loesung;

  /// Entry that proves the solution.
  final String beleg;
  final int punkte;
  final int sortierung;

  /// Steps with an answer that is out of range are left out.
  factory TresorFall.aus(Map m) {
    final schritte = <TresorFallSchritt>[];
    for (final s in _liste(m['steps'])) {
      final antworten = [
        for (final a in (s['antworten'] is List ? s['antworten'] as List : []))
          _s(a),
      ];
      final richtig = _d(s['richtig'], -1).toInt();
      if (richtig < 0 || richtig >= antworten.length) continue;
      schritte.add(TresorFallSchritt(_s(s['frage']), antworten, richtig,
          _s(s['erklaerung']), _s(s['akte'])));
    }
    return TresorFall(
      id: _s(m['id']),
      welt: _s(m['world']),
      titel: _s(m['title']),
      einleitung: _s(m['intro']),
      schritte: schritte,
      loesung: _s(m['solution']),
      beleg: _s(m['proof']),
      punkte: _d(m['points'], 50).toInt(),
      sortierung: _d(m['sort'], 0).toInt(),
    );
  }
}

/// One run through a case: answers, mistakes and the points at the end.
class TresorFallLauf {
  TresorFallLauf(this.fall);
  final TresorFall fall;

  int _schritt = 0;
  int _fehler = 0;
  bool _geloestHier = false;
  final Set<int> _falsch = {};

  int get schritt => _schritt;
  int get fehler => _fehler;

  /// Answers already tried wrong in the current step.
  Set<int> get falsch => Set.unmodifiable(_falsch);

  /// True once the current step is answered right.
  bool get schrittGeloest => _geloestHier;

  bool get fertig => _schritt >= fall.schritte.length;

  TresorFallSchritt? get aktuell => fertig ? null : fall.schritte[_schritt];

  /// Returns whether [antwort] is right. A wrong one counts once.
  bool antworten(int antwort) {
    final s = aktuell;
    if (s == null || _geloestHier) return false;
    if (antwort == s.richtig) {
      _geloestHier = true;
      return true;
    }
    if (_falsch.add(antwort)) _fehler++;
    return false;
  }

  /// To the next step, only after the right answer.
  void weiter() {
    if (!_geloestHier) return;
    _schritt++;
    _geloestHier = false;
    _falsch.clear();
  }

  /// Full points without mistakes, ten fewer for each, never below ten.
  int get punkte => math.max(10, fall.punkte - 10 * _fehler);
}

// ── Pinboard ──────────────────────────────────────────────────────────────

const tresorZettelArten = <String, String>{
  'akte': 'Akte',
  'person': 'Person',
  'bild': 'Bild',
  'notiz': 'Notiz',
};

class TresorBrett {
  const TresorBrett({
    required this.id,
    required this.titel,
    required this.besitzer,
    this.besitzerName = '',
    this.geteilt = false,
    this.geaendert,
  });
  final String id;
  final String titel;
  final String besitzer;
  final String besitzerName;
  final bool geteilt;
  final DateTime? geaendert;

  factory TresorBrett.aus(Map m) => TresorBrett(
        id: _s(m['id']),
        titel: _s(m['title']),
        besitzer: _s(m['owner']),
        besitzerName: _s(m['owner_name']),
        geteilt: m['shared'] == true,
        geaendert: DateTime.tryParse(_s(m['updated_at'])),
      );
}

class TresorZettel {
  const TresorZettel({
    required this.id,
    required this.art,
    this.ref = '',
    this.text = '',
    this.x = 40,
    this.y = 40,
  });
  final String id;
  final String art;

  /// Id of the entry or person, or the address of a picture.
  final String ref;
  final String text;
  final double x;
  final double y;

  TresorZettel verschoben(double nx, double ny) =>
      TresorZettel(id: id, art: art, ref: ref, text: text, x: nx, y: ny);

  factory TresorZettel.aus(Map m) => TresorZettel(
        id: _s(m['id']),
        art: tresorZettelArten.containsKey(_s(m['kind']))
            ? _s(m['kind'])
            : 'notiz',
        ref: _s(m['ref']),
        text: _s(m['body']),
        x: _d(m['x'], 40),
        y: _d(m['y'], 40),
      );
}

class TresorFaden {
  const TresorFaden(this.id, this.von, this.zu, [this.text = '']);
  final String id;
  final String von;
  final String zu;
  final String text;

  factory TresorFaden.aus(Map m) => TresorFaden(
      _s(m['id']), _s(m['from_item']), _s(m['to_item']), _s(m['label']));
}

/// Hosts a picture on a pinboard may come from. Anything else could be a
/// tracking address that learns who opened a shared board. The database
/// checks the same list.
const tresorBildHosts = <String>{
  'upload.wikimedia.org',
  'commons.wikimedia.org',
  'weltenbibliothek-web.pages.dev',
};

/// Data nodes of archive.org, such as ia800300.us.archive.org.
final _archivKnoten = RegExp(r'^ia\d+\.us\.archive\.org$');

/// Storage of the project: only its public pictures.
const tresorBildSpeicher =
    'adtviduaftdquvfjpojb.supabase.co/storage/v1/object/public/';

/// Whether a picture address is https and from a trusted place.
bool tresorBildErlaubt(String url) {
  final u = Uri.tryParse(url.trim());
  if (u == null || u.scheme != 'https' || u.host.isEmpty) return false;
  if (u.userInfo.isNotEmpty || u.hasPort) return false;
  final host = u.host.toLowerCase();
  if (tresorBildHosts.contains(host)) return true;
  // web.archive.org replays any foreign page, so it never counts.
  if (host == 'web.archive.org') return false;
  if (host == 'archive.org') {
    return u.path.startsWith('/download/') ||
        u.path.startsWith('/services/img/');
  }
  if (_archivKnoten.hasMatch(host)) return true;
  return '$host${u.path}'.startsWith(tresorBildSpeicher);
}

/// Size of a card on the board.
const tresorZettelBreite = 150.0;
const tresorZettelHoehe = 84.0;

/// Largest place a card may take; the database allows up to 4000.
const tresorBrettGroesse = 2000.0;

/// Keeps a card on the board.
double tresorAufBrett(double v) =>
    v.clamp(0.0, tresorBrettGroesse - tresorZettelBreite).toDouble();

/// Headline of a card: title of the entry, name of the person or the note.
String tresorZettelTitel(TresorZettel z, Map<String, TresorAkte> akten,
    Map<String, TresorPerson> personen) {
  switch (z.art) {
    case 'akte':
      return akten[z.ref]?.titel ?? 'Akte nicht mehr da';
    case 'person':
      return personen[z.ref]?.name ?? 'Person nicht mehr da';
    case 'bild':
      return z.text.isEmpty ? 'Bild' : z.text;
    default:
      return z.text.isEmpty ? 'Leere Notiz' : z.text;
  }
}

/// Free place for a new card: right of the last one, then a new row.
List<double> tresorNeuerPlatz(List<TresorZettel> zettel) {
  if (zettel.isEmpty) return const [40, 40];
  final last = zettel.last;
  var x = last.x + tresorZettelBreite + 30;
  var y = last.y;
  if (x > 700) {
    x = 40;
    y = last.y + tresorZettelHoehe + 40;
  }
  return [tresorAufBrett(x), tresorAufBrett(y)];
}

/// No thread twice between the same two cards and none to itself.
bool tresorFadenErlaubt(List<TresorFaden> faeden, String von, String zu) {
  if (von == zu) return false;
  return !faeden
      .any((f) => (f.von == von && f.zu == zu) || (f.von == zu && f.zu == von));
}

// ── Chat and following ────────────────────────────────────────────────────

class TresorNachricht {
  const TresorNachricht(
      this.id, this.autor, this.autorName, this.text, this.akteId, this.zeit);
  final int id;
  final String autor;
  final String autorName;
  final String text;
  final String? akteId;
  final DateTime? zeit;

  factory TresorNachricht.aus(Map m) => TresorNachricht(
        _d(m['id'], 0).toInt(),
        _s(m['author']),
        _s(m['author_name']).isEmpty ? 'Jemand' : _s(m['author_name']),
        _s(m['body']),
        m['entry_id'] == null ? null : _s(m['entry_id']),
        DateTime.tryParse(_s(m['created_at']))?.toLocal(),
      );
}

const tresorThemaAlles = 'alles';
String tresorThemaWelt(String welt) => 'welt:$welt';
String tresorThemaRubrik(String rubrik) => 'rubrik:$rubrik';

/// Name of a followed topic for the list.
String tresorThemaName(String thema) {
  if (thema == tresorThemaAlles) return 'Der ganze Tresor';
  if (thema.startsWith('welt:')) {
    final w = thema.substring(5);
    return 'Welt ${tresorWelten[w] ?? w}';
  }
  if (thema.startsWith('rubrik:')) return thema.substring(7);
  return thema;
}

// ── Document analysis by the AI ───────────────────────────────────────────

/// The question to the free AI route: the file and what to say about it.
String tresorAnalyseFrage(TresorAkte e, {int grenze = 9000}) {
  final teile = <String>[
    'Titel: ${e.titel}',
    if (e.herkunft.isNotEmpty) 'Herkunft: ${e.herkunft}',
    if (e.zeit.isNotEmpty) 'Zeit: ${e.zeit}',
    if (e.kurz.isNotEmpty) 'Kurz: ${e.kurz}',
    if (e.analyse.isNotEmpty) 'Inhalt: ${e.analyse}',
    if (e.gegen.isNotEmpty) 'Einwände: ${e.gegen}',
    if (e.einordnung.isNotEmpty) 'Einordnung: ${e.einordnung}',
    if (e.auszug.isNotEmpty) 'Auszug im Original: ${e.auszug}',
    if (e.versionen.isNotEmpty)
      'Freigaben: ${e.versionen.map((v) => '${v.datum} ${v.stand}').join(', ')}',
    'Quelle: ${e.url}',
  ];
  var akte = teile.join('\n');
  if (akte.length > grenze) akte = akte.substring(0, grenze);
  return 'Du prüfst eine veröffentlichte Akte für Leser ohne Vorwissen. '
      'Antworte auf Deutsch in einfachen, kurzen Sätzen und nur mit dem, was '
      'die Angaben unten tragen. Erfinde nichts. Nenne keine Namen von Opfern '
      'und nichts über Minderjährige. Gliedere genau so:\n'
      'KERNAUSSAGEN: drei bis fünf Punkte, was wirklich drinsteht.\n'
      'GESCHWÄRZT ODER OFFEN: was fehlt, geschwärzt ist oder ungeklärt bleibt.\n'
      'GEGENBELEGE: was die offizielle Seite dazu sagt.\n\n'
      '$akte';
}

/// The three parts of the answer; without headings all goes to the first.
class TresorAnalyse {
  const TresorAnalyse(this.kern, this.offen, this.gegen);
  final String kern;
  final String offen;
  final String gegen;

  bool get leer => kern.isEmpty && offen.isEmpty && gegen.isEmpty;
}

TresorAnalyse tresorAnalyseTeile(String antwort) {
  final text = antwort.replaceAll('**', '').trim();
  final marken = <String, RegExp>{
    'kern': RegExp(r'KERNAUSSAGEN\s*:?', caseSensitive: false),
    'offen': RegExp(r'GESCHWÄRZT ODER OFFEN\s*:?', caseSensitive: false),
    'gegen': RegExp(r'GEGENBELEGE\s*:?', caseSensitive: false),
  };
  final stellen = <String, Match>{};
  for (final m in marken.entries) {
    final t = m.value.firstMatch(text);
    if (t != null) stellen[m.key] = t;
  }
  if (stellen.isEmpty) return TresorAnalyse(text, '', '');
  final reihe = stellen.entries.toList()
    ..sort((a, b) => a.value.start.compareTo(b.value.start));
  final out = <String, String>{};
  for (var i = 0; i < reihe.length; i++) {
    final ende = i + 1 < reihe.length ? reihe[i + 1].value.start : text.length;
    out[reihe[i].key] = text.substring(reihe[i].value.end, ende).trim();
  }
  final vorne = text.substring(0, reihe.first.value.start).trim();
  final kern = [vorne, out['kern'] ?? ''].where((s) => s.isNotEmpty).join('\n');
  return TresorAnalyse(kern, out['offen'] ?? '', out['gegen'] ?? '');
}
