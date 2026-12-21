import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/altar.dart';
import 'package:weltenbibliothek/services/energie/altar.dart';
import 'package:weltenbibliothek/services/energie/altar_bilder.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final t0 = DateTime(2026, 12, 21, 18);
  DateTime nach(int minuten) => t0.add(Duration(minutes: minuten));

  group('candle', () {
    test('burns by the clock and goes out', () {
      final l = AltarLicht(t0, 60, 'für Oma');
      expect(l.brennt(nach(30)), isTrue);
      expect(l.wachs(nach(30)), closeTo(.5, 1e-9));
      expect(l.rest(nach(30)), const Duration(minutes: 30));
      expect(l.aus(nach(60)), isTrue);
      expect(l.brennt(nach(500)), isFalse);
      expect(l.wachs(nach(500)), 0);
      // A clock set back does not make new wax.
      expect(l.wachs(nach(-30)), 1);
    });

    test('blown out it waits', () {
      final l = AltarLicht(t0, 60, '').ausblasen(nach(15));
      expect(l.brennt(nach(20)), isFalse);
      expect(l.rest(nach(600)), const Duration(minutes: 45));
      final w = l.wieder(nach(600));
      expect(w.brennt(nach(610)), isTrue);
      expect(w.rest(nach(610)), const Duration(minutes: 35));
    });

    test('remaining time in words', () {
      expect(
          altarRest(const Duration(minutes: 125)), 'noch 2 Stunden 5 Minuten');
      expect(altarRest(const Duration(minutes: 60)), 'noch 1 Stunde');
      expect(altarRest(const Duration(seconds: 20)), 'noch 1 Minute');
    });
  });

  group('table', () {
    final f = AltarFlaeche(altarRaeume.first.tisch, 400, 500);

    test('corners and way back', () {
      final e = altarRaeume.first.tisch;
      expect((f.bild(0, 0) - Offset(e[0] * 400, e[1] * 500)).distance,
          lessThan(1e-6));
      expect((f.bild(1, 1) - Offset(e[4] * 400, e[5] * 500)).distance,
          lessThan(1e-6));
      for (final (u, v) in const [(.2, .3), (.5, .5), (.9, .8)]) {
        final o = f.tisch(f.bild(u, v));
        expect(o.dx, closeTo(u, 1e-9));
        expect(o.dy, closeTo(v, 1e-9));
      }
    });

    test('things in front are larger, circles lie flat', () {
      expect(f.massstab(1), greaterThan(f.massstab(0) * 1.2));
      expect(f.neigung(.5), inExclusiveRange(.1, .9));
      // Half way back looks nearer to the back edge.
      expect(f.bild(.5, .5).dy,
          lessThan((f.bild(.5, 0).dy + f.bild(.5, 1).dy) / 2));
    });

    test('nothing leaves the table', () {
      const d = AltarDing(id: '1', art: AltarArt.schale, u: .5, v: .5);
      expect(d.nach(3, -2).u, lessThan(1));
      expect(d.nach(3, -2).v, greaterThan(0));
      final tuch = const AltarDing(id: '2', art: AltarArt.tuch, u: .5, v: .5)
          .gross(9)
          .nach(1, 1);
      expect(tuch.u + tuch.halbU, lessThanOrEqualTo(1 + 1e-9));
      expect(tuch.v + tuch.halbV, lessThanOrEqualTo(1 + 1e-9));
    });
  });

  test('cloths first, then from back to front', () {
    final a = Altar(id: '1', am: t0, name: 'A', raum: 'fenster', dinge: const [
      AltarDing(id: 'vorn', art: AltarArt.schale, u: .5, v: .8),
      AltarDing(id: 'hinten', art: AltarArt.blumen, u: .5, v: .2),
      AltarDing(id: 'tuch', art: AltarArt.tuch, u: .5, v: .5),
    ]);
    expect(a.folge.map((d) => d.id), ['tuch', 'hinten', 'vorn']);
  });

  group('light of the moment', () {
    double hell(DateTime d) {
      final s = AltarStimmung.jetzt(d);
      return s.r + s.g + s.b;
    }

    test('noon, evening, night', () {
      final mittag = AltarStimmung.jetzt(DateTime.utc(2026, 6, 21, 11, 20));
      expect(mittag.sonne, closeTo(64.4, 1));
      expect(mittag.worte, contains('Sommer'));
      expect(hell(DateTime.utc(2026, 12, 21, 11)),
          lessThan(hell(DateTime.utc(2026, 6, 21, 11))));
      final nacht = AltarStimmung.jetzt(DateTime.utc(2026, 12, 9, 23));
      expect(nacht.sonne, lessThan(-12));
      expect(nacht.b, greaterThan(nacht.r));
    });

    test('a full moon lights the night', () {
      // Full moon 24 December 2026, new moon 9 December 2026.
      final voll = DateTime.utc(2026, 12, 24, 0);
      expect(AltarStimmung.jetzt(voll).worte, contains('Vollmond'));
      expect(AltarStimmung.jetzt(voll).mond, greaterThan(40));
      expect(AltarStimmung.jetzt(DateTime.utc(2026, 12, 9)).worte,
          contains('Neumond'));
      expect(hell(voll), greaterThan(hell(DateTime.utc(2026, 12, 9)) * 1.3));
    });
  });

  test('keep, change, delete', () async {
    final a = Altar(
      id: '1',
      am: t0,
      name: 'Zuhause',
      raum: 'garten',
      dinge: altarAnfang(),
      anliegen: [AltarAnliegen(t0, 'für Oma', 60)],
    );
    await AltarBuch.sichere(a);
    final kerze = a.dinge.firstWhere((d) => d.art.brennt);
    await AltarBuch.sichere(
        a.ersetze(kerze.mitLicht(AltarLicht(t0, 60, 'für Oma'))));
    final g = (await AltarBuch.alle()).single;
    expect(g.dinge.length, a.dinge.length);
    expect(g.brennen(nach(10)), 1);
    expect(g.anliegen.single.text, 'für Oma');
    expect(altarRaum(g.raum).name, 'Wintergarten');
    await AltarBuch.loesche('1');
    expect(await AltarBuch.alle(), isEmpty);
  });

  test('visible part of a picture', () {
    final p = Uint8List(4 * 4 * 4);
    void punkt(int x, int y, List<int> f) =>
        p.setRange((y * 4 + x) * 4, (y * 4 + x) * 4 + 4, f);
    expect(AltarBilder.sichtbar(p, 4, 4), isNull);
    punkt(1, 1, [0, 0, 0, 255]);
    punkt(2, 3, [255, 200, 90, 255]);
    expect(AltarBilder.sichtbar(p, 4, 4), const Rect.fromLTRB(1, 1, 3, 4));
    expect(AltarBilder.sichtbar(p, 4, 4, leuchtet: true),
        const Rect.fromLTRB(2, 3, 3, 4));
  });
}
