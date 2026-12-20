// Saved things move along with the account: bookmarks, own passages and
// notes, learning cards with their state. This phone stays the place where
// everything is read and written, also without internet; the account only
// holds a copy, and only after the person said yes.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/api_config.dart';
import '../connectivity_helper.dart';
import '../storage_service.dart';
import '../upload_auth.dart';
import 'mitnahme_signal.dart';
import 'mitnahme_speicher.dart';
import 'mitnahme_stand.dart';

enum MitnahmeLage {
  /// Not known yet (just started, no internet so far).
  unbekannt,

  /// Nobody chose a name on this phone yet.
  ohneName,

  /// The person was not asked yet.
  ungefragt,
  aus,

  /// Something waits for the internet.
  wartet,
  laeuft,
  aktuell,

  /// The things on this phone belong to another account than the one that is
  /// signed in now.
  anderesKonto,
}

/// Answer of the server; [status] 0 = not reached.
class MitnahmeAntwort {
  const MitnahmeAntwort(this.status, [this.daten = const {}]);
  final int status;
  final Map<String, dynamic> daten;
  bool get gut => status == 200 && daten['success'] == true;
}

class MitnahmeDienst extends ChangeNotifier {
  /// The parameters are only set in tests.
  MitnahmeDienst({
    Future<MitnahmeAntwort> Function(String method, Daten? body)? sende,
    bool Function()? hatName,
    int Function()? uhr,
    List<MitnahmeSpeicher> speicher = mitnahmeSpeicher,
  })  : _sende = sende ?? _anWorker,
        _hatName = hatName ?? _nameDa,
        _uhr = uhr ?? (() => DateTime.now().millisecondsSinceEpoch),
        _speicher = speicher;

  static MitnahmeDienst instance = MitnahmeDienst();

  static const _standKey = 'mitnahme_stand_v1';

  /// 'an' or 'aus'; missing = never answered.
  static const _wahlKey = 'mitnahme_wahl_v1';

  /// The answer has not reached the server yet.
  static const _wahlOffenKey = 'mitnahme_wahl_offen_v1';

  final Future<MitnahmeAntwort> Function(String method, Daten? body) _sende;
  final bool Function() _hatName;
  final int Function() _uhr;
  final List<MitnahmeSpeicher> _speicher;

  MitnahmeLage _lage = MitnahmeLage.unbekannt;
  MitnahmeLage get lage => _lage;

  /// Changes of this phone that are not at the account yet.
  int get offen => _offen;
  int _offen = 0;

  /// Entries the account did not take, because they are too long or because
  /// there are too many.
  int get nichtMitgenommen => _probleme;
  int _probleme = 0;

  /// The copy is to be deleted, but the server was not reached yet.
  bool get loeschenOffen => _loeschenOffen;
  bool _loeschenOffen = false;

  DateTime? get zuletzt => _zuletzt;
  DateTime? _zuletzt;

  bool get an =>
      _lage == MitnahmeLage.wartet ||
      _lage == MitnahmeLage.laeuft ||
      _lage == MitnahmeLage.aktuell;

  /// Counts up when entries of another phone arrived, so that open pages
  /// read their list again.
  final ValueNotifier<int> angekommen = ValueNotifier(0);

  MitnahmeStand? _stand;
  Future<void>? _lauf;
  bool _nochmal = false;

  /// When the account was last asked whether it keeps a copy.
  int _gefragt = 0;
  Timer? _bald;
  StreamSubscription<bool>? _netz;
  AppLifecycleListener? _leben;

