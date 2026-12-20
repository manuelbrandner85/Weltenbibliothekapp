// Paintings with hidden signs. The areas were measured on the pictures
// themselves, as shares of width and height. All works are in the public
// domain, the photos come from Wikimedia Commons.

class GemaeldeFund {
  const GemaeldeFund(this.titel, this.tipp, this.text, this.links, this.oben,
      this.rechts, this.unten);

  final String titel;

  /// Where to look.
  final String tipp;

  /// What it is, shown after it was found.
  final String text;

  /// Edges of the area, 0 to 1.
  final double links;
  final double oben;
  final double rechts;
  final double unten;

  /// Whether a tap at [x], [y] (0 to 1) hits it, with a little room around.
  bool trifft(double x, double y) =>
      x >= links - .012 &&
      x <= rechts + .012 &&
      y >= oben - .012 &&
      y <= unten + .012;
}

class Gemaelde {
  const Gemaelde({
    required this.id,
    required this.titel,
    required this.maler,
    required this.ort,
    required this.kurz,
    required this.gross,
    required this.seite,
    required this.verhaeltnis,
    required this.funde,
    required this.quellen,
  });

  final String id;
  final String titel;
  final String maler;
  final String ort;
  final String kurz;

  /// Large picture at Wikimedia Commons.
  final String gross;

  /// File page with all sizes.
  final String seite;

  /// Width divided by height.
  final double verhaeltnis;
  final List<GemaeldeFund> funde;
  final List<(String, String)> quellen;

  /// Small picture from our own pages, there at once.
  String get bild => 'wissen_vorhang/gemaelde_$id.webp';
}

