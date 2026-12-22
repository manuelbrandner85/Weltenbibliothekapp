// The Tresor: released documents, analyses, recordings and archives across
// all four worlds. Rows come from the database (tables tresor_*), which lets
// only the root admin and the people he unlocks read them.
//
// The fields for people, time, place, evidence, versions and transcripts are
// already here so a timeline, a network of people and a map can use them.

import 'tresor_interaktiv.dart' show tresorBildErlaubt;

/// What one entry is.
const tresorArten = <String, String>{
  'dokument': 'Dokumente',
  'analyse': 'Analysen',
  'video': 'Videos',
  'ton': 'Ton',
  'bild': 'Bilder',
  'nachricht': 'Nachrichten',
  'buch': 'Bücher',
  'archiv': 'Archive',
};

/// Singular name of a kind for the line under a title.
const tresorArtEinzeln = <String, String>{
  'dokument': 'Dokument',
  'analyse': 'Analyse',
  'video': 'Video',
  'ton': 'Tonaufnahme',
  'bild': 'Bilder',
  'nachricht': 'Nachrichten',
  'buch': 'Buch',
  'archiv': 'Archiv',
};

const tresorWelten = <String, String>{
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};

/// How well an entry is backed.
const tresorBelege = <String, String>{
  'belegt': 'Akten liegen vor',
  'umstritten': 'Mehrere Versionen',
  'widerlegt': 'Offiziell bestritten',
  'faelschung': 'Nachgewiesene Fälschung',
};

/// Papers that are proven forgeries. They are always named as such.
const tresorFaelschungen = <String>{
  'protokolle-original',
  'majestic-12',
  'hitler-tagebuecher',
  'vinland',
};

const tresorSprachen = <String, String>{
  'en': 'Englisch',
  'de': 'Deutsch',
  'fr': 'Französisch',
  'it': 'Italienisch',
  'la': 'Latein',
  'he': 'Hebräisch',
  'ru': 'Russisch',
  'es': 'Spanisch',
  'cs': 'Tschechisch',
  'pl': 'Polnisch',
  'sv': 'Schwedisch',
  'zh': 'Chinesisch',
  'ug': 'Uigurisch',
};

// Short, frequent words that tell German lines from English ones.
const _deutscheWoerter = <String>{
  'der',
  'die',
  'das',
  'und',
  'ist',
  'nicht',
  'ich',
  'wir',
  'sie',
  'ein',
  'eine',
  'mit',
  'von',
  'zu',
  'den',
  'dem',
  'des',
  'auf',
  'für',
  'auch',
  'sich',
  'es',
  'im',
  'wie',
  'aber',
  'haben',
  'hat',
  'wird',
  'sind',
  'noch',
};
const _englischeWoerter = <String>{
  'the',
  'and',
  'is',
  'not',
  'we',
  'they',
  'you',
  'of',
  'to',
  'that',
  'with',
  'for',
  'this',
  'are',
  'was',
  'have',
  'has',
  'will',
  'it',
  'be',
  'on',
  'at',
  'from',
  'our',
  'what',
  'which',
  'were',
  'been',
  'he',
  'she',
};

/// The note on a transcript says its lines were put into German.
bool tresorHinweisDeutsch(String hinweis) => RegExp(
        r'ins deutsche|auf deutsch|deutsche (übersetzung|kurzfassung|fassung)'
        r'|übersetzt|übertragen',
        caseSensitive: false)
    .hasMatch(hinweis);

/// Language code of the words in the transcript lines ([TresorAbschnitt.text]),
/// which is not always the language spoken on the tape: many transcripts
/// were put into German. Counts frequent German and English words first and
/// falls back to the note ([hinweis]) and then to [gesprochen].
String tresorAbschriftSprache(List<TresorAbschnitt> teile,
    {required String gesprochen, String hinweis = ''}) {
  var de = 0;
  var en = 0;
  for (final t in teile) {
    for (final w in t.text.toLowerCase().split(RegExp(r'[^a-zäöüß]+'))) {
      if (_deutscheWoerter.contains(w)) de++;
      if (_englischeWoerter.contains(w)) en++;
    }
  }
  if (de >= 2 && de > en * 2) return 'de';
  if (en >= 2 && en > de * 2) return 'en';
  // Lines with their own German translation keep the original in the text.
  final eigeneUebersetzung = teile.any((t) => t.deutsch.isNotEmpty);
  if (!eigeneUebersetzung && tresorHinweisDeutsch(hinweis)) return 'de';
  return gesprochen;
}

