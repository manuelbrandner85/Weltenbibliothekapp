import 'dart:convert';

import 'package:flutter/material.dart' show MaterialApp, ValueKey, Widget;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/shared/original/original_leser_screen.dart';
import 'package:weltenbibliothek/services/archivar_service.dart';
import 'package:weltenbibliothek/services/original_werk.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';

Map<String, dynamic> _v2() => {
      'sequences': [
        {
          'canvases': [
            {
              'label': 'f. 1r',
              'images': [
                {
                  'resource': {
                    '@id': 'https://a.example/full.jpg',
                    'service': {'@id': 'https://a.example/iiif/1/'},
                  }
                }
              ]
            },
            {'label': 'leer', 'images': <Object>[]},
          ]
        }
      ]
    };

Map<String, dynamic> _v3() => {
      'items': [
        {
          'label': {
            'none': ['1r']
          },
          'items': [
            {
              'items': [
                {
                  'body': {
                    'id': 'https://b.example/1.jpg',
                    'service': [
                      {'id': 'https://b.example/iiif/1'}
                    ],
                  }
                }
              ]
            }
          ]
        }
      ]
    };

const _werk = OriginalWerk(
  titel: 'Testhandschrift',
  herkunft: 'Testarchiv, gemeinfrei',
  url: 'https://a.example/',
  manifest: 'https://a.example/manifest.json',
  erklaerungen: {1: 'Geprüfte Erklärung.'},
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('reads both versions of the library format', () {
    final old = seitenAusManifest(_v2());
    expect(old, hasLength(1));
    expect(old.single.label, 'f. 1r');
    expect(old.single.inBreite(1100),
        'https://a.example/iiif/1/full/1100,/0/default.jpg');
    final now = seitenAusManifest(_v3());
    expect(now.single.label, '1r');
    expect(now.single.inBreite(900),
        'https://b.example/iiif/1/full/900,/0/default.jpg');
    expect(seitenAusManifest({}), isEmpty);
  });

  test('never asks for more pixels than the scan has', () {
    final page = seitenAusManifest({
      'items': [
        {
          'width': 1867,
          'items': [
            {
              'items': [
                {
                  'body': {
                    'id': 'https://a.example/p.jpg',
                    'service': [
                      {'id': 'https://a.example/iiif/p'}
                    ],
                  },
                }
              ],
            }
          ],
        }
      ],
    }).single;
    expect(page.inBreite(1100),
        'https://a.example/iiif/p/full/1100,/0/default.jpg');
    expect(page.inBreite(2200),
        'https://a.example/iiif/p/full/1867,/0/default.jpg');
  });

  test('a page without image service keeps its own address', () {
    expect(const OriginalSeite('https://c.example/x.jpg').inBreite(500),
        'https://c.example/x.jpg');
  });

  testWidgets('says so when the archive is silent and tries again',
      (tester) async {
    var calls = 0;
    final service = OriginalWerkService(client: MockClient((_) async {
      calls++;
      if (calls == 1) return http.Response('', 503);
      return http.Response(jsonEncode(_v2()), 200);
    }));
    await tester.pumpWidget(MaterialApp(
        home: OriginalLeserScreen(
            world: WBWorld.vorhang, werk: _werk, service: service)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Das Archiv antwortet gerade nicht.'), findsOneWidget);
    await tester.tap(find.text('Noch einmal'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Seite 1 von 1'), findsOneWidget);
    expect(find.text('Auf Deutsch erklären'), findsOneWidget);
    await tester.pumpWidget(const MaterialApp());
  });

  testWidgets('the archivist answers, and checked texts need no AI',
      (tester) async {
    final bodies = <Map<String, dynamic>>[];
    final archivar = ArchivarService(client: MockClient((r) async {
      bodies.add(jsonDecode(r.body) as Map<String, dynamic>);
      return http.Response.bytes(
          utf8.encode(jsonEncode({'text': 'Eine Pflanze mit Wurzel.'})), 200);
    }));
    Widget sheet(int page) => MaterialApp(
          home: WBScaffold(
            world: WBWorld.vorhang,
            body: ArchivarBlatt(
                key: ValueKey(page),
                werk: _werk,
                seite: page,
                bild: 'https://a.example/1.jpg',
                service: archivar),
          ),
        );
    await tester.pumpWidget(sheet(1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Geprüfte Erklärung.'), findsOneWidget);
    expect(bodies, isEmpty);

    await tester.pumpWidget(sheet(0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Eine Pflanze mit Wurzel.'), findsOneWidget);
    expect(find.textContaining('kann sie sich irren'), findsOneWidget);
    expect(bodies.single['seite'], 1);
    await tester.pumpWidget(const MaterialApp());
  });
}
