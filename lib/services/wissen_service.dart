// WissenService -- the app side of the "Gedächtnis der Bibliothek".
//
// Interface for every area of the app (all calls go to the worker routes
// /api/wissen/*, documented in workers/src/routes/wissen.js):
//
//   WissenService.instance.suche(q, welt: ...)        -> WissenSuche
//   WissenService.instance.frage(frage, welt: ...)    -> WissenAntwort
//   WissenService.instance.begriff(name)              -> WissenBegriffDetails
//   WissenService.instance.begriffeVon(tabelle, id)   -> List<WissenBegriff>
//   WissenService.instance.bruecken(tabelle, id)      -> List<WissenTreffer>
//   WissenService.instance.brueckenText(text, welt)   -> List<WissenTreffer>
//   WissenService.instance.erklaeren(begriff, ...)    -> WissenErklaerung
//   WissenService.instance.zusammenfassung(titel, t)  -> WissenZusammenfassung
//   WissenService.instance.lernfragen(titel, text)    -> List<Lernfrage>
//   WissenService.instance.beleg(aussage)             -> BelegInfo
//   WissenService.instance.luecken()                  -> admin gap list
//
// Personal data stays on the phone (SharedPreferences), visible and deletable:
//   WissenVerlauf  -- where the user was last, per world
//   Lernkarten     -- questions that come back like index cards
//
// Errors are thrown as WissenFehler with a German text that says what to do.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../widgets/beleg_staerke.dart';
import 'admin_api_client.dart';

class WissenFehler implements Exception {
  const WissenFehler(this.text);
  final String text;
  @override
  String toString() => text;
}

const _weltNamen = {
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};

/// World of a book of the library, by its category; the worker uses the
/// same table (BUCH_WELT in workers/src/lib/wissen.js).
String buchWelt(Object? category) =>
    switch ('${category ?? ''}'.toLowerCase()) {
      'cia' || 'geschichte' || 'wissenschaft' => 'materie',
      'hermetik' || 'alchemie' || 'macht' || 'geheimbuende' => 'vorhang',
      'mystik' || 'spiritualitaet' || 'meditation' => 'energie',
      _ => 'ursprung',
    };

/// "Materie", "Energie" ... for a world key; empty for unknown keys.
String weltName(String? welt) => _weltNamen[welt] ?? '';

/// Where a passage lives in the app.
class WissenOrt {
  const WissenOrt({required this.art, this.id, this.code, this.url});

  /// vorhang_modul | ursprung_modul | buch | artikel | thema | zeitleiste |
  /// symbol | web | lokal | app (entry of the search register)
  final String art;
  final String? id;
  final String? code;
  final String? url;

  factory WissenOrt.fromJson(Object? json) {
    final m = json is Map ? json : const {};
    String? s(String k) {
      final v = m[k]?.toString();
      return v == null || v.isEmpty ? null : v;
    }

    return WissenOrt(
      art: s('art') ?? 'artikel',
      id: s('id'),
      code: s('code'),
      url: s('url'),
    );
  }

  Map<String, dynamic> toJson() => {
        'art': art,
        if (id != null) 'id': id,
        if (code != null) 'code': code,
        if (url != null) 'url': url,
      };

  /// Short German word for the kind of place.
  String get artName => switch (art) {
        'vorhang_modul' || 'ursprung_modul' => 'Lektion',
        'buch' => 'Buch',
        'thema' => 'Vier Blickwinkel',
        'zeitleiste' => 'Zeitleiste',
        'symbol' => 'Symbol',
        'web' => 'Offene Quelle',
        'lokal' => 'Wissen',
        'app' => 'In der App',
        _ => 'Artikel',
      };
}

class WissenTreffer {
  const WissenTreffer({
    required this.titel,
    required this.welt,
    required this.ort,
    this.id,
    this.auszug = '',
    this.quelleUrl,
    this.beleg,
    this.aehnlichkeit,
  });

  final int? id;
  final String welt;
  final String titel;
  final WissenOrt ort;
  final String auszug;
  final String? quelleUrl;
  final BelegInfo? beleg;
  final double? aehnlichkeit;

