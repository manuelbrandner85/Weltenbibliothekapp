// Völker der Erde – Welt Ursprung, Bereich „Lebendiger Planet“.
//
// Kuratierter Grundstock: 43 indigene Völker aller Kontinente. Er bleibt
// sichtbar, wenn der Live-Abruf (Glottolog · Wikipedia über den Worker)
// nicht klappt.
//
// Herkunft der Angaben (Stand 12.12.2026):
// - Glottocode, Sprachfamilie, Koordinate (Sprachschwerpunkt) und
//   Gefährdung (AES = Agglomerated Endangerment Status) je Hauptsprache
//   von glottolog.org abgerufen und geprüft.
// - Sprecherzahlen nur mit Jahr: Wikidata (P1098 mit Zeitpunkt) bzw.
//   Infobox der englischen Wikipedia (Volkszählungen); sonst „unbekannt“.
// - Wörter und Grüße nur, wenn im englischen Wiktionary mit eigener
//   Sprachangabe belegt; im Zweifel weggelassen.
// - Wikipedia-Titel: Artikel der deutschen Wikipedia, Existenz geprüft.
//
// Reines Dart ohne Flutter, damit die Daten in Unit-Tests prüfbar sind.

/// Kontinent für Filter und Karte.
enum VolkKontinent {
  europa('Europa'),
  asien('Asien'),
  afrika('Afrika'),
  ozeanien('Australien und Ozeanien'),
  nordamerika('Nord- und Mittelamerika'),
  suedamerika('Südamerika');

  const VolkKontinent(this.label);
  final String label;
}

/// Gefährdung der Hauptsprache nach Glottolog (AES-Skala).
enum VolkGefaehrdung {
  nichtBedroht('nicht bedroht', 'not endangered'),
  bedroht('bedroht', 'threatened'),
  starkBedroht('stark bedroht', 'shifting'),
  moribund('moribund', 'moribund'),
  fastErloschen('fast erloschen', 'nearly extinct'),
  erloschen('als Erstsprache erloschen', 'extinct');

  const VolkGefaehrdung(this.label, this.aes);

  /// Deutsche Bezeichnung in der App.
  final String label;

  /// Originalstufe bei Glottolog.
  final String aes;

  /// Kurze Erklärung der Stufe.
  String get erklaerung {
    switch (this) {
      case VolkGefaehrdung.nichtBedroht:
        return 'Wird in allen Generationen gesprochen und weitergegeben.';
      case VolkGefaehrdung.bedroht:
        return 'Noch weitergegeben, aber Sprecherzahl oder Gebrauch nehmen ab.';
      case VolkGefaehrdung.starkBedroht:
        return 'Viele Kinder lernen die Sprache nicht mehr als Erstsprache.';
      case VolkGefaehrdung.moribund:
        return 'Fast nur noch Ältere sprechen sie fließend.';
      case VolkGefaehrdung.fastErloschen:
        return 'Nur noch sehr wenige, meist hochbetagte Sprecher.';
      case VolkGefaehrdung.erloschen:
        return 'Keine Erstsprecher mehr; Wiederbelebung durch Lernende möglich.';
    }
  }
}

/// Ein belegtes Wort mit Bedeutung und Aussprachehilfe.
class VolkWort {
  const VolkWort(this.wort, this.bedeutung, this.aussprache);

  /// Schreibung in der Sprache (ggf. mit Umschrift in Klammern).
  final String wort;

  /// Bedeutung auf Deutsch.
  final String bedeutung;

  /// Ungefähre Aussprache für deutschsprachige Leser.
  final String aussprache;
}

/// Ein indigenes Volk mit seiner Hauptsprache.
class Volk {
  const Volk({
    required this.id,
    required this.name,
    required this.eigenbezeichnung,
    required this.region,
    required this.laender,
    required this.kontinent,
    required this.sprache,
    required this.sprachfamilie,
    required this.sprecher,
    required this.gefaehrdung,
    required this.lebensweise,
    required this.lat,
    required this.lon,
    required this.glottocode,
    required this.wikiTitel,
    required this.weltbild,
    required this.naturwissen,
    required this.quellen,
    this.gruss,
    this.woerter = const [],
    this.wortHinweis = '',
    this.bild,
  });

  final String id;
  final String name;
  final String eigenbezeichnung;
  final String region;
  final String laender;
  final VolkKontinent kontinent;

  /// Hauptsprache (deutsch), wie sie bei Glottolog geführt wird.
  final String sprache;
  final String sprachfamilie;

  /// Ungefähre Sprecherzahl mit Jahr der Angabe oder „unbekannt“.
  final String sprecher;
  final VolkGefaehrdung gefaehrdung;
  final String lebensweise;

  /// Siedlungs- bzw. Sprachschwerpunkt (Glottolog).
  final double lat;
  final double lon;

  /// Glottocode der Hauptsprache; leer = kein Live-Abruf.
  final String glottocode;

  /// Titel des Artikels in der deutschen Wikipedia; leer = keiner.
  final String wikiTitel;

  final String weltbild;
  final String naturwissen;

  /// Kurzer Herkunftshinweis der kuratierten Angaben.
  final String quellen;

  final VolkWort? gruss;
  final List<VolkWort> woerter;

  /// Hinweis zur Sprachform der Wörter (z. B. Varietät).
  final String wortHinweis;

  /// Fixed Commons picture where the title picture of the article is a map,
  /// a flag, missing or not fitting.
  final String? bild;

  String get glottologUrl => glottocode.isEmpty
      ? ''
      : 'https://glottolog.org/resource/languoid/id/$glottocode';

  String get wikiUrl => wikiTitel.isEmpty
      ? ''
      : 'https://de.wikipedia.org/wiki/${Uri.encodeComponent(wikiTitel.replaceAll(' ', '_'))}';

  /// Alle Texte, in denen die Suche sucht (klein geschrieben).
  String get suchText => [
        name,
        eigenbezeichnung,
        region,
        laender,
        sprache,
        sprachfamilie,
        kontinent.label,
      ].join(' ').toLowerCase();
}

/// Prüft das Glottocode-Format (vier Kleinbuchstaben, vier Ziffern).
final RegExp kGlottocodeMuster = RegExp(r'^[a-z]{4}\d{4}$');

bool istGlottocode(String code) => kGlottocodeMuster.hasMatch(code);

/// Filtert nach Suchtext, Kontinent und Gefährdung (null = alle).
List<Volk> voelkerFiltern(
  List<Volk> alle, {
  String suche = '',
  VolkKontinent? kontinent,
  VolkGefaehrdung? gefaehrdung,
}) {
  final q = suche.trim().toLowerCase();
  return alle
      .where((v) =>
          (kontinent == null || v.kontinent == kontinent) &&
          (gefaehrdung == null || v.gefaehrdung == gefaehrdung) &&
          (q.isEmpty || v.suchText.contains(q)))
      .toList();
}

/// Live-Daten aus /api/planet/language (Glottolog · Wikipedia).
class SprachLive {
  const SprachLive({
    required this.glottocode,
    required this.name,
    required this.family,
    required this.classification,
    required this.endangerment,
    required this.macroarea,
    required this.glottologUrl,
    required this.summary,
    required this.wikiUrl,
    required this.source,
    required this.sourceUrl,
    this.lat,
    this.lon,
    this.error = '',
  });

  final String glottocode;
  final String name;
  final String family;
  final List<String> classification;
  final double? lat;
  final double? lon;
  final String endangerment;
  final String macroarea;
  final String glottologUrl;
  final String summary;
  final String wikiUrl;
  final String source;
  final String sourceUrl;

  /// Fehlermeldung des Servers (deutsch), sonst leer.
  final String error;

  /// true, wenn weder Glottolog- noch Wikipedia-Inhalt geliefert wurde.
  bool get leer =>
      name.isEmpty &&
      family.isEmpty &&
      classification.isEmpty &&
      endangerment.isEmpty &&
      summary.isEmpty;

  static String _s(Object? v) => v == null ? '' : v.toString().trim();

  static double? _d(Object? v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  factory SprachLive.fromJson(Map<String, dynamic> j) {
    final raw = j['classification'];
    final kette = raw is List
        ? raw
            .map((e) => e is Map ? _s(e['name']) : _s(e))
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];
    return SprachLive(
      glottocode: _s(j['glottocode']),
      name: _s(j['name']),
      family: _s(j['family']),
      classification: kette,
      lat: _d(j['lat']),
      lon: _d(j['lon']),
      endangerment: _s(j['endangerment']),
      macroarea: _s(j['macroarea']),
      glottologUrl: _s(j['glottologUrl']),
      summary: _s(j['summary']),
      wikiUrl: _s(j['wikiUrl']),
      source: _s(j['source']),
      sourceUrl: _s(j['sourceUrl']),
      error: _s(j['error']),
    );
  }
}

/// Nur echte Web-Links (https/http) werden geöffnet.
bool volkIstWebLink(String url) {
  final u = Uri.tryParse(url);
  return u != null &&
      (u.scheme == 'https' || u.scheme == 'http') &&
      u.host.isNotEmpty;
}

const String _qGlotWiki =
    'Glottolog (Code, Familie, Gefährdung), Wikipedia (de/en)';
const String _qWikt = 'Wörter: Wiktionary (en)';

