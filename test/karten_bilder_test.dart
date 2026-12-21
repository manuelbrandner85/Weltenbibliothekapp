import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/buecher/buch_katalog.dart';
import 'package:weltenbibliothek/data/energie_kraftorte.dart';
import 'package:weltenbibliothek/data/karten_bildnachweise.dart';
import 'package:weltenbibliothek/data/lehre/lehre_katalog.dart';
import 'package:weltenbibliothek/data/materie_locations.dart';
import 'package:weltenbibliothek/data/materie_ufo_orte.dart';
import 'package:weltenbibliothek/data/unseen_world.dart';
import 'package:weltenbibliothek/data/ursprung_research_sites.dart';
import 'package:weltenbibliothek/data/vorhang_power_centers.dart';
import 'package:weltenbibliothek/screens/shared/lehre_screens.dart';
import 'package:weltenbibliothek/screens/ursprung/planet/voelker_daten.dart';

/// Wikimedia only serves previews in these widths.
const _erlaubt = {20, 40, 60, 120, 250, 330, 500, 960, 1280, 1920, 3840};

void main() {
  test('only allowed Wikimedia preview sizes in lib', () {
    final vorschau = RegExp(
      r'''(?:upload|thumb)\.wikimedia\.org/[^'"\s]*/thumb/[^'"\s]*/(?:[a-z0-9-]+-)?(\d+)px-''',
    );
    final umweg = RegExp(r'\?width=(\d+)');
    final falsch = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final text = f.readAsStringSync();
      if (!text.contains('wikimedia') && !text.contains('FilePath')) continue;
      for (final m in [
        ...vorschau.allMatches(text),
        ...umweg.allMatches(text),
      ]) {
        if (!_erlaubt.contains(int.parse(m[1]!))) {
          falsch.add('${f.path}: ${m[0]}');
        }
      }
    }
    expect(falsch, isEmpty);
  });

  final bilder = <String, List<String>>{
    for (final (i, o) in allMaterieLocations.indexed)
      'Materie $i ${o.name}': o.imageUrls,
    for (final (i, o) in allEnergieLocations.indexed)
      'Energie $i ${o.name}': o.imageUrls,
    for (final (i, o) in allVorhangCenters.indexed)
      'Vorhang $i ${o.name}': [
        if (o.imageUrl != null) o.imageUrl!,
        ...o.bilder
      ],
    for (final (i, o) in allUrsprungSites.indexed)
      'Ursprung $i ${o.name}': [
        if (o.imageUrl != null) o.imageUrl!,
        ...o.bilder
      ],
    for (final (i, o) in materieUfoOrte.indexed)
      'Ufo $i ${o.name}': [if (o.imageUrl != null) o.imageUrl!, ...o.bilder],
    for (final v in kVoelker) 'Volk ${v.name}': [if (v.bild != null) v.bild!],
  };

  test('every map picture names its author and licence', () {
    for (final e in bilder.entries) {
      expect(e.value.toSet().length, e.value.length, reason: e.key);
      for (final url in e.value) {
        if (url.startsWith('assets/')) {
          // Local AI pictures: listed as KI-Bild and shipped with the app.
          expect(kartenKiBilder.containsKey(url), isTrue, reason: url);
          expect(File(url).existsSync(), isTrue, reason: url);
          continue;
        }
        final n = kartenBildnachweis(url);
        expect(n, isNotNull, reason: '${e.key}: $url');
        expect(n!.urheber.trim(), isNotEmpty, reason: url);
        expect(n.lizenz.trim(), isNotEmpty, reason: url);
        expect(commonsSeite(url)!.host, 'commons.wikimedia.org');
      }
    }
  });

  test('no credit without a picture', () {
    final benutzt = {
      for (final urls in bilder.values)
        for (final u in urls) commonsDatei(u),
    };
    expect(kartenBildnachweise.keys.toSet().difference(benutzt), isEmpty);
    final ki = {
      for (final urls in bilder.values)
        for (final u in urls)
          if (u.startsWith('assets/')) u,
    };
    expect(kartenKiBilder.keys.toSet().difference(ki), isEmpty);
  });

  test('local AI pictures stay small', () {
    var summe = 0;
    for (final pfad in kartenKiBilder.keys) {
      expect(pfad, startsWith('assets/images/karten/'));
      expect(pfad, endsWith('.jpg'));
      summe += File(pfad).lengthSync();
    }
    expect(summe, lessThan(15 * 1024 * 1024));
  });

  test('file name is read from preview and original addresses', () {
    const basis = 'https://upload.wikimedia.org/wikipedia/commons';
    expect(
      commonsDatei('$basis/thumb/a/ab/Haus_%281%29.jpg/960px-Haus_%281%29.jpg'),
      'Haus_(1).jpg',
    );
    expect(commonsDatei('$basis/a/ab/Haus_%281%29.jpg'), 'Haus_(1).jpg');
    expect(commonsDatei('https://example.org/a/ab/Haus.jpg'), isNull);
    expect(commonsSeite('https://example.org/a.jpg'), isNull);
  });

  test('every full text exists and can be read', () {
    final buecher = {for (final b in buchKatalog) b.id};
    for (final l in alleLehren) {
      final asset = l.textAsset;
      if (asset == null || buecher.contains(asset)) continue;
      final datei = File(asset);
      expect(datei.existsSync(), isTrue, reason: '${l.id}: $asset');
      final kapitel = parseVolltext(datei.readAsStringSync());
      expect(kapitel, isNotEmpty, reason: asset);
    }
  });

  test('no id twice', () {
    final lehren = alleLehren.map((l) => l.id).toList();
    final buecher = buchKatalog.map((b) => b.id).toList();
    final spuk = hauntedPins.map((p) => p.article).toList();
    for (final ids in [lehren, buecher, spuk]) {
      expect(ids.toSet().length, ids.length);
    }
  });
}
