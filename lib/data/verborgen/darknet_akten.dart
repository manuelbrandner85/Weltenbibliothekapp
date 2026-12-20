// Darknet markets from court and police files, and three legends. Facts come
// from the documents named at each case, read on 20.12.2026.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';
import 'verborgen_modell.dart';

const _b = 'https://weltenbibliothek-web.pages.dev/verborgen/akten';

const darknetAkten = <VerborgenFall>[
  VerborgenFall(
    id: 'silkroad',
    titel: 'Silk Road',
    zeit: '2011 bis 2013',
    kurz: 'Der erste große Marktplatz im Darknet und der Mann, der sich '
        'Dread Pirate Roberts nannte.',
    erzaehlt: 'Seine Anhänger sehen in Ross Ulbricht einen Vorkämpfer für '
        'freie Märkte und verlangten jahrelang seine Freilassung. Andere sehen '
        'einen Drogenhändler, der Morde bestellte.',
    belegt: 'Die Spur lag im normalen Netz. '
        'Am 27. Januar 2011 warb ein Nutzer namens altoid in einem Pilzforum '
        'für den neuen Markt. Die Strafanzeige nennt Verkäufe von rund 9,5 '
        'Millionen Bitcoin und 957.079 Nutzerkonten. Eine Jury sprach Ulbricht '
        'im Februar 2015 in sieben Punkten schuldig, das Urteil lautete '
        'lebenslang. Am 21. Januar 2025 wurde er begnadigt. Die Morde, die er '
        'bestellt haben soll, waren dort nicht angeklagt, spielten aber beim '
        'Strafmaß eine Rolle. Die kanadische Polizei kannte kein Opfer, auf das die Beschreibung '
        'passte.',
    originale: [
      OriginalWerk(
        titel: 'Die Strafanzeige des FBI',
        herkunft: 'US-Bundesgericht New York, 27.9.2013, amtliches Werk',
        url: 'https://archive.org/details/gov.uscourts.nysd.418116',
        satz: 'Vier Seiten aus der Anzeige, mit der Ulbricht gesucht wurde.',
        seiten: [
          OriginalSeite('$_b/silkroad_2.webp', label: 'Seite 2'),
          OriginalSeite('$_b/silkroad_7.webp', label: 'Seite 7'),
          OriginalSeite('$_b/silkroad_15.webp', label: 'Seite 15'),
          OriginalSeite('$_b/silkroad_25.webp', label: 'Seite 25'),
        ],
        erklaerungen: {
          0: 'Das Deckblatt. Ein Agent des FBI beschwört den Verdacht. '
              'Vorgeworfen werden Drogenhandel, Computereinbruch und '
              'Geldwäsche.',
          1: 'Die Seite lief nur über Tor und nahm nur Bitcoin. Verkäufe von '
              'über 9,5 Millionen Bitcoin brachten dem Betreiber mehr als '
              '600.000 Bitcoin Provision.',
          2: 'Der Markt behielt 8 bis 15 Prozent jeder Zahlung. Die Ermittler '
              'bekamen über ein Rechtshilfegesuch eine Kopie des Servers. '
              'Darauf lagen am 23. Juli 2013 genau 957.079 Nutzerkonten.',
          3: 'Die Spur zu Ulbricht: der erste Beitrag über Silk Road, '
              'geschrieben von altoid am 27. Januar 2011. Oben steht, dass die '
              'kanadische Polizei keinen passenden Mordfall kannte.',
        },
      ),
      OriginalWerk(
        titel: 'Das Formular der Jury',
        herkunft: 'US-Bundesgericht New York, Februar 2015, amtliches Werk',
        url: 'https://archive.org/details/gov.uscourts.nysd.422823',
        satz: 'Die Geschworenen kreuzten von Hand an.',
        seiten: [OriginalSeite('$_b/urteil_1.webp', label: 'Seite 1')],
        erklaerungen: {
          0: 'Punkt eins, Handel mit Drogen: Das Kreuz steht bei schuldig. '
              'Darunter bestätigen die Geschworenen einzeln die Stoffe.',
        },
      ),
    ],
    stationen: [
      AktenStation('27.1.2011', 'Erster Werbebeitrag von altoid.'),
      AktenStation('27.9.2013', 'Die Strafanzeige wird beschworen.'),
      AktenStation('Februar 2015', 'Die Jury spricht ihn schuldig.'),
      AktenStation('29.5.2015', 'Das Gericht verhängt lebenslange Haft.'),
      AktenStation(
          '1.7.2015',
          'Carl Force, ein Drogenfahnder aus dem Ermittlerteam, gesteht: Er '
              'hatte Ulbricht heimlich Geld abgenommen und insgesamt über '
              '700.000 Dollar beiseitegeschafft.'),
      AktenStation('21.1.2025', 'Der US-Präsident begnadigt Ulbricht.'),
    ],
    quellen: [
      AktenQuelle('Strafanzeige, archive.org',
          'https://archive.org/download/gov.uscourts.nysd.418116/gov.uscourts.nysd.418116.4.1.pdf'),
      AktenQuelle('Urteil, archive.org',
          'https://archive.org/download/gov.uscourts.nysd.422823/gov.uscourts.nysd.422823.269.0.pdf'),
      AktenQuelle('US-Justizministerium zu Carl Force',
          'https://www.justice.gov/opa/pr/former-silk-road-task-force-agent-pleads-guilty-extortion-money-laundering-and-obstruction'),
      AktenQuelle('US-Justizministerium, Liste der Begnadigungen',
          'https://www.justice.gov/pardon/clemency-grants-president-donald-j-trump-2025-present'),
    ],
  ),
  VerborgenFall(
    id: 'alphabay',
    titel: 'AlphaBay',
    zeit: '2014 bis 2017',
    kurz: 'Der Nachfolger wurde um ein Vielfaches größer. Eine '
        'Willkommensmail verriet den Betreiber.',
    belegt: 'Die ersten Willkommensmails von AlphaBay trugen als Absender die '
        'private Adresse Pimp_Alex_91. Sie führte zu dem Kanadier Alexandre '
        'Cazes. Bei der Festnahme am 5. Juli 2017 in Bangkok stand sein '
        'Rechner offen und unverschlüsselt da, angemeldet als Admin. Die '
        'Polizei hatte zuvor einen Ausfall ausgelöst, damit er sich einloggt. '
        'Laut US-Justizministerium nahm Cazes sich am 12. Juli 2017 in der '
        'Haft offenbar das Leben.',
    originale: [
      OriginalWerk(
        titel: 'Die Klage auf Einziehung',
        herkunft: 'US-Bundesgericht Kalifornien, 19.7.2017, amtliches Werk',
        url: 'https://www.justice.gov/opa/press-release/file/982821/download',
        satz: 'Drei Seiten, auf denen die Ermittler ihre Spur beschreiben.',
        seiten: [
          OriginalSeite('$_b/alphabay_13.webp', label: 'Seite 13'),
          OriginalSeite('$_b/alphabay_14.webp', label: 'Seite 14'),
          OriginalSeite('$_b/alphabay_18.webp', label: 'Seite 18'),
        ],
        erklaerungen: {
          0: 'Der Gründer nannte sich alpha02 und Admin. Im Dezember 2016 '
              'erfuhren die Ermittler, dass seine private Adresse in den '
              'Willkommensmails stand.',
          1: 'Dieselbe Adresse stand schon 2008 in einem französischen '
              'Technikforum, zusammen mit dem vollen Namen Alexandre Cazes.',
          2: 'Die Festnahme am 5. Juli 2017: der Rechner im Schlafzimmer, '
              'unverschlüsselt, angemeldet als Admin.',
        },
      ),
      OriginalWerk(
        titel: 'Die Akte des FBI',
        herkunft: 'FBI, freigegeben, über archive.org, gemeinfrei',
        url: 'https://archive.org/details/AlphaBayFBI',
        satz: '395 Seiten, viele davon geschwärzt.',
        manifest: 'https://iiif.archive.org/iiif/3/AlphaBayFBI/manifest.json',
      ),
    ],
    stationen: [
      AktenStation('Dezember 2014', 'AlphaBay geht an den Start.'),
      AktenStation('5.7.2017', 'Festnahme in Bangkok, der Markt verschwindet.'),
      AktenStation('12.7.2017', 'Cazes stirbt in der Haft, 25 Jahre alt.'),
      AktenStation('20.7.2017', 'USA und Europol geben die Aktion bekannt.'),
    ],
    quellen: [
      AktenQuelle('US-Justizministerium, Mitteilung',
          'https://www.justice.gov/opa/pr/alphabay-largest-online-dark-market-shut-down'),
      AktenQuelle('Klage auf Einziehung',
          'https://www.justice.gov/opa/press-release/file/982821/download'),
    ],
  ),
  VerborgenFall(
    id: 'hansa',
    titel: 'Hansa',
    zeit: '2017',
    kurz: 'Einen Monat lang führte die niederländische Polizei den Markt '
        'selbst weiter.',
    belegt: 'Zwei Betreiber wurden '
        'in Deutschland festgenommen, 30 und 31 Jahre alt. Vom 20. Juni bis '
        '20. Juli 2017 lief Hansa unter der Kontrolle der niederländischen '
        'Polizei weiter. Als AlphaBay verschwand, wechselten dessen Kunden '
        'dorthin. Die Beamten fingen Passwörter ab und gaben rund 10.000 '
        'Lieferadressen im Ausland an Europol weiter.',
    stationen: [
      AktenStation('2016', 'Ein Hinweis führt zu einem Server.'),
      AktenStation('20.6.2017', 'Die Polizei übernimmt den Markt unbemerkt.'),
      AktenStation('5.7.2017', 'AlphaBay fällt aus, Kunden wechseln zu Hansa.'),
      AktenStation('20.7.2017', 'Hansa wird abgeschaltet.'),
    ],
    quellen: [
      AktenQuelle('Europol, 20.7.2017',
          'https://www.europol.europa.eu/media-press/newsroom/news/massive-blow-to-criminal-dark-web-activities-after-globally-coordinated-operation'),
    ],
  ),
  VerborgenFall(
    id: 'cyberbunker',
    titel: 'Der Cyberbunker an der Mosel',
    zeit: '2013 bis 2023',
    kurz: 'In einem Bunker der Bundeswehr bei Traben-Trarbach standen Server '
        'für Darknet-Märkte.',
    belegt: 'Das Landgericht Trier verurteilte am 13. Dezember 2021 acht '
        'Angeklagte, weil sie eine kriminelle Vereinigung gebildet hatten. Der '
        'Hauptangeklagte bekam fünf Jahre und neun Monate. Vom Vorwurf, bei '
        'rund 250.000 einzelnen Straftaten geholfen zu haben, sprach das '
        'Gericht sie frei: Dass sie die einzelnen Taten kannten, ließ sich '
        'nicht nachweisen. Der Bundesgerichtshof bestätigte das Urteil am 12. '
        'September 2023 im Wesentlichen. Nur über die Einziehung der '
        'Bunkertechnik musste neu verhandelt werden.',
    stationen: [
      AktenStation('2013', 'Kauf des Bunkers für 450.000 Euro.'),
      AktenStation('Herbst 2019',
          'Razzia: 886 echte und virtuelle Server, rund zwei Petabyte Daten.'),
      AktenStation('13.12.2021', 'Urteil nach rund 80 Verhandlungstagen.'),
      AktenStation('12.9.2023', 'Der Bundesgerichtshof entscheidet.'),
    ],
    quellen: [
      AktenQuelle('LTO zum Urteil, Az. 2a KLs 5 Js 30/15',
          'https://www.lto.de/recht/nachrichten/n/lg-trier-5js30152akls-cyberbunker-prozess-cybercrime-kriminelle-vereinigung-webhosting-darknet'),
      AktenQuelle('beck-aktuell zum Beschluss, Az. 3 StR 306/22',
          'https://www.beck-aktuell.de/heute-im-recht/rechtsprechung/bgh-haftstrafen-fuer-cyberbunker-bande-bestaetigt-2023-09-12'),
    ],
  ),
  VerborgenFall(
    id: 'wallstreet',
    titel: 'Wall Street Market',
    zeit: '2019',
    kurz: 'Der damals zweitgrößte Markt der Welt wurde von drei Deutschen '
        'betrieben.',
    belegt: 'Das Bundeskriminalamt meldete am 3. Mai 2019 die Festnahme von '
        'drei Verdächtigen aus Deutschland. Das Amt nannte die Seite den '
        'weltweit zweitgrößten illegalen Marktplatz im Darknet. Die Server '
        'wurden beschlagnahmt.',
    quellen: [
      AktenQuelle('Bundeskriminalamt, 3.5.2019',
          'https://www.bka.de/DE/Presse/Listenseite_Pressemitteilungen/2019/Presse2019/190503_WallStreetMarket.html'),
    ],
  ),
  VerborgenFall(
    id: 'hydra',
    titel: 'Hydra',
    zeit: '2015 bis 2022',
    kurz: 'Der größte Markt der Welt sprach Russisch, seine Server standen in '
        'Deutschland.',
    belegt: 'Am 5. April 2022 beschlagnahmten das Bundeskriminalamt und die '
        'Frankfurter Zentralstelle gegen Internetkriminalität die Server. Dazu '
        'kamen 543 Bitcoin, damals gut 25 Millionen Dollar wert. Die Ermittler '
        'zählten rund 19.000 Konten von Verkäufern und mindestens 17 Millionen '
        'von Kunden. Den Umsatz des Jahres 2020 schätzten sie auf 1,35 '
        'Milliarden Dollar.',
    quellen: [
      AktenQuelle('BleepingComputer, 5.4.2022',
          'https://www.bleepingcomputer.com/news/legal/germany-takes-down-hydra-worlds-largest-darknet-market/'),
    ],
  ),
];

