// Real pictures, films, sounds, files and books with their origin.
// What was found out stands in the text; there is no mark beside it.

class ArchivePicture {
  const ArchivePicture(this.title, this.when, this.told, this.known, this.by,
      this.asset, this.page,
      {this.loesung = '', this.frage = '', this.kirlian = false});

  final String title;
  final String when;
  final String told;
  final String known;

  /// Photographer and licence.
  final String by;

  /// Path in the bundle, or below pages_extra/ when it starts with vorhang/.
  final String asset;

  /// File name at Wikimedia Commons.
  final String page;

  /// Answer in "Echt oder gefälscht?": Echt, Gefälscht or Ungeklärt. Empty
  /// when the picture is not part of it.
  final String loesung;

  /// What the quiz says before the answer, when [told] gives it away.
  final String frage;
  bool get quiz => loesung.isNotEmpty;
  final bool kirlian;
}

/// Item of the Internet Archive.
class ArchiveItem {
  const ArchiveItem(this.id, this.title, this.sub, this.text,
      [this.parts = const []])
      : seiten = 0;

  /// Something to read: its pages are shown as pictures.
  const ArchiveItem.akte(this.id, this.title, this.sub, this.text, this.seiten)
      : parts = const [];

  final String id;
  final String title;
  final String sub;
  final String text;

  /// Name and file of what can be played here.
  final List<(String, String)> parts;

  /// Number of scanned pages, 0 for films and audio books.
  final int seiten;

  /// Scan of page [n], counted from 0.
  String seite(int n) =>
      'https://archive.org/download/$id/page/n${n}_w1000.jpg';

  /// Small cover picture.
  String get vorschau => 'https://archive.org/services/img/$id';

  Uri address(String file) => Uri.https('archive.org', '/download/$id/$file');
}

class ArchiveSound {
  const ArchiveSound(this.title, this.sub, this.text, this.by, this.url);

  final String title;
  final String sub;
  final String text;
  final String by;
  final String url;
}

