// The medicine cabinet at home and small habits for the day.

import '../akten/akten_modell.dart';
import 'heilkunde_modell.dart';

const List<ApothekeGruppe> hausapotheke = [
  ApothekeGruppe('Verbandszeug', [
    ApothekeDing(
        'Pflaster in mehreren Größen',
        'Sie schützen kleine Schnitte und Schürfwunden vor Schmutz.',
        'Nimm hautfreundliche Pflaster, wenn jemand in der Familie auf Kleber reagiert.'),
    ApothekeDing(
        'Sterile Kompressen',
        'Mit ihnen deckst du größere Wunden ab oder stillst eine Blutung.',
        'Ist die Packung offen oder beschädigt, gilt die Kompresse nicht mehr als steril.'),
    ApothekeDing(
        'Mullbinden und elastische Binden',
        'Mullbinden halten Kompressen fest, elastische Binden stützen nach einem Umknicken.',
        'Werden Finger oder Zehen kalt, blass oder taub, sitzt der Verband zu fest.'),
    ApothekeDing(
        'Verbandpäckchen und Dreiecktuch',
        'Damit legst du einen Druckverband an oder stützt einen verletzten Arm.',
        'Ein Kurs in Erster Hilfe zeigt dir, wie es geht. Frische ihn alle paar Jahre auf.'),
    ApothekeDing(
        'Wunddesinfektion',
        'Sie verringert Keime in kleinen, verschmutzten Wunden, nachdem du sie mit Wasser gespült hast.',
        'Nicht in Augen oder tiefe Wunden geben. Lass dir in der Apotheke ein mildes Mittel empfehlen, das auch für Kinder passt.'),
    ApothekeDing(
        'Schere, Pinzette und Zeckenkarte',
        'Du brauchst sie für Verbände, Splitter und Zecken.',
        'Reinige sie nach jedem Gebrauch und bewahre sie außer Reichweite von Kindern auf.'),
    ApothekeDing(
        'Einmalhandschuhe und Rettungsdecke',
        'Handschuhe schützen dich und den Verletzten, die Decke hält warm.',
        'Wähle Handschuhe ohne Latex, weil manche Menschen allergisch darauf sind.')
  ]),
  ApothekeGruppe('Geräte und Nummern', [
    ApothekeDing(
        'Fieberthermometer',
        'Es zeigt dir zuverlässig, ob wirklich Fieber da ist.',
        'Bei Babys ist die Messung im Po am genauesten. Alte Thermometer mit Quecksilber gibst du bei der Schadstoffsammlung ab.'),
    ApothekeDing(
        'Kühlkissen',
        'Es lindert Schwellungen nach einem Stoß, einer Verstauchung oder einem Stich.',
        'Wickle es immer in ein Tuch und kühle höchstens fünfzehn Minuten am Stück.'),
    ApothekeDing(
        'Wärmflasche oder Kirschkernkissen',
        'Wärme tut bei verspannten Muskeln und Bauchkrämpfen gut.',
        'Nie mit kochendem Wasser füllen. Prüfe die Temperatur am Unterarm.'),
    ApothekeDing(
        'Notruf 112',
        'Diese Nummer gilt in ganz Europa bei Lebensgefahr, kostenlos und rund um die Uhr.',
        'Sag, wo du bist und was passiert ist, und warte auf Rückfragen. Leg nicht zuerst auf.'),
    ApothekeDing(
        'Ärztlicher Bereitschaftsdienst 116117',
        'Hier bekommst du in Deutschland Hilfe, wenn die Praxis geschlossen hat und es nicht lebensbedrohlich ist.',
        'Der Anruf ist kostenlos. Bei Lebensgefahr wählst du immer die 112.'),
    ApothekeDing(
        'Giftnotruf deines Bundeslandes',
        'Fachleute sagen dir sofort, was zu tun ist, wenn jemand Reiniger, Pflanzen, Pilze oder Medikamente geschluckt hat.',
        'Such die Nummer für dein Bundesland heraus und schreib sie gleich hier und an den Kühlschrank. Löse kein Erbrechen aus.'),
    ApothekeDing(
        'Zettel mit wichtigen Angaben',
        'Er nennt Allergien, Krankheiten, Medikamente, Hausarzt und eine Vertrauensperson.',
        'Aktualisiere ihn, sobald sich etwas ändert, und leg eine Kopie in die Geldbörse.')
  ]),
  ApothekeGruppe('Kräuter und Tees', [
    ApothekeDing(
        'Kamillenblüten',
        'Der Tee wird traditionell bei gereiztem Magen und zum Spülen des Mundes genutzt.',
        'Nicht bei einer Allergie gegen Korbblütler. Kamille gehört nicht ins Auge.'),
    ApothekeDing(
        'Fenchel, Anis und Kümmel',
        'Frisch zerstoßen ergeben die Samen den klassischen Tee bei Blähungen.',
        'Kinder unter vier Jahren, Schwangere und Stillende nur nach Rücksprache.'),
    ApothekeDing(
        'Salbeiblätter',
        'Lauwarmer Aufguss dient zum Gurgeln bei Halsschmerzen.',
        'Nicht über längere Zeit trinken und nicht in Schwangerschaft und Stillzeit.'),
    ApothekeDing('Lindenblüten', 'Sie sind ein milder Tee für Erkältungstage.',
        'Kaufe Arzneitee aus der Apotheke, dann ist die Qualität geprüft.'),
    ApothekeDing(
        'Thymiankraut',
        'Man trinkt es traditionell bei Husten mit festem Schleim.',
        'Thymianöl gehört nicht in die Nähe kleiner Kinder. Der Tee ist milder als das Öl.'),
    ApothekeDing(
        'Melissenblätter',
        'Abends aufgebrüht begleiten sie dich in einen ruhigen Feierabend.',
        'Melisse verliert schnell ihren Duft. Kaufe kleine Mengen und lagere sie dunkel.')
  ]),
  ApothekeGruppe('Salben und Wickel', [
    ApothekeDing(
        'Ringelblumensalbe',
        'Sie pflegt raue, trockene und frisch verheilte Haut.',
        'Nicht auf offene Wunden und nicht bei Korbblütler-Allergie.'),
    ApothekeDing(
        'Arnikasalbe',
        'Sportler nehmen sie traditionell bei Prellungen und Muskelkater.',
        'Nur äußerlich und auf heiler Haut. Arnika ist giftig, wenn man sie einnimmt.'),
    ApothekeDing(
        'Fettcreme ohne Duftstoffe',
        'Sie schützt Hände und Gesicht bei Kälte und trockener Luft.',
        'Nimm sie mit sauberen Fingern oder einem Spatel aus dem Tiegel.'),
    ApothekeDing(
        'Tücher für Wickel',
        'Du brauchst ein dünnes Baumwolltuch innen und ein trockenes Tuch oder Wolle außen.',
        'Wickel werden nie mit Plastik abgedeckt. Wasche die Tücher nach jedem Gebrauch heiß.'),
    ApothekeDing(
        'Aloe-vera-Gel',
        'Es kühlt leicht gerötete Haut nach der Sonne.',
        'Nicht auf Blasen und offene Stellen auftragen und vorher an einer kleinen Stelle testen.'),
    ApothekeDing(
        'Warnung vor Menthol und Kampfer',
        'Erkältungssalben und Öle damit befreien bei Erwachsenen das Gefühl einer verstopften Nase.',
        'Bei Säuglingen und Kleinkindern können sie einen Atemstillstand auslösen. Halte sie von ihnen fern, auch als Dampf oder Duft.')
  ]),
  ApothekeGruppe('Medikamente im Haus', [
    ApothekeDing(
        'Deine ärztlich verordneten Mittel',
        'Sie haben immer Vorrang vor Hausmitteln und sollten für mindestens eine Woche im Haus sein.',
        'Setze nie etwas eigenmächtig ab, auch wenn es dir besser geht.'),
    ApothekeDing(
        'Mittel gegen Schmerzen und Fieber',
        'Sie helfen, wenn Ruhe und Hausmittel nicht ausreichen.',
        'Lass dir in der Apotheke sagen, welches zu dir passt. Kinder brauchen eigene Mittel nach Gewicht und bekommen bei Fieber keine Acetylsalicylsäure.'),
    ApothekeDing(
        'Trinklösung bei Durchfall',
        'Die fertige Mischung ersetzt Wasser, Salz und Zucker im richtigen Verhältnis.',
        'Genau nach Anleitung anrühren. Säuglinge mit Durchfall müssen trotzdem zum Arzt.'),
    ApothekeDing(
        'Mittel gegen Allergien',
        'Sie können bei Juckreiz, Heuschnupfen oder nach einem Insektenstich sinnvoll sein.',
        'Viele machen müde. Wer schon einmal eine schwere Reaktion hatte, braucht ein Notfallset vom Arzt.'),
    ApothekeDing(
        'Liste aller Mittel',
        'Damit können Arzt und Apotheke prüfen, ob sich alles miteinander verträgt.',
        'Schreib auch Pflanzenmittel und Vitamine auf. Johanniskraut stört zum Beispiel die Wirkung der Pille und vieler anderer Medikamente.')
  ]),
];

