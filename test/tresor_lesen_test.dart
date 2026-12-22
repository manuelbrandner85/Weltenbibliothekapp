// Reading tools of the Tresor: marker pen and notebook, magnifier and
// slider, tape level bars and the spoken file.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/tresor/tresor_heft.dart';
import 'package:weltenbibliothek/data/tresor/tresor_hoeren.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';
import 'package:weltenbibliothek/data/tresor/tresor_stuecke.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_heft_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_lupe.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_markier_text.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_vergleich_screen.dart';
import 'package:weltenbibliothek/services/tresor_heft_service.dart';

TresorMarke _marke(String id,
        {String akte = 'a',
        String ort = 'kurz:Worum es geht',
        int start = 0,
        String zitat = 'Plan',
        DateTime? zeit}) =>
    TresorMarke(
        id: id,
        akteId: akte,
        akteTitel: 'Akte $akte',
        ort: ort,
        start: start,
        ende: start + zitat.length,
        zitat: zitat,
        geaendert: zeit);

const _akte = TresorAkte(
  id: 'nw',
  welt: 'materie',
  rubrik: 'Machenschaften',
  art: 'dokument',
  titel: 'Operation Northwoods',
  url: 'https://example.org',
  kurz: 'Ein Plan der Stabschefs von 1962.',
  analyse: 'Die Akten zeigen den Plan.',
  gegen: 'Der Plan wurde abgelehnt.',
);