const archivePictures = [
  ArchivePicture(
      'Mary Lincoln und ihr toter Mann',
      'Um 1870, USA',
      'Hinter der Witwe von Präsident Lincoln steht eine helle Gestalt und legt ihr die Hände auf die Schultern.',
      'Der Fotograf Mumler kam 1869 wegen Betrugs vor Gericht. Er wurde freigesprochen, weil niemand den Trick sicher zeigen konnte. Heute gilt das Bild als Doppelbelichtung.',
      'William H. Mumler, gemeinfrei',
      'assets/archive/a00.webp',
      'Mumler (Lincoln).jpg',
      loesung: 'Gefälscht'),
  ArchivePicture(
      'Der Sohn am Steuer',
      'Um 1920, Großbritannien',
      'Ein Paar lehnt am Auto. Am Steuer erscheint eine Gestalt, die die beiden für ihren verstorbenen Sohn hielten.',
      'William Hope wurde 1922 beim Austauschen von Fotoplatten ertappt. Das Bild gilt als Doppelbelichtung.',
      'William Hope, National Media Museum, ohne bekannte Rechte',
      'assets/archive/a01.webp',
      'Couple with a spirit in their car (8702358128).jpg',
      loesung: 'Gefälscht'),
  ArchivePicture(
      'Paar mit junger Frau',
      'Um 1920, Großbritannien',
      'Über einem Paar schwebt das Gesicht einer jungen Frau.',
      'Auch dieses Bild ist von William Hope, der beim Austauschen von Fotoplatten ertappt wurde.',
      'William Hope, National Media Museum, gemeinfrei',
      'assets/archive/a02.webp',
      'A couple with a young female spirit.jpg',
      loesung: 'Gefälscht',
      frage: 'Über einem Paar schwebt das Gesicht einer jungen Frau.'),
  ArchivePicture(
      'Henri Robin und das Gespenst',
      '1863, Frankreich',
      'Ein Mann ringt mit einem durchsichtigen Gespenst.',
      'Das Bild war nie als echt gedacht. Der Zauberkünstler Robin warb damit für seine Bühnenschau.',
      'Eugène Thiébault, gemeinfrei',
      'assets/archive/a03.webp',
      'Henri Robin et un spectre.jpg',
      loesung: 'Gefälscht'),
  ArchivePicture(
      'Gestalt im Tuch',
      '19. Jahrhundert, Großbritannien',
      'Zwischen den Lebenden zeigen sich ein verhülltes Kind und eine Gestalt im Hintergrund.',
      'Der Zauberkünstler William Marriott zeigte das Bild 1910 als Beispiel für Betrug.',
      'Frederick Hudson, gemeinfrei',
      'assets/archive/a04.webp',
      'Frederick Hudson fake spirit photograph.png'),
  ArchivePicture(
      'Houdini trifft Lincoln',
      '1920er Jahre, USA',
      'Der Zauberkünstler Houdini sitzt beim längst verstorbenen Präsidenten Lincoln.',
      'Houdini ließ das Bild selbst machen. Er wollte zeigen, wie leicht solche Fotos zu fälschen sind.',
      'Im Auftrag von Harry Houdini, gemeinfrei',
      'assets/archive/a05.webp',
      'Houdini and Lincoln.jpg',
      loesung: 'Gefälscht'),
  ArchivePicture(
      'So entsteht ein Geisterbild',
      '1932',
      'Ein durchsichtiger Geist steht im Raum.',
      'Das Bild wurde als Anleitung gemacht: zwei Aufnahmen auf derselben Platte.',
      'Frederick D. Ryder, gemeinfrei',
      'assets/archive/a06.webp',
      'Double exposure ghost photograph.png'),
  ArchivePicture(
      'Erscheinung bei der Herzogin',
      'Vor 1895, Frankreich',
      'Bei einer Sitzung im Haus der Herzogin von Pomar soll eine Gestalt erschienen sein.',
      'Wie das Bild entstand, ist nicht überliefert. Doppelbelichtung war damals schon bekannt.',
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a07.webp',
      'Apparition chez la duchesse de Pomar.jpg'),
  ArchivePicture(
      'Fund im Museumsarchiv',
      'Frühes 20. Jahrhundert, Großbritannien',
      'Das Museum in Tyne and Wear fand eine Reihe Glasbilder mit dem Titel „Psychische Fotografie aus neuem Blickwinkel“. Dieses zeigt einen hellen Streifen, der wie Stoff aussieht.',
      'Wer sie gemacht hat und wie, ist offen.',
      'Tyne & Wear Archives & Museums, ohne bekannte Rechte',
      'assets/archive/a08.webp',
      'A Psychic Apparition.jpg'),
  ArchivePicture(
      'Der Hund, der schon tot war',
      'Vor 1939',
      'Links soll der Kopf eines Terriers zu sehen sein, der Wochen vorher gestorben war.',
      'Fotograf und Umstände sind unbekannt. Prüfen lässt sich das nicht mehr.',
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a09.webp',
      'Dog spirit photograph.png'),
  ArchivePicture(
      'Gestalt bei Madame d’Espérance',
      'Um 1890',
      'Neben dem Medium steht eine verschleierte Gestalt, die angeblich aus dem Nichts kam.',
      'Madame d’Espérance wurde mehrmals beschuldigt, selbst die Gestalt zu spielen. Bewiesen ist die Erscheinung nicht.',
      'Aus einem Buch von Cesare Lombroso, gemeinfrei',
      'assets/archive/a10.webp',
      'Madame D\'Esperance materialization.png'),
  ArchivePicture(
      'Der Tisch schwebt',
      '25. November 1898, Frankreich',
      'Im Haus des Astronomen Camille Flammarion hebt sich ein Tisch vor Zeugen. Das Medium ist Eusapia Palladino.',
      'Die Aufnahme ist nicht nachbearbeitet. Palladino wurde aber mehrmals dabei ertappt, wie sie mit Fuß oder Hand nachhalf. Manche Forscher blieben trotzdem überzeugt.',
      'H. Mairet, gemeinfrei',
      'assets/archive/a11.webp',
      'Eusapia-Palladino-levitation--table.jpg'),
  ArchivePicture(
      'Schwebender Tisch in Genua',
      '31. Mai 1901, Italien',
      'Professoren und ein Kapitän sitzen um einen Tisch, der sich hebt.',
      'Die Namen der Zeugen stehen im Buch des Psychiaters Enrico Morselli. Er hielt die Kraft für echt, aber nicht für Geister.',
      'Enrico Morselli, gemeinfrei',
      'assets/archive/a12.webp',
      'Levitazione durante seduta spiritica del 31 maggio 1901.jpg'),
  ArchivePicture(
      'Abdruck einer Geisterhand',
      'Um 1900, Italien',
      'Nach einer Sitzung mit Palladino fand sich der Abdruck einer Hand im Ton.',
      'Der Gipsabguss liegt heute in der Bibliothek von Mantua. Ob das Medium selbst in den Ton griff, konnte niemand ausschließen.',
      'Ercole Chiaia, gemeinfrei',
      'assets/archive/a13.webp',
      'Cast of the hand of the ghost John King.jpg',
      loesung: 'Ungeklärt'),
  ArchivePicture(
      'Messgerät für ein Medium',
      '1909, Italien',
      'Mit solchen Geräten wollten Forscher messen, ob Palladino Dinge ohne Berührung bewegt.',
      'Die Versuche gab es wirklich. Über das Ergebnis stritten die Forscher.',
      'Aus einem Buch von Cesare Lombroso, gemeinfrei',
      'assets/archive/a14.webp',
      'Palladino experimental apparatus.png',
      loesung: 'Echt',
      frage:
          'Dieses Gerät soll Herzschlag und Kraft eines Mediums aufgezeichnet haben.'),
  ArchivePicture(
      'Tisch in der Luft',
      '1909',
      'Bei einer Sitzung im Haus eines Barons hängt der Tisch in der Luft.',
      'Ein Pressefoto ohne überlieferte Prüfung. Solche Tische ließen sich auch mit Knie und Fuß heben.',
      'Bain News Service, gemeinfrei',
      'assets/archive/a15.webp',
      'Seance at Baron von Erhardt\'s - Table in air LCCN2014683127.jpg'),
  ArchivePicture(
      'Lichtflecken in Bristol',
      '1872, England',
      'Der Fotograf John Beattie wollte prüfen, ob Geisterfotos echt sind. Auf seinen eigenen Platten erschienen helle Formen.',
      'Beattie galt als ehrlich und fand keine Erklärung. Fehler in der Platte oder ein Helfer sind möglich.',
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a16.webp',
      'John Beattie Eugene Rochas seance.jpg',
      loesung: 'Ungeklärt'),
  ArchivePicture(
      'Franek Kluski mit Phantom',
      'Um 1920, Polen',
      'Neben dem Medium zeigt sich eine Gestalt.',
      'Auf dem Foto sieht die Gestalt nach Stoff aus. Offen wird bis heute über seine Handabgüsse aus Wachs gestritten.',
      'Norbert Okołowicz, gemeinfrei',
      'assets/archive/a17.webp',
      'Franek Kluski medium.jpg'),
  ArchivePicture(
      'Linda Gazzera',
      '1909, Italien',
      'Aus dem Medium soll ein Stoff treten, der ein Gesicht bildet.',
      'Kritiker erkannten flache Bilder und Stoff.',
      'Doctor Imoda, gemeinfrei',
      'assets/archive/a18.webp',
      'Ectoplasm emanated by Linda Gazzera.jpg',
      loesung: 'Gefälscht'),
  ArchivePicture(
      'Das Gesicht aus der Zeitung',
      '27. November 1912',
      'Das Medium Eva C. von hinten. Von vorn sah man bei ihr ein fremdes Gesicht, hier sieht man das Papier dahinter.',
      'Es war aus der Zeitschrift „Le Miroir“ ausgeschnitten. Man konnte sogar Buchstaben lesen.',
      'Schrenck-Notzing, A. von (Albert), gemeinfrei',
      'assets/archive/a19.webp',
      'EvaC-medium-27-nov-1912.jpg',
      loesung: 'Gefälscht'),
  ArchivePicture(
      'Helen Duncan',
      '1928, Schottland',
      'Eine Geistergestalt steht neben dem Medium.',
      'Die Gestalt besteht aus Tüchern und einer Maske. Duncan kam 1944 ins Gefängnis, nach einem alten Gesetz gegen Zauberei.',
      'Harvey Metcalfe, gemeinfrei',
      'assets/archive/a20.webp',
      'Helen Duncan fake ectoplasm.jpg',
      loesung: 'Gefälscht'),
  ArchivePicture(
      'Einer Nielsen',
      '1930, Dänemark',
      'Aus dem Mund des Mediums quillt ein heller Stoff.',
      'Nielsen wurde 1922 in Oslo des Betrugs überführt.',
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a21.webp',
      'Einer Nielsen 1930.png',
      loesung: 'Gefälscht'),
  ArchivePicture(
      'Die Hand von „Margery“',
      'Um 1930, USA',
      'Eine fremde Hand drückt ihren Daumen in Wachs.',
      'Der Daumenabdruck gehörte ihrem Zahnarzt, und der lebte noch.',
      'Aus einem Buch von Stanley De Brath, gemeinfrei',
      'assets/archive/a22.webp',
      'Mina Crandon materialized hand.png',
      loesung: 'Gefälscht'),
  ArchivePicture(
      'Silver Belle',
      '1953, USA',
      'Der Geist „Silver Belle“ steht neben dem Medium.',
      'Die Gestalt wurde als verkleidete Person entlarvt.',
      'Jack Edwards, gemeinfrei',
      'assets/archive/a23.webp',
      'Silver Belle Fraud.jpg'),
  ArchivePicture(
      'Der Trick mit dem Stoff',
      '1922',
      'Ein Zauberkünstler zeigt, wie Ektoplasma gemacht wird.',
      'Carlos María de Heredia war Priester und Zauberkünstler. Er führte die Tricks öffentlich vor.',
      'Aus dem Buch von C. M. de Heredia, gemeinfrei',
      'assets/archive/a24.webp',
      'Magician Heredia with fake ectoplasm.png'),
  ArchivePicture(
      'Geister von der Stange',
      '1910, Großbritannien',
      'Der Zauberkünstler Marriott steht zwischen gekauften Geisterfiguren.',
      'Es gab einen geheimen Katalog, aus dem Medien solche Figuren bestellen konnten.',
      'William Marriott, gemeinfrei',
      'assets/archive/a25.webp',
      'William Marriott with fake materializations.png',
      loesung: 'Gefälscht',
      frage: 'Ein Mann sitzt ruhig zwischen drei Geistern.'),
  ArchivePicture(
      'Houdini deckt auf',
      'Um 1925, New York',
      'Houdini zeigt einer Runde von Männern, womit Medien ihr Publikum täuschten.',
      'Er suchte nach dem Tod seiner Mutter selbst ein echtes Medium und fand keines.',
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a26.webp',
      'Houdini displays tricks of fraudulent mediums.jpg',
      loesung: 'Echt',
      frage:
          'Ein berühmter Entfesselungskünstler zeigt einer Runde von Männern, wie Geister am Tisch arbeiten.'),
  ArchivePicture(
      'Faradays Tischversuch',
      '1853, England',
      'Der Physiker Michael Faraday prüfte, warum sich Tische beim Tischrücken drehen.',
      'Die Hände schoben unbewusst. Heute nennt man das ideomotorischen Effekt.',
      'Michael Faraday, gemeinfrei',
      'assets/archive/a27.webp',
      'Faraday apparatus for ideomotor effect on table turning.png',
      loesung: 'Echt',
      frage:
          'Hände liegen auf einem Brett mit einem langen Zeiger. So soll ein bekannter Physiker das Tischrücken geprüft haben.'),
  ArchivePicture(
      'Koffer eines Geisterjägers',
      '1936, Großbritannien',
      'Kameras, Siegel für Türen, Maßband, Taschenlampe und Pulver für Fingerabdrücke.',
      'Der Koffer gehörte Harry Price, dem bekanntesten Geisterjäger seiner Zeit.',
      'Harry Price, gemeinfrei',
      'assets/archive/a28.webp',
      'Ghost kit.jpg',
      loesung: 'Echt',
      frage:
          'Kameras, Siegel, Fernglas und Pulver: So soll ein Geisterjäger 1936 gereist sein.'),
  ArchivePicture(
      'Ruine von Borley',
      '1944, England',
      'Das Pfarrhaus galt als Englands Haus mit dem meisten Spuk.',
      'Es brannte 1939 ab. Spätere Prüfer warfen Harry Price vor, einiges übertrieben zu haben.',
      'Noel F. Busch, gemeinfrei',
      'assets/archive/a29.webp',
      'Borley Rectory ruins.png'),
  ArchivePicture(
      'Hanussen bei der Sitzung',
      'Um 1928, Berlin',
      'Der Hellseher Hanussen in der Mitte einer Runde.',
      'Er war ein Bühnenkünstler mit Tricks und großem Einfluss. 1933 wurde er ermordet.',
      'Aus einem Buch von Richard Lewinsohn, gemeinfrei',
      'assets/archive/a30.webp',
      'Erik Jan Hanussen seance.png'),
  ArchivePicture(
      'Sitzung in Sydney',
      '1939, Australien',
      'Ein Mann und eine Frau mit verbundenen Augen sitzen vor einem Vorhang und hoffen auf Nachricht von Toten.',
      'Das Foto zeigt den Ablauf einer echten Sitzung, keine Erscheinung.',
      'Ray Olsen, gemeinfrei',
      'assets/archive/a31.webp',
      'Seance, Balmain, 1939 slnsw.jpg'),
  ArchivePicture(
      'Die Schwestern Fox',
      '1852, USA',
      'Mit Klopfzeichen im Haus der Schwestern begann 1848 die große Geisterbewegung.',
      '1888 sagte Margaret, sie habe mit den Zehen geknackt. Ein Jahr später nahm sie das zurück.',
      'N. Currier, gemeinfrei',
      'assets/archive/a32.webp',
      'Mrs. Fish and the Misses Fox LCCN2002710596 (cropped).jpg'),
  ArchivePicture(
      'Nebel am Friedhof',
      '2004, USA',
      'Auf dem Union-Friedhof in Connecticut liegt ein heller Nebel um die fotografierte Person.',
      'Atem vor dem Blitz oder feuchte Luft sehen genauso aus. Geprüft wurde es nicht.',
      '2112guy, gemeinfrei',
      'assets/archive/a33.webp',
      'Unioncemetery02.jpg'),
  ArchivePicture(
      'Kirlian-Foto einer Hand',
      '21. Jahrhundert',
      'Um die Finger leuchtet ein Kranz.',
      'Hohe Spannung lässt die Luft an der Haut leuchten. Feuchte und Druck ändern das Bild. Eine Seele zeigt es nicht.',
      'C4r0, CC BY-SA 3.0',
      'assets/archive/a34.webp',
      'C4r0 kirlian photography hand.jpg',
      loesung: 'Echt',
      frage:
          'Eine Hand liegt im Dunkeln, und um die Finger leuchtet es. Nachbearbeitet oder wirklich so fotografiert?',
      kirlian: true),
  ArchivePicture(
      'Zwei Fingerkuppen',
      '2005',
      'Zwei Finger mit Strahlenkranz.',
      'Derselbe Finger sieht jede Minute etwas anders aus, weil sich der Schweiß auf der Haut ändert.',
      'Joe wiki, gemeinfrei',
      'assets/archive/a35.webp',
      'Kirlian finger 2a.jpg',
      kirlian: true),
  ArchivePicture(
      'Blatt einer Buntnessel',
      '1980',
      'Das Blatt leuchtet an Rand und Adern.',
      'Ein frisches Blatt leuchtet stärker, weil es mehr Wasser enthält.',
      'MrX, CC BY-SA 3.0',
      'assets/archive/a36.webp',
      'Kirlian Photograph of a Coleus Leaf 1980.jpg',
      kirlian: true),
  ArchivePicture(
      'Tomate vor und nach dem Kochen',
      '2003',
      'Links und rechts dieselbe Frucht, einmal roh und einmal gekocht.',
      'Für manche ein Zeichen verlorener Lebenskraft. Gekochte Tomaten leiten den Strom aber auch anders.',
      'David Wolfie, gemeinfrei',
      'assets/archive/a37.webp',
      'Kirlian-pomodori.jpg',
      kirlian: true),
  ArchivePicture(
      'Münzen leuchten auch',
      '2005',
      'Auch Münzen haben einen Strahlenkranz.',
      'Das Leuchten braucht also kein Leben, nur Strom und Luft.',
      'Joe wiki, gemeinfrei',
      'assets/archive/a38.webp',
      'Kirlian coins.jpg',
      kirlian: true),
  ArchivePicture(
      'Riesenschatten in den Wolken',
      '2021, Giewont, Polen',
      'Auf einer Wolke unter dem Gipfel steht ein riesiger Schatten mit buntem Kranz.',
      'Es ist der Schatten des Gipfels, auf dem der Fotograf steht. Die Sonne steht hinter ihm, und die Wassertropfen in der Wolke werfen das Licht als Farbring zurück. Vom Brocken im Harz beschrieb Johann Esaias Silberschlag das 1780, daher der Name Brockengespenst.',
      'Adrian Tync, CC BY 4.0',
      'vorhang/brockengespenst.webp',
      'Giewont view Brocken spectre 2021.jpg',
      loesung: 'Echt'),
  ArchivePicture(
      'Feuer an der Flugzeugscheibe',
      '22. Januar 2025, US-Luftwaffe',
      'Vor der Scheibe eines Flugzeugs zucken blaue Lichtfäden.',
      'Das ist Elmsfeuer. In der Nähe von Gewittern lädt sich die Luft auf und leuchtet an Kanten und Spitzen. Seeleute sahen es an den Masten und hielten es für ein Zeichen des heiligen Erasmus.',
      'U.S. Air Force photo by Staff Sgt. Jackson Manske, gemeinfrei',
      'vorhang/elmsfeuer.webp',
      'St. Elmo\'s Fire flashing in front of the windshield of a U.S. Air Force KC-135 Stratotanker.jpg',
      loesung: 'Echt'),
  ArchivePicture(
      'Das Irrlicht im Moor',
      'Gemälde, um 1900',
      'Ein Licht tanzt über dem Moor. Viele Reisende schwören, so etwas gesehen zu haben.',
      'Gemalt ist es von Hermann Hendrich. Berichte über Irrlichter gibt es seit Jahrhunderten, ein sicheres Foto fehlt. Forscher vermuten brennendes Sumpfgas oder leuchtende Pilze, nachstellen ließ sich das Licht bisher nur zum Teil.',
      'Hermann Hendrich, gemeinfrei',
      'vorhang/irrlicht_hendrich.webp',
      'Will-o-the-wisp and snake by Hermann Hendrich 1823.jpg',
      loesung: 'Ungeklärt'),
  ArchivePicture(
      'Das Schiff, das schwebt',
      'Oceanside, Kalifornien',
      'Ein Frachter hängt verzerrt über dem Meer.',
      'Das ist eine Luftspiegelung, die Fata Morgana. Liegt warme Luft über kaltem Wasser, wird das Licht gebogen, und Schiffe erscheinen zu hoch, gestreckt oder doppelt. So erklärt man auch Berichte über den Fliegenden Holländer.',
      'RBTKTN, CC BY-SA 4.0',
      'vorhang/fata_morgana.webp',
      'A Fata Morgana of a cargo ship seen off the coast of Oceanside, California.jpg',
      loesung: 'Echt'),
  ArchivePicture(
      'Scheiben über den Bergen',
      'Boulder, Colorado, USA',
      'Glatte, linsenförmige Scheiben stehen still am Himmel.',
      'Es sind Linsenwolken. Wind strömt über ein Gebirge und bildet dahinter eine Welle, in der die Wolken stehen bleiben. Viele Meldungen über fliegende Untertassen gehen auf solche Wolken zurück.',
      'NOAA, gemeinfrei',
      'vorhang/linsenwolke.webp',
      'Lenticular clouds in Boulder CO - NOAA Earth System Research Laboratory.jpg',
      loesung: 'Echt'),
  ArchivePicture(
      'Drei Sonnen am Himmel',
      '18. Februar 2009, Fargo, USA',
      'Neben der Sonne stehen links und rechts zwei weitere helle Flecken.',
      'Das sind Nebensonnen. Kleine Eiskristalle in der Luft brechen das Licht. In alten Chroniken galten sie als Vorzeichen, zum Beispiel 1535 über Stockholm.',
      'Gopherboy6956, gemeinfrei',
      'vorhang/nebensonnen.webp',
      'Fargo Sundogs 2 18 09.jpg',
      loesung: 'Echt'),
  ArchivePicture(
      'Silbernes Leuchten um Mitternacht',
      '21. Juni 2019, Laboe an der Ostsee',
      'Lange nach Sonnenuntergang leuchten am Nordhimmel feine silberne Wellen.',
      'Das sind leuchtende Nachtwolken. Sie bestehen aus Eis und schweben rund 80 Kilometer hoch, wo die Sonne noch scheint, wenn es unten schon dunkel ist. Man sieht sie in Norddeutschland vor allem im Juni und Juli.',
      'Matthias Süßen, CC BY-SA 4.0',
      'vorhang/nachtwolken.webp',
      'Noctilucent-clouds-msu-6817.jpg',
      loesung: 'Echt'),
];

