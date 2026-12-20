// Secret societies from the inside: their own rules, rituals and letters as
// original pages. The history is told in lib/data/akten/geheimbuende.dart.

import '../../services/original_werk.dart';
import 'original_eintrag.dart';

const _wiki = 'https://de.wikipedia.org/wiki/';
const _wikiEn = 'https://en.wikipedia.org/wiki/';
const _illu = 'EinigeOriginalschriftenDesIlluminatenOrdens1787';
const _figuren = 'Geheime-Figuren-der-Rosenkreuzer_3-Hefte_Altona-1785-1788';
const _pflichten = 'the-constitutions-of-the-free-masons-1723';
const _pflichtenScan = 'The%20Constitutions%20of%20the%20Free-Masons%201723';

final geheimbundOriginale = <OriginalEintrag>[
  OriginalEintrag(
    id: 'illuminaten',
    titel: 'Die beschlagnahmten Papiere der Illuminaten',
    kurz: 'Aufnahmeprotokoll, Regeln und Briefe, gedruckt 1787',
    bild: 'wissen_vorhang/illuminaten.webp',
    bildText: 'Titelblatt der Originalschriften von 1787',
    erzaehlt: 'Die Illuminaten sollen bis heute aus dem Verborgenen die Welt '
        'lenken.',
    belegt: 'Adam Weishaupt gründete den Bund am 1. Mai 1776 in Ingolstadt mit '
        'fünf Studenten. Bayern verbot ihn 1784 und 1785. Bei Hausdurchsuchungen '
        'fand man Papiere und ließ sie drucken, um den Orden bloßzustellen. '
        'Darum können wir heute lesen, wie er wirklich arbeitete. Belege für '
        'ein Weiterleben des alten Ordens gibt es nicht.',
    werke: [
      OriginalWerk(
        titel: 'Einige Originalschriften, 1787',
        herkunft: 'Internet Archive, München 1787, gemeinfrei',
        url: archivSeite(_illu),
        manifest: archivManifest(_illu),
        start: 76,
        satz: 'Deutscher Druck in alter Schrift.',
        erklaerungen: const {
          0: 'Das Titelblatt.',
          11: 'Der Plan für einen Frauenorden. Er sollte zwei Klassen haben, '
              'die nichts voneinander wissen.',
          22: 'Jeden Monat gab jedes Mitglied ein verschlossenes Blatt ab. '
              'Darauf standen die eigenen Vorurteile und was man dagegen '
              'getan hatte.',
          23: 'Regeln zum Aufstieg. Wer warten musste, sollte nicht murren.',
          65: 'Ein Revers: Damit verpflichtete sich ein Neuer mit Ehre und '
              'gutem Namen zum Schweigen.',
          76: 'So lief die Aufnahme ab: Türen verschlossen, feierlicher Ton, '
              'dann folgten die Fragen.',
          87: 'Ein ausgefülltes Aufnahmeprotokoll mit Fragen und Antworten.',
          240: 'Weishaupt schreibt als „Spartacus“ an „Cato“. Er rät, Neue '
              'langsam und auf Umwegen neugierig zu machen.',
        },
      ),
      OriginalWerk(
        titel: 'Nachtrag mit weiteren Briefen, 1787',
        herkunft: 'Internet Archive, München 1787, gemeinfrei',
        url: archivSeite('nachtragvonweite121duke'),
        manifest: archivManifest('nachtragvonweite121duke'),
        start: 8,
        satz: 'Briefe von Weishaupt unter dem Namen Spartacus.',
        erklaerungen: const {
          8: 'Hier beginnen die Briefe von „Spartacus“, also von Weishaupt.',
          9: 'Er möchte angesehene Leute an der Spitze haben, weil junge '
              'Mitglieder zu ihnen aufschauen.',
        },
      ),
    ],
    punkteTitel: 'So band der Orden seine Leute',
    punkte: const [
      (
        'Neugier in kleinen Schritten',
        'Niemand erfuhr alles auf einmal. Das gibt es noch heute: Immer fehlt '
            'noch eine Stufe bis zum großen Geheimnis.'
      ),
      (
        'Geständnisse auf Papier',
        'Die monatlichen Blätter sollten bei der Selbsterkenntnis helfen. '
            'Zugleich wussten die Oberen immer mehr über jeden.'
      ),
      (
        'Schweigen als Ehre',
        'Wer schwieg, gehörte dazu. Wer fragte, galt als ungeduldig.'
      ),
    ],
    quellen: const [
      ('Wikipedia, Illuminatenorden', '${_wiki}Illuminatenorden'),
    ],
  ),
  OriginalEintrag(
    id: 'rosenkreuzer',
    titel: 'Die Schriften der Rosenkreuzer',
    kurz: 'Ruf, Hochzeit und geheime Figuren im Original',
    bild: 'wissen_vorhang/figuren.webp',
    bildText: 'Tafel aus den Geheimen Figuren der Rosenkreuzer',
    erzaehlt: 'Christian Rosenkreuz reiste in den Orient, lernte geheimes '
        'Wissen und gründete eine Bruderschaft, die hundert Jahre verborgen '
        'blieb.',
    belegt: 'Davon erzählt die Fama Fraternitatis, hier in einem Druck von '
        '1615 aus Danzig. Einen Beweis für die Bruderschaft gibt es nicht. Die '
        'Chymische Hochzeit erschien 1616. Johann Valentin Andreae bekannte '
        'sich später zu ihr. Erst im 18. Jahrhundert entstand wirklich ein '
        'Orden, der sich Gold- und Rosenkreuzer nannte. Aus dieser Zeit '
        'stammen die Geheimen Figuren.',
    werke: [
      OriginalWerk(
        titel: 'Fama Fraternitatis, 1615',
        herkunft: 'Internet Archive, Danzig 1615, gemeinfrei',
        url: archivSeite('famafraternitati00andr'),
        manifest: archivManifest('famafraternitati00andr'),
        start: 6,
        satz: 'Der Text, mit dem alles begann.',
        erklaerungen: const {
          6: 'Das Titelblatt.',
          18: 'Hier beginnt die eigentliche Fama.',
          20: 'Kindheit und Reise des Gründers.',
          22: 'Er kommt nach Damaskus.',
          23: 'Die Reise geht weiter nach Fez.',
        },
      ),
      OriginalWerk(
        titel: 'Chymische Hochzeit, 1616',
        herkunft: 'Internet Archive, Bayerische Staatsbibliothek, gemeinfrei',
        url: archivSeite('11920876bsb'),
        manifest: archivManifest('11920876bsb'),
        satz: 'Sieben Tage voller Prüfungen und Zeichen.',
        erklaerungen: const {
          0: 'Titelblatt, gedruckt 1616 in Straßburg. Das Jahr 1459 auf dem '
              'Titel gehört zur Erzählung.',
          2: 'Der erste Tag beginnt.',
          4: 'Der Einladungsbrief zur Hochzeit. Am Rand steht ein Zeichen, das '
              'von dem Gelehrten John Dee stammt.',
        },
      ),
      OriginalWerk(
        titel: 'Geheime Figuren, 1785 bis 1788',
        herkunft: 'Internet Archive, Altona 1785 bis 1788, gemeinfrei',
        url: archivSeite(_figuren),
        manifest: archivManifest(_figuren),
        start: 29,
        satz: 'Farbige Schautafeln voller Zeichen.',
      ),
    ],
    quellen: const [
      (
        'Wikipedia, Fama Fraternitatis (englisch)',
        '${_wikiEn}Fama_Fraternitatis'
      ),
      ('Wikipedia, Rosenkreuzer', '${_wiki}Rosenkreuzer'),
    ],
  ),
  OriginalEintrag(
    id: 'carbonari',
    titel: 'Die Carbonari',
    kurz: 'Gute Vettern, Wald und Hütte: der Bund der Köhler',
    bild: 'wissen_vorhang/carbonari.webp',
    bildText: 'Seite aus dem Buch über die Carbonari von 1821',
    belegt: 'Die Carbonari waren der bedeutendste Geheimbund im Italien des '
        'frühen 19. Jahrhunderts. Sie wollten eine Verfassung und Freiheit von '
        'fremder Herrschaft. Ihre Namen und Bräuche nahmen sie von den '
        'Köhlern. Zwischen 1815 und 1820 sollen es mehr als 600.000 Mitglieder '
        'gewesen sein. Dieses Buch erschien 1821, als es den Bund noch gab.',
    werke: [
      OriginalWerk(
        titel: 'Memoirs of the Secret Societies, 1821',
        herkunft: 'Internet Archive, London 1821, gemeinfrei',
        url: archivSeite('memoirsofsecrets00bert'),
        manifest: archivManifest('memoirsofsecrets00bert'),
        start: 41,
        satz: 'Mit Satzung und Aufnahmeritual in englischer Sprache.',
        erklaerungen: const {
          41: 'Die Satzung. Der Treffpunkt heißt Baracca, also Hütte, die '
              'Umgebung Wald, der Innenraum Vendita. Die Mitglieder nennen '
              'sich „gute Vettern“.',
          217: 'Die Aufnahme: Der Neue heißt „Heide“ und wird mit verbundenen '
              'Augen zur Tür geführt.',
          224: 'Ein höherer Grad spielt die Leiden Christi nach. Der Neue '
              'steht vor Pilatus.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Carbonari', '${_wiki}Carbonari'),
    ],
  ),
  OriginalEintrag(
    id: 'odd_fellows',
    titel: 'Odd Fellows',
    kurz: 'Das Ritualbuch des Bundes mit den drei Kettengliedern',
    bild: 'wissen_vorhang/oddfellows.webp',
    bildText: 'Abbildung aus dem Ritualbuch der Odd Fellows',
    belegt: 'Das Zeichen des Bundes sind drei Kettenglieder für Freundschaft, '
        'Liebe und Wahrheit. Er entstand in England und hilft bis heute '
        'Kranken und Bedürftigen. Woher der Name stammt, also etwa „seltsame '
        'Gesellen“, ist nicht geklärt. Ein Gegner von Geheimbünden druckte '
        'dieses Buch mit allen Texten und Zeichen.',
    werke: [
      OriginalWerk(
        titel: 'Revised Odd-Fellowship Illustrated',
        herkunft: 'Internet Archive, Chicago, gemeinfrei',
        url: archivSeite('revisedoddfellow00blanrich'),
        manifest: archivManifest('revisedoddfellow00blanrich'),
        start: 83,
        satz: 'Wortlaut der Rituale in englischer Sprache.',
        erklaerungen: const {
          55: 'Aus der Aufnahme: Eine verwelkende Rose erinnert an die '
              'Vergänglichkeit.',
          83: 'Der Grad der Freundschaft beginnt.',
          129: 'Der Grad der Wahrheit. Das allsehende Auge steht hier für '
              'Gott, der alles sieht.',
          267: 'Klopfzeichen, Passwort und Antwort des ersten Grades.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Odd Fellows', '${_wiki}Odd_Fellows'),
    ],
  ),
  OriginalEintrag(
    id: 'golden_dawn',
    titel: 'Golden Dawn',
    kurz: 'Ein Dichter streitet um die Regeln seines Ordens',
    bild: 'wissen_vorhang/goldendawn.webp',
    bildText: 'Titelseite der Schrift von W. B. Yeats',
    erzaehlt: 'Der Orden soll auf eine geheimnisvolle deutsche Adeptin '
        'namens Anna Sprengel zurückgehen.',
    belegt: 'William Robert Woodman, William Wynn Westcott und Samuel Liddell '
        'Mathers gründeten den Golden Dawn 1888 in London. Frauen waren '
        'gleichberechtigt. Anna Sprengel gilt heute als wahrscheinlich '
        'erfunden. Auch der Dichter William Butler Yeats war Mitglied. 1901 '
        'schrieb er für die anderen Mitglieder, warum der Orden ein Ganzes '
        'bleiben müsse.',
    werke: [
      OriginalWerk(
        titel: 'Is the Order to remain a Magical Order? 1901',
        herkunft: 'Internet Archive, W. B. Yeats, gemeinfrei',
        url: archivSeite('yeats-1901-magical-order'),
        manifest: archivManifest('yeats-1901-magical-order'),
        satz: 'Eine interne Streitschrift in englischer Sprache.',
      ),
    ],
    quellen: const [
      (
        'Wikipedia, Golden Dawn (englisch)',
        '${_wikiEn}Hermetic_Order_of_the_Golden_Dawn'
      ),
      (
        'Wikipedia, Cipher Manuscripts (englisch)',
        '${_wikiEn}Cipher_Manuscripts'
      ),
    ],
  ),
  OriginalEintrag(
    id: 'alte_pflichten',
    titel: 'Die Alten Pflichten der Freimaurer',
    kurz: 'Das Regelbuch von 1723',
    bild: 'https://iiif.archive.org/image/iiif/3/$_pflichten%2F'
        '${_pflichtenScan}_jp2.zip%2F${_pflichtenScan}_jp2%2F'
        '${_pflichtenScan}_0010.jp2/full/640,/0/default.jpg',
    bildText: 'Titelblatt der Constitutions von 1723',
    belegt: 'Dieses Buch ist kein Geheimpapier. Es wurde 1723 in London '
        'offen gedruckt und enthält die Grundregeln der ersten Großloge. Das '
        'Vorwort schrieb John Theophilus Desaguliers. Am Ende steht die '
        'Genehmigung vom 17. Januar 1723.',
    werke: [
      OriginalWerk(
        titel: 'The Constitutions of the Free-Masons, 1723',
        herkunft: 'Internet Archive, London 1723, CC BY-NC-ND 4.0',
        url: archivSeite(_pflichten),
        manifest: archivManifest(_pflichten),
        start: 64,
        satz: 'Hier beginnen die Pflichten.',
        erklaerungen: const {
          9: 'Das Titelbild.',
          10: 'Das Titelblatt.',
          64: 'Hier beginnen „The Charges of a Free-Mason“, die Pflichten '
              'eines Freimaurers.',
          65: 'Die erste Pflicht: Ein Mitglied soll dem Sittengesetz folgen '
              'und ein guter, aufrichtiger Mensch sein. Die zweite: Es soll '
              'sich gegenüber dem Staat friedlich verhalten.',
          66: 'Wer aufgenommen werden durfte: freie, erwachsene Männer. Frauen '
              'und Unfreie waren damals ausgeschlossen.',
          106: 'Die Genehmigung vom 17. Januar 1723.',
        },
      ),
    ],
    quellen: const [
      (
        'Wikipedia, Anderson’s Constitutions (englisch)',
        '${_wikiEn}Anderson%27s_Constitutions'
      ),
    ],
  ),
];
