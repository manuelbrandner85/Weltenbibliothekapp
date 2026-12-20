// Complete books: text, pictures and where the reader stopped.
//
// * A text is fetched once from `<pagesBase>/buecher/texte/<id>.json`, checked,
//   and then kept on the phone for good. Cloudflare Pages answers unknown
//   paths with the app's index.html and status 200, so the content decides,
//   not the status.
// * Files are written next to their final name and renamed at the end. A
//   broken file is thrown away and fetched again.
// * Parsing runs in its own isolate, a book has up to 2.7 million characters.
// * The place in a book is chapter + character, never a page number: it stays
//   right when the letters get bigger.

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/buecher/buch_katalog.dart';
import '../widgets/cinematic/wb_remote_asset.dart';
import 'achievement_service.dart';
import 'mitnahme/mitnahme_signal.dart';

/// One paragraph, heading, verse, quote or note.
class BuchBlock {
  const BuchBlock(this.art, this.text, [this.kursiv = const []]);

  /// 'p', 'h', 'v', 'q' or 'n'.
  final String art;
  final String text;

  /// Start and end of every emphasised part, one after the other.
  final List<int> kursiv;
}

class BuchKapitel {
  const BuchKapitel({
    required this.titel,
    required this.ebene,
    required this.bloecke,
    required this.start,
    required this.zeichen,
  });

  final String titel;

  /// 1 = part or chapter, 2 = chapter below a part.
  final int ebene;
  final List<BuchBlock> bloecke;

  /// Characters of the book before this chapter.
  final int start;

  /// Length: every block counts its text plus one for its end.
  final int zeichen;
}

class BuchInhalt {
  const BuchInhalt({
    required this.id,
    required this.titel,
    this.untertitel = '',
    this.autor = '',
    this.uebersetzer = '',
    this.jahr = '',
    this.quelle = '',
    this.quelleUrl = '',
    required this.zeichen,
    required this.kapitel,
    this.fassung = 1,
  });

  final String id;
  final String titel;
  final String untertitel;
  final String autor;
  final String uebersetzer;
  final String jahr;
  final String quelle;
  final String quelleUrl;
  final int zeichen;
  final List<BuchKapitel> kapitel;

  /// Counts up when the text was corrected, see [korrigierteBuecher].
  final int fassung;

  /// How far [kapitel]/[zeichen] is into the book, 0 to 1.
  double anteil(int kapitel, int zeichen) {
    if (kapitel < 0 || this.zeichen <= 0) return 0;
    final k = this.kapitel[math.min(kapitel, this.kapitel.length - 1)];
    return ((k.start + math.min(zeichen, k.zeichen)) / this.zeichen)
        .clamp(0.0, 1.0);
  }

  /// The place at [anteil] of the whole book.
  BuchStelle stelleBei(double anteil) {
    final ziel = (anteil.clamp(0.0, 1.0) * zeichen).floor();
    for (var i = kapitel.length - 1; i >= 0; i--) {
      if (kapitel[i].start <= ziel) {
        return BuchStelle(
            i,
            math.min(
                ziel - kapitel[i].start, math.max(0, kapitel[i].zeichen - 1)));
      }
    }
    return const BuchStelle(0, 0);
  }

  factory BuchInhalt.fromJson(Map<String, dynamic> json) {
    String s(String key) => (json[key] ?? '').toString().trim();
    final kapitel = <BuchKapitel>[];
    var start = 0;
    for (final raw in json['chapters'] as List) {
      final k = raw as Map<String, dynamic>;
      final bloecke = <BuchBlock>[];
      var laenge = 0;
      for (final b in (k['blocks'] as List? ?? const [])) {
        final block = b as Map<String, dynamic>;
        final roh = (block['x'] ?? '').toString().trim();
        if (roh.isEmpty) continue;
        final (text, kursiv) = leseAuszeichnung(roh);
        if (text.isEmpty) continue;
        final art = block['t']?.toString() ?? 'p';
        bloecke.add(BuchBlock(
          const {'p', 'h', 'v', 'q', 'n'}.contains(art) ? art : 'p',
          text,
          kursiv,
        ));
        laenge += text.length + 1;
      }
      final titel = leseAuszeichnung((k['title'] ?? '').toString().trim()).$1;
      if (bloecke.isEmpty && titel.isEmpty) continue;
      kapitel.add(BuchKapitel(
        titel: titel,
        ebene: k['level'] == 2 ? 2 : 1,
        bloecke: bloecke,
        start: start,
        zeichen: laenge,
      ));
      start += laenge;
    }
    if (start == 0) throw const FormatException('book without text');
    return BuchInhalt(
      id: s('id'),
      titel: s('title'),
      untertitel: s('subtitle'),
      autor: s('author'),
      uebersetzer: s('translator'),
      jahr: s('year'),
      quelle: s('source'),
      quelleUrl: s('sourceUrl'),
      zeichen: start,
      kapitel: kapitel,
      fassung: json['rev'] is int ? json['rev'] as int : 1,
    );
  }
}

