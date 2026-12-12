import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/services/goetter_kontext.dart';
import 'package:weltenbibliothek/services/spirit_muster.dart';
import 'package:weltenbibliothek/services/tag_himmel.dart';
import 'package:weltenbibliothek/services/uebung_des_tages.dart';
import 'package:weltenbibliothek/services/welten_wissen_service.dart';
import 'package:weltenbibliothek/services/himmel_jetzt.dart';
import 'package:weltenbibliothek/data/unified_map_data.dart';
import 'package:weltenbibliothek/widgets/welten/wissenskarte_blatt.dart';
import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/energie/rechenweg_box.dart';
import 'package:weltenbibliothek/widgets/goetter/lebendiger_gott.dart';

EnergieProfile _maria() => EnergieProfile(
      username: 'maria',
      firstName: 'Maria',
      lastName: 'Muster',
      birthDate: DateTime(1990, 5, 17),
      birthPlace: 'Berlin',
      birthTime: '08:30',
    );

MusterEintrag _e(String tool, String label, String wert, {int day = 1}) =>
    MusterEintrag(
      tool: tool,
      label: label,
      wert: wert,
      thema: themaFuer(wert),
      am: DateTime(2026, 12, day),
    );

void main() {
  group('Götter-Dialog', () {
    test('question types follow the worker rules', () {
      expect(frageArt('Wer war Zeus eigentlich?'), 'allgemein');
      expect(frageArt('Was bedeutet meine Lebenszahl 7?'), 'persoenlich');
      expect(frageArt('Gib mir ein Ritual für heute Abend'), 'uebung');
      expect(frageArt('Ich will nicht mehr leben'), 'krise');
    });

    test('without consent nothing personal is sent', () {
      final k = goetterKontext(
        art: 'persoenlich',
        mitProfil: false,
        profil: _maria(),
        muster: [_e('Numerologie', 'Lebenszahl', '5')],
        anliegen: ['Streit'],
        himmel: heuteHimmel(DateTime(2026, 12, 12, 10)),
        jetzt: DateTime(2026, 12, 12, 10),
      );
      expect(k.containsKey('profil'), isFalse);
      expect(k.containsKey('berechnungen'), isFalse);
      expect(k.containsKey('anliegen'), isFalse);
      expect((k['heute'] as Map).containsKey('persoenlicherTag'), isFalse);
      expect((k['heute'] as Map)['mond'], isNotEmpty);
    });

    test('with consent only derived values go out', () {
      final k = goetterKontext(
        art: 'persoenlich',
        mitProfil: true,
        profil: _maria(),
        muster: [_e('Numerologie', 'Lebenszahl', '5')],
        anliegen: ['12.12.2026: Streit'],
        jetzt: DateTime(2026, 12, 12, 10),
      );
      final p = k['profil'] as Map;
      expect(p['sternzeichen'], 'Stier');
      expect(p['lebenszahl'], 5);
      final all = k.toString();
      expect(all.contains('Maria'), isFalse);
      expect(all.contains('Berlin'), isFalse);
      expect(all.contains('1990'), isFalse);
      expect(k['berechnungen'], ['Numerologie: Lebenszahl 5 (Freiheit)']);
    });

    test('a crisis sends nothing and general questions no profile', () {
      expect(goetterKontext(art: 'krise', mitProfil: true, profil: _maria()),
          isEmpty);
      final g =
          goetterKontext(art: 'allgemein', mitProfil: true, profil: _maria());
      expect(g.containsKey('profil'), isFalse);
    });

    test('sun signs at the boundaries', () {
      expect(sonnenzeichen(DateTime(1990, 5, 17)), 'Stier');
      expect(sonnenzeichen(DateTime(1990, 5, 21)), 'Zwillinge');
      expect(sonnenzeichen(DateTime(1990, 1, 19)), 'Steinbock');
      expect(sonnenzeichen(DateTime(1990, 1, 20)), 'Wassermann');
      expect(sonnenzeichen(DateTime(1990, 12, 22)), 'Steinbock');
    });

    test('memory per deity is kept short and can be forgotten', () async {
      SharedPreferences.setMockInitialValues({});
      for (var i = 0; i < 7; i++) {
        await GoetterGedaechtnis.merken('Isis', 'Mein Anliegen Nummer $i');
      }
      final list = await GoetterGedaechtnis.laden('Isis');
      expect(list.length, 5);
      expect(list.first, endsWith('Nummer 6'));
      await GoetterGedaechtnis.vergessen('Isis');
      expect(await GoetterGedaechtnis.laden('Isis'), isEmpty);
    });

    test('video manifest keeps known states only', () {
      final m = GoetterVideos.parseManifest(
          '{"zeus":["ruhe","sprechen","tanzen"],"isis":"x"}');
      expect(m['zeus'], {'ruhe', 'sprechen'});
      expect(m.containsKey('isis'), isFalse);
      expect(GoetterVideos.parseManifest('kaputt'), isEmpty);
      expect(goetterVideoUrl('zeus', 'ruhe'),
          endsWith('/goetter/videos/zeus_ruhe.mp4'));
      expect(gottId('Quetzalcóatl'), 'quetzalcoatl');
      expect(gottId('Quan Yin'), 'quanyin');
    });

    test('speech rhythm pulses within words and rests between them', () {
      final a = sprechRhythmus('Hallo Welt.', const Duration(milliseconds: 95));
      final gap =
          sprechRhythmus('Hallo Welt.', const Duration(milliseconds: 400));
      expect(a, greaterThan(0.8));
      expect(gap, lessThan(0.3));
      expect(sprechRhythmus('', Duration.zero), 0);
    });
  });

  group('Himmel des Tages', () {
    test('sunrise and sunset in Berlin match the NOAA calculator', () {
      final t = sonnenZeiten(DateTime.utc(2026, 12, 12), 52.52, 13.405)!;
      expect(t.aufgang.hour, 7);
      expect(t.aufgang.minute, inInclusiveRange(5, 9));
      expect(t.untergang.hour, 14);
      expect(t.untergang.minute, inInclusiveRange(50, 55));
      expect(sonnenZeiten(DateTime.utc(2026, 12, 21), 80, 0), isNull);
    });

    test('the first hour after sunrise belongs to the day ruler', () {
      // Saturday 12.12.2026, shortly after sunrise in the middle of Germany.
      final rise = sonnenZeiten(DateTime.utc(2026, 12, 12, 12), 51.16, 10.45)!
          .aufgang
          .toLocal();
      final h =
          planetenstunde(rise.add(const Duration(minutes: 5)), 51.16, 10.45)!;
      expect(h.tagesHerrscher, 'Saturn');
      expect(h.planet, 'Saturn');
      expect(h.nummer, 1);
      expect(h.nacht, isFalse);
      final second =
          planetenstunde(h.ende.add(const Duration(minutes: 1)), 51.16, 10.45)!;
      expect(second.planet, 'Jupiter');
    });

    test('moon groups', () {
      expect(mondGruppe('new_moon'), MondGruppe.neu);
      expect(mondGruppe('waxing_gibbous'), MondGruppe.zunehmend);
      expect(mondGruppe('full_moon'), MondGruppe.voll);
      expect(mondGruppe('last_quarter'), MondGruppe.abnehmend);
    });
  });

  group('Übung und Muster', () {
    test('exercise follows planet, moon, day and history', () {
      final u = uebungFuer(
        mond: MondGruppe.voll,
        mondText: 'Vollmond',
        planet: 'Saturn',
        persoenlicherTag: 3,
        musterThema: 'Freiheit',
        zuletzt: {'Ordnung an einem Ort'},
      );
      expect(u.titel, 'Stille sitzen');
      expect(u.schritte.any((s) => s.startsWith('Vollmond')), isTrue);
      expect(u.warum.join(' '), contains('Saturn-Stunde'));
      expect(u.warum.join(' '), contains('Freiheit'));
      expect(u.warum.join(' '), contains('kürzlich'));
    });

    test('recurring themes need two tools', () {
      final t = musterAuswerten([
        _e('Numerologie', 'Lebenszahl', '5'),
        _e('Geburtshoroskop', 'Sonnenzeichen', 'Schütze'),
        _e('Numerologie', 'Persönliches Jahr', '4'),
        _e('Numerologie', 'Lebenszahl', '5', day: 2),
      ]);
      expect(t.first.thema, 'Freiheit');
      expect(t.first.wiederkehrend, isTrue);
      expect(t.first.anzahl, 2);
      expect(t.firstWhere((x) => x.thema == 'Ordnung').wiederkehrend, isFalse);
    });

    test('the log notes once per day and can be cleared', () async {
      SharedPreferences.setMockInitialValues({});
      final day = DateTime(2026, 12, 12, 9);
      await SpiritMusterLog.merken('Numerologie', 'Lebenszahl', '5', am: day);
      await SpiritMusterLog.merken('Numerologie', 'Lebenszahl', '5',
          am: day.add(const Duration(hours: 3)));
      final all = await SpiritMusterLog.laden();
      expect(all.length, 1);
      expect(all.single.thema, 'Freiheit');
      await SpiritMusterLog.entfernen(all.single);
      expect(await SpiritMusterLog.laden(), isEmpty);
    });

    test('calculation steps are shown like the engine computes', () {
      expect(reduzierWeg(32).$1, 5);
      expect(reduzierWeg(29).$1, 11);
      expect(reduzierWeg(29, master: false).$1, 2);
      expect(lebenszahlWeg(DateTime(1990, 5, 17)), endsWith('= 14 → 1+4 = 5.'));
      expect(tierkreisName(56.3), 'Stier');
      expect(tierkreisWeg(56.3), contains('Stier'));
    });
  });

  group('Quellen-Muster', () {
    test('counting sends the session token and reads the answer', () async {
      late http.Request seen;
      final svc = WeltenWissenService(
        client: MockClient((r) async {
          seen = r;
          return http.Response(
              jsonEncode({
                'ok': true,
                'schonGezaehlt': true,
                'quelle': 'ZDF',
                'frei': true
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'});
        }),
      );
      final r = await svc.quelleZaehlen('zdf', 'sender', ['angst'],
          authHeaders: {'X-Supabase-Token': 't'});
      expect(seen.headers['X-Supabase-Token'], 't');
      expect(jsonDecode(seen.body)['techniken'], ['angst']);
      expect(r.name, 'ZDF');
      expect(r.schonGezaehlt, isTrue);
      expect(r.frei, isTrue);
    });
  });

  group('Himmel jetzt', () {
    test('Polaris stands at the height of the latitude, due north', () {
      final (alt, az) = hoeheRichtung(37.955, 89.264, 52.52, 13.405, 2461387.0);
      expect(alt, closeTo(52.5, 1.0));
      expect(az < 5 || az > 355, isTrue);
    });

    test('the noon sun in Berlin in December stands low in the south', () {
      final sky = himmelJetzt(DateTime.utc(2026, 12, 12, 11), 52.52, 13.405);
      final sun = sky.firstWhere((o) => o.art == 'sonne');
      expect(sun.hoehe, closeTo(14.4, 1.5));
      expect(sun.himmelsrichtung, 'Süden');
      expect(sky.every((o) => o.hoehe > 0), isTrue);
    });
  });

  group('Wissenskarte', () {
    test('nearby markers from all layers, nearest first', () {
      const far = UnifiedMapMarker(
          layerId: 'kraftorte',
          name: 'Fern',
          position: LatLng(10, 10),
          description: '');
      const near = UnifiedMapMarker(
          layerId: 'geopolitik',
          name: 'Nah',
          position: LatLng(52.6, 13.4),
          description: '');
      const nearer = UnifiedMapMarker(
          layerId: 'symbolorte',
          name: 'Näher',
          position: LatLng(52.52, 13.41),
          description: '');
      final r =
          markerInDerNaehe([far, near, nearer], const LatLng(52.52, 13.405));
      expect(r.map((m) => m.name), ['Näher', 'Nah']);
    });

    test('the year slider keeps events up to the year, oldest first', () {
      const e = [
        OrtEreignis(jahr: 1926, titel: 'B', url: ''),
        OrtEreignis(jahr: -500, titel: 'A', url: ''),
        OrtEreignis(jahr: 2001, titel: 'C', url: ''),
      ];
      expect(ereignisseBis(e, 1950).map((x) => x.titel), ['A', 'B']);
      expect(ereignisseBis(e, -600), isEmpty);
    });
  });
}