/// German name of a language code, the code itself when it is unknown.
String tresorSprachName(String code) => tresorSprachen[code] ?? code;

/// Line above a transcript naming the language its lines are written in,
/// for example "Abschrift auf Deutsch, aus dem Englischen übertragen".
String tresorAbschriftZeile(String abschrift, String gesprochen) {
  final name = tresorSprachName(abschrift);
  if (abschrift.isEmpty) return 'Abschrift der Aufnahme';
  if (gesprochen.isEmpty || gesprochen == abschrift) {
    return 'Abschrift auf $name';
  }
  final von = tresorSprachen[gesprochen];
  final herkunft = von == null
      ? 'aus der Sprache der Aufnahme übertragen'
      : 'aus dem ${von == 'Latein' ? 'Lateinischen' : '${von}en'} übertragen';
  return 'Abschrift auf $name, $herkunft';
}

String _s(Object? v) => v == null ? '' : '$v';

double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse(_s(v));

DateTime? _datum(Object? v) => v == null ? null : DateTime.tryParse('$v');

List<Map> _liste(Object? v) => v is List ? v.whereType<Map>().toList() : [];

/// A further source of an entry.
class TresorQuelle {
  const TresorQuelle(this.titel, this.url);
  final String titel;
  final String url;

  static List<TresorQuelle> ausListe(Object? v) => [
        for (final m in _liste(v))
          if (_s(m['url']).startsWith('https://'))
            TresorQuelle(_s(m['titel']), _s(m['url'])),
      ];
}

/// The same document in another release, for comparing blackened parts.
class TresorVersion {
  const TresorVersion(this.titel, this.url, this.datum,
      [this.stand = '', this.bild = '']);
  final String titel;
  final String url;

  /// Year or date of the release.
  final String datum;

  /// How much is blackened, for example "teilweise geschwärzt".
  final String stand;

  /// Picture of the same page in this release, for the slider; empty when
  /// there is none.
  final String bild;

  bool get hatBild => bild.startsWith('https://');

  static List<TresorVersion> ausListe(Object? v) => [
        for (final m in _liste(v))
          if (_s(m['url']).startsWith('https://'))
            TresorVersion(_s(m['titel']), _s(m['url']), _s(m['datum']),
                _s(m['stand']), _s(m['bild'])),
      ];
}

/// One piece of a recording's transcript.
class TresorAbschnitt {
  const TresorAbschnitt(this.sekunde, this.text, [this.deutsch = '']);
  final double sekunde;

  /// The words as spoken.
  final String text;

  /// German translation, empty when there is none.
  final String deutsch;

  /// German where there is one, unless the original is asked for.
  String anzeige({bool original = false}) =>
      original || deutsch.isEmpty ? text : deutsch;

  static List<TresorAbschnitt> ausListe(Object? v) => [
        for (final m in _liste(v))
          TresorAbschnitt(_d(m['t']) ?? 0, _s(m['text']), _s(m['de'])),
      ];
}

/// A person or organisation that appears in an entry.
class TresorPerson {
  const TresorPerson({
    required this.id,
    required this.name,
    this.art = 'person',
    this.rolle = '',
    this.kurz = '',
    this.rolleHier = '',
  });

  final String id;
  final String name;

  /// person or organisation.
  final String art;

  /// Public role, for example "Direktor der CIA".
  final String rolle;
  final String kurz;

  /// Role in the entry it was read with, for example "Angeklagter".
  final String rolleHier;

  factory TresorPerson.aus(Map m, {String rolleHier = ''}) => TresorPerson(
        id: _s(m['id']),
        name: _s(m['name']),
        art: _s(m['kind']).isEmpty ? 'person' : _s(m['kind']),
        rolle: _s(m['role']),
        kurz: _s(m['summary']),
        rolleHier: rolleHier,
      );
}