final _auszeichnung = RegExp(r'\*(?![\s)*])([^*]+?)(?<!\s)\*');

/// Plain text of [x] and the ranges that were written between asterisks.
/// A single asterisk (footnote sign) stays what it is.
(String, List<int>) leseAuszeichnung(String x) {
  if (!x.contains('*')) return (x, const []);
  final text = StringBuffer();
  final kursiv = <int>[];
  var ab = 0;
  for (final m in _auszeichnung.allMatches(x)) {
    text.write(x.substring(ab, m.start));
    kursiv.add(text.length);
    text.write(m[1]);
    kursiv.add(text.length);
    ab = m.end;
  }
  text.write(x.substring(ab));
  return (text.toString(), kursiv);
}

/// Runs in an isolate. Throws a [FormatException] for anything but a book.
BuchInhalt leseBuch(Uint8List bytes) {
  final json = jsonDecode(utf8.decode(bytes));
  if (json is! Map<String, dynamic> || json['chapters'] is! List) {
    throw const FormatException('not a book');
  }
  return BuchInhalt.fromJson(json);
}

/// A place in a book that does not depend on the size of the letters.
class BuchStelle {
  const BuchStelle(this.kapitel, this.zeichen);

  final int kapitel;

  /// Character within the chapter.
  final int zeichen;

  @override
  bool operator ==(Object other) =>
      other is BuchStelle &&
      other.kapitel == kapitel &&
      other.zeichen == zeichen;

  @override
  int get hashCode => Object.hash(kapitel, zeichen);
}

class BuchStand {
  const BuchStand({
    required this.id,
    required this.stelle,
    required this.anteil,
    required this.zeit,
  });

  final String id;
  final BuchStelle stelle;
  final double anteil;
  final DateTime zeit;

  /// "0 %" would look like not started.
  String get prozent => '${math.max(1, (anteil * 100).round())} %';
}

class BuchLesezeichen {
  const BuchLesezeichen(this.stelle, this.text);

  final BuchStelle stelle;

  /// First words at that place.
  final String text;
}

/// Paper and letters, the same for all books.
class LeseEinstellung {
  const LeseEinstellung({this.stufe = 2, this.papier = 'hell'});

  static const groessen = [16.0, 17.5, 19.0, 21.0, 23.5, 26.5, 30.0];

  final int stufe;

  /// 'hell', 'sepia' or 'nacht'.
  final String papier;

  double get groesse => groessen[stufe];

  LeseEinstellung copyWith({int? stufe, String? papier}) => LeseEinstellung(
        stufe: (stufe ?? this.stufe).clamp(0, groessen.length - 1),
        papier: papier ?? this.papier,
      );
}

/// Books that were put into today's spelling after they had been delivered
/// (`tools/buecher/schreibung.py`, the same list as there).
const korrigierteBuecher = {
  'buddha_1',
  'buddha_2',
  'buddha_3',
  'darwin_arten',
  'edda_simrock',
  'golther_mythologie',
  'grimm_maerchen_1',
  'grimm_maerchen_2',
  'grimm_sagen',
  'humboldt_reise_1',
  'humboldt_reise_2',
  'humboldt_reise_3',
  'humboldt_reise_4',
  'kant_frieden',
  'kneipp_leben',
  'nibelungenlied',
  'nietzsche_jenseits',
  'nietzsche_zarathustra',
  'schopenhauer_aphorismen',
  'soldan_hexen_2',
  'steiner_freiheit',
};
const buchFassung = 2;

/// Something went wrong, in words for the reader.
class BuchFehler implements Exception {
  const BuchFehler(this.meldung);

  static const keinNetz = BuchFehler(
      'Das Buch ließ sich nicht laden. Bitte prüfe deine Internetverbindung.');
  static const nochNichtDa = BuchFehler(
      'Dieses Buch ist gerade nicht abrufbar. Bitte versuche es später noch '
      'einmal.');

  final String meldung;

  @override
  String toString() => meldung;
}