  factory WissenTreffer.fromJson(Map<String, dynamic> j) => WissenTreffer(
        id: (j['id'] as num?)?.toInt(),
        welt: (j['welt'] ?? '').toString(),
        titel: (j['titel'] ?? '').toString(),
        ort: WissenOrt.fromJson(j['ort']),
        auszug: (j['auszug'] ?? '').toString(),
        quelleUrl: j['quelle_url']?.toString(),
        beleg: BelegInfo.fromJson(j['beleg']),
        aehnlichkeit: (j['aehnlichkeit'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'welt': welt,
        'titel': titel,
        'ort': ort.toJson(),
        'auszug': auszug,
        if (quelleUrl != null) 'quelle_url': quelleUrl,
        if (beleg != null) 'beleg': beleg!.toJson(),
      };

  /// "Vorhang · Lektion" or "Offene Quelle".
  String get herkunft {
    final w = weltName(welt);
    return w.isEmpty ? ort.artName : '$w · ${ort.artName}';
  }
}

List<WissenTreffer> trefferListe(Object? json) => [
      if (json is List)
        for (final t in json)
          if (t is Map) WissenTreffer.fromJson(Map<String, dynamic>.from(t)),
    ];

class WissenSuche {
  const WissenSuche(this.treffer, {this.nachBedeutung = true});
  final List<WissenTreffer> treffer;

  /// False when the worker could only search by words.
  final bool nachBedeutung;
}

class WissenSatz {
  const WissenSatz(this.text, this.quellen);
  final String text;

  /// 1-based numbers into [WissenAntwort.fundstellen].
  final List<int> quellen;
}

class WissenAntwort {
  const WissenAntwort({
    required this.nichts,
    required this.saetze,
    required this.fundstellen,
    this.beleg,
  });

  /// True: "Dazu steht in der Bibliothek nichts."
  final bool nichts;
  final List<WissenSatz> saetze;
  final List<WissenTreffer> fundstellen;
  final BelegInfo? beleg;

  factory WissenAntwort.fromJson(Map<String, dynamic> j) => WissenAntwort(
        nichts: j['nichts'] == true,
        saetze: [
          for (final s in (j['saetze'] as List? ?? const []))
            if (s is Map)
              WissenSatz(
                (s['text'] ?? '').toString(),
                [
                  for (final n in (s['quellen'] as List? ?? const []))
                    if (n is num) n.toInt(),
                ],
              ),
        ],
        fundstellen: trefferListe(j['fundstellen']),
        beleg: BelegInfo.fromJson(j['beleg']),
      );
}

class WissenBegriff {
  const WissenBegriff({
    required this.name,
    this.art = 'begriff',
    this.beschreibung = '',
    this.welten = const [],
    this.anzahl = 0,
  });

  final String name;
  final String art;
  final String beschreibung;
  final List<String> welten;
  final int anzahl;

  factory WissenBegriff.fromJson(Map<String, dynamic> j) => WissenBegriff(
        name: (j['name'] ?? '').toString(),
        art: (j['art'] ?? 'begriff').toString(),
        beschreibung: (j['beschreibung'] ?? '').toString(),
        welten: [for (final w in (j['welten'] as List? ?? const [])) '$w'],
        anzahl: (j['anzahl'] as num?)?.toInt() ??
            (j['gewicht'] as num?)?.toInt() ??
            0,
      );

  String get artName => switch (art) {
        'person' => 'Person',
        'firma' => 'Firma oder Gruppe',
        'ort' => 'Ort',
        'ereignis' => 'Ereignis',
        _ => 'Begriff',
      };
}

class WissenBegriffDetails {
  const WissenBegriffDetails({
    required this.begriff,
    required this.fundstellen,
    required this.verbunden,
  });

  /// Null when the term is not in the graph yet; then [fundstellen] are the
  /// closest passages by meaning.
  final WissenBegriff? begriff;
  final List<WissenTreffer> fundstellen;
  final List<WissenBegriff> verbunden;
}

class WissenErklaerung {
  const WissenErklaerung({
    required this.begriff,
    required this.erklaerung,
    required this.herkunft,
    required this.querverweise,
    this.verbunden = const [],
    this.beleg,
  });

  final String begriff;
  final String erklaerung;
  final String herkunft;
  final List<WissenTreffer> querverweise;
  final List<WissenBegriff> verbunden;
  final BelegInfo? beleg;
}

class Kernaussage {
  const Kernaussage(this.text, this.absaetze);
  final String text;

  /// 1-based paragraph numbers of the chapter.
  final List<int> absaetze;
}

class WissenZusammenfassung {
  const WissenZusammenfassung(this.kernaussagen, this.absaetze);
  final List<Kernaussage> kernaussagen;

  /// The paragraphs as the worker numbered them, for showing the "Fundstelle".
  final List<String> absaetze;
}

class Lernfrage {
  const Lernfrage(this.frage, this.antwort, this.absatz);
  final String frage;
  final String antwort;
  final int absatz;
}

class WissenLuecke {
  const WissenLuecke(this.frage, this.welt, this.anzahl, this.letzte);
  final String frage;
  final String? welt;
  final int anzahl;
  final DateTime? letzte;
}

class WissenService {
  WissenService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _base = baseUrl ?? ApiConfig.workerUrl;

  static final WissenService instance = WissenService();

  final http.Client _client;
  final String _base;

  static const _timeout = Duration(seconds: 40);

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final res = await _client.get(Uri.parse('$_base$path')).timeout(_timeout);
      return _decode(res);
    } on WissenFehler {
      rethrow;
    } catch (e) {
      throw _netz(e);
    }
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$_base$path'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      return _decode(res);
    } on WissenFehler {
      rethrow;
    } catch (e) {
      throw _netz(e);
    }
  }

  static WissenFehler _netz(Object e) {
    final t = e.toString().toLowerCase();
    if (t.contains('timeout')) {
      return const WissenFehler(
          'Die Bibliothek antwortet gerade nicht. Bitte gleich noch einmal versuchen.');
    }
    return const WissenFehler(
        'Keine Verbindung zur Bibliothek. Bitte prüfe dein Internet und versuche es noch einmal.');
  }

  static Map<String, dynamic> _decode(http.Response res) {
    Map<String, dynamic> body = const {};
    try {
      final d = jsonDecode(utf8.decode(res.bodyBytes));
      if (d is Map) body = Map<String, dynamic>.from(d);
    } catch (_) {
      // Not JSON: handled below.
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = body['error']?.toString();
    if (res.statusCode == 429) {
      throw const WissenFehler(
          'Gerade zu viele Anfragen. Bitte warte einen Moment.');
    }
    throw WissenFehler(msg == null || msg.isEmpty
        ? 'Die Bibliothek konnte das gerade nicht beantworten. Bitte noch einmal versuchen.'
        : msg);
  }

  static String _q(String s) => Uri.encodeQueryComponent(s);

  Future<WissenSuche> suche(String q, {String? welt, int anzahl = 10}) async {
    final j = await _get(
        '/api/wissen/suche?q=${_q(q)}&n=$anzahl${welt == null ? '' : '&welt=$welt'}');
    return WissenSuche(trefferListe(j['treffer']),
        nachBedeutung: j['art'] != 'stichwort');
  }

  Future<WissenAntwort> frage(String frage, {String? welt}) async =>
      WissenAntwort.fromJson(await _post('/api/wissen/frage', {
        'frage': frage,
        if (welt != null) 'welt': welt,
      }));

  Future<WissenBegriffDetails> begriff(String name) async {
    final j = await _get('/api/wissen/begriff?name=${_q(name)}');
    final b = j['begriff'];
    return WissenBegriffDetails(
      begriff: b is Map
          ? WissenBegriff.fromJson(Map<String, dynamic>.from(b))
          : null,
      fundstellen: trefferListe(j['fundstellen']),
      verbunden: [
        for (final v in (j['verbunden'] as List? ?? const []))
          if (v is Map) WissenBegriff.fromJson(Map<String, dynamic>.from(v)),
      ],
    );
  }

  Future<List<WissenBegriff>> begriffeVon(String tabelle, String id) async {
    final j =
        await _get('/api/wissen/begriffe?tabelle=${_q(tabelle)}&id=${_q(id)}');
    return [
      for (final v in (j['begriffe'] as List? ?? const []))
        if (v is Map) WissenBegriff.fromJson(Map<String, dynamic>.from(v)),
    ];
  }

  Future<List<WissenTreffer>> bruecken(String tabelle, String id) async =>
      trefferListe((await _get(
              '/api/wissen/bruecken?tabelle=${_q(tabelle)}&id=${_q(id)}'))[
          'treffer']);

  Future<List<WissenTreffer>> brueckenText(String text, String welt) async =>
      trefferListe((await _post('/api/wissen/bruecken', {
        'text': text.length > 1500 ? text.substring(0, 1500) : text,
        'welt': welt,
      }))['treffer']);

  Future<WissenErklaerung> erklaeren(String begriff,
      {String kontext = '', String? welt}) async {
    final j = await _post('/api/wissen/erklaeren', {
      'begriff': begriff,
      'kontext': kontext.length > 800 ? kontext.substring(0, 800) : kontext,
      if (welt != null) 'welt': welt,
    });
    final b = j['begriff'];
    return WissenErklaerung(
      begriff: b is Map ? (b['name'] ?? begriff).toString() : begriff,
      erklaerung: (j['erklaerung'] ?? '').toString(),
      herkunft: (j['herkunft'] ?? '').toString(),
      querverweise: trefferListe(j['querverweise']),
      verbunden: [
        for (final v in (j['verbunden'] as List? ?? const []))
          if (v is Map) WissenBegriff.fromJson(Map<String, dynamic>.from(v)),
      ],
      beleg: BelegInfo.fromJson(j['beleg']),
    );
  }

  /// With [tabelle] and [id] of an indexed source the server reads the text
  /// itself and may share the result; otherwise [text] is used, uncached.
  Future<WissenZusammenfassung> zusammenfassung(String titel, String text,
      {String? tabelle, String? id}) async {
    final j = await _post('/api/wissen/zusammenfassung', {
      'titel': titel,
      'text': text,
      if (tabelle != null && id != null) ...{'tabelle': tabelle, 'id': id},
    });
    return WissenZusammenfassung(
      [
        for (final k in (j['kernaussagen'] as List? ?? const []))
          if (k is Map)
            Kernaussage((k['text'] ?? '').toString(), [
              for (final n in (k['absaetze'] as List? ?? const []))
                if (n is num) n.toInt(),
            ]),
      ],
      [for (final a in (j['absaetze'] as List? ?? const [])) '$a'],
    );
  }

  Future<List<Lernfrage>> lernfragen(String titel, String text,
      {String? tabelle, String? id}) async {
    final j = await _post('/api/wissen/lernfragen', {
      'titel': titel,
      'text': text,
      if (tabelle != null && id != null) ...{'tabelle': tabelle, 'id': id},
    });
    return [
      for (final f in (j['fragen'] as List? ?? const []))
        if (f is Map)
          Lernfrage(
              (f['frage'] ?? '').toString(),
              (f['antwort'] ?? '').toString(),
              (f['absatz'] as num?)?.toInt() ?? 1),
    ];
  }

  Future<BelegInfo?> beleg(String aussage, {String quelle = ''}) async =>
      BelegInfo.fromJson((await _post('/api/wissen/beleg', {
        'aussage': aussage,
        'quelle': quelle,
      }))['beleg']);

  /// Size of the memory: passages, passages with meaning, terms.
  Future<Map<String, int>> stand() async {
    final j = await _get('/api/wissen/stand');
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return {
      'abschnitte': n('abschnitte'),
      'eingebettet': n('eingebettet'),
      'begriffe': n('begriffe'),
    };
  }

  /// Admin with full rights: runs one step of the indexer right away.
  Future<void> jetztIndexieren() async {
    await AdminApiClient.instance.postJson('/api/wissen/index', body: const {});
  }

  /// Admin only: questions the library could not answer, most asked first.
  Future<List<WissenLuecke>> luecken() async {
    final j = await AdminApiClient.instance.getJson('/api/wissen/luecken');
    return [
      for (final l in (j['luecken'] as List? ?? const []))
        if (l is Map)
          WissenLuecke(
            (l['frage'] ?? '').toString(),
            l['welt']?.toString(),
            (l['anzahl'] as num?)?.toInt() ?? 1,
            DateTime.tryParse('${l['letzte']}'),
          ),
    ];
  }
}

