import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/klartraum_lektionen.dart';
import 'package:weltenbibliothek/data/energie/klartraum_techniken.dart';
import 'package:weltenbibliothek/services/energie/klartraum_erinnerung.dart';
import 'package:weltenbibliothek/services/energie/klartraum_kurs.dart';

KlartraumNacht _nacht(String tag,
        {bool erinnert = true, bool klar = false, String technik = 'keine'}) =>
    KlartraumNacht(
        tag: tag, erinnert: erinnert, klar: klar, technik: technik);

void main() {
  test('thirty different lessons with text and two exercises', () {
    expect(klartraumTage.length, KlartraumStand.tage);
    expect(klartraumTage.map((t) => t.titel).toSet().length, 30);
    for (final t in klartraumTage) {
      expect(t.text.length, greaterThan(250), reason: t.titel);
      expect(t.tagsueber, isNotEmpty);
      expect(t.abends, isNotEmpty);
    }
    expect(klartraumWochen.keys.every((k) => k >= 1 && k <= 30), isTrue);
  });

  test('techniques have steps and https sources', () {
    expect(klartraumTechniken.map((t) => t.id),
        containsAll(['mild', 'wbtb', 'wild']));
    for (final t in klartraumTechniken) {
      expect(t.schritte.length, greaterThanOrEqualTo(4));
      expect(t.quellen, isNotEmpty);
      for (final q in t.quellen) {
        expect(q.url, startsWith('https://'));
      }
    }
    expect(klartraumTechnikName('mild'), 'MILD');
    expect(klartraumTechnikName('keine'), 'Keine Übung');
  });

  test('one lesson a day, a pause costs nothing', () {
    final mo = DateTime(2026, 12, 21, 9);
    final di = DateTime(2026, 12, 22, 9);
    var s = const KlartraumStand();
    expect(s.offenBis(mo), 1);
    expect(identical(s.nach(2, mo), s), isTrue);

    s = s.nach(1, mo);
    expect(s.fertig, 1);
    expect(s.offenBis(mo), 1);
    expect(s.nach(2, mo).fertig, 1);
    expect(s.offenBis(di), 2);
    expect(s.offenBis(DateTime(2027, 2, 1)), 2);
    expect(s.nach(2, di).fertig, 2);

    const ende = KlartraumStand(fertig: 30, zuletzt: '2026-12-21');
    expect(ende.geschafft, isTrue);
    expect(ende.offenBis(di), 30);
  });

  test('progress survives a restart and damaged data starts again', () async {
    SharedPreferences.setMockInitialValues({});
    expect(
        await const KlartraumStand(fertig: 4, zuletzt: '2026-12-21')
            .speichere(),
        isTrue);
    expect((await KlartraumStand.lade()).fertig, 4);
    SharedPreferences.setMockInitialValues({'klartraum_kurs_v1': '{'});
    expect((await KlartraumStand.lade()).fertig, 0);
  });

  test('statistics join the morning log and the dream journal', () {
    final s = KlartraumStatistik([
      _nacht('2026-12-21', klar: true, technik: 'mild'),
      _nacht('2026-12-20', erinnert: false, technik: 'mild'),
      _nacht('2026-12-19'),
      _nacht('2026-12-10', erinnert: false),
      _nacht('2027-01-05'), // still to come, not counted
    ], [
      {'dream_date': '2026-12-20', 'lucid': false},
      {'dream_date': '2026-12-01', 'lucid': true},
      {'dream_date': 'damaged'},
    ], DateTime(2026, 12, 21, 8));
    expect(s.gesamt, 5);
    expect(s.erinnert, 4);
    expect(s.klar, 2);
    expect(s.prozentErinnert, 80);
    expect(s.serie, 3);
    expect(s.proTechnik['mild'], [2, 1]);
    expect(s.wochen.length, 4);
    expect(s.wochen.last, [3, 3, 1]);
    expect(s.wochen[2], [1, 0, 0]);
  });

  test('empty statistics', () {
    final s = KlartraumStatistik(const [], const [], DateTime(2026, 12, 21));
    expect(s.gesamt, 0);
    expect(s.prozentErinnert, 0);
    expect(s.serie, 0);
  });

  test('reminder times are sorted, unique and in the future', () {
    expect(KlartraumErinnerung.ordne([900, 60, 900, -5, 2000]), [60, 900]);
    expect(KlartraumErinnerung.ordne([5, 4, 3, 2, 1]).length,
        KlartraumErinnerung.hoechstens);
    expect(KlartraumErinnerung.ordne([], wennLeer: [60]), [60]);

    final jetzt = DateTime(2026, 12, 21, 12);
    final t = KlartraumErinnerung.termine([600, 900], jetzt);
    expect(t.length, KlartraumErinnerung.tage * 2 - 1);
    expect(t.first, DateTime(2026, 12, 21, 15));
    expect(t.every((x) => x.isAfter(jetzt)), isTrue);
  });
}