const archiveFilms = [
  ArchiveItem(
      'SirArthurConanDoyleSpeaks_272',
      'Conan Doyle spricht über Geister',
      '1927, 10 Minuten, englisch',
      'Der Erfinder von Sherlock Holmes erzählt, warum er an ein Leben nach dem Tod glaubt. Eine echte Tonaufnahme von ihm selbst.',
      [('Film', 'SirArthurConanDoyle_512kb.mp4')]),
  ArchiveItem(
      'NearDeathExperiences20151011Part2',
      'Menschen erzählen von ihrer Nahtoderfahrung',
      '2015, 66 Minuten, englisch',
      'Aufnahme eines Treffens. Öffnet die Seite des Internet Archive. Es sind persönliche Erzählungen, keine Messungen.'),
  ArchiveItem(
      'The_Haunted_Castle_1896',
      'Das Spukschloss',
      '1896, 3 Minuten, stumm',
      'Von Georges Méliès. Gilt als erster Gruselfilm der Welt.',
      [('Film', 'The_Haunted_Castle_1896_512kb.mp4')]),
  ArchiveItem(
      'WalterRBoothTheHauntedCuriosityShop1901',
      'Der verhexte Trödelladen',
      '1901, 39 Sekunden, stumm',
      'Früher Trickfilm. Gut zu sehen: So täuschte man mit Doppelbelichtung.',
      [('Film', 'WalterRBoothTheHauntedCuriosityShop1901_512kb.mp4')]),
  ArchiveItem(
      'Religious_Racketeers_1938',
      'Falsche Medien',
      '1938, 68 Minuten, englisch',
      'Spielfilm über betrügerische Medien. Houdinis Witwe Bess spielt sich darin selbst.',
      [('Film', 'Religious_Racketeers_1938.mp4')]),
  ArchiveItem(
      'CarnivalOfSoulsVideoQualityUpgrade',
      'Tanz der toten Seelen',
      '1962, 78 Minuten, englisch',
      'Spielfilm. Eine Frau überlebt einen Unfall, und etwas folgt ihr.',
      [('Film', 'CarnivalOfSoulsVideoUpgrade.mp4')]),
  ArchiveItem(
      'The_House_On_Haunted_Hill',
      'Das Haus auf dem Geisterhügel',
      '1959, 75 Minuten, englisch',
      'Spielfilm mit Vincent Price.',
      [('Film', 'The_House_On_Haunted_Hill_512kb.mp4')]),
];

