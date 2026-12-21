// Unsolved writings with their real pages, and the numbers and texts for the
// puzzles that go with them.

import '../../services/original_werk.dart';
import '../../widgets/cinematic/wb_remote_asset.dart';
import 'original_eintrag.dart';

const _wiki = 'https://de.wikipedia.org/wiki/';
const _wikiEn = 'https://en.wikipedia.org/wiki/';
const _commons = 'https://commons.wikimedia.org/wiki/File:';

OriginalSeite _seite(String datei, String label) =>
    OriginalSeite('${WBRemoteAsset.pagesBase}/wissen_vorhang/$datei.webp',
        label: label);

OriginalSeite _kryptos(int n) => archivScan(
    'KryptosSculptureFOIACIADocumentation',
    'Kryptos%20Sculpture%20FOIA%20CIA%20Documentation%20',
    n);

/// Part 1 of the Kryptos sculpture as it stands in the copper.
const kryptos1 = 'EMUFPHZLRFAXYUSDJKZLDKRNSHGNFIVJ'
    'YQTQUXQBQVYUVLLTREVJYQTMKYRDMFD';
const kryptosAlphabet = 'KRYPTOS';
const kryptosSchluessel = 'PALIMPSEST';

/// Part 4, unsolved in public.
const kryptos4 = 'OBKRUOXOGHULBSOLIFBBWFLRVQQPRNGKSSOTWTQSJQSSEKZZWATJKLUDIA'
    'WINFBNYPVTTMZFPKWGDKZXTJCDIGKUHUAUEKCAR';

/// Places (from 1) and words in part 4 that the artist gave away.
const kryptos4Hinweise = <(int, String)>[
  (22, 'EAST'),
  (26, 'NORTHEAST'),
  (64, 'BERLIN'),
  (70, 'CLOCK'),
];

/// Start of the second Beale paper. The number is a word of the Declaration
/// of Independence, its first letter counts.
const bealeZahlen = [
  115, 73, 24, 807, 37, 52, 49, 17, 31, 62, 647, 22, 7, 15, 140, 47, 29, //
  107, 79, 84, 56, 239, 10, 26, 811, 5, 196, 308, 85, 52,
];
const bealeLoesung = 'IHAVEDEPOSITEDINTHECOUNTYOFBED';

/// First words of the Declaration of Independence, counted as in the pamphlet.
const bealeText = 'When in the course of human events it becomes necessary for '
    'one people to dissolve the political bands which have connected them '
    'with another and to assume among the powers of the earth the separate '
    'and equal station to which the laws of nature and of nature’s God '
    'entitle them a decent respect to the opinions of mankind requires that '
    'they should declare the causes which impel them to the separation We '
    'hold these truths to be self evident that all men are created equal that '
    'they are endowed by their creator with certain unalienable rights that '
    'among these are life liberty and the pursuit of happiness that to secure '
    'these rights governments are instituted among men';

