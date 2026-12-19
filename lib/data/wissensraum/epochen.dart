// The ages of mankind, shared by the living history book (item 33) and the
// archive of mankind (item 34) of Weltenbibliothek 7.0.
//
// Every age has stations with real dates. The oldest ages have no stations
// of their own: their stations are the entries of the existing timeline of
// the world Ursprung (lib/data/ursprung/zeitleiste.dart), which the book
// shows and links instead of repeating them. Each station names a German
// Wikipedia article whose title picture is shown as the original picture
// with its credit.

class Station {
  const Station({
    required this.jahr,
    required this.wann,
    required this.titel,
    required this.text,
    required this.artikel,
  });

  /// For sorting; negative before Christ.
  final int jahr;
  final String wann;
  final String titel;
  final String text;

  /// German Wikipedia article (title picture and further reading).
  final String artikel;
}

class Epoche {
  const Epoche({
    required this.id,
    required this.titel,
    required this.zeitraum,
    required this.von,
    required this.bis,
    required this.einleitung,
    required this.bilderSuche,
    required this.archivSuche,
    required this.buecherSuche,
    required this.foto,
    this.stationen = const [],
  });

  final String id;
  final String titel;
  final String zeitraum;

  /// Years, negative before Christ; [von] inclusive, [bis] exclusive.
  final double von;
  final double bis;
  final String einleitung;

  /// English search for public-domain pictures on Wikimedia Commons.
  final String bilderSuche;

  /// Search on the Internet Archive (texts of the time or about it).
  final String archivSuche;

  /// Search on Project Gutenberg.
  final String buecherSuche;

  /// Photo of the app for the chapter.
  final String foto;
  final List<Station> stationen;

  bool enthaelt(double jahr) => jahr >= von && jahr < bis;
}

