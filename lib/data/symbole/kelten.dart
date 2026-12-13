// Symbol-Lexikon, Gruppe „Kelten“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleKelten = <Symbolzeichen>[
  Symbolzeichen(
    id: 'triskele',
    name: 'Triskele',
    weitere: ['Triskelion', 'Dreierspirale'],
    gruppe: 'kelten',
    kultur: SymbolKultur.kelten,
    herkunft: 'Megalithzeit, Newgrange in Irland um 3200 v. Chr., später '
        'keltische Kunst',
    zeichen: '🌀',
    asset: 'assets/images/icons3d/spiral.webp',
    bedeutung: 'Drei Spiralen oder Bögen drehen sich um eine Mitte. Gedeutet '
        'werden sie als Land, Meer und Himmel oder als Werden, Sein und '
        'Vergehen.',
    heute: 'Auf Schmuck und in der Flagge keltischer Vereine.',
    wo: 'Auf Steinen in Newgrange und auf keltischem Metallschmuck',
    erzaehlt: 'Die Triskele von Newgrange gilt oft als keltisches Zeichen.',
    bekannt:
        'Das Grab ist über 2000 Jahre älter als die Kelten. Was die Erbauer '
        'damit meinten, ist nicht überliefert. Eckige Dreierhaken dienen '
        'auch rechtsextremen Gruppen als Zeichen.',
    aehnlich: ['triquetra', 'triskele_sizilien', 'spirale'],
    such: ['spirale', 'dreiheit', 'newgrange'],
    wiki: 'Triskele',
    wikidata: 'Q183534',
    bild: Symbolbild(
      'Newgrange, Ireland.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c5/Newgrange%2C_Ireland.jpg/500px-Newgrange%2C_Ireland.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Newgrange, Irland',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'triquetra',
    name: 'Triquetra',
    weitere: ['Dreiecksknoten'],
    gruppe: 'kelten',
    kultur: SymbolKultur.kelten,
    herkunft: 'Inselkeltische und germanische Kunst, 7. bis 9. Jahrhundert',
    bedeutung:
        'Drei verschlungene Bögen ergeben eine Linie ohne Ende. Christlich '
        'gelesen steht sie für die Dreifaltigkeit, in neuheidnischen '
        'Gruppen für die dreifache Göttin.',
    heute: 'Auf Schmuck und in Serien wie „Charmed“.',
    wo: 'Im Book of Kells und auf Runensteinen',
    bekannt: 'Im Book of Kells ist sie wohl vor allem Schmuck. Eine Erklärung '
        'der Schreiber gibt es nicht.',
    aehnlich: ['triskele', 'keltischer_knoten', 'valknut'],
    such: ['dreifaltigkeit', 'knoten', 'irland'],
    wiki: 'Triqueta',
    wikidata: 'Q1258081',
    bild: Symbolbild(
      'Trikvetra.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/Trikvetra.JPG/500px-Trikvetra.JPG',
      urheber: 'Wiglaf at English Wikipedia',
      lizenz: 'Public domain',
      zeigt: 'Runenstein im Universitätspark von Uppsala, Schweden',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Triquetra Black.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1d/Triquetra_Black.svg/500px-Triquetra_Black.svg.png',
      urheber: 'F ASTILY',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'keltischer_knoten',
    name: 'Keltischer Knoten',
    weitere: ['Flechtband'],
    gruppe: 'kelten',
    kultur: SymbolKultur.kelten,
    herkunft: 'Irische und angelsächsische Buchkunst, seit dem 7. Jahrhundert',
    bedeutung: 'Ein Band verschlingt sich ohne Anfang und Ende. Es wird als '
        'Ewigkeit oder als Verbundenheit gelesen.',
    heute: 'Auf Schmuck, Eheringen und Tätowierungen.',
    wo: 'Im Book of Kells und auf Hochkreuzen',
    erzaehlt: 'Jeder Knoten soll eine feste uralte Bedeutung haben.',
    bekannt:
        'Solche Listen stammen aus neuerer Zeit. Flechtbänder gab es vorher '
        'schon in römischen Mosaiken und koptischen Handschriften.',
    aehnlich: ['triquetra', 'endlosknoten', 'keltenkreuz'],
    such: ['band', 'ewigkeit', 'irland'],
    wiki: 'Knotenmuster',
    wikidata: 'Q242009',
    bild: Symbolbild(
      'Celtic Cross, Eyam churchyard - geograph.org.uk - 50830.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/9/9f/Celtic_Cross%2C_Eyam_churchyard_-_geograph.org.uk_-_50830.jpg',
      urheber: 'Dave Dunford',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Steinkreuz auf dem Friedhof von Eyam, England',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Celtic-knot-basic-linear.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Celtic-knot-basic-linear.svg/500px-Celtic-knot-basic-linear.svg.png',
      urheber:
          'AnonMoos (PostScript source and PNG); Erin Silversmith (first SVG conversion)',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'keltenkreuz',
    name: 'Hochkreuz',
    weitere: ['Keltenkreuz', 'Irisches Kreuz'],
    gruppe: 'kelten',
    kultur: SymbolKultur.kelten,
    herkunft: 'Irland und Schottland, seit dem 8. Jahrhundert',
    bedeutung: 'Ein Kreuz mit Ring um die Mitte. Der Ring wird als Sonne, '
        'Siegeskranz oder einfach als Stütze der Steinarme gedeutet.',
    heute: 'Auf Friedhöfen und Schmuck.',
    wo: 'In Monasterboice und Clonmacnoise',
    bekannt: 'Eine stark vereinfachte Form, ein gleicharmiges Kreuz im Kreis, '
        'dient Rechtsextremen als Kennzeichen. In diesem Zusammenhang kann '
        'sie in Deutschland strafbar sein, das irische Hochkreuz ist es '
        'nicht.',
    aehnlich: ['radkreuz', 'kreuz_lateinisch', 'extrem_keltenkreuz'],
    such: ['irland', 'ring', 'kreuz'],
    wiki: 'Keltenkreuz',
    wikidata: 'Q229788',
    bild: Symbolbild(
      'Ireland-High-Cross.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/Ireland-High-Cross.jpg/500px-Ireland-High-Cross.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'claddagh',
    name: 'Claddagh-Ring',
    weitere: ['Claddagh'],
    gruppe: 'kelten',
    kultur: SymbolKultur.kelten,
    herkunft: 'Irland, Galway, seit dem 17. Jahrhundert',
    bedeutung:
        'Zwei Hände halten ein gekröntes Herz. Sie stehen für Freundschaft, '
        'das Herz für Liebe und die Krone für Treue.',
    heute: 'Als Freundschafts- und Ehering.',
    wo: 'Im Schmuckhandel, besonders in Irland',
    erzaehlt: 'Die Trageweise zeigt, ob jemand vergeben ist: Spitze zum Träger '
        'heißt vergeben.',
    bekannt: 'Das ist ein verbreiteter Brauch, aber keine feste Regel.',
    aehnlich: ['herz', 'handschlag'],
    such: ['ring', 'liebe', 'treue'],
    wiki: 'Claddagh-Ring',
    wikidata: 'Q965753',
    bild: Symbolbild(
      'Claddaghring.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/29/Claddaghring.jpg/500px-Claddaghring.jpg',
      urheber: 'Royalcladdagh',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'irische_harfe',
    name: 'Irische Harfe',
    weitere: ['Cláirseach'],
    gruppe: 'kelten',
    kultur: SymbolKultur.kelten,
    herkunft: 'Irland, Wappen seit dem Spätmittelalter',
    bedeutung:
        'Die Harfe steht für die Kunst der Barden und für Irland selbst. '
        'Sie ist Staatswappen und Siegel des Präsidenten.',
    heute: 'Auf irischen Euromünzen und Reisepässen.',
    wo: 'Auf Pässen, Münzen und Biergläsern',
    bekannt: 'Die Brauerei Guinness nutzte die Harfe schon seit dem 19. '
        'Jahrhundert. Im Staatswappen zeigt sie deshalb in die andere '
        'Richtung.',
    aehnlich: ['kleeblatt'],
    such: ['irland', 'musik', 'guinness'],
    wiki: 'Keltische Harfe',
    wikidata: 'Q1288250',
    bild: Symbolbild(
      'Celtic harp dsc05425.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9a/Celtic_harp_dsc05425.jpg/500px-Celtic_harp_dsc05425.jpg',
      urheber: 'David Monniaux',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Alte keltische Harfe',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kleeblatt',
    name: 'Kleeblatt',
    weitere: ['Shamrock', 'Vierblättriger Klee'],
    gruppe: 'kelten',
    kultur: SymbolKultur.kelten,
    herkunft: 'Irland, Legende des heiligen Patrick, seit dem 18. Jahrhundert '
        'erzählt',
    zeichen: '🍀',
    asset: 'assets/images/icons3d/leaf.webp',
    bedeutung: 'Mit den drei Blättern soll Patrick die Dreifaltigkeit erklärt '
        'haben. Das seltene vierblättrige Blatt gilt als Glücksbringer.',
    heute: 'Am St. Patrick’s Day und als Glückszeichen zu Neujahr.',
    wo: 'Auf Trikots, Flugzeugen und Glückwunschkarten',
    bekannt:
        'In frühen Lebensbeschreibungen Patricks kommt der Klee nicht vor.',
    aehnlich: ['irische_harfe', 'hufeisen'],
    such: ['glück', 'patrick', 'irland'],
    wiki: 'Shamrock',
    wikidata: 'Q1247368',
    bild: Symbolbild(
      'Irish clover.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/0/0c/Irish_clover.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'gruener_mann',
    name: 'Grüner Mann',
    weitere: ['Blattmaske', 'Green Man'],
    gruppe: 'kelten',
    kultur: SymbolKultur.europa,
    herkunft: 'Römische und mittelalterliche Bauplastik',
    bedeutung:
        'Ein Gesicht besteht aus Blättern oder speit Ranken. Heute gilt es '
        'als Bild für Natur und Wiederkehr des Frühlings.',
    heute: 'In Gärten, an Gasthäusern und bei Naturreligionen.',
    wo: 'An Kirchen wie dem Bamberger Dom',
    erzaehlt: 'Die Figur soll ein heimlich überlebender heidnischer Gott sein.',
    bekannt:
        'Den Namen „Green Man“ prägte Lady Raglan 1939. Dass die Steinmetze '
        'an einen Gott dachten, ist nicht belegt.',
    aehnlich: ['cernunnos', 'lebensbaum'],
    such: ['natur', 'blätter', 'gesicht'],
    wiki: 'Blattmaske',
    wikidata: 'Q14552314',
    bild: Symbolbild(
      'Domreiter, Blattmaske.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a3/Domreiter%2C_Blattmaske.jpg/500px-Domreiter%2C_Blattmaske.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Blattmaske am Bamberger Reiter',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'cernunnos',
    name: 'Cernunnos',
    weitere: ['Gehörnter Gott'],
    gruppe: 'kelten',
    kultur: SymbolKultur.kelten,
    herkunft: 'Gallien, Nautenpfeiler in Paris, 1. Jahrhundert',
    bedeutung:
        'Ein sitzender Gott mit Hirschgeweih, umgeben von Tieren. Er wird '
        'mit Natur, Reichtum und Tieren verbunden.',
    heute: 'Im Neuheidentum als „gehörnter Gott“.',
    wo: 'Auf dem Kessel von Gundestrup in Kopenhagen',
    erzaehlt: 'Aus ihm soll das Bild des Teufels mit Hörnern entstanden sein.',
    bekannt:
        'Der Name steht nur auf dem Pariser Pfeiler. Eine direkte Linie zum '
        'Teufel lässt sich nicht nachweisen.',
    aehnlich: ['hirsch', 'gruener_mann', 'baphomet'],
    such: ['geweih', 'gott', 'gundestrup'],
    wiki: 'Cernunnos',
    wikidata: 'Q739737',
    bild: Symbolbild(
      'Gundestrupkarret2.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/68/Gundestrupkarret2.jpg/500px-Gundestrupkarret2.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Kessel von Gundestrup, Dänemark',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'awen',
    name: 'Awen',
    weitere: ['Drei Strahlen'],
    gruppe: 'kelten',
    kultur: SymbolKultur.kelten,
    herkunft: 'Wales, Iolo Morganwg, um 1800',
    bedeutung: 'Drei Strahlen gehen von drei Punkten aus. Das walisische Wort '
        'bedeutet Eingebung, besonders die der Dichter.',
    heute: 'Zeichen heutiger Druiden.',
    wo: 'Auf Roben und Schmuck',
    erzaehlt: 'Es soll ein Zeichen der alten Druiden sein.',
    bekannt:
        'Das Zeichen stammt von dem Dichter Iolo Morganwg, der viele „alte“ '
        'walisische Texte selbst schrieb.',
    aehnlich: ['triskele', 'triquetra'],
    such: ['druide', 'wales', 'inspiration'],
    wiki: 'Awen',
    wikidata: 'Q2737164',
    bild: Symbolbild(
      'USVA headstone emb-65 (Druid - Awen).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/39/USVA_headstone_emb-65_%28Druid_-_Awen%29.svg/500px-USVA_headstone_emb-65_%28Druid_-_Awen%29.svg.png',
      urheber: 'US Department of Veteran\'s Affairs',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
];
