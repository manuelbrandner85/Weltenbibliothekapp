import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/zeichen_lexikon.dart';
import 'package:weltenbibliothek/services/energie/zeichen_muster.dart';

int _nr = 0;
ZeichenEintrag _z(DateTime am, String was,
        {ZeichenArt art = ZeichenArt.tier, String stimmung = ''}) =>
    ZeichenEintrag(
        id: '${_nr++}', am: am, art: art, was: was, stimmung: stimmung);

ZeichenBefund? _befund(List<ZeichenBefund> b, String titel) =>
    b.where((x) => x.titel == titel).firstOrNull;

void main() {
  test('at least forty signs with tradition, question and source', () {
    expect(zeichenLexikon.length, greaterThanOrEqualTo(40));
    expect(zeichenLexikon.map((d) => d.name).toSet().length,
        zeichenLexikon.length);
    for (final d in zeichenLexikon) {
      expect(d.woher, isNotEmpty, reason: d.name);
      expect(d.frage, endsWith('?'), reason: d.name);
      expect(d.quelle.url, startsWith('https://'));
    }
    for (final a in ZeichenArt.values) {
      expect(zeichenLexikon.any((d) => d.art == a), isTrue, reason: a.titel);
    }
  });

  test('finds the meaning for what people type', () {
    expect(deutungZu('11:11')?.name, '11:11');
    expect(deutungZu('22:22')?.name, 'Schnapszahl');
    expect(deutungZu('333')?.name, '111, 222, 444 und andere');
    expect(deutungZu('13')?.name, '13');
    expect(deutungZu('12:34'), isNull);
    expect(deutungZu('zwei Elstern am Zaun')?.name, 'Elster');
    expect(deutungZu('weiße Feder')?.name, 'Weiße Feder');
    expect(deutungZu('graue Feder', art: ZeichenArt.feder)?.name, 'Feder');
    expect(deutungZu(''), isNull);
    expect(deutungZu('Rabe', art: ZeichenArt.himmel)?.name, 'Rabe');
  });

  test('binomial chance', () {
    expect(zufallsChance(0, 10, 0.5), 1);
    expect(zufallsChance(11, 10, 0.5), 0);
    expect(zufallsChance(1, 1, 0.25), closeTo(0.25, 1e-12));
    expect(zufallsChance(2, 2, 0.5), closeTo(0.25, 1e-12));
    expect(zufallsChance(8, 10, 0.5), closeTo(56 / 1024, 1e-9));
  });

  test('says nothing before there is enough', () {
    expect(
        zeichenMuster([
          for (var i = 0; i < zeichenMindestens - 1; i++)
            _z(DateTime(2026, 1, 1 + i, 9), 'Rabe'),
        ]),
        isEmpty);
  });

  test('always on Mondays stands out, spread out days do not', () {
    final montags = zeichenMuster([
      for (var i = 0; i < 10; i++) _z(DateTime(2026, 1, 5 + 7 * i, 9), 'Rabe'),
    ]);
    final w = _befund(montags, 'Wochentag')!;
    expect(w.text, contains('Montag: 10 von 10'));
    expect(w.gewicht, MusterGewicht.auffaellig);

    final verteilt = zeichenMuster([
      for (var i = 0; i < 28; i++) _z(DateTime(2026, 1, 5 + i, 9), 'Rabe'),
    ]);
    final v = _befund(verteilt, 'Wochentag')!;
    expect(v.gewicht, MusterGewicht.zufall);
    expect(v.text, contains('Zufall'));
  });

  test('many signs on one day count as one day', () {
    final b = zeichenMuster([
      for (var i = 0; i < 12; i++) _z(DateTime(2026, 1, 5, 7 + i), 'Rabe $i'),
    ]);
    expect(_befund(b, 'Wochentag'), isNull);
    expect(_befund(b, 'Mond'), isNull);
  });

  test('time of day, night counted without a claim', () {
    final abends = zeichenMuster([
      for (var i = 0; i < 12; i++) _z(DateTime(2026, 1, 5 + i, 19), 'Rabe'),
    ]);
    expect(
        _befund(abends, 'Tageszeit')!.gewicht, MusterGewicht.auffaellig);
    final nachts = zeichenMuster([
      for (var i = 0; i < 12; i++) _z(DateTime(2026, 1, 5 + i, 3), 'Rabe'),
    ]);
    expect(_befund(nachts, 'Tageszeit')!.gewicht, MusterGewicht.gezaehlt);
    expect(tageszeitVon(DateTime(2026, 1, 1, 23)), 0);
    expect(tageszeitVon(DateTime(2026, 1, 1, 6)), 1);
    expect(tageszeitVon(DateTime(2026, 1, 1, 11)), 2);
    expect(tageszeitVon(DateTime(2026, 1, 1, 17)), 3);
  });

  test('moon quarters', () {
    // Full moon 3 January 2026, 10:03 UTC. New moon 18 January, 19:52 UTC.
    expect(mondViertelVon(DateTime.utc(2026, 1, 3, 12)), 2);
    expect(mondViertelVon(DateTime.utc(2026, 1, 18, 12)), 0);
    final voll = zeichenMuster([
      for (var m = 0; m < 3; m++)
        for (var t = -1; t < 3; t++)
          _z(DateTime(2026, 1, 3 + t, 12).add(Duration(hours: m * 709)),
              'Eule'),
    ]);
    final mond = _befund(voll, 'Mond')!;
    expect(mond.text, contains('um den Vollmond'));
    expect(mond.gewicht, MusterGewicht.auffaellig);
  });

  test('repetition, pairs, most frequent sign and mood', () {
    final b = zeichenMuster([
      for (var i = 0; i < 4; i++) ...[
        _z(DateTime(2026, 1, 1 + 3 * i, 9), 'Ein Rabe', stimmung: 'ruhig'),
        _z(DateTime(2026, 1, 1 + 3 * i, 15), 'zwei Raben, Rabe',
            stimmung: 'ruhig'),
        _z(DateTime(2026, 1, 1 + 3 * i, 18), '11:11', art: ZeichenArt.zahl),
      ],
    ]);
    expect(_befund(b, 'Dein häufigstes Zeichen')!.text, contains('8-mal'));
    expect(_befund(b, 'Kurz hintereinander')!.text, contains('4-mal'));
    expect(_befund(b, 'Oft am selben Tag')!.text, contains('4 Tagen'));
    expect(_befund(b, 'Deine Stimmung')!.text, contains('Ruhig'));
  });

  test('takes over the older diary once', () async {
    SharedPreferences.setMockInitialValues({
      'synchronizitaeten_v1': [
        '{"category":"numbers","note":"11:11","created":"2026-05-01T11:11:00"}',
        '{"category":"sign","note":"Feder","created":"2026-05-02T08:00:00"}',
        'damaged',
      ],
    });
    final alt = await alteZufaelle();
    expect(alt.length, 2);
    expect(alt.first.art, ZeichenArt.zahl);
    expect(await zeichenAblage.uebernimm(alt), 2);
    expect(await zeichenAblage.uebernimm(await alteZufaelle()), 0);
    final liste = await zeichenAblage.alle();
    expect(liste.length, 2);
    expect(liste.first.am, DateTime(2026, 5, 1, 11, 11));
  });
}