// ── Where the user was last (only on the phone) ─────────────────────────────

class WissenZuletzt {
  const WissenZuletzt(this.titel, this.ort, this.zeit);
  final String titel;
  final WissenOrt ort;
  final DateTime zeit;
}

class WissenVerlauf {
  WissenVerlauf._();

  static String _key(String welt) => 'wissen_zuletzt_$welt';

  /// Remembers the page a user opened (lesson, book, article ...).
  static Future<void> merken(String welt, String titel, WissenOrt ort) async {
    if (titel.trim().isEmpty || !_weltNamen.containsKey(welt)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(welt),
      jsonEncode({
        'titel': titel.trim(),
        'ort': ort.toJson(),
        'zeit': DateTime.now().toIso8601String(),
      }),
    );
  }

  static Future<WissenZuletzt?> zuletzt(String welt) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(welt));
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return WissenZuletzt(
        (j['titel'] ?? '').toString(),
        WissenOrt.fromJson(j['ort']),
        DateTime.tryParse('${j['zeit']}') ?? DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> loeschen() async {
    final prefs = await SharedPreferences.getInstance();
    for (final w in _weltNamen.keys) {
      await prefs.remove(_key(w));
    }
  }
}

// ── Index cards (only on the phone) ─────────────────────────────────────────

