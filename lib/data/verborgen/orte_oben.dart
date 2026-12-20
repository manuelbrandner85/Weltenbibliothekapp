// Publicly known places from above, once and today. The pictures are the
// yearly editions of Esri's world map (Wayback archive).

import '../akten/akten_modell.dart';

class WaybackStand {
  const WaybackStand(this.jahr, this.ausgabe);
  final int jahr;

  /// Number of the map edition in the Wayback archive.
  final int ausgabe;
}

const waybackStaende = <WaybackStand>[
  WaybackStand(2014, 10),
  WaybackStand(2017, 577),
  WaybackStand(2018, 13161),
  WaybackStand(2020, 23001),
  WaybackStand(2023, 11475),
];
const waybackHeute = WaybackStand(2026, 12718);

String waybackKachel(int ausgabe) =>
    'https://wayback.maptiles.arcgis.com/arcgis/rest/services/World_Imagery/'
    'WMTS/1.0.0/default028mm/MapServer/tile/$ausgabe/{z}/{y}/{x}';

const waybackHerkunft = 'Esri World Imagery Wayback. Esri, Maxar, Earthstar '
    'Geographics und die GIS-Nutzer';
const waybackSeite = 'https://livingatlas.arcgis.com/wayback/';

class OrtVonOben {
  const OrtVonOben({
    required this.id,
    required this.titel,
    required this.land,
    required this.breite,
    required this.laenge,
    required this.text,
    required this.sehen,
    required this.quelle,
    this.zoom = 15,
    this.ab = 2014,
    this.akte = '',
    this.fall = '',
  });

  final String id;
  final String titel;
  final String land;
  final double breite;
  final double laenge;
  final double zoom;

  /// First year with a picture worth showing.
  final int ab;
  final String text;

  /// What to look for in the picture.
  final String sehen;
  final AktenQuelle quelle;

  /// Id of a subject in the files of this world, if there is one.
  final String akte;

  /// Id of a darknet file, if there is one.
  final String fall;

  List<WaybackStand> get staende => [
        for (final s in waybackStaende)
          if (s.jahr >= ab) s
      ];
}

const _w = 'https://en.wikipedia.org/wiki';