const archiveAudiobooks = [
  ArchiveItem(
      'von_teufeln_geistern_und_damonen_auswahl_1608_librivox',
      'Von Teufeln, Geistern und Dämonen',
      'Gustavo Adolfo Bécquer, 18 Teile',
      'Spanische Legenden von Teufelskreuzen, Mönchen und Erscheinungen.', [
    ('01 - Des Dichters Vorwort', 'teufelgeisterdaemonen_01_becquer_64kb.mp3'),
    (
      '02 - Meister Perez, der Organist I',
      'teufelgeisterdaemonen_02_becquer_64kb.mp3'
    ),
    (
      '03 - Meister Perez, der Organist II',
      'teufelgeisterdaemonen_03_becquer_64kb.mp3'
    ),
    ('04 - Das Teufelskreuz I', 'teufelgeisterdaemonen_04_becquer_64kb.mp3'),
    ('05 - Das Teufelskreuz II', 'teufelgeisterdaemonen_05_becquer_64kb.mp3'),
    ('06 - Glaubet an Gott!', 'teufelgeisterdaemonen_06_becquer_64kb.mp3'),
    ('07 - Die Höhle der Maurin', 'teufelgeisterdaemonen_07_becquer_64kb.mp3'),
    ('08 - Das weiße Reh I', 'teufelgeisterdaemonen_08_becquer_64kb.mp3'),
    ('09 - Das weiße Reh II', 'teufelgeisterdaemonen_09_becquer_64kb.mp3'),
    ('10 - Das Miserere', 'teufelgeisterdaemonen_10_becquer_64kb.mp3'),
    ('11 - Die grünen Augen', 'teufelgeisterdaemonen_11_becquer_64kb.mp3'),
    ('12 - Der Geisterberg', 'teufelgeisterdaemonen_12_becquer_64kb.mp3'),
    ('13 - Der Mondenstrahl', 'teufelgeisterdaemonen_13_becquer_64kb.mp3'),
    ('14 - Kobold', 'teufelgeisterdaemonen_14_becquer_64kb.mp3'),
    (
      '15 - Das Kruzifix mit dem Totenschädel',
      'teufelgeisterdaemonen_15_becquer_64kb.mp3'
    ),
    ('16 - Das Gelöbnis', 'teufelgeisterdaemonen_16_becquer_64kb.mp3'),
    ('17 - Das goldene Armband', 'teufelgeisterdaemonen_17_becquer_64kb.mp3'),
    ('18 - Der Kuß', 'teufelgeisterdaemonen_18_becquer_64kb.mp3')
  ]),
  ArchiveItem(
      'schimmelreiter_storm_librivox',
      'Der Schimmelreiter',
      'Theodor Storm',
      'Ein Reiter auf dem Deich erscheint, wenn die Flut kommt. Nordfriesland.',
      [
        ('Der Schimmelreiter - Teil 01', 'storm_schimmelreiter_01_64kb.mp3'),
        ('Der Schimmelreiter - Teil 02', 'storm_schimmelreiter_02_64kb.mp3'),
        ('Der Schimmelreiter - Teil 03', 'storm_schimmelreiter_03_64kb.mp3'),
        ('Der Schimmelreiter - Teil 04', 'storm_schimmelreiter_04_64kb.mp3'),
        ('Der Schimmelreiter - Teil 05', 'storm_schimmelreiter_05_64kb.mp3'),
        ('Der Schimmelreiter - Teil 06', 'storm_schimmelreiter_06_64kb.mp3'),
        ('Der Schimmelreiter - Teil 07', 'storm_schimmelreiter_07_64kb.mp3')
      ]),
  ArchiveItem(
      'schwarze_spinne_1004_librivox',
      'Die schwarze Spinne',
      'Jeremias Gotthelf',
      'Ein Dorf im Emmental schließt einen Pakt mit dem Teufel.', [
    ('Teil 1', 'schwarze_spinne_1_gotthelf_64kb.mp3'),
    ('Teil 2', 'schwarze_spinne_2_gotthelf_64kb.mp3'),
    ('Teil 3', 'schwarze_spinne_3_gotthelf_64kb.mp3'),
    ('Teil 4', 'schwarze_spinne_4_gotthelf_64kb.mp3')
  ]),
  ArchiveItem(
      'dasgespenstvoncanterville_2401_librivox',
      'Das Gespenst von Canterville',
      'Oscar Wilde',
      'Ein altes Gespenst verzweifelt an einer Familie, die sich nicht fürchtet.',
      [
        ('01 - Abschnitt 1', 'canterville_01_wilde_64kb.mp3'),
        ('02 - Abschnitt 2', 'canterville_02_wilde_64kb.mp3'),
        ('03 - Abschnitt 3', 'canterville_03_wilde_64kb.mp3'),
        ('04 - Abschnitt 4', 'canterville_04_wilde_64kb.mp3')
      ]),
  ArchiveItem(
      'weihnachtsabend_geistergeschichte_1012_librivox',
      'Der Weihnachtsabend',
      'Charles Dickens',
      'Drei Geister besuchen einen Geizhals.', [
    (
      '01 Erstes Kapitel Teil 1: Marleys Geist',
      'weihnachtsabend_01_dickens_64kb.mp3'
    ),
    (
      '02 Erstes Kapitel Teil 2: Marleys Geist',
      'weihnachtsabend_02_dickens_64kb.mp3'
    ),
    (
      '03 Zweites Kapitel Teil 1: Der erste der drei Geister',
      'weihnachtsabend_03_dickens_64kb.mp3'
    ),
    (
      '04 Zweites Kapitel Teil 2: Der erste der drei Geister',
      'weihnachtsabend_04_dickens_64kb.mp3'
    ),
    (
      '05 Drittes Kapitel Teil 1: Der zweite der drei Geister',
      'weihnachtsabend_05_dickens_64kb.mp3'
    ),
    (
      '06 Drittes Kapitel Teil 2: Der zweite der drei Geister',
      'weihnachtsabend_06_dickens_64kb.mp3'
    ),
    (
      '07 Drittes Kapitel Teil 3: Der zweite der drei Geister',
      'weihnachtsabend_07_dickens_64kb.mp3'
    ),
    (
      '08 Viertes Kapitel Teil 1: Der letzte der drei Geister',
      'weihnachtsabend_08_dickens_64kb.mp3'
    ),
    (
      '09 Viertes Kapitel Teil 2: Der letzte der drei Geister',
      'weihnachtsabend_09_dickens_64kb.mp3'
    ),
    ('10 Fünftes Kapitel: Das Ende', 'weihnachtsabend_10_dickens_64kb.mp3')
  ]),
  ArchiveItem('nachtstuecke_0903_librivox', 'Nachtstücke', 'E. T. A. Hoffmann',
      'Dunkle Erzählungen, darunter „Der Sandmann“.', [
    ('01 - Der Sandmann 1', 'nachtstuecke_01_64kb.mp3'),
    ('02 - Der Sandmann 2', 'nachtstuecke_02_64kb.mp3'),
    ('03 - Der Sandmann 3', 'nachtstuecke_03_64kb.mp3'),
    ('04 - Der Sandmann 4', 'nachtstuecke_04_64kb.mp3'),
    ('05 - Ignaz Denner 1', 'nachtstuecke_05_64kb.mp3'),
    ('06 - Ignaz Denner 2', 'nachtstuecke_06_64kb.mp3'),
    ('07 - Ignaz Denner 3', 'nachtstuecke_07_64kb.mp3'),
    ('08 - Ignaz Denner 4', 'nachtstuecke_08_64kb.mp3'),
    ('09 - Ignaz Denner 5', 'nachtstuecke_09_64kb.mp3'),
    ('10 - Die Jesuiterkirche in G. 1', 'nachtstuecke_10_64kb.mp3'),
    ('11 - Die Jesuiterkirche in G. 2', 'nachtstuecke_11_64kb.mp3'),
    ('12 - Die Jesuiterkirche in G. 3', 'nachtstuecke_12_64kb.mp3'),
    ('13 - Das Sanctus 1', 'nachtstuecke_13_64kb.mp3'),
    ('14 - Das Sanctus 2', 'nachtstuecke_14_64kb.mp3'),
    ('15 - Das öde Haus 1', 'nachtstuecke_15_64kb.mp3'),
    ('16 - Das öde Haus 2', 'nachtstuecke_16_64kb.mp3'),
    ('17 - Das öde Haus 3', 'nachtstuecke_17_64kb.mp3'),
    ('18 - Das öde Haus 4', 'nachtstuecke_18_64kb.mp3'),
    ('19 - Das Majorat 01', 'nachtstuecke_19_64kb.mp3'),
    ('20 - Das Majorat 02', 'nachtstuecke_20_64kb.mp3'),
    ('21 - Das Majorat 03', 'nachtstuecke_21_64kb.mp3'),
    ('22 - Das Majorat 04', 'nachtstuecke_22_64kb.mp3'),
    ('23 - Das Majorat 05', 'nachtstuecke_23_64kb.mp3'),
    ('24 - Das Majorat 06', 'nachtstuecke_24_64kb.mp3'),
    ('25 - Das Majorat 07', 'nachtstuecke_25_64kb.mp3'),
    ('26 - Das Majorat 08', 'nachtstuecke_26_64kb.mp3'),
    ('27 - Das Majorat 09', 'nachtstuecke_27_64kb.mp3'),
    ('28 - Das Majorat 10', 'nachtstuecke_28_64kb.mp3'),
    ('29 - Das Gelübde 1', 'nachtstuecke_29_64kb.mp3'),
    ('30 - Das Gelübde 2', 'nachtstuecke_30_64kb.mp3'),
    ('31 - Das Gelübde 3', 'nachtstuecke_31_64kb.mp3'),
    ('32 - Das Gelübde 4', 'nachtstuecke_32_64kb.mp3'),
    ('33 - Das steinerne Herz 1', 'nachtstuecke_33_64kb.mp3'),
    ('34 - Das steinerne Herz 2', 'nachtstuecke_34_64kb.mp3'),
    ('35 - Das steinerne Herz 3', 'nachtstuecke_35_64kb.mp3'),
    ('36 - Das steinerne Herz 4', 'nachtstuecke_36_64kb.mp3')
  ]),
  ArchiveItem('dschinnistan_oder_auserlesene_feen_und_geistermarchen__librivox',
      'Dschinnistan', 'Christoph Martin Wieland', 'Feen- und Geistermärchen.', [
    ('01 - Nadir und Nadine I', 'dschinnistan_01_wieland_64kb.mp3'),
    ('02 - Nadir und Nadine II', 'dschinnistan_02_wieland_64kb.mp3'),
    ('03 - Nadir und Nadine III', 'dschinnistan_03_wieland_64kb.mp3'),
    ('04 - Adis und Dahy I', 'dschinnistan_04_wieland_64kb.mp3'),
    ('05 - Adis und Dahy II', 'dschinnistan_05_wieland_64kb.mp3'),
    ('06 - Adis und Dahy III', 'dschinnistan_06_wieland_64kb.mp3'),
    ('07 - Adis und Dahy IV', 'dschinnistan_07_wieland_64kb.mp3'),
    (
      '08 - Neangir und seine Brüder, Argentine und ihre Schwestern I',
      'dschinnistan_08_wieland_64kb.mp3'
    ),
    (
      '09 - Neangir und seine Brüder, Argentine und ihre Schwestern II',
      'dschinnistan_09_wieland_64kb.mp3'
    ),
    (
      '10 - Neangir und seine Brüder, Argentine und ihre Schwestern III',
      'dschinnistan_10_wieland_64kb.mp3'
    ),
    (
      '11 - Neangir und seine Brüder, Argentine und ihre Schwestern IV',
      'dschinnistan_11_wieland_64kb.mp3'
    ),
    (
      '12 - Neangir und seine Brüder, Argentine und ihre Schwestern V',
      'dschinnistan_12_wieland_64kb.mp3'
    ),
    (
      '13 - Neangir und seine Brüder, Argentine und ihre Schwestern VI',
      'dschinnistan_13_wieland_64kb.mp3'
    ),
    ('14 - Der Stein der Weisen I', 'dschinnistan_14_wieland_64kb.mp3'),
    ('15 - Der Stein der Weisen II', 'dschinnistan_15_wieland_64kb.mp3'),
    ('16 - Der Stein der Weisen III', 'dschinnistan_16_wieland_64kb.mp3'),
    ('17 - Der Stein der Weisen IV', 'dschinnistan_17_wieland_64kb.mp3'),
    ('18 - Timander und Melissa I', 'dschinnistan_18_wieland_64kb.mp3'),
    ('19 - Timander und Melissa II', 'dschinnistan_19_wieland_64kb.mp3'),
    ('20 - Timander und Melissa III', 'dschinnistan_20_wieland_64kb.mp3'),
    ('21 - Himmelblau und Lupine', 'dschinnistan_21_wieland_64kb.mp3'),
    ('22 - Der goldene Zweig I', 'dschinnistan_22_wieland_64kb.mp3'),
    ('23 - Der goldene Zweig II', 'dschinnistan_23_wieland_64kb.mp3'),
    ('24 - Der goldene Zweig III', 'dschinnistan_24_wieland_64kb.mp3'),
    (
      '25 - Die Salamandrin und die Bildsäule I',
      'dschinnistan_25_wieland_64kb.mp3'
    ),
    (
      '26 - Die Salamandrin und die Bildsäule II',
      'dschinnistan_26_wieland_64kb.mp3'
    ),
    (
      '27 - Die Salamandrin und die Bildsäule III',
      'dschinnistan_27_wieland_64kb.mp3'
    ),
    (
      '28 - Die Salamandrin und die Bildsäule IV',
      'dschinnistan_28_wieland_64kb.mp3'
    ),
    (
      '29 - Die Salamandrin und die Bildsäule V',
      'dschinnistan_29_wieland_64kb.mp3'
    ),
    ('30 - Alboflede I', 'dschinnistan_30_wieland_64kb.mp3'),
    ('31 - Alboflede II', 'dschinnistan_31_wieland_64kb.mp3'),
    ('32 - Pertharit und Ferrandine I', 'dschinnistan_32_wieland_64kb.mp3'),
    ('33 - Pertharit und Ferrandine II', 'dschinnistan_33_wieland_64kb.mp3'),
    ('34 - Pertharit und Ferrandine III', 'dschinnistan_34_wieland_64kb.mp3'),
    ('35 - Pertharit und Ferrandine IV', 'dschinnistan_35_wieland_64kb.mp3'),
    ('36 - Pertharit und Ferrandine V', 'dschinnistan_36_wieland_64kb.mp3'),
    ('37 - Der eiserne Armleuchter', 'dschinnistan_37_wieland_64kb.mp3'),
    ('38 - Der Greif vom Gebürge Kaf', 'dschinnistan_38_wieland_64kb.mp3')
  ]),
  ArchiveItem(
      'hebel_kalendergeschichten_1005_librivox',
      'Unverhofftes Wiedersehen und andere',
      'Johann Peter Hebel',
      'Kurze Kalendergeschichten. In „Unverhofftes Wiedersehen“ erkennt eine alte Frau ihren Verlobten wieder, der fünfzig Jahre im Bergwerk lag.',
      [
        ('1 - Kannitverstan', '1_Hebel_Kannitverstan_64kb.mp3'),
        (
          '2 - Der Barbierjunge von Segringen',
          '2_Hebel_Der_Barbierjunge_von_Segringen_64kb.mp3'
        ),
        (
          '3 - Der Heiner und der Brassenheimer Mueller',
          '3_Hebel_Der_Heiner_und_der_Brassenheimer_Mueller_64kb.mp3'
        ),
        ('4 - Herr Charles', '4_Hebel_Herr_Charles_64kb.mp3'),
        ('5 - Lange Kriegsfuhr', '5_Hebel_Lange_Kriegsfuhr_64kb.mp3'),
        (
          '6 - Unverhofftes Wiedersehen',
          '6_Hebel_Unverhofftes_Wiedersehen_64kb.mp3'
        ),
      ]),
  ArchiveItem(
      'bulemanns_haus_hok_librivox',
      'Bulemanns Haus',
      'Theodor Storm',
      'Ein Geizhals sitzt mit zwei riesigen Katzen in seinem Haus fest und wird immer kleiner.',
      [
        ('01 - Bulemanns Haus', 'bulemannshaus_01_storm_64kb.mp3'),
      ]),
  ArchiveItem(
      'dergolem_hok_librivox',
      'Der Golem',
      'Gustav Meyrink',
      'Ein Mann im alten Prag verliert sich zwischen Traum und Wirklichkeit. Der Roman erschien 1915.',
      [
        ('01 - Schlaf', 'dergolem_01_meyrink_64kb.mp3'),
        ('02 - Schlaf', 'dergolem_02_meyrink_64kb.mp3'),
        ('03 - I', 'dergolem_03_meyrink_64kb.mp3'),
        ('04 - Prag', 'dergolem_04_meyrink_64kb.mp3'),
        ('05 - Punsch', 'dergolem_05_meyrink_64kb.mp3'),
        ('06 - Nacht', 'dergolem_06_meyrink_64kb.mp3'),
        ('07 - Wach', 'dergolem_07_meyrink_64kb.mp3'),
        ('08 - Schnee', 'dergolem_08_meyrink_64kb.mp3'),
        ('09 - Spuk', 'dergolem_09_meyrink_64kb.mp3'),
        ('10 - Licht', 'dergolem_10_meyrink_64kb.mp3'),
        ('11 - Not', 'dergolem_11_meyrink_64kb.mp3'),
        ('12 - Angst', 'dergolem_12_meyrink_64kb.mp3'),
        ('13 - Leid', 'dergolem_13_meyrink_64kb.mp3'),
        ('14 - Weib', 'dergolem_14_meyrink_64kb.mp3'),
        ('15 - List', 'dergolem_15_meyrink_64kb.mp3'),
        ('16 - Qual', 'dergolem_16_meyrink_64kb.mp3'),
        ('17 - Mai', 'dergolem_17_meyrink_64kb.mp3'),
        ('18 - Mond', 'dergolem_18_meyrink_64kb.mp3'),
        ('19 - Frei', 'dergolem_19_meyrink_64kb.mp3'),
        ('20 - Schluss', 'dergolem_20_meyrink_64kb.mp3'),
      ]),
  ArchiveItem(
      'indergeisterstundeuasg_2507_librivox',
      'In der Geisterstunde',
      'Paul Heyse',
      'Nach Mitternacht erzählt sich eine Gesellschaft Spukgeschichten.', [
    (
      '01 - In der Geisterstunde – Die schöne Abigail – Teil 1',
      'geisterstundespukgeschichten_01_heyse_64kb.mp3'
    ),
    (
      '02 - Die schöne Abigail – Teil 2',
      'geisterstundespukgeschichten_02_heyse_64kb.mp3'
    ),
    (
      '03 - Die schöne Abigail – Teil 3',
      'geisterstundespukgeschichten_03_heyse_64kb.mp3'
    ),
    (
      '04 - In der Geisterstunde – Mittagszauber – Teil 1',
      'geisterstundespukgeschichten_04_heyse_64kb.mp3'
    ),
    (
      '05 - Mittagszauber – Teil 2',
      'geisterstundespukgeschichten_05_heyse_64kb.mp3'
    ),
    (
      '06 - In der Geisterstunde – ʼs Lisabethle',
      'geisterstundespukgeschichten_06_heyse_64kb.mp3'
    ),
    (
      '07 - In der Geisterstunde – Das Waldlachen – Teil 1',
      'geisterstundespukgeschichten_07_heyse_64kb.mp3'
    ),
    (
      '08 - Das Waldlachen – Teil 2',
      'geisterstundespukgeschichten_08_heyse_64kb.mp3'
    ),
    (
      '09 - Martin der Streber – Teil 1',
      'geisterstundespukgeschichten_09_heyse_64kb.mp3'
    ),
    (
      '10 - Martin der Streber – Teil 2',
      'geisterstundespukgeschichten_10_heyse_64kb.mp3'
    ),
    (
      '11 - Das Haus zum unglaubigen Thomas, oder des Spirits Rache – Teil 1',
      'geisterstundespukgeschichten_11_heyse_64kb.mp3'
    ),
    (
      '12 - Das Haus zum unglaubigen Thomas, oder des Spirits Rache – Teil 2',
      'geisterstundespukgeschichten_12_heyse_64kb.mp3'
    ),
    (
      '13 - Das Haus zum unglaubigen Thomas, oder des Spirits Rache – Teil 3',
      'geisterstundespukgeschichten_13_heyse_64kb.mp3'
    ),
    (
      '14 - Das Haus zum unglaubigen Thomas, oder des Spirits Rache – Teil 4',
      'geisterstundespukgeschichten_14_heyse_64kb.mp3'
    ),
  ]),
  ArchiveItem(
      'teufelsmauer_2002_librivox',
      'Die Teufelsmauer',
      'Hans Hoffmann',
      'Vier Erzählungen aus dem Harz und von der See mit unheimlichem Ausgang.',
      [
        (
          '01 - Die Teufelsmauer - 1. Abschnitt',
          'teufelsmauer_1_hoffmann_64kb.mp3'
        ),
        (
          '02 - Die Teufelsmauer - 2. Abschnitt',
          'teufelsmauer_2_hoffmann_64kb.mp3'
        ),
        (
          '03 - Die Teufelsmauer - 3. Abschnitt',
          'teufelsmauer_3_hoffmann_64kb.mp3'
        ),
        ('04 - Wasser! - 1. Abschnitt', 'teufelsmauer_4_hoffmann_64kb.mp3'),
        ('05 - Wasser! - 2. Abschnitt', 'teufelsmauer_5_hoffmann_64kb.mp3'),
        ('06 - Wasser! - 3. Abschnitt', 'teufelsmauer_6_hoffmann_64kb.mp3'),
        (
          '07 - Schattenseite - 1. Abschnitt',
          'teufelsmauer_7_hoffmann_64kb.mp3'
        ),
        (
          '08 - Schattenseite - 2. Abschnitt',
          'teufelsmauer_8_hoffmann_64kb.mp3'
        ),
        ('09 - Der Toten Sehnsucht', 'teufelsmauer_9_hoffmann_64kb.mp3'),
      ]),
  ArchiveItem(
      'totenhochzeit_1501_librivox',
      'Die Totenhochzeit',
      'Nathaniel Hawthorne',
      'Vier dunkle Erzählungen aus Neuengland, übersetzt von Franz Blei.', [
    ('01 - Die Höhle der drei Hügel', 'totenhochzeit_01_hawthorne_64kb.mp3'),
    ('02 - Der große Karfunkel', 'totenhochzeit_02_hawthorne_64kb.mp3'),
    ('03 - Die Totenhochzeit', 'totenhochzeit_03_hawthorne_64kb.mp3'),
    (
      '04 - Peter Goldthwaite’s Schatz - Teil 1',
      'totenhochzeit_04_hawthorne_64kb.mp3'
    ),
    (
      '05 - Peter Goldthwaite’s Schatz - Teil 2',
      'totenhochzeit_05_hawthorne_64kb.mp3'
    ),
  ]),
];

