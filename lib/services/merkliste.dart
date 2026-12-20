// What somebody saved from the content of the app, on this phone. With the
// person's consent a copy moves along with the account (mitnahme/).
//
// An entry is "<source>|<id>" with the ids of the search register, so every
// kind of content can be saved and opened again without its own list.

import 'package:shared_preferences/shared_preferences.dart';

import 'app_suche/app_suche.dart';
import 'app_suche/app_suche_quellen.dart';
import 'mitnahme/mitnahme_signal.dart';
import 'symbole_service.dart';

class Merkliste {
  Merkliste._();

  static const _key = 'merkliste_v1';

  static Future<List<String>> _laden() async =>
      (await SharedPreferences.getInstance()).getStringList(_key) ?? const [];

  static Future<bool> istGemerkt(String quelle, String id) async =>
      (await _laden()).contains('$quelle|$id');

  static Future<void> setze(String quelle, String id, bool an) async {
    final prefs = await SharedPreferences.getInstance();
    final eintrag = '$quelle|$id';
    final liste = [...?prefs.getStringList(_key)]..remove(eintrag);
    if (an) liste.insert(0, eintrag);
    await prefs.setStringList(_key, liste);
    MitnahmeSignal.melde();
  }

  /// Saved teachings, files and symbols of one world, newest first. Entries
  /// that are no longer part of the app are left out.
  static Future<List<(String, SuchTreffer)>> inWelt(String welt) async {
    final eintraege = [
      for (final e in await _laden())
        (e.split('|').first, e.substring(e.indexOf('|') + 1)),
      for (final e in await SymbolMerkliste.laden())
        ('symbol', e.split('|').first),
    ];
    return [
      for (final (quelle, id) in eintraege)
        if (_treffer(quelle, id) case final t?)
          if (t.welt == welt) (quelle, t),
    ];
  }

  static Future<void> entferne(String quelle, SuchTreffer t) async {
    if (quelle == 'symbol') {
      if (await SymbolMerkliste.istGemerkt(t.id)) {
        await SymbolMerkliste.umschalten(t.id);
      }
      return;
    }
    // A file is saved under its own id, without the area in front.
    await setze(quelle, quelle == 'akte' ? t.id.split('/').last : t.id, false);
  }

  static SuchTreffer? _treffer(String quelle, String id) {
    final q = appSuche.quelle(quelle);
    if (q is! LokaleQuelle) return null;
    if (quelle != 'akte') return q.nachId(id);
    for (final t in q.eintraege) {
      if (t.id.endsWith('/$id')) return t;
    }
    return null;
  }
}
