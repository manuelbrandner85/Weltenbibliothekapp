// Scientists and inventors who vanished, with letters, notices and files.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';
import 'verborgen_modell.dart';

const _b = 'https://weltenbibliothek-web.pages.dev/verborgen/akten';
const _c = 'https://commons.wikimedia.org/wiki/File:';

const verschwundene = <VerborgenFall>[
  VerborgenFall(
    id: 'diesel',
    titel: 'Rudolf Diesel',
    zeit: '29. September 1913',
    kurz: 'Der Erfinder des Dieselmotors geht auf ein Schiff nach England und '
        'kommt nie an.',
    erzaehlt: 'Man habe ihn beseitigt, weil er seinen Motor den Briten für '
        'ihre U-Boote anbieten wollte. Andere sagen, er habe sein Ende nur '
        'vorgetäuscht und in Kanada weitergearbeitet.',
    belegt: 'Diesel aß auf dem Dampfer Dresden zu Abend und ging gegen 22 Uhr '
        'in die Kabine. Er wollte um 6.15 Uhr geweckt werden. Am Morgen war '
        'das Bett unbenutzt, Hut und Mantel lagen gefaltet an Deck. Zehn Tage '
        'später fand ein niederländisches Lotsenboot einen Toten. Die Seeleute '
        'nahmen nur die Sachen mit, sein Sohn Eugen erkannte sie. In Diesels '
        'Tagebuch stand beim 29. September ein Kreuz, seine Konten waren fast '
        'leer. Seine Biografen gehen davon aus, dass er sich das Leben nahm. '
        'Bewiesen ist keine Fassung.',
    bilder: [
      AktenBild(
        datei: 'verborgen/bilder/diesel.webp',
        breite: 538,
        hoehe: 717,
        text: 'Rudolf Diesel.',
        herkunft: 'Wikimedia Commons, gemeinfrei',
        url: '${_c}Rudolf_Diesel2.jpg',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Diesels Patent in den USA',
        herkunft: 'US-Patentamt über Google Patents, gemeinfrei',
        url: 'https://patents.google.com/patent/US542846A/en',
        satz: 'Die Zeichnungen von 1895.',
        seiten: [
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/f6/de/5e/f0ba4e3dd910ed/US542846-drawings-page-1.png',
              label: 'Zeichnung 1'),
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/36/22/6c/fe157a8707ef2d/US542846-drawings-page-2.png',
              label: 'Zeichnung 2'),
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/b7/bc/24/64aab5b8ae28f3/US542846-drawings-page-3.png',
              label: 'Zeichnung 3'),
        ],
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Rudolf Diesel (englisch)',
          'https://en.wikipedia.org/wiki/Rudolf_Diesel'),
    ],
  ),
  VerborgenFall(
    id: 'majorana',
    titel: 'Ettore Majorana',
    zeit: 'März 1938',
    kurz: 'Ein Genie der Atomphysik kauft eine Schiffskarte und verschwindet.',
    erzaehlt: 'Er habe geahnt, dass die Atombombe kommt, und sich in ein '
        'Kloster zurückgezogen. So schrieb es der Schriftsteller Leonardo '
        'Sciascia. Andere vermuten einen Tod auf See oder ein neues Leben in '
        'Südamerika.',
    belegt: 'Vorher hob er sein Geld ab und schrieb seinem Institut einen '
        'Abschiedsbrief. Einen Tag später nahm er alles zurück: Das Meer habe '
        'ihn abgewiesen, er komme wieder. Er kam nicht. Im Februar 2015 '
        'schloss die Staatsanwaltschaft Rom den Fall. Sie hält für belegt, '
        'dass er zwischen 1955 und 1959 unter dem Namen Bini in Valencia in '
        'Venezuela lebte. Grundlage waren ein Foto und eine Postkarte.',
    bilder: [
      AktenBild(
        datei: 'verborgen/bilder/majorana_brief.webp',
        breite: 505,
        hoehe: 200,
        text: 'Der Brief vom 26. März 1938 aus Palermo: Das Meer hat mich '
            'abgewiesen, morgen kehre ich ins Hotel Bologna zurück.',
        herkunft: 'Wikimedia Commons, gemeinfrei',
        url: '${_c}Majorana_Last_letter.jpg',
      ),
      AktenBild(
        datei: 'verborgen/bilder/majorana_zeitung.webp',
        breite: 909,
        hoehe: 923,
        text: 'Suchanzeige in der Domenica del Corriere, 1938: Wer hat ihn '
            'gesehen? 31 Jahre alt, 1,70 Meter groß, schlank, schwarze Haare, '
            'eine lange Narbe auf dem Handrücken.',
        herkunft: 'Wikimedia Commons, gemeinfrei',
        url: '${_c}Annonce_de_la_disparition_de_Majorana.JPG',
      ),
      AktenBild(
        datei: 'verborgen/bilder/majorana.webp',
        breite: 736,
        hoehe: 941,
        text: 'Ettore Majorana.',
        herkunft: 'Wikimedia Commons, gemeinfrei',
        url: '${_c}Ettore_Majorana.jpg',
      ),
    ],
    quellen: [
      AktenQuelle('ANSA, 4.2.2015 (englisch)',
          'https://www.ansa.it/english/news/science_tecnology/2015/02/04/majorana-alive-1955-59-update_81753c22-b5e6-40a8-a8c0-ca0b323a5823.html'),
      AktenQuelle('Wikipedia, Ettore Majorana (englisch)',
          'https://en.wikipedia.org/wiki/Ettore_Majorana'),
    ],
  ),
  VerborgenFall(
    id: 'leprince',
    titel: 'Louis Le Prince',
    zeit: '16. September 1890',
    kurz:
        'Er drehte wohl den ersten Film der Welt. Bevor er ihn vorführen konnte, '
        'war er fort.',
    erzaehlt:
        'Edison habe einen Konkurrenten aus dem Weg räumen lassen. Andere verdächtigen den Bruder oder glauben, die '
        'Familie habe ihn fortgeschickt.',
    belegt: 'Le Prince filmte 1888 einen Garten in Leeds, Jahre vor den '
        'Brüdern Lumière. Zuletzt sah ihn sein Bruder in Dijon. In Paris kam '
        'er nie an, auch sein Gepäck blieb verschwunden. 1897 wurde er für tot '
        'erklärt. 2003 tauchte im Archiv der Pariser Polizei das Foto eines '
        'Ertrunkenen von 1890 auf, der ihm ähnelt. Bewiesen ist nichts.',
    bilder: [
      AktenBild(
        datei: 'verborgen/bilder/roundhay.webp',
        breite: 451,
        hoehe: 327,
        text: 'Einzelbilder aus dem Film Roundhay Garden Scene von 1888.',
        herkunft: 'Louis Le Prince, Abzug von 1930, gemeinfrei',
        url: '${_c}Leprince-roundhay-framescopy-1930-nmpft.png',
      ),
      AktenBild(
        datei: 'verborgen/bilder/leprince.webp',
        breite: 624,
        hoehe: 351,
        text: 'Louis Le Prince in den 1880er-Jahren.',
        herkunft: 'Wikimedia Commons, gemeinfrei',
        url: '${_c}Louis_Le_Prince,_1880s.jpg',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Sein Patent auf die Filmkamera',
        herkunft: 'US-Patentamt über Google Patents, gemeinfrei',
        url: 'https://patents.google.com/patent/US376247A/en',
        satz: 'Erteilt am 10. Januar 1888, mit sechzehn Objektiven.',
        seiten: [
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/6f/fb/44/6acd1732be167d/US376247-drawings-page-1.png',
              label: 'Zeichnung 1'),
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/e0/71/fe/4c27d49c089453/US376247-drawings-page-2.png',
              label: 'Zeichnung 2'),
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/8f/26/88/b4c68eb09b507d/US376247-drawings-page-3.png',
              label: 'Zeichnung 3'),
        ],
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Louis Le Prince (englisch)',
          'https://en.wikipedia.org/wiki/Louis_Le_Prince'),
    ],
  ),
  VerborgenFall(
    id: 'weisfeiler',
    titel: 'Boris Weisfeiler',
    zeit: 'Januar 1985',
    kurz: 'Ein Mathematiker wandert in Chile, nahe der deutschen Siedlung '
        'Colonia Dignidad. Gefunden wird nur sein Rucksack.',
    erzaehlt: 'Chiles Regierung erklärte, er sei beim Durchqueren eines '
        'Flusses ertrunken.',
    belegt: 'Die Akten der US-Botschaft sind inzwischen frei. Schon die '
        'Generalkonsulin bezweifelte das Ertrinken. Eine Quelle erzählte der '
        'CIA 1987, eine Patrouille habe ihn festgenommen und getötet. 2012 '
        'ordnete ein Richter die Festnahme von acht früheren Polizisten und '
        'Soldaten an. '
        '2016 wurde das Verfahren eingestellt, weil die Tat als gewöhnliches '
        'Verbrechen verjährt sei. Was geschah, ist bis heute offen.',
    originale: [
      OriginalWerk(
        titel: 'Papiere der US-Botschaft',
        herkunft: 'US-Außenministerium, Chile-Projekt, gemeinfrei',
        url: 'https://foia.state.gov/documents/StateChile3/00006AFB.pdf',
        satz: 'Ein Telegramm von 1985 und eine Notiz von 1986.',
        seiten: [
          OriginalSeite('$_b/weisfeiler_1.webp',
              label: 'Telegramm, Januar 1985'),
          OriginalSeite('$_b/weisfeiler_memo_1.webp',
              label: 'Notiz, April 1986'),
        ],
        erklaerungen: {
          0: 'Die Polizei meldet den Fund eines grünen Rucksacks mit Papieren '
              'am Ufer des Flusses Ñuble.',
          1: 'Nach Ansicht der Konsulin könnte hinter dem Verschwinden etwas '
              'Finstereres stecken. Auch die Botschaft glaube das.',
        },
      ),
    ],
    quellen: [
      AktenQuelle('Telegramm vom 23.1.1985 (PDF, englisch)',
          'https://foia.state.gov/documents/StateChile3/00006716.pdf'),
      AktenQuelle('CIA-Notiz von 1987 (PDF, englisch)',
          'https://foia.state.gov/documents/PCIA3/00009282.pdf'),
      AktenQuelle('Wikipedia, Boris Weisfeiler (englisch)',
          'https://en.wikipedia.org/wiki/Boris_Weisfeiler'),
    ],
  ),
  VerborgenFall(
    id: 'leichhardt',
    titel: 'Ludwig Leichhardt',
    zeit: 'April 1848',
    kurz: 'Der Naturforscher aus Brandenburg wollte Australien durchqueren. '
        'Von der ganzen Gruppe blieb ein Messingschild.',
    belegt: 'Am 3. April 1848 wurde Leichhardt zum letzten Mal gesehen. '
        'Mehrere Suchtrupps zogen los und fanden ihn nicht. Um 1900 entdeckte '
        'man in der Wüste ein Schild mit der Aufschrift „Ludwig Leichhardt '
        '1848“. Fachleute bestätigten 2006, dass es echt ist. Demnach kam er '
        'mindestens zwei Drittel des Weges weit.',
    bilder: [
      AktenBild(
        datei: 'verborgen/bilder/leichhardt_suche.webp',
        breite: 567,
        hoehe: 760,
        text: 'Teilnehmer einer Suche nach Leichhardt, 1869.',
        herkunft: 'Wikimedia Commons, gemeinfrei',
        url: '${_c}Searchers_for_Ludwig_Leichhardt,_1869.jpg',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Ludwig Leichhardt (englisch)',
          'https://en.wikipedia.org/wiki/Ludwig_Leichhardt'),
    ],
  ),
  VerborgenFall(
    id: 'fawcett',
    titel: 'Percy Fawcett',
    zeit: 'Mai 1925',
    kurz: 'Ein britischer Landvermesser sucht im Urwald Brasiliens eine '
        'versunkene Stadt, die er Z nennt.',
    erzaehlt: 'Er habe die Stadt gefunden und sei geblieben. Dutzende '
        'Expeditionen suchten nach ihm.',
    belegt: 'Der letzte Brief vom 29. Mai 1925 kam aus dem Lager des toten '
        'Pferdes. Danach zog Fawcett mit seinem Sohn und dessen Freund weiter. '
        'Im Januar 1927 galten sie als verloren. Ein Häuptling der Kalapalo '
        'zeigte später Knochen, die sich als die eines anderen erwiesen.',
    quellen: [
      AktenQuelle('Wikipedia, Percy Fawcett (englisch)',
          'https://en.wikipedia.org/wiki/Percy_Fawcett'),
    ],
  ),
];
