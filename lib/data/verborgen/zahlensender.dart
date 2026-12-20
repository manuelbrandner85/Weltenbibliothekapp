// Numbers stations: recordings with author and licence, and the court cases
// in which such messages were evidence.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';
import 'verborgen_modell.dart';

const _u = 'https://upload.wikimedia.org/wikipedia/commons';
const _c = 'https://commons.wikimedia.org/wiki/File:';
const _wiki = AktenQuelle('Wikipedia, Numbers station (englisch)',
    'https://en.wikipedia.org/wiki/Numbers_station');

const zahlensender = <VerborgenFall>[
  VerborgenFall(
    id: 'sender_poacher',
    titel: 'Lincolnshire Poacher und Cherry Ripe',
    zeit: 'Mitte der 1970er bis 2009',
    kurz: 'Ein Volkslied, dann eine Frauenstimme mit Zahlen.',
    erzaehlt: 'Der britische Geheimdienst MI6 habe so seine Agenten im Nahen '
        'Osten und in Asien geführt.',
    belegt: 'Der erste Sender stand in England, später auf Zypern, auf dem '
        'Gelände der britischen Basis Akrotiri. Im Juli 2008 verstummte er. '
        'Der Schwestersender Cherry Ripe wurde auf Guam vermutet, ab '
        'September 2009 in Australien, und endete im Dezember. Offiziell '
        'bestätigt ist der Betreiber nicht.',
    toene: [
      VerborgenTon(
        titel: 'Lincolnshire Poacher, 2007',
        ton: '$_u/transcoded/4/4a/Poacher.ogg/Poacher.ogg.mp3',
        herkunft: 'Oona Räisänen, Wikimedia Commons',
        url: '${_c}Poacher.ogg',
        lizenz: 'gemeinfrei',
        text: 'Erst ein paar Takte des englischen Volkslieds, dann die '
            'Zahlen in Fünfergruppen.',
      ),
      VerborgenTon(
        titel: 'Cherry Ripe',
        ton: '$_u/transcoded/b/bf/Cherry_Ripe_%28number_station%29.ogg/'
            'Cherry_Ripe_%28number_station%29.ogg.mp3',
        herkunft: 'Chrumps, Wikimedia Commons',
        url: '${_c}Cherry_Ripe_(number_station).ogg',
        lizenz: 'CC0',
        text: 'Ein anderes Lied, eine sehr ähnliche Stimme. Die letzte Ziffer '
            'jeder Gruppe klingt höher.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia, Lincolnshire Poacher (englisch)',
          'https://en.wikipedia.org/wiki/Lincolnshire_Poacher_(numbers_station)'),
      AktenQuelle('Wikipedia, Cherry Ripe (englisch)',
          'https://en.wikipedia.org/wiki/Cherry_Ripe_(numbers_station)'),
    ],
  ),
  VerborgenFall(
    id: 'sender_atencion',
    titel: 'Atención, der Sender aus Kuba',
    zeit: '1998 bis heute',
    kurz: 'Der erste Zahlensender, der vor Gericht als Werkzeug von Spionen '
        'genannt wurde.',
    belegt: 'Ana Montes war leitende Analystin bei der DIA, dem Geheimdienst '
        'des Pentagon. Und sie arbeitete für Kuba. Ihre Aufträge kamen '
        'verschlüsselt über Kurzwelle. Das FBI fand '
        'auf ihrem Rechner 150 Fünfergruppen. Genau diese Reihe hatte eine '
        'Frau auf Spanisch am 6. Februar 1999 auf 7887 Kilohertz verlesen, '
        'angekündigt mit dem Wort Atención. Auch im Verfahren gegen die fünf '
        'Kubaner von Miami und gegen das Ehepaar Alvarez ging es um solche '
        'Sendungen.',
    toene: [
      VerborgenTon(
        titel: 'Der kubanische Sender HM01, 2020',
        ton: '$_u/transcoded/7/7d/Estacion_de_n%C3%BAmeros_HM01.ogg/'
            'Estacion_de_n%C3%BAmeros_HM01.ogg.mp3',
        herkunft: 'Rayo v.2.0, Wikimedia Commons',
        url: '${_c}Estacion_de_n%C3%BAmeros_HM01.ogg',
        lizenz: 'CC BY-SA 4.0',
        text: 'Eine spanische Stimme liest Zahlen. Dazwischen rauschen Daten '
            'für einen Rechner.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Aus der eidesstattlichen Erklärung des FBI',
        herkunft: 'FBI, September 2001, amtliches Werk',
        url:
            'https://web.archive.org/web/2002/http://www.fbi.gov/pressrel/pressrel01/092101.pdf',
        satz: 'Seite 7 mit den Zahlengruppen, die man bei Ana Montes fand.',
        seiten: [
          OriginalSeite(
              'https://weltenbibliothek-web.pages.dev/verborgen/akten/montes_7.webp',
              label: 'Seite 7'),
        ],
        erklaerungen: {
          0: 'Absatz 19: Der Text beginnt mit 30107 24624 und läuft über 150 '
              'Gruppen. Dieselben Zahlen hatte das FBI am 6. Februar 1999 im '
              'Radio aufgezeichnet.',
        },
      ),
    ],
    quellen: [
      AktenQuelle('FBI, Ana Montes (englisch)',
          'https://www.fbi.gov/history/famous-cases/ana-montes-cuba-spy'),
      AktenQuelle('Dirk Rijmenants, Kubas Funkverkehr (PDF, englisch)',
          'https://www.ciphermachinesandcryptology.com/papers/cuban_agent_communications.pdf'),
      _wiki,
    ],
  ),
  VerborgenFall(
    id: 'sender_deutsch',
    titel: 'Deutsche Stimmen',
    zeit: '1980er-Jahre bis heute',
    kurz: 'Der Gong aus der DDR und die Frau, die bis in die Gegenwart liest.',
    belegt: 'Der Sender mit dem Gong gehörte zu den Geheimdiensten der DDR. '
        'Auch nach der Wende hörten Funkfreunde deutsche Zahlen. Wie das '
        'funktioniert, zeigte der Prozess gegen Andreas und Heidrun Anschlag. '
        'Das Ehepaar lebte über zwanzig Jahre lang getarnt in Deutschland und '
        'arbeitete für den russischen Geheimdienst. Anweisungen bekamen sie '
        'über einen Kurzwellenempfänger. Das Oberlandesgericht Stuttgart '
        'verurteilte sie am 2. Juli 2013 zu sechseinhalb und fünfeinhalb '
        'Jahren Haft.',
    toene: [
      VerborgenTon(
        titel: 'Der Gong der DDR, um 1988',
        ton: '$_u/transcoded/1/15/Gong_numbers_station.ogg/'
            'Gong_numbers_station.ogg.mp3',
        herkunft: 'Unbekannt, Wikimedia Commons',
        url: '${_c}Gong_numbers_station.ogg',
        lizenz: 'gemeinfrei',
        text: 'Acht Schläge einer alten Uhr, dann Zahlen auf Deutsch.',
      ),
      VerborgenTon(
        titel: 'German Lady, 13. April 2018',
        ton: '$_u/9/91/Zahlensendernumber-station-g06-german-lady-long-'
            'message-13042018-5442-khz-1930-utc.mp3',
        herkunft: 'Sektor sieben Blau, Wikimedia Commons',
        url: '${_c}Zahlensendernumber-station-g06-german-lady-long-message-'
            '13042018-5442-khz-1930-utc.mp3',
        lizenz: 'CC0',
        text: 'Eine Frau liest über 14 Minuten lang deutsche Zahlen, '
            'empfangen auf 5442 Kilohertz.',
      ),
    ],
    quellen: [
      AktenQuelle('Berliner Zeitung zum Urteil, 2.7.2013',
          'https://www.berliner-zeitung.de/article/russische-spionage-in-deutschland-haft-fuer-spionagepaar-aus-russland-54917'),
      _wiki,
    ],
  ),
  VerborgenFall(
    id: 'sender_buzzer',
    titel: 'UVB-76, der Brummer',
    zeit: 'seit den 1970er-Jahren',
    kurz: 'Auf 4625 Kilohertz brummt es Tag und Nacht. Manchmal spricht '
        'jemand.',
    erzaehlt: 'Der Ton halte eine Maschine ruhig, die Atomraketen startet, '
        'sobald er verstummt.',
    belegt: 'Das Brummen kommt aus Russland und ertönt rund 25-mal in der '
        'Minute. Zwischendurch liest eine Männerstimme Rufzeichen, Wörter und '
        'Zahlen vor. Alles spricht für einen Kanal des Militärs. Er ist schon '
        'oft ausgefallen, ohne dass eine Rakete startete.',
    toene: [
      VerborgenTon(
        titel: 'Der Brummer spricht, 24. Januar 2013',
        ton: '$_u/transcoded/0/09/Buzzer_2013_01_24.ogg/'
            'Buzzer_2013_01_24.ogg.mp3',
        herkunft: 'Cqeme, Wikimedia Commons',
        url: '${_c}Buzzer_2013_01_24.ogg',
        lizenz: 'CC0',
        text: 'Das Brummen bricht ab, ein Mann buchstabiert eine Nachricht '
            'auf Russisch.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia, UVB-76 (englisch)',
          'https://en.wikipedia.org/wiki/UVB-76'),
    ],
  ),
  VerborgenFall(
    id: 'sender_neu',
    titel: 'Eine Stimme aus dem Jahr 2026',
    zeit: 'März 2026',
    kurz: 'Zahlensender sind kein Stück Vergangenheit. Dieser spricht '
        'Persisch.',
    belegt: 'Die Aufnahme entstand am 11. März 2026 auf 7842 Kilohertz. Wer '
        'sendet und für wen, ist nicht bekannt. Dass Staaten solche Sender '
        'nutzten, haben das tschechische Innenministerium und die schwedische '
        'Sicherheitspolizei für die Tschechoslowakei bestätigt.',
    toene: [
      VerborgenTon(
        titel: 'Zahlen auf Persisch',
        ton: '$_u/transcoded/1/17/V32_Farsi_numbers_station_recording%2C_'
            '7842_kHz%2C_March_2026.ogg/V32_Farsi_numbers_station_recording'
            '%2C_7842_kHz%2C_March_2026.ogg.mp3',
        herkunft: 'آه, Wikimedia Commons',
        url:
            '${_c}V32_Farsi_numbers_station_recording,_7842_kHz,_March_2026.ogg',
        lizenz: 'CC BY 4.0',
      ),
    ],
    quellen: [_wiki],
  ),
  VerborgenFall(
    id: 'sender_rumaenien',
    titel: 'Die Lerche aus Rumänien',
    zeit: 'vor 1991',
    kurz: 'Eine Panflöte spielt ein Volksstück, dann kommen die Zahlen.',
    belegt: 'Das Erkennungszeichen ist die Ciocârlia, auf Deutsch Lerche, ein '
        'bekanntes rumänisches Volksstück. Danach liest eine Stimme die '
        'Nachricht. Wer mithörte, konnte sie nicht lesen: Solche Zahlen werden '
        'mit einem Schlüssel gebildet, der nur ein einziges Mal benutzt wird. '
        'Richtig angewandt, ist das Verfahren nicht zu knacken.',
    toene: [
      VerborgenTon(
        titel: 'Ciocârlia',
        ton: '$_u/transcoded/a/a1/V01_Cioc%C3%A2rlia_numbers_station_with_'
            'interval_signal_and_message.ogg/V01_Cioc%C3%A2rlia_numbers_'
            'station_with_interval_signal_and_message.ogg.mp3',
        herkunft: 'Mitglied von ENIGMA, Wikimedia Commons',
        url: '${_c}V01_Cioc%C3%A2rlia_numbers_station_with_interval_signal_'
            'and_message.ogg',
        lizenz: 'gemeinfrei',
      ),
    ],
    quellen: [_wiki],
  ),
];

/// All rights reserved, therefore only linked.
const conetProjekt = VerborgenZiel(
    'The Conet Project',
    'Die größte Sammlung von Zahlensendern, auf archive.org zum Anhören.',
    'https://archive.org/details/ird059');
