// Checks the generated person dossiers and the Personennetz (migrations v350-v357).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _ordner = 'supabase/migrations';

/// Returns the JSON list between the $j$ markers of a migration file.
List<dynamic> _daten(String name) {
  final text = File('$_ordner/$name').readAsStringSync();
  final start = text.indexOf(r'$j$');
  final ende = text.lastIndexOf(r'$j$');
  expect(start, greaterThanOrEqualTo(0), reason: name);
  expect(ende, greaterThan(start), reason: name);
  return jsonDecode(text.substring(start + 3, ende)) as List<dynamic>;
}

List<Map<String, dynamic>> _zeilen(String name) =>
    _daten(name).cast<Map<String, dynamic>>();

void main() {
  final personen = [
    ..._zeilen('20261222_v351_tresor_personen_dossiers_1.sql'),
    ..._zeilen('20261222_v352_tresor_personen_dossiers_2.sql'),
    ..._zeilen('20261222_v353_tresor_personen_neu_1.sql'),
    ..._zeilen('20261222_v354_tresor_personen_neu_2.sql'),
  ];

  test('the schema file documents every new column', () {
    final kopf = File(
      '$_ordner/20261222_v350_tresor_personen_schema.sql',
    ).readAsStringSync();
    for (final spalte in [
      'life',
      'bio',
      'roles',
      'quotes',
      'photo_url',
      'photo_credit',
      'photo_page',
      'bio_sources',
      'wikidata',
      'dossier',
      'period',
    ]) {
      expect(kopf, contains('ADD COLUMN IF NOT EXISTS $spalte '));
    }
    expect(kopf, isNot(contains('SECURITY DEFINER')));
  });

  test('every person has a unique id and well formed dossier fields', () {
    final ids = <String>{};
    for (final p in personen) {
      final id = p['id'] as String;
      expect(ids.add(id), isTrue, reason: 'doppelt: $id');
      expect(p['roles'], isA<List<dynamic>>(), reason: id);
      expect(p['bio_sources'], isA<List<dynamic>>(), reason: id);
      for (final r
          in (p['roles'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        expect((r['rolle'] as String).isNotEmpty, isTrue, reason: id);
      }
      for (final q
          in (p['bio_sources'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        expect(q['url'] as String, startsWith('https://'), reason: id);
      }
    }
    expect(personen.length, greaterThan(450));
  });

  test('photos are free Commons photos with a credit', () {
    for (final p in personen) {
      final url = (p['photo_url'] ?? '') as String;
      if (url.isEmpty) continue;
      expect(url, startsWith('https://upload.wikimedia.org/'));
      expect((p['photo_credit'] as String), contains('Wikimedia Commons'));
      expect((p['photo_page'] as String),
          startsWith('https://commons.wikimedia.org/'));
    }
  });

  test('people without dossier carry no biography and no photo', () {
    for (final p in personen.where((p) => p['dossier'] == false)) {
      expect(p['bio'], isEmpty);
      expect(p['photo_url'] ?? '', isEmpty);
    }
  });

  test('quotes carry German text and a source', () {
    final zeilen = _zeilen('20261222_v356_tresor_personen_zitate.sql');
    var anzahl = 0;
    for (final z in zeilen) {
      for (final q
          in (z['quotes'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        anzahl++;
        expect((q['de'] as String).isNotEmpty, isTrue);
        expect((q['quelle'] as String).isNotEmpty, isTrue);
        expect(q['url'] as String, startsWith('https://'));
        if (q['sprache'] == 'en') {
          expect((q['original'] as String).isNotEmpty, isTrue);
        }
      }
    }
    expect(anzahl, greaterThan(150));
  });

  test('the Personennetz has more than 500 documented connections', () {
    final netz = _zeilen('20261222_v357_tresor_personennetz.sql');
    final ids = personen.map((p) => p['id'] as String).toSet();
    final schluessel = <String>{};
    for (final l in netz) {
      expect(l['u'] as String, startsWith('https://'));
      expect((l['q'] as String).isNotEmpty, isTrue);
      expect((l['k'] as String).isNotEmpty, isTrue);
      expect(l['f'], isNot(l['t']));
      expect(ids, contains(l['f']));
      expect(ids, contains(l['t']));
      expect(schluessel.add('${l['f']}|${l['t']}|${l['k']}'), isTrue);
    }
    // 77 connections existed before v357.
    expect(netz.length + 77, greaterThan(500));
  });

  test('the new data avoids the forbidden word', () {
    for (final name in [
      '20261222_v351_tresor_personen_dossiers_1.sql',
      '20261222_v352_tresor_personen_dossiers_2.sql',
      '20261222_v353_tresor_personen_neu_1.sql',
      '20261222_v354_tresor_personen_neu_2.sql',
      '20261222_v356_tresor_personen_zitate.sql',
      '20261222_v357_tresor_personennetz.sql',
    ]) {
      final text = File('$_ordner/$name').readAsStringSync().toLowerCase();
      expect(text, isNot(contains('verschwörung')), reason: name);
    }
  });
}