void main() {
  group('marks', () {
    test('row survives the round trip', () {
      final m = _marke('1', start: 4).mit(farbe: 'blau', notiz: 'wichtig');
      final z = TresorMarke.aus(m.zeile());
      expect(z.id, '1');
      expect(z.start, 4);
      expect(z.ende, 8);
      expect(z.farbe, 'blau');
      expect(z.notiz, 'wichtig');
      expect(z.gueltig, isTrue);
      expect(TresorMarke.aus(const {'color': 'lila'}).farbe, 'gelb');
      expect(TresorMarke.aus(const {}).gueltig, isFalse);
    });

    test('a mark is found again when the text moves', () {
      const text = 'Der Plan liegt vor. Ein zweiter Plan folgt.';
      expect(tresorMarkeStelle(text, _marke('1', start: 4)), 4);
      // Words were added in front: the nearest same words count.
      expect(tresorMarkeStelle('Neu: $text', _marke('1', start: 4)), 9);
      expect(tresorMarkeStelle(text, _marke('1', start: 30)), 32);
      expect(tresorMarkeStelle('nichts', _marke('1')), isNull);
    });

    test('runs of a page inside a chapter', () {
      const kapitel = 'Erste Seite. Der Plan steht auf der zweiten Seite.';
      const seite = 'Der Plan steht auf der zweiten Seite.';
      final laeufe = tresorTextLaeufe(seite, [_marke('1', start: 17)],
          quelle: kapitel, versatz: 13);
      expect(laeufe.map((l) => l.text).join(), seite);
      final mark = laeufe.where((l) => l.marke != null).single;
      expect(mark.text, 'Plan');
      expect(mark.start, 4);
      expect(tresorMarkeBei(laeufe, 5)?.id, '1');
      expect(tresorMarkeBei(laeufe, 0), isNull);
    });

    test('the newer of two overlapping marks lies on top', () {
      final alt = _marke('alt', zitat: 'Der Plan', zeit: DateTime(2026));
      final neu =
          _marke('neu', start: 4, zitat: 'Plan liegt', zeit: DateTime(2026, 2));
      final l = tresorTextLaeufe('Der Plan liegt vor.', [neu, alt]);
      expect(l.map((x) => '${x.text}|${x.marke?.id}'),
          ['Der |alt', 'Plan liegt|neu', ' vor.|null']);
    });

    test('phone and server are merged', () {
      final fern = [_marke('1'), _marke('2'), _marke('3')];
      final lokal = [_marke('2').mit(notiz: 'neu'), _marke('4')];
      final aus = tresorHeftMischen(lokal, fern, {'2', '4'}, {'3'});
      expect(aus.map((m) => m.id).toSet(), {'1', '2', '4'});
      expect(aus.firstWhere((m) => m.id == '2').notiz, 'neu');
    });

    test('groups: by title, short version before chapters and exhibits', () {
      final g = tresorHeftGruppen([
        _marke('s', akte: 'b', ort: 'stueck:x'),
        _marke('k', akte: 'b', ort: 'kapitel:A', start: 9),
        _marke('k0', akte: 'b', ort: 'kapitel:A', start: 1),
        _marke('a', akte: 'a'),
        _marke('kurz', akte: 'b'),
      ], titel: const {
        'b': 'Aal'
      });
      expect(g.map((x) => x.titel), ['Aal', 'Akte a']);
      expect(g.first.marken.map((m) => m.id), ['kurz', 'k0', 'k', 's']);
      final export = tresorHeftExport([_marke('1').mit(notiz: ' x ')]);
      expect(export.single.value.single.notiz, 'x');
      expect(export.single.value.single.farbe, 'Gelb');
    });

    test('ids are UUID version 4', () {
      final r = Random(3);
      final id = tresorNeueId(r.nextInt);
      expect(
          RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
                  r'[0-9a-f]{12}$')
              .hasMatch(id),
          isTrue);
    });

    test('the PDF is a PDF', () async {
      final bytes = await tresorHeftPdf(
          [_marke('1').mit(notiz: 'Prüfen: „Zahlen“ – später')],
          DateTime(2026, 12, 22));
      expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
      expect(tresorHeftDateiname(DateTime(2026, 1, 5)),
          'Ermittlungsheft_2026-01-05.pdf');
    });
  });

  group('notebook service', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('keeps marks on the phone', () async {
      final a = TresorHeftService(netz: false, person: () => 'p1');
      await a.setzen(_marke('1'));
      final b = TresorHeftService(netz: false, person: () => 'p1');
      await b.bereit();
      expect(b.marken.single.id, '1');
      await b.loeschen('1');
      final c = TresorHeftService(netz: false, person: () => 'p1');
      await c.bereit();
      expect(c.marken, isEmpty);
    });

    test('signing out removes the notebook of that person', () async {
      SharedPreferences.setMockInitialValues({
        'tresor_hoeren_nw': ['1', '0', '1.0'],
        'tresor_heft_v1_p9': '{}',
      });
      final d = TresorHeftService(netz: false, person: () => 'p1');
      await d.setzen(_marke('1'));
      await d.vorAbmelden();
      await d.abmelden('p1');
      expect(d.marken, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {'tresor_heft_v1_p9'});
    });

    test('signing out without a person removes the guest notebook', () async {
      SharedPreferences.setMockInitialValues({
        'tresor_heft_v1_gast': '{}',
        'tresor_heft_v1_p9': '{}',
      });
      final d = TresorHeftService(netz: false, person: () => 'gast');
      await d.abmelden(null);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {'tresor_heft_v1_p9'});
    });

    test('another person never sees the old notebook', () async {
      var wer = 'p1';
      final d = TresorHeftService(netz: false, person: () => wer);
      await d.setzen(_marke('1'));
      expect(d.marken, hasLength(1));
      wer = 'p2';
      // At once, before anything is loaded.
      expect(d.pruefePerson(), isTrue);
      expect(d.marken, isEmpty);
      await d.bereit();
      expect(d.marken, isEmpty);
      await d.setzen(_marke('2'));
      wer = 'p1';
      await d.bereit();
      expect(d.marken.map((m) => m.id), ['1']);
    });
  });

  group('listening', () {
    const teile = [
      TresorAbschnitt(0, 'Ich möchte heute über etwas sprechen'),
      TresorAbschnitt(4, 'Kurz'),
      TresorAbschnitt(20, 'Das ist das Ende der Rede an diesem Tag'),
    ];

    test('level bars follow the transcript and stay the same', () {
      final p = tresorPegel(teile, 30, 60);
      expect(p, hasLength(60));
      expect(p.every((v) => v > 0 && v <= 1), isTrue);
      expect(tresorPegel(teile, 30, 60), p);
      // Seconds 8 to 18 are silence after the short piece.
      expect(p[20], lessThan(0.12));
      expect(p[2], greaterThan(0.2));
      expect(tresorPegel(const [], 30, 4), everyElement(0.08));
    });

    test('the word being spoken moves forward', () {
      const text = 'eins zwei drei vier fünf sechs';
      var vorher = -1;
      for (var s = 0.0; s <= 3; s += 0.25) {
        final w = tresorWortBei(text, 0, 3, s);
        expect(w, greaterThanOrEqualTo(vorher));
        vorher = w;
      }
      expect(tresorWortBei(text, 0, 3, 0), 0);
      expect(tresorWortBei(text, 0, 3, 2.99), 5);
      expect(tresorWortBei(text, 1, 3, 0.5), -1);
      expect(tresorWortStellen('ab  cd'), [(0, 2), (4, 6)]);
    });

    test('the estimated length', () {
      expect(tresorDauerSchaetzung(teile), greaterThan(20));
      expect(tresorAbschnittEnde(teile, 0, 30), 4);
    });

    test('the spoken file has everything in order', () {
      final teile = tresorHoerfassung(_akte, const [
        TresorStueck(
            id: 'm',
            teil: 'nachricht',
            titel: 'Memo',
            text: 'Inhalt.',
            form: 'brief',
            von: 'Lemnitzer'),
        TresorStueck(id: 'f', teil: 'frage', titel: 'Warum?', text: 'Offen'),
      ]);
      expect(teile.map((t) => t.titel), [
        'Worum es geht',
        'Was die Akten zeigen',
        'Die andere Seite',
        'Im Wortlaut',
        'Offene Fragen',
      ]);
      expect(teile.first.text, startsWith('Operation Northwoods.'));
      expect(teile[3].text, contains('Brief. Memo. Von Lemnitzer.'));
      expect(teile.last.text, 'Warum? Offen.');
    });

    test('long texts are cut for the phone voice', () {
      final lang = List.filled(400, 'Ein Satz mit Worten.').join(' ');
      final stuecke = tresorSprechStuecke(lang, max: 500);
      expect(stuecke.every((s) => s.length <= 500), isTrue);
      expect(stuecke.join(' '), lang);
      final ohnePunkt = List.filled(300, 'wort').join(' ');
      expect(tresorSprechStuecke(ohnePunkt, max: 100).join(' '), ohnePunkt);
      expect(tresorStimmTempo(1), closeTo(0.48, 0.001));
      expect(tresorStimmTempo(5), 0.9);
    });
  });

  group('magnifier and slider', () {
    test('double tap zooms at the spot and back', () {
      final ein = tresorLupeZiel(Matrix4.identity(), const Offset(100, 50));
      expect(ein.getMaxScaleOnAxis(), tresorLupeStufe);
      // The tapped spot stays where it is.
      final p = MatrixUtils.transformPoint(ein, const Offset(100, 50));
      expect(p.dx, closeTo(100, 0.001));
      expect(p.dy, closeTo(50, 0.001));
      expect(tresorLupeZiel(ein, Offset.zero), Matrix4.identity());
    });

    test('slider pair needs two pictures', () {
      final v = TresorVersion.ausListe([
        {'titel': 'A', 'url': 'https://x/1.pdf', 'datum': '2017'},
        {
          'titel': 'A',
          'url': 'https://x/2.pdf',
          'datum': '2018',
          'bild': 'https://x/2.webp'
        },
        {
          'titel': 'A',
          'url': 'https://x/3.pdf',
          'datum': '2025',
          'bild': 'https://x/3.webp'
        },
      ]);
      expect(v.first.hatBild, isFalse);
      final paar = tresorSchieberPaar(v);
      expect(paar?.$1.datum, '2018');
      expect(paar?.$2.datum, '2025');
      expect(tresorSchieberPaar(v.take(2).toList()), isNull);
    });
  });

  group('marker text', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      TresorHeftService.instance = TresorHeftService(netz: false);
    });

    testWidgets('plain outside a file', (tester) async {
      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(
              body: TresorMarkierText('Hallo Welt',
                  stil: TextStyle(), ort: 'kurz:x', ortTitel: 'x'))));
      expect(find.byType(SelectableText), findsNothing);
      expect(find.text('Hallo Welt'), findsOneWidget);
    });

    testWidgets('marks show inside a file', (tester) async {
      TresorHeftService.instance.vorlegen([
        _marke('1', akte: 'nw', ort: 'kurz:x', start: 6, zitat: 'Welt'),
      ]);
      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(
              body: TresorAkteBezug(
                  akte: _akte,
                  child: TresorMarkierText('Hallo Welt',
                      stil: TextStyle(), ort: 'kurz:x', ortTitel: 'x')))));
      final st = tester.widget<SelectableText>(find.byType(SelectableText));
      final spans = (st.textSpan!.children!).cast<TextSpan>();
      expect(spans.map((s) => s.text), ['Hallo ', 'Welt']);
      expect(spans.last.style?.backgroundColor, isNotNull);
    });
  });
}