const archiveFiles = [
  ArchiveItem.akte(
      'CIA-RDP96-00788R001700210016-5',
      'Das Monroe-Institut',
      'Bericht der US-Armee, 9. Juni 1983',
      'Ein Offizier der US-Armee prüfte das „Gateway“-Training des Monroe-Instituts. Dort sollen Töne über Kopfhörer beide Hirnhälften in Gleichklang bringen. Er nahm selbst teil und versuchte, das Erlebte mit Biologie, Hypnose und Quantenphysik zu erklären. Er schreibt offen, dass ihn das lange beschäftigt hat. Messungen, die seine Erklärung prüfen, enthält der Bericht nicht.',
      29),
  ArchiveItem.akte(
      'CIA-RDP96-00791R000100480003-3',
      'Uri Geller im Labor',
      'Institut SRI, 4. bis 11. August 1973',
      'Das Institut SRI schloss Uri Geller in einen abgeschirmten Raum. Draußen schlug jemand ein Wörterbuch zufällig auf und zeichnete, was dort stand. Geller sollte die Zeichnung nachmalen. Der Bericht nennt das Ergebnis überzeugend und eindeutig. Kritiker wie der Zauberkünstler James Randi hielten dagegen, dass ein Trick nicht ausgeschlossen war.',
      32),
  ArchiveItem.akte(
      'CIA-RDP96-00787R000500410001-3',
      'Fernwahrnehmung von echten Orten',
      'Institut SRI, August 1974',
      'Ein Mensch fuhr zu einem zufällig gewählten Ort, ein anderer beschrieb ihn zur selben Zeit aus der Ferne. Den Vortrag hielten Russell Targ und Harold Puthoff in Genf. Ihre Versuchspersonen Pat Price und Ingo Swann wollten echte Orte statt Karten im Labor. Unabhängige Leute verglichen danach Beschreibung und Ort. Andere Forscher bemängelten später, dass in den Protokollen Hinweise auf die Reihenfolge standen.',
      28),
  ArchiveItem.akte(
      'CIA-RDP96-00788R000900150001-7',
      'Geiseln im Iran',
      'Sitzungsprotokoll Grill Flame, um 1980',
      'Das Protokoll einer Sitzung liegt in der Mappe zur Geiselnahme von Teheran. Der Seher beschreibt ein Gebäude aus schwerem Stein mit großem Hof und einem Tor wie an einer Kathedrale. Er spürt dort Bedrückung. Das Deckblatt sagt, die Sitzung habe auch der Übung gedient. Was davon stimmte, steht in der Mappe nicht eindeutig.',
      21),
  ArchiveItem.akte(
      'CIA-RDP96-00788R001900760001-9',
      'Mars vor einer Million Jahren',
      'Sitzung vom 22. Mai 1984',
      'Der Seher bekam einen verschlossenen Umschlag, den er erst nachher öffnen durfte. Darin stand: Mars, ungefähr eine Million Jahre vor Christus. Er beschrieb eine Pyramide, Staubstürme und sehr große, dünne Menschen. Die Koordinaten wurden ihm nacheinander vorgelesen. Prüfen lässt sich keine der Aussagen.',
      9),
  ArchiveItem.akte(
      'CIA-RDP96-00792R000700540001-1',
      'Zeitungsausschnitt über Uri Geller',
      'Presseausschnitt, 1980er Jahre',
      'Auch Zeitungsausschnitte liegen in den Akten. Dieser stellt Uri Geller mit 42 Jahren vor. Er sagt, er suche mit seinen Fähigkeiten nach Öl und Bodenschätzen. Über Zweifler spottet er, er sei Millionär. Ein Urteil der Behörde steht nicht dabei.',
      1),
  ArchiveItem.akte(
      'CIA-RDP96-00791R000200180006-4',
      'Das Schlussgutachten',
      'Endbericht, 29. September 1995',
      '1995 ließ die CIA das ganze Programm von außen prüfen. Die Statistikerin Jessica Utts sah einen echten Effekt, der Psychologe Ray Hyman nicht. Beide schrieben ihre Gründe ausführlich auf. Für Einsätze hatten die Beschreibungen nach dem Bericht nie ausgereicht. Das Programm wurde danach beendet.',
      206),
  ArchiveItem.akte(
      'CIA-RDP96-00789R003300210001-2',
      'Star Gate in Stichpunkten',
      'Vortragsfolien, 1990er Jahre',
      'So stellte sich die Einheit anderen Stellen vor. Sie bestand aus drei Sehern, einem Offizier, einem Leiter, einem Techniker und einer Schreibkraft. Als Vorteile stehen dort: unauffällig, billig und keine bekannte Abwehr. Die Teilnahme war freiwillig. Die Folien nennen die Gabe ein Talent, das in jedem Menschen stecke.',
      36),
  ArchiveItem.akte(
      'CIA-RDP96-00789R001800690001-7',
      'Grill Flame, der Abschlussbericht',
      'Militärgeheimdienst DIA, 19. Oktober 1983',
      'Grill Flame hieß das Programm zwischen 1980 und 1983. Der Militärgeheimdienst wollte wissen, ob fremde Staaten solche Fähigkeiten nutzen könnten. Außerdem sollte sich zeigen, ob man Fernwahrnehmung üben kann. Das Institut SRI führte die Versuche durch. Wie sie funktionieren könnte, war ausdrücklich nicht Teil des Auftrags.',
      56),
  ArchiveItem.akte(
      'CIA-RDP96-00788R001000400001-7',
      'Das Lehrbuch der Fernwahrnehmung',
      'Arbeitspapier, Februar 1985',
      'Das Heft beschreibt die Ausbildung in sechs Stufen. Zuerst bekommt der Schüler nur die Koordinaten eines Ortes. Er notiert erst grobe Eindrücke wie Land oder Wasser, dann Kälte, Wind und Formen. Später soll er Skizzen und Modelle bauen. Gleich am Anfang steht, dass man es aus dem Heft allein nicht lernen kann.',
      40),
  ArchiveItem.akte(
      'CIA-RDP96-00787R000500400001-4',
      'So lief ein Versuch ab',
      'Institut SRI, November 1978',
      'Puthoff und Targ legten hier die Regeln für ihre Versuche fest. Ein Unbeteiligter stellt eine Liste auffälliger Orte zusammen, etwa Brücken, Türme und Brunnen. Der Zufall wählt einen davon aus. Danach bringt ein Richter Beschreibungen und Orte zusammen, ohne die richtige Zuordnung zu kennen. So sollte Schummeln erschwert werden.',
      16),
  ArchiveItem.akte(
      'CIA-RDP96-00789R001500730001-5',
      'Die Sonnenpyramide als Übung',
      'Projekt Sun Streak, 24. Juni 1988',
      'Der Seher mit der Nummer 025 sollte die Sonnenpyramide in Mexiko beschreiben. Er kannte nur die Koordinaten 1942/9851. Im Protokoll steht, er sei zu langsam und hungrig gewesen. Deshalb habe er an eine Schichttorte gedacht. Am Ende liegt ein Foto des Ortes zum Vergleich bei.',
      15),
  ArchiveItem.akte(
      'CIA-RDP96-00789R001300180002-7',
      'Die Suche nach der Bundeslade',
      'Projekt Sun Streak, 5. Dezember 1988',
      'Seher 032 bekam nur eine Nummer als Ziel. Er beschrieb einen Behälter aus Holz, Gold und Silber, ähnlich einem Sarg und mit Engeln verziert. Er liege unter der Erde im Nahen Osten und werde von Wesen geschützt. Auf dem Deckblatt steht, dass es eine Übung war und das Ziel die Bundeslade hieß. Im Netz wird das Blatt oft als Fund der Bundeslade herumgereicht, gesucht oder gefunden hat sie danach aber niemand.',
      19),
  ArchiveItem.akte(
      'CIA-RDP96-00789R003800200001-8',
      'Hauptquartier der Galaktischen Föderation',
      'Übung vom 13. Januar 1988',
      'Auch dieses Ziel stand in einer Übungsmappe. Der Seher beschreibt eine runde Anlage auf einem Tafelberg. Innen sei es dunkel und kühl wie in einer Höhle. Gestalten in weißen Gewändern stehen um eine Steinplatte, und von oben fällt Licht. Er schreibt, der Ort komme ihm bekannt vor.',
      11),
  ArchiveItem.akte(
      'CIA-RDP96-00789R002100220001-4',
      'Sun Streak stellt sich vor',
      'Vortragsmappe, um 1988',
      'Sun Streak hieß die Einheit nach 1985. Die Mappe zeigt Beispiele für Aufträge, vieles ist geschwärzt. Einmal ging es um ein Schiff: Ein Seher meldete Drogen an Bord und ein Treffen auf See. Daneben liegt eine Übung über ein historisches Haus bei St. Louis. Ganze Seiten fehlen, weil sie geheim geblieben sind.',
      38),
  ArchiveItem.akte(
      'CIA-RDP96-00788R001300020001-6',
      'Sowjetische Beeinflussung',
      'Bericht der US-Armee, Juli 1972',
      'Der Bericht entstand, bevor die USA selbst im großen Stil forschten. Er sammelt, was man über sowjetische Forschung zu Telepathie, Schall, Licht und Gerüchen wusste. Er schildert auch, dass Regimegegner in der Psychiatrie eingesperrt wurden. Der Verfasser nennt mehr als zwanzig sowjetische Zentren. Vieles davon stammt aus Zeitschriften und Erzählungen.',
      178),
  ArchiveItem.akte(
      'CIA-RDP96-00791R000300010004-1',
      'Der Kongress fragt nach',
      'Anfragen aus dem Senat, 1990er Jahre',
      'Ein Ausschuss des US-Senats wollte wissen, was zwanzig Jahre Forschung gebracht haben. Die Antwort zählt auf, welche Stellen mitmachten. Die Marine prüfte, ob Menschen entfernte Bilder sehen. Die Luftwaffe fand, es brauche mehr Forschung. Eine Raketenabteilung wollte wissen, ob Gedanken empfindliche Geräte stören.',
      10),
  ArchiveItem.akte(
      'CIA-RDP96-00789R002600250001-6',
      'Die Abschlussarbeit eines Hauptmanns',
      'Michael Zarbo, November 1992',
      'Ein Hauptmann der US-Armee schrieb darüber seine Abschlussarbeit an der Schule des Militärgeheimdienstes. Er fragt, ob Fernwahrnehmung der Aufklärung nützen kann. Er vergleicht die Forschung in der Sowjetunion und in den USA. Ein Kapitel handelt davon, warum Menschen gern daran glauben. Auf dem Titel steht, dass es seine eigene Meinung ist.',
      97),
  ArchiveItem.akte(
      'CIA-RDP96-00792R000300420017-1',
      'Kinder, die mit den Ohren lesen',
      'Zeitschriftenartikel von Marcello Truzzi, 1980er Jahre',
      '1979 berichtete eine Zeitung in Sichuan über den elfjährigen Tang Yu. Er soll Schriftzeichen auf zerknülltem Papier erkannt haben, das er ans Ohr hielt. Bald meldeten sich im ganzen Land Kinder mit ähnlichen Gaben. Der Soziologe Marcello Truzzi schreibt, es sei entweder ein großer Durchbruch oder ein Ausbruch von Schwindel. Der US-Geheimdienst legte den Artikel zu seinen Akten.',
      6),
  ArchiveItem.akte(
      'CIA-RDP96-00789R003100140001-2',
      'Hellsehen im Klartraum',
      'Entwurf, 20. Dezember 1991',
      'Edwin May und der Traumforscher Stephen LaBerge planten einen Versuch mit Klarträumern. Diese wissen im Schlaf, dass sie träumen. Im Traum sollten sie einen verschlossenen Umschlag mit einem Bild ansehen. Das Papier sagt selbst, dass ein geübter Zauberkünstler den Umschlag zu Hause unbemerkt öffnen könnte. Deshalb sollte der Versuch nur zeigen, ob sich eine strengere Studie lohnt.',
      40),
];

