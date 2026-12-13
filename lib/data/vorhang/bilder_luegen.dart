// "Wenn Bilder lügen": pairs of pictures, before and after somebody changed
// them, and five checks for pictures of today.

import '../akten/akten_modell.dart';

/// A place in the picture, as parts of width and height from 0 to 1.
class BildStelle {
  const BildStelle(this.links, this.oben, this.rechts, this.unten);
  final double links;
  final double oben;
  final double rechts;
  final double unten;

  bool trifft(double x, double y) =>
      x >= links && x <= rechts && y >= oben && y <= unten;
}

class BildPaar {
  const BildPaar({
    required this.id,
    required this.titel,
    required this.frage,
    required this.vorher,
    required this.nachher,
    required this.stellen,
    required this.loesung,
    required this.quellen,
  });

  final String id;
  final String titel;

  /// What to look for.
  final String frage;
  final AktenBild vorher;
  final AktenBild nachher;

  /// Changed places in [vorher]; every one has to be found.
  final List<BildStelle> stellen;
  final String loesung;
  final List<AktenQuelle> quellen;
}

const _wikiSowjet = AktenQuelle(
    'Wikipedia, Censorship of images in the Soviet Union (englisch)',
    'https://en.wikipedia.org/wiki/Censorship_of_images_in_the_Soviet_Union');