class BuecherService {
  BuecherService({
    http.Client? client,
    Future<Directory> Function()? ordner,
    this.basis = '${WBRemoteAsset.pagesBase}/buecher',
  })  : _client = client ?? http.Client(),
        _ordner = ordner ?? getApplicationDocumentsDirectory;

  /// Tests and pictures put their own one here.
  static BuecherService instance = BuecherService();

  final http.Client _client;
  final Future<Directory> Function() _ordner;
  final String basis;

  final Map<String, BuchInhalt> _offen = {};
  final Map<String, Future<BuchInhalt>> _laeuft = {};
  final Map<String, ValueNotifier<double>> _fortschritt = {};

  /// 0 to 1 while [laden] fetches the book.
  ValueListenable<double> fortschritt(String id) =>
      _fortschritt.putIfAbsent(id, () => ValueNotifier(0));

  // ── Texts ─────────────────────────────────────────────────────────────────

  /// The text from the phone, otherwise from the network. Throws [BuchFehler].
  Future<BuchInhalt> laden(String id) {
    final offen = _offen[id];
    if (offen != null) return Future.value(offen);
    return _laeuft.putIfAbsent(id, () async {
      try {
        final buch = await _neueste(id);
        // The last two books stay open, more would only cost memory.
        _offen.remove(id);
        _offen[id] = buch;
        while (_offen.length > 2) {
          _offen.remove(_offen.keys.first);
        }
        return buch;
      } finally {
        // ignore: unawaited_futures
        _laeuft.remove(id);
      }
    });
  }

  /// The copy on the phone, unless the book was corrected since then. Without
  /// a connection the old copy stays readable.
  Future<BuchInhalt> _neueste(String id) async {
    final alt = await _vomHandy(id);
    if (alt == null) return _ausDemNetz(id);
    final gebraucht = korrigierteBuecher.contains(id) ? buchFassung : 1;
    if (alt.fassung >= gebraucht) return alt;
    try {
      return await _ausDemNetz(id);
    } on BuchFehler {
      return alt;
    }
  }

  Future<bool> istAufDemHandy(String id) async {
    final datei = await _datei('$id.json');
    return datei != null && await datei.exists();
  }

  /// Ids of all books that can be read without internet.
  Future<Set<String>> aufDemHandy() async {
    final ids = <String>{};
    for (final b in buchKatalog) {
      if (await istAufDemHandy(b.id)) ids.add(b.id);
    }
    return ids;
  }

  /// Bytes the stored text of one book takes on this phone; 0 when not there.
  Future<int> groesseAufDemHandy(String id) async {
    try {
      final datei = await _datei('$id.json');
      if (datei == null || !await datei.exists()) return 0;
      return await datei.length();
    } catch (_) {
      return 0;
    }
  }

  /// Frees the space; place and bookmarks are kept.
  Future<void> vomHandyEntfernen(String id) async {
    _offen.remove(id);
    final datei = await _datei('$id.json');
    if (datei != null && await datei.exists()) await datei.delete();
  }

  Future<BuchInhalt?> _vomHandy(String id) async {
    final datei = await _datei('$id.json');
    if (datei == null || !await datei.exists()) return null;
    try {
      return await compute(leseBuch, await datei.readAsBytes());
    } catch (e) {
      debugPrint('book $id on disk is broken: $e');
      try {
        await datei.delete();
      } on FileSystemException {
        // The new copy replaces it anyway.
      }
      return null;
    }
  }

  Future<BuchInhalt> _ausDemNetz(String id) async {
    final stand = fortschritt(id) as ValueNotifier<double>;
    stand.value = 0;
    final Uint8List bytes;
    try {
      bytes = await _holen('$basis/texte/$id.json', (geladen, gesamt) {
        // Compressed answers do not tell their real length.
        final ziel = gesamt ?? (buchMitId(id)?.zeichen ?? 600000) * 1.08;
        stand.value = math.min(0.99, geladen / ziel);
      }, pruefe: _istJson);
    } on BuchFehler {
      rethrow;
    } catch (e) {
      debugPrint('book $id: $e');
      throw BuchFehler.keinNetz;
    }
    final BuchInhalt buch;
    try {
      buch = await compute(leseBuch, bytes);
    } catch (e) {
      debugPrint('book $id is no book: $e');
      throw BuchFehler.nochNichtDa;
    }
    await _schreiben('$id.json', bytes);
    stand.value = 1;
    return buch;
  }

  static bool _istJson(List<int> anfang) {
    // Skips a byte order mark and white space.
    for (final b in anfang) {
      if (const {0xEF, 0xBB, 0xBF, 0x20, 0x0A, 0x0D, 0x09}.contains(b)) {
        continue;
      }
      return b == 0x7B;
    }
    return false;
  }