const apothekeRegeln = [
  'Bewahre die Hausapotheke trocken, kühl und dunkel auf, also lieber im Schlafzimmer oder Flur als im Bad oder in der Küche.',
  'Schließ Medikamente so ein, dass Kinder nicht herankommen, und lass sie immer in der Packung mit dem Beipackzettel.',
  'Sieh zweimal im Jahr alles durch und sortiere aus, was abgelaufen, verfärbt oder verklumpt ist.',
  'Schreib auf Tropfen, Säfte und Salben das Datum des Öffnens, denn viele halten danach nur wenige Wochen oder Monate.',
  'Getrocknete Kräuter gehören in dunkle, gut schließende Gefäße mit Namen und Datum und werden nach etwa einem Jahr ersetzt.'
];

const List<Gewohnheit> gewohnheiten = [
  Gewohnheit(
      'Morgen',
      'Licht hereinlassen',
      'Zieh gleich nach dem Aufstehen die Vorhänge auf und stell dich ans offene Fenster. Helles Morgenlicht stellt deine innere Uhr. Schau dabei nie direkt in die Sonne.',
      5),
  Gewohnheit(
      'Morgen',
      'Ein Glas Wasser',
      'Trinke nach der Nacht langsam ein Glas Wasser, gern lauwarm. Dein Körper hat im Schlaf Flüssigkeit verloren. Wer nur wenig trinken darf, rechnet das Glas mit ein.',
      2),
  Gewohnheit(
      'Morgen',
      'Strecken im Bett',
      'Räkle dich wie eine Katze, bevor du aufstehst. Streck Arme und Beine lang und kreise die Füße. Setz dich erst auf die Bettkante, damit dir nicht schwindlig wird.',
      3),
  Gewohnheit(
      'Morgen',
      'Kaltes Wasser ins Gesicht',
      'Streiche mit nassen, kühlen Händen dreimal über Stirn, Wangen und Kinn und tupfe dich ab. Das macht wach. Bei Nervenschmerzen im Gesicht oder empfindlichen Augen lass es weg.',
      2),
  Gewohnheit(
      'Morgen',
      'Taulaufen',
      'Geh von Frühling bis Herbst kurz barfuß durchs feuchte Gras und zieh danach warme Socken an. Nicht mit kalten Füßen, Wunden, Blasenentzündung oder Gefühlsstörungen, etwa bei Diabetes.',
      3),
  Gewohnheit(
      'Morgen',
      'Frühstück ohne Telefon',
      'Setz dich hin und iss die erste Mahlzeit in Ruhe. Lass Nachrichten noch eine Viertelstunde warten. Koste bewusst die ersten drei Bissen und schau aus dem Fenster.',
      15),
  Gewohnheit(
      'Mittag',
      'Kurzer Gang nach dem Essen',
      'Geh nach dem Mittagessen gemütlich um den Block. Das bringt die Verdauung in Schwung und hilft dem Blutzucker. Du musst dabei nicht schwitzen, ein ruhiger Schritt genügt.',
      10),
  Gewohnheit(
      'Mittag',
      'Tageslicht tanken',
      'Verbringe einen Teil deiner Pause draußen, auch wenn es bewölkt ist. Im Sommer such mittags den Schatten und schütze Kopf und Haut vor der starken Sonne.',
      15),
  Gewohnheit(
      'Mittag',
      'Kurze Ruhe',
      'Leg dich hin oder lehn dich zurück und schließ die Augen. Stell dir einen Wecker auf zwanzig Minuten. Wer nachts schlecht schläft, ruht lieber nur und schläft nicht ein.',
      20),
  Gewohnheit(
      'Mittag',
      'Kühles Armbad',
      'Tauche beide Arme bis über die Ellenbogen etwa zwanzig Sekunden in kühles Wasser und schwing sie trocken. Nicht bei Herzkrankheit, Asthma oder wenn dir kalt ist.',
      3),
  Gewohnheit(
      'Mittag',
      'Etwas Grünes auf den Teller',
      'Gib zu deinem Mittagessen eine Handvoll Salat, Gemüse oder frische Kräuter. Petersilie oder Schnittlauch vom Fensterbrett zählen auch. So kommt jeden Tag Farbe dazu.',
      5),
  Gewohnheit(
      'Mittag',
      'Blick in die Ferne',
      'Schau nach jeder Stunde am Bildschirm eine Weile aus dem Fenster auf den fernsten Punkt, den du siehst. Blinzle dabei oft. Müde Augen können sich so entspannen.',
      1),
  Gewohnheit(
      'Nachmittag',
      'Teepause',
      'Brühe dir einen milden Kräutertee auf und setz dich damit hin. Spüre die warme Tasse in den Händen und trinke langsam. Ab jetzt ist Kaffee für viele Schläfer zu spät.',
      10),
  Gewohnheit(
      'Nachmittag',
      'Schultern lösen',
      'Zieh beide Schultern hoch zu den Ohren, halte kurz und lass sie fallen. Kreise sie danach zehnmal nach hinten. Mach alles langsam und nur so weit, wie es nicht wehtut.',
      3),
  Gewohnheit(
      'Nachmittag',
      'Zügig gehen',
      'Geh so schnell, dass du noch reden, aber nicht mehr singen kannst. Nimm Treppen statt Aufzug. Nach einer Krankheit oder bei Herzproblemen fang klein an und frag vorher deinen Arzt.',
      30),
  Gewohnheit(
      'Nachmittag',
      'Auf einem Bein stehen',
      'Stell dich neben einen Tisch und hebe einen Fuß an. Halte dich zuerst fest, später nur noch mit einem Finger. Wechsle nach zwanzig Sekunden. So übst du dein Gleichgewicht.',
      3),
  Gewohnheit(
      'Nachmittag',
      'Hände in die Erde',
      'Gieße Pflanzen, topfe Kräuter um oder jäte ein kleines Beet. Das beruhigt und bewegt. Trage Handschuhe, wenn du kleine Wunden hast, und halte deinen Schutz gegen Tetanus aktuell.',
      15),
  Gewohnheit(
      'Nachmittag',
      'Einen Baum besuchen',
      'Such dir einen Baum in der Nähe und besuche ihn regelmäßig. Schau, was sich an Rinde, Knospen und Blättern verändert. Nach einem Ausflug ins Grüne such dich nach Zecken ab.',
      10),
  Gewohnheit(
      'Abend',
      'Leicht und früh essen',
      'Iss abends eine kleinere, warme Mahlzeit, am besten drei Stunden vor dem Schlafen. Suppe oder gedünstetes Gemüse liegen nicht schwer im Magen. So schläfst du oft ruhiger.',
      25),
  Gewohnheit(
      'Abend',
      'Wassertreten',
      'Stapfe in der Wanne eine halbe Minute wie ein Storch durch wadentiefes, kaltes Wasser. Nur mit warmen Füßen und rutschfester Matte, nicht bei Durchblutungsstörungen, Blasenentzündung oder während der Regel.',
      3),
  Gewohnheit(
      'Abend',
      'Licht dimmen',
      'Schalte eine Stunde vor dem Schlafen helle Lampen und Bildschirme aus. Eine kleine, warme Leuchte reicht. Bei Kerzen bleib immer im Raum und lösche sie, bevor du müde wirst.',
      5),
  Gewohnheit(
      'Abend',
      'Warmes Fußbad',
      'Bade die Füße in angenehm warmem Wasser und zieh danach dicke Socken an. Nicht bei Venenentzündung oder offenen Stellen. Bei Diabetes miss die Temperatur mit einem Thermometer.',
      15),
  Gewohnheit(
      'Abend',
      'Drei gute Dinge',
      'Schreib drei Dinge auf, die heute schön waren, auch ganz kleine. Notiere daneben, was morgen ansteht. Dann klappst du das Heft zu und musst nachts nicht daran denken.',
      5),
  Gewohnheit(
      'Abend',
      'Lüften und schlafen',
      'Öffne das Fenster für einige Minuten weit und geh möglichst immer zur gleichen Zeit ins Bett. Ein kühles, dunkles und leises Zimmer macht das Einschlafen leichter.',
      10),
];

