// Reads the Tresor from the database and unlocks people for it. The database
// decides who may read (RLS): this class only asks.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';
import '../data/tresor/tresor_modell.dart';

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

  static const _keinNetz =
      'Der Tresor ist gerade nicht erreichbar. Bitte prüfe dein Internet.';

  /// Whether the person may open the Tresor. Any failure means no.
  Future<TresorStatus> status() async {
    try {
      return TresorStatus.aus(await _db.rpc('tresor_status'));
    } catch (_) {
      return TresorStatus.zu;
    }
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
              'versions, transcript, sort, '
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
}