/// The secret sentence at the end of the first Cicada picture. Every letter
/// stands four places too far on. Wording of 2012 as printed by clevcode.org;
/// the copy of the picture on archive.org carries a changed last line.
const cicadaGeheim = 'lxxt>33m2mqkyv2gsq3q=w]O2ntk';
const cicadaSchluessel = 4;

/// The picture behind the solved address, kept by the archive.
const cicadaLoesung = 'https://archive.org/details/m9sYK.jpg';

/// Moves every character [um] places back, as in a Caesar cipher.
String zurueckschieben(String text, int um) =>
    String.fromCharCodes([for (final c in text.codeUnits) c - um]);

const _ia = 'https://archive.org/download';

const darknetLegenden = <VerborgenFall>[
  VerborgenFall(
    id: 'cicada',
    titel: 'Cicada 3301',
    zeit: '2012 bis 2017',
    kurz: 'Eine unbekannte Gruppe suchte kluge Köpfe, mit Rätseln in Bildern, '
        'Büchern und auf Plakaten in aller Welt.',
    erzaehlt: 'Dahinter stecke die NSA, die CIA oder ein Geheimbund. Wer alle '
        'Rätsel löse, werde angeworben und dürfe nicht darüber sprechen.',
    belegt: 'Drei Runden begannen jeweils am 4. Januar: 2012, 2013 und 2014. '
        'Alle echten Nachrichten trugen dieselbe digitale Unterschrift. Die '
        'letzte bestätigte stammt vom April 2017. Das Buch der dritten Runde, '
        'der Liber Primus, ist bis heute nur zum Teil entschlüsselt. Marcus '
        'Wanner löste das erste Rätsel von 2013. Er erzählte später von Fragen '
        'nach Privatsphäre und Zensur und von einem geheimen Forum, in dem '
        'die Ausgewählten ein gemeinsames Projekt entwickeln sollten. Wer die Rätsel schrieb, weiß niemand. Für einen Geheimdienst '
        'gibt es keinen Beleg.',
    originale: [
      OriginalWerk(
        titel: 'Die Rätselbilder',
        herkunft: 'Cicada 3301, über archive.org, gemeinfrei',
        url: 'https://archive.org/details/final.jpg',
        satz: 'Fünf Originalbilder aus den drei Runden.',
        seiten: [
          OriginalSeite('$_ia/final.jpg/final.jpg', label: '4. Januar 2012'),
          OriginalSeite('$_ia/m9sYK.jpg/m9sYK.jpg', label: 'Die Ente, 2012'),
          OriginalSeite('$_ia/845145127/232.jpg', label: 'Januar 2013'),
          OriginalSeite('$_ia/emiwp4muu2ktwknf.onion/zN4h51m.jpg',
              label: 'Januar 2014'),
          OriginalSeite('$_ia/auqgnxjtvdbll3pv.onion/1033.jpg',
              label: 'Bilder nach William Blake, 2014'),
        ],
        erklaerungen: {
          0: 'Der Anfang. Der Text sagt: Wir suchen hochintelligente Menschen. '
              'In diesem Bild sei eine Botschaft versteckt. Sie stand ganz am '
              'Ende der Bilddatei. In dieser Archivkopie wurde die Zeile '
              'später geändert, damit sie zum Archiv führt.',
          1: 'Wer die Botschaft entschlüsselte, fand diese Ente. Darauf steht, '
              'hier gebe es nur Attrappen. Auch sie enthält eine Botschaft.',
          2: 'Das erste Bild der zweiten Runde.',
          3: 'Die dritte Runde. Sie beginnt mit dem Satz, die Erleuchtung '
              'stehe bevor.',
          4: 'Eine Collage aus Werken des Dichters und Malers William Blake.',
        },
      ),
      OriginalWerk(
        titel: 'Liber Primus, das Runenbuch',
        herkunft: 'Cicada 3301, 2014, über archive.org, gemeinfrei',
        url: 'https://archive.org/details/ky2khlqdf7qdznac.onion',
        satz: 'Die ersten Seiten des Buchs, das noch niemand ganz lesen kann.',
        seiten: [
          OriginalSeite('$_ia/ky2khlqdf7qdznac.onion/0.jpg', label: 'Bild 1'),
          OriginalSeite('$_ia/ky2khlqdf7qdznac.onion/1.jpg', label: 'Bild 2'),
          OriginalSeite('$_ia/ky2khlqdf7qdznac.onion/2.jpg', label: 'Bild 3'),
          OriginalSeite('$_ia/ky2khlqdf7qdznac.onion/3.jpg', label: 'Bild 4'),
          OriginalSeite('$_ia/ky2khlqdf7qdznac.onion/4.jpg', label: 'Bild 5'),
          OriginalSeite('$_ia/ky2khlqdf7qdznac.onion/5.jpg', label: 'Bild 6'),
          OriginalSeite('$_ia/ky2khlqdf7qdznac.onion/6.jpg', label: 'Bild 7'),
          OriginalSeite('$_ia/ky2khlqdf7qdznac.onion/7.jpg', label: 'Bild 8'),
        ],
      ),
    ],
    stationen: [
      AktenStation('4.1.2012', 'Das erste Bild erscheint auf 4chan.'),
      AktenStation('4.1.2013', 'Die zweite Runde beginnt.'),
      AktenStation('4.1.2014', 'Die dritte Runde beginnt, bis heute ungelöst.'),
      AktenStation('5.1.2016', 'Ein letzter Hinweis zum Runenbuch.'),
      AktenStation(
          'April 2017', 'Die letzte Nachricht mit echter Unterschrift.'),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Cicada 3301 (englisch)',
          'https://en.wikipedia.org/wiki/Cicada_3301'),
      AktenQuelle('ClevCode, der Lösungsweg von 2012 (englisch)',
          'https://www.clevcode.org/cicada-3301/'),
      AktenQuelle('Boxentriq, Lösung der ersten Runde (englisch)',
          'https://www.boxentriq.com/code-breaking/cicada-3301-first-puzzle-walkthrough'),
    ],
  ),
  VerborgenFall(
    id: 'redrooms',
    titel: 'Red Rooms',
    zeit: 'seit den 2010er-Jahren',
    kurz: 'Angeblich kann man im Darknet live bei Verbrechen zusehen.',
    erzaehlt: 'Gegen Bitcoin gebe es Zugang zu Räumen, in denen Menschen vor '
        'laufender Kamera gequält werden. Zuschauer dürften mitbestimmen.',
    belegt: 'Der Autor Jamie Bartlett forscht seit Jahren im Darknet. Er '
        'schreibt, er habe nie einen funktionierenden Red Room gesehen. Die '
        'Journalistin Eileen Ormsby nennt sie eine moderne Sage. Seiten, die '
        'damit werben, kassieren das Geld und zeigen nichts. Dazu kommt die '
        'Technik: Tor ist für ruhige Live-Bilder zu langsam. Taten vor der '
        'Kamera hat es gegeben, aber in anderen Formen und nicht als '
        'öffentlicher Raum mit Eintrittskarte.',
    quellen: [
      AktenQuelle('Jamie Bartlett, 2024 (englisch)',
          'https://jamiejbartlett.substack.com/p/brianna-ghey-and-dark-net-red-rooms'),
      AktenQuelle('Eileen Ormsby, 2024 (englisch)',
          'https://eileenormsby.com/2024/02/06/brianna-gheys-killer-and-red-rooms-on-the-dark-web/'),
    ],
  ),
  VerborgenFall(
    id: 'marianas',
    titel: 'Marianas Web',
    zeit: 'seit den 2010er-Jahren',
    kurz: 'Die tiefste Ebene des Netzes, benannt nach dem tiefsten Graben im '
        'Meer.',
    erzaehlt: 'Ganz unten lägen die Geheimnisse der Regierungen, die Lage von '
        'Atlantis und die Archive des Vatikans. Hinein komme nur, wer einen '
        'Quantencomputer habe.',
    belegt: 'Bekannt wurde die Geschichte durch eine erfundene Infografik, die '
        'in Foren herumgereicht wurde. Sie teilt das Netz in Ebenen ein, die es so '
        'nicht gibt. Das Netz hat keine Stockwerke. Eine Seite ist öffentlich, '
        'geschützt oder nur über ein Programm wie Tor erreichbar. Eine '
        'verborgene Seite, für die man einen Quantencomputer braucht, hat nie '
        'jemand vorgezeigt. Was im Archiv des Vatikans liegt, kann man '
        'dagegen wirklich lesen, vieles davon frei im Netz.',
    quellen: [
      AktenQuelle('Engadget, 2015 (englisch)',
          'https://www.engadget.com/2015-12-18-the-myth-of-marianas-web-the-darkest-corner-of-the-internet.html'),
    ],
  ),
];
