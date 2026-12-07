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

  test('every tool photo used in the app is there', () {
    final names = <String>{'materie_hase'};
    void add(String file, String world, RegExp name) {
      for (final m in name.allMatches(File(file).readAsStringSync())) {
        names.add(world.isEmpty ? m[1]! : '${world}_${m[1]}');
      }
    }

    final field = RegExp(r"photo: '(\w+)'");
    final full = RegExp(r"wbToolPhoto\('(\w+)'\)");
    const screens = 'lib/screens';
    add('$screens/materie/tools/osint_tools_hub.dart', 'materie', field);
    add('$screens/materie/kaninchenbau/widgets/cinematic_intro.dart', 'materie',
        field);
    add('$screens/vorhang/vorhang_home_tab.dart', 'vorhang', field);
    add('$screens/ursprung/ursprung_home_tab.dart', 'ursprung', field);
    add('$screens/materie/home_tab_v5.dart', '', full);
    add('$screens/energie/home_tab_v5.dart', '', full);
    expect(names, hasLength(57));
    for (final n in names) {
      expect(File('assets/images/tools/$n.webp').existsSync(), isTrue,
          reason: n);
    }
  });

  test('all material pictures are there', () {
    for (final m in WBMaterial.values) {
      expect(File(m.asset).existsSync(), isTrue, reason: m.asset);
    }
  });
}
