// Code as a picture (items 16, 17), free programs (item 4), film search
// parsers (item 5) and the registration of all free tools in the hub.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/freie_programme.dart';
import 'package:weltenbibliothek/screens/materie/tools/osint_tools_hub.dart';
import 'package:weltenbibliothek/services/frei/code_farben.dart';
import 'package:weltenbibliothek/services/frei/film_finder.dart';

void main() {
  group('code colours', () {
    const dart = '''// Zählt
int sterne(List<int> h) {
  var s = 0; /* block */
  return s + 42; // "kein String"
}
final t = 'Text mit // drin';''';

    test('joining all parts gives the code back', () {
      for (final sp in CodeSprache.values) {
        expect(codeZerlegen(dart, sp).map((t) => t.text).join(), dart,
            reason: '$sp');
      }
      const html = '<a href="x">Hallo</a><!-- k -->';
      expect(
          codeZerlegen(html, CodeSprache.html).map((t) => t.text).join(), html);
    });

    test('kinds are recognised', () {
      final teile = codeZerlegen(dart, CodeSprache.dart);
      String art(CodeArt a) =>
          teile.where((t) => t.art == a).map((t) => t.text).join('|');
      expect(art(CodeArt.kommentar), contains('// Zählt'));
      expect(art(CodeArt.kommentar), contains('/* block */'));
      expect(art(CodeArt.wort), contains('return'));
      expect(art(CodeArt.zahl), contains('42'));
      expect(art(CodeArt.text), contains("'Text mit // drin'"));
      expect(art(CodeArt.typ), contains('List'));
    });

    test('language detection', () {
      expect(spracheErkennen('def f(x):\n    return x'), CodeSprache.python);
      expect(spracheErkennen('SELECT * FROM t WHERE a = 1'), CodeSprache.sql);
      expect(spracheErkennen('<div class="a"></div>'), CodeSprache.html);
    });
  });

  group('free programs', () {
    final ids = {
      for (final t in kMaterieTools)
        for (final x in t.tools) x.id,
    };

    test('every "in this app" link opens an existing tool', () {
      for (final e in kFreieProgramme) {
        if (e.inApp != null) {
          expect(ids, contains(e.inApp), reason: e.bekannt);
        }
      }
    });

    test('entries are complete and use https', () {
      for (final e in kFreieProgramme) {
        expect(e.frei.isNotEmpty || e.inApp != null, isTrue, reason: e.bekannt);
        for (final p in e.frei) {
          expect(p.url, startsWith('https://'), reason: p.name);
          expect(p.was.trim(), isNotEmpty, reason: p.name);
          expect(p.lizenz.trim(), isNotEmpty, reason: p.name);
        }
      }
    });

    test('search finds by known name and by area', () {
      bool findet(String q, String name) => kFreieProgramme
          .where((e) => e.passt(q))
          .any((e) => e.frei.any((p) => p.name == name));
      expect(findet('photoshop', 'GIMP'), isTrue);
      expect(findet('word', 'LibreOffice'), isTrue);
      expect(kFreieProgramme.where((e) => e.passt('xyzunbekannt')), isEmpty);
    });
  });

  test('all free tools are in the hub, with photos and unique ids', () {
    final alle = [
      for (final t in kMaterieTools)
        for (final x in t.tools) x.id,
    ];
    expect(alle.toSet().length, alle.length, reason: 'ids must be unique');
    for (final id in [
      'frei_artikel',
      'frei_buecher',
      'frei_studien',
      'freie_studien',
      'frei_pdf',
      'archiv',
      'hoerbuecher',
      'filme',
      'rechner',
      'bild_bearbeiten',
      'bild_verkleinern',
      'freistellen',
      'wegmalen',
      'code_bild',
      'mockup',
      'freie_programme',
      'passwort',
      'email',
    ]) {
      expect(alle, contains(id));
    }
    for (final t in kMaterieTools) {
      expect(File('assets/images/tools/materie_${t.photo}.webp').existsSync(),
          isTrue,
          reason: t.photo);
    }
  });

  group('film search parsers', () {
    test('Wikidata search keeps only films and series', () {
      final t = parseWikidataSuche('{"search":['
          '{"id":"Q1","label":"Das Boot","description":"Film von Wolfgang Petersen (1981)"},'
          '{"id":"Q2","label":"Das Boot","description":"Roman von Lothar-Günther Buchheim"},'
          '{"id":"Q3","label":"Das Boot","description":"deutsche Fernsehserie"}]}');
      expect(t.map((x) => x.id), ['Q1', 'Q3']);
    });

    test('streaming numbers become links', () {
      final l = parseStreamLinks(
          '{"entities":{"Q1":{"claims":{'
              '"P1874":[{"mainsnak":{"datavalue":{"value":"70011234"}}}],'
              '"P6067":[{"mainsnak":{"datavalue":{"value":"das-boot/abc"}}}]}}}}',
          'Q1');
      expect(l.map((x) => x.anbieter), ['Netflix', 'ARD Mediathek']);
      expect(l.first.url, 'https://www.netflix.com/title/70011234');
      expect(l.last.url, 'https://www.ardmediathek.de/video/das-boot/abc');
    });

    test('media library answers', () {
      final m = parseMediathek('{"result":{"results":['
          '{"channel":"ZDF","topic":"Doku","title":"Teil 1",'
          '"url_website":"https://www.zdf.de/x","duration":3600,"timestamp":1700000000},'
          '{"channel":"ARD","title":"ohne Link","url_website":""}]}}');
      expect(m, hasLength(1));
      expect(m.single.minuten, 60);
      expect(m.single.sender, 'ZDF');
    });
  });
}
