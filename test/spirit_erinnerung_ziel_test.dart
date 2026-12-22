import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/spirit_erinnerung_plan.dart';
import 'package:weltenbibliothek/services/spirit_erinnerungen.dart';

void main() {
  test('a tap on every kind of reminder opens a real Spirit tool', () {
    final titles = RegExp("^ +'title': '([^']+)'", multiLine: true)
        .allMatches(File('lib/screens/energie/spirit_tab_modern.dart')
            .readAsStringSync())
        .map((m) => m[1]!)
        .toSet();
    for (final a in ErinnerungsArt.values) {
      expect(titles, contains(a.werkzeug), reason: a.name);
    }
  });

  test('the tool route keeps the title after the prefix', () {
    const route = '${SpiritErinnerungen.werkzeugPrefix}Planeten & Transite';
    expect(route.startsWith(SpiritErinnerungen.werkzeugPrefix), isTrue);
    expect(route.substring(SpiritErinnerungen.werkzeugPrefix.length),
        'Planeten & Transite');
    // A plain named route never looks like a tool route.
    expect(
        SpiritErinnerungen.route.startsWith(SpiritErinnerungen.werkzeugPrefix),
        isFalse);
  });
}