const gemaelde = <Gemaelde>[
  Gemaelde(
    id: 'gesandte',
    titel: 'Die Gesandten',
    maler: 'Hans Holbein der Jüngere, 1533',
    ort: 'National Gallery, London',
    kurz: 'Zwei mächtige Männer zeigen ihr Wissen und ihren Reichtum. Doch im'
        ' Bild steckt der Tod, und kaum jemand sieht ihn sofort.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/88/Hans'
        '_Holbein_the_Younger_-_The_Ambassadors_-_Google_Art_Project.jp'
        'g/1920px-Hans_Holbein_the_Younger_-_The_Ambassadors_-_Google_A'
        'rt_Project.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:Hans_Holbein_the_Young'
        'er_-_The_Ambassadors_-_Google_Art_Project.jpg',
    verhaeltnis: 1.0148,
    funde: [
      GemaeldeFund(
        'Der verzerrte Schädel',
        'Etwas schwebt schräg über dem Boden.',
        'Von vorn ist es nur ein Fleck. Schau das Handy flach von der '
            'Seite an, dann wird ein Totenschädel daraus. Maler nennen das '
            'Anamorphose. Er erinnert daran, dass jeder stirbt.',
        0.2,
        0.76,
        0.72,
        1.0,
      ),
      GemaeldeFund(
        'Das halb verdeckte Kreuz',
        'Schau ganz oben links hinter den Vorhang.',
        'Ein silbernes Kruzifix, fast vom grünen Vorhang verdeckt. Es '
            'erinnert an den christlichen Glauben in einer Zeit des Streits.',
        0.0,
        0.0,
        0.03,
        0.13,
      ),
      GemaeldeFund(
        'Die gerissene Saite',
        'Ein Instrument ist nicht ganz heil.',
        'An der Laute fehlt eine Saite. Sie gilt als Zeichen für '
            'Zwietracht. Damals spaltete sich gerade die Kirche.',
        0.51,
        0.55,
        0.76,
        0.65,
      ),
      GemaeldeFund(
        'Das Gesangbuch',
        'Unten liegt ein offenes Buch mit Noten.',
        'Es zeigt deutsche Lieder von Martin Luther. Merkwürdig, denn '
            'einer der beiden Männer ist katholischer Bischof.',
        0.55,
        0.63,
        0.7,
        0.7,
      ),
      GemaeldeFund(
        'Die Erdkugel',
        'Suche die untere Ablage ab.',
        'Auf diesem Globus steht auch Polisy, das kleine Schloss des '
            'Mannes links.',
        0.4,
        0.54,
        0.5,
        0.66,
      ),
    ],
    quellen: [
      (
        'Wikipedia, Die Gesandten',
        'https://de.wikipedia.org/wiki/Die_Gesandten'
      ),
      (
        'Wikipedia, The Ambassadors (englisch)',
        'https://en.wikipedia.org/wiki/The_Ambassadors_(Holbein)'
      ),
    ],
  ),
  Gemaelde(
    id: 'arnolfini',
    titel: 'Die Arnolfini-Hochzeit',
    maler: 'Jan van Eyck, 1434',
    ort: 'National Gallery, London',
    kurz: 'Ein stilles Zimmer, ein Paar, ein Hund. Wer genau hinsieht, '
        'entdeckt zwei weitere Menschen im Raum.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/33/Van_'
        'Eyck_-_Arnolfini_Portrait.jpg/1920px-Van_Eyck_-_Arnolfini_Port'
        'rait.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:Van_Eyck_-_Arnolfini_P'
        'ortrait.jpg',
    verhaeltnis: 0.7309,
    funde: [
      GemaeldeFund(
        'Der Spiegel',
        'Er hängt genau in der Mitte.',
        'Im runden Spiegel siehst du das Paar von hinten und zwei weitere'
            ' Personen in der Tür. Vielleicht ist eine davon der Maler. Rund '
            'um den Rahmen sind Szenen aus dem Leiden Christi.',
        0.42,
        0.24,
        0.59,
        0.36,
      ),
      GemaeldeFund(
        'Die Unterschrift',
        'Über dem Spiegel steht etwas an der Wand.',
        '„Johannes de eyck fuit hic 1434“: Jan van Eyck war hier. Das '
            'klingt eher nach einem Zeugen als nach einem Maler.',
        0.42,
        0.185,
        0.56,
        0.238,
      ),
      GemaeldeFund(
        'Die einzelne Kerze',
        'Schau auf den Leuchter.',
        'Am hellen Tag brennt eine einzige Kerze, auf der Seite des '
            'Mannes. Was sie bedeutet, ist umstritten.',
        0.395,
        0.04,
        0.45,
        0.12,
      ),
      GemaeldeFund(
        'Die geschnitzte Heilige',
        'Suche rechts neben dem Kopf der Frau.',
        'Am Bett steht eine kleine Holzfigur, wohl die heilige Margareta.'
            ' Sie ist die Patronin der Gebärenden.',
        0.62,
        0.165,
        0.68,
        0.225,
      ),
      GemaeldeFund(
        'Der kleine Hund',
        'Er steht ganz vorn zu ihren Füßen.',
        'Er sieht aus wie ein Vorläufer des Affenpinschers. Oft wird er '
            'als Zeichen der Treue gedeutet.',
        0.37,
        0.82,
        0.58,
        0.985,
      ),
    ],
    quellen: [
      (
        'Wikipedia, Arnolfini-Hochzeit',
        'https://de.wikipedia.org/wiki/Arnolfini-Hochzeit'
      ),
      (
        'Wikipedia, Arnolfini Portrait (englisch)',
        'https://en.wikipedia.org/wiki/Arnolfini_Portrait'
      ),
    ],
  ),
  Gemaelde(
    id: 'bosch',
    titel: 'Der Garten der Lüste',
    maler: 'Hieronymus Bosch, um 1490 bis 1510',
    ort: 'Museo del Prado, Madrid',
    kurz: 'Links das Paradies, rechts die Hölle, dazwischen ein Fest. Hier '
        'kannst du stundenlang suchen.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6d/The_'
        'Garden_of_Earthly_Delights_by_Bosch_High_Resolution.jpg/3840px'
        '-The_Garden_of_Earthly_Delights_by_Bosch_High_Resolution.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:The_Garden_of_Earthly_'
        'Delights_by_Bosch_High_Resolution.jpg',
    verhaeltnis: 1.7572,
    funde: [
      GemaeldeFund(
        'Die Eule im Brunnen',
        'Links im Paradies steht ein rosa Brunnen.',
        'Im Lebensbrunnen sitzt eine Eule im Dunkeln und schaut heraus. '
            'Bosch malte sie in vielen Bildern.',
        0.1,
        0.45,
        0.145,
        0.525,
      ),
      GemaeldeFund(
        'Der Baummensch',
        'In der Hölle schaut dich jemand an.',
        'Halb Baum, halb Mensch, mit Booten als Schuhen. In seinem Bauch '
            'sitzt eine Wirtshausrunde. Manche halten das Gesicht für Bosch '
            'selbst. Belegt ist das nicht.',
        0.8,
        0.27,
        0.93,
        0.52,
      ),
      GemaeldeFund(
        'Die Ohren mit dem Messer',
        'Oberhalb des Baummenschen.',
        'Zwei riesige Ohren, zwischen ihnen eine Klinge, von einem Pfeil '
            'durchbohrt. Was das bedeutet, weiß niemand sicher.',
        0.8,
        0.25,
        0.88,
        0.335,
      ),
      GemaeldeFund(
        'Die Musik auf dem Hintern',
        'In der Hölle liegt jemand unter einer Laute.',
        'Auf das Hinterteil sind Noten geschrieben. Ein Monster lässt die'
            ' anderen danach singen. Die Melodie wurde im Internet '
            'nachgespielt.',
        0.765,
        0.71,
        0.825,
        0.77,
      ),
      GemaeldeFund(
        'Das Schwein mit dem Schleier',
        'Ganz unten rechts in der Ecke.',
        'Ein Schwein mit Nonnenschleier umarmt einen nackten Mann. Das '
            'gilt als Spott über die Geistlichkeit.',
        0.935,
        0.86,
        1.0,
        0.985,
      ),
    ],
    quellen: [
      (
        'Wikipedia, Der Garten der Lüste',
        'https://de.wikipedia.org/wiki/Der_Garten_der_L%C3%BCste_(Bos'
            'ch)'
      ),
    ],
  ),
  Gemaelde(
    id: 'melencolia',
    titel: 'Melencolia I',
    maler: 'Albrecht Dürer, 1514',
    ort: 'Kupferstich',
    kurz: 'Ein Engel sitzt da und grübelt, umgeben von Werkzeug. Kaum ein '
        'Bild wurde öfter gedeutet.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7a/Albr'
        'echt_D%C3%BCrer_-_Melencolia_I_-_Google_Art_Project_(_AGDdr3EH'
        'mNGyA).jpg/1920px-Albrecht_D%C3%BCrer_-_Melencolia_I_-_Google_'
        'Art_Project_(_AGDdr3EHmNGyA).jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:Albrecht_D%C3%BCrer_-_'
        'Melencolia_I_-_Google_Art_Project_%28_AGDdr3EHmNGyA%29.jpg',
    verhaeltnis: 0.7914,
    funde: [
      GemaeldeFund(
        'Das magische Quadrat',
        'Suche die Tafel mit Zahlen.',
        'Jede Reihe, jede Spalte und beide Diagonalen ergeben 34. Auch '
            'die vier Ecken zusammen. In der untersten Reihe stehen 15 und 14'
            ' nebeneinander: 1514, das Jahr des Bildes.',
        0.75,
        0.14,
        0.92,
        0.27,
      ),
      GemaeldeFund(
        'Das Vieleck',
        'Ein großer Stein mit seltsamer Form.',
        'Über die Form dieses Körpers streiten Mathematiker bis heute. '
            'Manche sehen darin einen blassen Schädel.',
        0.04,
        0.32,
        0.39,
        0.59,
      ),
      GemaeldeFund(
        'Die Fledermaus',
        'Sie trägt den Titel des Bildes.',
        'Auf ihren Flügeln steht MELENCOLIA I. Wofür die I steht, ist '
            'nicht geklärt.',
        0.03,
        0.13,
        0.29,
        0.23,
      ),
      GemaeldeFund(
        'Schlüssel und Beutel',
        'Sie hängen am Kleid.',
        'Hier hat Dürer selbst verraten, was er meint. Auf einer '
            'Vorzeichnung notierte er, dass die Schlüssel für Macht und der '
            'Beutel für Reichtum stehen.',
        0.59,
        0.64,
        0.9,
        0.9,
      ),
      GemaeldeFund(
        'Die Sanduhr',
        'Sie hängt an der Wand.',
        'Sie misst die Zeit, die bleibt. Im selben Jahr starb Dürers '
            'Mutter.',
        0.62,
        0.04,
        0.74,
        0.25,
      ),
    ],
    quellen: [
      ('Wikipedia, Melencolia I', 'https://de.wikipedia.org/wiki/Melencolia_I'),
      (
        'Wikipedia, Melencolia I (englisch)',
        'https://en.wikipedia.org/wiki/Melencolia_I'
      ),
    ],
  ),
  Gemaelde(
    id: 'sprichwoerter',
    titel: 'Die niederländischen Sprichwörter',
    maler: 'Pieter Bruegel der Ältere, 1559',
    ort: 'Gemäldegalerie, Berlin',
    kurz: 'Jeder hier tut etwas Unsinniges. Jede Szene ist ein Sprichwort, '
        'über hundert sind versteckt.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7e/Piet'
        'er_Brueghel_the_Elder_-_The_Dutch_Proverbs_-_Google_Art_Projec'
        't.jpg/3840px-Pieter_Brueghel_the_Elder_-_The_Dutch_Proverbs_-_'
        'Google_Art_Project.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:Pieter_Brueghel_the_El'
        'der_-_The_Dutch_Proverbs_-_Google_Art_Project.jpg',
    verhaeltnis: 1.4121,
    funde: [
      GemaeldeFund(
        'Mit dem Kopf durch die Wand',
        'Jemand versucht es links unten mit Gewalt.',
        'Das Sprichwort kennen wir noch heute: Er will mit dem Kopf durch'
            ' die Wand.',
        0.12,
        0.75,
        0.21,
        0.94,
      ),
      GemaeldeFund(
        'Der Katze die Schelle umhängen',
        'Ein Mann in Rüstung beschäftigt sich mit einem Tier.',
        'Er bindet der Katze eine Glocke um. Gemeint ist: etwas '
            'Gefährliches wagen oder eine Sache laut bekannt machen.',
        0.21,
        0.62,
        0.3,
        0.74,
      ),
      GemaeldeFund(
        'Der blaue Mantel',
        'Eine Frau in Rot hilft einem Mann beim Anziehen.',
        'Sie hängt ihrem Mann den blauen Mantel um. Das hieß: Sie betrügt'
            ' ihn. Nach dieser Szene wurde das Bild früher auch genannt.',
        0.4,
        0.64,
        0.51,
        0.88,
      ),
      GemaeldeFund(
        'Rosen vor die Säue',
        'Jemand wirft etwas Schönes auf den Boden.',
        'Wir sagen heute „Perlen vor die Säue werfen“: etwas Wertvolles '
            'an jemanden geben, der es nicht zu schätzen weiß.',
        0.55,
        0.65,
        0.67,
        0.88,
      ),
      GemaeldeFund(
        'Die verkehrte Welt',
        'Schau links an die Hauswand.',
        'Eine Weltkugel hängt auf dem Kopf. Alles ist anders, als es sein'
            ' sollte. Auch das war ein Name des Bildes.',
        0.03,
        0.385,
        0.08,
        0.485,
      ),
      GemaeldeFund(
        'Die Welt auf dem Daumen',
        'Suche rechts unten einen eleganten Herrn.',
        'Er lässt die Welt auf seinem Daumen tanzen. Alles läuft nach '
            'seinem Willen.',
        0.65,
        0.72,
        0.765,
        0.975,
      ),
    ],
    quellen: [
      (
        'Wikipedia, Die niederländischen Sprichwörter',
        'https://de.wikipedia.org/wiki/Die_niederl%C3%A4ndischen_Spri'
            'chw%C3%B6rter'
      ),
      (
        'Wikipedia, Netherlandish Proverbs (englisch)',
        'https://en.wikipedia.org/wiki/Netherlandish_Proverbs'
      ),
    ],
  ),
  Gemaelde(
    id: 'meninas',
    titel: 'Las Meninas',
    maler: 'Diego Velázquez, 1656',
    ort: 'Museo del Prado, Madrid',
    kurz: 'Wen malt der Maler hier eigentlich? Die Antwort hängt im '
        'Hintergrund.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/31/Las_'
        'Meninas,_by_Diego_Vel%C3%A1zquez,_from_Prado_in_Google_Earth.j'
        'pg/1920px-Las_Meninas,_by_Diego_Vel%C3%A1zquez,_from_Prado_in_'
        'Google_Earth.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:Las_Meninas%2C_by_Dieg'
        'o_Vel%C3%A1zquez%2C_from_Prado_in_Google_Earth.jpg',
    verhaeltnis: 0.8689,
    funde: [
      GemaeldeFund(
        'Der Spiegel',
        'Suche an der Rückwand das hellste Rechteck neben der Tür.',
        'Er zeigt das Königspaar. Es steht also dort, wo du gerade '
            'stehst.',
        0.375,
        0.51,
        0.465,
        0.62,
      ),
      GemaeldeFund(
        'Das rote Kreuz',
        'Schau dem Maler auf die Brust.',
        'Das Kreuz des Santiago-Ordens. Velázquez bekam es erst 1659, '
            'drei Jahre nach dem Bild. Es wurde später hinzugefügt.',
        0.215,
        0.56,
        0.26,
        0.62,
      ),
      GemaeldeFund(
        'Der Mann in der Tür',
        'Jemand kommt oder geht.',
        'José Nieto, ein Hofbeamter. Ob er den Raum verlässt oder '
            'betritt, lässt das Bild offen.',
        0.545,
        0.52,
        0.62,
        0.665,
      ),
      GemaeldeFund(
        'Die große Leinwand',
        'Sie steht am linken Rand.',
        'Wir sehen nur die Rückseite. Was darauf entsteht, verrät '
            'Velázquez nicht.',
        0.0,
        0.13,
        0.17,
        0.98,
      ),
    ],
    quellen: [
      ('Wikipedia, Las Meninas', 'https://de.wikipedia.org/wiki/Las_Meninas'),
      (
        'Wikipedia, Las Meninas (englisch)',
        'https://en.wikipedia.org/wiki/Las_Meninas'
      ),
    ],
  ),
  Gemaelde(
    id: 'primavera',
    titel: 'Primavera',
    maler: 'Sandro Botticelli, um 1480',
    ort: 'Uffizien, Florenz',
    kurz: 'Ein Frühlingsfest unter Orangenbäumen. Rechts geschieht eine '
        'Verwandlung.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3c/Bott'
        'icelli-primavera.jpg/1920px-Botticelli-primavera.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:Botticelli-primavera.j'
        'pg',
    verhaeltnis: 1.5214,
    funde: [
      GemaeldeFund(
        'Blumen aus dem Mund',
        'Schau auf die zweite Frau von rechts.',
        'Der Nymphe Chloris fallen Blumen aus dem Mund. Beim Dichter Ovid'
            ' wird sie so zur Göttin Flora, die gleich neben ihr schon geht.',
        0.715,
        0.32,
        0.79,
        0.42,
      ),
      GemaeldeFund(
        'Der blaue Windgott',
        'Ganz rechts greift jemand zu.',
        'Zephyr, der Westwind, mit aufgeblasenen Wangen. Er packt '
            'Chloris.',
        0.76,
        0.18,
        1.0,
        0.5,
      ),
      GemaeldeFund(
        'Amor mit verbundenen Augen',
        'Er fliegt über der Mitte.',
        'Er zielt, ohne zu sehen. Liebe trifft blind.',
        0.43,
        0.0,
        0.6,
        0.155,
      ),
      GemaeldeFund(
        'Merkur vertreibt die Wolken',
        'Ganz links hebt jemand den Arm.',
        'Der Götterbote schiebt mit seinem Stab kleine Wolken weg. Den '
            'anderen kehrt er den Rücken zu.',
        0.0,
        0.0,
        0.12,
        0.25,
      ),
    ],
    quellen: [
      (
        'Wikipedia, Primavera',
        'https://de.wikipedia.org/wiki/Primavera_(Botticelli)'
      ),
      (
        'Wikipedia, Primavera (englisch)',
        'https://en.wikipedia.org/wiki/Primavera_(Botticelli)'
      ),
    ],
  ),
  Gemaelde(
    id: 'ikarus',
    titel: 'Landschaft mit dem Sturz des Ikarus',
    maler: 'Nach Pieter Bruegel dem Älteren, um 1560',
    ort: 'Königliche Museen, Brüssel',
    kurz: 'Ikarus stürzt vom Himmel ins Meer. Such ihn. Niemand im Bild '
        'bemerkt ihn.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c2/Piet'
        'er_Bruegel_de_Oude_-_De_val_van_Icarus.jpg/1920px-Pieter_Brueg'
        'el_de_Oude_-_De_val_van_Icarus.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:Pieter_Bruegel_de_Oude'
        '_-_De_val_van_Icarus.jpg',
    verhaeltnis: 1.5647,
    funde: [
      GemaeldeFund(
        'Ikarus',
        'Nahe beim großen Schiff.',
        'Nur seine Beine ragen noch aus dem Wasser. Der Held der Sage ist'
            ' eine Kleinigkeit am Rand.',
        0.825,
        0.69,
        0.895,
        0.795,
      ),
      GemaeldeFund(
        'Die Sonne',
        'Sie steht am Horizont.',
        'Sie geht gerade unter oder auf. Dabei soll ihre Hitze das Wachs '
            'der Flügel geschmolzen haben.',
        0.63,
        0.2,
        0.685,
        0.265,
      ),
      GemaeldeFund(
        'Der Hirte',
        'Er schaut nach oben, aber in die falsche Richtung.',
        'In einer anderen Fassung fliegt dort noch Dädalus, der Vater. '
            'Hier starrt der Hirte ins Leere.',
        0.485,
        0.48,
        0.55,
        0.66,
      ),
      GemaeldeFund(
        'Der Angler',
        'Unten rechts am Ufer.',
        'Auch er bemerkt nichts. Ein flämisches Sprichwort sagt: Und der '
            'Bauer pflügte weiter.',
        0.835,
        0.86,
        0.91,
        0.975,
      ),
    ],
    quellen: [
      (
        'Wikipedia, Landscape with the Fall of Icarus (englisch)',
        'https://en.wikipedia.org/wiki/Landscape_with_the_Fall_of_Ica'
            'rus'
      ),
    ],
  ),
  Gemaelde(
    id: 'gisze',
    titel: 'Der Kaufmann Georg Gisze',
    maler: 'Hans Holbein der Jüngere, 1532',
    ort: 'Gemäldegalerie, Berlin',
    kurz: 'Ein junger Kaufmann aus Danzig in seinem Büro in London. Jeder '
        'Gegenstand erzählt etwas über ihn.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/01/Hans'
        '_Holbein_der_J%C3%BCngere_-_Der_Kaufmann_Georg_Gisze_-_Google_'
        'Art_Project.jpg/1920px-Hans_Holbein_der_J%C3%BCngere_-_Der_Kau'
        'fmann_Georg_Gisze_-_Google_Art_Project.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:Hans_Holbein_der_J%C3%'
        'BCngere_-_Der_Kaufmann_Georg_Gisze_-_Google_Art_Project.jpg',
    verhaeltnis: 0.8758,
    funde: [
      GemaeldeFund(
        'Sein Leitspruch',
        'Er steht links an der Wand.',
        '„Nulla sine merore voluptas“: Keine Freude ohne Leid.',
        0.0,
        0.25,
        0.14,
        0.31,
      ),
      GemaeldeFund(
        'Die Nelken',
        'In der Glasvase.',
        'Nelken standen für eine Verlobung. Drei Jahre nach dem Bild '
            'heiratete er.',
        0.22,
        0.48,
        0.46,
        0.61,
      ),
      GemaeldeFund(
        'Die kleine Uhr',
        'Sie liegt auf dem Tisch.',
        'Sie erinnert daran, wie schnell die Zeit vergeht.',
        0.475,
        0.84,
        0.555,
        0.93,
      ),
      GemaeldeFund(
        'Der Zettel',
        'Über seinem Kopf.',
        'Hier steht sein Alter: im 34. Jahr, 1532.',
        0.26,
        0.015,
        0.44,
        0.11,
      ),
      GemaeldeFund(
        'Die Briefe an der Wand',
        'Rechts klemmen viele Papiere.',
        'Post von Geschäftsfreunden. Sein Name ist darauf verschieden '
            'geschrieben.',
        0.79,
        0.34,
        0.97,
        0.5,
      ),
    ],
    quellen: [
      (
        'Wikipedia, Portrait of Georg Giese (englisch)',
        'https://en.wikipedia.org/wiki/Portrait_of_Georg_Giese'
      ),
    ],
  ),
  Gemaelde(
    id: 'malkunst',
    titel: 'Die Malkunst',
    maler: 'Jan Vermeer, um 1666',
    ort: 'Kunsthistorisches Museum, Wien',
    kurz: 'Ein Maler bei der Arbeit, von hinten gesehen. Im Leuchter steckt '
        'Politik.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5e/Jan_'
        'Vermeer_-_The_Art_of_Painting_-_Google_Art_Project.jpg/1920px-'
        'Jan_Vermeer_-_The_Art_of_Painting_-_Google_Art_Project.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:Jan_Vermeer_-_The_Art_'
        'of_Painting_-_Google_Art_Project.jpg',
    verhaeltnis: 0.8416,
    funde: [
      GemaeldeFund(
        'Der doppelte Adler',
        'Schau dir den Leuchter genau an.',
        'Der Doppeladler der Habsburger. Er könnte auf das Kaiserreich '
            'anspielen. Kerzen stecken keine im Leuchter.',
        0.6,
        0.045,
        0.71,
        0.14,
      ),
      GemaeldeFund(
        'Die Falte in der Karte',
        'Die Landkarte ist nicht glatt.',
        'Die Karte zeigt die siebzehn Provinzen der Niederlande, so wie '
            'sie vor der Teilung waren. Manche sehen in der Falte einen '
            'Hinweis auf die Trennung.',
        0.64,
        0.25,
        0.71,
        0.44,
      ),
      GemaeldeFund(
        'Die Maske',
        'Sie liegt auf dem Tisch.',
        'Eine übergroße Maske aus Gips. Ihre Bedeutung ist umstritten.',
        0.26,
        0.59,
        0.4,
        0.665,
      ),
      GemaeldeFund(
        'Die Frau in Blau',
        'Sie steht am Fenster.',
        'Mit Trompete, Buch und Lorbeerkranz gilt sie meist als Clio, die'
            ' Muse der Geschichte.',
        0.25,
        0.38,
        0.47,
        0.6,
      ),
    ],
    quellen: [
      ('Wikipedia, Die Malkunst', 'https://de.wikipedia.org/wiki/Die_Malkunst'),
      (
        'Wikipedia, The Art of Painting (englisch)',
        'https://en.wikipedia.org/wiki/The_Art_of_Painting'
      ),
    ],
  ),
  Gemaelde(
    id: 'triumph',
    titel: 'Der Triumph des Todes',
    maler: 'Pieter Bruegel der Ältere, um 1562',
    ort: 'Museo del Prado, Madrid',
    kurz: 'Ein Heer von Skeletten holt alle, vom König bis zum Bauern. Das '
        'Bild ist drastisch.',
    gross: 'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b3/The_'
        'Triumph_of_Death_by_Pieter_Bruegel_the_Elder.jpg/3840px-The_Tr'
        'iumph_of_Death_by_Pieter_Bruegel_the_Elder.jpg',
    seite: 'https://commons.wikimedia.org/wiki/File:The_Triumph_of_Death_b'
        'y_Pieter_Bruegel_the_Elder.jpg',
    verhaeltnis: 1.4013,
    funde: [
      GemaeldeFund(
        'Die Totenglocke',
        'Links oben wird geläutet.',
        'Skelette ziehen am Seil. Sie läuten der ganzen Welt das Ende '
            'ein.',
        0.01,
        0.16,
        0.085,
        0.3,
      ),
      GemaeldeFund(
        'Der König und die leere Uhr',
        'Ganz unten links.',
        'Der König greift noch nach seinem Geld. Ein Skelett hält ihm das'
            ' Stundenglas hin, seine Zeit ist um.',
        0.0,
        0.76,
        0.14,
        0.98,
      ),
      GemaeldeFund(
        'Das Skelett mit dem roten Hut',
        'Es hilft jemandem.',
        'Es trägt zum Spott einen Kardinalshut und stützt einen Kardinal '
            'auf seinem letzten Weg.',
        0.165,
        0.78,
        0.295,
        1.0,
      ),
      GemaeldeFund(
        'Der Narr unter dem Tisch',
        'Er sucht rechts Schutz.',
        'Er kriecht unter das Tischtuch. Daneben liegen Spielbrett und '
            'Karten am Boden.',
        0.75,
        0.81,
        0.84,
        0.91,
      ),
      GemaeldeFund(
        'Das Liebespaar',
        'Rechts unten in der Ecke.',
        'Die beiden machen Musik und sehen nur einander. Das Skelett '
            'hinter ihnen spielt schon mit.',
        0.87,
        0.81,
        1.0,
        0.98,
      ),
    ],
    quellen: [
      (
        'Wikipedia, The Triumph of Death (englisch)',
        'https://en.wikipedia.org/wiki/The_Triumph_of_Death'
      ),
    ],
  ),
];