/// A link between two people, always with a proof.
class TresorVerbindung {
  const TresorVerbindung(
      this.von, this.zu, this.art, this.beleg, this.belegUrl);
  final String von;
  final String zu;
  final String art;
  final String beleg;
  final String belegUrl;

  factory TresorVerbindung.aus(Map m) => TresorVerbindung(_s(m['from_id']),
      _s(m['to_id']), _s(m['kind']), _s(m['evidence']), _s(m['evidence_url']));
}

class TresorAkte {
  const TresorAkte({
    required this.id,
    required this.welt,
    required this.rubrik,
    required this.art,
    required this.titel,
    required this.url,
    this.kurz = '',
    this.analyse = '',
    this.gegen = '',
    this.einordnung = '',
    this.auszug = '',
    this.sprache = 'en',
    this.herkunft = '',
    this.von,
    this.bis,
    this.zeit = '',
    this.ortName,
    this.lat,
    this.lng,
    this.beleg = 'belegt',
    this.quellen = const [],
    this.versionen = const [],
    this.transkript = const [],
    this.personen = const [],
    this.sortierung = 0,
    this.medienUrl,
    this.bildUrl = '',
    this.bildQuelle = '',
    this.geschichte = '',
    this.abschriftHinweis = '',
  });

  final String id;
  final String welt;
  final String rubrik;
  final String art;
  final String titel;
  final String url;
  final String kurz;
  final String analyse;

  /// Counter-evidence and doubts.
  final String gegen;

  /// Framing that must stand above the text, for example "proven forgery".
  final String einordnung;

  /// A short passage of the original in its own language.
  final String auszug;
  final String sprache;
  final String herkunft;
  final DateTime? von;
  final DateTime? bis;
  final String zeit;
  final String? ortName;
  final double? lat;
  final double? lng;
  final String beleg;
  final List<TresorQuelle> quellen;
  final List<TresorVersion> versionen;
  final List<TresorAbschnitt> transkript;
  final List<TresorPerson> personen;
  final int sortierung;

  /// Direct address of the recording, for playing it with the transcript.
  final String? medienUrl;

  /// A real photo with its credit; empty when there is none.
  final String bildUrl;
  final String bildQuelle;

  /// The whole story in German, long.
  final String geschichte;

  /// How the transcript was made, for example "ins Deutsche übertragen".
  final String abschriftHinweis;

  /// Language code of the words in [transkript].
  String get abschriftSprache => tresorAbschriftSprache(transkript,
      gesprochen: sprache, hinweis: abschriftHinweis);

  /// A photo shows only from a trusted place and with its credit.
  bool get hatBild =>
      bildQuelle.trim().isNotEmpty && tresorBildErlaubt(bildUrl);

  bool get hatOrt => lat != null && lng != null;

  /// True when the original is not German, so a translation helps.
  bool get fremdsprachig => sprache.isNotEmpty && sprache != 'de';

  bool get istPdf =>
      Uri.tryParse(url)?.path.toLowerCase().endsWith('.pdf') ?? false;

  /// Line under the title: kind, time and how well it is backed.
  String get kopfzeile => [
        tresorArtEinzeln[art] ?? art,
        if (zeit.isNotEmpty) zeit,
        if (beleg != 'belegt') tresorBelege[beleg] ?? beleg,
      ].join(' · ');

