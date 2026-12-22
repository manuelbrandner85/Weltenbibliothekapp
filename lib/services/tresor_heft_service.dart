// The investigation notebook of the person: kept on the phone at once and
// sent to the table tresor_marks, where only the owner can read it (RLS).
// Without internet the marks stay on the phone and go out with the next
// connection.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/tresor/tresor_heft.dart';

class TresorHeftService extends ChangeNotifier {
  TresorHeftService(
      {SupabaseClient? db, this.netz = true, String Function()? person})
      : _dbFix = db,
        _personFix = person;

  static TresorHeftService instance = TresorHeftService();

  final SupabaseClient? _dbFix;

  /// Who is signed in; for tests. Default: the Supabase sign-in.
  final String Function()? _personFix;
  StreamSubscription<AuthState>? _anmeldung;
  SupabaseClient get _db => _dbFix ?? Supabase.instance.client;

  /// Off in tests and preview pictures: only the copy on the phone is used.
  bool netz;

  static const _vorsilbe = 'tresor_heft_v1_';
  final _rnd = Random.secure();

  List<TresorMarke> _marken = [];
  final _offen = <String>{};
  final _weg = <String>{};
  String? _wer;
  Future<void>? _laden;
  Future<bool>? _abgleich;
  String? _abgleichWer;

  /// Last problem with the server, in German; null when all is sent.
  String? fehler;

  List<TresorMarke> get marken => List.unmodifiable(_marken);

  /// Number of changes still waiting for the server.
  int get wartend => _offen.length + _weg.length;

  /// Marks of one place of one file.
  List<TresorMarke> an(String akteId, String ort) => [
        for (final m in _marken)
          if (m.akteId == akteId && m.ort == ort) m,
      ];

  /// For preview pictures: fixed marks, nothing is read or written.
  void vorlegen(List<TresorMarke> marken) {
    netz = false;
    _marken = [...marken];
    _wer = _person();
    _laden = Future.value();
    notifyListeners();
  }

  String _person() {
    final fix = _personFix;
    if (fix != null) return fix();
    if (!netz) return 'gast';
    try {
      return _db.auth.currentUser?.id ?? 'gast';
    } catch (_) {
      return 'gast';
    }
  }

  /// Forgets everything in memory, for example after signing out.
  void _leeren() {
    _marken = [];
    _offen.clear();
    _weg.clear();
    fehler = null;
    _wer = null;
    _laden = null;
    notifyListeners();
  }

  /// Another person on this phone: the old notebook leaves memory at once.
  /// True when the person changed.
  bool pruefePerson() {
    if (_wer == null || _wer == _person()) return false;
    _leeren();
    return true;
  }

  void _hoereAnmeldung() {
    if (_anmeldung != null || !netz || _personFix != null) return;
    try {
      _anmeldung = _db.auth.onAuthStateChange.listen((a) {
        if (a.event == AuthChangeEvent.signedOut) {
          _leeren();
        } else if (pruefePerson()) {
          unawaited(bereit());
        }
      }, onError: (_) {});
    } catch (_) {
      // Without a sign-in system there is only the guest notebook.
    }
  }

  /// Reads the copy on the phone once and then asks the server.
  Future<void> bereit() {
    _hoereAnmeldung();
    pruefePerson();
    return _laden ??= _ladeLokal().then((_) => synchron().then((_) {}));
  }

