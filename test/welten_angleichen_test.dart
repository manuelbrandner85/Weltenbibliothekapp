// The four worlds share one layout: the same order of ways on the start
// page, one tool page per world and no tool twice.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/materie/tools/osint_tools_hub.dart';
import 'package:weltenbibliothek/screens/shared/world_tools_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/ursprung_tools.dart';
import 'package:weltenbibliothek/screens/vorhang/tools/vorhang_tools.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

List<String> _labels(String file) => RegExp(r"label: '([^']+)'")
    .allMatches(File(file).readAsStringSync())
    .map((m) => m.group(1)!)
    .toList();

void main() {
  test('start pages keep the same order of ways', () {
    for (final f in const [
      'lib/screens/materie/home_tab_v5.dart',
      'lib/screens/vorhang/vorhang_home_tab.dart',
      'lib/screens/ursprung/ursprung_home_tab.dart',
    ]) {
      final l = _labels(f);
      final order = [
        for (final n in [
          // Ursprung calls its page what it shows.
          f.contains('ursprung') ? 'Lehren' : 'Bibliothek',
          'Recherche',
          'Werkzeuge',
          'Akten',
          'Gespeichert',
        ])
          l.indexOf(n),
      ];
      expect(order, isNot(contains(-1)), reason: f);
      for (var i = 1; i < order.length; i++) {
        expect(order[i], greaterThan(order[i - 1]), reason: '$f: $l');
      }
      expect(l.last, 'Gespeichert', reason: f);
    }
  });

  test('every tool of Vorhang and Ursprung is on the tool page once', () {
    final ids = <String>{
      for (final t in kMaterieTools)
        for (final x in t.tools) x.id,
    };
    for (final tiles in [kVorhangTools, kUrsprungTools]) {
      expect(tiles, isNotEmpty);
      for (final t in tiles) {
        expect(t.tools, isNotEmpty, reason: t.label);
        for (final x in t.tools) {
          expect(ids.add(x.id), isTrue, reason: 'doppelt: ${x.id}');
          expect(x.help.length, greaterThan(40), reason: x.id);
        }
      }
    }
    final names = [
      for (final t in [...kVorhangTools, ...kUrsprungTools])
        for (final x in t.tools) x.name,
    ];
    for (final n in const [
      'Manipulations-Detektor',
      'Muster der Quellen',
      'Körpersprache',
      'Durchschaut?',
      'Gespräche durchspielen',
      'Verhandeln üben',
      'Wenn Bilder lügen',
      'Atemmeister',
      'Atem anhalten',
      'Gateway-Kammer',
      'Fernwahrnehmung',
      'Realitäts-Architekt',
      'Naturorte',
      'Ursprungs-Linie',
      'Quantenphysik',
    ]) {
      expect(names, contains(n));
    }
  });

  test('tools on the tool page are not repeated on the start page', () {
    final pages = {
      'lib/screens/vorhang/vorhang_home_tab.dart': kVorhangTools,
      'lib/screens/ursprung/ursprung_home_tab.dart': kUrsprungTools,
    };
    for (final file in pages.keys) {
      final tiles = pages[file]!;
      final l = _labels(file);
      expect(l.toSet().length, l.length, reason: '$file: $l');
      for (final t in tiles) {
        for (final x in t.tools) {
          expect(l, isNot(contains(x.name)), reason: '$file: ${x.name}');
        }
      }
    }
  });

  test('photos of the tool groups exist', () {
    final pages = {
      WBWorld.vorhang: kVorhangTools,
      WBWorld.ursprung: kUrsprungTools,
    };
    for (final world in pages.keys) {
      for (final t in pages[world]!) {
        final path = worldToolPhoto(world, t.photo);
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });

  test('the second tab of Ursprung is called Recherche', () {
    final bar = File('lib/screens/ursprung/ursprung_world_screen.dart')
        .readAsStringSync();
    expect(bar, contains("label: 'Recherche'"));
    expect(bar, isNot(contains("label: 'Große Fragen'")));
    expect(File('lib/data/intro_content.dart').readAsStringSync(),
        contains("secondTab: ('Recherche', 'Große Fragen"));
    final tab = File('lib/screens/ursprung/ursprung_research_tab.dart')
        .readAsStringSync();
    expect(tab, contains("WissenTitel('Große Fragen')"));
  });
}
