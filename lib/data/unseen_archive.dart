// Real pictures, films, sounds, files and books with their origin.

import 'unseen.dart';

class ArchivePicture {
  const ArchivePicture(this.title, this.when, this.told, this.known, this.proof,
      this.by, this.asset, this.page,
      {this.quiz = false, this.kirlian = false});

  final String title;
  final String when;
  final String told;
  final String known;
  final Proof proof;

  /// Photographer and licence.
  final String by;
  final String asset;

  /// File name at Wikimedia Commons.
  final String page;
  final bool quiz;
  final bool kirlian;
}

/// Item of the Internet Archive.
class ArchiveItem {
  const ArchiveItem(this.id, this.title, this.sub, this.text,
      [this.parts = const []]);

  final String id;
  final String title;
  final String sub;
  final String text;

  /// Name and file of what can be played here.
  final List<(String, String)> parts;

  Uri address(String file) => Uri.https('archive.org', '/download/$id/$file');
}

class ArchiveSound {
  const ArchiveSound(
      this.title, this.sub, this.text, this.by, this.url, this.proof);

  final String title;
  final String sub;
  final String text;
  final String by;
  final String url;
  final Proof proof;
}

const archivePictures = [
  ArchivePicture(
      'Mary Lincoln und ihr toter Mann',
      'Um 1870, USA',
      'Hinter der Witwe von Präsident Lincoln steht eine helle Gestalt und legt ihr die Hände auf die Schultern.',
      'Der Fotograf Mumler kam 1869 wegen Betrugs vor Gericht. Er wurde freigesprochen, weil niemand den Trick sicher zeigen konnte. Heute gilt das Bild als Doppelbelichtung.',
      Proof.widerlegt,
      'William H. Mumler, gemeinfrei',
      'assets/archive/a00.webp',
      'Mumler (Lincoln).jpg',
      quiz: true),
  ArchivePicture(
      'Der Sohn am Steuer',
      'Um 1920, Großbritannien',
      'Ein Paar lehnt am Auto. Am Steuer erscheint eine Gestalt, die die beiden für ihren verstorbenen Sohn hielten.',
      'William Hope wurde 1922 beim Austauschen von Fotoplatten ertappt. Das Bild gilt als Doppelbelichtung.',
      Proof.widerlegt,
      'William Hope, National Media Museum, ohne bekannte Rechte',
      'assets/archive/a01.webp',
      'Couple with a spirit in their car (8702358128).jpg',
      quiz: true),
  ArchivePicture(
      'Paar mit junger Frau',
      'Um 1920, Großbritannien',
      'Über einem Paar schwebt das Gesicht einer jungen Frau.',
      'Auch dieses Bild ist von William Hope, der beim Austauschen von Fotoplatten ertappt wurde.',
      Proof.widerlegt,
      'William Hope, National Media Museum, gemeinfrei',
      'assets/archive/a02.webp',
      'A couple with a young female spirit.jpg'),
  ArchivePicture(
      'Henri Robin und das Gespenst',
      '1863, Frankreich',
      'Ein Mann ringt mit einem durchsichtigen Gespenst.',
      'Das Bild war nie als echt gedacht. Der Zauberkünstler Robin warb damit für seine Bühnenschau.',
      Proof.widerlegt,
      'Eugène Thiébault, gemeinfrei',
      'assets/archive/a03.webp',
      'Henri Robin et un spectre.jpg',
      quiz: true),
  ArchivePicture(
      'Gestalt im Tuch',
      '19. Jahrhundert, Großbritannien',
      'Zwischen den Lebenden zeigen sich ein verhülltes Kind und eine Gestalt im Hintergrund.',
      'Der Zauberkünstler William Marriott zeigte das Bild 1910 als Beispiel für Betrug.',
      Proof.widerlegt,
      'Frederick Hudson, gemeinfrei',
      'assets/archive/a04.webp',
      'Frederick Hudson fake spirit photograph.png'),
  ArchivePicture(
      'Houdini trifft Lincoln',
      '1920er Jahre, USA',
      'Der Zauberkünstler Houdini sitzt beim längst verstorbenen Präsidenten Lincoln.',
      'Houdini ließ das Bild selbst machen. Er wollte zeigen, wie leicht solche Fotos zu fälschen sind.',
      Proof.widerlegt,
      'Im Auftrag von Harry Houdini, gemeinfrei',
      'assets/archive/a05.webp',
      'Houdini and Lincoln.jpg',
      quiz: true),
  ArchivePicture(
      'So entsteht ein Geisterbild',
      '1932',
      'Ein durchsichtiger Geist steht im Raum.',
      'Das Bild wurde als Anleitung gemacht: zwei Aufnahmen auf derselben Platte.',
      Proof.widerlegt,
      'Frederick D. Ryder, gemeinfrei',
      'assets/archive/a06.webp',
      'Double exposure ghost photograph.png'),
  ArchivePicture(
      'Erscheinung bei der Herzogin',
      'Vor 1895, Frankreich',
      'Bei einer Sitzung im Haus der Herzogin von Pomar soll eine Gestalt erschienen sein.',
      'Wie das Bild entstand, ist nicht überliefert. Doppelbelichtung war damals schon bekannt.',
      Proof.berichtet,
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a07.webp',
      'Apparition chez la duchesse de Pomar.jpg'),
  ArchivePicture(
      'Fund im Museumsarchiv',
      'Frühes 20. Jahrhundert, Großbritannien',
      'Das Museum in Tyne and Wear fand eine Reihe Glasbilder mit dem Titel „Psychische Fotografie aus neuem Blickwinkel“. Dieses zeigt einen hellen Streifen, der wie Stoff aussieht.',
      'Wer sie gemacht hat und wie, ist offen.',
      Proof.berichtet,
      'Tyne & Wear Archives & Museums, ohne bekannte Rechte',
      'assets/archive/a08.webp',
      'A Psychic Apparition.jpg'),
  ArchivePicture(
      'Der Hund, der schon tot war',
      'Vor 1939',
      'Links soll der Kopf eines Terriers zu sehen sein, der Wochen vorher gestorben war.',
      'Fotograf und Umstände sind unbekannt. Prüfen lässt sich das nicht mehr.',
      Proof.berichtet,
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a09.webp',
      'Dog spirit photograph.png'),
  ArchivePicture(
      'Gestalt bei Madame d’Espérance',
      'Um 1890',
      'Neben dem Medium steht eine verschleierte Gestalt, die angeblich aus dem Nichts kam.',
      'Madame d’Espérance wurde mehrmals beschuldigt, selbst die Gestalt zu spielen. Bewiesen ist die Erscheinung nicht.',
      Proof.berichtet,
      'Aus einem Buch von Cesare Lombroso, gemeinfrei',
      'assets/archive/a10.webp',
      'Madame D\'Esperance materialization.png'),
  ArchivePicture(
      'Der Tisch schwebt',
      '25. November 1898, Frankreich',
      'Im Haus des Astronomen Camille Flammarion hebt sich ein Tisch vor Zeugen. Das Medium ist Eusapia Palladino.',
      'Die Aufnahme ist nicht nachbearbeitet. Palladino wurde aber mehrmals dabei ertappt, wie sie mit Fuß oder Hand nachhalf. Manche Forscher blieben trotzdem überzeugt.',
      Proof.offen,
      'H. Mairet, gemeinfrei',
      'assets/archive/a11.webp',
      'Eusapia-Palladino-levitation--table.jpg'),
  ArchivePicture(
      'Schwebender Tisch in Genua',
      '31. Mai 1901, Italien',
      'Professoren und ein Kapitän sitzen um einen Tisch, der sich hebt.',
      'Die Namen der Zeugen stehen im Buch des Psychiaters Enrico Morselli. Er hielt die Kraft für echt, aber nicht für Geister.',
      Proof.offen,
      'Enrico Morselli, gemeinfrei',
      'assets/archive/a12.webp',
      'Levitazione durante seduta spiritica del 31 maggio 1901.jpg'),
  ArchivePicture(
      'Abdruck einer Geisterhand',
      'Um 1900, Italien',
      'Nach einer Sitzung mit Palladino fand sich der Abdruck einer Hand im Ton.',
      'Der Gipsabguss liegt heute in der Bibliothek von Mantua. Ob das Medium selbst in den Ton griff, konnte niemand ausschließen.',
      Proof.offen,
      'Ercole Chiaia, gemeinfrei',
      'assets/archive/a13.webp',
      'Cast of the hand of the ghost John King.jpg'),
  ArchivePicture(
      'Messgerät für ein Medium',
      '1909, Italien',
      'Mit solchen Geräten wollten Forscher messen, ob Palladino Dinge ohne Berührung bewegt.',
      'Die Versuche gab es wirklich. Das Ergebnis blieb umstritten.',
      Proof.belegt,
      'Aus einem Buch von Cesare Lombroso, gemeinfrei',
      'assets/archive/a14.webp',
      'Palladino experimental apparatus.png'),
  ArchivePicture(
      'Tisch in der Luft',
      '1909',
      'Bei einer Sitzung im Haus eines Barons hängt der Tisch in der Luft.',
      'Ein Pressefoto ohne überlieferte Prüfung. Solche Tische ließen sich auch mit Knie und Fuß heben.',
      Proof.berichtet,
      'Bain News Service, gemeinfrei',
      'assets/archive/a15.webp',
      'Seance at Baron von Erhardt\'s - Table in air LCCN2014683127.jpg'),
  ArchivePicture(
      'Lichtflecken in Bristol',
      '1872, England',
      'Der Fotograf John Beattie wollte prüfen, ob Geisterfotos echt sind. Auf seinen eigenen Platten erschienen helle Formen.',
      'Beattie galt als ehrlich und fand keine Erklärung. Fehler in der Platte oder ein Helfer sind möglich.',
      Proof.offen,
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a16.webp',
      'John Beattie Eugene Rochas seance.jpg',
      quiz: true),
  ArchivePicture(
      'Franek Kluski mit Phantom',
      'Um 1920, Polen',
      'Neben dem Medium zeigt sich eine Gestalt.',
      'Auf dem Foto sieht die Gestalt nach Stoff aus. Offen wird bis heute über seine Handabgüsse aus Wachs gestritten.',
      Proof.berichtet,
      'Norbert Okołowicz, gemeinfrei',
      'assets/archive/a17.webp',
      'Franek Kluski medium.jpg'),
  ArchivePicture(
      'Linda Gazzera',
      '1909, Italien',
      'Aus dem Medium soll ein Stoff treten, der ein Gesicht bildet.',
      'Kritiker erkannten flache Bilder und Stoff.',
      Proof.widerlegt,
      'Doctor Imoda, gemeinfrei',
      'assets/archive/a18.webp',
      'Ectoplasm emanated by Linda Gazzera.jpg'),
  ArchivePicture(
      'Das Gesicht aus der Zeitung',
      '27. November 1912',
      'Das Medium Eva C. von hinten. Von vorn sah man bei ihr ein fremdes Gesicht, hier sieht man das Papier dahinter.',
      'Es war aus der Zeitschrift „Le Miroir“ ausgeschnitten. Man konnte sogar Buchstaben lesen.',
      Proof.widerlegt,
      'Schrenck-Notzing, A. von (Albert), gemeinfrei',
      'assets/archive/a19.webp',
      'EvaC-medium-27-nov-1912.jpg',
      quiz: true),
  ArchivePicture(
      'Helen Duncan',
      '1928, Schottland',
      'Eine Geistergestalt steht neben dem Medium.',
      'Die Gestalt besteht aus Tüchern und einer Maske. Duncan kam 1944 ins Gefängnis, nach einem alten Gesetz gegen Zauberei.',
      Proof.widerlegt,
      'Harvey Metcalfe, gemeinfrei',
      'assets/archive/a20.webp',
      'Helen Duncan fake ectoplasm.jpg',
      quiz: true),
  ArchivePicture(
      'Einer Nielsen',
      '1930, Dänemark',
      'Aus dem Mund des Mediums quillt ein heller Stoff.',
      'Nielsen wurde 1922 in Oslo des Betrugs überführt.',
      Proof.widerlegt,
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a21.webp',
      'Einer Nielsen 1930.png'),
  ArchivePicture(
      'Die Hand von „Margery“',
      'Um 1930, USA',
      'Eine fremde Hand drückt ihren Daumen in Wachs.',
      'Der Daumenabdruck gehörte ihrem Zahnarzt, und der lebte noch.',
      Proof.widerlegt,
      'Aus einem Buch von Stanley De Brath, gemeinfrei',
      'assets/archive/a22.webp',
      'Mina Crandon materialized hand.png'),
  ArchivePicture(
      'Silver Belle',
      '1953, USA',
      'Der Geist „Silver Belle“ steht neben dem Medium.',
      'Die Gestalt wurde als verkleidete Person entlarvt.',
      Proof.widerlegt,
      'Jack Edwards, gemeinfrei',
      'assets/archive/a23.webp',
      'Silver Belle Fraud.jpg'),
  ArchivePicture(
      'Der Trick mit dem Stoff',
      '1922',
      'Ein Zauberkünstler zeigt, wie Ektoplasma gemacht wird.',
      'Carlos María de Heredia war Priester und Zauberkünstler. Er führte die Tricks öffentlich vor.',
      Proof.belegt,
      'Aus dem Buch von C. M. de Heredia, gemeinfrei',
      'assets/archive/a24.webp',
      'Magician Heredia with fake ectoplasm.png'),
  ArchivePicture(
      'Geister von der Stange',
      '1910, Großbritannien',
      'Der Zauberkünstler Marriott steht zwischen gekauften Geisterfiguren.',
      'Es gab einen geheimen Katalog, aus dem Medien solche Figuren bestellen konnten.',
      Proof.belegt,
      'William Marriott, gemeinfrei',
      'assets/archive/a25.webp',
      'William Marriott with fake materializations.png'),
  ArchivePicture(
      'Houdini deckt auf',
      'Um 1925, New York',
      'Houdini zeigt einer Runde von Männern, womit Medien ihr Publikum täuschten.',
      'Er suchte nach dem Tod seiner Mutter selbst ein echtes Medium und fand keines.',
      Proof.belegt,
      'Fotograf unbekannt, gemeinfrei',
      'assets/archive/a26.webp',
      'Houdini displays tricks of fraudulent mediums.jpg'),
  ArchivePicture(
      'Faradays Tischversuch',
      '1853, England',
      'Der Physiker Michael Faraday prüfte, warum sich Tische beim Tischrücken drehen.',
      'Die Hände schoben unbewusst. Heute nennt man das ideomotorischen Effekt.',
      Proof.belegt,
      'Michael Faraday, gemeinfrei',
      'assets/archive/a27.webp',
      'Faraday apparatus for ideomotor effect on table turning.png'),
  ArchivePicture(
      'Koffer eines Geisterjägers',
      '1936, Großbritannien',
      'Kameras, Siegel für Türen, Maßband, Taschenlampe und Pulver für Fingerabdrücke.',
      'Der Koffer gehörte Harry Price, dem bekanntesten Geisterjäger seiner Zeit.',
      Proof.belegt,
      'Harry Price, gemeinfrei',
      'assets/archive/a28.webp',
      'Ghost kit.jpg'),
  ArchivePicture(
      'Ruine von Borley',
      '1944, England',
      'Das Pfarrhaus galt als Englands Haus mit dem meisten Spuk.',
      'Es brannte 1939 ab. Spätere Prüfer warfen Harry Price vor, einiges übertrieben zu haben.',
      Proof.berichtet,
      'Noel F. Busch, gemeinfrei',
      'assets/archive/a29.webp',
      'Borley Rectory ruins.png'),
  ArchivePicture(
      'Hanussen bei der Sitzung',
      'Um 1928, Berlin',
      'Der Hellseher Hanussen in der Mitte einer Runde.',
      'Er war ein Bühnenkünstler mit Tricks und großem Einfluss. 1933 wurde er ermordet.',
      Proof.belegt,
      'Aus einem Buch von Richard Lewinsohn, gemeinfrei',
      'assets/archive/a30.webp',
      'Erik Jan Hanussen seance.png'),
  ArchivePicture(
      'Sitzung in Sydney',
      '1939, Australien',
      'Ein Mann und eine Frau mit verbundenen Augen sitzen vor einem Vorhang und hoffen auf Nachricht von Toten.',
      'Das Foto zeigt den Ablauf einer echten Sitzung, keine Erscheinung.',
      Proof.belegt,
      'Ray Olsen, gemeinfrei',
      'assets/archive/a31.webp',
      'Seance, Balmain, 1939 slnsw.jpg'),
  ArchivePicture(
      'Die Schwestern Fox',
      '1852, USA',
      'Mit Klopfzeichen im Haus der Schwestern begann 1848 die große Geisterbewegung.',
      '1888 sagte Margaret, sie habe mit den Zehen geknackt. Ein Jahr später nahm sie das zurück.',
      Proof.berichtet,
      'N. Currier, gemeinfrei',
      'assets/archive/a32.webp',
      'Mrs. Fish and the Misses Fox LCCN2002710596 (cropped).jpg'),
  ArchivePicture(
      'Nebel am Friedhof',
      '2004, USA',
      'Auf dem Union-Friedhof in Connecticut liegt ein heller Nebel um die fotografierte Person.',
      'Atem vor dem Blitz oder feuchte Luft sehen genauso aus. Geprüft wurde es nicht.',
      Proof.berichtet,
      '2112guy, gemeinfrei',
      'assets/archive/a33.webp',
      'Unioncemetery02.jpg'),
  ArchivePicture(
      'Kirlian-Foto einer Hand',
      '21. Jahrhundert',
      'Um die Finger leuchtet ein Kranz.',
      'Hohe Spannung lässt die Luft an der Haut leuchten. Feuchte und Druck ändern das Bild. Eine Seele zeigt es nicht.',
      Proof.belegt,
      'C4r0, CC BY-SA 3.0',
      'assets/archive/a34.webp',
      'C4r0 kirlian photography hand.jpg',
      kirlian: true),
  ArchivePicture(
      'Zwei Fingerkuppen',
      '2005',
      'Zwei Finger mit Strahlenkranz.',
      'Derselbe Finger sieht jede Minute etwas anders aus, weil sich der Schweiß auf der Haut ändert.',
      Proof.belegt,
      'Joe wiki, gemeinfrei',
      'assets/archive/a35.webp',
      'Kirlian finger 2a.jpg',
      kirlian: true),
  ArchivePicture(
      'Blatt einer Buntnessel',
      '1980',
      'Das Blatt leuchtet an Rand und Adern.',
      'Ein frisches Blatt leuchtet stärker, weil es mehr Wasser enthält.',
      Proof.belegt,
      'MrX, CC BY-SA 3.0',
      'assets/archive/a36.webp',
      'Kirlian Photograph of a Coleus Leaf 1980.jpg',
      kirlian: true),
  ArchivePicture(
      'Tomate vor und nach dem Kochen',
      '2003',
      'Links und rechts dieselbe Frucht, einmal roh und einmal gekocht.',
      'Für manche ein Zeichen verlorener Lebenskraft. Gekochte Tomaten leiten den Strom aber auch anders.',
      Proof.berichtet,
      'David Wolfie, gemeinfrei',
      'assets/archive/a37.webp',
      'Kirlian-pomodori.jpg',
      kirlian: true),
  ArchivePicture(
      'Münzen leuchten auch',
      '2005',
      'Auch Münzen haben einen Strahlenkranz.',
      'Das Leuchten braucht also kein Leben, nur Strom und Luft.',
      Proof.belegt,
      'Joe wiki, gemeinfrei',
      'assets/archive/a38.webp',
      'Kirlian coins.jpg',
      kirlian: true),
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
];

