// Sealed files of the world Ursprung: writing that was found, read, invented
// or only imagined.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';
import 'versiegelte_akte.dart';

const versiegeltUrsprung = <VersiegelteAkte>[
  VersiegelteAkte(
    id: 'kensington',
    welt: 'ursprung',
    zeichen: 'U 1',
    andeutung:
        'Ein Bauer fällt einen Baum. Zwischen den Wurzeln steckt ein Stein, '
        'der die Geschichte Amerikas ändern könnte.',
    raetsel:
        'Die letzten vier Zeichen im Bild sind eine Jahreszahl. Jeder kurze '
        'Strich am Stab zählt eins, ein geschlossener Bogen zählt fünf. Welches '
        'Jahr steht da?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/kensington_jahr.webp',
        breite: 1350,
        hoehe: 378,
        text:
            'Das Ende der Inschrift, vergrößert. Die vier Zeichen rechts sind '
            'die Zahl',
        herkunft: 'Wikimedia Commons, Foto aus Flom 1910, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Kensington-runestone_flom-1910.jpg',
      ),
      AktenBild(
        datei: 'versiegelt/kensington_kante.webp',
        breite: 1125,
        hoehe: 336,
        text:
            'Die ganze Schmalseite des Steins. Die Zahl steht in der untersten '
            'Zeile rechts',
        herkunft: 'Wikimedia Commons, Foto aus Flom 1910, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Kensington-runestone_flom-1910.jpg',
      ),
    ],
    loesungen: ['1362', 'jahr 1362', 'anno 1362'],
    tipps: [
      'Es ist ein Jahr im 14. Jahrhundert. Die erste Zahl hat einen Strich, die '
          'zweite drei.',
      'Die dritte Zahl ist ein Bogen mit einem Strich: fünf und eins. Die letzte '
          'hat zwei Striche.',
    ],
    aufloesung:
        'Ein Strich, drei Striche, Bogen und Strich, zwei Striche: 1362.',
    titel: 'Der Runenstein von Kensington',
    zeit: 'Gefunden 1898',
    kurz: 'Waren Nordleute 130 Jahre vor Kolumbus mitten in Amerika? Ein Stein '
        'sagt es. Die Sprachforscher widersprechen.',
    erzaehlt: 'Der Stein berichtet von acht Goten und 22 Norwegern auf einer '
        'Erkundungsfahrt nach Westen und von zehn toten Männern. Am Ende steht '
        'das Jahr 1362.',
    belegt:
        'Der Stein ist echt, aber seine Sprache gehört nach Ansicht fast aller '
        'Fachleute ins 19. Jahrhundert. Wer ihn beschrieben hat, ist nicht '
        'bewiesen.',
    abschnitte: [
      AktenAbschnitt(
        'Der Fund',
        'Der schwedische Einwanderer Olof Ohman rodete 1898 in Minnesota sein '
            'Land. In den Wurzeln einer Pappel lag eine Platte von 92 '
            'Kilogramm. Sein zehnjähriger Sohn bemerkte die Zeichen. Acht Jahre '
            'lang diente der Stein als Trittstein auf dem Hof.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/kensington_stein.webp',
            breite: 900,
            hoehe: 1066,
            text: 'Der Stein auf einem Foto von 1910',
            herkunft: 'Wikimedia Commons, Foto aus Flom 1910, gemeinfrei',
            url:
                'https://commons.wikimedia.org/wiki/File:Kensington-runestone_flom-1910.jpg',
          ),
        ],
      ),
      AktenAbschnitt(
        'Zwei Gutachten',
        'Ein Ausschuss der Historischen Gesellschaft von Minnesota neigte 1910 '
            'dazu, den Stein für echt zu halten. Er führte die Verwitterung und '
            'den Fundort an. Sprachforscher aus Amerika und Skandinavien '
            'widersprachen: Wörter wie „opdagelse“ für Entdeckung gab es 1362 '
            'noch nicht.',
      ),
      AktenAbschnitt(
        'Warum der Stein bleibt',
        'In der Gegend lebten viele Einwanderer aus Skandinavien. 1893 war ein '
            'nachgebautes Wikingerschiff nach Chicago gefahren. Ein solcher '
            'Stein erzählte ihnen, dass sie hierher gehören. Dass Nordleute '
            'früh in Amerika waren, stimmt übrigens: auf Neufundland, im 11. '
            'Jahrhundert.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Der Bericht des Ausschusses, 1910',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/kensingtonrunest00minn',
        manifest:
            'https://iiif.archive.org/iiif/3/kensingtonrunest00minn/manifest.json',
        start: 26,
        satz:
            'Hier steht die Übersetzung der Inschrift. Ab Seite 34 folgen die '
            'Einwände der Sprachforscher.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über den Runenstein von Kensington (englisch)',
          'https://en.wikipedia.org/wiki/Kensington_Runestone'),
    ],
  ),
  VersiegelteAkte(
    id: 'sequoyah',
    welt: 'ursprung',
    zeichen: 'U 2',
    andeutung:
        'Ein Mann, der keine Schrift lesen kann, will „sprechende Blätter“ '
        'für sein Volk machen. Man lacht ihn aus.',
    raetsel:
        'Jedes Zeichen dieser Schrift ist eine Silbe. Lies die drei Zeichen '
        'mit der Tafel. So heißt das Volk in seiner eigenen Sprache.',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/cherokee_wort.webp',
        breite: 1080,
        hoehe: 400,
        text: 'Drei Zeichen, zusammengesetzt aus der Tafel',
        herkunft: 'archive.org, Pilling 1888, gemeinfrei',
        url: 'https://archive.org/details/iroquoianlanguag00pillrich',
      ),
      AktenBild(
        datei: 'versiegelt/cherokee_tafel.webp',
        breite: 1150,
        hoehe: 912,
        text: 'Die Silbentafel: großes Zeichen, kleine Lautangabe daneben',
        herkunft: 'archive.org, Pilling 1888, gemeinfrei',
        url: 'https://archive.org/details/iroquoianlanguag00pillrich',
      ),
    ],
    loesungen: ['tsalagi', 'tsa la gi', 'cherokee', 'tscherokee', 'dzalagi'],
    tipps: [
      'Das erste Zeichen steht ganz links in der Tafel, in der drittletzten '
          'Zeile: tsa.',
      'Das zweite ist la, das dritte gi. Auf Deutsch kennst du das Volk unter '
          'einem Namen mit Ch.',
    ],
    aufloesung: 'Tsa, la, gi: TSALAGI. So nennen sich die Cherokee.',
    titel: 'Sequoyah und die sprechenden Blätter',
    zeit: 'Um 1809 bis 1828',
    kurz:
        'Ein einzelner Mann erfand eine Schrift für seine Sprache. Wenige Jahre '
        'später konnte fast das ganze Volk lesen.',
    erzaehlt: 'Manche Zeitgenossen hielten es für Zauberei oder für unmöglich. '
        'Schriften, so dachte man, brauchen Jahrhunderte.',
    belegt:
        'Sequoyah konnte vorher weder lesen noch schreiben. Um 1821 war seine '
        'Silbenschrift fertig, 1825 nahm das Volk sie amtlich an. Es ist einer '
        'der seltenen Fälle, in denen ein Mensch allein eine Schrift schuf.',
    abschnitte: [
      AktenAbschnitt(
        'Zwölf Jahre Arbeit',
        'Zuerst gab er jedem Wort ein Bild. Das wurden zu viele. Dann hörte er '
            'genauer hin und merkte, dass seine Sprache aus wenigen Silben '
            'besteht. Am Ende reichten 86 Zeichen, später 85. Einige sehen aus '
            'wie unsere Buchstaben, klingen aber ganz anders.',
      ),
      AktenAbschnitt(
        'Schneller als Englisch',
        'Wer die Zeichen kannte, konnte sofort lesen. Der Politiker Albert '
            'Gallatin schrieb, ein Cherokee lerne in wenigen Wochen, wofür '
            'englische Schüler zwei Jahre brauchen. Ab 1828 erschien eine eigene '
            'Zeitung, der Cherokee Phoenix.',
      ),
      AktenAbschnitt(
        'Was danach kam',
        'Das Volk wurde trotzdem vertrieben. Die Schrift ging mit und lebt bis '
            'heute. Sie soll 21 andere Schriften in Amerika, Afrika und Asien '
            'angeregt haben.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'James Pilling: Schriften der irokesischen Sprachen, 1888',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/iroquoianlanguag00pillrich',
        manifest:
            'https://iiif.archive.org/iiif/3/iroquoianlanguag00pillrich/manifest.json',
        start: 75,
        satz: 'Die gedruckte Tafel mit den Zeichen von Sequoyah.',
      ),
      OriginalWerk(
        titel: 'Die Geschichte der Cherokee-Bibel, 1899',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/storyofcherokeeb00fost',
        manifest:
            'https://iiif.archive.org/iiif/3/storyofcherokeeb00fost/manifest.json',
        start: 45,
        satz:
            'Ein Bildnis von Sequoyah. Das Buch erzählt aus Sicht der Mission.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über Sequoyah (englisch)',
          'https://en.wikipedia.org/wiki/Sequoyah'),
      AktenQuelle('Wikipedia über die Cherokee-Schrift (englisch)',
          'https://en.wikipedia.org/wiki/Cherokee_syllabary'),
    ],
  ),
  VersiegelteAkte(
    id: 'runamo',
    welt: 'ursprung',
    zeichen: 'U 3',
    andeutung:
        'Seit 800 Jahren rätseln Könige und Gelehrte über eine Inschrift im '
        'Fels. Einer liest darin ein ganzes Gedicht.',
    raetsel:
        'Der Gelehrte fand die Lösung, als er rückwärts las. Lies die Zeile '
        'von rechts nach links: MAN IKIR NIKETLLIH. Wie lautet das erste Wort, '
        'der Name eines Königs?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/runamo_zeichnung.webp',
        breite: 422,
        hoehe: 118,
        text: 'Ein Stück der Zeichen im Fels, gezeichnet von Worsaae um 1844',
        herkunft: 'Wikimedia Commons, J. J. A. Worsaae, gemeinfrei',
        url: 'https://en.wikipedia.org/wiki/Runamo',
      ),
    ],
    loesungen: [
      'hilltekin',
      'hiltekin',
      'hildekin',
      'hildekind',
      'hildekinn',
      'hilltekin riki nam'
    ],
    tipps: [
      'Fang mit dem letzten Buchstaben der Zeile an: H, I, L, L …',
      'Das Wort hat neun Buchstaben. Dreh NIKETLLIH einfach um.',
    ],
    aufloesung: 'Rückwärts steht da HILLTEKIN RIKI NAM: „Hildekind nahm das '
        'Reich“.',
    titel: 'Runamo: das Gedicht, das der Frost schrieb',
    zeit: '12. Jahrhundert bis 1844',
    kurz:
        'Ein Runentext in Schweden beschäftigte Forscher über Jahrhunderte. Es '
        'waren nie Runen.',
    erzaehlt:
        'Der dänische Geschichtsschreiber Saxo berichtet, König Harald habe '
        'die Taten seines Vaters in den Fels hauen lassen. Schon die Boten von '
        'König Waldemar konnten die Schrift nicht mehr lesen.',
    belegt:
        'Die Zeichen sind natürliche Risse in einem Band aus dunklem Gestein. '
        'Das zeigten 1836 der Chemiker Berzelius und 1844 der Archäologe '
        'Worsaae.',
    abschnitte: [
      AktenAbschnitt(
        'Die große Expedition',
        '1833 schickte die Dänische Akademie Fachleute nach Blekinge. Ihr Leiter '
            'Finnur Magnússon kannte sich mit alten Schriften aus wie kaum '
            'jemand. Zuerst las er nichts. Dann versuchte er es von rechts nach '
            'links und fand ein Gedicht: eine Beschwörung vor der Schlacht von '
            'Bråvalla.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/runamo.webp',
            breite: 620,
            hoehe: 826,
            text: 'Der Felsgang von Runamo heute',
            herkunft: 'Wikimedia Commons, Foto Entheta, CC BY-SA 4.0',
            url: 'https://commons.wikimedia.org/wiki/File:Runamo_(1).jpg',
          ),
        ],
      ),
      AktenAbschnitt(
        'Der Widerspruch',
        'Berzelius sah sich den Fels an und sah Risse. Magnússon verteidigte sein '
            'Gedicht 1841 in einem dicken Buch. Drei Jahre später zeichnete '
            'Worsaae jeden Riss genau ab. Danach gaben ihm fast alle recht.',
      ),
      AktenAbschnitt(
        'Was der Fels lehrt',
        'Magnússon war kein Betrüger. Wer sehr viel über Runen weiß, sieht überall '
            'Runen. Man nennt das Pareidolie: Das Gehirn macht aus Zufall ein '
            'Muster. Es geschieht auch bei Gesichtern auf dem Mars und Stimmen '
            'im Rauschen.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Sjögren: Gutachten über Magnússons Lesung, 1842',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/ueberdaswerkfin00sjgoog',
        manifest:
            'https://iiif.archive.org/iiif/3/ueberdaswerkfin00sjgoog/manifest.json',
        start: 30,
        satz: 'Auf Deutsch: Das ganze angebliche Gedicht, Zeile für Zeile, mit '
            'Übersetzung.',
      ),
      OriginalWerk(
        titel: 'Worsaae: Denkmäler in Blekinge, 1846',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/blekingskeminde00worsgoog',
        manifest:
            'https://iiif.archive.org/iiif/3/blekingskeminde00worsgoog/manifest.json',
        start: 35,
        satz:
            'Auf Dänisch: Die Zeichen von Runamo seien ohne Zweifel natürliche '
            'Risse.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über Runamo (englisch)',
          'https://en.wikipedia.org/wiki/Runamo'),
    ],
  ),
  VersiegelteAkte(
    id: 'oera_linda',
    welt: 'ursprung',
    zeichen: 'U 4',
    andeutung:
        'Ein Familienbuch aus Friesland erzählt von einem versunkenen Land. '
        'Es will älter sein als die Bibel.',
    raetsel:
        'Aus diesem Rad soll die älteste Schrift der Welt entstanden sein. '
        'Lies die sechs großen Buchstaben am Rand im Uhrzeigersinn und fang beim '
        'W oben rechts an. Wie heißt das höchste Wesen dieses Buches?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/oera_rad.webp',
        breite: 980,
        hoehe: 860,
        text: 'Das Rad „Jol“ mit sechs Speichen und Buchstaben am Rand',
        herkunft: 'Wikimedia Commons, Handschrift Seite 48, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Manuscript_Thet_Oera_Linda_Bok,_pagina_48.jpg',
      ),
    ],
    loesungen: ['wralda', 'wr alda', 'vralda'],
    tipps: [
      'Die dünne Handschrift über dem Rad gehört nicht dazu. Nach dem W kommt '
          'ein R.',
      'Es sind die Buchstaben W, R, A, L, D, A.',
    ],
    aufloesung: 'Rund um das Rad steht WRALDA, im Buch auch „Wr-alda“.',
    titel: 'Das Oera-Linda-Buch',
    zeit: '1860 bis heute',
    kurz: 'Eine Chronik vom friesischen Atlantis. Wohl ein Scherz, den niemand '
        'rechtzeitig aufklärte.',
    erzaehlt:
        'Die Handschrift sei 1256 von älteren Vorlagen abgeschrieben. Sie '
        'berichte vom untergegangenen Altland, von weisen Frauen und davon, dass '
        'alle Schriften vom Rad der Friesen abstammen.',
    belegt:
        'Die Sprache enthält viele neue Wörter. Seit den 1870er-Jahren gilt das '
        'Buch als Fälschung. Der Historiker Goffe Jensma führte es 2004 auf den '
        'Schriftsteller François Haverschmidt und zwei Bekannte zurück.',
    abschnitte: [
      AktenAbschnitt(
        'Ein Scherz gerät außer Kontrolle',
        '1860 zeigte Cornelis over de Linden einem Lehrer erste Blätter. 1872 '
            'erschien die Übersetzung von Jan Ottema. Er war überzeugt, dass '
            'alles echt ist. Nach Jensmas Forschung war der Text als Spott auf '
            'das wörtliche Lesen der Bibel gedacht.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/oera_seite.webp',
            breite: 928,
            hoehe: 1280,
            text:
                'Seite 48 der Handschrift mit den drei Rädern und dem Alphabet',
            herkunft: 'Wikimedia Commons, gemeinfrei',
            url:
                'https://commons.wikimedia.org/wiki/File:Manuscript_Thet_Oera_Linda_Bok,_pagina_48.jpg',
          ),
        ],
      ),
      AktenAbschnitt(
        'Das Buch wird Politik',
        '1933 gab Herman Wirth das Buch auf Deutsch heraus. Er gründete später das '
            '„Ahnenerbe“ der SS mit. Heinrich Himmler ließ den Text von einem '
            'Fachmann prüfen. Der fand bis zu seinem Tod 1942 keinen Beleg für '
            'die Echtheit.',
      ),
      AktenAbschnitt(
        'Was daran wahr ist',
        'Über das Alter des Buches sagt der Inhalt nichts. Er zeigt aber, wie sehr '
            'sich Menschen eine eigene, uralte Herkunft wünschen. Genau dieser '
            'Wunsch machte aus einem Scherz eine Waffe.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Das Oera-Linda-Buch, friesisch und englisch, 1876',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/cu31924026591820',
        manifest:
            'https://iiif.archive.org/iiif/3/cu31924026591820/manifest.json',
        start: 172,
        satz:
            'Auf dieser Seite wird Wr-alda beschrieben: das älteste und einzige '
            'allmächtige Wesen.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über die Ura-Linda-Chronik',
          'https://de.wikipedia.org/wiki/Ura-Linda-Chronik'),
    ],
  ),
];
