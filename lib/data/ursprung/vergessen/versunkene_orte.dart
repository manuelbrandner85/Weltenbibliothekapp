// Versunkene Orte: facts for the places on the coast maps.

import 'fund.dart';
import 'fund_bilder.dart';

final List<Fund> versunkeneOrte = [
  Fund(
    id: 'doggerland',
    titel: 'Doggerland',
    zeit: 'Nordsee, unter Wasser seit rund 8000 Jahren',
    kurz: 'Zwischen England und Dänemark lag ein Land mit Flüssen, Wald '
        'und Menschen.',
    bilder: const [fbDoggerlandFunde, fbDoggerlandMammut],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          '1931 zog ein Fischer vor Norfolk einen Torfklumpen herauf. '
              'Darin steckte eine Harpunenspitze aus Geweih, 21 Zentimeter '
              'lang. Forscher aus Birmingham zeichneten später aus Messdaten '
              'der Ölfirmen Flüsse und Hügel von 23.000 Quadratkilometern '
              'nach. Um 6500 v. Chr. war Großbritannien vom Festland '
              'getrennt.'),
      FundAbschnitt(
          'Wie es endete',
          'Das Meer stieg langsam. Um 6200 v. Chr. rutschte vor Norwegen '
              'ein riesiges Stück Meeresboden ab, die Storegga-Rutschung. Die '
              'Flutwelle traf wohl nur noch flache Inseln.'),
      FundAbschnitt(
          'Was erzählt wird',
          'Doggerland wird gern das Atlantis der Nordsee genannt. Eine '
              'Hochkultur war es nicht. Hier lebten Jäger und Sammler.'),
    ],
    originale: [
      archivWerk('submergedforests00reid', 'Reid: Submerged Forests, 1913',
          'Der Erste, der das versunkene Land beschrieb.'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: Doggerland', 'https://en.wikipedia.org/wiki/Doggerland'),
    ],
  ),
  Fund(
    id: 'atlit',
    titel: 'Atlit Yam',
    zeit: 'Israel, um 6900 bis 6300 v. Chr.',
    kurz: 'Ein Dorf aus der Steinzeit, zehn Meter unter dem Meer, mit '
        'einem eigenen Steinkreis.',
    bilder: const [fbAtlitKreis, fbAtlitGrab],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Taucher fanden Häuser, einen gemauerten Brunnen von 5,5 Metern '
              'Tiefe und sieben Steine von je 600 Kilogramm im Halbkreis. In '
              'zwei Skeletten, einer Frau und einem Kind, steckten die '
              'ältesten bekannten Spuren von Tuberkulose.'),
      FundAbschnitt(
          'Was umstritten ist',
          'Italienische Forscher erklären das Ende mit einer Flutwelle '
              'vom Ätna. Andere widersprechen: Der Brunnen wurde nach und '
              'nach salzig, das passt zu langsam steigendem Wasser.'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: Atlit Yam', 'https://en.wikipedia.org/wiki/Atlit_Yam'),
    ],
  ),
  Fund(
    id: 'pavlopetri',
    titel: 'Pavlopetri',
    zeit: 'Griechenland, 3500 bis 1000 v. Chr.',
    kurz: 'Die älteste versunkene Stadt, deren Plan man noch lesen kann.',
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Drei bis vier Meter unter Wasser liegen Straßen, Häuser und '
              'Gräber fast vollständig. Nicholas Flemming entdeckte sie 1967, '
              'ein Jahr später wurde sie vermessen. Bewohnt war der Ort schon '
              'vor 5500 Jahren.'),
      FundAbschnitt(
          'Wie es endete',
          'Hier sank vor allem das Land, vermutlich bei mehreren Erdbeben '
              'um 1000 v. Chr. Der Regler zeigt nur das Meer und kann das '
              'nicht abbilden.'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: Pavlopetri', 'https://en.wikipedia.org/wiki/Pavlopetri'),
    ],
  ),
  Fund(
    id: 'heraklion',
    titel: 'Herakleion',
    zeit: 'Ägypten, versunken um 101 v. Chr.',
    kurz: 'Man kannte die Stadt nur aus Büchern. Dann fand ein Taucher '
        'ihren Namen auf einem Stein.',
    bilder: const [fbHeraklionNektanebos, fbHeraklionStele],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Herodot erwähnt den Hafen. Im Jahr 2000 fand ihn das Team von '
              'Franck Goddio sieben Kilometer vor der Küste. Eine Stele von '
              'Nektanebo I. beweist, dass Thonis und Herakleion derselbe Ort '
              'sind. Rund 70 Schiffe liegen dort. Ausgegraben sind etwa fünf '
              'Prozent.'),
      FundAbschnitt(
          'Wie es endete',
          'Die Stadt stand auf nassem Lehm. Der Boden verflüssigte sich, '
              'die Tempel sanken ein. Mit dem steigenden Meer hat das wenig '
              'zu tun.'),
    ],
    originale: [
      archivWerk(
          'geographyofstrab01strauoft',
          'Strabon: Geographie',
          'Der griechische Reisende beschrieb die Gegend kurz nach ihrem '
              'Ende.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Heracleion',
          'https://en.wikipedia.org/wiki/Thonis-Heracleion'),
    ],
  ),
  Fund(
    id: 'dwarka',
    titel: 'Dwarka',
    zeit: 'Indien',
    kurz: 'Die goldene Stadt Krishnas soll im Meer liegen. Gefunden '
        'wurden Anker und eine Mole.',
    bilder: const [fbDwarka1830],
    abschnitte: const [
      FundAbschnitt(
          'Was erzählt wird',
          'Im Epos Mahabharata versinkt Dwarka, nachdem Krishna die Erde '
              'verlassen hat.'),
      FundAbschnitt(
          'Was belegt ist',
          'Vor der heutigen Stadt liegen Steinblöcke, eine Mole und viele '
              'dreieckige Anker mit drei Löchern. Sie gehören zu einem Hafen '
              'aus dem Mittelalter und der Zeit davor. Auf der Insel Bet '
              'Dwarka lebten schon um 1500 v. Chr. Menschen.'),
      FundAbschnitt(
          'Was umstritten ist',
          'Im Golf von Khambhat holte man 2001 ein Stück Holz herauf, '
              'rund 9500 Jahre alt. Manche sahen darin den Beweis für eine '
              'uralte Stadt. Fachleute lehnen das ab: Es wurde vom Grund '
              'gebaggert, niemand weiß, wo es ursprünglich lag.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Dwarka', 'https://en.wikipedia.org/wiki/Dwarka'),
      FundQuelle('Wikipedia: Marine archaeology in the Gulf of Khambhat',
          'https://en.wikipedia.org/wiki/Marine_archaeology_in_the_Gulf_of_Khambhat'),
    ],
  ),
  Fund(
    id: 'yonaguni',
    titel: 'Yonaguni',
    zeit: 'Japan',
    kurz: 'Stufen und Terrassen unter Wasser. Stadt oder Sandstein?',
    bilder: const [fbYonaguni],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Der Taucher Kihachiro Aratake fand die Formation 1986. Sie '
              'besteht aus Sandstein, der vor rund 20 Millionen Jahren '
              'entstand.'),
    ],
    deutungen: const [
      FundDeutung(
          'Von Menschen gebaut',
          'Der Geologe Masaaki Kimura sieht Straßen, Treppen und '
              'Gesichter. Sein Argument sind die vielen rechten Winkel auf '
              'engem Raum und dass kaum lose Blöcke daliegen.',
          'Werkzeugspuren oder Funde, die alle anerkennen, gibt es nicht. '
              'Die japanischen Behörden führen den Ort nicht als '
              'Kulturdenkmal.',
          'Minderheit'),
      FundDeutung(
          'Natürlicher Fels',
          'Dieser Sandstein bricht in geraden Lagen und rechten Winkeln. '
              'An Land, bei Sanninudai, sieht man dieselben Stufen. Das haben '
              'die Geologen Robert Schoch und Wolf Wichmann vor Ort geprüft.',
          'Für Kimura liegen die geraden Formen zu dicht beieinander, um '
              'Zufall zu sein.',
          'Meinung der meisten Fachleute'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Yonaguni Monument',
          'https://en.wikipedia.org/wiki/Yonaguni_Monument'),
    ],
  ),
  Fund(
    id: 'portroyal',
    titel: 'Port Royal',
    zeit: 'Jamaika, 7. Juni 1692',
    kurz: 'Die Stadt der Piraten versank in wenigen Minuten. Eine Uhr '
        'blieb um 11:43 stehen.',
    bilder: const [fbPortroyalKarte, fbPortroyalHaus, fbPortroyalLuft],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Port Royal hatte rund 6500 Einwohner und 2000 Häuser auf losem '
              'Sand. Beim Erdbeben wurde der Sand flüssig, nur ein Drittel '
              'der Stadt blieb über Wasser. 1000 bis 3000 Menschen starben. '
              'In den 1960er Jahren fand man am Grund eine Taschenuhr, ihre '
              'Zeiger standen auf 11:43 Uhr.'),
      FundAbschnitt(
          'Was erzählt wird',
          'Viele Prediger nannten das Beben eine Strafe für die Sünden '
              'der Seeräuber.'),
    ],
    originale: [
      archivWerk('fullaccountoflat00unse', 'Bericht über das Erdbeben, 1692',
          'Gedruckt in London, kurz nachdem die Nachricht ankam.'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: Port Royal', 'https://en.wikipedia.org/wiki/Port_Royal'),
    ],
  ),
];
