// Reads the Tresor from the database and unlocks people for it. The database
// decides who may read (RLS): this class only asks.

import 'dart:convert';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';
import '../data/tresor/tresor_interaktiv.dart';
import '../data/tresor/tresor_look.dart';
import '../data/tresor/tresor_modell.dart';
import '../data/tresor/tresor_raum.dart';
import '../data/tresor/tresor_stuecke.dart';

/// A message for the person, in German.
class TresorFehler implements Exception {
  const TresorFehler(this.text);
  final String text;
  @override
  String toString() => text;
}

/// One unlocked person in the list of the root admin.
class TresorFreigabe {
  const TresorFreigabe(this.userId, this.name, this.seit);
  final String userId;
  final String name;
  final DateTime? seit;
}

/// A member who asks for access.
class TresorAnfrage {
  const TresorAnfrage(this.userId, this.name, this.text, this.seit);
  final String userId;
  final String name;
  final String text;
  final DateTime? seit;
}

/// One profile found by the search of the root admin.
class TresorTreffer {
  const TresorTreffer(
      this.userId, this.name, this.anzeige, this.rolle, this.freigeschaltet);
  final String userId;
  final String name;
  final String anzeige;
  final String rolle;
  final bool freigeschaltet;

  bool get istRoot => rolle == 'root_admin';

  /// Display name and user name, so two similar names stay apart.
  String get titel =>
      anzeige.trim().isEmpty || anzeige == name ? name : '$anzeige ($name)';
}

class TresorService {
  TresorService({SupabaseClient? db, http.Client? client})
      : _dbFix = db,
        _client = client;

  static TresorService instance = TresorService();

  final SupabaseClient? _dbFix;
  final http.Client? _client;
  SupabaseClient get _db => _dbFix ?? Supabase.instance.client;

  List<TresorAkte>? _eintraege;
  List<TresorVerbindung>? _verbindungen;
  List<TresorPerson>? _personen;
  final _raeume = <String, List<TresorRaumZeile>>{};
  final _stuecke = <String, List<TresorStueck>>{};
  TresorStatus? _status;

  static const _keinNetz =
      'Der Tresor ist gerade nicht erreichbar. Bitte prüfe dein Internet.';

  /// What the person has read and solved, for the ranks.
  final fortschritt =
      ValueNotifier<TresorFortschritt>(const TresorFortschritt());

  /// Whether the person may open the Tresor. Any failure means no.
  Future<TresorStatus> status() async {
    try {
      final st = TresorStatus.aus(await _db.rpc('tresor_status'));
      _status = st;
      return st;
    } catch (_) {
      return const TresorStatus(fehler: true);
    }
  }

  /// Asks the root admin for access. Returns the state of the request.
  Future<String> anfragen(String text) async {
    try {
      final r =
          await _db.rpc('tresor_request', params: {'p_message': text.trim()});
      await _antwort(r);
      return r is Map ? '${r['request'] ?? 'offen'}' : 'offen';
    } on TresorFehler {
      rethrow;
    } catch (_) {
      throw const TresorFehler(
          'Die Anfrage kam nicht an. Bitte prüfe dein Internet.');
    }
  }