  static bool _istWebp(List<int> a) =>
      a.length >= 12 &&
      a[0] == 0x52 && // RIFF....WEBP
      a[1] == 0x49 &&
      a[2] == 0x46 &&
      a[3] == 0x46 &&
      a[8] == 0x57 &&
      a[9] == 0x45 &&
      a[10] == 0x42 &&
      a[11] == 0x50;

  Future<Uint8List> _holen(
    String url,
    void Function(int geladen, int? gesamt) melde, {
    required bool Function(List<int> anfang) pruefe,
  }) async {
    final antwort = await _client
        .send(http.Request('GET', Uri.parse(url)))
        .timeout(const Duration(seconds: 30));
    if (antwort.statusCode != 200) throw BuchFehler.nochNichtDa;
    final gesamt = antwort.headers.containsKey('content-encoding')
        ? null
        : antwort.contentLength;
    final bytes = BytesBuilder(copy: false);
    await for (final teil
        in antwort.stream.timeout(const Duration(seconds: 30))) {
      bytes.add(teil);
      melde(bytes.length, gesamt == null || gesamt <= 0 ? null : gesamt);
    }
    final alles = bytes.takeBytes();
    if (!pruefe(alles)) throw BuchFehler.nochNichtDa;
    return alles;
  }

  /// Null where nothing can be stored (web, full or locked storage).
  Future<File?> _datei(String name) async {
    if (kIsWeb) return null;
    try {
      final ordner = Directory('${(await _ordner()).path}/buecher');
      if (!await ordner.exists()) await ordner.create(recursive: true);
      return File('${ordner.path}/$name');
    } catch (e) {
      debugPrint('book folder: $e');
      return null;
    }
  }

  Future<void> _schreiben(String name, Uint8List bytes) async {
    final datei = await _datei(name);
    if (datei == null) return;
    final teil = File('${datei.path}.teil');
    try {
      await teil.writeAsBytes(bytes, flush: true);
      await teil.rename(datei.path);
    } on FileSystemException catch (e) {
      // Reading still works, only without a copy on the phone.
      debugPrint('book file $name: $e');
      try {
        if (await teil.exists()) await teil.delete();
      } on FileSystemException {
        // Overwritten at the next attempt.
      }
    }
  }

  // ── Pictures ──────────────────────────────────────────────────────────────

  final Map<String, Future<Uint8List?>> _bilder = {};
  final Map<String, DateTime> _bildFehlt = {};

  /// A WebP below `buecher/`, for example `einband/manifest.webp`. Null while
  /// it is not there; the caller then draws the material itself.
  Future<Uint8List?> bild(String pfad) {
    final fehlt = _bildFehlt[pfad];
    if (fehlt != null &&
        DateTime.now().difference(fehlt) < const Duration(minutes: 1)) {
      return Future.value(null);
    }
    return _bilder.putIfAbsent(pfad, () async {
      final name = 'bild_${pfad.replaceAll('/', '_')}';
      try {
        final datei = await _datei(name);
        if (datei != null && await datei.exists()) {
          final bytes = await datei.readAsBytes();
          if (_istWebp(bytes)) return bytes;
        }
        final bytes =
            await _holen('$basis/$pfad', (_, __) {}, pruefe: _istWebp);
        await _schreiben(name, bytes);
        return bytes;
      } catch (_) {
        _bildFehlt[pfad] = DateTime.now();
        // ignore: unawaited_futures
        _bilder.remove(pfad);
        return null;
      }
    });
  }

  Future<ui.Image?>? _papier;

  /// The sheet all pages are printed on. Stays in memory, it is only one.
  Future<ui.Image?> papier() async {
    final bild = await (_papier ??= _papierLaden());
    if (bild == null) _papier = null;
    return bild;
  }

