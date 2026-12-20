import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/ursprung/draussen_screen.dart';
import 'package:weltenbibliothek/services/lektion_fortschritt.dart';
import 'package:weltenbibliothek/services/welten_wissen_service.dart';

/// Answers only when the test says so.
class _Langsam extends WeltenWissenService {
  final wartend = <Completer<NaturLive>>[];

  @override
  Future<NaturLive> natur(double lat, double lng) {
    final c = Completer<NaturLive>();
    wartend.add(c);
    return c.future;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Ergebnis einer Lektion', () {
    late int status;
    late List<Map<String, dynamic>> gesendet;
    var nutzer = 'a';

    LektionFortschritt dienst() => LektionFortschritt(
          client: MockClient((r) async {
            if (status == 0) throw http.ClientException('offline');
            gesendet.add({
              'pfad': r.url.path,
              ...jsonDecode(r.body) as Map<String, dynamic>,
            });
            return http.Response('{"already_completed":true}', status);
          }),
          kopf: () async => const {},
          nutzer: () => nutzer,
        );

    setUp(() {
      status = 200;
      gesendet = [];
      nutzer = 'a';
    });

    Future<LektionSendung> bestanden(LektionFortschritt d, String code) =>
        d.sende(welt: 'vorhang', code: code, punktzahl: 90, bestanden: true);

    test('ohne Netz bleibt es auf dem Handy und wird später gesendet',
        () async {
      final d = dienst();
      status = 0;
      expect((await bestanden(d, 'V-01')).gespeichert, isFalse);
      expect((await bestanden(d, 'V-01')).gespeichert, isFalse);
      await d.nachsenden();
      expect(gesendet, isEmpty);

      status = 200;
      await d.nachsenden();
      expect(gesendet, hasLength(1));
      expect(gesendet.single['pfad'], endsWith('/api/vorhang/progress'));
      expect(gesendet.single['module_code'], 'V-01');
      expect(gesendet.single['test_passed'], isTrue);
      await d.nachsenden();
      expect(gesendet, hasLength(1));
    });

    test('eine Absage des Servers zählt nicht als gespeichert', () async {
      final d = dienst();
      status = 500;
      expect((await bestanden(d, 'V-02')).gespeichert, isFalse);
      gesendet.clear();
      status = 200;
      await d.nachsenden();
      expect(gesendet.single['module_code'], 'V-02');
    });

    test('nur für die Person, die bestanden hat', () async {
      final d = dienst();
      status = 0;
      await bestanden(d, 'V-03');
      status = 200;
      nutzer = 'b';
      await d.nachsenden();
      expect(gesendet, isEmpty);
      nutzer = 'a';
      await d.nachsenden();
      expect(gesendet, hasLength(1));
    });

    test('gespeichert und nicht bestanden werden nicht aufgehoben', () async {
      final d = dienst();
      expect((await bestanden(d, 'V-04')).gespeichert, isTrue);
      status = 0;
      await d.sende(
          welt: 'ursprung', code: 'U-01', punktzahl: 20, bestanden: false);
      status = 200;
      gesendet.clear();
      await d.nachsenden();
      expect(gesendet, isEmpty);
    });
  });

  testWidgets('Draußen: eine alte Antwort ersetzt den neuen Ort nicht',
      (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(400, 3000);
    addTearDown(t.view.reset);
    final dienst = _Langsam();
    await t.pumpWidget(MaterialApp(home: DraussenScreen(service: dienst)));
    await t.tap(find.text('Harz, Brocken'));
    await t.pump();
    await t.tap(find.text('Aletschgletscher'));
    await t.pump();
    expect(dienst.wartend, hasLength(2));

    dienst.wartend[1].complete(const NaturLive(gbifFunde: 222));
    await t.pump();
    dienst.wartend[0].complete(const NaturLive(gbifFunde: 111));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('222 Funde'), findsOneWidget);
    expect(find.textContaining('111 Funde'), findsNothing);
  });
}
