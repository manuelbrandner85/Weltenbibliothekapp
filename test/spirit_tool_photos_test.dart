import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tool_photos.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material_surface.dart';

void main() {
  test('every Spirit tile has its own photo', () {
    final titles = RegExp("^ +'title': '([^']+)'", multiLine: true)
        .allMatches(File('lib/screens/energie/spirit_tab_modern.dart')
            .readAsStringSync())
        .map((m) => m[1]!)
        .toList();
    expect(titles, hasLength(greaterThanOrEqualTo(70)));
    for (final t in titles) {
      final photo = spiritToolPhoto(t);
      expect(photo, isNotNull, reason: t);
      expect(File(photo!).existsSync(), isTrue, reason: photo);
    }
    expect(kSpiritToolPhotos.values.toSet(), hasLength(titles.length));
  });

  test('all material pictures are there', () {
    for (final m in WBMaterial.values) {
      expect(File(m.asset).existsSync(), isTrue, reason: m.asset);
    }
  });
}