/// Der kuratierte Grundstock.
const List<Volk> kVoelker = [
  // ── Europa ────────────────────────────────────────────────────────────
  Volk(
    id: 'samen',
    name: 'Samen',
    eigenbezeichnung: 'Sámit; ihr Land heißt Sápmi',
    region: 'Sápmi – Norden Skandinaviens und Kola-Halbinsel',
    laender: 'Norwegen, Schweden, Finnland, Russland',
    kontinent: VolkKontinent.europa,
    sprache: 'Nordsamisch',
    sprachfamilie: 'Uralisch (Samisch)',
    sprecher: 'ca. 20.000 (2013)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Früher Rentierzucht, Fischfang und Jagd; heute leben die meisten '
        'Samen in Städten, ein Teil betreibt weiter Rentierwirtschaft.',
    lat: 68.73,
    lon: 22.11,
    glottocode: 'nort2671',
    wikiTitel: 'Samen (Volk)',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/87/Saami_Family_1900.jpg/960px-Saami_Family_1900.jpg',
    weltbild: 'Die traditionelle samische Religion sah Landschaft, Tiere und '
        'Wetter als beseelt; besondere Felsen und Berge (sieidi) waren '
        'Opferstätten. Der Gesang Joik gilt als Weg, einen Menschen, ein Tier '
        'oder einen Ort zu vergegenwärtigen, statt ihn nur zu beschreiben.',
    naturwissen:
        'Die Sprachen kennen einen feinen Wortschatz für Schnee, Eis und '
        'Rentiere nach Alter, Farbe und Verhalten. Norwegen, Schweden und '
        'Finnland haben samische Parlamente.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    gruss: VolkWort('Bures', 'Hallo (allgemeiner Gruß)', 'BU-res'),
    woerter: [
      VolkWort('čáhci', 'Wasser', 'TSCHAACH-tsi'),
      VolkWort('beaivváš', 'Sonne', 'BEAIW-wasch'),
      VolkWort('eana', 'Land, Erde', 'EA-na'),
      VolkWort('olmmoš', 'Mensch', 'OLM-mosch'),
      VolkWort('giitu', 'danke', 'GII-tu'),
    ],
  ),

  // ── Asien ─────────────────────────────────────────────────────────────
  Volk(
    id: 'nenzen',
    name: 'Nenzen',
    eigenbezeichnung: 'Nenec’ („Mensch“)',
    region: 'Tundra zwischen Kola-Halbinsel und Taimyr, v. a. Jamal',
    laender: 'Russland',
    kontinent: VolkKontinent.asien,
    sprache: 'Tundra-Nenzisch',
    sprachfamilie: 'Uralisch (Samojedisch)',
    sprecher: 'ca. 38.000 (Volkszählung 2020, alle Nenzischen Sprachen)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise: 'Viele Familien ziehen mit großen Rentierherden jährlich über '
        'hunderte Kilometer zwischen Sommer- und Winterweiden; sie wohnen '
        'in Stangenzelten (Tschum).',
    lat: 66.18,
    lon: 71.02,
    glottocode: 'nene1249',
    wikiTitel: 'Nenzen',
    weltbild:
        'Die überlieferte Religion kennt einen Himmelsgott (Num) und viele '
        'Geister von Orten, Tieren und Gewässern. Heilige Plätze in der Tundra '
        'werden bis heute aufgesucht und geachtet.',
    naturwissen:
        'Die Wanderrouten richten sich nach Schnee, Flechtenweiden und dem '
        'Zustand von Flüssen und Eis – ein über Generationen weitergegebenes '
        'Wissen.',
    quellen: _qGlotWiki,
  ),
  Volk(
    id: 'ewenken',
    name: 'Ewenken',
    eigenbezeichnung: 'Ewenki',
    region: 'Ostsibirische Taiga bis Amur und Nordchina',
    laender: 'Russland, China, Mongolei',
    kontinent: VolkKontinent.asien,
    sprache: 'Ewenkisch',
    sprachfamilie: 'Tungusisch',
    sprecher: 'ca. 15.800 (2010)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Traditionell Jäger, Fischer und Rentierhalter in kleinen, weit '
        'verstreuten Gruppen der Taiga; Rentiere dienten vor allem als Reit- '
        'und Lasttiere.',
    lat: 61.97,
    lon: 94.69,
    glottocode: 'even1259',
    wikiTitel: 'Ewenken',
    weltbild:
        'Das Wort „Schamane“ stammt aus dem Ewenkischen (šaman). Schamanen '
        'vermittelten nach der Überlieferung zwischen den Menschen und der '
        'Welt der Geister.',
    naturwissen:
        'Jagd und Wanderung folgen den Jahreszeiten der Taiga; Ortsnamen und '
        'Spuren werden als Wegweiser über weite Strecken genutzt.',
    quellen: '$_qGlotWiki, Wikidata, Wiktionary (en)',
    woerter: [
      VolkWort('бэе', 'Mensch', 'BÖ-jö'),
      VolkWort('дылача', 'Sonne', 'DI-la-tscha'),
      VolkWort('бега', 'Mond, Monat', 'BE-ga'),
      VolkWort('бира', 'Fluss', 'BI-ra'),
    ],
  ),
  Volk(
    id: 'tschuktschen',
    name: 'Tschuktschen',
    eigenbezeichnung: 'Luorawetlan („wahre Menschen“)',
    region: 'Tschukotka, äußerster Nordosten Sibiriens',
    laender: 'Russland',
    kontinent: VolkKontinent.asien,
    sprache: 'Tschuktschisch',
    sprachfamilie: 'Tschuktscho-Kamtschadalisch',
    sprecher: 'ca. 2.600 (Volkszählung 2020)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Zwei traditionelle Lebensformen: Rentierzüchter im Inland und '
        'Meeressäuger-Jäger (Walross, Robbe, Wal) an der Küste, die '
        'miteinander tauschten.',
    lat: 68.64,
    lon: 170.05,
    glottocode: 'chuk1273',
    wikiTitel: 'Tschuktschen',
    weltbild: 'Die Überlieferung kennt viele Wesen in Himmel, Meer und Tundra, '
        'denen Opfer und Rituale galten, etwa beim Schlachten von Rentieren '
        'oder zu Beginn der Jagdsaison.',
    naturwissen:
        'Küstenjäger lesen Eisformen, Strömungen und Wetter, um sicher aufs '
        'Meer zu fahren; der Walfang ist bis heute für die Versorgung wichtig.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
    woerter: [
      VolkWort('ыннэн', 'eins', 'YN-nen'),
      VolkWort('утуут', 'Baum', 'u-TUUT'),
      VolkWort('чайпат', 'Tee, aus dem Russischen übernommen', 'TSCHAI-pat'),
    ],
  ),
  Volk(
    id: 'niwchen',
    name: 'Niwchen',
    eigenbezeichnung: 'Niwch (Mehrzahl Niwchgu)',
    region: 'Amur-Mündung und Nord-Sachalin',
    laender: 'Russland',
    kontinent: VolkKontinent.asien,
    sprache: 'Amur-Niwchisch',
    sprachfamilie: 'Niwchisch (isoliert, keine nachgewiesene Verwandtschaft)',
    sprecher: 'ca. 200 (2010)',
    gefaehrdung: VolkGefaehrdung.moribund,
    lebensweise:
        'Traditionell Fischer (vor allem Lachs), Robbenjäger und Hundezüchter '
        'mit festen Sommer- und Wintersiedlungen.',
    lat: 52.59,
    lon: 140.68,
    glottocode: 'gily1242',
    wikiTitel: 'Niwchen',
    weltbild: 'Der Bär hatte eine besondere Stellung: Beim Bärenfest wurde ein '
        'Bär rituell geehrt und als Bote zu den Herren der Berge und Wälder '
        'zurückgeschickt.',
    naturwissen:
        'Das Jahr richtete sich nach den Wanderungen der Lachse; Fisch wurde '
        'getrocknet und als Vorrat für Menschen und Schlittenhunde gelagert.',
    quellen: '$_qGlotWiki, Wikidata',
  ),
  Volk(
    id: 'ainu',
    name: 'Ainu',
    eigenbezeichnung: 'Aynu („Mensch“)',
    region: 'Hokkaidō; früher auch Sachalin und Kurilen',
    laender: 'Japan (früher auch Russland)',
    kontinent: VolkKontinent.asien,
    sprache: 'Hokkaidō-Ainu',
    sprachfamilie: 'Ainu (isolierte Sprachfamilie)',
    sprecher: 'ca. 10 Erstsprecher (2007); heute Lernende',
    gefaehrdung: VolkGefaehrdung.erloschen,
    lebensweise:
        'Traditionell Jagd, Fischfang und Sammeln; heute leben die Ainu '
        'überwiegend wie die übrige japanische Bevölkerung. Japan erkennt sie '
        'seit 2019 gesetzlich als indigenes Volk an.',
    lat: 43.63,
    lon: 142.46,
    glottocode: 'ainu1240',
    wikiTitel: 'Ainu',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/61/AinuSan.jpg/960px-AinuSan.jpg',
    weltbild: 'Kamuy sind Wesen, die in Tieren, Pflanzen, Feuer und Werkzeugen '
        'wohnen und den Menschen Gaben bringen. Beim Iyomante wird der Geist '
        'eines Bären mit Dank in seine Welt zurückgeschickt.',
    naturwissen:
        'Die mündliche Überlieferung (Yukar, Kamuy-Yukar) bewahrt Wissen über '
        'Tiere, Jahreszeiten und Lebensräume Hokkaidōs.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    gruss: VolkWort('irankarapte', 'Hallo, Guten Tag', 'i-ran-ka-RAP-te'),
    woerter: [
      VolkWort('wakka', 'Wasser', 'WAK-ka'),
      VolkWort('mosir', 'Land, Welt', 'MO-schir'),
      VolkWort('aynu', 'Mensch', 'AI-nu'),
    ],
  ),
  Volk(
    id: 'santal',
    name: 'Santal',
    eigenbezeichnung: 'Hoṛ (Mensch)',
    region: 'Jharkhand, Westbengalen, Odisha und angrenzende Gebiete',
    laender: 'Indien, Bangladesch, Nepal',
    kontinent: VolkKontinent.asien,
    sprache: 'Santali',
    sprachfamilie: 'Austroasiatisch (Munda)',
    sprecher: 'ca. 7,6 Mio. (Volkszählungen 2011)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Überwiegend Kleinbauern und Landarbeiter in Dörfern mit eigener '
        'Selbstverwaltung; eine der größten Adivasi-Gemeinschaften Indiens.',
    lat: 25.03,
    lon: 87.82,
    glottocode: 'sant1410',
    wikiTitel: 'Santal (Volk)',
    weltbild:
        'Im Mittelpunkt steht Marang Buru, eine Gottheit, die mit einem Berg '
        'verbunden ist; heilige Haine (jaher) am Dorfrand sind Orte der '
        'Verehrung. Feste wie Sohrae folgen dem bäuerlichen Jahr.',
    naturwissen:
        'Santali hat seit dem 20. Jahrhundert eine eigene Schrift, Ol Chiki, '
        'und ist seit 2003 eine anerkannte Amtssprache Indiens.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
    woerter: [
      VolkWort('seta', 'Hund', 'SE-ta'),
      VolkWort('sim', 'Huhn', 'SIM'),
      VolkWort('hako', 'Fisch', 'HA-ko'),
      VolkWort('dare', 'Baum', 'DA-re'),
      VolkWort('daka', 'gekochter Reis', 'DA-ka'),
    ],
  ),
  Volk(
    id: 'sentinelesen',
    name: 'Sentinelesen',
    eigenbezeichnung: 'unbekannt',
    region: 'North Sentinel Island, Andamanen',
    laender: 'Indien',
    kontinent: VolkKontinent.asien,
    sprache: 'Sentinelesisch',
    sprachfamilie: 'unklassifiziert (keine Sprachaufnahmen)',
    sprecher: 'unbekannt',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Jäger, Sammler und Fischer, die jeden Kontakt ablehnen. Indien '
        'verbietet das Betreten der Insel, auch zum Schutz vor Krankheiten, '
        'gegen die sie keine Abwehrkräfte haben.',
    lat: 11.55,
    lon: 92.25,
    glottocode: 'sent1241',
    wikiTitel: 'Sentinelesen',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0a/North-Sentinel-Island-Sentinel-2A.png/960px-North-Sentinel-Island-Sentinel-2A.png',
    weltbild:
        'Über ihre Vorstellungen ist nichts Gesichertes bekannt. Alles, was '
        'man weiß, stammt aus Beobachtungen aus der Ferne.',
    naturwissen:
        'Sie leben seit sehr langer Zeit eigenständig von Wald, Riff und '
        'Meer der Insel und überstanden den Tsunami von 2004.',
    quellen: _qGlotWiki,
  ),
  Volk(
    id: 'jarawa',
    name: 'Jarawa',
    eigenbezeichnung: 'Ang (andere Quellen: Ya-eng-nga)',
    region: 'Westküste von Süd- und Mittel-Andaman',
    laender: 'Indien',
    kontinent: VolkKontinent.asien,
    sprache: 'Jarawa',
    sprachfamilie: 'Ongan (Jarawa-Onge)',
    sprecher: 'unbekannt',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Jäger, Sammler und Fischer im Regenwald eines Schutzgebiets; seit '
        'Ende der 1990er Jahre gibt es freiwillige Kontakte nach außen.',
    lat: 11.61,
    lon: 92.66,
    glottocode: 'jara1245',
    wikiTitel: 'Jarawa',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/49/Jarwa_reserve_forest_%2CAndaman_Islands%2C_India.JPG/960px-Jarwa_reserve_forest_%2CAndaman_Islands%2C_India.JPG',
    weltbild:
        'Ihre Vorstellungswelt ist nur in Ansätzen beschrieben; Forschende '
        'achten darauf, nichts zu verallgemeinern.',
    naturwissen:
        'Sie kennen Hunderte Pflanzen- und Tierarten ihres Waldes und nutzen '
        'sie als Nahrung, Werkstoff und Heilmittel.',
    quellen: _qGlotWiki,
  ),
  Volk(
    id: 'ngaju',
    name: 'Ngaju (Dayak)',
    eigenbezeichnung: 'Ngaju',
    region: 'Flusstäler Zentral-Kalimantans, Borneo',
    laender: 'Indonesien',
    kontinent: VolkKontinent.asien,
    sprache: 'Ngaju',
    sprachfamilie: 'Austronesisch',
    sprecher: 'ca. 890.000 (2003)',
    gefaehrdung: VolkGefaehrdung.nichtBedroht,
    lebensweise:
        'Größte Dayak-Gruppe Zentral-Kalimantans; Reisanbau, Fischfang, '
        'Waldnutzung und Handel entlang der Flüsse.',
    lat: -1.58,
    lon: 112.79,
    glottocode: 'ngaj1237',
    wikiTitel: 'Ngaju',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d4/Schwaner_Ngadjoes_van_zuidelijk_Borneo.jpg/960px-Schwaner_Ngadjoes_van_zuidelijk_Borneo.jpg',
    weltbild:
        'Die überlieferte Religion Kaharingan ist in Indonesien als Teil des '
        'Hinduismus anerkannt. Die Welt gilt als Zusammenspiel einer Ober- und '
        'einer Unterwelt, dargestellt im Bild des Lebensbaums.',
    naturwissen:
        'Flüsse sind Verkehrswege und Lebensgrundlage; Wanderfeldbau und '
        'Waldgärten nutzen den Regenwald im Wechsel.',
    quellen: '$_qGlotWiki, Wikidata',
  ),

  // ── Afrika ────────────────────────────────────────────────────────────
  Volk(
    id: 'san',
    name: 'San (Juǀʼhoansi)',
    eigenbezeichnung: 'Juǀʼhoansi („echte Menschen“)',
    region: 'Kalahari, Nyae-Nyae-Gebiet',
    laender: 'Namibia, Botswana',
    kontinent: VolkKontinent.afrika,
    sprache: 'Juǀʼhoan',
    sprachfamilie: 'Kxʼa (früher zu „Khoisan“ gezählt)',
    sprecher: 'unbekannt',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Früher Jäger und Sammler in kleinen, beweglichen Gruppen; heute '
        'vielfach sesshaft, mit Gemeindeschutzgebieten und Tourismus.',
    lat: -19.69,
    lon: 20.77,
    glottocode: 'juho1239',
    wikiTitel: 'San (Volk)',
    weltbild:
        'Heiltänze, bei denen Heilerinnen und Heiler in Trance gehen, stehen '
        'im Mittelpunkt des Gemeinschaftslebens. Genetische Studien zeigen, '
        'dass die Abstammungslinien der San zu den ältesten bekannten des '
        'modernen Menschen gehören.',
    naturwissen:
        'Bekannt ist ihr Spurenlesen: Aus Fährten erschließen sie Tierart, '
        'Alter, Zustand und Richtung. Ihre Sprachen verwenden Klicklaute als '
        'gewöhnliche Konsonanten.',
    quellen: _qGlotWiki,
  ),
  Volk(
    id: 'hadza',
    name: 'Hadza',
    eigenbezeichnung: 'Hadzabe',
    region: 'Um den Eyasi-See',
    laender: 'Tansania',
    kontinent: VolkKontinent.afrika,
    sprache: 'Hadza',
    sprachfamilie: 'isolierte Sprache',
    sprecher: 'ca. 1.000 (2012)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Eines der letzten Völker, die überwiegend von Jagd und Sammeln '
        'leben; Gruppen wechseln je nach Jahreszeit ihre Lager.',
    lat: -3.83,
    lon: 35.05,
    glottocode: 'hadz1240',
    wikiTitel: 'Hadza',
    weltbild: 'Die Gemeinschaft legt großen Wert auf Teilen und Gleichheit; '
        'Besitz wird kaum angehäuft. Erzählungen berichten von Ahnen und der '
        'Herkunft der Menschen.',
    naturwissen:
        'Mit dem Honiganzeiger, einem Vogel, finden sie Bienennester: Der '
        'Vogel führt, die Menschen öffnen das Nest, beide teilen die Beute.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
  ),
  Volk(
    id: 'massai',
    name: 'Massai',
    eigenbezeichnung: 'Maasai (Sprache: Maa)',
    region: 'Ostafrikanischer Grabenbruch',
    laender: 'Kenia, Tansania',
    kontinent: VolkKontinent.afrika,
    sprache: 'Maa (Massai)',
    sprachfamilie: 'Nilotisch',
    sprecher: 'ca. 1,5 Mio. (2009–2016)',
    gefaehrdung: VolkGefaehrdung.nichtBedroht,
    lebensweise:
        'Halbnomadische Rinderhirten; Rinder bedeuten Nahrung, Ansehen und '
        'Bindung zwischen Familien. Altersgruppen ordnen das Leben der Männer.',
    lat: -3.14,
    lon: 36.46,
    glottocode: 'masa1300',
    wikiTitel: 'Massai',
    weltbild: 'Der Gott Enkai (Engai) wird mit Regen, Himmel und Fruchtbarkeit '
        'verbunden. Rituelle Experten (Laibon) beraten bei wichtigen '
        'Entscheidungen.',
    naturwissen:
        'Weideflächen werden nach Regenzeiten genutzt und geschont; viele '
        'Schutzgebiete Ostafrikas liegen in ihrem angestammten Land.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
    woerter: [
      VolkWort('Enkai', 'Gott', 'en-KAI'),
      VolkWort('olŋatuny', 'Löwe', 'ol-nga-TUNJ'),
      VolkWort('enkutuk', 'Mund', 'en-ku-TUK'),
    ],
  ),
  Volk(
    id: 'himba',
    name: 'Himba',
    eigenbezeichnung: 'OvaHimba',
    region: 'Kunene-Region (Kaokoveld)',
    laender: 'Namibia, Angola',
    kontinent: VolkKontinent.afrika,
    sprache: 'Herero (Varietät OtjiHimba)',
    sprachfamilie: 'Atlantik-Kongo (Bantu)',
    sprecher: 'ca. 249.000 (2015–2018, Herero gesamt)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise: 'Halbnomadische Rinder- und Ziegenhalter in einer trockenen '
        'Berglandschaft; Gehöfte sind um einen Viehkral angeordnet.',
    lat: -21.02,
    lon: 20.57,
    glottocode: 'here1253',
    wikiTitel: 'Himba',
    weltbild:
        'Das heilige Feuer (okuruwo) verbindet die Lebenden mit den Ahnen; '
        'an ihm wendet sich das Familienoberhaupt an die Vorfahren.',
    naturwissen:
        'Eine Paste aus Butterfett und Ockerpulver (otjize) pflegt und '
        'schützt die Haut im trockenen Klima und prägt ihr Erscheinungsbild.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
  ),
  Volk(
    id: 'tuareg',
    name: 'Tuareg',
    eigenbezeichnung: 'Kel Tamasheq / Imuhagh',
    region: 'Zentrale Sahara und Sahel',
    laender: 'Mali, Niger, Algerien, Libyen, Burkina Faso',
    kontinent: VolkKontinent.afrika,
    sprache: 'Tamasheq',
    sprachfamilie: 'Afroasiatisch (Berberisch)',
    sprecher: 'ca. 2,9 Mio. (2021–2024, alle Tuareg-Sprachen)',
    gefaehrdung: VolkGefaehrdung.nichtBedroht,
    lebensweise:
        'Früher Kamel- und Ziegennomaden sowie Karawanenhändler; heute viele '
        'sesshaft. Männer tragen den Gesichtsschleier (tagelmust).',
    lat: 14.2,
    lon: -2.41,
    glottocode: 'tama1365',
    wikiTitel: 'Tuareg',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b5/Nomad-Tuaregs.jpg/960px-Nomad-Tuaregs.jpg',
    weltbild: 'Heute überwiegend Muslime, mit älteren eigenen Bräuchen. Frauen '
        'haben eine starke Stellung; Abstammung und Besitz werden oft über '
        'die mütterliche Linie weitergegeben.',
    naturwissen:
        'Karawanen orientieren sich an Sternen, Dünenformen und Brunnen. Die '
        'eigene Schrift Tifinagh wird vor allem von Frauen überliefert.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
  ),
  Volk(
    id: 'baka',
    name: 'Baka',
    eigenbezeichnung: 'Baka',
    region: 'Regenwälder im Südosten Kameruns und Norden Gabuns',
    laender: 'Kamerun, Gabun, Republik Kongo',
    kontinent: VolkKontinent.afrika,
    sprache: 'Baka',
    sprachfamilie: 'Atlantik-Kongo (Ubangi)',
    sprecher: 'unbekannt',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Traditionell Jäger und Sammler des Regenwalds, heute oft in Dörfern '
        'am Waldrand; zeitweise Rückkehr in Waldlager.',
    lat: 2.16,
    lon: 13.78,
    glottocode: 'baka1272',
    wikiTitel: 'Baka (Volk)',
    weltbild:
        'Der Wald gilt als Lebensraum, dem man mit Respekt begegnet; Jengi, '
        'der Geist des Waldes, steht im Mittelpunkt wichtiger Rituale.',
    naturwissen:
        'Sie kennen zahlreiche Pflanzen als Nahrung und Heilmittel. Ihr '
        'mehrstimmiger Gesang, das Jodeln und das Wassertrommeln sind weit '
        'über die Region bekannt.',
    quellen: _qGlotWiki,
  ),

  // ── Australien und Ozeanien ──────────────────────────────────────────
  Volk(
    id: 'yolngu',
    name: 'Yolŋu (Aborigines)',
    eigenbezeichnung: 'Yolŋu („Mensch“)',
    region: 'Nordost-Arnhemland, Northern Territory',
    laender: 'Australien',
    kontinent: VolkKontinent.ozeanien,
    sprache: 'Djambarrpuyŋu (eine der Yolŋu-Matha-Sprachen)',
    sprachfamilie: 'Pama-Nyunga',
    sprecher: 'unbekannt',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Gemeinschaften auf eigenem Land mit Jagd, Fischfang und Sammeln '
        'neben moderner Arbeit; Kunst und Musik sind weithin bekannt. '
        'Aborigines insgesamt sprachen einst über 250 Sprachen.',
    lat: -12.02,
    lon: 135.59,
    glottocode: 'djam1256',
    wikiTitel: 'Yolngu',
    weltbild:
        'Alles Leben gehört zu einer von zwei Hälften, Dhuwa und Yirritja; '
        'Land, Tiere und Menschen sind darüber verwandt. Die Ahnenwesen '
        'schufen das Land; ihre Wege werden in Liedern, Tänzen und Malerei '
        'weitergegeben.',
    naturwissen:
        'Das Jahr wird in mehrere Jahreszeiten nach Wind, Regen und Blüte '
        'eingeteilt. Funde belegen, dass Menschen seit mindestens 50.000 '
        'Jahren in Australien leben.',
    quellen: _qGlotWiki,
  ),
  Volk(
    id: 'warlpiri',
    name: 'Warlpiri',
    eigenbezeichnung: 'Warlpiri',
    region: 'Tanami-Wüste, Northern Territory',
    laender: 'Australien',
    kontinent: VolkKontinent.ozeanien,
    sprache: 'Warlpiri',
    sprachfamilie: 'Pama-Nyunga',
    sprecher: 'ca. 2.500 (2012)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Gemeinschaften wie Yuendumu und Lajamanu; zweisprachige Schulen und '
        'eigene Medienprojekte halten die Sprache lebendig.',
    lat: -20.1,
    lon: 131.05,
    glottocode: 'warl1254',
    wikiTitel: 'Warlpiri',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/06/Tanami_Desert_Panorama.jpg/960px-Tanami_Desert_Panorama.jpg',
    weltbild:
        'Jukurrpa („Träumen“) bezeichnet das Gesetz und die Geschichten der '
        'Ahnen, die Land, Wasserstellen und Verwandtschaft geschaffen haben. '
        'Punktmalereien halten diese Geschichten fest.',
    naturwissen:
        'Wasserstellen, Pflanzen und Tierspuren der Wüste werden genau '
        'gekannt und in den Ahnengeschichten weitergegeben.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    woerter: [
      VolkWort('ngapa', 'Wasser, Regen', 'NGA-pa (ng wie in „lang“)'),
      VolkWort('wanta', 'Sonne', 'WAN-ta'),
      VolkWort('yapa', 'Mensch', 'JA-pa'),
    ],
  ),
  Volk(
    id: 'maori',
    name: 'Māori',
    eigenbezeichnung: 'Māori; ihr Land heißt Aotearoa',
    region: 'Nord- und Südinsel Neuseelands',
    laender: 'Neuseeland',
    kontinent: VolkKontinent.ozeanien,
    sprache: 'Māori (Te Reo Māori)',
    sprachfamilie: 'Austronesisch (Polynesisch)',
    sprecher: 'ca. 214.000 (Volkszählung 2023)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Gemeinschaften organisieren sich in iwi (Stämme) und hapū; der '
        'marae ist Versammlungsort. Te Reo Māori ist seit 1987 Amtssprache.',
    lat: -38.29,
    lon: 176.54,
    glottocode: 'maor1246',
    wikiTitel: 'Maori',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d1/TamatekapuaMeetingHouse.jpg/960px-TamatekapuaMeetingHouse.jpg',
    weltbild:
        'Whakapapa, die Genealogie, verbindet Menschen mit Ahnen, Land und '
        'Natur. Nach der Überlieferung trennten die Kinder von Rangi '
        '(Himmel) und Papa (Erde) ihre Eltern und schufen so die Welt des '
        'Lichts. Der Haka ist ein ritueller Tanz.',
    naturwissen:
        'Die Vorfahren erreichten Aotearoa mit Hochseekanus und navigierten '
        'nach Sternen, Wellen und Vögeln.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    gruss: VolkWort('Kia ora', 'Hallo; auch danke', 'KI-a O-ra'),
    woerter: [
      VolkWort('wai', 'Wasser', 'wai'),
      VolkWort('rā', 'Sonne', 'raa (langes a)'),
      VolkWort('whenua', 'Land', 'FE-nu-a (wh ≈ f)'),
      VolkWort('tangata', 'Mensch', 'TA-nga-ta (ng wie in „lang“)'),
    ],
  ),
  Volk(
    id: 'hawaiier',
    name: 'Hawaiier',
    eigenbezeichnung: 'Kānaka Maoli',
    region: 'Inseln von Hawaiʻi',
    laender: 'USA',
    kontinent: VolkKontinent.ozeanien,
    sprache: 'Hawaiʻisch (ʻŌlelo Hawaiʻi)',
    sprachfamilie: 'Austronesisch (Polynesisch)',
    sprecher: 'ca. 26.000 (2010)',
    gefaehrdung: VolkGefaehrdung.moribund,
    lebensweise:
        'Seit den 1980er Jahren gibt es Immersionsschulen (Pūnana Leo), die '
        'die Sprache wieder an Kinder weitergeben. Hawaiʻisch ist neben '
        'Englisch Amtssprache des Bundesstaats.',
    lat: 19.63,
    lon: -155.43,
    glottocode: 'hawa1245',
    wikiTitel: 'Hawaiier',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Hula_Kahiko_Hawaii_Volcanoes_National_Park_02.jpg/960px-Hula_Kahiko_Hawaii_Volcanoes_National_Park_02.jpg',
    weltbild: 'Der Schöpfungsgesang Kumulipo erzählt, wie das Leben aus der '
        'Dunkelheit entsteht – von Korallen über Fische und Vögel bis zum '
        'Menschen. Land (ʻāina) gilt als Verwandter, der versorgt und '
        'versorgt werden will.',
    naturwissen:
        'Das ahupuaʻa-System teilte Land vom Berg bis zum Riff, damit Wald, '
        'Feldbau und Fischteiche gemeinsam genutzt werden konnten.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    gruss: VolkWort('Aloha', 'Hallo, Lebewohl; Liebe, Mitgefühl', 'a-LO-ha'),
    woerter: [
      VolkWort('wai', 'Wasser (Süßwasser)', 'wai'),
      VolkWort('lā', 'Sonne', 'laa'),
      VolkWort('ʻāina', 'Land', 'ʼAA-i-na (ʻ = kurzer Stimmabsatz)'),
      VolkWort('kanaka', 'Mensch', 'ka-NA-ka'),
      VolkWort('mahalo', 'danke', 'ma-HA-lo'),
    ],
  ),
  Volk(
    id: 'rapanui',
    name: 'Rapa Nui',
    eigenbezeichnung: 'Rapa Nui',
    region: 'Osterinsel (Rapa Nui)',
    laender: 'Chile',
    kontinent: VolkKontinent.ozeanien,
    sprache: 'Rapanui',
    sprachfamilie: 'Austronesisch (Polynesisch)',
    sprecher: 'ca. 1.000 (2016)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Die meisten leben in Hanga Roa; Fischfang, Landwirtschaft, Kunst '
        'und Tourismus. Die Gemeinschaft verwaltet den Nationalpark mit.',
    lat: -27.11,
    lon: -109.34,
    glottocode: 'rapa1244',
    wikiTitel: 'Osterinsel',
    weltbild:
        'Die Moai stellen nach der Überlieferung vergöttlichte Ahnen dar, '
        'deren mana die Gemeinschaft schützte. Später stand der Vogelmann-'
        'Kult um den Gott Makemake im Mittelpunkt.',
    naturwissen: 'Die Insel wurde von polynesischen Seefahrern besiedelt, die '
        'Tausende Kilometer offenen Ozean ohne Instrumente überquerten.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
    woerter: [
      VolkWort('taŋata', 'Mensch', 'TA-nga-ta'),
      VolkWort('poki', 'Kind', 'PO-ki'),
      VolkWort('vaka', 'Boot', 'WA-ka'),
      VolkWort('ika', 'Fisch', 'I-ka'),
      VolkWort('kai', 'Essen', 'KAI'),
      VolkWort('hare', 'Haus', 'HA-re'),
    ],
  ),
  Volk(
    id: 'korowai',
    name: 'Korowai',
    eigenbezeichnung: 'Kolufo',
    region: 'Tiefland-Regenwald im Süden Papuas',
    laender: 'Indonesien',
    kontinent: VolkKontinent.ozeanien,
    sprache: 'Korowai',
    sprachfamilie: 'Trans-Neuguinea',
    sprecher: 'ca. 3.500 (2007)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise: 'Familien leben verstreut im Wald, teils in hoch gebauten '
        'Baumhäusern; Sagopalmen liefern das Grundnahrungsmittel.',
    lat: -5.27,
    lon: 140.05,
    glottocode: 'koro1312',
    wikiTitel: 'Korowai',
    bild:
        'https://upload.wikimedia.org/wikipedia/commons/d/d4/Korowai_Treehouse_3.jpg',
    weltbild:
        'Ahnen- und Waldgeister spielen eine wichtige Rolle; Feste um die '
        'Sagolarven verbinden Familien und Clans.',
    naturwissen:
        'Die Sagopalme wird gefällt, ihr Mark zu Stärke verarbeitet; Bäume '
        'werden gezielt für Larvenzucht vorbereitet.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
  ),
  Volk(
    id: 'dani',
    name: 'Dani',
    eigenbezeichnung: 'Dani',
    region: 'Baliem-Tal im Hochland Papuas',
    laender: 'Indonesien',
    kontinent: VolkKontinent.ozeanien,
    sprache: 'Unteres Grand-Valley-Dani',
    sprachfamilie: 'Trans-Neuguinea',
    sprecher: 'unbekannt',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Bauern mit ausgeklügelten Grabensystemen für Süßkartoffeln und '
        'Schweinezucht; Schweine sind wichtig für Austausch und Feste.',
    lat: -4.26,
    lon: 138.99,
    glottocode: 'lowe1415',
    wikiTitel: 'Dani',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/Papua_20160808_0449.jpg/960px-Papua_20160808_0449.jpg',
    weltbild: 'Ahnen und Geister begleiten das Leben der Gemeinschaft; große '
        'Schweinefeste festigen Bündnisse und erinnern an die Verstorbenen.',
    naturwissen:
        'Gräben entwässern die Felder, ihr Schlamm düngt die Beete – eine '
        'Anbautechnik, die das Hochland dauerhaft fruchtbar hält.',
    quellen: _qGlotWiki,
  ),

  // ── Nord- und Mittelamerika ─────────────────────────────────────────
  Volk(
    id: 'inuit',
    name: 'Inuit',
    eigenbezeichnung: 'Inuit („Menschen“), Einzahl Inuk',
    region: 'Arktis: Nunavut, Nunavik, Grönland, Alaska',
    laender: 'Kanada, Grönland (Dänemark), USA',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Inuktitut (Ostkanada)',
    sprachfamilie: 'Eskimo-Aleutisch',
    sprecher: 'ca. 37.600 Erstsprecher (Volkszählung Kanada 2021)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Jagd auf Robben, Wale und Karibus prägt Ernährung und Kultur bis '
        'heute; die meisten leben in Siedlungen. Nunavut ist ein eigenes '
        'kanadisches Territorium.',
    lat: 62.17,
    lon: -75.61,
    glottocode: 'east2534',
    wikiTitel: 'Inuit',
    weltbild:
        'Nach der Überlieferung lebt Sedna, die Mutter der Meerestiere, am '
        'Meeresgrund; Achtung vor den Tieren entscheidet über das Jagdglück. '
        'Inuit Qaujimajatuqangit bezeichnet das überlieferte Wissen als '
        'Grundlage des Zusammenlebens.',
    naturwissen:
        'Das Wissen über Meereis, Strömungen, Wind und Tierverhalten ist '
        'überlebenswichtig. Die Sprache bildet lange Wörter aus Stamm und '
        'Endungen; die oft genannte Zahl ihrer „Schneewörter“ ist dadurch '
        'kaum zu beziffern.',
    quellen: '$_qGlotWiki; $_qWikt',
    woerter: [
      VolkWort('ᐃᒥᖅ (imiq)', 'Trinkwasser', 'I-mik (q tief im Rachen)'),
      VolkWort('ᓯᕿᓂᖅ (siqiniq)', 'Sonne', 'si-KI-nik'),
      VolkWort('ᓄᓇ (nuna)', 'Land', 'NU-na'),
      VolkWort('ᐃᓄᒃ (inuk)', 'Mensch', 'I-nuk'),
      VolkWort('ᖁᔭᓐᓇᒦᒃ (qujannamiik)', 'danke', 'ku-jan-na-MIIK'),
    ],
  ),
  Volk(
    id: 'yupik',
    name: 'Yupʼik',
    eigenbezeichnung: 'Yupʼik („echter Mensch“), Mehrzahl Yupiit',
    region: 'Yukon-Kuskokwim-Delta und Beringmeer-Küste',
    laender: 'USA (Alaska)',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Zentral-Alaska-Yupʼik',
    sprachfamilie: 'Eskimo-Aleutisch',
    sprecher: 'ca. 19.750 (2013)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Dörfer an Flüssen und Küste; Lachsfang, Jagd und Beerensammeln '
        'sichern bis heute einen großen Teil der Ernährung.',
    lat: 60.31,
    lon: -161.49,
    glottocode: 'cent2127',
    wikiTitel: 'Yupik',
    weltbild:
        'Tiere gelten als Wesen mit Bewusstsein, die sich Jägern schenken, '
        'wenn diese sie achten. Masken und Tänze machten diese Beziehung '
        'bei Festen sichtbar.',
    naturwissen:
        'Zentral-Alaska-Yupʼik gehört zu den indigenen Sprachen Alaskas, die '
        'in vielen Dörfern noch von Kindern gelernt werden.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
  ),
  Volk(
    id: 'navajo',
    name: 'Navajo',
    eigenbezeichnung: 'Diné („die Menschen“)',
    region: 'Navajo Nation im Südwesten der USA',
    laender: 'USA (Arizona, New Mexico, Utah)',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Navajo (Diné bizaad)',
    sprachfamilie: 'Na-Dené (Athapaskisch)',
    sprecher: 'ca. 169.000 (2011)',
    gefaehrdung: VolkGefaehrdung.nichtBedroht,
    lebensweise: 'Größtes Reservat der USA mit eigener Regierung; Schafzucht, '
        'Weberei und Silberschmiedekunst neben moderner Arbeit.',
    lat: 36.33,
    lon: -109.38,
    glottocode: 'nava1243',
    wikiTitel: 'Navajo (Volk)',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f9/Navajo_sheep_%26_weaver.jpg/960px-Navajo_sheep_%26_weaver.jpg',
    weltbild:
        'Die Diné erzählen von einem Aufstieg durch mehrere Welten bis in '
        'die heutige. Hózhó beschreibt Ausgewogenheit, Schönheit und '
        'Harmonie, die Zeremonien wiederherstellen sollen.',
    naturwissen:
        'Vier heilige Berge begrenzen das angestammte Land. Im Zweiten '
        'Weltkrieg nutzten Navajo-Codesprecher ihre Sprache als Funkcode.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    gruss: VolkWort('Yáʼátʼééh', 'Hallo; es ist gut', 'JAA-at-teeh'),
    woerter: [
      VolkWort('tó', 'Wasser', 'to (hoher Ton)'),
      VolkWort('jóhonaaʼéí', 'Sonne', 'DSCHO-ho-naa-ei'),
      VolkWort('nahasdzáán', 'Erde', 'na-has-DSAAN'),
      VolkWort('diné', 'Mensch, die Menschen', 'di-NEH'),
      VolkWort('ahéheeʼ', 'danke', 'a-HEH-heh'),
    ],
  ),
  Volk(
    id: 'lakota',
    name: 'Lakota',
    eigenbezeichnung: 'Lakȟóta (Titȟuŋwaŋ)',
    region: 'Great Plains, Reservate wie Pine Ridge und Standing Rock',
    laender: 'USA (South und North Dakota), Kanada',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Lakota',
    sprachfamilie: 'Sioux',
    sprecher: 'ca. 10.000 (2021)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Früher Bisonjäger der Prärie mit Zeltlagern; heute Reservate mit '
        'eigenen Schulen, die die Sprache wieder unterrichten.',
    lat: 46.37,
    lon: -103.95,
    glottocode: 'lako1247',
    wikiTitel: 'Lakota',
    bild:
        'https://upload.wikimedia.org/wikipedia/commons/1/18/Chief_Little_Wound_and_Family.jpg',
    weltbild:
        'Wakȟáŋ Tȟáŋka, das „Große Geheimnis“, steht für die heilige Kraft '
        'in allem. Mitákuye Oyás’iŋ („alle meine Verwandten“) drückt die '
        'Verbundenheit aller Lebewesen aus. Die Black Hills sind heilig.',
    naturwissen:
        'Der Bison lieferte Nahrung, Kleidung, Werkzeug und Zeltplanen; '
        'Winterzählungen (Bildkalender) hielten Jahre in Zeichnungen fest.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    gruss: VolkWort('Háu', 'Hallo (von Männern gebraucht)', 'hau'),
    woerter: [
      VolkWort('mní', 'Wasser', 'mni'),
      VolkWort('wí', 'Sonne, auch Mond', 'wi'),
      VolkWort('makȟá', 'Erde', 'ma-KCHA (ȟ wie ch in „ach“)'),
      VolkWort('wičháša', 'Mann', 'wi-TSCHA-scha'),
      VolkWort('philámayaye', 'danke', 'pi-LA-ma-ja-je'),
    ],
  ),
  Volk(
    id: 'cherokee',
    name: 'Cherokee',
    eigenbezeichnung: 'Aniyvwiya („Hauptvolk“)',
    region: 'Oklahoma und Berge North Carolinas',
    laender: 'USA',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Cherokee (Tsalagi)',
    sprachfamilie: 'Irokesisch',
    sprecher: 'ca. 12.300 (2010)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Drei anerkannte Stämme mit eigenen Regierungen. Im 19. Jahrhundert '
        'wurden viele Cherokee auf dem „Pfad der Tränen“ nach Westen '
        'vertrieben.',
    lat: 35.47,
    lon: -83.16,
    glottocode: 'cher1273',
    wikiTitel: 'Cherokee',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/66/Three_Cherokee.jpg/960px-Three_Cherokee.jpg',
    weltbild:
        'Eine Überlieferung erzählt, dass die Erde aus Schlamm entstand, den '
        'ein kleiner Wasserkäfer vom Meeresgrund holte. Gleichgewicht '
        'zwischen den Welten oben, unten und dazwischen ist ein Kernanliegen.',
    naturwissen:
        'Sequoyah schuf um 1821 eine Silbenschrift; binnen weniger Jahre '
        'konnten viele Cherokee in ihrer Sprache lesen und schreiben.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    gruss: VolkWort('ᎣᏏᏲ (osiyo)', 'Hallo', 'o-SI-jo'),
    woerter: [
      VolkWort('ᎠᎹ (ama)', 'Wasser', 'A-ma'),
      VolkWort('ᏴᏫ (yvwi)', 'Mensch', 'JÖN-wi (v = nasales ö)'),
      VolkWort('ᏩᏙ (wado)', 'danke', 'WA-do'),
    ],
  ),
  Volk(
    id: 'hopi',
    name: 'Hopi',
    eigenbezeichnung: 'Hopisinom (auch Hopituh Shi-nu-mu)',
    region: 'Drei Mesas im Nordosten Arizonas',
    laender: 'USA (Arizona)',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Hopi',
    sprachfamilie: 'Uto-Aztekisch',
    sprecher: 'ca. 6.800 (2010)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Dörfer (Pueblos) auf Tafelbergen, darunter Old Oraibi, einer der '
        'ältesten dauerhaft bewohnten Orte Nordamerikas; Maisanbau ohne '
        'künstliche Bewässerung.',
    lat: 35.77,
    lon: -110.54,
    glottocode: 'hopi1249',
    wikiTitel: 'Hopi',
    bild:
        'https://upload.wikimedia.org/wikipedia/commons/3/35/Hopi_basketweaver.jpg',
    weltbild: 'Die Hopi erzählen von der Wanderung ihrer Clans durch frühere '
        'Welten in die heutige. Katsinam, Geistwesen, bringen Regen und '
        'Segen; ihre Tänze bestimmen den Jahreslauf.',
    naturwissen:
        'Mais in vielen Farben wird tief gepflanzt, um Feuchtigkeit im '
        'Wüstenboden zu nutzen; Saatgut wird in Familien weitergegeben.',
    quellen: '$_qGlotWiki, Wikidata, Wikipedia (en)',
    woerter: [
      VolkWort('paahu', 'Quellwasser', 'PAA-hu'),
      VolkWort('nuva', 'Schnee', 'NU-wa'),
      VolkWort('tuuwa', 'Sand', 'TUU-wa'),
      VolkWort('kwaahu', 'Adler', 'KWAA-hu'),
      VolkWort('kwakwha', 'danke, sagen Männer', 'KWAK-ha'),
      VolkWort('askwali', 'danke, sagen Frauen', 'AS-kwa-li'),
    ],
  ),
  Volk(
    id: 'cree',
    name: 'Cree (Plains Cree)',
    eigenbezeichnung: 'Nēhiyawak',
    region: 'Prärie-Provinzen Kanadas und Montana',
    laender: 'Kanada, USA',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Plains Cree',
    sprachfamilie: 'Algisch (Algonkin)',
    sprecher: 'ca. 34.000 (1982)',
    gefaehrdung: VolkGefaehrdung.moribund,
    lebensweise:
        'Früher Bisonjäger der Prärie; heute in First Nations und Städten. '
        'Die Cree sind eine der größten indigenen Gruppen Kanadas.',
    lat: 51.24,
    lon: -110.46,
    glottocode: 'plai1258',
    wikiTitel: 'Cree',
    weltbild:
        'Überlieferte Erzählungen handeln von Wîsahkêcâhk, einer Gestalt, '
        'die die Welt formt und den Menschen Lehren bringt. Zeremonien wie '
        'Schwitzhütte und Sonnentanz stärken Gemeinschaft und Gebet.',
    naturwissen:
        'Cree wird in einer eigenen Silbenschrift oder in lateinischer '
        'Schrift geschrieben; die Sprache unterscheidet belebte und '
        'unbelebte Dinge grammatisch.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    gruss: VolkWort('tânisi', 'Hallo! Wie geht es?', 'TAA-ni-si'),
    woerter: [
      VolkWort('nipiy', 'Wasser', 'NI-pij'),
      VolkWort('pîsim', 'Sonne, Mond', 'PII-sim'),
      VolkWort('askiy', 'Erde, Land', 'AS-kij'),
      VolkWort('iyiniw', 'Mensch (in Zusammensetzungen)', 'i-JI-niu'),
      VolkWort('kinanâskomitin', 'ich danke dir', 'ki-na-NAAS-ko-mi-tin'),
    ],
  ),
  Volk(
    id: 'anishinaabe',
    name: 'Anishinaabe (Ojibwe)',
    eigenbezeichnung: 'Anishinaabeg',
    region: 'Rund um die Großen Seen',
    laender: 'Kanada, USA',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Ojibwe (Variante Chippewa)',
    sprachfamilie: 'Algisch (Algonkin)',
    sprecher: 'ca. 48.000 (Volkszählungen 1990–2016)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise: 'Früher Fischfang, Jagd, Ahornzucker und Wildreisernte in '
        'Jahreszeitenlagern; heute in Reservaten, First Nations und Städten.',
    lat: 47.35,
    lon: -94.27,
    glottocode: 'chip1241',
    wikiTitel: 'Anishinabe',
    bild:
        'https://upload.wikimedia.org/wikipedia/commons/7/7b/Manoomin_picking%2C_1905%2C_Minnesota.jpg',
    weltbild:
        'Die Sieben Großväter-Lehren nennen Weisheit, Liebe, Respekt, Mut, '
        'Ehrlichkeit, Demut und Wahrheit. Eine Überlieferung erzählt, wie '
        'die Erde auf dem Rücken einer Schildkröte neu entstand.',
    naturwissen:
        'Die Wildreisernte (manoomin) im Spätsommer ist bis heute wichtig; '
        'Birkenrinde diente für Kanus, Behälter und Schriftrollen.',
    quellen: '$_qGlotWiki, Wikipedia (en); $_qWikt',
    gruss: VolkWort('boozhoo', 'Hallo, Willkommen', 'BUU-schuu'),
    woerter: [
      VolkWort('nibi', 'Wasser', 'NI-bi'),
      VolkWort('giizis', 'Sonne, Mond', 'GII-sis'),
      VolkWort('aki', 'Erde, Land', 'A-ki'),
      VolkWort('anishinaabe', 'Mensch', 'a-ni-schi-NAA-be'),
      VolkWort('miigwech', 'danke', 'MII-gwetsch'),
    ],
  ),
  Volk(
    id: 'haida',
    name: 'Haida',
    eigenbezeichnung: 'Xaayda / Xaadas',
    region: 'Haida Gwaii und Süden des Alaska Panhandle',
    laender: 'Kanada, USA (Alaska)',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Nördliches Haida',
    sprachfamilie: 'Haida (isolierte Sprache)',
    sprecher: 'ca. 100 (Volkszählung Kanada 2021, Haida gesamt)',
    gefaehrdung: VolkGefaehrdung.fastErloschen,
    lebensweise: 'Seefahrer, Fischer und Holzkünstler der Nordwestküste; Clans '
        'gehören zu den Hälften Rabe und Adler.',
    lat: 54.0,
    lon: -132.08,
    glottocode: 'nort2938',
    wikiTitel: 'Haida (Volk)',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/Haida_canoe.jpg/960px-Haida_canoe.jpg',
    weltbild:
        'Der Rabe ist eine zentrale Gestalt der Überlieferung, die der Welt '
        'Licht brachte. Wappenpfähle erzählen Familiengeschichten und Rechte.',
    naturwissen:
        'Riesenlebensbäume lieferten Holz für Langhäuser und Hochseekanus; '
        'Lachs und Meeresfrüchte waren Grundlage der Ernährung.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
    gruss: VolkWort('Kíl ʼláa', 'Hallo oder auf Wiedersehen', 'KIIL laa'),
    woerter: [
      VolkWort('háwʼaa', 'danke', 'HAU-aa'),
      VolkWort('gid', 'Hund', 'GID'),
      VolkWort('x̱akw', 'Heilbutt', 'CHAKW'),
    ],
  ),
  Volk(
    id: 'nahua',
    name: 'Nahua',
    eigenbezeichnung: 'Nahua (Sprache: Nāhuatl)',
    region: 'Huasteca und Zentralmexiko',
    laender: 'Mexiko',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Östliches Huasteca-Nahuatl',
    sprachfamilie: 'Uto-Aztekisch',
    sprecher: 'ca. 410.000 (1991)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Größte indigene Gruppe Mexikos; meist Bauern mit Mais, Bohnen und '
        'Kürbis (milpa), viele leben heute in Städten.',
    lat: 21.06,
    lon: -97.91,
    glottocode: 'east2538',
    wikiTitel: 'Nahua',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fa/Nahua_man_of_Morelos.jpg/960px-Nahua_man_of_Morelos.jpg',
    weltbild: 'Die Azteken (Mexica) sprachen Nahuatl. Nach ihrer Überlieferung '
        'gingen der heutigen Welt mehrere Zeitalter („Sonnen“) voraus. '
        'Heutige Gemeinden verbinden katholische Feste mit älteren Bräuchen '
        'um Mais und Regen.',
    naturwissen:
        'Die milpa, das gemeinsame Pflanzen von Mais, Bohnen und Kürbis, '
        'hält den Boden fruchtbar. Wörter wie Tomate, Schokolade und Avocado '
        'stammen aus dem Nahuatl.',
    quellen: '$_qGlotWiki; $_qWikt',
    wortHinweis: 'Wörter im klassischen Nahuatl; heutige Varietäten weichen '
        'teils ab.',
    woerter: [
      VolkWort('atl', 'Wasser', 'atl'),
      VolkWort('tonatiuh', 'Sonne', 'to-NA-ti-u'),
      VolkWort('tlalli', 'Erde, Land', 'TLAL-li'),
      VolkWort('tlacatl', 'Mensch', 'TLA-katl'),
      VolkWort('tlazohcamati', 'danke', 'tla-soh-ka-MA-ti'),
    ],
  ),
  Volk(
    id: 'maya',
    name: 'Maya (Yukatekisch)',
    eigenbezeichnung: 'Maaya; Sprache: Maaya tʼàan',
    region: 'Halbinsel Yucatán',
    laender: 'Mexiko, Belize',
    kontinent: VolkKontinent.nordamerika,
    sprache: 'Yukatekisches Maya',
    sprachfamilie: 'Maya',
    sprecher: 'ca. 800.000 (Volkszählung 2020)',
    gefaehrdung: VolkGefaehrdung.nichtBedroht,
    lebensweise:
        'Dörfer und Städte Yucatáns; Milpa-Anbau, Imkerei mit stachellosen '
        'Bienen, Handwerk und Tourismus.',
    lat: 18.78,
    lon: -88.96,
    glottocode: 'yuca1254',
    wikiTitel: 'Maya',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/42/Guatemala_-_Madre_y_ni%C3%B1as_2007.jpg/960px-Guatemala_-_Madre_y_ni%C3%B1as_2007.jpg',
    weltbild:
        'Das Popol Vuh der Kʼicheʼ-Maya erzählt, wie die Götter die Menschen '
        'nach mehreren Versuchen aus Mais formten. Ältere Vorstellungen '
        'verbinden sich heute mit christlichen Festen.',
    naturwissen:
        'Die Maya entwickelten genaue Kalender und eine Schrift. Cenoten, '
        'natürliche Kalksteinbrunnen, waren Wasserquellen und heilige Orte.',
    quellen: '$_qGlotWiki, Wikipedia (en); $_qWikt',
    woerter: [
      VolkWort('jaʼ', 'Wasser, Regen', 'cha (ch wie in „ach“), Stimmabsatz'),
      VolkWort('kʼiin', 'Sonne, Tag', 'k’iin (k mit Knacklaut)'),
      VolkWort('luʼum', 'Erde, Land', 'LU-um (Stimmabsatz)'),
      VolkWort('máak', 'Mensch', 'maak (hoher Ton)'),
    ],
  ),

  // ── Südamerika ────────────────────────────────────────────────────────
  Volk(
    id: 'quechua',
    name: 'Quechua',
    eigenbezeichnung: 'Runakuna („Menschen“); Sprache: Runa Simi',
    region: 'Anden von Peru, Bolivien und Ecuador',
    laender: 'Peru, Bolivien, Ecuador',
    kontinent: VolkKontinent.suedamerika,
    sprache: 'Cusco-Quechua',
    sprachfamilie: 'Quechua',
    sprecher: 'ca. 1,5 Mio. (1989)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise: 'Bauern und Hirten in Andendörfern (Kartoffeln, Mais, Lamas, '
        'Alpakas); gemeinschaftliche Arbeit (ayni, minka) ist weit verbreitet. '
        'Quechua war Verwaltungssprache des Inka-Reichs, ist aber älter.',
    lat: -14.09,
    lon: -71.77,
    glottocode: 'cusc1236',
    wikiTitel: 'Quechua (Volk)',
    weltbild:
        'Pachamama, die Mutter Erde, erhält Gaben, bevor gesät oder gebaut '
        'wird; Berggeister (Apus) schützen Dörfer und Herden. Gegenseitigkeit '
        'zwischen Menschen und Natur ist ein Grundgedanke.',
    naturwissen:
        'Andenbauern züchteten Tausende Kartoffelsorten und lagern sie '
        'gefriergetrocknet als chuño. Terrassen nutzen verschiedene '
        'Höhenstufen.',
    quellen: '$_qGlotWiki, Wikidata; $_qWikt',
    woerter: [
      VolkWort('yaku', 'Wasser', 'JA-ku'),
      VolkWort('inti', 'Sonne', 'IN-ti'),
      VolkWort('pacha', 'Erde, Welt, Zeit', 'PA-tscha'),
      VolkWort('runa', 'Mensch', 'RU-na'),
    ],
  ),
  Volk(
    id: 'aymara',
    name: 'Aymara',
    eigenbezeichnung: 'Aymara; Sprache: Aymar aru',
    region: 'Altiplano um den Titicacasee',
    laender: 'Bolivien, Peru, Chile',
    kontinent: VolkKontinent.suedamerika,
    sprache: 'Zentral-Aymara',
    sprachfamilie: 'Aymara',
    sprecher: 'ca. 1,7 Mio. (2007–2014)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Bauern und Lama- und Alpakahirten auf der Hochebene; Märkte und '
        'Handel verbinden Dörfer und Städte wie El Alto.',
    lat: -17.0,
    lon: -68.5,
    glottocode: 'cent2142',
    wikiTitel: 'Aymara (Volk)',
    weltbild:
        'In der Sprache liegt die Vergangenheit „vorn“, weil man sie kennt, '
        'die Zukunft „hinten“, weil man sie nicht sieht. Pachamama und die '
        'Berggeister (Achachilas) werden mit Opfergaben geehrt.',
    naturwissen:
        'Hochbeete mit Wassergräben (suka kollus) schützen Pflanzen am '
        'Titicacasee vor Nachtfrost.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
  ),
  Volk(
    id: 'mbya',
    name: 'Mbyá-Guaraní',
    eigenbezeichnung: 'Mbyá',
    region: 'Wälder im Dreiländereck Paraná',
    laender: 'Paraguay, Argentinien, Brasilien',
    kontinent: VolkKontinent.suedamerika,
    sprache: 'Mbyá-Guaraní',
    sprachfamilie: 'Tupí',
    sprecher: 'unbekannt',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Dörfer (tekoa) im Atlantischen Regenwald mit Feldbau, Sammeln und '
        'Kunsthandwerk; viele Gemeinden kämpfen um ihr Land.',
    lat: -26.02,
    lon: -52.71,
    glottocode: 'mbya1239',
    wikiTitel: 'Mbyá',
    weltbild:
        'Gesänge und Gebete im Gebetshaus (opy) verbinden die Gemeinschaft '
        'mit den Gottheiten. Überlieferungen sprechen von einem Land ohne '
        'Übel (yvy marã eỹ), das die Ahnen suchten.',
    naturwissen: 'Ihr Wissen über Pflanzen des Atlantischen Regenwalds umfasst '
        'Nahrung, Heilmittel und Baustoffe.',
    quellen: _qGlotWiki,
  ),
  Volk(
    id: 'yanomami',
    name: 'Yanomami',
    eigenbezeichnung: 'Yanomami',
    region: 'Bergland zwischen Orinoco und Amazonas',
    laender: 'Brasilien, Venezuela',
    kontinent: VolkKontinent.suedamerika,
    sprache: 'Yanomamö',
    sprachfamilie: 'Yanomami',
    sprecher: 'ca. 12.200 (2012)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Dorfgemeinschaften in großen Rundhäusern (shabono); Gartenbau, '
        'Jagd, Fischfang und Sammeln. Illegale Goldsucher bedrohen ihr Land '
        'und ihre Gesundheit.',
    lat: 1.68,
    lon: -64.88,
    glottocode: 'yano1261',
    wikiTitel: 'Yanomami',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/11/Postoyano_Feb_2001_1_%282%29.jpg/960px-Postoyano_Feb_2001_1_%282%29.jpg',
    weltbild: 'Schamanen (in Brasilien xapiri thëpë genannt) stehen mit den '
        'Geistern des Waldes in Verbindung. Der Wald, urihi, gilt als '
        'lebendig und schutzbedürftig.',
    naturwissen:
        'Sie nutzen Hunderte Pflanzen als Nahrung, Heilmittel und Werkstoff '
        'und legen Gärten im Wechsel an, damit der Wald nachwachsen kann.',
    quellen: '$_qGlotWiki, Wikidata',
  ),
  Volk(
    id: 'kayapo',
    name: 'Kayapó',
    eigenbezeichnung: 'Mẽbêngôkre',
    region: 'Am Xingu-Fluss',
    laender: 'Brasilien (Pará, Mato Grosso)',
    kontinent: VolkKontinent.suedamerika,
    sprache: 'Mẽbêngôkre',
    sprachfamilie: 'Makro-Jê',
    sprecher: 'ca. 8.600 (2010)',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Runde Dörfer mit Männerhaus in der Mitte; Gartenbau, Jagd und '
        'Fischfang. Ihre Gebiete schützen große Flächen Regenwald.',
    lat: -7.78,
    lon: -51.67,
    glottocode: 'kaya1330',
    wikiTitel: 'Kayapo',
    weltbild: 'Nach ihrer Überlieferung stammen die Menschen vom Himmel und '
        'gelangten an einem Seil auf die Erde. Körperbemalung und '
        'Federschmuck zeigen Alter, Stellung und Anlass.',
    naturwissen:
        'Gärten werden als Mischkultur angelegt; Waldinseln werden gezielt '
        'mit nützlichen Pflanzen angereichert.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
  ),
  Volk(
    id: 'piraha',
    name: 'Pirahã',
    eigenbezeichnung: 'Hiaitíihi',
    region: 'Am Rio Maici, Bundesstaat Amazonas',
    laender: 'Brasilien',
    kontinent: VolkKontinent.suedamerika,
    sprache: 'Pirahã',
    sprachfamilie: 'isolierte Sprache (letzte der Mura-Sprachen)',
    sprecher: 'ca. 390 (2006)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Kleine Gruppen von Fischern, Jägern und Sammlern am Fluss; fast alle '
        'sprechen nur Pirahã.',
    lat: -6.78,
    lon: -61.82,
    glottocode: 'pira1253',
    wikiTitel: 'Pirahã',
    bild:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ea/Aqui_Mora_o_Povo_Ind%C3%ADgena_Pirah%C3%A3.jpg/960px-Aqui_Mora_o_Povo_Ind%C3%ADgena_Pirah%C3%A3.jpg',
    weltbild: 'Berichte heben hervor, dass Erzählungen sich stark auf selbst '
        'Erlebtes und Bezeugtes stützen. Geister werden als Teil der '
        'erfahrbaren Welt beschrieben.',
    naturwissen:
        'Die Sprache hat nur wenige Laute, nutzt Tonhöhen und lässt sich '
        'auch pfeifen oder summen. Ob es Zahlwörter oder Satzverschachtelung '
        'gibt, ist in der Sprachwissenschaft umstritten.',
    quellen: '$_qGlotWiki, Wikidata',
  ),
  Volk(
    id: 'ashaninka',
    name: 'Asháninka',
    eigenbezeichnung: 'Asháninka',
    region: 'Zentrale Regenwälder am Osthang der Anden',
    laender: 'Peru, Brasilien',
    kontinent: VolkKontinent.suedamerika,
    sprache: 'Asháninka',
    sprachfamilie: 'Arawak',
    sprecher: 'ca. 73.600 (2017)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Eines der größten indigenen Völker des peruanischen Amazonasgebiets; '
        'Gartenbau mit Maniok, Jagd und Fischfang.',
    lat: -11.93,
    lon: -73.93,
    glottocode: 'asha1243',
    wikiTitel: 'Asháninka',
    weltbild:
        'Die Welt ist nach der Überlieferung in mehrere Ebenen gegliedert, '
        'bewohnt von guten und schädlichen Wesen. Heiler nutzen Gesänge und '
        'Pflanzen, um das Gleichgewicht herzustellen.',
    naturwissen:
        'Gemeinden in Brasilien forsten Flächen auf und züchten Fische, um '
        'ihr Gebiet nachhaltig zu nutzen.',
    quellen: '$_qGlotWiki, Wikidata',
  ),
  Volk(
    id: 'mapuche',
    name: 'Mapuche',
    eigenbezeichnung: 'Mapuche („Menschen der Erde“)',
    region: 'Araukanien und Patagonien',
    laender: 'Chile, Argentinien',
    kontinent: VolkKontinent.suedamerika,
    sprache: 'Mapudungun',
    sprachfamilie: 'Araukanisch (isoliert)',
    sprecher: 'unbekannt',
    gefaehrdung: VolkGefaehrdung.starkBedroht,
    lebensweise:
        'Bauern und Viehzüchter auf dem Land, viele leben heute in Santiago '
        'und anderen Städten. Landrechte sind ein zentrales Anliegen.',
    lat: -38.74,
    lon: -71.28,
    glottocode: 'mapu1245',
    wikiTitel: 'Mapuche',
    weltbild: 'Die Machi, meist Frauen, sind Heilerinnen und spirituelle '
        'Mittlerinnen; der Ritualpfahl rewe verbindet Erde und Himmel. Beim '
        'Ngillatun bittet die Gemeinschaft um Fruchtbarkeit und Ausgleich.',
    naturwissen:
        'Die Machi kennen zahlreiche Heilpflanzen der Wälder Südchiles; der '
        'Canelo-Baum (foye) gilt als heilig.',
    quellen: '$_qGlotWiki; $_qWikt',
    gruss: VolkWort('Mari mari', 'Hallo', 'MA-ri MA-ri'),
    woerter: [
      VolkWort('ko', 'Wasser', 'ko'),
      VolkWort('mapu', 'Land, Erde', 'MA-pu'),
      VolkWort('che', 'Mensch, Menschen', 'tsche'),
    ],
  ),
  Volk(
    id: 'kogi',
    name: 'Kogi',
    eigenbezeichnung: 'Kággaba',
    region: 'Sierra Nevada de Santa Marta',
    laender: 'Kolumbien',
    kontinent: VolkKontinent.suedamerika,
    sprache: 'Kogi (Cogui)',
    sprachfamilie: 'Chibcha',
    sprecher: 'ca. 9.900 (2004)',
    gefaehrdung: VolkGefaehrdung.bedroht,
    lebensweise:
        'Kleinbauern in Dörfern verschiedener Höhenstufen; die meisten '
        'sprechen überwiegend Kogi.',
    lat: 10.95,
    lon: -73.8,
    glottocode: 'cogu1240',
    wikiTitel: 'Kogi',
    weltbild:
        'Die Kogi sehen sich als „ältere Geschwister“, die das Gleichgewicht '
        'der Welt hüten. Die Mamos, geistliche Führer, durchlaufen eine '
        'jahrelange Ausbildung.',
    naturwissen:
        'Das Gebirge reicht vom Meer bis zu vergletscherten Gipfeln; die '
        'Kogi nutzen und beobachten diese Höhenstufen und deren Wasserkreislauf '
        'genau.',
    quellen: '$_qGlotWiki, Wikipedia (en)',
  ),
];
