// Preview pictures of "Mein Wissen" (Weltenbibliothek 7.0, points 38 to 47)
// with sample data and no backend: hub, Mein Weg, Für dich, Entdecken,
// Zeitreise, Weltblick, Themen beobachten, Forschungsräume, Wissenstresor,
// Ohne Internet, Lesebegleiter and the companion inside a book.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/data/buecher/buch_katalog.dart';
import 'package:weltenbibliothek/screens/mein_wissen/buch_begleiter.dart';
import 'package:weltenbibliothek/screens/mein_wissen/entdecken_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/forschungsraeume_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/fuer_dich_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/lesebegleiter_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/mein_weg_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/mein_wissen_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/ohne_internet_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/themen_wache_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/tresor_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/weltblick_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/zeitreise_screen.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche.dart';
import 'package:weltenbibliothek/services/buecher_service.dart';
import 'package:weltenbibliothek/services/mein_wissen/forschungsraum.dart';
import 'package:weltenbibliothek/services/mein_wissen/lese_hilfe.dart';
import 'package:weltenbibliothek/services/mein_wissen/lese_spur.dart';
import 'package:weltenbibliothek/services/mein_wissen/mein_wissen.dart';
import 'package:weltenbibliothek/services/mein_wissen/themen_wache.dart';
import 'package:weltenbibliothek/services/mein_wissen/tresor.dart';
import 'package:weltenbibliothek/services/mein_wissen/weltblick.dart';
import 'package:weltenbibliothek/services/mein_wissen/wissens_profil.dart';
import 'package:weltenbibliothek/services/mein_wissen/zeitreise.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _ordner = 'mein_wissen';
final _jetzt = DateTime(2026, 12, 19, 9, 30);

Kandidat _k(String q, String id, String titel, String unter, String welt) =>
    Kandidat(quelle: q, id: id, titel: titel, untertitel: unter, welt: welt, text: '');

final _profil = WissensProfil.aus([
  for (final (t, w) in const [
    ('Die Templer', 'vorhang'),
    ('Templer und der Heilige Gral', 'vorhang'),
    ('Geheimbünde der Neuzeit', 'vorhang'),
    ('Die Pyramiden von Gizeh', 'materie'),
    ('Atlantis bei Platon', 'materie'),
    ('Chakren und Energiekörper', 'energie'),
  ])
    Signal(titel: t, welt: w, quelle: 'akte', id: t, zeit: _jetzt),
], jetzt: _jetzt);

class _Wachen implements ThemenWachenSpeicher {
  @override
  bool get angemeldet => true;
  @override
  Future<List<ThemenWache>> alle() async => const [];
  @override
  Future<void> neu(String thema) async {}
  @override
  Future<void> entferne(String id) async {}
  @override
  Future<List<Never>> funde(String thema) async => const [];
}

class _Raeume implements RaumSpeicher {
  @override
  bool get angemeldet => true;
  @override
  Future<List<Forschungsraum>> meine() async => const [];
  @override
  Future<String> neu(String titel, String thema) async => 'x';
  @override
  Future<void> loeschen(String raumId) async {}
  @override
  Future<void> einladen(String raumId, String name) async {}
  @override
  Future<void> antworten(String raumId, bool annehmen) async {}
  @override
  Future<void> verlassen(String raumId) async {}
  @override
  Future<void> entferneMitglied(String raumId, String userId) async {}
  @override
  Future<List<RaumPerson>> personen(String raumId) async => const [];
  @override
  Future<List<RaumEintrag>> eintraege(String raumId) async => const [];
  @override
  Future<void> lege(String raumId, String art, String text, {String? url}) async {}
  @override
  Future<void> entferneEintrag(String id) async {}
  @override
  Future<bool> einladungenErlaubt() async => true;
  @override
  Future<void> setzeEinladungen(bool erlaubt) async {}
  @override
  Future<void> sperren(String raumId) async {}
  @override
  Future<int> gesperrte() async => 0;
  @override
  Future<void> sperrenAufheben() async {}
}

Forschungsraum _raum(String id, String titel,
        {bool meiner = true, bool eingeladen = false, int leute = 3, int n = 14}) =>
    Forschungsraum(
      id: id,
      titel: titel,
      thema: 'Woher kommen die Legenden um den Orden, und was ist belegt?',
      von: meiner ? 'Du' : 'Anna',
      meiner: meiner,
      eingeladen: eingeladen,
      mitglieder: leute,
      eintraege: n,
      zuletzt: _jetzt,
    );