  Future<void> _ladeLokal() async {
    final wer = _person();
    _marken = [];
    _offen.clear();
    _weg.clear();
    fehler = null;
    _wer = wer;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_wer != wer) return;
      final roh = prefs.getString('$_vorsilbe$wer');
      if (roh == null) {
        notifyListeners();
        return;
      }
      final d = jsonDecode(roh);
      if (d is! Map) return;
      _marken = [
        for (final m in (d['marken'] as List? ?? const []).whereType<Map>())
          TresorMarke.aus(m),
      ].where((m) => m.gueltig).toList();
      _offen
        ..clear()
        ..addAll([for (final x in d['offen'] as List? ?? const []) '$x']);
      _weg
        ..clear()
        ..addAll([for (final x in d['weg'] as List? ?? const []) '$x']);
      notifyListeners();
    } catch (_) {
      // A broken copy is no reason to stop: the server still has all.
    }
  }

  Future<void> _speichern() async {
    final wer = _wer;
    if (wer == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      // Signed out or switched meanwhile: nothing lands in a foreign copy.
      if (_wer != wer) return;
      await prefs.setString(
          '$_vorsilbe$wer',
          jsonEncode({
            'marken': [for (final m in _marken) m.json()],
            'offen': _offen.toList(),
            'weg': _weg.toList(),
          }));
    } catch (_) {
      fehler = 'Auf dem Handy ließ sich gerade nichts speichern.';
    }
  }

  String neueId() => tresorNeueId(_rnd.nextInt);

  /// Adds or changes a mark; on the phone at once, on the server after.
  Future<void> setzen(TresorMarke m) async {
    await bereit();
    if (_wer == null) return;
    final neu = m.mit(geaendert: DateTime.now());
    final i = _marken.indexWhere((x) => x.id == m.id);
    if (i < 0) {
      _marken = [..._marken, neu];
    } else {
      _marken = [..._marken]..[i] = neu;
    }
    _offen.add(m.id);
    _weg.remove(m.id);
    notifyListeners();
    await _speichern();
    unawaited(synchron());
  }

  Future<void> loeschen(String id) async {
    await bereit();
    if (_wer == null) return;
    _marken = [
      for (final m in _marken)
        if (m.id != id) m,
    ];
    _offen.remove(id);
    _weg.add(id);
    notifyListeners();
    await _speichern();
    unawaited(synchron());
  }

  /// Sends what waits and reads the server's rows. False when the server
  /// could not be reached; the marks stay on the phone then.
  Future<bool> synchron() {
    final laeuft = _abgleich;
    final wer = _person();
    if (laeuft != null && _abgleichWer == wer) return laeuft;
    // A run for someone else ends by itself; this one waits for it.
    final f = (laeuft ?? Future.value(true)).then((_) => _gleicheAb());
    _abgleich = f;
    _abgleichWer = wer;
    unawaited(f.whenComplete(() {
      if (identical(_abgleich, f)) _abgleich = null;
    }));
    return f;
  }

  /// False once someone else is signed in than at the start of [wer].
  bool _gleich(String wer) => _wer == wer && _person() == wer;

  Future<bool> _gleicheAb() async {
    if (!netz) return true;
    final wer = _person();
    if (_wer != wer) return false;
    try {
      for (final id in _weg.toList()) {
        if (!_gleich(wer)) return false;
        await _db.from('tresor_marks').delete().eq('id', id);
        if (!_gleich(wer)) return false;
        _weg.remove(id);
      }
      for (final id in _offen.toList()) {
        if (!_gleich(wer)) return false;
        final m = _marken.where((x) => x.id == id).firstOrNull;
        if (m != null && m.gueltig) {
          await _db.from('tresor_marks').upsert(m.zeile(), onConflict: 'id');
          if (!_gleich(wer)) return false;
        }
        // Changed again while it was being sent: goes out next time.
        if (identical(_marken.where((x) => x.id == id).firstOrNull, m)) {
          _offen.remove(id);
        }
      }
      final rows = await _db
          .from('tresor_marks')
          .select('id, entry_id, entry_title, place, place_title, start_pos, '
              'end_pos, quote, color, note, updated_at')
          .order('updated_at');
      if (!_gleich(wer)) return false;
      final fern = [
        for (final r in (rows as List).whereType<Map>()) TresorMarke.aus(r),
      ];
      _marken = tresorHeftMischen(_marken, fern, _offen, _weg);
      fehler = null;
      await _speichern();
      notifyListeners();
      return true;
    } catch (_) {
      if (!_gleich(wer)) return false;
      fehler = 'Gerade ohne Verbindung. Deine Markierungen bleiben auf dem '
          'Handy und werden später gesichert.';
      await _speichern();
      notifyListeners();
      return false;
    }
  }

  /// Folder inside the app where PDF exports are made. Nothing outside the
  /// app sees it; saving elsewhere goes through the share dialog.
  static Future<Directory> exportOrdner() async => Directory(
      '${(await getApplicationDocumentsDirectory()).path}/tresor_export');

  /// Right before signing out: one last try to send what waits.
  Future<void> vorAbmelden() async {
    try {
      await synchron().timeout(const Duration(seconds: 4));
    } catch (_) {
      // Unsent changes are lost with the sign-out; the server keeps the rest.
    }
  }

  /// After signing out: the notebook of [wer], the places in spoken files
  /// and the PDF exports leave the phone.
  Future<void> abmelden(String? wer) async {
    _leeren();
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final k in prefs.getKeys().toList()) {
        // The guest notebook goes too: nobody owns it after this.
        if ((wer != null && k == '$_vorsilbe$wer') ||
            k == '${_vorsilbe}gast' ||
            k.startsWith('tresor_hoeren_')) {
          await prefs.remove(k);
        }
      }
    } catch (_) {
      // Nothing more to do on this phone.
    }
    if (kIsWeb) return;
    try {
      final d = await exportOrdner();
      if (await d.exists()) await d.delete(recursive: true);
    } catch (_) {
      // The folder lies inside the app and goes with it.
    }
  }

  @override
  void dispose() {
    unawaited(_anmeldung?.cancel());
    super.dispose();
  }
}