final schriften = <OriginalEintrag>[
  OriginalEintrag(
    id: 'voynich',
    titel: 'Das Voynich-Manuskript',
    kurz: 'Ein ganzes Buch, das niemand lesen kann',
    bild: 'wissen_vorhang/voynich.webp',
    bildText: 'Eine Pflanze, die es so nicht gibt',
    erzaehlt: 'Kaiser Rudolf der Zweite soll 600 Dukaten für das Buch bezahlt '
        'haben. Manche halten es für das Werk eines Genies, andere für einen '
        'teuren Schwindel.',
    belegt: 'Das Pergament stammt nach der Radiokarbonmessung von 2009 aus den '
        'Jahren 1404 bis 1438. 102 Blätter sind erhalten, der Text hat rund '
        '35.000 Wörter. Der Händler Wilfrid Voynich kaufte das Buch 1912 bei '
        'Rom. Seit 1969 gehört es der Universität Yale. Die Wörter verteilen '
        'sich ähnlich wie in echten Sprachen. Trotzdem scheiterten auch die '
        'Gruppen um den Codeknacker William Friedman. Ob der Text einen Sinn '
        'hat, ist offen.',
    werke: const [
      OriginalWerk(
        titel: 'Voynich-Manuskript',
        herkunft: 'Yale University, Beinecke Library, MS 408, gemeinfrei',
        url: 'https://collections.library.yale.edu/catalog/2002046',
        manifest: 'https://collections.library.yale.edu/manifests/2002046',
        start: 2,
        satz: 'Alle Seiten in der Auflösung der Universität Yale.',
        erklaerungen: {
          2: 'Die erste Textseite. Man sieht Absätze, aber keine Überschrift '
              'in einer bekannten Schrift.',
          23: 'Eine Seite aus dem Pflanzenteil. Der Text fließt um die '
              'Zeichnung, das Bild war also zuerst da.',
          78: 'Eine Pflanze mit blauer Blüte. Sicher bestimmen konnte man '
              'die meisten Pflanzen im Buch nicht.',
          120: 'Ein Rad mit Sternen aus dem Himmelsteil.',
          127: 'Ein Tierkreisbild. Ringsum stehen kleine Frauen, jede hält '
              'einen Stern.',
          134: 'Frauen baden in grünen Becken, verbunden durch Röhren. Wozu, '
              'weiß niemand.',
          157: 'Das größte Faltblatt mit neun Kreisen, die durch Wege '
              'verbunden sind.',
          160: 'Gefäße und Pflanzenteile. Deshalb vermuten viele ein Buch '
              'über Heilmittel.',
          182: 'Kurze Absätze mit einem Stern am Rand, vielleicht Rezepte.',
          205: 'Die letzte Seite. Hier stehen wenige Zeilen in einer anderen '
              'Schrift. Sie wurde oft für einen Schlüssel gehalten.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Voynich-Manuskript', '${_wiki}Voynich-Manuskript'),
      (
        'Yale, Digitalisat',
        'https://collections.library.yale.edu/catalog/2002046'
      ),
    ],
  ),
  OriginalEintrag(
    id: 'linear_a',
    titel: 'Linearschrift A',
    kurz: 'Die Schrift der Minoer auf Kreta',
    bild: 'wissen_vorhang/linear_a_chania.webp',
    bildText: 'Tontafel mit Linearschrift A im Museum von Chania',
    erzaehlt: 'Wer Linear A liest, könnte die Sprache der Minoer wieder '
        'hören, der ersten Hochkultur Europas.',
    belegt: 'Die Schrift wurde etwa vom 18. bis zum 15. Jahrhundert vor '
        'Christus benutzt. Rund 1.400 Inschriften sind bekannt, viele davon '
        'sehr kurz. Die meisten sind Listen der Verwaltung. Die verwandte '
        'Linearschrift B wurde in den 1950er Jahren gelesen, sie schreibt '
        'Griechisch. Darum kann man viele Zeichen von Linear A ungefähr '
        'aussprechen. Die Sprache dahinter kennt niemand. Die Zahlen aber '
        'sind lesbar.',
    werke: [
      OriginalWerk(
        titel: 'Linearschrift A',
        herkunft: 'Wikimedia Commons, Urheber stehen bei jedem Bild',
        url: 'https://commons.wikimedia.org/wiki/Category:Linear_A',
        seiten: [
          _seite('linear_a_chania', 'Olaf Tausch, CC BY 3.0'),
          _seite('linear_a_sitia', 'Olaf Tausch, CC BY 3.0'),
          _seite('linear_a_thera', 'Olaf Tausch, CC BY 3.0'),
          _seite('linear_a_ht86', 'SigLA, Ester Salgarella, CC BY-SA 4.0'),
          _seite('linear_a_axt', 'MFA Boston, CC0'),
          _seite('linear_a_becher', 'Arthur Evans, gemeinfrei'),
        ],
        satz: 'Sechs echte Inschriften, vom Amtszettel bis zum Goldschmuck.',
        erklaerungen: const {
          0: 'Tontafel im Archäologischen Museum von Chania. Foto: Olaf '
              'Tausch, CC BY 3.0.',
          1: 'Tontafel im Museum von Sitia. Rechts stehen Striche: das sind '
              'Zahlen. Foto: Olaf Tausch, CC BY 3.0.',
          2: 'Kleines Stück von der Insel Thera, heute Santorin. Foto: Olaf '
              'Tausch, CC BY 3.0.',
          3: 'Nachzeichnung der Tafel HT 86 aus Hagia Triada. Von dort kommt '
              'etwa die Hälfte aller Tafeln. Zeichnung: SigLA, Ester '
              'Salgarella, CC BY-SA 4.0.',
          4: 'Goldene Doppelaxt mit kurzer Inschrift links auf dem Blatt. '
              'Museum of Fine Arts, Boston, CC0.',
          5: 'Inschrift aus dem Inneren eines Bechers, gezeichnet von Arthur '
              'Evans. Sie läuft im Kreis.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Linearschrift A', '${_wiki}Linearschrift_A'),
      ('Wikipedia, Linear A (englisch)', '${_wikiEn}Linear_A'),
    ],
  ),
  OriginalEintrag(
    id: 'rongorongo',
    titel: 'Rongorongo',
    kurz: 'Die Schrift der Osterinsel, bei der man das Brett dreht',
    bild: 'wissen_vorhang/rongo_zeichen.webp',
    bildText: 'Zeichen der Rongorongo-Schrift',
    erzaehlt: 'Ein Arbeiter von der Osterinsel behauptete in den 1860er '
        'Jahren, die Schrift lesen zu können. Der Bischof von Tahiti ließ ihn '
        'vorsingen. Verstanden hat man sie dadurch nicht.',
    belegt: 'Etwa 25 echte Stücke sind erhalten, keines davon ist noch auf der '
        'Osterinsel. Die Schrift hat etwa 600 Zeichen aus rund 120 '
        'Grundformen. Man las von unten links. Nach jeder Zeile drehte man das '
        'Brett um, denn jede zweite Zeile steht auf dem Kopf. Der deutsche '
        'Forscher Thomas Barthel erfasste 1958 alle bekannten Stücke. '
        'Entziffert ist die Schrift nicht.',
    werke: [
      OriginalWerk(
        titel: 'Rongorongo-Tafeln',
        herkunft: 'Wikimedia Commons, Urheber stehen bei jedem Bild',
        url: 'https://commons.wikimedia.org/wiki/Category:Rongorongo',
        seiten: [
          _seite('rongo_zeichen', 'gemeinfrei'),
          _seite('rongo_b', 'gemeinfrei'),
          _seite('rongo_f', 'gemeinfrei'),
          _seite('rongo_g', 'gemeinfrei'),
          _seite('rongo_h', 'CC BY-SA 3.0'),
          _seite('rongo_l', 'CC BY-SA 3.0'),
        ],
        satz: 'Drehe dein Handy nach jeder Zeile, so wie man das Brett '
            'drehte.',
        erklaerungen: const {
          0: 'Vogel, Mensch, Pflanze: Die Zeichen wirken wie kleine Bilder. '
              'Schau genau hin, jede zweite Reihe steht auf dem Kopf.',
          1: 'Tafel B, genannt Aruku Kurenga.',
          2: 'Tafel F, ein kleines Bruchstück, früher bei Stephen Chauvet.',
          3: 'Tafel G, kleine Tafel von Santiago.',
          4: 'Tafel H, große Tafel von Santiago. Am Rand sind die Zeilen '
              'nummeriert.',
          5: 'Ein Rei Miro, ein Brustschmuck in Halbmondform. Am unteren Rand '
              'läuft eine Zeile aus Zeichen.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Rongorongo', '${_wiki}Rongorongo'),
      ('Wikipedia, Rongorongo (englisch)', '${_wikiEn}Rongorongo'),
    ],
  ),
  OriginalEintrag(
    id: 'kryptos',
    titel: 'Kryptos',
    kurz: 'Die Skulptur im Hof der CIA mit vier Geheimtexten',
    bild: 'wissen_vorhang/kryptos.webp',
    bildText: 'Der Geheimtext in einer freigegebenen Akte',
    erzaehlt: 'Ausgerechnet vor der Tür des Geheimdienstes steht ein Text, den '
        'der Geheimdienst nicht lesen konnte.',
    belegt: 'Der Künstler Jim Sanborn schuf die Kupferwand, sie steht seit '
        'November 1990 in Langley. Drei der vier Teile sind gelöst. Der '
        'CIA-Mitarbeiter David Stein schaffte sie 1998 mit Papier und Stift, '
        'die NSA schon vorher im Stillen, Jim Gillogly 1999 am Computer. Für '
        'Teil 4 gab Sanborn vier Wörter preis: East, Northeast, Berlin und '
        'Clock. 2025 fanden zwei Journalisten den Klartext in einem Archiv. Sie '
        'veröffentlichten ihn nicht, die Unterlagen sind gesperrt. Mit '
        'Nachdenken gelöst und öffentlich gezeigt hat Teil 4 bisher niemand.',
    werke: [
      OriginalWerk(
        titel: 'Freigegebene Akte zu Kryptos',
        herkunft: 'Internet Archive, Akte der CIA, Auszug, gemeinfrei',
        url: archivSeite('KryptosSculptureFOIACIADocumentation'),
        seiten: [
          for (final n in const [2, 3, 4, 5, 6]) _kryptos(n),
          for (var n = 23; n <= 39; n++) _kryptos(n),
        ],
        satz: 'So sah die Lösung in den Papieren des Geheimdienstes aus.',
        erklaerungen: const {
          0: 'Der ganze Geheimtext. Die oberen Zeilen sind Teil 1, das ist '
              'der, den du unten selbst lösen kannst.',
          1: 'Die Lösung von Teil 1 mit ihrem Schlüsselwort. Erst selbst '
              'versuchen!',
          2: 'Die Lösung von Teil 2.',
          4: 'Teil 3 ist anders gebaut: Hier wurden die Buchstaben nicht '
              'ersetzt, sondern umgestellt.',
          5: 'Hier beginnt der technische Bericht über den Weg zur Lösung.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Kryptos (englisch)', '${_wikiEn}Kryptos'),
    ],
  ),
  OriginalEintrag(
    id: 'phaistos',
    titel: 'Der Diskos von Phaistos',
    kurz: 'Tonscheibe mit gestempelten Zeichen, einzig auf der Welt',
    bild: 'wissen_vorhang/phaistos_a.webp',
    bildText: 'Diskos von Phaistos, Seite A',
    erzaehlt: 'Gebet, Lied, Kalender, Spielbrett: Für fast alles wurde der '
        'Diskos schon gehalten. Manche glauben an eine Fälschung.',
    belegt: 'Luigi Pernier fand die Scheibe am 3. Juli 1908 im Palast von '
        'Phaistos auf Kreta. Sie misst rund 16 Zentimeter. 45 verschiedene '
        'Stempel wurden in den weichen Ton gedrückt, zusammen über 240 Mal. '
        'Der Text läuft als Spirale in 61 Gruppen. Das ist Drucken mit '
        'einzelnen Stempeln, lange vor dem Buchdruck. Die meisten Fachleute '
        'halten den Diskos für echt. Für eine sichere Entzifferung ist der '
        'Text zu kurz.',
    werke: [
      OriginalWerk(
        titel: 'Diskos von Phaistos',
        herkunft: 'Wikimedia Commons, Urheber stehen bei jedem Bild',
        url: 'https://commons.wikimedia.org/wiki/Category:Phaistos_disk',
        seiten: [
          _seite('phaistos_a', 'Olaf Tausch, CC BY 3.0'),
          _seite('phaistos_b', 'Olaf Tausch, CC BY 3.0'),
          _seite('phaistos_zeichnung', 'D. Herdemerten, CC BY-SA 3.0 de'),
        ],
        satz: 'Beide Seiten und eine Umzeichnung zum Vergleichen.',
        erklaerungen: const {
          0: 'Seite A. In der Mitte sitzt eine Blüte. Foto: Olaf Tausch, CC BY '
              '3.0.',
          1: 'Seite B. Foto: Olaf Tausch, CC BY 3.0.',
          2: 'Die Umzeichnung macht die Zeichen gut sichtbar. Zeichnung: D. '
              'Herdemerten, CC BY-SA 3.0.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Diskos von Phaistos', '${_wiki}Diskos_von_Phaistos'),
      ('Wikipedia, Phaistos Disc (englisch)', '${_wikiEn}Phaistos_Disc'),
    ],
  ),
  OriginalEintrag(
    id: 'beale',
    titel: 'Die Beale-Papiere',
    kurz: 'Drei Zahlenlisten sollen zu einem Schatz führen',
    bild: 'wissen_vorhang/beale_20.webp',
    bildText: 'Das zweite Beale-Papier, das einzige gelöste',
    erzaehlt: 'Um 1820 vergrub Thomas J. Beale in Virginia Gold, Silber und '
        'Juwelen. Er übergab einem Wirt eine Kiste mit drei verschlüsselten '
        'Blättern und kam nie zurück.',
    belegt: 'Alles, was wir wissen, steht in einem Heft von 1885. Nur das '
        'zweite Blatt ist gelöst: Jede Zahl steht für ein Wort der '
        'amerikanischen Unabhängigkeitserklärung. Der Codeforscher Jim '
        'Gillogly und andere halten die Geschichte für erfunden. Im Text '
        'stehen Wörter, die es um 1820 im Druck noch nicht gab.',
    werke: [
      OriginalWerk(
        titel: 'The Beale Papers',
        herkunft: 'Wikimedia Commons, Lynchburg 1885, gemeinfrei',
        url: '${_commons}Beale_Papers.djvu',
        seiten: [
          _seite('beale_titel', 'Titelblatt'),
          _seite('beale_18', 'Seite 18'),
          _seite('beale_20', 'Seite 20'),
          _seite('beale_22', 'Seite 22'),
        ],
        satz: 'Die wichtigsten Seiten des Heftes.',
        erklaerungen: const {
          0: 'Das Titelblatt. Das Heft kostete 50 Cent und versprach einen '
              'Schatz.',
          1: 'Ein Stück der Unabhängigkeitserklärung. Nach jedem zehnten Wort '
              'steht die Zahl, damit man leichter zählt.',
          2: 'Das zweite Papier. Es beginnt mit 115, 73, 24. Darunter beginnt '
              'die Lösung.',
          3: 'Das dritte Papier, „Namen und Wohnorte“. Es ist bis heute '
              'ungelöst.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Beale ciphers (englisch)', '${_wikiEn}Beale_ciphers'),
      ('Das ganze Heft bei Wikimedia Commons', '${_commons}Beale_Papers.djvu'),
    ],
  ),
  OriginalEintrag(
    id: 'rohonc',
    titel: 'Der Rohonc-Kodex',
    kurz: '448 Seiten, 87 Bilder, keine bekannte Schrift',
    bild: 'wissen_vorhang/rohonc.webp',
    bildText: 'Doppelseite aus dem Rohonc-Kodex',
    erzaehlt: 'Alt-Ungarisch, Rumänisch, Hindi: Viele behaupteten, das Buch '
        'gelesen zu haben. Jeder las etwas anderes.',
    belegt: 'Das kleine Buch lag bis 1838 in Rohonc, heute Rechnitz im '
        'Burgenland. Dann schenkte es Graf Batthyány der Ungarischen Akademie. '
        'Das Papier kommt aus Venedig, etwa aus den 1530er Jahren. '
        'Geschrieben wurde wohl von rechts nach links. In den Bildern '
        'begegnen sich Kreuz, Halbmond und Sonne. Viele ungarische Gelehrte '
        'hielten das Buch für eine Fälschung des Händlers Sámuel Literáti '
        'Nemes. Bewiesen ist das nicht.',
    werke: [
      OriginalWerk(
        titel: 'Rohonc-Kodex',
        herkunft: 'Internet Archive, gemeinfrei',
        url: archivSeite('TheRohoncCodex'),
        manifest: archivManifest('TheRohoncCodex'),
        start: 66,
        satz: 'Jede Ansicht zeigt zwei Seiten.',
      ),
    ],
    quellen: const [
      ('Wikipedia, Rohonc Codex (englisch)', '${_wikiEn}Rohonc_Codex'),
    ],
  ),
  OriginalEintrag(
    id: 'copiale',
    titel: 'Copiale: gelöst nach 260 Jahren',
    kurz: 'Dieses Buch gab sein Geheimnis 2011 preis',
    bild: 'wissen_vorhang/copiale.webp',
    bildText: 'Doppelseite der Copiale-Handschrift',
    belegt: '75.000 Zeichen auf 105 Seiten, und niemand konnte sie lesen. 2011 '
        'lösten Kevin Knight, Beáta Megyesi und Christiane Schaefer das '
        'Rätsel mit dem Computer. Der Text ist deutsch. Die lesbaren '
        'lateinischen Buchstaben waren die Falle: Sie bedeuten nur '
        'Leerzeichen. Für den Buchstaben E gab es sieben verschiedene '
        'Zeichen. Das Buch beschreibt die Aufnahme in einen Geheimbund, die '
        'Okulisten. Der Neuling soll ein leeres Blatt lesen, bekommt eine '
        'Brille und verliert am Ende ein Haar der Augenbraue.',
    werke: [
      OriginalWerk(
        titel: 'Copiale-Handschrift',
        herkunft: 'Wikimedia Commons, gemeinfrei',
        url: '${_commons}Copiale-cipher09s.png',
        seiten: [_seite('copiale', 'Doppelseite')],
        satz: 'Suche die gewöhnlichen Buchstaben. Sie bedeuten nichts.',
      ),
    ],
    quellen: const [
      ('Wikipedia, Copiale cipher (englisch)', '${_wikiEn}Copiale_cipher'),
    ],
  ),
];
