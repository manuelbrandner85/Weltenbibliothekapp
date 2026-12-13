import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/natal_astrology_service.dart';
import 'package:weltenbibliothek/widgets/wb/wb_emoji_art_map.dart';
import 'package:weltenbibliothek/widgets/wb/wb_pictures.dart';
import 'package:weltenbibliothek/widgets/wb/wb_rune_rods.dart';

void main() {
  test('every planet has its photo', () {
    for (final name in [...kPlanetNames, 'Sonne', 'Mond', 'Merkur', 'Saturn']) {
      final asset = wbPlanetAsset(name);
      expect(asset, isNotNull, reason: name);
      expect(File(asset!).existsSync(), isTrue, reason: asset);
    }
    expect(wbPlanetAsset('Nibiru'), isNull);
  });

  test('all 24 runes can be laid out of rods', () {
    expect(wbRuneStrokes, hasLength(24));
    for (final art in kWBEmojiArt.entries) {
      if (!art.value.startsWith('futhark_')) continue;
      final name = art.value;
      final lines = wbRuneStrokes[art.key];
      expect(lines, isNotNull, reason: name);
      for (final line in lines!) {
        expect(line.length, greaterThanOrEqualTo(4), reason: name);
        expect(line.length.isEven, isTrue, reason: name);
      }
      final box = wbRunePath(art.key, 100).getBounds();
      expect(box.top, greaterThanOrEqualTo(0), reason: name);
      expect(box.bottom, lessThanOrEqualTo(100), reason: name);
      expect(box.width, lessThanOrEqualTo(80), reason: name);
    }
  });

  testWidgets('a bind rune keeps its size', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(child: WBBindRune(glyphs: ['ᚠ', 'ᛁ', 'ᛟ'], height: 170)),
    ));
    expect(tester.getSize(find.byType(WBBindRune)), const Size(170, 170));
    expect(tester.takeException(), isNull);
  });

  test('photos of the experiments are in the repository', () {
    final screen = File('lib/screens/ursprung/quantenphysik_screen.dart')
        .readAsStringSync();
    final photos = RegExp(r"photo: '([^']+)'").allMatches(screen).toList();
    expect(photos, hasLength(4));
    for (final p in photos) {
      expect(File('pages_extra/echt/${p[1]}').existsSync(), isTrue,
          reason: p[1]);
    }
  });
}
