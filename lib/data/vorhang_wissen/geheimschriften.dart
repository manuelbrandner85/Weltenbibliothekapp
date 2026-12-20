// The six old ciphers of the workshop: how they work, where they come from
// and how safe they are. The logic is in services/vorhang/geheimschrift.dart.

enum Verfahren { caesar, vigenere, freimaurer, skytale, polybios, enigma }

class GeheimschriftInfo {
  const GeheimschriftInfo({
    required this.art,
    required this.titel,
    required this.kurz,
    required this.so,
    required this.geschichte,
    required this.sicherheit,
    required this.quellen,
    this.bild = '',
    this.bildText = '',
    this.bildHerkunft = '',
  });

  final Verfahren art;
  final String titel;
  final String kurz;

  /// How it works, in two or three sentences.
  final String so;
  final String geschichte;
  final String sicherheit;
  final List<(String, String)> quellen;
  final String bild;
  final String bildText;
  final String bildHerkunft;
}

const geheimschriften = <GeheimschriftInfo>[
  GeheimschriftInfo(
    art: Verfahren.caesar,
    titel: 'Cäsar-Verschiebung',
    kurz: 'Jeder Buchstabe rückt ein Stück weiter',
    so: 'Verschiebe jeden Buchstaben um die gleiche Zahl im Alphabet. Bei 3 '
        'wird aus A ein D und aus Z ein C.',
    geschichte: 'Der römische Schriftsteller Sueton berichtet, dass Julius '
        'Cäsar so wichtige Nachrichten schrieb, mit drei Schritten. Noch 1915 '
        'nutzte die russische Armee das Verfahren. 2006 half eine ähnliche '
        'Schrift sogar, den Mafiaboss Bernardo Provenzano zu fassen, weil die '
        'Ermittler sie lesen konnten.',
    sicherheit: 'Sehr schwach. Es gibt nur 25 Möglichkeiten. Der Knopf '
        '„Knacken“ zeigt es dir: Er sucht die Verschiebung, bei der die '
        'Buchstaben am ehesten nach Deutsch aussehen.',
    quellen: [
      (
        'Wikipedia, Caesar cipher (englisch)',
        'https://en.wikipedia.org/wiki/Caesar_cipher'
      ),
    ],
  ),
  GeheimschriftInfo(
    art: Verfahren.vigenere,
    titel: 'Vigenère mit Schlüsselwort',
    kurz: 'Ein Wort bestimmt, wie weit jeder Buchstabe rückt',
    so: 'Schreibe das Schlüsselwort immer wieder unter den Text. Jeder '
        'Buchstabe des Wortes sagt, wie weit der Buchstabe darüber rückt: A '
        'gar nicht, B um eins, C um zwei.',
    geschichte: 'Giovan Battista Bellaso beschrieb das Verfahren 1553. Später '
        'wurde es nach Blaise de Vigenère benannt. Lange galt es als '
        'unentzifferbar. Erst 1863 veröffentlichte Friedrich Kasiski einen '
        'allgemeinen Weg zur Lösung.',
    sicherheit: 'Mit einem kurzen Wort heute leicht zu lösen: Wiederholt sich '
        'das Wort, wiederholen sich auch Muster. Auch Teil 1 der '
        'Kryptos-Skulptur ist so gebaut.',
    quellen: [
      (
        'Wikipedia, Vigenère cipher (englisch)',
        'https://en.wikipedia.org/wiki/Vigen%C3%A8re_cipher'
      ),
    ],
  ),
  GeheimschriftInfo(
    art: Verfahren.freimaurer,
    titel: 'Freimaurer-Chiffre',
    kurz: 'Winkel, Striche und Punkte statt Buchstaben',
    so: 'Das Alphabet steht in zwei Gittern und zwei Kreuzen. Statt des '
        'Buchstabens malst du die Linien, die ihn umgeben. Im zweiten Gitter '
        'und im zweiten Kreuz kommt ein Punkt dazu.',
    geschichte: 'Eine frühe Form beschrieb Agrippa von Nettesheim 1531. Er '
        'führte sie auf die jüdische Kabbala zurück. Ab dem 18. Jahrhundert '
        'nutzten Freimaurer sie für Aufzeichnungen und Briefe, daher der '
        'Name. Im amerikanischen Bürgerkrieg schrieben auch gefangene '
        'Soldaten der Nordstaaten so.',
    sicherheit: 'Schwach: Jeder Buchstabe hat immer dasselbe Zeichen. Wer '
        'zählt, welches am häufigsten vorkommt, findet bald das E.',
    quellen: [
      (
        'Wikipedia, Freimaurerchiffre',
        'https://de.wikipedia.org/wiki/Freimaurerchiffre'
      ),
      (
        'Wikipedia, Pigpen cipher (englisch)',
        'https://en.wikipedia.org/wiki/Pigpen_cipher'
      ),
    ],
  ),
  GeheimschriftInfo(
    art: Verfahren.skytale,
    titel: 'Skytale',
    kurz: 'Ein Band um einen Stab gewickelt',
    so: 'Wickle ein Band um einen Stab und schreibe der Länge nach darauf. '
        'Abgewickelt stehen die Buchstaben durcheinander. Nur ein gleich '
        'dicker Stab ordnet sie wieder.',
    geschichte: 'Die Spartaner sollen so vor mehr als 2500 Jahren Befehle '
        'verschickt haben. Genau beschrieben hat es erst Plutarch viele '
        'Jahrhunderte später. Manche Forscher bezweifeln darum, dass die '
        'Skytale wirklich zum Verschlüsseln diente.',
    sicherheit: 'Schwach: Es reicht, ein paar Stabdicken auszuprobieren.',
    bild: 'wissen_vorhang/skytale.webp',
    bildText: 'Ein beschriebenes Band um einen Stab',
    bildHerkunft: 'Wikimedia Commons, CC BY-SA 3.0',
    quellen: [
      ('Wikipedia, Skytale', 'https://de.wikipedia.org/wiki/Skytale'),
      (
        'Bild: Skytale.png, Wikimedia Commons, CC BY-SA 3.0',
        'https://commons.wikimedia.org/wiki/File:Skytale.png'
      ),
    ],
  ),
  GeheimschriftInfo(
    art: Verfahren.polybios,
    titel: 'Polybios-Quadrat',
    kurz: 'Aus Buchstaben werden Zahlen, Fackeln oder Klopfzeichen',
    so: 'Das Alphabet steht in einem Quadrat aus fünf mal fünf Feldern. I und '
        'J teilen sich ein Feld. Jeder Buchstabe bekommt zwei Zahlen: erst '
        'die Zeile, dann die Spalte. H ist 23.',
    geschichte: 'Der griechische Geschichtsschreiber Polybios beschrieb, wie '
        'man so mit Fackeln auf zwei Türmen Nachrichten sendet. Später '
        'klopften Gefangene Buchstaben nach demselben Muster an die Wand.',
    sicherheit: 'Ohne geheime Reihenfolge der Buchstaben gar nicht geheim. '
        'Es ist eher ein Alphabet zum Senden.',
    quellen: [
      (
        'Wikipedia, Polybios-Chiffre',
        'https://de.wikipedia.org/wiki/Polybios-Chiffre'
      ),
      (
        'Wikipedia, Polybius square (englisch)',
        'https://en.wikipedia.org/wiki/Polybius_square'
      ),
    ],
  ),
  GeheimschriftInfo(
    art: Verfahren.enigma,
    titel: 'Enigma-Prinzip',
    kurz: 'Drei Walzen drehen sich mit jedem Buchstaben weiter',
    so: 'Der Strom läuft durch drei Walzen, wird umgelenkt und kommt auf einem '
        'anderen Weg zurück. Vor jedem Buchstaben dreht sich die rechte Walze '
        'weiter. Bei gleicher Startstellung macht die Maschine aus dem '
        'Geheimtext wieder Klartext.',
    geschichte: 'Arthur Scherbius meldete die Maschine 1918 zum Patent an. Im '
        'Zweiten Weltkrieg nutzte sie die Wehrmacht. Der polnische '
        'Mathematiker Marian Rejewski brach sie schon 1932. In Bletchley Park '
        'in England arbeiteten später mehr als 10.000 Menschen daran.',
    sicherheit: 'Eine Schwäche kannst du selbst prüfen: Ein Buchstabe wird '
        'niemals zu sich selbst. Das half den Codeknackern. Wir rechnen mit '
        'den echten Walzen I, II und III, aber ohne das Steckerbrett.',
    bild: 'wissen_vorhang/enigma_weg.webp',
    bildText: 'Weg des Stroms durch die Walzen',
    bildHerkunft: 'MesserWoland, Wikimedia Commons, CC BY-SA 3.0',
    quellen: [
      (
        'Wikipedia, Enigma',
        'https://de.wikipedia.org/wiki/Enigma_(Maschine)'
      ),
      (
        'Bild: MesserWoland, Wikimedia Commons, CC BY-SA 3.0',
        'https://commons.wikimedia.org/wiki/File:Enigma-action.svg'
      ),
    ],
  ),
];