class Lernkarte {
  const Lernkarte({
    required this.id,
    required this.frage,
    required this.antwort,
    required this.titel,
    required this.welt,
    required this.ort,
    required this.stufe,
    required this.faellig,
  });

  final String id;
  final String frage;
  final String antwort;

  /// Page the card comes from.
  final String titel;
  final String welt;
  final WissenOrt ort;

  /// 0 = new; higher = known for longer.
  final int stufe;
  final DateTime faellig;

  Lernkarte mit({required int stufe, required DateTime faellig}) => Lernkarte(
        id: id,
        frage: frage,
        antwort: antwort,
        titel: titel,
        welt: welt,
        ort: ort,
        stufe: stufe,
        faellig: faellig,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'frage': frage,
        'antwort': antwort,
        'titel': titel,
        'welt': welt,
        'ort': ort.toJson(),
        'stufe': stufe,
        'faellig': faellig.toIso8601String(),
      };

  factory Lernkarte.fromJson(Map<String, dynamic> j) => Lernkarte(
        id: (j['id'] ?? '').toString(),
        frage: (j['frage'] ?? '').toString(),
        antwort: (j['antwort'] ?? '').toString(),
        titel: (j['titel'] ?? '').toString(),
        welt: (j['welt'] ?? '').toString(),
        ort: WissenOrt.fromJson(j['ort']),
        stufe: (j['stufe'] as num?)?.toInt() ?? 0,
        faellig: DateTime.tryParse('${j['faellig']}') ?? DateTime.now(),
      );
}

