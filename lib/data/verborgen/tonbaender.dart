// Released recordings with a German text. Quotes are translated only from
// transcripts we read ourselves.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';
import 'verborgen_modell.dart';

const _u = 'https://upload.wikimedia.org/wikipedia/commons';
const _c = 'https://commons.wikimedia.org/wiki/File:';
const _b = 'https://weltenbibliothek-web.pages.dev/verborgen/akten';

const tonbaender = <VerborgenFall>[
  VerborgenFall(
    id: 'ton_smokinggun',
    titel: 'Das Band, das Nixon stürzte',
    zeit: '23. Juni 1972',
    kurz: 'Sechs Tage nach dem Einbruch im Watergate-Gebäude will der '
        'Präsident das FBI durch die CIA stoppen lassen.',
    belegt: 'Nixon ließ im Weißen Haus rund 3.700 Stunden heimlich '
        'mitschneiden. Dieses Gespräch mit seinem Stabschef Haldeman musste '
        'er am 5. August 1974 herausgeben. Vier Tage später war er nicht mehr '
        'Präsident.',
    toene: [
      VerborgenTon(
        titel: 'Nixon und Haldeman im Oval Office',
        ton: '$_u/transcoded/9/99/Nixon_Oval_Office_meeting_with_H.R._'
            'Haldeman_%22Smoking_Gun%22_Conversation_June_23%2C_1972.wav/'
            'Nixon_Oval_Office_meeting_with_H.R._Haldeman_%22Smoking_Gun%22_'
            'Conversation_June_23%2C_1972.wav.mp3',
        herkunft: 'Nixon Library, über Wikimedia Commons',
        url:
            'https://www.nixonlibrary.gov/white-house-tapes/741/conversation-741-002',
        lizenz: 'gemeinfrei',
      ),
    ],
    abschnitte: [
      AktenAbschnitt(
        'Was gesagt wird',
        'Haldeman: Das FBI ist nicht unter Kontrolle. Die Ermittler können '
            'inzwischen das Geld zurückverfolgen.\n\n'
            'Haldeman: Das lösen wir so: Walters von der CIA ruft Pat Gray vom '
            'FBI an und sagt einfach, haltet euch da verdammt noch mal raus.\n\n'
            'Nixon: In Ordnung. Gut.\n\n'
            'Nixon: Spielt es hart. So spielen die, und so werden wir auch '
            'spielen.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Die amtliche Abschrift',
        herkunft: 'Beweisstück aus dem Watergate-Prozess, Nixon Library, '
            'gemeinfrei',
        url:
            'https://web.archive.org/web/20191010101219/https://www.nixonlibrary.gov/sites/default/files/forresearchers/find/tapes/watergate/trial/exhibit_01.pdf',
        satz: 'Drei Seiten der Abschrift, die im Prozess als Beweis diente.',
        seiten: [
          OriginalSeite('$_b/smokinggun_1.webp', label: 'Seite 1'),
          OriginalSeite('$_b/smokinggun_2.webp', label: 'Seite 2'),
          OriginalSeite('$_b/smokinggun_5.webp', label: 'Seite 5'),
        ],
        erklaerungen: {
          0: 'Haldeman berichtet vom FBI und beginnt am Ende der Seite mit '
              'seinem Vorschlag.',
          1: 'Hier steht der Satz, den Walters zu Pat Gray sagen soll.',
          2: 'Nixon will nicht, dass man tiefer gräbt, und fragt, ob Mitchell '
              'davon wusste.',
        },
      ),
    ],
    quellen: [
      AktenQuelle('Nixon Library, Gespräch 741-2 (englisch)',
          'https://www.nixonlibrary.gov/white-house-tapes/741/conversation-741-002'),
      AktenQuelle('Wikipedia, Nixons Tonbänder (englisch)',
          'https://en.wikipedia.org/wiki/Nixon_White_House_tapes'),
    ],
  ),
  VerborgenFall(
    id: 'ton_vietnam',
    titel: 'Kaltblütig über Vietnam',
    zeit: '3. August 1972',
    kurz: 'Nixon und Kissinger sprechen aus, was sie öffentlich nie sagten: '
        'Südvietnam wird nicht überleben.',
    belegt: 'Es ist Wahlkampf. Öffentlich verspricht die Regierung einen '
        'ehrenvollen Frieden. Auf dem Band geht es darum, dass zwischen dem '
        'Abzug und dem Zusammenbruch genug Zeit liegen muss.',
    toene: [
      VerborgenTon(
        titel: 'Nixon und Kissinger',
        ton: '$_u/3/31/Nixon_tape_from_3_August_1972_discussing_the_%22'
            'decent_interval%22.mp3',
        herkunft: 'Nixon White House Tapes, über Wikimedia Commons',
        url: '${_c}Nixon_tape_from_3_August_1972_discussing_the_%22decent_'
            'interval%22.mp3',
        lizenz: 'gemeinfrei',
      ),
    ],
    abschnitte: [
      AktenAbschnitt(
        'Was gesagt wird',
        'Nixon: Seien wir vollkommen kaltblütig. Südvietnam wird '
            'wahrscheinlich sowieso nie überleben. Ich bin da ganz offen.\n\n'
            'Nixon: Wir müssen auch sehen, Henry, dass es schrecklich wichtig '
            'ist, eine Wahl zu gewinnen. Aber können wir eine brauchbare '
            'Außenpolitik haben, wenn Nordvietnam in ein oder zwei Jahren den '
            'Süden schluckt?\n\n'
            'Kissinger: Wenn es dann so aussieht, als liege es an der '
            'Unfähigkeit der Südvietnamesen, ja.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikimedia Commons, Aufnahme mit Abschrift',
          '${_c}Nixon_tape_from_3_August_1972_discussing_the_%22decent_interval%22.mp3'),
    ],
  ),
  VerborgenFall(
    id: 'ton_kuba',
    titel: 'Kennedys Notlüge',
    zeit: '28. Oktober 1962',
    kurz: 'Stunden nach dem Ende der Kuba-Krise belügt der Präsident seinen '
        'Vorgänger.',
    belegt: 'Chruschtschow hatte gerade angekündigt, die Raketen aus Kuba '
        'abzuziehen. Im Gegenzug sollten die amerikanischen Raketen aus der '
        'Türkei verschwinden, doch das blieb geheim. Am Telefon versichert '
        'Kennedy seinem Vorgänger Eisenhower, auf diesen Handel habe man sich '
        'nicht einlassen können. Das war falsch. Das geheime Bandgerät im '
        'Weißen Haus nahm das Gespräch auf.',
    toene: [
      VerborgenTon(
        titel: 'Kennedy ruft Eisenhower an',
        ton: 'https://nsarchive.gwu.edu/sites/default/files/2022-10/6.mp3',
        herkunft: 'John F. Kennedy Library, über das National Security Archive',
        url:
            'https://nsarchive.gwu.edu/document/29367-document-6-white-house-tape-recording-kennedy-telephone-conversation-dwight-d',
        lizenz: 'Aufnahme der US-Regierung',
        text: 'Das Gespräch dauert viereinhalb Minuten, auf Englisch.',
      ),
    ],
    quellen: [
      AktenQuelle('National Security Archive, Dokument 6 (englisch)',
          'https://nsarchive.gwu.edu/document/29367-document-6-white-house-tape-recording-kennedy-telephone-conversation-dwight-d'),
    ],
  ),
  VerborgenFall(
    id: 'ton_johnson',
    titel: 'Der Präsident bestellt Hosen',
    zeit: '9. August 1964',
    kurz: 'Auch das wurde heimlich aufgenommen: Lyndon B. Johnson erklärt dem '
        'Hosenhersteller, wo es zwickt.',
    belegt: 'Johnson ruft Joe Haggar in Dallas an und will sechs Hosen. Die '
        'Taschen sollen tiefer sein, weil ihm Geld und Messer herausfallen. '
        'Der Bund brauche Spielraum, denn sein Gewicht schwanke jeden Monat um '
        'zehn bis fünfzehn Pfund. Und im Schritt sei es so eng, als reite man '
        'auf einem Drahtzaun.',
    toene: [
      VerborgenTon(
        titel: 'Johnson und Haggar am Telefon',
        ton:
            'https://lbj-discoverlbj-live.s3.amazonaws.com/2025-11/187903-aud-tel-wh-04851.mp3',
        herkunft: 'LBJ Presidential Library',
        url: 'https://discoverlbj.org/item/tel-04851',
        lizenz: 'Aufnahme der US-Regierung',
      ),
    ],
    quellen: [
      AktenQuelle('Miller Center, Abschrift (PDF, englisch)',
          'https://millercenter.org/sites/default/files/conversations/WH6408-16-4851%20-%20LBJ%20Orders%20Some%20New%20Haggar%20Pants.pdf'),
    ],
  ),
  VerborgenFall(
    id: 'ton_apollo13',
    titel: 'Apollo 13, der echte Satz',
    zeit: '14. April 1970',
    kurz: 'Im Film klingt er anders als im Funkverkehr.',
    erzaehltTitel: 'Im Film',
    belegtTitel: 'Auf dem Band',
    erzaehlt: 'Houston, wir haben ein Problem.',
    belegt: 'Zuerst meldet sich Jack Swigert: Okay, Houston, wir haben hier '
        'ein Problem gehabt. Die Bodenstation bittet ihn, das zu wiederholen. '
        'Dann sagt Jim Lovell: Houston, wir haben ein Problem gehabt. Auf der '
        'Hauptleitung B ist die Spannung abgefallen. Kurz davor war ein '
        'Sauerstofftank explodiert.',
    toene: [
      VerborgenTon(
        titel: 'Funkverkehr nach der Explosion',
        ton: '$_u/transcoded/6/6f/Apollo13-wehaveaproblem.ogg/'
            'Apollo13-wehaveaproblem.ogg.mp3',
        herkunft: 'NASA, über Wikimedia Commons',
        url: '${_c}Apollo13-wehaveaproblem.ogg',
        lizenz: 'gemeinfrei',
      ),
    ],
    quellen: [
      AktenQuelle('Apollo Flight Journal, Abschrift (englisch)',
          'https://apollojournals.org/afj/ap13fj/08day3-problem.html'),
    ],
  ),
  VerborgenFall(
    id: 'ton_apollo11',
    titel: 'Die Landung mit Alarm',
    zeit: '20. Juli 1969',
    kurz: 'Während der Computer Alarm schlägt, geht der Treibstoff zur Neige.',
    belegt: 'Beim Anflug meldet der Bordrechner die Fehler 1202 und 1201. Die '
        'Bodenstation entscheidet: weiter. Dann ruft Houston, wie viele '
        'Sekunden der Treibstoff noch reicht: 60, dann 30. Nach dem Aufsetzen '
        'meldet Armstrong: Houston, hier ist die Basis der Ruhe. Der Adler ist '
        'gelandet. Charles Duke antwortet, unten seien einige schon fast blau '
        'angelaufen. Jetzt atme man wieder.',
    toene: [
      VerborgenTon(
        titel: 'Die letzten Minuten der Landung',
        ton: '$_u/transcoded/e/e5/Pouso_da_Apollo_11_na_Lua.ogg/'
            'Pouso_da_Apollo_11_na_Lua.ogg.mp3',
        herkunft: 'NASA, über Wikimedia Commons',
        url: '${_c}Pouso_da_Apollo_11_na_Lua.ogg',
        lizenz: 'gemeinfrei',
      ),
    ],
    quellen: [
      AktenQuelle('Apollo Lunar Surface Journal, Abschrift (englisch)',
          'https://apollojournals.org/alsj/a11/a11.landing.html'),
    ],
  ),
];