  factory TresorAkte.aus(Map m) {
    final leute = <TresorPerson>[];
    for (final r in _liste(m['tresor_entry_people'])) {
      final p = r['tresor_people'];
      if (p is Map) leute.add(TresorPerson.aus(p, rolleHier: _s(r['role'])));
    }
    final beleg = _s(m['evidence']);
    return TresorAkte(
      id: _s(m['id']),
      welt: _s(m['world']),
      rubrik: _s(m['section']),
      art: _s(m['kind']),
      titel: _s(m['title']),
      url: _s(m['url']),
      kurz: _s(m['summary']),
      analyse: _s(m['analysis']),
      gegen: _s(m['counter']),
      einordnung: _s(m['framing']),
      auszug: _s(m['excerpt']),
      sprache: _s(m['lang']).isEmpty ? 'en' : _s(m['lang']),
      herkunft: _s(m['origin']),
      von: _datum(m['date_from']),
      bis: _datum(m['date_to']),
      zeit: _s(m['date_text']),
      ortName: m['place_name'] == null ? null : _s(m['place_name']),
      lat: _d(m['place_lat']),
      lng: _d(m['place_lng']),
      beleg: tresorFaelschungen.contains(m['id'])
          ? 'faelschung'
          : tresorBelege.containsKey(beleg)
              ? beleg
              : 'belegt',
      quellen: TresorQuelle.ausListe(m['sources']),
      versionen: TresorVersion.ausListe(m['versions']),
      transkript: TresorAbschnitt.ausListe(m['transcript']),
      personen: leute,
      sortierung: (m['sort'] as num?)?.toInt() ?? 0,
      medienUrl:
          _s(m['media_url']).startsWith('https://') ? _s(m['media_url']) : null,
      bildUrl: _s(m['image_url']),
      bildQuelle: _s(m['image_credit']),
      geschichte: _s(m['story']),
      abschriftHinweis: _s(m['transcript_note']),
    );
  }
}

/// What the server says about the person asking.
class TresorStatus {
  const TresorStatus(
      {this.darf = false,
      this.root = false,
      this.ich = '',
      this.anfrage = '',
      this.fehler = false});
  final bool darf;
  final bool root;

  /// Request of the person: '' (may ask), 'offen' or 'nein'.
  final String anfrage;

  /// The server did not answer, so nothing is known.
  final bool fehler;

  /// Profile id of the person asking, empty without access.
  final String ich;

  static const zu = TresorStatus();

  factory TresorStatus.aus(Object? v) {
    if (v is! Map) return zu;
    final root = v['root'] == true;
    return TresorStatus(
        darf: root || v['allowed'] == true,
        root: root,
        ich: v['me'] == null ? '' : '${v['me']}',
        anfrage: v['request'] == null ? '' : '${v['request']}');
  }
}

/// Entries of one world and one kind; null means all.
List<TresorAkte> tresorFiltern(List<TresorAkte> alle,
        {String? welt, String? art}) =>
    [
      for (final e in alle)
        if ((welt == null || e.welt == welt) && (art == null || e.art == art))
          e,
    ]..sort((a, b) => a.sortierung.compareTo(b.sortierung));

/// Kinds that occur, in the fixed order of [tresorArten].
List<String> tresorArtenIn(List<TresorAkte> eintraege) {
  final da = {for (final e in eintraege) e.art};
  return [
    for (final a in tresorArten.keys)
      if (da.contains(a)) a,
  ];
}

/// One section of a world with its entries.
class TresorGruppe {
  const TresorGruppe(this.welt, this.rubrik, this.eintraege);
  final String welt;
  final String rubrik;
  final List<TresorAkte> eintraege;
}

/// Sections in the order of the worlds, then of their first entry.
List<TresorGruppe> tresorGruppen(List<TresorAkte> eintraege) {
  final reihe = tresorWelten.keys.toList();
  final gruppen = <String, List<TresorAkte>>{};
  for (final e in eintraege) {
    gruppen.putIfAbsent('${e.welt}|${e.rubrik}', () => []).add(e);
  }
  final liste = [
    for (final g in gruppen.entries)
      TresorGruppe(g.value.first.welt, g.value.first.rubrik, g.value),
  ];
  int platz(String w) {
    final i = reihe.indexOf(w);
    return i < 0 ? reihe.length : i;
  }

  liste.sort((a, b) {
    final w = platz(a.welt).compareTo(platz(b.welt));
    if (w != 0) return w;
    return a.eintraege.first.sortierung.compareTo(b.eintraege.first.sortierung);
  });
  return liste;
}

/// Address of a web page translated into German by Google, for pages whose
/// original is in another language. PDF files cannot go this way.
String? tresorSeiteUebersetzt(TresorAkte e) {
  if (!e.fremdsprachig || e.istPdf) return null;
  final u = Uri.tryParse(e.url);
  if (u == null || u.scheme != 'https') return null;
  return Uri.https('translate.google.com', '/translate',
      {'sl': e.sprache, 'tl': 'de', 'u': e.url}).toString();
}
