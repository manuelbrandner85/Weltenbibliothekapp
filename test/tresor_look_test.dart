// The look of the Tresor: rooms, entry of the week, ranks, pages, sounds.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_mappe.dart';
import 'package:weltenbibliothek/services/tresor_ton.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

TresorAkte _akte(String id,
        {String bild = '',
        String quelle = '',
        String geschichte = '',
        String analyse = '',
        String gegen = ''}) =>
    TresorAkte.aus({
      'id': id,
      'world': 'materie',
      'section': 'Leaks',
      'kind': 'dokument',
      'title': id,
      'url': 'https://example.org/$id',
      'image_url': bild,
      'image_credit': quelle,
      'story': geschichte,
      'analysis': analyse,
      'counter': gegen,
    });

void main() {
  group('rooms', () {
    test('sections of the Tresor have their own room', () {
      for (final MapEntry(key: rubrik, value: raum) in {
        'Epstein-Akten': 'epstein',
        'Machenschaften': 'machenschaften',
        'Leaks': 'leaks',
        'Geheimdienst-Akten': 'geheimdienste',
        'Verbotene Bücher': 'buecher',
        'Netzwerke der Macht': 'kulte',
        'SMS und Absprachen': 'nachrichten',
        'Staatsstreiche': 'staat',
        'Logen und Zirkel': 'logen',
        'Medizin im Verborgenen': 'medizin',
        'Bewusstsein im Visier': 'medizin',
        'Verbotene Forschung': 'forschung',
        'UFO-Akten': 'ufo',
        'Alte Schriften': 'schriften',
        'Etwas ganz Neues': 'machenschaften',
      }.entries) {
        expect(tresorRaum(rubrik), raum, reason: rubrik);
      }
    });

    test('every picture lies in pages_extra', () {
      final namen = [
        for (final r in tresorRaeume) 'raum_$r',
        'tuer', 'tuer_wand', 'tuer_blatt', 'tuer_rad', 'raum', 'kachel',
        'papier', 'mappe', 'leder', //
      ];
      for (final n in namen) {
        final f = File('pages_extra/tresor/$n.webp');
        expect(f.existsSync(), isTrue, reason: n);
        expect(f.lengthSync(), lessThan(400 * 1024), reason: n);
      }
      expect(WBRemoteAsset.urlFor(tresorBild('tuer')),
          'https://weltenbibliothek-web.pages.dev/tresor/tuer.webp');
    });
  });

  group('entry of the week', () {
    final alle = [for (var i = 0; i < 40; i++) _akte('akte-$i')];

    test('same all week, new on Monday, independent of the order', () {
      final montag = tresorAkteDerWoche(alle, DateTime(2026, 12, 21))!.id;
      final sonntag = tresorAkteDerWoche(alle, DateTime(2026, 12, 27, 23, 59));
      final naechste = tresorAkteDerWoche(alle, DateTime(2026, 12, 28))!.id;
      expect(sonntag!.id, montag);
      expect(naechste, isNot(montag));
      expect(
          tresorAkteDerWoche(alle.reversed.toList(), DateTime(2026, 12, 23))!
              .id,
          montag);
    });

    test('a proven forgery is never on the front page', () {
      const falsch = TresorAkte(
          id: 'f',
          welt: 'materie',
          rubrik: 'Leaks',
          art: 'buch',
          titel: 'f',
          url: 'https://example.org/f',
          beleg: 'widerlegt');
      expect(tresorAkteDerWoche(const [falsch], DateTime(2027)), isNull);
    });

    test('every entry gets its week', () {
      final gesehen = {
        for (var w = 0; w < 40; w++)
          tresorAkteDerWoche(alle, DateTime(2027, 1, 4 + 7 * w))!.id,
      };
      expect(gesehen, hasLength(40));
      expect(tresorAkteDerWoche(const [], DateTime(2027)), isNull);
    });
  });

  group('ranks', () {
    test('from visitor to keeper', () {
      expect(tresorRangFuer(0).name, 'Besucher');
      expect(tresorRangFuer(2).name, 'Besucher');
      expect(tresorRangFuer(3).name, 'Leser');
      expect(tresorRangFuer(999).name, 'Hüter des Tresors');
      expect(tresorNaechsterRang(999), isNull);
      expect(tresorRangAnteil(0), 0);
      expect(tresorRangAnteil(60), 1);
    });

    test('read entries and solved cases count', () {
      final f = TresorFortschritt.aus({
        'read': ['a', 'b', 'a'],
        'solved': ['x'],
      });
      expect(f.punkte, 5);
      expect(TresorFortschritt.aus(null).punkte, 0);
    });
  });

  group('photo of an entry', () {
    const gut = 'https://upload.wikimedia.org/a.jpg';
    test('only from a trusted place and with credit', () {
      expect(_akte('a', bild: gut, quelle: 'NARA').hatBild, isTrue);
      expect(_akte('a', bild: gut).hatBild, isFalse);
      expect(
          _akte('a', bild: 'https://fremd.example/a.jpg', quelle: 'x').hatBild,
          isFalse);
    });
  });

  group('pages', () {
    test('counter evidence always closes the story', () {
      final k = tresorKapitel(
          _akte('a', geschichte: 'Lang.', analyse: 'Belege.', gegen: 'Aber.'));
      expect([
        for (final e in k) e.titel
      ], [
        'Die ganze Geschichte',
        'Was die Akten zeigen',
        'Was dagegen spricht',
      ]);
      expect(tresorKapitel(_akte('a')), isEmpty);
    });

    testWidgets('cutting into pages loses no word', (tester) async {
      final text = [for (var i = 0; i < 700; i++) 'Wort$i'].join(' ');
      final seiten = tresorSeitenSchnitt(
          text, const TextStyle(fontSize: 16), 300, 400, TextScaler.noScaling);
      expect(seiten.length, greaterThan(3));
      expect(seiten.join(' ').split(RegExp(r'\s+')), text.split(' '));
    });

    testWidgets('closing without turning a page', (tester) async {
      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(
              body: SingleChildScrollView(
                  child: TresorBlaettern([TresorKapitel('Titel', 'Kurz.')])))));
      expect(find.text('Seite 1 von 1'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    testWidgets('turning a page', (tester) async {
      tresorTonErlaubt = false;
      final lang = [for (var i = 0; i < 700; i++) 'Wort$i'].join(' ');
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: SingleChildScrollView(
                  child: TresorBlaettern([TresorKapitel('Titel', lang)])))));
      expect(find.textContaining('Seite 1 von'), findsOneWidget);
      await tester.tap(find.byTooltip('Seite umblättern'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Seite 2 von'), findsOneWidget);
      await tester.tap(find.byTooltip('Seite zurück'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Seite 1 von'), findsOneWidget);
    });
  });

  test('line on the start page', () {
    expect(tresorKachelSatz(null), contains('Exklusiv'));
    expect(tresorKachelSatz(TresorStatus.zu), contains('Zugang anfragen'));
    expect(tresorKachelSatz(const TresorStatus(anfrage: 'offen')),
        'Zugang angefragt');
    expect(tresorKachelSatz(const TresorStatus(darf: true)),
        contains('Epstein-Akten'));
  });

  test('sounds are short, quiet and valid', () {
    for (final t in TresorTon.values) {
      final b = tresorTonWav(t);
      final d = ByteData.sublistView(b);
      expect(String.fromCharCodes(b.sublist(0, 4)), 'RIFF');
      expect(d.getUint32(40, Endian.little), b.length - 44);
      expect(b.length, lessThan(100 * 1024));
      var laut = 0;
      for (var i = 44; i < b.length; i += 2) {
        final v = d.getInt16(i, Endian.little).abs();
        if (v > laut) laut = v;
      }
      expect(laut, inInclusiveRange(1500, 14000), reason: '$t');
    }
  });
}
