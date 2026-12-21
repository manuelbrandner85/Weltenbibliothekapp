// Every subject has one world: Materie tells what happened, Vorhang who
// steers, Ursprung where things come from, Energie what you practise. What
// moved is still found under its old name.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_katalog.dart';
import 'package:weltenbibliothek/data/karten_umzug.dart';
import 'package:weltenbibliothek/services/gespeichert.dart';
import 'package:weltenbibliothek/services/karten_besuche_service.dart';
import 'package:weltenbibliothek/services/unified_knowledge_service.dart';
import 'package:weltenbibliothek/widgets/karten/karten_ort_seite.dart';
import 'package:weltenbibliothek/widgets/karten/karten_welten.dart';
import 'package:weltenbibliothek/widgets/vorhang_lektionen.dart';

void main() {
  test('the areas stand in the world of their subject', () {
    List<String> ids(Iterable<dynamic> l) => [for (final b in l) b.id];
    expect(
        ids(aktenMaterie),
        containsAll([
          'geleugnet',
          'recht',
          'akten_schrank',
          'raetsel_ufo',
        ]));
    expect(ids(aktenVorhang), isNot(contains('recht')));
    expect(ids(aktenUebernatuerlich), isNot(contains('raetsel_ufo')));
    final alle = ids(alleAktenBereiche);
    expect(alle.toSet().length, alle.length);
  });

  test('merged files open under their old id', () {
    for (final e in zusammengelegteAkten.entries) {
      expect(akteMitId(e.key)?.id, e.value);
    }
  });

  test('a moved place opens under its old key and is not on the old map', () {
    expect(kartenUmzug, hasLength(greaterThan(100)));
    for (final e in kartenUmzug.entries) {
      final alt = e.key.split('|');
      final neu = e.value.split('|');
      final ort = kartenOrtFinden(neu.first, neu.last);
      expect(ort, isNotNull, reason: e.value);
      expect(kartenOrtFinden(alt.first, alt.last), same(ort), reason: e.key);
      expect(
          kartenOrteDerWelt(alt.first).any((o) => o.name == alt.last), isFalse,
          reason: e.key);
      expect(
          favoritEinordnen('map_${alt.first}_${alt.last}', null,
                  istArtikel: false)
              .$1,
          neu.first,
          reason: e.key);
    }
  });

  test('a visit on the old map counts, without points twice', () async {
    final e = kartenUmzug.entries.first;
    SharedPreferences.setMockInitialValues({});
    final s = KartenBesucheService.instance;
    s.besucht.value = {e.key};
    final neu = e.value.split('|');
    expect(s.istBesucht(neu.first, neu.last), isTrue);
    s.besucht.value = {};
  });

  test('inner work belongs to Energie, everything else to Vorhang', () {
    expect(weltDerLektion('V-26').name, 'energie');
    expect(weltDerLektion('V-01').name, 'vorhang');
  });

  test('the articles named in the plan are in their world', () {
    const soll = {
      'mat_046': 'ursprung',
      'mat_047': 'ursprung',
      'mat_009': 'energie',
      'mat_010': 'energie',
      'mat_001': 'vorhang',
    };
    for (final a in UnifiedKnowledgeService.mitgelieferteArtikel) {
      if (soll[a.id] case final w?) expect(a.world, w, reason: a.title);
    }
  });
}