const orteVonOben = <OrtVonOben>[
  OrtVonOben(
    id: 'utah',
    titel: 'Datenzentrum der NSA',
    land: 'Bluffdale, Utah',
    breite: 40.4290,
    laenge: -111.9330,
    text: 'Hier speichert die NSA, was sie sammelt. Der Bau kostete rund 1,5 '
        'Milliarden Dollar und wurde im Mai 2014 fertig.',
    sehen: 'Im alten Bild ist noch Baustelle.',
    quelle: AktenQuelle('Wikipedia (englisch)', '$_w/Utah_Data_Center'),
  ),
  OrtVonOben(
    id: 'bndberlin',
    titel: 'Zentrale des BND',
    land: 'Berlin',
    breite: 52.5345,
    laenge: 13.3760,
    zoom: 16,
    text: 'Der Bau begann 2006, eröffnet wurde er im Februar 2019. Er gilt als '
        'größte Geheimdienstzentrale der Welt und kostete über eine '
        'Milliarde Euro.',
    sehen: 'Schau auf die Höfe und das Gelände ringsum.',
    quelle: AktenQuelle('Wikipedia (englisch)',
        '$_w/Headquarters_of_the_Federal_Intelligence_Service'),
  ),
  OrtVonOben(
    id: 'area51',
    titel: 'Area 51',
    land: 'Nevada',
    breite: 37.2390,
    laenge: -115.8150,
    zoom: 14,
    text: 'Die CIA suchte den Ort 1955 für Testflüge der U-2 aus. Offiziell '
        'beschrieben hat sie ihn erst 2013 in einer freigegebenen '
        'Geschichte.',
    sehen: 'Die langen Bahnen reichen bis in den Salzsee.',
    quelle: AktenQuelle('Wikipedia (englisch)', '$_w/Area_51'),
  ),
  OrtVonOben(
    id: 'natanz',
    titel: 'Atomanlage Natanz',
    land: 'Iran',
    breite: 33.7230,
    laenge: 51.7270,
    text: 'Seit 2002 weiß die Welt von der Anlage. Die großen Hallen liegen 40 '
        'bis 50 Meter unter der Erde. Hier wirkte der Computerwurm Stuxnet. '
        'Im Juni 2025 griffen Israel und die USA sie an.',
    sehen: 'Vergleiche die hellen Flächen über den Hallen.',
    quelle: AktenQuelle('Wikipedia (englisch)', '$_w/Natanz_Nuclear_Facility'),
  ),
  OrtVonOben(
    id: 'fordow',
    titel: 'Atomanlage Fordo',
    land: 'Iran',
    breite: 34.8850,
    laenge: 50.9960,
    ab: 2018,
    text: 'Die Anlage steckt in einem Berg. Iran meldete sie erst im '
        'September 2009 der Atombehörde, kurz bevor andere Staaten sie '
        'öffentlich machten.',
    sehen: 'Von oben sieht man nur Straßen und Eingänge der Tunnel.',
    quelle:
        AktenQuelle('Wikipedia (englisch)', '$_w/Fordow_Fuel_Enrichment_Plant'),
  ),
  OrtVonOben(
    id: 'pinegap',
    titel: 'Pine Gap',
    land: 'Australien',
    breite: -23.7990,
    laenge: 133.7370,
    text: 'Australien und die USA betreiben die Station seit 1970 gemeinsam '
        'mitten in der Wüste. Über 800 Menschen arbeiten dort.',
    sehen: 'Zähle die weißen Kugeln. Darunter stehen Antennen.',
    quelle: AktenQuelle('Wikipedia (englisch)', '$_w/Pine_Gap'),
  ),
  OrtVonOben(
    id: 'menwith',
    titel: 'Menwith Hill',
    land: 'England',
    breite: 54.0080,
    laenge: -1.6900,
    text: 'Auf dem britischen Stützpunkt sitzt auch die NSA. Anwohner nennen '
        'die weißen Kuppeln Golfbälle. Die Station wird oft mit dem '
        'Abhörsystem Echelon genannt.',
    sehen: 'Es sind Kuppeln dazugekommen.',
    quelle: AktenQuelle('Wikipedia (englisch)', '$_w/RAF_Menwith_Hill'),
  ),
  OrtVonOben(
    id: 'badaibling',
    titel: 'Abhörstation Bad Aibling',
    land: 'Bayern',
    breite: 47.8790,
    laenge: 11.9845,
    ab: 2018,
    text: 'Bis 2004 lauschte hier die NSA, danach übernahm der BND. Die '
        'Station gehörte zu Echelon.',
    sehen: 'Die Kuppeln stehen dicht beieinander neben einem Wohngebiet.',
    quelle: AktenQuelle('Wikipedia (englisch)', '$_w/Bad_Aibling_Station'),
  ),
  OrtVonOben(
    id: 'cyberbunker',
    titel: 'Cyberbunker',
    land: 'Traben-Trarbach',
    breite: 49.9666,
    laenge: 7.1206,
    zoom: 16,
    text: 'In diesem früheren Bunker des Militärs standen die Rechner für '
        'illegale Marktplätze.',
    sehen: 'Auf dem Bild von 2014 ist das Gelände unkenntlich gemacht. Heute '
        'sieht man es klar. Das meiste liegt unter der Erde.',
    quelle: AktenQuelle('Wikipedia (englisch)', '$_w/CyberBunker'),
    fall: 'cyberbunker',
  ),
  OrtVonOben(
    id: 'cheyenne',
    titel: 'Cheyenne Mountain',
    land: 'Colorado',
    breite: 38.7440,
    laenge: -104.8460,
    zoom: 16,
    text: 'Zwischen 1961 und 1966 entstand eine Stadt im Granit, gebaut für '
        'den Atomkrieg.',
    sehen: 'Suche die Straße, die im Berg verschwindet.',
    quelle:
        AktenQuelle('Wikipedia (englisch)', '$_w/Cheyenne_Mountain_Complex'),
    akte: 'geheime_orte_cheyenne',
  ),
  OrtVonOben(
    id: 'diego',
    titel: 'Diego Garcia',
    land: 'Indischer Ozean',
    breite: -7.3130,
    laenge: 72.4110,
    zoom: 13,
    text: 'Für den Stützpunkt der USA wurden die Bewohner der Insel '
        'vertrieben. 2008 gab London zu, dass dort 2002 zwei Geheimflüge der '
        'USA mit Gefangenen gelandet waren.',
    sehen: 'Auf der Westseite liegen Landebahn und Hafen.',
    quelle: AktenQuelle('Wikipedia (englisch)', '$_w/Diego_Garcia'),
  ),
  OrtVonOben(
    id: 'svalbard',
    titel: 'Saatguttresor',
    land: 'Spitzbergen',
    breite: 78.2358,
    laenge: 15.4913,
    ab: 2018,
    text:
        'In einem Stollen im Berg liegen über eine Million Samenproben aus aller '
        'Welt. Wegen des Krieges in '
        'Syrien wurden 2015 und 2017 zum ersten Mal welche herausgeholt.',
    sehen: 'Nur ein schmaler Eingang ragt aus dem Hang.',
    quelle:
        AktenQuelle('Wikipedia (englisch)', '$_w/Svalbard_Global_Seed_Vault'),
  ),
];
