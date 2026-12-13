import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/buecher_service.dart';

const _id = 'darwin_arten';

List<int> _fassung(int rev, String erstes) => utf8.encode(jsonEncode({
      'id': _id,
      'title': 'Über die Entstehung der Arten',
      'rev': rev,
      'chapters': [
        {
          'title': 'Einleitung',
          'blocks': [
            {'t': 'p', 'x': erstes},
          ],
        },
      ],
    }));

final _buch = utf8.encode(jsonEncode({
  'rev': buchFassung,
  'id': _id,
  'title': 'Über die Entstehung der Arten',
  'subtitle': '',
  'author': 'Charles Darwin',
  'translator': '',
  'year': 1876,
  'source': 'Project Gutenberg',
  'sourceUrl': 'https://www.gutenberg.org/',
  'license': 'gemeinfrei',
  'chars': 60,
  'chapters': [
    {
      'title': 'Einleitung',
      'level': 1,
      'blocks': [
        {'t': 'p', 'x': 'Als ich *an Bord* des Schiffes war.'},
        {'t': 'n', 'x': '* Eine Fußnote.'},
      ],
    },
    {
      'title': 'Erstes Capitel',
      'level': 2,
      'blocks': [
        {'t': 'p', 'x': 'Ursachen der Veränderlichkeit.'},
        {'t': 'p', 'x': '   '},
      ],
    },
  ],
}));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory ordner;
  late int abrufe;

  BuecherService dienst(Future<http.Response> Function() antwort) =>
      BuecherService(
        ordner: () async => ordner,
        basis: 'https://buecher.test',
        client: MockClient((_) {
          abrufe++;
          return antwort();
        }),
      );
  File datei([String name = '$_id.json']) =>
      File('${ordner.path}/buecher/$name');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ordner = Directory.systemTemp.createTempSync('buecher_test');
    abrufe = 0;
  });
  tearDown(() => ordner.deleteSync(recursive: true));

  test('loads a book once and reads it without internet afterwards', () async {
    final erst =
        await dienst(() async => http.Response.bytes(_buch, 200)).laden(_id);
    expect(erst.kapitel, hasLength(2));
    expect(datei().existsSync(), isTrue);
    expect(datei('$_id.json.teil').existsSync(), isFalse);

    // A new start of the app, this time in the tunnel.
    final offline =
        dienst(() async => throw const SocketException('no network'));
    final wieder = await offline.laden(_id);
    expect(wieder.titel, 'Über die Entstehung der Arten');
    expect(wieder.kapitel[1].bloecke.single.text,
        'Ursachen der Veränderlichkeit.');
    expect(await offline.aufDemHandy(), {_id});
    expect(abrufe, 1);
  });

  test('a corrected book replaces the copy on the phone', () async {
    String text(BuchInhalt b) => b.kapitel.first.bloecke.first.text;
    await dienst(() async => http.Response.bytes(_fassung(1, 'Thiere'), 200))
        .laden(_id);
    // Without internet the old copy stays readable.
    final alt =
        await dienst(() async => throw const SocketException('x')).laden(_id);
    expect(text(alt), 'Thiere');
    final neu = await dienst(() async =>
            http.Response.bytes(_fassung(buchFassung, 'Tiere'), 200))
        .laden(_id);
    expect(text(neu), 'Tiere');
    abrufe = 0;
    final wieder =
        await dienst(() async => throw const SocketException('x')).laden(_id);
    expect(text(wieder), 'Tiere');
    expect(abrufe, 0);
  });

  test('exactly the corrected books carry the new number', () {
    for (final f in Directory('pages_extra/buecher/texte').listSync()) {
      final id = f.uri.pathSegments.last.split('.').first;
      final b = leseBuch((f as File).readAsBytesSync());
      expect(b.fassung >= buchFassung, korrigierteBuecher.contains(id),
          reason: id);
    }
  });

  test('the start page of the site with status 200 is no book', () async {
    final d = dienst(() async => http.Response(
          '<!DOCTYPE html><html><body>App</body></html>',
          200,
          headers: {'content-type': 'text/html'},
        ));
    await expectLater(d.laden(_id), throwsA(same(BuchFehler.nochNichtDa)));
    expect(datei().existsSync(), isFalse);
    // The same goes for pictures.
    expect(await d.bild('einband/$_id.webp'), isNull);
    expect(datei('bild_einband_$_id.webp').existsSync(), isFalse);
  });

  test('JSON that is no book is refused as well', () async {
    for (final t in ['{"fehler":1}', '{"chapters":[]}', '{"chapters":']) {
      final d = dienst(() async => http.Response(t, 200));
      await expectLater(d.laden(_id), throwsA(same(BuchFehler.nochNichtDa)));
      expect(datei().existsSync(), isFalse);
    }
  });

  test('without network there is a clear message, the next try works',
      () async {
    var netz = false;
    final d = dienst(() async => netz
        ? http.Response.bytes(_buch, 200)
        : throw const SocketException('no network'));
    await expectLater(d.laden(_id), throwsA(same(BuchFehler.keinNetz)));
    netz = true;
    expect((await d.laden(_id)).id, _id);
  });

  test('a broken file is thrown away and fetched again', () async {
    datei()
      ..createSync(recursive: true)
      ..writeAsStringSync('{"chapters":[{"title":"Abgebro');
    final d = dienst(() async => http.Response.bytes(_buch, 200));
    expect((await d.laden(_id)).kapitel, hasLength(2));
    expect(datei().readAsBytesSync(), _buch);
    expect(abrufe, 1);
  });

  test('two requests at the same time load once', () async {
    final d = dienst(() async => http.Response.bytes(_buch, 200));
    await Future.wait([d.laden(_id), d.laden(_id)]);
    expect(abrufe, 1);
  });

  test('positions count every block plus its end', () {
    final b = leseBuch(_buch);
    final k = b.kapitel;
    expect(k[0].bloecke[0].text, 'Als ich an Bord des Schiffes war.');
    expect(k[0].bloecke[0].kursiv, [8, 15]);
    // The asterisk of a footnote is not a mark.
    expect(k[0].bloecke[1].text, '* Eine Fußnote.');
    expect(k[1].bloecke, hasLength(1));
    expect(k[1].start, k[0].zeichen);
    expect(b.zeichen, k[0].zeichen + k[1].zeichen);
    expect(b.anteil(0, 0), 0);
    expect(b.anteil(1, k[1].zeichen), 1);
    expect(b.stelleBei(0), const BuchStelle(0, 0));
    expect(b.stelleBei(1).kapitel, 1);
    final s = b.stelleBei(b.anteil(1, 5));
    expect(s.kapitel, 1);
    expect(s.zeichen, inInclusiveRange(4, 5));
  });

  test('place, bookmarks, favourites and look are remembered', () async {
    final d = dienst(() async => http.Response('', 404));
    await d.merkeStand(_id, const BuchStelle(3, 120), 0.004);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await d.merkeStand('manifest', const BuchStelle(0, 0), 0.5);
    expect((await d.stand(_id))!.stelle, const BuchStelle(3, 120));
    expect((await d.stand(_id))!.prozent, '1 %');
    expect((await d.zuletzt()).map((s) => s.id), ['manifest', _id]);
    expect(await d.zuletzt(welt: 'energie'), isEmpty);
    await d.vergissStand(_id);
    expect(await d.stand(_id), isNull);

    await d.speichereLesezeichen(
        _id, const [BuchLesezeichen(BuchStelle(1, 2), 'Anfang')]);
    final z = (await d.lesezeichen(_id)).single;
    expect(z.stelle, const BuchStelle(1, 2));
    expect(z.text, 'Anfang');

    await d.setzeGemerkt(_id, true);
    await d.setzeGemerkt(_id, true);
    expect((await d.gemerkt()).map((b) => b.id), [_id]);
    await d.setzeGemerkt(_id, false);
    expect(await d.gemerkt(), isEmpty);

    await d.merkeEinstellung(const LeseEinstellung(stufe: 5, papier: 'nacht'));
    final e = await d.einstellung();
    expect((e.stufe, e.papier), (5, 'nacht'));
    expect(e.copyWith(stufe: 99).stufe, LeseEinstellung.groessen.length - 1);
  });

  test('a book that left the catalogue leads nowhere, without an error',
      () async {
    SharedPreferences.setMockInitialValues({
      'buch_gemerkt': ['gibt_es_nicht', _id],
      'buch_stand_$_id': 'kaputt',
      'buch_zeichen_$_id': 'kaputt',
      'buch_einstellung': 'x;y',
    });
    final d = dienst(() async => http.Response('', 404));
    expect((await d.gemerkt()).map((b) => b.id), [_id]);
    expect(await d.zuletzt(), isEmpty);
    expect(await d.lesezeichen(_id), isEmpty);
    expect((await d.einstellung()).papier, 'hell');
  });
}