const archiveBooks = [
  ArchiveItem.akte(
      'phantasmsoflivin01gurn',
      'Phantasms of the Living',
      'Gurney, Myers, Podmore, 1886, englisch',
      'Rund 700 geprüfte Berichte von Menschen, denen jemand im Moment seines Todes erschien.',
      670),
  ArchiveItem.akte(
      'humanpersonality01myeruoft',
      'Human Personality',
      'Frederic Myers, 1903, englisch',
      'Myers sammelt Träume, Trance und Erscheinungen und fragt, ob der Mensch den Tod überlebt.',
      756),
  ArchiveItem.akte(
      'proceedingssoci05britgoog',
      'Berichte der Society for Psychical Research',
      'Großbritannien, ab 1882, englisch',
      'Die erste Forschergruppe für Übersinnliches. Viele Mitglieder waren Professoren.',
      637),
  ArchiveItem.akte(
      'phenomenaofmater00schr',
      'Phenomena of Materialisation',
      'Schrenck-Notzing, 1923, englisch',
      'Der Münchner Arzt fotografierte jahrelang das Medium Eva C. Einige Bilder wurden später als Fälschung erkannt.',
      534),
  ArchiveItem.akte(
      'dieseherinvonpre01kern',
      'Die Seherin von Prevorst',
      'Justinus Kerner, 1832, deutsch',
      'Der Arzt und Dichter beschreibt eine kranke Frau, die mit Geistern sprach.',
      342),
  ArchiveItem(
      'grimm_deutschesagen_1905',
      'Deutsche Sagen',
      'Brüder Grimm, Ausgabe von 1905',
      'Hunderte Sagen über Geister, Riesen, Zwerge und verwunschene Orte.'),
];