const bildPaare = [
  BildPaar(
    id: 'jeschow',
    titel: 'Am Kanal',
    frage: 'Wer ist auf dem zweiten Bild verschwunden? Tippe ihn im ersten '
        'Bild an.',
    vorher: AktenBild(
        datei: 'vorhang/jeschow_mit.webp',
        breite: 1216,
        hoehe: 992,
        text: 'Stalin am Moskau-Wolga-Kanal, 1937. Das Foto, wie es aufgenommen wurde.',
        herkunft: 'Urheber unbekannt, 1937, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Nikolai_Yezhov_with_Stalin_and_Molotov_along_the_Volga%E2%80%93Don_Canal,_original.jpg',
    ),
    nachher: AktenBild(
        datei: 'vorhang/jeschow_ohne.webp',
        breite: 1216,
        hoehe: 996,
        text: 'Dasselbe Foto, wie es später gezeigt wurde.',
        herkunft: 'Urheber unbekannt, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Stalin_and_Molotov_along_the_Volga%E2%80%93Don_Canal,_Nikolai_Yezhov_removed.jpg',
    ),
    stellen: [BildStelle(.60, .30, .95, 1)],
    loesung: 'Nikolai Jeschow leitete die Geheimpolizei in den Jahren, in '
        'denen Hunderttausende erschossen wurden. Dann fiel er selbst in '
        'Ungnade und wurde 1940 hingerichtet. Danach verschwand er auch aus '
        'diesem Foto. Wo er stand, ist jetzt Wasser.',
    quellen: [
      _wikiSowjet,
      AktenQuelle('Wikipedia, Photograph manipulation (englisch)',
          'https://en.wikipedia.org/wiki/Photograph_manipulation'),
    ],
  ),
  BildPaar(
    id: 'kampfbund',
    titel: 'Sieben Männer oder sechs',
    frage: 'Im Februar 1897 ließen sich sieben junge Männer fotografieren. Auf '
        'dem zweiten Bild sind es nur noch sechs. Wer fehlt?',
    vorher: AktenBild(
        datei: 'vorhang/kampfbund_mit.webp',
        breite: 1216,
        hoehe: 895,
        text: 'Mitglieder des Petersburger Kampfbundes zur Befreiung der '
            'Arbeiterklasse, 1897. In der Mitte am Tisch sitzt Lenin.',
        herkunft: 'Aufnahme von 1897, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:St_Petersburg_Union_of_Struggle_for_the_Liberation_of_the_Working_Class_-_Feb_1897.jpg',
    ),
    nachher: AktenBild(
        datei: 'vorhang/kampfbund_ohne.webp',
        breite: 1216,
        hoehe: 846,
        text: 'Das Gruppenbild in der veränderten Fassung.',
        herkunft: 'Aufnahme von 1897, später verändert, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:St_Petersburg_Union_of_Struggle_for_the_Liberation_of_the_Working_Class_-_Feb_1897_-_Altered.jpg',
    ),
    stellen: [BildStelle(.35, .05, .53, .42)],
    loesung: 'Es fehlt Alexander Maltschenko, ein Ingenieur. Er wurde 1929 '
        'verhaftet und 1930 hingerichtet. Erst danach entfernte man ihn aus '
        'dem Bild, mehr als dreißig Jahre nach der Aufnahme. 1958 wurde er '
        'für unschuldig erklärt und durfte auch wieder auf das Foto.',
    quellen: [_wikiSowjet],
  ),
  BildPaar(
    id: 'postkarte',
    titel: 'Uhren aus Gold und Silber',
    frage: 'Hier wurde niemand entfernt. Trotzdem erzählt die Postkarte '
        'plötzlich etwas anderes. Zwei Stellen sind verändert. Findest du '
        'beide?',
    vorher: AktenBild(
        datei: 'vorhang/postkarte_vorher.webp',
        breite: 1216,
        hoehe: 913,
        text: 'Soldaten auf der Straße in Petrograd, 1917.',
        herkunft: 'Aufnahme von 1917, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Postcard,_1917_Sign_stating_Watches_of_gold_and_silver.jpg',
    ),
    nachher: AktenBild(
        datei: 'vorhang/postkarte_nachher.webp',
        breite: 1216,
        hoehe: 763,
        text: 'Dieselbe Szene auf einer späteren Postkarte.',
        herkunft: 'Postkarte, 1917, verändert, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Soviet_Postcard_1917_-_Altered.jpg',
    ),
    stellen: [
      BildStelle(0, .16, .25, .39),
      BildStelle(.25, .09, .42, .35),
    ],
    loesung: 'Das Schild links gehörte zu einem Laden für Uhren aus Gold und '
        'Silber. Auf der Postkarte steht dort: „Im Kampf wirst du dein Recht '
        'erlangen.“ Und auf die Fahne, die man kaum lesen konnte, kam ein '
        'Spruch gegen die Monarchie. Aus Soldaten auf der Straße wird so eine '
        'Szene wie aus dem Lehrbuch.',
    quellen: [_wikiSowjet],
  ),
  BildPaar(
    id: 'lenin',
    titel: 'Foto und Gemälde',
    frage: 'Lenin spricht im Mai 1920 in Moskau. Dreizehn Jahre später malte '
        'Isaak Brodski dieselbe Rede. Wen hat er weggelassen? Tippe die '
        'Stelle im Foto an.',
    vorher: AktenBild(
        datei: 'vorhang/lenin_mit.webp',
        breite: 1216,
        hoehe: 807,
        text: 'Lenin auf dem Podest, 5. Mai 1920.',
        herkunft: 'Grigori Goldstein, 1920, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Lenin_Speech_in_May_1920.png',
    ),
    nachher: AktenBild(
        datei: 'vorhang/lenin_ohne.webp',
        breite: 1216,
        hoehe: 792,
        text: 'Das Gemälde von 1933.',
        herkunft: 'Isaak Brodski, 1933, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Issak_Brodsky_Lenin_before_the_troops_leaving_for_the_polish_front_1933.jpg',
    ),
    stellen: [BildStelle(.52, .40, .68, .79)],
    loesung: 'Auf der Treppe neben dem Podest stehen Leo Trotzki und Lew '
        'Kamenew. Trotzki musste 1929 das Land verlassen, Kamenew wurde 1936 '
        'hingerichtet. Auch das Foto selbst durfte nur noch beschnitten oder '
        'verändert erscheinen. 1970 druckte man eine Fassung, in der an ihrer '
        'Stelle leere Stufen zu sehen sind.',
    quellen: [
      _wikiSowjet,
      AktenQuelle('Wikipedia, Grigori Petrowitsch Goldstein',
          'https://de.wikipedia.org/wiki/Grigori_Petrowitsch_Goldstein'),
    ],
  ),
];

