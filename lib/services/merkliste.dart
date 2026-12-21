// What somebody saved from the content of the app, on this phone. With the
// person's consent a copy moves along with the account (mitnahme/).
//
// An entry is "<source>|<id>" with the ids of the search register, so every
// kind of content can be saved and opened again without its own list.

import 'package:shared_preferences/shared_preferences.dart';

import '../data/akten/akten_katalog.dart' show zusammengelegteAkten;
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
    // The entry may have been saved under an earlier id.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [
      for (final e in prefs.getStringList(_key) ?? const <String>[])
        if (_treffer(e.split('|').first, e.substring(e.indexOf('|') + 1))?.id !=
            t.id)
          e,
    ]);
    MitnahmeSignal.melde();
  }

  static SuchTreffer? _treffer(String quelle, String id) {
    if (quelle != 'akte') return appSuche.lokal(quelle, id);
    // A file is saved under its own id, without the area in front.
    final q = appSuche.quelle('akte');
    final thema = zusammengelegteAkten[id] ?? id;
    if (q is! LokaleQuelle) return null;
    for (final t in q.eintraege) {
      if (t.id.endsWith('/$thema')) return t;
    }
    return null;
  }
}