  Future<ui.Image?> _papierLaden() async {
    final bytes = await bild('papier.webp');
    if (bytes == null) return null;
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 1080);
      final frame = await codec.getNextFrame();
      codec.dispose();
      return frame.image;
    } catch (e) {
      debugPrint('book paper: $e');
      return null;
    }
  }

  // ── Place, bookmarks, favourites, look ────────────────────────────────────

  static const _standKey = 'buch_stand_';
  static const _zeichenKey = 'buch_zeichen_';
  static const _gemerktKey = 'buch_gemerkt';
  static const _lookKey = 'buch_einstellung';

  Future<BuchStand?> stand(String id) async =>
      _standAus(await SharedPreferences.getInstance(), id);

  static BuchStand? _standAus(SharedPreferences prefs, String id) {
    final roh = prefs.getString('$_standKey$id');
    if (roh == null) return null;
    try {
      final j = jsonDecode(roh) as Map<String, dynamic>;
      return BuchStand(
        id: id,
        stelle: BuchStelle(j['kapitel'] as int, j['zeichen'] as int),
        anteil: (j['anteil'] as num).toDouble().clamp(0.0, 1.0),
        zeit: DateTime.parse(j['zeit'] as String),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> merkeStand(String id, BuchStelle stelle, double anteil) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_standKey$id',
      jsonEncode({
        'kapitel': stelle.kapitel,
        'zeichen': stelle.zeichen,
        'anteil': anteil,
        'zeit': DateTime.now().toIso8601String(),
      }),
    );
    if (anteil >= 0.995) {
      for (final e in const ['buch_ganz', 'buecher_5']) {
        AchievementService().countDifferent(e, id).ignore();
      }
    }
  }

  /// Started books, the latest first.
  Future<List<BuchStand>> zuletzt({String? welt}) async {
    final prefs = await SharedPreferences.getInstance();
    final liste = [
      for (final b in buchKatalog)
        if (welt == null || b.welt == welt) _standAus(prefs, b.id),
    ].nonNulls.toList()
      ..sort((a, b) => b.zeit.compareTo(a.zeit));
    return liste;
  }

  /// Takes the book out of the history, its bookmarks stay.
  Future<void> vergissStand(String id) async =>
      (await SharedPreferences.getInstance()).remove('$_standKey$id');

  Future<List<BuchLesezeichen>> lesezeichen(String id) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final liste = jsonDecode(prefs.getString('$_zeichenKey$id') ?? '[]');
      return [
        for (final j in liste as List)
          BuchLesezeichen(
            BuchStelle((j as List)[0] as int, j[1] as int),
            j[2] as String,
          ),
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> speichereLesezeichen(
      String id, List<BuchLesezeichen> liste) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_zeichenKey$id',
      jsonEncode([
        for (final z in liste) [z.stelle.kapitel, z.stelle.zeichen, z.text],
      ]),
    );
    MitnahmeSignal.melde();
  }

  /// Takes bookmarks away and adds new ones, on top of what is stored now:
  /// others may have arrived from another phone meanwhile. Returns the list.
  Future<List<BuchLesezeichen>> aendereLesezeichen(
    String id, {
    List<BuchLesezeichen> dazu = const [],
    List<BuchLesezeichen> weg = const [],
  }) async {
    bool gleich(BuchLesezeichen a, BuchLesezeichen b) =>
        a.stelle.kapitel == b.stelle.kapitel &&
        a.stelle.zeichen == b.stelle.zeichen;
    final neu = [
      for (final m in await lesezeichen(id))
        if (![...weg, ...dazu].any((x) => gleich(x, m))) m,
      ...dazu,
    ]..sort((a, b) {
        final n = a.stelle.kapitel.compareTo(b.stelle.kapitel);
        return n != 0 ? n : a.stelle.zeichen.compareTo(b.stelle.zeichen);
      });
    await speichereLesezeichen(id, neu);
    return neu;
  }

  Future<List<Buch>> gemerkt({String? welt}) async {
    final prefs = await SharedPreferences.getInstance();
    return [
      for (final id in prefs.getStringList(_gemerktKey) ?? const <String>[])
        buchMitId(id),
    ].nonNulls.where((b) => welt == null || b.welt == welt).toList();
  }

  Future<void> setzeGemerkt(String id, bool an) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = [...?prefs.getStringList(_gemerktKey)]..remove(id);
    if (an) ids.insert(0, id);
    await prefs.setStringList(_gemerktKey, ids);
    MitnahmeSignal.melde();
  }

  Future<LeseEinstellung> einstellung() async {
    final prefs = await SharedPreferences.getInstance();
    final teile = (prefs.getString(_lookKey) ?? '').split(';');
    if (teile.length != 2) return const LeseEinstellung();
    return const LeseEinstellung().copyWith(
      stufe: int.tryParse(teile[0]),
      papier: const {'hell', 'sepia', 'nacht'}.contains(teile[1])
          ? teile[1]
          : 'hell',
    );
  }

  Future<void> merkeEinstellung(LeseEinstellung e) async =>
      (await SharedPreferences.getInstance())
          .setString(_lookKey, '${e.stufe};${e.papier}');
}