  static bool _nameDa() {
    try {
      final s = StorageService();
      final m = s.getMaterieProfile()?.username ?? '';
      final e = s.getEnergieProfile()?.username ?? '';
      return m.trim().isNotEmpty || e.trim().isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<MitnahmeAntwort> _anWorker(String method, Daten? body) async {
    try {
      final kopf = await identityHeaders();
      if (kopf.isEmpty) return const MitnahmeAntwort(0);
      final req = http.Request(
          method, Uri.parse('${ApiConfig.workerUrl}/api/account/saved'));
      req.headers.addAll(kopf);
      if (body != null) {
        req.headers['Content-Type'] = 'application/json';
        req.body = jsonEncode(body);
      }
      final client = http.Client();
      try {
        final res = await http.Response.fromStream(
                await client.send(req).timeout(const Duration(seconds: 25)))
            .timeout(const Duration(seconds: 25));
        final j = jsonDecode(utf8.decode(res.bodyBytes));
        return MitnahmeAntwort(
            res.statusCode, j is Map ? Map<String, dynamic>.from(j) : const {});
      } finally {
        client.close();
      }
    } catch (_) {
      return const MitnahmeAntwort(0);
    }
  }

  /// Called once after the start of the app.
  void starte() {
    if (_netz != null) return;
    MitnahmeSignal.hoerer = geaendert;
    _netz = ConnectivityHelper.onlineChanges().listen((da) {
      if (da) _inKuerze(const Duration(seconds: 3));
    }, onError: (Object _) {});
    _leben = AppLifecycleListener(
      onResume: () => _inKuerze(const Duration(seconds: 2)),
      onPause: () {
        // Send what is still waiting for its few seconds of rest.
        if (_bald?.isActive ?? false) {
          _bald!.cancel();
          unawaited(gleicheAb());
        }
      },
    );
    _inKuerze(const Duration(seconds: 6));
  }

  @override
  void dispose() {
    _bald?.cancel();
    unawaited(_netz?.cancel());
    _leben?.dispose();
    if (MitnahmeSignal.hoerer == geaendert) MitnahmeSignal.hoerer = null;
    angekommen.dispose();
    super.dispose();
  }

  /// A store changed. Several changes in a row are sent together.
  void geaendert() => _inKuerze(const Duration(seconds: 4));

  void _inKuerze(Duration d) {
    _bald?.cancel();
    _bald = Timer(d, () => unawaited(gleicheAb()));
  }

  void _setze(MitnahmeLage l) {
    _lage = l;
    notifyListeners();
  }

  Future<MitnahmeStand> _standLaden(SharedPreferences p) async =>
      _stand ??= MitnahmeStand.ausText(p.getString(_standKey));

  Future<void> _standSichern(SharedPreferences p) async {
    final s = _stand;
    if (s == null) return;
    _offen = s.offen.length;
    _probleme = s.probleme;
    await p.setString(_standKey, s.toText());
  }

  /// Matches this phone with the account. Runs once at a time; a call during
  /// a run makes it look again afterwards.
  Future<void> gleicheAb() {
    final lauf = _lauf;
    if (lauf != null) {
      _nochmal = true;
      return lauf;
    }
    return _lauf = () async {
      try {
        do {
          _nochmal = false;
          await _abgleich();
        } while (_nochmal);
      } catch (e) {
        // The entries are safe on the phone; the next occasion tries again.
        if (kDebugMode) debugPrint('mitnahme: $e');
        // Back to what was noted last: an entry that could not be written
        // must not count as deleted.
        _stand = null;
        if (_lage == MitnahmeLage.laeuft) _setze(MitnahmeLage.wartet);
      } finally {
        _lauf = null;
      }
    }();
  }

  Future<void> _abgleich() async {
    final p = await SharedPreferences.getInstance();
    final wahl = p.getString(_wahlKey);
    final wahlOffen = p.getBool(_wahlOffenKey) ?? false;
    _loeschenOffen = wahl == 'aus' && wahlOffen;

    if (wahl == 'aus') {
      if (wahlOffen && (await _sende('DELETE', null)).gut) {
        await p.remove(_wahlOffenKey);
        _loeschenOffen = false;
      }
      _setze(MitnahmeLage.aus);
      return;
    }
    if (!_hatName()) {
      _setze(MitnahmeLage.ohneName);
      return;
    }
    // Not answered on this phone: ask the account now and then, send nothing.
    if (wahl == null) {
      final bekannt =
          _lage == MitnahmeLage.ungefragt || _lage == MitnahmeLage.aus;
      if (bekannt && _uhr() - _gefragt < 30 * 60 * 1000) return;
      final a = await _sende('POST', {'entries': const <Object>[]});
      if (!a.gut) {
        _setze(a.daten['code'] == 'name_needed'
            ? MitnahmeLage.ohneName
            : MitnahmeLage.unbekannt);
        return;
      }
      _gefragt = _uhr();
      if (a.daten['on'] != true) {
        _setze(a.daten['on'] == false
            ? MitnahmeLage.aus
            : MitnahmeLage.ungefragt);
        return;
      }
      // Said yes on another phone: the things of the account come here.
      await p.setString(_wahlKey, 'an');
    }
    await _abgleichen(p, einschalten: wahlOffen);
  }

  Future<void> _abgleichen(SharedPreferences p,
      {required bool einschalten}) async {
    final stand = await _standLaden(p);
    if (_lage != MitnahmeLage.wartet) _setze(MitnahmeLage.laeuft);
    var an = einschalten;
    // Enough for everything that fits into an account.
    for (var runde = 0; runde < 200; runde++) {
      final alles = <String, Map<String, Daten>>{};
      for (final s in _speicher) {
        if (await _lies(s, p, stand) case final da?) alles[s.art] = da;
      }
      final teil = stand.naechste(alles);
      await _standSichern(p);
      notifyListeners();

      final a = await _sende('POST', {
        if (stand.profil != null) 'profile': stand.profil,
        'epoch': stand.epoche,
        'since': stand.marke,
        'entries': [for (final e in teil) e.toJson()],
        if (an) 'turnOn': true,
      });
      if (!a.gut) {
        _setze(a.daten['code'] == 'name_needed'
            ? MitnahmeLage.ohneName
            : MitnahmeLage.wartet);
        return;
      }
      if (a.daten['other'] == true) {
        _setze(MitnahmeLage.anderesKonto);
        return;
      }
      if (a.daten['on'] != true) {
        // Switched off on another phone, or the answer is missing there.
        final aus = a.daten['on'] == false;
        await _vergissStand(p);
        if (aus) {
          await p.setString(_wahlKey, 'aus');
        } else {
          await p.remove(_wahlKey);
        }
        await p.remove(_wahlOffenKey);
        _setze(aus ? MitnahmeLage.aus : MitnahmeLage.ungefragt);
        return;
      }
      if (an) {
        an = false;
        await p.remove(_wahlOffenKey);
      }
      final epoche = (a.daten['epoch'] as num?)?.toInt() ?? 0;
      if (a.daten['reset'] == true) {
        stand.vonVorn(neueEpoche: epoche);
        await _standSichern(p);
        continue;
      }
      stand
        ..profil = a.daten['profile'] as String? ?? stand.profil
        ..bestaetige(teil, {
          for (final r in a.daten['refused'] as List? ?? const [])
            if (r is Map)
              MitnahmeStand.schluessel('${r['k']}', '${r['i']}'): '${r['why']}',
        });
      // Set before the entries are stored: a damaged store sets it back.
      stand.marke = (a.daten['cursor'] as num?)?.toInt() ?? stand.marke;
      await _uebernimm(p, stand, [
        for (final e in a.daten['entries'] as List? ?? const [])
          if (Sendung.fromJson(e) case final Sendung s) s,
      ]);
      await _standSichern(p);
      if (a.daten['more'] != true && (stand.offen.isEmpty || teil.isEmpty)) {
        break;
      }
    }
    _zuletzt = DateTime.now();
    _setze(stand.offen.isEmpty ? MitnahmeLage.aktuell : MitnahmeLage.wartet);
  }

  /// Reads a store and notes its changes. A damaged one counts as empty
  /// without its entries counting as deleted.
  /// Null: the store is not ready yet, its entries wait for the next time.
  Future<Map<String, Daten>?> _lies(
      MitnahmeSpeicher s, SharedPreferences p, MitnahmeStand stand) async {
    Map<String, Daten> jetzt;
    try {
      jetzt = await s.lies(p);
    } on SpeicherBeschaedigt {
      stand.vergiss(s.art);
      return {};
    } on SpeicherNichtBereit {
      return null;
    }
    stand.erfasse(s.art, jetzt, _uhr());
    return jetzt;
  }

  /// Writes what came from the account into the stores of this phone.
  Future<void> _uebernimm(SharedPreferences p, MitnahmeStand stand,
      List<Sendung> ankommend) async {
    var neues = false;
    for (final s in _speicher) {
      final von = [
        for (final e in ankommend)
          if (e.art == s.art) e,
      ];
      if (von.isEmpty) continue;
      // Read again: something may have been saved while we were waiting.
      final jetzt = await _lies(s, p, stand);
      if (jetzt == null) throw const SpeicherNichtBereit();
      var alle = {...jetzt};
      final wirklich = stand.uebernimm(von);
      if (wirklich.isEmpty) continue;
      for (final e in wirklich) {
        if (e.weg) {
          alle.remove(e.id);
        } else {
          alle[e.id] = e.daten!;
        }
      }
      int zeit(String id) =>
          stand.spuren[MitnahmeStand.schluessel(s.art, id)]?.zeit ?? 0;
      alle = ohneDoppelte(alle, s.inhalt, zeit) ?? alle;
      await s.schreibe(p, alle, zeit);
      // Doubles that became one are a change of their own.
      stand.erfasse(s.art, alle, _uhr());
      neues = true;
    }
    if (neues) angekommen.value++;
  }

  Future<void> _vergissStand(SharedPreferences p) async {
    _stand = MitnahmeStand();
    _offen = 0;
    _probleme = 0;
    await p.remove(_standKey);
  }

  /// "In Ordnung": from now on the saved things move along.
  Future<void> einschalten() async {
    await _lauf;
    final p = await SharedPreferences.getInstance();
    await _vergissStand(p);
    await p.setString(_wahlKey, 'an');
    await p.setBool(_wahlOffenKey, true);
    _loeschenOffen = false;
    _setze(MitnahmeLage.laeuft);
    await gleicheAb();
  }

  /// "Lieber nicht", or switched off later: nothing stays with the account.
  /// Everything stays on this phone. False when the server could not be told
  /// yet; that happens by itself later.
  Future<bool> ausschalten() async {
    await _lauf;
    final p = await SharedPreferences.getInstance();
    await _vergissStand(p);
    await p.setString(_wahlKey, 'aus');
    await p.setBool(_wahlOffenKey, true);
    _loeschenOffen = true;
    _setze(MitnahmeLage.aus);
    await gleicheAb();
    return !_loeschenOffen;
  }

  /// The person wants the things of this phone in the account that is signed
  /// in now.
  Future<void> inDiesesKonto() async {
    await _lauf;
    final p = await SharedPreferences.getInstance();
    final s = await _standLaden(p);
    s
      ..profil = null
      ..vonVorn();
    await _standSichern(p);
    _setze(MitnahmeLage.laeuft);
    await gleicheAb();
  }

  /// What is kept with the account, readable, or null when it could not be
  /// fetched.
  Future<String?> kopie() async {
    final a = await _sende('GET', null);
    if (!a.gut) return null;
    return const JsonEncoder.withIndent('  ').convert({
      'stand': DateTime.now().toIso8601String(),
      'anzahl': a.daten['count'],
      'eintraege': a.daten['entries'],
    });
  }

  /// Whether there is anything worth taking along on this phone.
  Future<bool> hatEtwas() async {
    final p = await SharedPreferences.getInstance();
    for (final s in _speicher) {
      try {
        if ((await s.lies(p)).isNotEmpty) return true;
      } catch (_) {
        continue;
      }
    }
    return false;
  }

  /// State for pictures and widget tests.
  @visibleForTesting
  void zeige(MitnahmeLage lage, {int offen = 0, int probleme = 0}) {
    _offen = offen;
    _probleme = probleme;
    _setze(lage);
  }
}