http.Client _netz() => MockClient((r) async {
      final p = r.url.path;
      Object body = const {};
      if (p.endsWith('/api/planet/quakes')) {
        body = {
          'items': [
            {'mag': 6.2, 'placeDe': '83 km SSW von Hihifo, Tonga', 'time': '2026-12-19T06:12:00Z', 'depthKm': 35, 'url': 'https://earthquake.usgs.gov/'},
            {'mag': 5.1, 'placeDe': 'Nördlich von Honshu, Japan', 'time': '2026-12-19T03:40:00Z', 'depthKm': 48},
            {'mag': 4.7, 'placeDe': 'Kreta, Griechenland', 'time': '2026-12-18T22:05:00Z', 'depthKm': 12},
          ],
        };
      } else if (p.endsWith('/api/intel/spaceweather')) {
        body = {
          'items': [
            for (final (i, kp) in const [(0, 4.3), (1, 3.7), (2, 3.0), (3, 2.3), (4, 2.0), (5, 2.7), (6, 1.7), (7, 1.3)])
              {'time': '2026-12-19 0${6 - i < 0 ? 0 : 6 - i}:00', 'kp': kp, 'level': ''},
          ],
        };
      } else if (p.endsWith('/api/planet/sky')) {
        body = {
          'iss': {'lat': 47.8, 'lon': 12.9, 'altitudeKm': 418, 'velocityKmh': 27580, 'visibility': 'daylight'},
        };
      } else if (p.endsWith('/api/planet/events')) {
        body = {
          'items': [
            {'titleDe': 'Waldbrand in New South Wales', 'categoryDe': 'Waldbrände', 'last': '2026-12-18T00:00:00Z'},
            {'titleDe': 'Vulkan Ätna, Italien', 'categoryDe': 'Vulkane', 'last': '2026-12-17T00:00:00Z'},
          ],
        };
      } else if (p.endsWith('/api/weltblick/wikipedia')) {
        body = {
          'nachrichten': [
            {'text': 'Die Raumsonde erreicht nach sieben Jahren Flug die Umlaufbahn des Jupiter.', 'url': 'https://de.wikipedia.org/'},
            {'text': 'In Island bricht auf der Halbinsel Reykjanes erneut ein Vulkan aus.', 'url': 'https://de.wikipedia.org/'},
          ],
          'tag': [],
        };
      }
      return http.Response.bytes(utf8.encode(jsonEncode(body)), 200,
          headers: {'content-type': 'application/json'});
    });

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  testWidgets('hub', (tester) async {
    await werkstattShot(tester, 'mein_wissen_start', const MeinWissenScreen(),
        height: 3000, folder: _ordner);
  });

  testWidgets('mein weg', (tester) async {
    await werkstattShot(
        tester,
        'mein_weg',
        MeinWegScreen(
          daten: MeinWegDaten(
            _profil,
            const [
              NaechsterSchritt(
                  titel: 'Weiterlesen: Die Alchemie',
                  text: 'Du bist bei 34 %. Edmund von Lippmann.',
                  welt: 'vorhang',
                  quelle: 'buch',
                  id: 'lippmann_alchemie',
                  art: 'weiterlesen'),
              NaechsterSchritt(
                  titel: '3 Lernkarten warten',
                  text: 'Kurz wiederholen, dann bleibt es im Kopf.',
                  welt: '',
                  art: 'karten'),
              NaechsterSchritt(
                  titel: 'Die Pflanzen der Heilkunde',
                  text: 'Ein Schritt in die Welt Ursprung. Passt zu „Heilige“.',
                  welt: 'ursprung',
                  quelle: 'lehre',
                  id: 'x',
                  art: 'neu'),
            ],
            [
              SpurEintrag(quelle: 'akte', id: '1', titel: 'Die Templer', welt: 'vorhang', zeit: _jetzt),
              SpurEintrag(quelle: 'buch', id: '2', titel: 'Die Alchemie', welt: 'vorhang', zeit: _jetzt),
              SpurEintrag(quelle: 'akte', id: '3', titel: 'Atlantis bei Platon', welt: 'materie', zeit: _jetzt),
            ],
            false,
          ),
        ),
        height: 3400,
        folder: _ordner);
  });

  testWidgets('fuer dich', (tester) async {
    await werkstattShot(
        tester,
        'fuer_dich',
        FuerDichScreen(
          profil: _profil,
          empfehlungen: [
            Empfehlung(_k('akte', 'a', 'Die Tempelritter in Portugal', 'Akte · Der Christusorden nach 1312', 'materie'), 5,
                const ['Passt zu „Templer“, das kam in „Die Templer“ vor.', 'Auch dabei: Orden.'], const ['templ']),
            Empfehlung(_k('lehre', 'b', 'Die Gralslegende', 'Lehre · Vom Kelch zum Symbol', 'energie'), 4,
                const ['Passt zu „Heilige“, das kam in „Templer und der Heilige Gral“ vor.',
                  'Aus der Welt Energie, in der du bisher wenig warst.'], const ['heilig']),
            Empfehlung(_k('urzeit', 'c', 'Die ersten Städte', 'Zeitleiste, vor 9.000 Jahren', 'ursprung'), 3,
                const ['Passt zu „Pyramiden“, das kam in „Die Pyramiden von Gizeh“ vor.'], const ['pyramid']),
          ],
        ),
        height: 3000,
        folder: _ordner);
  });

  testWidgets('entdecken', (tester) async {
    await werkstattShot(
        tester,
        'entdecken',
        EntdeckenScreen(paare: [
          Verbindung(_k('akte', '1', 'Die Pyramiden von Gizeh', 'Akte', 'materie'),
              _k('urzeit', '2', 'Pyramiden und Sternbilder', 'Zeitleiste', 'ursprung'), 'Pyramiden', true),
          Verbindung(_k('lehre', '3', 'Die Rosenkreuzer', 'Lehre', 'vorhang'),
              _k('spirit', '4', 'Rosenkreuzer-Meditation', 'Übung', 'energie'), 'Rosenkreuzer', false),
          Verbindung(_k('heilkunde', '5', 'Kräuter der Klöster', 'Heilkunde', 'ursprung'),
              _k('akte', '6', 'Klöster als Wissensspeicher', 'Akte', 'materie'), 'Klöster', false),
        ]),
        height: 2600,
        folder: _ordner);
  });

  testWidgets('zeitreise', (tester) async {
    await werkstattShot(
        tester,
        'zeitreise',
        const ZeitreiseScreen(ohneNetz: true, tag: [
          WikiTag(1154, 'Heinrich II. wird zum König von England gekrönt.', ''),
        ]),
        height: 3400,
        folder: _ordner);
  });

  testWidgets('weltblick', (tester) async {
    await werkstattShot(
        tester,
        'weltblick',
        WeltblickScreen(
            dienst: WeltblickService(client: _netz(), basis: 'https://w.test'),
            erdbild: false),
        height: 3600,
        folder: _ordner);
  });

  testWidgets('themen beobachten', (tester) async {
    await werkstattShot(
        tester,
        'themen_beobachten',
        ThemenWacheScreen(speicher: _Wachen(), start: [
          ThemenWache('1', 'Templer', DateTime(2026, 12, 2), DateTime(2026, 12, 18)),
          ThemenWache('2', 'Heilpflanzen', DateTime(2026, 12, 10), null),
        ]),
        folder: _ordner);
  });

  testWidgets('forschungsraeume', (tester) async {
    await werkstattShot(
        tester,
        'forschungsraeume',
        ForschungsraeumeScreen(speicher: _Raeume(), start: [
          _raum('e', 'Die Katharer', meiner: false, eingeladen: true, leute: 4, n: 0),
          _raum('a', 'Die Templer'),
          _raum('b', 'Heilpflanzen im Klostergarten', leute: 1, n: 6),
        ]),
        folder: _ordner);
  });

  testWidgets('forschungsraum', (tester) async {
    await werkstattShot(
        tester,
        'forschungsraum',
        ForschungsraumScreen(
          raum: _raum('a', 'Die Templer'),
          speicher: _Raeume(),
          personenStart: const [
            RaumPerson('Du', true, false, 'u1'),
            RaumPerson('Anna', false, false, 'u2'),
            RaumPerson('Jonas', false, true, 'u3'),
          ],
          start: [
            RaumEintrag(id: '1', art: 'quelle', text: '„Der Orden wurde 1312 auf dem Konzil von Vienne aufgehoben.“ Aus: Die Templer, Akte', url: null, vonMir: false, von: 'Anna', zeit: _jetzt),
            RaumEintrag(id: '2', art: 'link', text: 'Bulle Vox in excelso im Wortlaut', url: 'https://de.wikisource.org/', vonMir: true, von: 'Du', zeit: _jetzt),
            RaumEintrag(id: '3', art: 'notiz', text: 'Gegenbeleg prüfen: Was sagen die Prozessakten von Chinon?', url: null, vonMir: true, von: 'Du', zeit: _jetzt),
          ],
        ),
        height: 3000,
        folder: _ordner);
  });

  testWidgets('tresor', (tester) async {
    await werkstattShot(
        tester,
        'wissenstresor',
        TresorScreen(
          start: TresorInhalt(
            eigene: [
              TresorEintrag(
                  id: '1',
                  art: 'stelle',
                  text: 'Die Alchemisten suchten nicht nur Gold. Sie suchten die Verwandlung des Stoffes und ihrer selbst.',
                  zeit: _jetzt,
                  titel: 'Die Alchemie, Erstes Kapitel',
                  welt: 'vorhang',
                  quelle: 'buch',
                  notiz: 'Passt zur Lektion über Hermetik.'),
              TresorEintrag(id: '2', art: 'notiz', text: '', notiz: 'Templer und Katharer vergleichen.', zeit: _jetzt),
            ],
            gemerkt: [
              ('akte', SuchTreffer(id: 'a', titel: 'Die Templer', untertitel: 'Vorhang · Akte', welt: 'vorhang', oeffnen: (_) {})),
              ('lehre', SuchTreffer(id: 'b', titel: 'Chakren', untertitel: 'Energie · Lehre', welt: 'energie', oeffnen: (_) {})),
            ],
            marken: [
              TresorMarke(buchKatalog.first,
                  const BuchLesezeichen(BuchStelle(2, 120), 'Die Lichtgeschwindigkeit ist in allen Systemen gleich …')),
            ],
          ),
        ),
        height: 3000,
        folder: _ordner);
  });

  testWidgets('ohne internet', (tester) async {
    await werkstattShot(
        tester,
        'ohne_internet',
        OhneInternetScreen(start: {
          buchKatalog[0].id: 1200 * 1024,
          buchKatalog[3].id: 860 * 1024,
        }),
        height: 3400,
        folder: _ordner);
  });

  testWidgets('lesebegleiter', (tester) async {
    await werkstattShot(
        tester,
        'lesebegleiter',
        LesebegleiterScreen(karten: 3, start: [
          BuchStand(id: buchKatalog[3].id, stelle: const BuchStelle(3, 0), anteil: 0.34, zeit: _jetzt),
          BuchStand(id: buchKatalog[1].id, stelle: const BuchStelle(1, 0), anteil: 0.08, zeit: _jetzt),
        ]),
        height: 2800,
        folder: _ordner);
  });

  testWidgets('begleiter im buch', (tester) async {
    final hilfe = LeseHilfe(
      basis: 'https://w.test',
      client: MockClient((_) async => http.Response.bytes(
          utf8.encode(jsonEncode({
            'einfach': 'Lippmann erzählt, dass die Alchemie aus Ägypten kommt. Dort arbeiteten '
                'Handwerker mit Metallen und Farben. Später machten Gelehrte daraus eine Lehre.',
            'worte': [
              {'wort': 'Tinktur', 'bedeutung': 'Ein Auszug aus Pflanzen oder Stoffen, in Alkohol gelöst.'},
            ],
          })),
          200)),
    );
    await werkstattShot(
        tester,
        'begleiter_im_buch',
        Scaffold(
          backgroundColor: const Color(0xFF15161A),
          body: SafeArea(
            child: _BegleiterAuf(hilfe: hilfe),
          ),
        ),
        height: 2600,
        folder: _ordner);
  });
}

/// The companion with the simple explanation already asked for.
class _BegleiterAuf extends StatefulWidget {
  const _BegleiterAuf({required this.hilfe});
  final LeseHilfe hilfe;
  @override
  State<_BegleiterAuf> createState() => _BegleiterAufState();
}

class _BegleiterAufState extends State<_BegleiterAuf> {
  final _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final s = _key.currentState;
      if (s != null) (s as dynamic).erklaereJetzt();
    });
  }

  @override
  Widget build(BuildContext context) => BuchBegleiter(
        key: _key,
        buch: buchKatalog[3],
        kapitelTitel: 'Erstes Kapitel',
        kapitelText: 'Die Alchemie stammt aus Ägypten …',
        seitenText: 'Die Alchemie stammt aus Ägypten, wo Handwerker mit Metallen, '
            'Farben und Tinktur arbeiteten. Später machten griechische Gelehrte daraus eine Lehre.',
        kapitel: 0,
        zeichen: 0,
        hilfe: widget.hilfe,
      );
}

// Keeps the import of LeseSpur used for the sample data above.
// ignore: unused_element
final _spur = LeseSpur.alle;
// ignore: unused_element
final _zeit = jahrText;
// ignore: unused_element
final _mw = MeinWissen.kandidaten;
