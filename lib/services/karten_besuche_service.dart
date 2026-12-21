// Visited places of the world maps. Opening a place for the first time marks
// it as visited and earns points in its world through the server points
// path (PointsService, kind 'once', so each place counts only once). Per
// world and day only a few first visits earn points; later ones wait and
// are paid on one of the next days. The server also caps all points of a
// day. Visits stay on the phone, no position is stored.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/karten_umzug.dart';
import '../widgets/karten/karten_logik.dart';
import 'achievement_service.dart';
import 'points_service.dart';

/// Places per world that count towards "Weltreisender".
const kartenReiseProWelt = 5;
const _welten = ['materie', 'energie', 'vorhang', 'ursprung'];

/// Progress of "Weltreisender": up to five visited places per world count,
/// so it needs all four maps.
int kartenReiseFortschritt(Map<String, int> besucheProWelt) {
  var summe = 0;
  for (final w in _welten) {
    final n = besucheProWelt[w] ?? 0;
    summe += n > kartenReiseProWelt ? kartenReiseProWelt : n;
  }
  return summe;
}

class KartenBesucheService {
  KartenBesucheService._();
  static final KartenBesucheService instance = KartenBesucheService._();

  static const _kBesucht = 'karten_besucht';
  static const _kOffen = 'karten_besuch_offen';
  static String _kTag(String welt, String tag) => 'karten_belohnt_${welt}_$tag';

  final ValueNotifier<Set<String>> besucht = ValueNotifier(<String>{});
  bool _geladen = false;

  static String schluessel(String welt, String name) => '$welt|$name';

  static String _heute() => DateTime.now().toIso8601String().substring(0, 10);

  Future<void> laden() async {
    if (_geladen) return;
    final prefs = await SharedPreferences.getInstance();
    besucht.value = (prefs.getStringList(_kBesucht) ?? const []).toSet();
    _geladen = true;
    await _offeneZahlen(prefs);
  }

  /// Visits on the map where the place stood before count as well.
  bool istBesucht(String welt, String name) =>
      besucht.value.contains(schluessel(welt, name)) ||
      kartenOrtFrueher(welt, name).any(besucht.value.contains);

  int anzahl(String welt) =>
      besucht.value.where((k) => k.startsWith('$welt|')).length;

  /// Marks a place as visited. Returns the points earned now (0 when it was
  /// visited before or today's limit of this world is reached; then the
  /// points follow on a later day).
  Future<int> besuchen(String welt, String name) async {
    await laden();
    final key = schluessel(welt, name);
    if (istBesucht(welt, name)) return 0;
    final prefs = await SharedPreferences.getInstance();
    besucht.value = {...besucht.value, key};
    await prefs.setStringList(_kBesucht, besucht.value.toList());
    final punkte = await _belohnen(prefs, welt, name);
    if (punkte == 0) {
      final offen = prefs.getStringList(_kOffen) ?? [];
      if (!offen.contains(key)) {
        await prefs.setStringList(_kOffen, [...offen, key]);
      }
    }
    await _erfolg();
    return punkte;
  }

  Future<int> _belohnen(
      SharedPreferences prefs, String welt, String name) async {
    final tagKey = _kTag(welt, _heute());
    final heute = prefs.getInt(tagKey) ?? 0;
    final punkte = kartenPunkteFuerBesuch(heute);
    if (punkte == 0) return 0;
    await prefs.setInt(tagKey, heute + 1);
    PointsService.instance
        .add('once', 'karte:$welt:$name', punkte, world: welt)
        .ignore();
    return punkte;
  }

  /// Pays visits that waited for a new day, within today's limit.
  Future<void> _offeneZahlen(SharedPreferences prefs) async {
    final offen = prefs.getStringList(_kOffen) ?? [];
    if (offen.isEmpty) return;
    final rest = <String>[];
    for (final key in offen) {
      final i = key.indexOf('|');
      if (i < 0) continue;
      final punkte =
          await _belohnen(prefs, key.substring(0, i), key.substring(i + 1));
      if (punkte == 0) rest.add(key);
    }
    await prefs.setStringList(_kOffen, rest);
  }

  Future<void> _erfolg() async {
    final proWelt = {for (final w in _welten) w: anzahl(w)};
    try {
      await AchievementService()
          .setProgress('weltreisender', kartenReiseFortschritt(proWelt));
    } catch (e) {
      if (kDebugMode) debugPrint('Karten: Erfolg nicht gesetzt: $e');
    }
  }
}