const apothekeBild = AktenBild(
    datei: 'heilkunde/b_apotheke.webp',
    breite: 960,
    hoehe: 723,
    text: 'Inhalt eines kleinen Verbandkastens',
    herkunft: 'Gpkp, CC BY-SA 4.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Hero_Splendor_Plus_first_aid_kit_(2013).jpg');
const tagesplanBild = AktenBild(
    datei: 'heilkunde/b_tagesplan.webp',
    breite: 960,
    hoehe: 720,
    text: 'Wassertretbecken nach Kneipp in Deggendorf',
    herkunft: 'APneunzehn74, CC BY-SA 4.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Kneipp_Anlage_Geiersberg_Deggendorf.jpg');
const studienBild = AktenBild(
    datei: 'heilkunde/b_studien.webp',
    breite: 800,
    hoehe: 1200,
    text: 'Mikroskop von Carl Zeiss aus Jena, 1914',
    herkunft: 'Chad Anderson, CC BY-SA 2.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Binocular_compound_microscope,_Carl_Zeiss_Jena,_1914_(6779276516).jpg');
const heilmethodenBild = AktenBild(
    datei: 'energie/heilmethoden/kopf.webp',
    breite: 1080,
    hoehe: 720,
    text: 'Alte Akten und ein Messgerät auf einem Holztisch',
    herkunft: 'Nachgestellte Szene',
    url: '');