  /// Open requests, only for the root admin.
  Future<List<TresorAnfrage>> offeneAnfragen() async {
    try {
      final rows = await _db.rpc('tresor_request_list') as List;
      return [
        for (final r in rows.whereType<Map>())
          TresorAnfrage(
            '${r['user_id']}',
            _name(r),
            '${r['message'] ?? ''}',
            DateTime.tryParse('${r['created_at']}'),
          ),
      ];
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Yes or no to a request. The person gets a notice either way.
  Future<void> entscheiden(String userId, bool ja) async {
    try {
      await _antwort(await _db
          .rpc('tresor_decide', params: {'p_user': userId, 'p_yes': ja}));
    } on TresorFehler {
      rethrow;
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Loads what was read and solved. Without network the old state stays.
  Future<void> fortschrittLaden() async {
    try {
      fortschritt.value =
          TresorFortschritt.aus(await _db.rpc('tresor_progress'));
    } catch (_) {
      // The rank is not worth an error message.
    }
  }

  Future<void> akteGelesen(String id) => _merken('akte', id);
  Future<void> fallGeloest(String id) => _merken('fall', id);

  Future<void> _merken(String art, String id) async {
    final f = fortschritt.value;
    if ((art == 'akte' ? f.gelesen : f.geloest).contains(id)) return;
    try {
      final ok =
          await _db.rpc('tresor_mark', params: {'p_kind': art, 'p_id': id});
      if (ok != true) return;
      final n = fortschritt.value;
      fortschritt.value = TresorFortschritt(
        gelesen: art == 'akte' ? {...n.gelesen, id} : n.gelesen,
        geloest: art == 'fall' ? {...n.geloest, id} : n.geloest,
      );
    } catch (_) {
      // Counted the next time the entry is opened.
    }
  }

  static String _name(Map r) {
    final anzeige = '${r['display_name'] ?? ''}'.trim();
    final name = '${r['username'] ?? ''}';
    return anzeige.isEmpty || anzeige == name ? name : '$anzeige ($name)';
  }

  /// The entry a notice is about. Asks the server for access on every tap
  /// and reads the list anew; null without access or without the entry.
  Future<TresorAkte?> akteFuerHinweis(String id) async {
    if (id.isEmpty || !(await status()).darf) return null;
    try {
      for (final e in await eintraege(neu: true)) {
        if (e.id == id) return e;
      }
    } on TresorFehler {
      return null;
    }
    return null;
  }

  Future<List<TresorAkte>> eintraege({bool neu = false}) async {
    final da = _eintraege;
    if (da != null && !neu) return da;
    try {
      final rows = await _db
          .from('tresor_entries')
          .select(
              'id, world, section, kind, title, summary, analysis, counter, '
              'framing, excerpt, lang, url, origin, date_from, date_to, '
              'date_text, place_name, place_lat, place_lng, evidence, sources, '
              'versions, transcript, sort, media_url, '
              'image_url, image_credit, story, '
              'tresor_entry_people(role, tresor_people(id, name, kind, role, summary))')
          .order('sort');
      final liste = [
        for (final r in (rows as List).whereType<Map>()) TresorAkte.aus(r),
      ];
      _eintraege = liste;
      return liste;
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Rows of one room, in order. Read once, like the entries.
  Future<List<TresorRaumZeile>> raum(String id) async {
    final da = _raeume[id];
    if (da != null) return da;
    try {
      final rows = await _db
          .from('tresor_room_items')
          .select('id, part, date_text, title, body, source_title, '
              'source_url, data')
          .eq('room', id)
          .order('sort');
      final liste = [
        for (final r in (rows as List).whereType<Map>()) TresorRaumZeile.aus(r),
      ];
      return _raeume[id] = liste;
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Exhibits of one file, in order. Read once, like the entries.
  Future<List<TresorStueck>> stuecke(String id) async {
    final da = _stuecke[id];
    if (da != null) return da;
    try {
      final rows = await _db
          .from('tresor_exhibits')
          .select('id, part, title, body, date_text, image_url, image_credit, '
              'media_url, source_title, source_url, data')
          .eq('entry_id', id)
          .order('sort');
      final liste = [
        for (final r in (rows as List).whereType<Map>()) TresorStueck.aus(r),
      ];
      return _stuecke[id] = liste;
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Links between people, each with its proof.
  Future<List<TresorVerbindung>> verbindungen() async {
    final da = _verbindungen;
    if (da != null) return da;
    try {
      final rows = await _db
          .from('tresor_links')
          .select('from_id, to_id, kind, evidence, evidence_url');
      final liste = [
        for (final r in (rows as List).whereType<Map>())
          TresorVerbindung.aus(r),
      ];
      _verbindungen = liste;
      return liste;
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  Future<void> _antwort(Object? r) async {
    if (r is Map && r['error'] != null) throw TresorFehler('${r['error']}');
  }

  /// Profiles whose name contains [suche], for choosing in the admin area.
  Future<List<TresorTreffer>> suchen(String suche) async {
    if (suche.trim().length < 2) return const [];
    try {
      final rows =
          await _db.rpc('tresor_search', params: {'p_query': suche.trim()});
      return [
        for (final r in (rows as List).whereType<Map>())
          TresorTreffer(
            '${r['user_id']}',
            '${r['username'] ?? ''}',
            '${r['display_name'] ?? ''}',
            '${r['role'] ?? ''}',
            r['unlocked'] == true,
          ),
      ];
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Unlocks the profile chosen from the list. Only the root admin may.
  Future<void> freischalten(String userId) async {
    try {
      await _antwort(
          await _db.rpc('tresor_grant_user', params: {'p_user': userId}));
    } on TresorFehler {
      rethrow;
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  Future<void> sperren(String userId) async {
    try {
      await _antwort(
          await _db.rpc('tresor_revoke', params: {'p_user': userId}));
    } on TresorFehler {
      rethrow;
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  Future<List<TresorFreigabe>> freigaben() async {
    try {
      final rows = await _db.rpc('tresor_access_list') as List;
      return [
        for (final r in rows.whereType<Map>())
          TresorFreigabe(
            '${r['user_id']}',
            '${r['display_name'] ?? ''}'.trim().isEmpty
                ? '${r['username'] ?? ''}'
                : '${r['display_name']} (${r['username']})',
            DateTime.tryParse('${r['created_at']}'),
          ),
      ];
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  static String _merkKey(TresorAkte e) =>
      'tresor_de_${e.id}_${e.auszug.length}';

  /// German version of the original passage, kept on the phone once made.
  Future<String> uebersetzen(TresorAkte e) async {
    final text = e.auszug.trim();
    if (text.isEmpty) return '';
    final prefs = await SharedPreferences.getInstance();
    final gemerkt = prefs.getString(_merkKey(e));
    if (gemerkt != null && gemerkt.isNotEmpty) return gemerkt;
    final c = _client ?? http.Client();
    try {
      final res = await c
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/translate'),
            headers: {'Content-Type': 'application/json'},
            body:
                jsonEncode({'text': text, 'source': e.sprache, 'target': 'de'}),
          )
          .timeout(const Duration(seconds: 25));
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      final out = body is Map ? '${body['translated'] ?? ''}'.trim() : '';
      if (res.statusCode != 200 || out.isEmpty) {
        throw const TresorFehler('Übersetzen klappt gerade nicht.');
      }
      await prefs.setString(_merkKey(e), out);
      return out;
    } on TresorFehler {
      rethrow;
    } catch (_) {
      throw const TresorFehler('Keine Verbindung zum Übersetzer.');
    } finally {
      if (_client == null) c.close();
    }
  }

  // ── Interactive parts ────────────────────────────────────────────────────

  /// Profile id of the person asking, from the last status.
  Future<String> ich() async {
    final st = _status ?? await status();
    return st.ich;
  }

  /// All people and organisations of the Tresor.
  Future<List<TresorPerson>> personen() async {
    final da = _personen;
    if (da != null) return da;
    try {
      final rows = await _db
          .from('tresor_people')
          .select('id, name, kind, role, summary')
          .order('name');
      final liste = [
        for (final r in (rows as List).whereType<Map>()) TresorPerson.aus(r),
      ];
      _personen = liste;
      return liste;
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  Future<List<TresorFall>> faelle() async {
    try {
      final rows = await _db
          .from('tresor_cases')
          .select(
              'id, world, title, intro, steps, solution, proof, points, sort')
          .order('sort');
      return [
        for (final r in (rows as List).whereType<Map>()) TresorFall.aus(r),
      ];
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Full text search of the server with marked excerpts.
  Future<List<TresorFund>> finden(String suche) async {
    if (suche.trim().length < 2) return const [];
    try {
      final rows =
          await _db.rpc('tresor_find', params: {'p_query': suche.trim()});
      return [
        for (final r in (rows as List).whereType<Map>()) TresorFund.aus(r),
      ];
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  // Following topics.

  Future<Set<String>> themen() async {
    try {
      final rows = await _db.from('tresor_follows').select('topic');
      return {for (final r in (rows as List).whereType<Map>()) '${r['topic']}'};
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  Future<void> folgen(String thema) async {
    try {
      await _db.from('tresor_follows').upsert({'topic': thema},
          onConflict: 'user_id,topic', ignoreDuplicates: true);
    } catch (_) {
      throw const TresorFehler('Folgen klappt gerade nicht.');
    }
  }

  Future<void> entfolgen(String thema) async {
    try {
      await _db.from('tresor_follows').delete().eq('topic', thema);
    } catch (_) {
      throw const TresorFehler('Das ging gerade nicht.');
    }
  }

  // Pinboards.

  static const _brettSpalten =
      'id, title, owner, owner_name, shared, updated_at';

  Future<List<TresorBrett>> bretter() async {
    try {
      final rows = await _db
          .from('tresor_boards')
          .select(_brettSpalten)
          .order('updated_at', ascending: false);
      return [
        for (final r in (rows as List).whereType<Map>()) TresorBrett.aus(r),
      ];
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  Future<TresorBrett> brettAnlegen(String titel, {bool geteilt = false}) async {
    final t = titel.trim();
    if (t.isEmpty || t.length > 80) {
      throw const TresorFehler('Bitte gib der Pinnwand einen kurzen Namen.');
    }
    try {
      final r = await _db
          .from('tresor_boards')
          .insert({'title': t, 'shared': geteilt})
          .select(_brettSpalten)
          .single();
      return TresorBrett.aus(r);
    } catch (_) {
      throw const TresorFehler('Die Pinnwand konnte nicht angelegt werden.');
    }
  }

  Future<void> brettTeilen(String id, bool geteilt) => _schreiben(
      () => _db.from('tresor_boards').update({'shared': geteilt}).eq('id', id));

  Future<void> brettLoeschen(String id) =>
      _schreiben(() => _db.from('tresor_boards').delete().eq('id', id));

  Future<void> _schreiben(Future<Object?> Function() f) async {
    try {
      await f();
    } catch (_) {
      throw const TresorFehler(
          'Das wurde nicht gespeichert. Bitte prüfe dein Internet.');
    }
  }

  /// Cards of a board, live: changes of others show up at once.
  Stream<List<TresorZettel>> zettelStrom(String brett) => _db
      .from('tresor_board_items')
      .stream(primaryKey: ['id'])
      .eq('board_id', brett)
      .map((rows) => [for (final r in rows) TresorZettel.aus(r)]);

  Stream<List<TresorFaden>> faedenStrom(String brett) => _db
      .from('tresor_board_threads')
      .stream(primaryKey: ['id'])
      .eq('board_id', brett)
      .map((rows) => [for (final r in rows) TresorFaden.aus(r)]);

  /// Cards of a board once, to find a free place for a new one.
  Future<List<TresorZettel>> zettel(String brett) async {
    try {
      final rows = await _db
          .from('tresor_board_items')
          .select('id, kind, ref, body, x, y')
          .eq('board_id', brett)
          .order('created_at');
      return [
        for (final r in (rows as List).whereType<Map>()) TresorZettel.aus(r),
      ];
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  Future<void> zettelAnlegen(String brett, String art,
          {String ref = '', String text = '', double x = 40, double y = 40}) =>
      _schreiben(() => _db.from('tresor_board_items').insert({
            'board_id': brett,
            'kind': art,
            'ref': ref,
            'body': text,
            'x': tresorAufBrett(x),
            'y': tresorAufBrett(y),
          }));

  Future<void> zettelVerschieben(String id, double x, double y) =>
      _schreiben(() => _db.from('tresor_board_items').update(
          {'x': tresorAufBrett(x), 'y': tresorAufBrett(y)}).eq('id', id));

  Future<void> zettelText(String id, String text) => _schreiben(
      () => _db.from('tresor_board_items').update({'body': text}).eq('id', id));

  Future<void> zettelLoeschen(String id) =>
      _schreiben(() => _db.from('tresor_board_items').delete().eq('id', id));

  Future<void> fadenAnlegen(String brett, String von, String zu,
          {String text = ''}) =>
      _schreiben(() => _db.from('tresor_board_threads').insert({
            'board_id': brett,
            'from_item': von,
            'to_item': zu,
            'label': text,
          }));

  Future<void> fadenLoeschen(String id) =>
      _schreiben(() => _db.from('tresor_board_threads').delete().eq('id', id));

  // Chat of the Tresor.

  /// The last 200 messages, live.
  Stream<List<TresorNachricht>> chatStrom() => _db
      .from('tresor_chat')
      .stream(primaryKey: ['id'])
      .order('created_at')
      .limit(200)
      .map((rows) => [for (final r in rows) TresorNachricht.aus(r)]);

  Future<void> chatSenden(String text, {String? akteId}) async {
    final t = text.trim();
    if (t.isEmpty) return;
    if (t.length > 2000) {
      throw const TresorFehler('Die Nachricht ist zu lang.');
    }
    await _schreiben(() => _db.from('tresor_chat').insert({
          'body': t,
          if (akteId != null) 'entry_id': akteId,
        }));
  }

  Future<void> chatLoeschen(int id) =>
      _schreiben(() => _db.from('tresor_chat').delete().eq('id', id));

  // Document analysis by the free AI route of the worker.

  static String _kiKey(TresorAkte e) =>
      'tresor_ki_${e.id}_${(e.analyse.length + e.kurz.length + e.gegen.length)}';

  /// What the file really says, kept on the phone once made.
  Future<TresorAnalyse> analysieren(TresorAkte e, {bool neu = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final gemerkt = prefs.getString(_kiKey(e));
    if (!neu && gemerkt != null && gemerkt.isNotEmpty) {
      return tresorAnalyseTeile(gemerkt);
    }
    final c = _client ?? http.Client();
    try {
      final res = await c
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/ai/ask'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'question': tresorAnalyseFrage(e),
              'mode': 'standard',
              'max_tokens': 800,
            }),
          )
          .timeout(const Duration(seconds: 45));
      if (res.statusCode != 200) {
        throw const TresorFehler(
            'Die KI ist gerade ausgelastet. Bitte gleich noch einmal.');
      }
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      final a = body is Map ? '${body['answer'] ?? ''}'.trim() : '';
      final teile = tresorAnalyseTeile(a);
      if (teile.leer) {
        throw const TresorFehler('Die KI hat nichts geantwortet.');
      }
      await prefs.setString(_kiKey(e), a);
      return teile;
    } on TresorFehler {
      rethrow;
    } catch (_) {
      throw const TresorFehler(
          'Keine Verbindung zur KI. Bitte prüfe dein Internet.');
    } finally {
      if (_client == null) c.close();
    }
  }
}