const archiveSounds = [
  ArchiveSound(
      'Das „Bloop“ aus dem Meer',
      '1997, Pazifik, 16-mal schneller',
      'Unterwassermikrofone hörten es über Tausende Kilometer. Lange dachte man an ein riesiges Tier. Heute gilt es als brechendes Eis.',
      'NOAA, gemeinfrei',
      'https://upload.wikimedia.org/wikipedia/commons/transcoded/2/25/Bloop.ogg/Bloop.ogg.mp3'),
  ArchiveSound(
      'Upsweep',
      'Seit 1991, Pazifik, 20-mal schneller',
      'Ein Heulen, das mit den Jahreszeiten lauter und leiser wird. Vermutet wird ein Vulkan am Meeresgrund. Sicher ist es nicht.',
      'NOAA, gemeinfrei',
      'https://upload.wikimedia.org/wikipedia/commons/transcoded/e/ee/Upsweep_20%C3%97.ogg/Upsweep_20%C3%97.ogg.mp3'),
  ArchiveSound(
      'Schrei in der Nacht',
      'Schleiereule',
      'Dieser Schrei wurde oft für eine Todesfee oder einen Geist gehalten. Schleiereulen leben in Kirchtürmen und Ruinen.',
      'Jens Loose, CC BY-SA 4.0',
      'https://upload.wikimedia.org/wikipedia/commons/1/15/Tyto_alba_-_Western_Barn_Owl_XC592539.mp3'),
  ArchiveSound(
      'Ruf des Totenvogels',
      'Waldkauz',
      'Sein Ruf klang für viele wie „Komm mit“. Wer ihn hörte, glaubte an einen nahen Tod. Früher brannte nachts nur bei Kranken Licht, und das zog Insekten und den Kauz an.',
      'Alvaro Ortiz Troncoso, CC BY-SA 4.0',
      'https://upload.wikimedia.org/wikipedia/commons/2/22/Strix_aluco_-_Tawny_Owl_XC497317.mp3'),
  ArchiveSound(
      'Slow Down',
      '19. Mai 1997, Pazifik, 16-mal schneller',
      'Sieben Minuten lang wird der Ton immer tiefer. Forscher der NOAA vermuten einen Eisberg, der am Meeresgrund schleift.',
      'NOAA, gemeinfrei',
      'https://upload.wikimedia.org/wikipedia/commons/transcoded/7/79/Slowdown.ogg/Slowdown.ogg.mp3'),
  ArchiveSound(
      'Julia',
      '1. März 1999, Pazifik, 16-mal schneller',
      'Ein Laut wie ein Seufzen, gehört im ganzen östlichen Pazifik. Die NOAA nennt als wahrscheinliche Ursache einen großen Eisberg vor der Antarktis.',
      'NOAA, gemeinfrei',
      'https://upload.wikimedia.org/wikipedia/commons/transcoded/4/44/Julia_sound.ogg/Julia_sound.ogg.mp3'),
  ArchiveSound(
      'Der Schrei aus dem Wald',
      'Rotfuchs',
      'Heiser und fast wie ein Mensch: So schreien Füchse, vor allem im Winter in der Paarungszeit.',
      'Livlandfahrer, CC BY-SA 4.0',
      'https://upload.wikimedia.org/wikipedia/commons/f/fd/FuchsSchreit.mp3'),
];