const epochen = <Epoche>[
  Epoche(
    id: 'anfaenge',
    titel: 'Die Anfänge',
    zeitraum: 'vor 13,8 Milliarden Jahren bis 10.000 v. Chr.',
    von: -14000000000,
    bis: -10000,
    einleitung: 'Vom Urknall über die ersten Lebewesen bis zu den Jägern '
        'und Sammlern der Eiszeit. Aus dieser Zeit gibt es keine Schrift, '
        'nur Funde: Knochen, Werkzeuge, Höhlenbilder.',
    bilderSuche: 'cave painting',
    archivSuche: 'prehistoric man',
    buecherSuche: 'prehistoric times',
    foto: 'assets/images/tools/ursprung_zeitleiste.webp',
  ),
  Epoche(
    id: 'jungsteinzeit',
    titel: 'Die ersten Dörfer',
    zeitraum: '10.000 bis 3300 v. Chr.',
    von: -10000,
    bis: -3300,
    einleitung: 'Nach der Eiszeit werden Menschen sesshaft. Sie bauen '
        'Tempel wie Göbekli Tepe, säen Getreide, halten Tiere und errichten '
        'die ersten großen Steinbauten.',
    bilderSuche: 'neolithic',
    archivSuche: 'neolithic',
    buecherSuche: 'stone age',
    foto: 'assets/images/tools/ursprung_zeitleiste.webp',
  ),
  Epoche(
    id: 'hochkulturen',
    titel: 'Die ersten Hochkulturen',
    zeitraum: '3300 bis 800 v. Chr.',
    von: -3300,
    bis: -800,
    einleitung: 'In Mesopotamien, Ägypten, am Indus und in China entstehen '
        'Städte, Schrift, Gesetze und Reiche. Von hier stammen die ältesten '
        'Texte der Menschheit.',
    bilderSuche: 'ancient Egypt papyrus',
    archivSuche: 'ancient Egypt Babylon',
    buecherSuche: 'Babylonian',
    foto: 'assets/images/tools/ursprung_zeitleiste.webp',
  ),
  Epoche(
    id: 'antike',
    titel: 'Die Antike',
    zeitraum: '800 v. Chr. bis um 500 n. Chr.',
    von: -800,
    bis: 500,
    einleitung: 'Griechenland und Rom prägen Denken, Politik und Recht '
        'Europas, zur selben Zeit eint sich China. Philosophen fragen zum '
        'ersten Mal ohne Götter nach den Gründen der Welt.',
    bilderSuche: 'ancient Greek vase painting',
    archivSuche: 'ancient Rome history',
    buecherSuche: 'Plutarch',
    foto: 'assets/images/tools/materie_freie_kultur.webp',
    stationen: [
      Station(
        jahr: -776,
        wann: '776 v. Chr.',
        titel: 'Die ersten Olympischen Spiele',
        text: 'In Olympia beginnt die Liste der Sieger. Die Griechen zählen '
            'ihre Jahre später in Olympiaden, also in Abschnitten von vier '
            'Jahren zwischen den Spielen.',
        artikel: 'Olympische Spiele der Antike',
      ),
      Station(
        jahr: -508,
        wann: '508/507 v. Chr.',
        titel: 'Athen wird eine Demokratie',
        text: 'Kleisthenes ordnet die Bürgerschaft neu. Die Volksversammlung '
            'entscheidet nun über die Stadt. Frauen, Fremde und Sklaven '
            'durften allerdings nicht mitbestimmen.',
        artikel: 'Attische Demokratie',
      ),
      Station(
        jahr: -399,
        wann: '399 v. Chr.',
        titel: 'Der Tod des Sokrates',
        text: 'Ein Gericht in Athen verurteilt den Philosophen zum Tod durch '
            'Schierling. Wir kennen sein Denken fast nur aus den Schriften '
            'seines Schülers Platon.',
        artikel: 'Sokrates',
      ),
      Station(
        jahr: -334,
        wann: '334 bis 323 v. Chr.',
        titel: 'Der Alexanderzug',
        text: 'Alexander der Große zieht von Makedonien bis an den Indus. '
            'Griechische Sprache und Kultur verbreiten sich danach im ganzen '
            'östlichen Mittelmeer.',
        artikel: 'Alexanderzug',
      ),
      Station(
        jahr: -221,
        wann: '221 v. Chr.',
        titel: 'China wird geeint',
        text: 'Qin Shihuangdi besiegt die letzten rivalisierenden Staaten und '
            'nennt sich erster Kaiser. Schrift, Maße und Münzen werden im '
            'ganzen Reich vereinheitlicht.',
        artikel: 'Qin Shihuangdi',
      ),
      Station(
        jahr: -44,
        wann: '15. März 44 v. Chr.',
        titel: 'Caesar wird ermordet',
        text: 'Senatoren erstechen Gaius Iulius Caesar in Rom. Statt die '
            'Republik zu retten, folgt ein Bürgerkrieg, an dessen Ende '
            'Augustus der erste Kaiser wird.',
        artikel: 'Gaius Iulius Caesar',
      ),
      Station(
        jahr: 79,
        wann: '79 n. Chr.',
        titel: 'Der Vesuv begräbt Pompeji',
        text: 'Ein Ausbruch des Vesuvs verschüttet Pompeji und Herculaneum. '
            'Unter der Asche blieb eine römische Stadt fast unverändert '
            'erhalten. Ausgrabungen laufen seit 1748.',
        artikel: 'Pompeji',
      ),
      Station(
        jahr: 476,
        wann: '476 n. Chr.',
        titel: 'Das Ende Westroms',
        text: 'Der germanische Heerführer Odoaker setzt den jungen Kaiser '
            'Romulus Augustulus ab. Das oströmische Reich besteht noch fast '
            'tausend Jahre weiter.',
        artikel: 'Romulus Augustulus',
      ),
    ],
  ),
  Epoche(
    id: 'mittelalter',
    titel: 'Das Mittelalter',
    zeitraum: 'um 500 bis 1450',
    von: 500,
    bis: 1450,
    einleitung: 'Kaiser, Päpste und Kalifen ringen um Macht. Klöster '
        'bewahren alte Bücher, in Bagdad und Córdoba blühen Wissenschaft '
        'und Medizin. Am Ende stirbt ein Drittel Europas an der Pest.',
    bilderSuche: 'illuminated manuscript',
    archivSuche: 'medieval manuscript',
    buecherSuche: 'middle ages',
    foto: 'assets/images/tools/vorhang_lernen.webp',
    stationen: [
      Station(
        jahr: 622,
        wann: '622',
        titel: 'Die Hidschra',
        text: 'Mohammed zieht mit seinen Anhängern von Mekka nach Medina. Mit '
            'diesem Jahr beginnt die islamische Zeitrechnung. Im Bild die '
            'Prophetenmoschee in Medina.',
        artikel: 'Prophetenmoschee',
      ),
      Station(
        jahr: 800,
        wann: '25. Dezember 800',
        titel: 'Karl der Große wird Kaiser',
        text: 'Papst Leo III. krönt den Frankenkönig in Rom zum Kaiser. Sein '
            'Reich umfasst große Teile des heutigen Frankreich, Deutschland '
            'und Italien.',
        artikel: 'Karl der Große',
      ),
      Station(
        jahr: 1054,
        wann: '1054',
        titel: 'Die Kirche spaltet sich',
        text: 'Gesandte des Papstes und der Patriarch von Konstantinopel '
            'belegen sich gegenseitig mit dem Bann. Daraus wird die bis heute '
            'bestehende Trennung von katholischer und orthodoxer Kirche.',
        artikel: 'Morgenländisches Schisma',
      ),
      Station(
        jahr: 1096,
        wann: '1096 bis 1099',
        titel: 'Der Erste Kreuzzug',
        text: 'Ritterheere aus Europa ziehen nach Jerusalem und erobern die '
            'Stadt 1099 mit einem Blutbad. Es folgen zwei Jahrhunderte '
            'Kriege um das Heilige Land.',
        artikel: 'Belagerung von Jerusalem (1099)',
      ),
      Station(
        jahr: 1215,
        wann: '15. Juni 1215',
        titel: 'Die Magna Carta',
        text: 'Englische Barone zwingen König Johann, ihre Rechte schriftlich '
            'anzuerkennen. Das Dokument gilt als frühe Wurzel der Idee, dass '
            'auch ein König dem Recht unterliegt.',
        artikel: 'Magna Carta',
      ),
      Station(
        jahr: 1347,
        wann: '1347 bis 1351',
        titel: 'Der Schwarze Tod',
        text: 'Die Pest kommt über Handelsschiffe nach Europa. In wenigen '
            'Jahren stirbt etwa ein Drittel der Bevölkerung. Der Erreger ist '
            'das Bakterium Yersinia pestis.',
        artikel: 'Schwarzer Tod',
      ),
    ],
  ),
  Epoche(
    id: 'renaissance',
    titel: 'Renaissance und Entdeckungen',
    zeitraum: '1450 bis 1650',
    von: 1450,
    bis: 1650,
    einleitung: 'Der Buchdruck macht Wissen billig. Künstler und Gelehrte '
        'entdecken die Antike neu, Seefahrer erreichen fremde Kontinente, '
        'und die Reformation teilt die Kirche des Westens.',
    bilderSuche: 'renaissance painting',
    archivSuche: 'renaissance',
    buecherSuche: 'renaissance',
    foto: 'assets/images/tools/materie_freie_kultur.webp',
    stationen: [
      Station(
        jahr: 1454,
        wann: 'um 1454',
        titel: 'Die Gutenberg-Bibel',
        text: 'Johannes Gutenberg druckt in Mainz mit beweglichen Lettern '
            'aus Metall. Seine Bibel ist das erste große gedruckte Buch '
            'Europas, rund 49 Exemplare sind erhalten.',
        artikel: 'Gutenberg-Bibel',
      ),
      Station(
        jahr: 1492,
        wann: '12. Oktober 1492',
        titel: 'Kolumbus erreicht Amerika',
        text: 'Christoph Kolumbus landet auf einer Insel der Bahamas und '
            'glaubt, in Asien zu sein. Für die Menschen in Amerika beginnt '
            'eine Zeit der Eroberung und der Seuchen.',
        artikel: 'Christoph Kolumbus',
      ),
      Station(
        jahr: 1503,
        wann: 'ab 1503',
        titel: 'Leonardo malt die Mona Lisa',
        text: 'Leonardo da Vinci arbeitet über Jahre an dem Bildnis. Heute '
            'hängt es im Louvre in Paris und ist eines der bekanntesten '
            'Gemälde der Welt.',
        artikel: 'Mona Lisa',
      ),
      Station(
        jahr: 1517,
        wann: '31. Oktober 1517',
        titel: 'Luthers 95 Thesen',
        text: 'Martin Luther kritisiert den Ablasshandel. Durch den Buchdruck '
            'verbreiten sich seine Thesen in wenigen Wochen, daraus wird die '
            'Reformation.',
        artikel: '95 Thesen',
      ),
      Station(
        jahr: 1543,
        wann: '1543',
        titel: 'Die Sonne rückt in die Mitte',
        text: 'Nikolaus Kopernikus veröffentlicht sein Werk über die Umläufe '
            'der Himmelskörper: Die Erde kreist um die Sonne, nicht '
            'umgekehrt.',
        artikel: 'Nikolaus Kopernikus',
      ),
      Station(
        jahr: 1618,
        wann: '1618 bis 1648',
        titel: 'Der Dreißigjährige Krieg',
        text: 'Ein Glaubensstreit wird zum europäischen Krieg auf deutschem '
            'Boden. Ganze Landstriche verlieren einen großen Teil ihrer '
            'Bewohner. Der Westfälische Friede beendet ihn.',
        artikel: 'Dreißigjähriger Krieg',
      ),
    ],
  ),
  Epoche(
    id: 'aufklaerung',
    titel: 'Aufklärung und Revolutionen',
    zeitraum: '1650 bis 1850',
    von: 1650,
    bis: 1850,
    einleitung: 'Vernunft statt Tradition: Forscher messen die Natur, '
        'Philosophen fordern Freiheit und Gleichheit, Völker stürzen '
        'Könige. Viele Grundrechte von heute stammen aus dieser Zeit.',
    bilderSuche: 'eighteenth century engraving',
    archivSuche: 'enlightenment',
    buecherSuche: 'Voltaire',
    foto: 'assets/images/tools/ursprung_lernen.webp',
    stationen: [
      Station(
        jahr: 1687,
        wann: '1687',
        titel: 'Newtons Principia',
        text: 'Isaac Newton beschreibt die Gesetze der Bewegung und die '
            'Schwerkraft mit Mathematik. Damit lassen sich Fallen und '
            'Planetenbahnen mit denselben Formeln erklären.',
        artikel: 'Philosophiae Naturalis Principia Mathematica',
      ),
      Station(
        jahr: 1751,
        wann: '1751',
        titel: 'Die Encyclopédie erscheint',
        text: 'Diderot und d’Alembert beginnen in Paris ein Lexikon allen '
            'Wissens. Es wird mehrfach verboten und erscheint trotzdem bis '
            '1772 in 28 Bänden.',
        artikel: 'Encyclopédie',
      ),
      Station(
        jahr: 1776,
        wann: '4. Juli 1776',
        titel: 'Die Unabhängigkeit der USA',
        text: 'Dreizehn britische Kolonien erklären sich für unabhängig. Die '
            'Erklärung nennt Leben, Freiheit und das Streben nach Glück als '
            'Rechte aller Menschen, Sklaverei blieb trotzdem erlaubt.',
        artikel: 'Unabhängigkeitserklärung der Vereinigten Staaten',
      ),
      Station(
        jahr: 1789,
        wann: '14. Juli 1789',
        titel: 'Die Französische Revolution',
        text: 'Mit dem Sturm auf die Bastille beginnt in Paris der Umsturz. '
            'Im August folgt die Erklärung der Menschen- und Bürgerrechte.',
        artikel: 'Französische Revolution',
      ),
      Station(
        jahr: 1799,
        wann: '1799',
        titel: 'Der Stein von Rosette',
        text: 'Französische Soldaten finden in Ägypten einen Stein mit '
            'demselben Text in drei Schriften. 1822 entziffert '
            'Jean-François Champollion damit die Hieroglyphen.',
        artikel: 'Stein von Rosette',
      ),
      Station(
        jahr: 1848,
        wann: '1848/1849',
        titel: 'Die Revolution von 1848',
        text: 'In vielen Ländern Europas fordern Menschen Verfassungen und '
            'Freiheiten. In der Frankfurter Paulskirche tagt das erste frei '
            'gewählte deutsche Parlament.',
        artikel: 'Deutsche Revolution 1848/1849',
      ),
    ],
  ),
  Epoche(
    id: 'industrie',
    titel: 'Industrie und Weltkriege',
    zeitraum: '1850 bis 1950',
    von: 1850,
    bis: 1950,
    einleitung: 'Maschinen, Eisenbahn und Elektrizität verändern das Leben '
        'schneller als je zuvor. Die Wissenschaft entdeckt Evolution, Atome '
        'und Keime, und zwei Weltkriege bringen Zerstörung ohne Beispiel.',
    bilderSuche: 'industrial revolution photograph',
    archivSuche: 'industrial revolution',
    buecherSuche: 'Darwin',
    foto: 'assets/images/tools/materie_medien.webp',
    stationen: [
      Station(
        jahr: 1859,
        wann: '24. November 1859',
        titel: 'Darwins Buch über die Arten',
        text: 'Charles Darwin erklärt, wie Arten sich durch natürliche '
            'Auslese verändern. Das Buch ist am ersten Tag ausverkauft.',
        artikel: 'Charles Darwin',
      ),
      Station(
        jahr: 1869,
        wann: '1869',
        titel: 'Das Periodensystem',
        text: 'Dmitri Mendelejew ordnet die chemischen Elemente nach ihren '
            'Eigenschaften und lässt Lücken für noch unbekannte. Mehrere '
            'davon werden später gefunden.',
        artikel: 'Periodensystem',
      ),
      Station(
        jahr: 1903,
        wann: '17. Dezember 1903',
        titel: 'Der erste Motorflug',
        text: 'Orville Wright fliegt bei Kitty Hawk zwölf Sekunden lang mit '
            'einem gesteuerten Motorflugzeug. Am selben Tag schafft sein '
            'Bruder Wilbur 59 Sekunden.',
        artikel: 'Gebrüder Wright',
      ),
      Station(
        jahr: 1914,
        wann: '1914 bis 1918',
        titel: 'Der Erste Weltkrieg',
        text: 'Etwa 17 Millionen Menschen sterben. Danach zerfallen das '
            'deutsche, das österreichische, das russische und das osmanische '
            'Kaiserreich.',
        artikel: 'Erster Weltkrieg',
      ),
      Station(
        jahr: 1928,
        wann: '1928',
        titel: 'Penicillin wird entdeckt',
        text: 'Alexander Fleming bemerkt, dass ein Schimmelpilz Bakterien '
            'tötet. Ab den 1940er Jahren rettet das erste Antibiotikum '
            'Millionen Leben.',
        artikel: 'Penicillin',
      ),
      Station(
        jahr: 1939,
        wann: '1939 bis 1945',
        titel: 'Der Zweite Weltkrieg',
        text: 'Der Krieg, den das nationalsozialistische Deutschland beginnt, '
            'kostet 60 bis 70 Millionen Menschen das Leben. Im Holocaust '
            'werden rund sechs Millionen Juden ermordet.',
        artikel: 'Zweiter Weltkrieg',
      ),
      Station(
        jahr: 1948,
        wann: '10. Dezember 1948',
        titel: 'Die Menschenrechte',
        text: 'Die Vereinten Nationen beschließen die Allgemeine Erklärung '
            'der Menschenrechte. Sie gilt für alle Menschen, ohne Unterschied. '
            'Den Ausschuss für den Text leitete Eleanor Roosevelt.',
        artikel: 'Eleanor Roosevelt',
      ),
    ],
  ),
  Epoche(
    id: 'gegenwart',
    titel: 'Die Gegenwart',
    zeitraum: 'seit 1950',
    von: 1950,
    bis: 3000,
    einleitung: 'Raumfahrt, Computer und Genetik: Die Menschheit sieht die '
        'Erde zum ersten Mal von außen und vernetzt sich weltweit. Viele '
        'Bilder dieser Zeit sind noch geschützt, frei sind vor allem die von '
        'Behörden wie der NASA.',
    bilderSuche: 'NASA Apollo photograph',
    archivSuche: 'space race',
    buecherSuche: 'space',
    foto: 'assets/images/tools/materie_netz.webp',
    stationen: [
      Station(
        jahr: 1953,
        wann: '1953',
        titel: 'Die Doppelhelix',
        text: 'James Watson und Francis Crick beschreiben den Bau der DNA, '
            'gestützt auf Röntgenbilder von Rosalind Franklin.',
        artikel: 'Desoxyribonukleinsäure',
      ),
      Station(
        jahr: 1957,
        wann: '4. Oktober 1957',
        titel: 'Sputnik 1',
        text: 'Die Sowjetunion bringt den ersten künstlichen Satelliten in '
            'eine Umlaufbahn. Sein Piepen ist weltweit im Radio zu hören.',
        artikel: 'Sputnik 1',
      ),
      Station(
        jahr: 1969,
        wann: '20. Juli 1969',
        titel: 'Menschen auf dem Mond',
        text: 'Neil Armstrong und Buzz Aldrin landen mit Apollo 11 auf dem '
            'Mond, Michael Collins kreist darüber. Bis 1972 betreten zwölf '
            'Menschen den Mond.',
        artikel: 'Apollo 11',
      ),
      Station(
        jahr: 1989,
        wann: '9. November 1989',
        titel: 'Die Mauer fällt',
        text: 'Nach Massenprotesten öffnet die DDR die Grenze in Berlin. '
            'Knapp ein Jahr später ist Deutschland wiedervereinigt.',
        artikel: 'Berliner Mauer',
      ),
      Station(
        jahr: 1991,
        wann: '1991',
        titel: 'Das World Wide Web',
        text: 'Tim Berners-Lee macht am CERN das Web für alle zugänglich. '
            'Webseiten mit Links sind seitdem der Alltag des Internets.',
        artikel: 'World Wide Web',
      ),
      Station(
        jahr: 2003,
        wann: '2003',
        titel: 'Das Erbgut ist gelesen',
        text: 'Das Humangenomprojekt legt nach 13 Jahren die fast '
            'vollständige Abfolge des menschlichen Erbguts vor.',
        artikel: 'Humangenomprojekt',
      ),
    ],
  ),
];

Epoche? epocheMitId(String id) {
  for (final e in epochen) {
    if (e.id == id) return e;
  }
  return null;
}

/// The age a year belongs to.
Epoche epocheFuer(double jahr) =>
    epochen.firstWhere((e) => e.enthaelt(jahr), orElse: () => epochen.last);