const archiveFiles = [
  ArchiveItem(
      'CIA-RDP96-00788R001700210016-5',
      'Das Monroe-Institut',
      'Akten von 1978 bis 1984',
      'Das US-Militär prüfte, ob Töne über Kopfhörer das Bewusstsein so verändern, dass Menschen mehr wahrnehmen.'),
  ArchiveItem(
      'CIA-RDP96-00791R000100480003-3',
      'Projekt Scanate',
      '1970er Jahre',
      'Erste Versuche im Auftrag des Geheimdienstes: Menschen sollen Orte beschreiben, von denen sie nur die Koordinaten kennen.'),
  ArchiveItem(
      'CIA-RDP96-00787R000500410001-3',
      'Fernwahrnehmung von echten Orten',
      'August 1974',
      'Bericht des Forschungsinstituts SRI. Ein Mensch besucht einen Ort, ein anderer beschreibt ihn aus der Ferne.'),
  ArchiveItem('CIA-RDP96-00788R000900150001-7', 'Geiseln im Iran', 'Um 1980',
      'Protokoll einer Sitzung. Ein Seher des Militärs soll etwas über die Geiseln in Teheran herausfinden.'),
  ArchiveItem(
      'CIA-RDP96-00788R001900760001-9',
      'Mars vor einer Million Jahren',
      'Sitzung von 1984',
      'Ein Seher beschreibt Pyramiden und große Menschen auf dem Mars. In der Akte als Übung geführt. Prüfen lässt sich das nicht.'),
  ArchiveItem('CIA-RDP96-00792R000700540001-1', 'Uri Geller', '1970er Jahre',
      'Unterlagen über den Mann, der Löffel bog. Das Institut SRI testete ihn 1973 beim Erraten von Zeichnungen.'),
  ArchiveItem('CIA-RDP96-00791R000200180006-4', 'Das Schlussgutachten', '1995',
      'Zwei Gutachter, zwei Meinungen: Die Statistikerin Jessica Utts sah einen echten Effekt, der Psychologe Ray Hyman nicht. Das Programm wurde beendet, weil es für Einsätze nichts brachte.'),
];

