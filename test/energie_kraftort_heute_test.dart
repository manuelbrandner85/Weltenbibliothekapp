import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/kraftort_heute_uebungen.dart';
import 'package:weltenbibliothek/services/energie/kraftort_heute_wahl.dart';
import 'package:weltenbibliothek/widgets/karten/karten_welten.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nearest places of the Energie map come first', () {
    // Munich: Altötting lies about 82 km away.
    final nahe = naheKraftorte(energieOrte, 48.137, 11.575);
    expect(nahe.length, 6);
    expect(nahe.first.ort.name, 'Altötting');
    expect(nahe.first.km, closeTo(82, 2));
    for (var i = 1; i < nahe.length; i++) {
      expect(nahe[i].km, greaterThanOrEqualTo(nahe[i - 1].km));
    }
  });

  test('suggestion stays for the day and prefers new places', () {
    final nahe = naheKraftorte(energieOrte, 48.137, 11.575);
    final tag = DateTime(2026, 12, 21, 7);
    final a = kraftortVorschlag(nahe, {}, tag)!;
    final b = kraftortVorschlag(nahe, {}, DateTime(2026, 12, 21, 23))!;
    expect(a.ort.name, b.ort.name);
    expect(a.km, lessThanOrEqualTo(kraftortTagesausflug));
    expect(kraftortVorschlag(nahe, {a.ort.name}, tag)!.ort.name,
        isNot(a.ort.name));
    // Everything visited: still a suggestion.
    expect(
        kraftortVorschlag(nahe, {for (final n in nahe) n.ort.name}, tag),
        isNotNull);
    final woche = {
      for (var i = 0; i < 7; i++)
        kraftortVorschlag(nahe, {}, DateTime(2026, 12, 21 + i))!.ort.name,
    };
    expect(woche.length, greaterThan(1));
    expect(kraftortVorschlag([], {}, tag), isNull);
    // Far away from everything the nearest two take turns.
    final fern = naheKraftorte(energieOrte, -60, -140);
    expect(kraftortVorschlag(fern, {}, tag), isNotNull);
  });

  test('distances in words', () {
    expect(kraftortWeg(0.42), '400 Meter');
    expect(kraftortWeg(4.23), '4,2 Kilometer');
    expect(kraftortWeg(119.6), '120 Kilometer');
    expect(kraftortRoute(48.1, 11.5),
        'https://www.google.com/maps/dir/?api=1&destination=48.1,11.5');
  });

  test('every kind of place on the map has its own exercise', () {
    final arten = {for (final o in energieOrte) o.category};
    expect(kraftortUebungen.keys.toSet().containsAll(arten), isTrue,
        reason: '$arten');
    for (final u in [...kraftortUebungen.values, kraftortUebungEigen]) {
      expect(u.schritte.length, 3);
      expect(u.rueckblick, endsWith('?'));
    }
  });

  test('visits and own places are kept', () async {
    await KraftortSpeicher.besucht(
        KraftortBesuch('Altötting', DateTime(2026, 5, 1), notiz: 'Ruhig'));
    await KraftortSpeicher.besucht(
        KraftortBesuch('Untersberg', DateTime(2026, 6, 1)));
    var b = await KraftortSpeicher.besuche();
    expect([for (final x in b) x.name], ['Untersberg', 'Altötting']);
    expect(b.last.notiz, 'Ruhig');
    b = await KraftortSpeicher.besuchWeg(b.first);
    expect(b.single.name, 'Altötting');

    const eiche = EigenerKraftort('Eiche am Bach', 50, 8);
    await KraftortSpeicher.eigenerDazu(eiche);
    await KraftortSpeicher.eigenerDazu(
        const EigenerKraftort('Eiche am Bach', 50.1, 8));
    var e = await KraftortSpeicher.eigene();
    expect(e.single.lat, 50.1);
    e = await KraftortSpeicher.eigenerWeg(eiche);
    expect(e, isEmpty);
    expect(KraftortSpeicher.besucheLesen('kaputt'), isEmpty);
    expect(KraftortSpeicher.besucheLesen('[{"name":3}]'), isEmpty);
  });
}
