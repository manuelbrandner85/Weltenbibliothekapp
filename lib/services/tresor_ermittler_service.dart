// Reads what the detective tools of the Tresor need: the exhibits of a file
// with their structured data, all payments, all "who knew what", the words
// of a person, a dossier, and records a finished investigation. The database
// decides who may read (RLS); this class only asks.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';
import '../data/tresor/tresor_ermitteln.dart';
import '../data/tresor/tresor_interaktiv.dart';
import '../data/tresor/tresor_modell.dart';
import 'points_service.dart';
import 'tresor_service.dart';

class TresorErmittlerService {
  TresorErmittlerService(
      {SupabaseClient? db, http.Client? client, TresorService? tresor})
      : _dbFix = db,
        _client = client,
        _tresorFix = tresor;

  static TresorErmittlerService instance = TresorErmittlerService();

  final SupabaseClient? _dbFix;
  final http.Client? _client;
  final TresorService? _tresorFix;
  SupabaseClient get _db => _dbFix ?? Supabase.instance.client;
  TresorService get tresor => _tresorFix ?? TresorService.instance;

  static const _keinNetz =
      'Der Tresor ist gerade nicht erreichbar. Bitte prüfe dein Internet.';
  static const _spalten = 'id, entry_id, part, title, body, date_text, '
      'image_url, image_credit, media_url, source_title, source_url, data';

  final _beweise = <String, List<TresorBeweis>>{};
  List<TresorBeweis>? _geld;
  List<TresorBeweis>? _wissen;
  List<TresorFall>? _faelle;
  final _zitate = <String, List<TresorBeweis>>{};

  List<TresorBeweis> _liste(Object? rows) => [
        for (final r in (rows as List).whereType<Map>()) TresorBeweis.aus(r),
      ];

  /// Exhibits of one file with their structured data, in order.
  Future<List<TresorBeweis>> beweise(String akteId) async {
    final da = _beweise[akteId];
    if (da != null) return da;
    try {
      final rows = await _db
          .from('tresor_exhibits')
          .select(_spalten)
          .eq('entry_id', akteId)
          .order('sort');
      return _beweise[akteId] = _liste(rows);
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Every money exhibit that names payer, payee and amount.
  Future<List<TresorBeweis>> geld() async {
    final da = _geld;
    if (da != null) return da;
    try {
      final rows = await _db
          .from('tresor_exhibits')
          .select(_spalten)
          .eq('part', 'geld')
          .not('data->fluesse', 'is', null)
          .order('entry_id')
          .order('sort');
      return _geld = _liste(rows);
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Every station of a course that says who knew what from when.
  Future<List<TresorBeweis>> wissen() async {
    final da = _wissen;
    if (da != null) return da;
    try {
      final rows = await _db
          .from('tresor_exhibits')
          .select(_spalten)
          .eq('part', 'zeit')
          .not('data->wissen', 'is', null)
          .order('entry_id')
          .order('sort');
      return _wissen = _liste(rows);
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// Cases to solve, read once.
  Future<List<TresorFall>> faelle() async => _faelle ??= await tresor.faelle();

  /// Recorded words of [p] in all files. The server finds senders with the
  /// surname; only those that really are the person stay.
  Future<List<TresorBeweis>> zitate(TresorPerson p,
      {List<TresorPerson> andere = const []}) async {
    final da = _zitate[p.id];
    if (da != null) return da;
    final name = tresorSuchname(p);
    if (name.length < 2) return const [];
    try {
      final rows = await _db
          .from('tresor_exhibits')
          .select(_spalten)
          .eq('part', 'nachricht')
          .ilike('data->>von', '%$name%')
          .order('entry_id')
          .order('sort')
          .limit(300);
      final belegt = (await dossier(p)).zitate;
      return _zitate[p.id] = [
        ...belegt,
        ...tresorZitateVon(p, _liste(rows), andere: andere),
      ];
    } catch (_) {
      throw const TresorFehler(_keinNetz);
    }
  }

  /// The dossier of a person with every column the database has.
  Future<TresorDossier> dossier(TresorPerson p) async {
    try {
      final row = await _db
          .from('tresor_people')
          .select('*')
          .eq('id', p.id)
          .maybeSingle();
      return row == null ? TresorDossier(p) : TresorDossier.aus(row);
    } catch (_) {
      return TresorDossier(p);
    }
  }

  /// Records a finished investigation, gives the points and marks the cases
  /// whose questions were all answered right. Returns whether it counts.
  Future<bool> ermittelt(TresorErmittlungsLauf lauf) async {
    final akte = lauf.ermittlung.akte;
    if (!lauf.bestanden) return false;
    for (final f in lauf.geloesteFaelle) {
      unawaited(tresor.fallGeloest(f));
    }
    unawaited(PointsService.instance
        .add('once', 'tresor_ermittlung_${akte.id}', lauf.punkte,
            world: akte.welt)
        .catchError((Object _) {}));
    try {
      final ok = await _db.rpc('tresor_investigate', params: {
        'p_entry': akte.id,
        'p_correct': lauf.richtige,
        'p_total': lauf.ermittlung.wertungen,
        'p_verdict': lauf.urteil ?? '',
      });
      if (ok == true) {
        tresor.fortschritt.value =
            tresor.fortschritt.value.mit(ermittelt: {akte.id});
      }
      return ok == true;
    } catch (_) {
      throw const TresorFehler(
          'Die Ermittlung wurde nicht gespeichert. Bitte prüfe dein Internet.');
    }
  }

  /// Lets the free AI choose quotes that answer [frage]. It may only name
  /// numbers; the words shown are always the recorded ones. Null when the AI
  /// gives nothing usable.
  Future<List<int>?> zeugeWaehlt(
      TresorPerson p, String frage, List<TresorBeweis> zitate) async {
    if (zitate.isEmpty) return const [];
    final c = _client ?? http.Client();
    try {
      final res = await c
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/ai/ask'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'question': tresorZeugenAuftrag(p, frage, zitate),
              'mode': 'standard',
              'max_tokens': 20,
            }),
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      final a = body is Map ? '${body['answer'] ?? ''}' : '';
      if (a.trim().isEmpty) return null;
      return tresorZeugenNummern(a, zitate.length);
    } catch (_) {
      return null;
    } finally {
      if (_client == null) c.close();
    }
  }
}