const archiveBooks = [
  ArchiveItem(
      'phantasmsoflivin01gurn',
      'Phantasms of the Living',
      'Gurney, Myers, Podmore, 1886, englisch',
      'Rund 700 geprüfte Berichte von Menschen, denen jemand im Moment seines Todes erschien.'),
  ArchiveItem(
      'humanpersonality01myeruoft',
      'Human Personality',
      'Frederic Myers, 1903, englisch',
      'Myers sammelt Träume, Trance und Erscheinungen und fragt, ob der Mensch den Tod überlebt.'),
  ArchiveItem(
      'proceedingssoci05britgoog',
      'Berichte der Society for Psychical Research',
      'Großbritannien, ab 1882, englisch',
      'Die erste Forschergruppe für Übersinnliches. Viele Mitglieder waren Professoren.'),
  ArchiveItem(
      'phenomenaofmater00schr',
      'Phenomena of Materialisation',
      'Schrenck-Notzing, 1923, englisch',
      'Der Münchner Arzt fotografierte jahrelang das Medium Eva C. Einige Bilder wurden später als Fälschung erkannt.'),
  ArchiveItem(
      'dieseherinvonpre01kern',
      'Die Seherin von Prevorst',
      'Justinus Kerner, 1832, deutsch',
      'Der Arzt und Dichter beschreibt eine kranke Frau, die mit Geistern sprach.'),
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
      'https://upload.wikimedia.org/wikipedia/commons/transcoded/2/25/Bloop.ogg/Bloop.ogg.mp3',
      Proof.belegt),
  ArchiveSound(
      'Upsweep',
      'Seit 1991, Pazifik, 20-mal schneller',
      'Ein Heulen, das mit den Jahreszeiten lauter und leiser wird. Vermutet wird ein Vulkan am Meeresgrund. Sicher ist es nicht.',
      'NOAA, gemeinfrei',
      'https://upload.wikimedia.org/wikipedia/commons/transcoded/e/ee/Upsweep_20%C3%97.ogg/Upsweep_20%C3%97.ogg.mp3',
      Proof.offen),
  ArchiveSound(
      'Schrei in der Nacht',
      'Schleiereule',
      'Dieser Schrei wurde oft für eine Todesfee oder einen Geist gehalten. Schleiereulen leben in Kirchtürmen und Ruinen.',
      'Jens Loose, CC BY-SA 4.0',
      'https://upload.wikimedia.org/wikipedia/commons/1/15/Tyto_alba_-_Western_Barn_Owl_XC592539.mp3',
      Proof.belegt),
  ArchiveSound(
      'Ruf des Totenvogels',
      'Waldkauz',
      'Sein Ruf klang für viele wie „Komm mit“. Wer ihn hörte, glaubte an einen nahen Tod. Früher brannte nachts nur bei Kranken Licht, und das zog Insekten und den Kauz an.',
      'Alvaro Ortiz Troncoso, CC BY-SA 4.0',
      'https://upload.wikimedia.org/wikipedia/commons/2/22/Strix_aluco_-_Tawny_Owl_XC497317.mp3',
      Proof.belegt),
];
