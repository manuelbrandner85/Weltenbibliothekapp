import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tool_photos.dart';

void main() {
  test('every Spirit tile has its own photo', () {
    final titles = RegExp("^ +'title': '([^']+)'", multiLine: true)
        .allMatches(File('lib/screens/energie/spirit_tab_modern.dart')
            .readAsStringSync())
        .map((m) => m[1]!)
        .toList();
    expect(titles, hasLength(greaterThanOrEqualTo(60)));
    for (final t in titles) {
      final photo = spiritToolPhoto(t);
      expect(photo, isNotNull, reason: t);
      // Newer photos are published with the pages instead of the bundle.
      final path = photo!.startsWith('pages:')
          ? photo.replaceFirst('pages:', 'pages_extra/')
          : photo;
      expect(File(path).existsSync(), isTrue, reason: path);
    }
    expect(kSpiritToolPhotos.values.toSet(), hasLength(titles.length));
  });

  test('every tool photo used in the app is there', () {
    final names = <String>{};
    final photo = RegExp(r"wbToolPhoto\(\s*'(\w+)'");
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      names.addAll(photo.allMatches(f.readAsStringSync()).map((m) => m[1]!));
    }
    final hub = File('lib/screens/materie/tools/osint_tools_hub.dart')
        .readAsStringSync();
    names.addAll(RegExp(r"photo: '(\w+)'")
        .allMatches(hub)
        .map((m) => 'materie_${m[1]}'));
    expect(names, hasLength(greaterThan(20)));
    for (final n in names) {
      expect(File('assets/images/tools/$n.webp').existsSync(), isTrue,
          reason: n);
    }
  });

  test('the grain of the cards is there', () {
    expect(File('assets/images/materials/grain.webp').existsSync(), isTrue);
  });
}
