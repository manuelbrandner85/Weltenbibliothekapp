import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/data/energie/lichtkreis_orte.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/lichtkreis_erde_screen.dart';
import 'package:weltenbibliothek/services/energie/lichtkreis.dart';

Map<String, dynamic> _licht(String id, String ort, {bool dabei = false}) => {
      'id': id,
      'fuer': 'Oma',
      'gruss': '',
      'ort': ort,
      'name': '',
      'created_at': '2026-12-21T10:00:00Z',
      'expires_at': '2026-12-28T10:00:00Z',
      'mit': dabei ? 3 : 2,
      'dabei': dabei,
      'mein': false,
      'entfernbar': false,
    };

class _Probe implements LichtkreisQuelle {
  final lichter = [_licht('a', 'DE-BY')];
  Object? wirft;
  final getan = <String>[];
  bool gestoppt = false;

  void _tu(String was) {
    if (wirft != null) throw wirft!;
    getan.add(was);
  }

  @override
  Future<Map<String, dynamic>> liste() async =>
      {'konto': true, 'lichter': lichter};
  @override
  Future<void> neu(String fuer, String gruss, String ort,
          {required bool mitName}) async =>
      _tu('neu $fuer|$gruss|$ort|$mitName');
  @override
  Future<void> mit(String licht, {required bool an}) async {
    _tu('mit $licht $an');
    lichter[0] = _licht('a', 'DE-BY', dabei: an);
  }

  @override
  Future<void> weg(String licht) async => _tu('weg $licht');
  @override
  Future<bool> melde(String licht, String grund, String notiz) async {
    _tu('melde $licht $grund');
    return licht == 'a';
  }

  @override
  void Function() hoere(void Function() neu) => () => gestoppt = true;
}

void main() {
  test('places: every code once and in the form the server takes', () {
    final form = RegExp(r'^[A-Z]{2}(-[A-Z0-9]{1,3})?$');
    final codes = <String>{};
    for (final o in lichtOrte) {
      expect(form.hasMatch(o.code), isTrue, reason: o.code);
      expect(codes.add(o.code), isTrue, reason: o.code);
      expect(o.breite.abs(), lessThan(75));
      expect(o.laenge.abs(), lessThanOrEqualTo(180));
      expect(lichtOrt(o.land), isNotNull, reason: o.code);
    }
    expect(lichtOrt('DE-BY')!.ganz, 'Bayern, Deutschland');
  });

  test('a light lies near its region, always at the same place', () {
    final a = KreisLicht.fromJson(_licht('a', 'DE-BY'));
    final b = KreisLicht.fromJson(_licht('b7', 'DE-BY'));
    final o = lichtOrt('DE-BY')!;
    expect(a.punkt, KreisLicht.fromJson(_licht('a', 'DE-BY')).punkt);
    expect(a.punkt, isNot(b.punkt));
    expect((a.punkt!.$1 - o.breite).abs(), lessThan(.51));
    expect((a.punkt!.$2 - o.laenge).abs(), lessThan(1));
    expect(KreisLicht.fromJson(_licht('a', 'QQ')).punkt, isNull);
  });

  test('time left in words', () {
    final jetzt = DateTime(2026, 12, 21, 12);
    String nach(Duration d) => lichtRest(jetzt.add(d), jetzt);
    expect(nach(const Duration(days: 6, hours: 5)), 'noch 6 Tage');
    expect(nach(const Duration(hours: 30)), 'noch 1 Tag');
    expect(nach(const Duration(hours: 5)), 'noch 5 Stunden');
    expect(nach(const Duration(minutes: 20)), 'geht bald aus');
    expect(nach(const Duration(minutes: -1)), 'erloschen');
  });

  test('globe: middle, edges and far side', () {
    const blick = ErdBlick(0, 0, Offset(100, 100), 50);
    final (mitte, z) = blick.ort(0, 0);
    expect((mitte - const Offset(100, 100)).distance, lessThan(1e-9));
    expect(z, closeTo(1, 1e-9));
    // North is up, east is right.
    expect(blick.ort(90, 0).$1.dy, closeTo(50, 1e-9));
    expect(blick.ort(0, 90).$1.dx, closeTo(150, 1e-9));
    expect(blick.ort(0, 180).$2, closeTo(-1, 1e-9));
    const berlin = ErdBlick(52.5, 13.4, Offset.zero, 1);
    expect(berlin.ort(52.5, 13.4).$1.distance, lessThan(1e-9));
  });

  test('lighting, lighting along, reporting', () async {
    final q = _Probe();
    final k = Lichtkreis(q);
    await k.lade();
    expect(k.konto, isTrue);
    await k.zuende(' Oma ', ' Gute Besserung ', 'AT-7', mitName: false);
    expect(q.getan.last, 'neu Oma|Gute Besserung|AT-7|false');
    await k.leuchteMit(k.lichter!.single);
    expect(k.lichter!.single.dabei, isTrue);
    expect(k.lichter!.single.mit, 3);
    await k.leuchteMit(k.lichter!.single);
    expect(q.getan.last, 'mit a false');
    await k.melde(k.lichter!.single, 'spam', '');
    expect(q.getan.last, 'melde a spam');
    // A light that is gone cannot be reported any more.
    await expectLater(
        k.melde(KreisLicht.fromJson(_licht('b', 'DE')), 'spam', ''),
        throwsA(isA<LichtkreisFehler>()
            .having((e) => e.text, 'text', contains('erloschen'))));
    k.dispose();
    expect(q.gestoppt, isTrue);
  });

  test('errors of the server in plain words', () async {
    final q = _Probe();
    final k = Lichtkreis(q);
    await k.lade();
    Future<LichtkreisFehler> fehler(Object e) async {
      q.wirft = e;
      try {
        await k.zuende('Oma', '', 'DE', mitName: false);
      } on LichtkreisFehler catch (e) {
        return e;
      }
      fail('no error');
    }

    PostgrestException code(String c) =>
        PostgrestException(message: '', code: c);
    expect((await fehler(code('28000'))).konto, isTrue);
    expect((await fehler(code('54000'))).text, contains('drei Lichter'));
    expect((await fehler(code('22023'))).text, contains('Links'));
    expect((await fehler(TimeoutException(''))).text,
        contains('Keine Verbindung'));
    k.dispose();
  });
}