class Lernkarten {
  Lernkarten._();

  static const _key = 'wissen_lernkarten_v1';

  /// Days until a card comes back, per level (like a card box).
  static const abstaende = [1, 3, 7, 14, 30, 60];

  /// Known: one level up and a longer pause. Not known: back to the start,
  /// tomorrow again.
  static Lernkarte bewertet(Lernkarte k, bool gewusst, DateTime jetzt) {
    final stufe =
        gewusst ? (k.stufe + 1).clamp(0, abstaende.length - 1).toInt() : 0;
    final tage = gewusst ? abstaende[stufe] : 1;
    final tag = DateTime(jetzt.year, jetzt.month, jetzt.day);
    return k.mit(stufe: stufe, faellig: tag.add(Duration(days: tage)));
  }

  static Future<List<Lernkarte>> alle() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      return [
        for (final k in jsonDecode(raw) as List)
          Lernkarte.fromJson(Map<String, dynamic>.from(k as Map)),
      ];
    } catch (_) {
      return [];
    }
  }

  static Future<void> _speichern(List<Lernkarte> karten) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode([for (final k in karten) k.toJson()]));
  }

  /// Due cards, oldest first; optionally of one world.
  static Future<List<Lernkarte>> faellige(
      {String? welt, DateTime? jetzt}) async {
    final now = jetzt ?? DateTime.now();
    return (await alle())
        .where(
            (k) => !k.faellig.isAfter(now) && (welt == null || k.welt == welt))
        .toList()
      ..sort((a, b) => a.faellig.compareTo(b.faellig));
  }

  /// Adds the questions of one page; a question already there is skipped.
  /// New cards are due right away. Returns how many were added.
  static Future<int> hinzufuegen(
    List<Lernfrage> fragen, {
    required String titel,
    required String welt,
    required WissenOrt ort,
  }) async {
    final karten = await alle();
    final da = {for (final k in karten) k.frage.trim().toLowerCase()};
    var n = 0;
    final jetzt = DateTime.now();
    for (final f in fragen) {
      final key = f.frage.trim().toLowerCase();
      if (key.isEmpty || da.contains(key)) continue;
      da.add(key);
      karten.add(Lernkarte(
        id: '${jetzt.microsecondsSinceEpoch}_$n',
        frage: f.frage,
        antwort: f.antwort,
        titel: titel,
        welt: welt,
        ort: ort,
        stufe: 0,
        faellig: jetzt,
      ));
      n++;
    }
    await _speichern(karten);
    return n;
  }

  static Future<void> bewerten(String id, bool gewusst) async {
    final jetzt = DateTime.now();
    await _speichern([
      for (final k in await alle())
        k.id == id ? bewertet(k, gewusst, jetzt) : k,
    ]);
  }

  static Future<void> loeschen(String id) async => _speichern([
        for (final k in await alle())
          if (k.id != id) k
      ]);

  static Future<void> alleLoeschen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