/// Two cases without a picture, because the pictures are not free to use.
const bildFaelle = [
  AktenAbschnitt(
    'Auch in der DDR',
    'Willy Leow war in den 1920er Jahren der zweite Mann hinter Ernst '
        'Thälmann im Rotfrontkämpferbund. 1937 wurde er in der Sowjetunion '
        'erschossen, in dem Land also, in das er vor den Nazis geflohen war. '
        'Das passte nicht zur Geschichte, wie die SED sie erzählte. Deshalb '
        'fehlte Leow in der DDR auf einem oft gedruckten Foto, das ihn neben '
        'Thälmann zeigte.',
    quellen: [
      AktenQuelle('Wikipedia, Willy Leow',
          'https://de.wikipedia.org/wiki/Willy_Leow'),
    ],
  ),
  AktenAbschnitt(
    'Auch in einer großen Zeitung',
    'Ende März 2003 fotografierte Brian Walski bei Basra einen britischen '
        'Soldaten und irakische Zivilisten. Zwei Aufnahmen lagen nur wenige '
        'Sekunden auseinander. Er setzte sie am Computer zu einem '
        'eindrucksvolleren Bild zusammen, und die Los Angeles Times druckte '
        'es auf der Titelseite. Dann fielen einer anderen Zeitung '
        'Unstimmigkeiten auf. Walski gab es zu und verlor am 1. April '
        'seine Stelle.',
    quellen: [
      AktenQuelle('Wikipedia, Brian Walski (englisch)',
          'https://en.wikipedia.org/wiki/Brian_Walski'),
    ],
  ),
];

/// Checks for a picture that somebody sends you.
const bildPruefungen = [
  AktenAbschnitt(
      'Wo war das Bild zuerst?',
      'Such das Bild rückwärts, zum Beispiel mit TinEye oder Google Lens. Oft '
          'taucht es dann Jahre früher und an einem ganz anderen Ort auf. Das '
          'ist der häufigste Fall: ein echtes Foto mit einer falschen '
          'Geschichte.'),
  AktenAbschnitt(
      'Fallen die Schatten in eine Richtung?',
      'Die Sonne kommt immer nur von einer Seite. Wenn ein Schatten nach links '
          'fällt und der daneben nach rechts, stimmt etwas nicht. Schau auch '
          'in Spiegel, Fenster und Pfützen.'),
  AktenAbschnitt(
      'Stimmen Hände, Ohren und Zähne?',
      'Programme, die Bilder erfinden, machen hier noch oft Fehler. Zähl die '
          'Finger. Vergleiche die beiden Ohrringe. Schau auch die Menschen im '
          'Hintergrund an, dort wird am meisten geschludert.'),
  AktenAbschnitt(
      'Kann man die Schrift lesen?',
      'Schilder, Uhren und Nummern verraten viel. Erfundene Bilder zeigen oft '
          'Buchstaben, die es gar nicht gibt. Bei echten Fotos hilft die '
          'Schrift, den Ort zu finden.'),
  AktenAbschnitt(
      'Wer sagt es noch?',
      'Wenn etwas Großes passiert ist, gibt es mehr als ein Foto davon. Such '
          'nach einem zweiten Bild aus einem anderen Blickwinkel und nach '
          'einer Quelle mit Namen.'),
];

const bildKiText = 'Ein gut gemachtes erfundenes Bild erkennst du heute oft '
    'nicht mehr mit dem Auge. Dann hilft nur die Frage, woher es kommt. Das '
    'gilt auch für Stimmen. Wenige Minuten Ton reichen, um jemanden '
    'nachzuahmen. Das Bundesamt für Sicherheit in der Informationstechnik '
    'nennt einen blechernen Klang und eine falsche Betonung als Hinweise. '
    'Ruft ein Angehöriger an und braucht sofort Geld, leg auf und wähl selbst '
    'die Nummer, die du kennst. In dieser App steht unter jedem erfundenen '
    'Bild, dass es mit KI gemacht ist.';

const bildKiQuellen = [
  AktenQuelle('BSI, Deepfakes, Gefahren und Gegenmaßnahmen',
      'https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes_node.html'),
  AktenQuelle('klicksafe, Deepfakes erkennen',
      'https://www.klicksafe.de/desinformation-und-meinung/deepfakes'),
];
