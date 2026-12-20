// The additional places of the world maps, the ley lines and the markers.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/karten_bildnachweise.dart';
import 'package:weltenbibliothek/data/karten_modell.dart';
import 'package:weltenbibliothek/data/karten_orte_mehr.dart';
import 'package:weltenbibliothek/data/unified_map_data.dart';
import 'package:weltenbibliothek/services/free_research_tools_service.dart';
import 'package:weltenbibliothek/widgets/karten/energie_ley_linien.dart';
import 'package:weltenbibliothek/widgets/karten/karten_foto.dart';
import 'package:weltenbibliothek/widgets/karten/karten_logik.dart';
import 'package:weltenbibliothek/widgets/karten/karten_menue.dart';
import 'package:weltenbibliothek/widgets/karten/karten_profil.dart';
import 'package:weltenbibliothek/widgets/karten/karten_welten.dart';

const _welten = ['materie', 'energie', 'vorhang', 'ursprung'];

void main() {
  test('every world has many more places, all complete', () {
    for (final w in _welten) {
      final orte = mehrOrte(w);
      final arten = {for (final k in kartenKategorienDerWelt(w)) k.id};
      expect(orte.length, greaterThan(250), reason: w);
      for (final o in orte) {
        final wo = '$w ${o.name}';
        expect(arten, contains(o.category), reason: wo);
        expect(o.description.length, greaterThanOrEqualTo(200), reason: wo);
        expect(o.quellen.single, contains(' | https://de.wikipedia.org/wiki/'),
            reason: wo);
        final bild = o.imageUrl!;
        expect(Uri.parse(bild).scheme, 'https', reason: wo);
        final n = kartenBildnachweis(bild);
        expect(n, isNotNull, reason: '$wo $bild');
        expect(n!.urheber, isNotEmpty, reason: wo);
        expect(n.lizenz, isNotEmpty, reason: wo);
      }
    }
  });

  test('a line of data becomes a place', () {
    final o = mehrOrtLesen('Burg|wars|Polen|50.5|19.25|-30|Um 30 vor Christus|'
        'Alte Burg|a/ab/Burg_%281%29.jpg|900|Ada|CC BY 4.0|Burg (Polen)|'
        'Höhe: 300 Meter;;Fläche: 2 Hektar|burgwall');
    expect(o.jahr, -30);
    expect(o.land, 'Polen');
    expect(o.description, startsWith('Alte Burg.\n\n'));
    expect(o.punkte, ['Höhe: 300 Meter', 'Fläche: 2 Hektar']);
    expect(o.imageUrl,
        endsWith('/thumb/a/ab/Burg_%281%29.jpg/500px-Burg_%281%29.jpg'));
    expect(commonsDatei(o.imageUrl!), 'Burg_(1).jpg');
    expect(kartenWikipediaArtikel(o), 'Burg (Polen)');
  });

  test('the four-worlds map carries photo and text of every place', () {
    final alle = buildUnifiedMarkers();
    expect(alle.length, greaterThan(1900));
    expect(
        alle.every((m) => m.ort != null && m.description.isNotEmpty), isTrue);
    expect({for (final m in alle) m.layerId},
        {for (final l in MapLayers.all) l.id});
  });

  test('the guide gets a list the server reads whole, best places first', () {
    for (final w in _welten) {
      final orte = kartenOrteDerWelt(w);
      final wahl =
          kartenFuehrerAuswahl(orte, 'Was weißt du über ${orte.last.name}?');
      expect(wahl.length, lessThanOrEqualTo(220));
      expect(wahl.take(100).map((o) => o.name), contains(orte.last.name));
      expect(kartenFuehrerAnweisung(orte, 'Tempel').length, lessThan(12000));
    }
  });

  test('no ley line ends in the middle of the map', () {
    bool amRand(double lat, double lng) =>
        lng.abs() > 179.9 || lat.abs() > 84.9;
    for (final l in [...leyLinien, ...leyWeltgitter]) {
      final wege = l.wege;
      expect(wege, isNotEmpty, reason: l.name);
      final enden = [
        for (final w in wege) ...[w.first, w.last]
      ];
      for (final e in enden) {
        final trifft = enden
            .where((x) =>
                (x.latitude - e.latitude).abs() < 1e-6 &&
                (x.longitude - e.longitude).abs() < 1e-6)
            .length;
        expect(amRand(e.latitude, e.longitude) || trifft > 1, isTrue,
            reason: '${l.name}: ${e.latitude}, ${e.longitude}');
      }
    }
  });

  testWidgets('the Wikipedia text appears once it is loaded', (tester) async {
    final ort = mehrOrte('energie').first;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: KartenWikipedia(ort,
            farbe: Colors.teal,
            laden: (a) async => WikipediaSummary(
                title: a, extract: 'Ein alter Tempel.', url: 'https://a.org')),
      ),
    ));
    await tester.pump();
    expect(find.text('Ein alter Tempel.'), findsOneWidget);
    expect(find.textContaining('CC BY-SA 4.0'), findsOneWidget);
  });

  testWidgets('a place without Wikipedia source loads nothing', (tester) async {
    const ort = KartenOrt(
        name: 'A',
        badge: '',
        founded: '',
        description: '',
        category: 'wars',
        land: '',
        lat: 0,
        lng: 0,
        quellen: ['Buch']);
    var geladen = false;
    await tester.pumpWidget(MaterialApp(
      home: KartenWikipedia(ort, farbe: Colors.teal, laden: (_) async {
        geladen = true;
        return null;
      }),
    ));
    expect(geladen, isFalse);
  });

  testWidgets('menu: several worlds can be switched without closing',
      (tester) async {
    final getippt = <String?>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: KartenMenue(
          farbe: Colors.amber,
          flaeche: Colors.black,
          themenTitel: 'Welten',
          mehrfach: true,
          onThema: getippt.add,
          werkzeuge: const [],
          themen: const [
            KartenThema(
                id: 'a',
                label: 'Kraftorte',
                icon: Icons.bolt,
                farbe: Colors.purple,
                anzahl: 7,
                an: true),
            KartenThema(
                id: 'b',
                label: 'Machtzentren',
                icon: Icons.visibility,
                farbe: Colors.amber,
                anzahl: 9,
                an: false),
          ],
        ),
      ),
    ));
    await tester.tap(find.text('Welten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Machtzentren'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kraftorte'));
    expect(getippt, ['b', 'a']);
  });

  testWidgets('marker shows name and second line', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(
        child: KartenMarker(
            farbe: Colors.teal,
            icon: Icons.public,
            name: 'Stonehenge',
            zeile: '3000 v. Chr.'),
      ),
    ));
    expect(find.text('Stonehenge'), findsOneWidget);
    expect(find.text('3000 v. Chr.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
