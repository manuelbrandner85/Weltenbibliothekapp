// Cases in which something hidden came to light, with the original paper.
// Longer texts stand in the articles and files the entries lead to.

import '../akten/akten_modell.dart';
import 'erklaert_modell.dart';

class Enthuellung {
  const Enthuellung({
    required this.id,
    required this.jahr,
    required this.titel,
    required this.filter,
    required this.geheim,
    required this.wie,
    required this.folge,
    required this.dokument,
    this.bild,
    this.verweise = const [],
  });

  final String id;

  /// Year in which it became known.
  final int jahr;
  final String titel;
  final List<String> filter;
  final String geheim;
  final String wie;
  final String folge;
  final AktenQuelle dokument;
  final AktenBild? bild;
  final List<Verweis> verweise;
}

const enthuellungFilter = [
  'Staat',
  'Firmen',
  'Medizin',
  'Geheimdienste',
  'Deutschland',
];

const enthuellungen = <Enthuellung>[
  Enthuellung(
    id: 'emser',
    jahr: 1870,
    titel: 'Die gekürzte Depesche von Bad Ems',
    filter: ['Staat', 'Deutschland'],
    geheim:
        'Otto von Bismarck bekam ein Telegramm über ein Gespräch des '
        'preußischen Königs mit dem französischen Botschafter. Er strich es '
        'so zusammen, dass es wie eine schroffe Abfuhr klang, und gab es an '
        'die Presse. Wenige Tage später erklärte Frankreich den Krieg.',
    wie:
        '1892 las Reichskanzler Caprivi im Reichstag den vollen Wortlaut '
        'vor. Bismarck beschrieb seine Kürzung in den Erinnerungen selbst '
        'und ohne Reue.',
    folge:
        'Die beiden Fassungen stehen heute nebeneinander und gelten als '
        'Schulbeispiel dafür, wie Weglassen wirkt.',
    dokument: AktenQuelle(
        'Beide Fassungen im Wortlaut',
        'https://de.wikipedia.org/wiki/Emser_Depesche'),
    bild: AktenBild(
      datei: 'zeit/emser.webp',
      breite: 596,
      hoehe: 1216,
      text:
          'An dieser Stelle in Bad Ems sprach der französische Botschafter '
          'den König am 13. Juli 1870 an.',
      herkunft: 'Holger Weinandt, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Gedenkstein_Emser_Depesche'
          '.jpg',
    ),
  ),
  Enthuellung(
    id: 'panama',
    jahr: 1892,
    titel: 'Der Panama-Skandal in Frankreich',
    filter: ['Staat', 'Firmen'],
    geheim:
        'Die Gesellschaft für den Bau des Panamakanals war pleite. Mit '
        'Geschenken an Zeitungen und Abgeordnete hatte sie trotzdem noch '
        'eine Anleihe durchgebracht. Rund 800.000 Franzosen verloren ihr '
        'Erspartes.',
    wie:
        'Zeitungen druckten 1892 Namen und Summen. Das Parlament setzte '
        'einen Untersuchungsausschuss ein.',
    folge:
        'Ein früherer Minister kam ins Gefängnis, die meisten anderen gingen '
        'frei aus. Auf dem Weg wurde auch Hetze gegen Juden verbreitet, weil '
        'zwei der Vermittler jüdischer Herkunft waren.',
    dokument: AktenQuelle(
        'Darstellung mit den Quellen',
        'https://de.wikipedia.org/wiki/Panamaskandal'),
    bild: AktenBild(
      datei: 'zeit/panama.webp',
      breite: 836,
      hoehe: 1216,
      text:
          '„Das goldene Kalb“: So verspottete eine Pariser Zeitung 1892 den '
          'Skandal.',
      herkunft: 'Henri Meyer, 1892, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Veau_d%27or_%28Panama%29.j'
          'pg',
    ),
  ),
  Enthuellung(
    id: 'dreyfus',
    jahr: 1894,
    titel: 'Die Affäre Dreyfus',
    filter: ['Staat'],
    geheim:
        'Der Hauptmann Alfred Dreyfus wurde wegen Verrats auf die '
        'Teufelsinsel verbannt. Er war unschuldig. Die Richter hatten eine '
        'geheime Mappe bekommen, von der die Verteidigung nichts wusste. '
        'Dass er Jude war, machte ihn zum bequemen Schuldigen.',
    wie:
        'Oberstleutnant Picquart fand den wahren Schreiber und wurde dafür '
        'versetzt. Am 13. Januar 1898 nannte Émile Zola auf der Titelseite '
        'der Zeitung L\'Aurore alle Verantwortlichen beim Namen.',
    folge:
        '1906 hob das höchste Gericht das Urteil auf. Dreyfus bekam seinen '
        'Rang zurück.',
    dokument: AktenQuelle(
        'Zolas Brief im Original, Bibliothèque nationale',
        'https://gallica.bnf.fr/ark:/12148/bpt6k701453s'),
    bild: AktenBild(
      datei: 'zeit/dreyfus.webp',
      breite: 948,
      hoehe: 1216,
      text:
          'Die Zeitung „L’Aurore“ vom 13. Januar 1898 mit dem offenen Brief '
          'von Émile Zola.',
      herkunft: 'L’Aurore, 1898, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:L%27aurore._Deuxi%C3%A8me_'
          'ann%C3%A9e._Num%C3%A9ro_87._Jeudi_13_janvier_1898._J%27accuse._Par'
          'is_Mus%C3%A9es_20231001210027.jpg',
    ),
  ),
  Enthuellung(
    id: 'kongo',
    jahr: 1904,
    titel: 'Die Gräuel im Kongo',
    filter: ['Staat', 'Firmen'],
    geheim:
        'König Leopold von Belgien besaß den Kongo wie ein Privatgrundstück. '
        'Für Kautschuk ließ er Dörfer niederbrennen und Geiseln nehmen. Nach '
        'außen sprach er von Wohltätigkeit.',
    wie:
        'Der britische Konsul Roger Casement reiste durch das Land, befragte '
        'Überlebende und legte dem Parlament in London 1904 seinen Bericht '
        'vor. Missionare brachten Fotos mit.',
    folge:
        '1908 musste Leopold den Kongo an den belgischen Staat abgeben. Die '
        'Ausbeutung ging in milderer Form weiter.',
    dokument: AktenQuelle(
        'Casements Bericht von 1904, Internet Archive',
        'https://archive.org/details/CasementReport'),
    bild: AktenBild(
      datei: 'zeit/kongo.webp',
      breite: 500,
      hoehe: 688,
      text:
          'Der britische Konsul Roger Casement schrieb 1904 den Bericht über '
          'die Gräuel im Kongo.',
      herkunft: 'Unbekannt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Roger_Casement_Photo.jpg',
    ),
  ),
  Enthuellung(
    id: 'dschungel',
    jahr: 1906,
    titel: 'Die Schlachthöfe von Chicago',
    filter: ['Firmen', 'Medizin'],
    geheim:
        'Verdorbenes Fleisch wurde gefärbt und in Dosen verkauft, Verletzte '
        'arbeiteten weiter. Die Firmen bestritten alles.',
    wie:
        'Der Schriftsteller Upton Sinclair arbeitete sieben Wochen unerkannt '
        'dort und schrieb darüber den Roman „Der Dschungel“. Präsident '
        'Roosevelt schickte Prüfer, und die bestätigten das meiste.',
    folge:
        'Noch im selben Jahr beschloss der Kongress Gesetze über saubere '
        'Lebensmittel und Fleischbeschau.',
    dokument: AktenQuelle(
        'Das Gesetz von 1906 mit den Quellen',
        'https://en.wikipedia.org/wiki/Pure_Food_and_Drug_Act'),
    bild: AktenBild(
      datei: 'zeit/dschungel.webp',
      breite: 935,
      hoehe: 1216,
      text:
          'Der Schriftsteller Upton Sinclair. Für sein Buch arbeitete er '
          'verdeckt in den Schlachthöfen.',
      herkunft: 'Los Angeles Times, UCLA, CC BY 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Upton_Sinclair_in_an_overc'
          'oat_and_cap.jpg',
    ),
  ),
  Enthuellung(
    id: 'zimmermann',
    jahr: 1917,
    titel: 'Das Zimmermann-Telegramm',
    filter: ['Staat', 'Geheimdienste', 'Deutschland'],
    geheim:
        'Das deutsche Auswärtige Amt bot Mexiko heimlich ein Bündnis gegen '
        'die USA an und stellte Texas, Neu-Mexiko und Arizona in Aussicht.',
    wie:
        'Der britische Geheimdienst fing das Telegramm ab und entschlüsselte '
        'es. London überlegte wochenlang, wie man es zeigen kann, ohne das '
        'Mitlesen zu verraten. Am 1. März 1917 stand es in den Zeitungen.',
    folge:
        'Staatssekretär Zimmermann gab es zu. Fünf Wochen später traten die '
        'USA in den Krieg ein.',
    dokument: AktenQuelle(
        'Das Telegramm im US-Nationalarchiv',
        'https://www.archives.gov/milestone-documents/zimmermann-telegram'),
    bild: AktenBild(
      datei: 'zeit/zimmermann.webp',
      breite: 960,
      hoehe: 1216,
      text:
          'Das verschlüsselte Telegramm, das 1917 in Mexiko ankam.',
      herkunft: 'US-Nationalarchiv, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Zimmermann_Telegram_as_Rec'
          'eived_by_the_German_Ambassador_to_Mexico_-_NARA_-_302025.jpg',
    ),
  ),
  Enthuellung(
    id: 'teapot',
    jahr: 1924,
    titel: 'Teapot Dome: Öl gegen Bargeld',
    filter: ['Staat', 'Firmen'],
    geheim:
        'Innenminister Albert Fall verpachtete die Ölreserven der '
        'amerikanischen Marine ohne Ausschreibung an zwei Unternehmer. Dafür '
        'bekam er rund 400.000 Dollar, einen Teil davon in einer schwarzen '
        'Tasche.',
    wie:
        'Senator Thomas Walsh grub fast zwei Jahre allein in den Akten, bis '
        'jemand fragte, woher der Minister plötzlich sein Geld habe.',
    folge:
        'Fall kam als erster amerikanischer Minister ins Gefängnis. Das '
        'höchste Gericht bestätigte 1927, dass der Kongress Zeugen vorladen '
        'darf.',
    dokument: AktenQuelle(
        'Der Fall beim US-Senat',
        'https://www.senate.gov/about/powers-procedures/investigations/senate'
        '-investigates-the-teapot-dome-scandal.htm'),
    bild: AktenBild(
      datei: 'zeit/teapot.webp',
      breite: 1216,
      hoehe: 821,
      text:
          'Ölpumpen bei Teapot Dome in Wyoming, 1973.',
      herkunft: 'Boyd Norton, US-Nationalarchiv, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:OIL_WELLS_NEAR_TEAPOT_DOME'
          '%2C_WYOMING_-_NARA_-_549208.jpg',
    ),
  ),
  Enthuellung(
    id: 'katyn',
    jahr: 1943,
    titel: 'Katyn: fünfzig Jahre Lüge',
    filter: ['Staat', 'Geheimdienste'],
    geheim:
        'Im Frühjahr 1940 erschoss die sowjetische Geheimpolizei rund 22.000 '
        'polnische Offiziere, Polizisten und Beamte.',
    wie:
        'Deutsche Soldaten fanden 1943 die Gräber, und Goebbels nutzte sie '
        'für seine Hetze. Moskau schob die Tat den Deutschen zu. Auch London '
        'und Washington schwiegen, um den Verbündeten nicht zu verlieren.',
    folge:
        '1990 gab Gorbatschow die Tat zu. 1992 übergab Moskau den Befehl vom '
        '5. März 1940 mit Stalins Unterschrift.',
    dokument: AktenQuelle(
        'Akten des US-Nationalarchivs zu Katyn',
        'https://www.archives.gov/research/foreign-policy/katyn-massacre'),
    bild: AktenBild(
      datei: 'zeit/katyn.webp',
      breite: 500,
      hoehe: 710,
      text:
          'Der Vorschlag des Geheimdienstchefs Berija, die polnischen '
          'Gefangenen zu erschießen. Quer darüber steht die Unterschrift von '
          'Stalin.',
      herkunft: 'Russisches Staatsarchiv, 1940, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:%D0%94%D0%BE%D0%BA%D0%BB%D'
          '0%B0%D0%B4%D0%BD%D0%B0%D1%8F_%D0%B7%D0%B0%D0%BF%D0%B8%D1%81%D0%BA%'
          'D0%B0_%D0%BD%D0%B0%D1%80%D0%BA%D0%BE%D0%BC%D0%B0_%D0%B2%D0%BD%D1%8'
          '3%D1%82%D1%80%D0%B5%D0%BD%D0%BD%D0%B8%D1%85_%D0%B4%D0%B5%D0%BB_%D0'
          '%A1%D0%A1%D0%A1%D0%A0_%D0%9B.%D0%9F._%D0%91%D0%B5%D1%80%D0%B8%D0%B'
          '8_%D0%98.%D0%92._%D0%A1%D1%82%D0%B0%D0%BB%D0%B8%D0%BD%D1%83.jpg',
    ),
  ),
  Enthuellung(
    id: 'iran',
    jahr: 1953,
    titel: 'Der Putsch im Iran',
    filter: ['Geheimdienste', 'Staat'],
    geheim:
        'Mohammad Mossadegh, der gewählte Regierungschef, hatte das Öl '
        'verstaatlicht. Im August 1953 wurde er gestürzt. Offiziell war es '
        'ein Aufstand des Volkes.',
    wie:
        'Im Jahr 2000 druckte die New York Times einen internen Bericht. '
        '2013 bestätigte die CIA zum ersten Mal in eigenen Akten, dass sie '
        'den Sturz geplant und bezahlt hat.',
    folge:
        'Der Schah regierte bis zur Revolution von 1979. Der Putsch belastet '
        'das Verhältnis beider Länder bis heute.',
    dokument: AktenQuelle(
        'Die freigegebenen CIA-Akten, National Security Archive',
        'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB435/'),
    bild: AktenBild(
      datei: 'zeit/iran.webp',
      breite: 960,
      hoehe: 669,
      text:
          'Mohammad Mossadegh 1953 vor dem Militärgericht.',
      herkunft: 'Ebrahim Golestan, 1953, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Mohammad_Mosaddegh_in_cour'
          't_martial_by_Ebrahim_Golestan_%283%29.jpg',
    ),
  ),
  Enthuellung(
    id: 'contergan',
    jahr: 1961,
    titel: 'Contergan',
    filter: ['Medizin', 'Firmen', 'Deutschland'],
    geheim:
        'Ein Schlafmittel galt als so harmlos, dass man es ohne Rezept '
        'bekam. Tausende Kinder kamen mit schweren Fehlbildungen zur Welt. '
        'Warnungen vor Nervenschäden hatte der Hersteller schon vorher '
        'erhalten.',
    wie:
        'Der Kinderarzt Widukind Lenz ging der Häufung nach und warnte im '
        'November 1961 öffentlich. Wenige Tage später wurde das Mittel '
        'zurückgezogen.',
    folge:
        'Seit 1978 müssen neue Arzneien in Deutschland vor dem Verkauf auf '
        'Wirksamkeit und Sicherheit geprüft werden.',
    dokument: AktenQuelle(
        'Conterganstiftung: Geschichte',
        'https://contergan-infoportal.de/'),
    bild: AktenBild(
      datei: 'zeit/contergan.webp',
      breite: 1216,
      hoehe: 832,
      text:
          'Tabletten auf einem Nachttisch um 1960.',
      herkunft: 'Nachgestellt mit KI, kein freies Original',
      url:
          '',
    ),
    verweise: [
      Verweis('Akte: Contergan', 'akte', 'pharma/pharma_contergan'),
    ],
  ),
  Enthuellung(
    id: 'spiegel',
    jahr: 1962,
    titel: 'Die Spiegel-Affäre',
    filter: ['Staat', 'Deutschland'],
    geheim:
        'Nach einem Artikel über die Bundeswehr besetzte die Polizei nachts '
        'die Redaktion in Hamburg. Herausgeber Rudolf Augstein saß 103 Tage '
        'in Haft. Verteidigungsminister Strauß erklärte, er habe damit '
        'nichts zu tun.',
    wie:
        'Im Bundestag fragten Abgeordnete so lange nach, bis Strauß zugeben '
        'musste, dass er die Verhaftung eines Redakteurs in Spanien selbst '
        'veranlasst hatte.',
    folge:
        'Strauß verlor sein Amt. Das Verfassungsgericht schrieb 1966 '
        'grundlegende Sätze zur Pressefreiheit.',
    dokument: AktenQuelle(
        'Spiegel-Urteil des Verfassungsgerichts von 1966',
        'https://www.servat.unibe.ch/dfr/bv020162.html'),
    bild: AktenBild(
      datei: 'zeit/spiegel.webp',
      breite: 852,
      hoehe: 1216,
      text:
          'Am 31. Oktober 1962 fordern Menschen in Hamburg vor dem Gefängnis '
          'die Freilassung von Rudolf Augstein.',
      herkunft: 'Fritz Peyer, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Spiegel-Aff%C3%A4re_Demons'
          'tranten_vor_Untersuchungsgef%C3%A4ngnis.jpg',
    ),
    verweise: [
      Verweis('Artikel: Die Spiegel-Affäre', 'artikel', 'mat_011'),
    ],
  ),
  Enthuellung(
    id: 'northwoods',
    jahr: 1962,
    titel: 'Operation Northwoods',
    filter: ['Staat', 'Geheimdienste'],
    geheim:
        'Die Spitze der amerikanischen Streitkräfte schlug vor, Anschläge '
        'vorzutäuschen und Kuba die Schuld zu geben. Präsident Kennedy '
        'lehnte ab.',
    wie:
        'Das Papier blieb 35 Jahre geheim. 1997 gab es die Kommission frei, '
        'die alle Akten zum Kennedy-Mord sichtete.',
    folge:
        'Niemand wurde bestraft, weil nichts davon ausgeführt wurde. Das '
        'Dokument zeigt, was damals denkbar war.',
    dokument: AktenQuelle(
        'Das Originalpapier, National Security Archive',
        'https://nsarchive2.gwu.edu/news/20010430/'),
    bild: AktenBild(
      datei: 'zeit/northwoods.webp',
      breite: 897,
      hoehe: 1216,
      text:
          'Das Papier des US-Generalstabs vom 13. März 1962.',
      herkunft: 'US-Verteidigungsministerium, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:NorthwoodsMemorandum.jpg',
    ),
    verweise: [
      Verweis('Artikel: Operation Northwoods', 'artikel', 'mat_002'),
    ],
  ),
  Enthuellung(
    id: 'tonkin',
    jahr: 1964,
    titel: 'Der zweite Angriff, den es nicht gab',
    filter: ['Staat', 'Geheimdienste'],
    geheim:
        'Am 4. August 1964 meldete die US-Marine einen zweiten Angriff '
        'nordvietnamesischer Boote im Golf von Tonkin. Der Kongress gab dem '
        'Präsidenten daraufhin freie Hand für den Krieg.',
    wie:
        'Ein Historiker der NSA fand heraus, dass die abgefangenen '
        'Funksprüche falsch dargestellt worden waren. Sein Aufsatz wurde '
        '2005 freigegeben.',
    folge:
        'Der Krieg kostete Millionen Menschen das Leben. Die Vollmacht wurde '
        '1971 aufgehoben.',
    dokument: AktenQuelle(
        'Der Aufsatz und die Funksprüche',
        'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB132/'),
    bild: AktenBild(
      datei: 'zeit/tonkin.webp',
      breite: 1216,
      hoehe: 912,
      text:
          'Ein nordvietnamesisches Boot am 2. August 1964. Diesen ersten '
          'Angriff gab es, den zweiten zwei Tage später nicht.',
      herkunft: 'US-Marine, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:North_Vietnamese_motor_tor'
          'pedo_boat_in_the_Gulf_of_Tonkin_on_2_August_1964.jpg',
    ),
    verweise: [
      Verweis('Artikel: Golf von Tonkin', 'artikel', 'mat_029'),
    ],
  ),
  Enthuellung(
    id: 'cointelpro',
    jahr: 1971,
    titel: 'Einbruch beim FBI',
    filter: ['Geheimdienste', 'Staat'],
    geheim:
        'Jahrelang unterwanderte das FBI Bürgerrechtler, Kriegsgegner und '
        'andere Gruppen. Martin Luther King bekam einen anonymen Brief, der '
        'ihn zum Aufgeben treiben sollte.',
    wie:
        'Im März 1971 brachen acht Bürger in ein kleines FBI-Büro in '
        'Pennsylvania ein und schickten die Akten an Zeitungen. Erst 2014 '
        'gaben sich einige von ihnen zu erkennen.',
    folge:
        'Das Programm wurde noch 1971 beendet. Der Senat arbeitete es 1975 '
        'auf.',
    dokument: AktenQuelle(
        'Die Akten beim FBI selbst',
        'https://vault.fbi.gov/cointel-pro'),
    bild: AktenBild(
      datei: 'zeit/cointelpro.webp',
      breite: 935,
      hoehe: 1216,
      text:
          'Diesen Brief ohne Namen schickte das FBI 1964 an Martin Luther '
          'King. Er sollte ihn in den Tod treiben.',
      herkunft: 'FBI, 1964, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Mlk-uncovered-letter.png',
    ),
    verweise: [
      Verweis('Artikel: COINTELPRO', 'artikel', 'mat_003'),
    ],
  ),
  Enthuellung(
    id: 'pentagon',
    jahr: 1971,
    titel: 'Die Pentagon-Papiere',
    filter: ['Staat'],
    geheim:
        'Eine geheime Studie des Verteidigungsministeriums auf 7.000 Seiten '
        'zeigte, dass mehrere Präsidenten die Öffentlichkeit über den '
        'Vietnamkrieg getäuscht hatten.',
    wie:
        'Der Mitarbeiter Daniel Ellsberg kopierte sie Nacht für Nacht. Am '
        '13. Juni 1971 begann die New York Times mit dem Abdruck. Die '
        'Regierung wollte ihn verbieten lassen.',
    folge:
        'Das höchste Gericht entschied mit sechs zu drei Stimmen für die '
        'Zeitungen. Das Verfahren gegen Ellsberg platzte, weil Leute des '
        'Präsidenten bei seinem Arzt eingebrochen waren.',
    dokument: AktenQuelle(
        'Die ganze Studie, US-Nationalarchiv',
        'https://www.archives.gov/research/pentagon-papers'),
    bild: AktenBild(
      datei: 'zeit/pentagon.webp',
      breite: 966,
      hoehe: 1216,
      text:
          'Daniel Ellsberg 1972 vor der Presse. Er hatte die Akten kopiert.',
      herkunft: 'Bernard Gotfryd, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Daniel_Ellsberg_at_1972_pr'
          'ess_conference.jpg',
    ),
  ),
  Enthuellung(
    id: 'tuskegee',
    jahr: 1972,
    titel: 'Die Tuskegee-Studie',
    filter: ['Medizin', 'Staat'],
    geheim:
        'Vierzig Jahre lang beobachtete der amerikanische Gesundheitsdienst '
        'rund 400 schwarze Männer mit Syphilis. Man sagte ihnen nicht, was '
        'sie hatten, und gab ihnen auch dann kein Penicillin, als es längst '
        'half.',
    wie:
        'Der Mitarbeiter Peter Buxtun beschwerte sich jahrelang im Haus. '
        '1972 gab er die Unterlagen einer Reporterin.',
    folge:
        'Die Studie wurde sofort beendet. Seitdem muss in den USA eine '
        'unabhängige Stelle Versuche am Menschen prüfen. 1997 bat Präsident '
        'Clinton um Verzeihung.',
    dokument: AktenQuelle(
        'Die Gesundheitsbehörde CDC über die Studie',
        'https://www.cdc.gov/tuskegee/about/index.html'),
    bild: AktenBild(
      datei: 'zeit/tuskegee.webp',
      breite: 1216,
      hoehe: 876,
      text:
          'Ein Arzt der Studie nimmt einem der Männer Blut ab.',
      herkunft: 'US-Nationalarchiv, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Tuskegee-syphilis-study_do'
          'ctor-injecting-subject.jpg',
    ),
    verweise: [
      Verweis('Akte: Tuskegee', 'akte', 'pharma/pharma_tuskegee'),
    ],
  ),
  Enthuellung(
    id: 'watergate',
    jahr: 1974,
    titel: 'Watergate',
    filter: ['Staat', 'Geheimdienste'],
    geheim:
        'Männer im Auftrag des Wahlkampfteams von Präsident Nixon brachen '
        '1972 bei der Gegenpartei ein. Das Weiße Haus vertuschte es und '
        'wollte sogar die CIA benutzen, um das FBI zu stoppen.',
    wie:
        'Zwei junge Reporter der Washington Post blieben dran. Ein '
        'Mitarbeiter verriet vor dem Senat, dass Nixon jedes Gespräch '
        'aufnehmen ließ. Das höchste Gericht zwang ihn, die Bänder '
        'herauszugeben.',
    folge:
        'Am 9. August 1974 trat Nixon zurück. Sein Schreiben besteht aus '
        'einem Satz.',
    dokument: AktenQuelle(
        'Akten und Tonbänder, Nixon-Bibliothek',
        'https://www.nixonlibrary.gov/white-house-tapes'),
    bild: AktenBild(
      datei: 'zeit/watergate.webp',
      breite: 926,
      hoehe: 1216,
      text:
          'Mit diesem einen Satz trat Richard Nixon am 9. August 1974 zurück.',
      herkunft: 'Weißes Haus, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Letter_of_Resignation_of_R'
          'ichard_M._Nixon%2C_1974.jpg',
    ),
  ),
  Enthuellung(
    id: 'church',
    jahr: 1975,
    titel: 'Der Church-Ausschuss',
    filter: ['Geheimdienste', 'Staat'],
    geheim:
        'CIA, FBI und NSA hatten Briefe geöffnet, Telegramme mitgelesen und '
        'Morde an ausländischen Politikern geplant.',
    wie:
        'Nach Berichten der New York Times untersuchte ein Ausschuss unter '
        'Senator Frank Church 16 Monate lang die Geheimdienste und '
        'veröffentlichte 14 Bände.',
    folge:
        'Seitdem gibt es ständige Ausschüsse zur Kontrolle und ein '
        'besonderes Gericht für Abhörmaßnahmen. Mordpläne wurden verboten.',
    dokument: AktenQuelle(
        'Der Ausschuss beim US-Senat, mit allen Bänden',
        'https://www.senate.gov/about/powers-procedures/investigations/church'
        '-committee.htm'),
    bild: AktenBild(
      datei: 'zeit/church.webp',
      breite: 730,
      hoehe: 1216,
      text:
          'Die Titelseite des Berichts, den der Ausschuss des Senats 1976 '
          'vorlegte.',
      herkunft: 'US-Senat, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Church_Committee_report_%2'
          '8Book_II%29_%28page_1_crop%29.jpg',
    ),
  ),
  Enthuellung(
    id: 'lockheed',
    jahr: 1976,
    titel: 'Der Lockheed-Skandal',
    filter: ['Firmen', 'Staat'],
    geheim:
        'Der Flugzeugbauer Lockheed hatte in mehreren Ländern Politiker und '
        'Vermittler bezahlt, damit sie seine Maschinen kaufen.',
    wie:
        'Ein Unterausschuss des US-Senats legte die Zahlungen Anfang 1976 '
        'offen.',
    folge:
        'In Japan wurde ein früherer Regierungschef verurteilt, in den '
        'Niederlanden legte Prinz Bernhard seine Ämter nieder. 1977 verboten '
        'die USA ihren Firmen Bestechung im Ausland.',
    dokument: AktenQuelle(
        'Darstellung mit den Quellen',
        'https://de.wikipedia.org/wiki/Lockheed-Skandal'),
    bild: AktenBild(
      datei: 'zeit/lockheed.webp',
      breite: 1216,
      hoehe: 881,
      text:
          'Ein Starfighter der Firma Lockheed, 1979. Um solche Verkäufe ging '
          'es bei den Zahlungen.',
      herkunft: 'US-Luftwaffe, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:F-104_right_side_view.jpg',
    ),
  ),
  Enthuellung(
    id: 'mkultra',
    jahr: 1977,
    titel: 'MK-Ultra',
    filter: ['Geheimdienste', 'Medizin'],
    geheim:
        'Die CIA testete Drogen und Verhörmethoden an Menschen, die nichts '
        'davon wussten.',
    wie:
        '1973 ließ der CIA-Chef die Akten vernichten. Rund 20.000 Seiten '
        'lagen versehentlich in einem anderen Archiv und tauchten 1977 nach '
        'einer Anfrage auf.',
    folge:
        'Der Senat hörte Zeugen an. Einige Familien bekamen später '
        'Entschädigung.',
    dokument: AktenQuelle(
        'Anhörung des US-Senats von 1977',
        'https://www.intelligence.senate.gov/wp-content/uploads/2024/08/sites'
        '-default-files-hearings-95mkultra.pdf'),
    bild: AktenBild(
      datei: 'zeit/mkultra.webp',
      breite: 500,
      hoehe: 645,
      text:
          'Eine der Seiten aus dem Programm MK-Ultra, die erhalten blieben.',
      herkunft: 'CIA, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:DeclassifiedMKULTRA.jpg',
    ),
    verweise: [
      Verweis('Artikel: MK-Ultra', 'artikel', 'mat_001'),
    ],
  ),
  Enthuellung(
    id: 'flick',
    jahr: 1982,
    titel: 'Die Flick-Affäre',
    filter: ['Firmen', 'Staat', 'Deutschland'],
    geheim:
        'Der Flick-Konzern hatte Politiker mehrerer Parteien mit Geld '
        'bedacht. In seinen Büchern hieß das „Pflege der Bonner Landschaft“. '
        'Gleichzeitig bat er um einen Steuernachlass von fast einer '
        'Milliarde Mark und bekam ihn zum größten Teil.',
    wie:
        'Steuerfahnder fanden die Listen, der Spiegel machte sie öffentlich.',
    folge:
        'Ein Untersuchungsausschuss des Bundestags befragte auch den '
        'Bundeskanzler. Danach wurden die Regeln für Parteispenden '
        'verschärft.',
    dokument: AktenQuelle(
        'Bericht des Bundestags, Drucksache 10/5079',
        'https://dserver.bundestag.de/btd/10/050/1005079.pdf'),
    bild: AktenBild(
      datei: 'zeit/flick.webp',
      breite: 1216,
      hoehe: 805,
      text:
          'Das Bundeshaus in Bonn, 1966. Hier saß der Bundestag, als er die '
          'Flick-Affäre untersuchte.',
      herkunft: 'Hans-Willi Thomas, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Bundeshaus_in_Bonn_%281966'
          '%29.jpg',
    ),
  ),
  Enthuellung(
    id: 'greenpeace',
    jahr: 1985,
    titel: 'Das versenkte Schiff',
    filter: ['Geheimdienste', 'Staat'],
    geheim:
        'In Auckland sank die Rainbow Warrior nach zwei Explosionen. Das '
        'Schiff von Greenpeace wollte gegen französische Atomtests '
        'protestieren. Der Fotograf Fernando Pereira ertrank.',
    wie:
        'Die neuseeländische Polizei nahm zwei Personen mit falschen '
        'Schweizer Pässen fest. Es waren Agenten des französischen '
        'Geheimdienstes. Paris stritt erst alles ab.',
    folge:
        'Am 22. September 1985 gab der Regierungschef die Tat zu, der '
        'Verteidigungsminister trat zurück. Frankreich zahlte Entschädigung.',
    dokument: AktenQuelle(
        'Darstellung der neuseeländischen Regierung',
        'https://nzhistory.govt.nz/politics/nuclear-free-new-zealand/rainbow-'
        'warrior'),
    bild: AktenBild(
      datei: 'zeit/greenpeace.webp',
      breite: 1216,
      hoehe: 807,
      text:
          'Die „Rainbow Warrior“ im Hafen von Amsterdam, 1981, vier Jahre '
          'vor dem Anschlag.',
      herkunft: 'Hans van Dijk, Anefo, CC0',
      url:
          'https://commons.wikimedia.org/wiki/File:RainbowWarriorAmsterdam198'
          '1.jpg',
    ),
  ),
  Enthuellung(
    id: 'challenger',
    jahr: 1986,
    titel: 'Der kalte Morgen der Challenger',
    filter: ['Staat', 'Firmen'],
    geheim:
        'Ingenieure der Firma Morton Thiokol hatten am Abend vor dem Start '
        'gewarnt: Die Gummidichtungen werden bei Kälte hart. Die '
        'Firmenleitung gab trotzdem ihr Einverständnis. 73 Sekunden nach dem '
        'Start starben sieben Menschen.',
    wie:
        'In der Untersuchung tauchte das Protokoll der Nacht auf. Der '
        'Physiker Richard Feynman legte vor laufender Kamera ein Stück '
        'Dichtung in Eiswasser und zeigte, dass es starr wurde.',
    folge:
        'Die Flüge ruhten über zwei Jahre, die Raketen wurden umgebaut.',
    dokument: AktenQuelle(
        'Bericht der Untersuchungskommission, NASA',
        'https://www.nasa.gov/history/rogersrep/genindex.htm'),
    bild: AktenBild(
      datei: 'zeit/challenger.webp',
      breite: 330,
      hoehe: 267,
      text:
          'Die Raumfähre Challenger zerbricht 73 Sekunden nach dem Start am '
          '28. Januar 1986.',
      herkunft: 'NASA, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Challenger_explosion.jpg',
    ),
  ),
  Enthuellung(
    id: 'celle',
    jahr: 1986,
    titel: 'Das Celler Loch',
    filter: ['Geheimdienste', 'Staat', 'Deutschland'],
    geheim:
        '1978 sprengte der niedersächsische Verfassungsschutz ein Loch in '
        'die Gefängnismauer von Celle. Die Tat wurde der RAF zugeschrieben. '
        'Man wollte einen Spitzel einschleusen.',
    wie:
        'Acht Jahre später deckten Journalisten der Hannoverschen '
        'Allgemeinen Zeitung den Hintergrund auf.',
    folge:
        'Der Landtag setzte einen Untersuchungsausschuss ein.',
    dokument: AktenQuelle(
        'Darstellung mit den Quellen',
        'https://de.wikipedia.org/wiki/Celler_Loch'),
    bild: AktenBild(
      datei: 'zeit/celle.webp',
      breite: 1216,
      hoehe: 912,
      text:
          'Das Stück Gefängnismauer mit dem Loch steht heute als Denkmal in '
          'Celle.',
      herkunft: 'Hundehalter, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Celler_Loch_Jul_2015_1.JPG',
    ),
    verweise: [
      Verweis('Artikel: Das Celler Loch', 'artikel', 'mat_012'),
    ],
  ),
  Enthuellung(
    id: 'irancontra',
    jahr: 1986,
    titel: 'Iran-Contra',
    filter: ['Staat', 'Geheimdienste'],
    geheim:
        'Mitarbeiter von Präsident Reagan verkauften heimlich Waffen an den '
        'Iran und gaben den Gewinn an Rebellen in Nicaragua. Beides hatte '
        'der Kongress verboten.',
    wie:
        'Eine Zeitung im Libanon berichtete im November 1986 von den Waffen. '
        'Im Fernsehen sahen Millionen die Anhörungen.',
    folge:
        'Elf Beteiligte wurden verurteilt, die meisten später begnadigt oder '
        'freigesprochen.',
    dokument: AktenQuelle(
        'Die Originalakten, National Security Archive',
        'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB210/'),
    bild: AktenBild(
      datei: 'zeit/irancontra.webp',
      breite: 1216,
      hoehe: 810,
      text:
          'Oliver North, hier 2015. Er organisierte in den achtziger Jahren '
          'die geheimen Lieferungen.',
      herkunft: 'Michael Vadon, CC BY-SA 2.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Colonel_Oliver_North_%2816'
          '747130221%29.jpg',
    ),
    verweise: [
      Verweis('Artikel: Iran-Contra', 'artikel', 'mat_006'),
    ],
  ),
  Enthuellung(
    id: 'gladio',
    jahr: 1990,
    titel: 'Gladio',
    filter: ['Geheimdienste', 'Staat'],
    geheim:
        'In vielen Ländern Westeuropas lagen geheime Waffenlager bereit, '
        'dazu ausgebildete Männer für den Fall eines sowjetischen Angriffs. '
        'Die Parlamente wussten nichts davon.',
    wie:
        'Ein italienischer Richter stieß bei Ermittlungen zu einem Anschlag '
        'darauf. Im Oktober 1990 bestätigte Regierungschef Andreotti die '
        'Sache vor dem Parlament.',
    folge:
        'Das Europäische Parlament verlangte Aufklärung in allen Ländern. '
        'Auch in Deutschland gab es solche Gruppen beim BND.',
    dokument: AktenQuelle(
        'Entschließung des Europäischen Parlaments von 1990',
        'https://eur-lex.europa.eu/legal-content/DE/TXT/PDF/?uri=OJ:JOC_1990_'
        '324_R_0186_01'),
    bild: AktenBild(
      datei: 'zeit/gladio.webp',
      breite: 1216,
      hoehe: 832,
      text:
          'Vergrabene Kisten in einem Wald. Solche Lager gab es in vielen '
          'Ländern.',
      herkunft: 'Nachgestellt mit KI, kein freies Original',
      url:
          '',
    ),
    verweise: [
      Verweis('Artikel: Gladio', 'artikel', 'mat_004'),
    ],
  ),
  Enthuellung(
    id: 'stasi',
    jahr: 1992,
    titel: 'Die Stasi-Akten werden geöffnet',
    filter: ['Geheimdienste', 'Staat', 'Deutschland'],
    geheim:
        'Das Ministerium für Staatssicherheit der DDR führte Akten über '
        'Millionen Menschen. Am Ende arbeiteten rund 91.000 Beschäftigte und '
        'fast 190.000 Zuträger dafür.',
    wie:
        'Als im Winter 1989 Rauch aus den Schornsteinen stieg, besetzten '
        'Bürger die Gebäude und retteten die Akten vor dem Reißwolf.',
    folge:
        'Seit Januar 1992 darf jeder seine eigene Akte lesen. Das war '
        'weltweit neu. Über drei Millionen Anträge sind seitdem gestellt '
        'worden.',
    dokument: AktenQuelle(
        'Stasi-Unterlagen-Archiv',
        'https://www.stasi-unterlagen-archiv.de/'),
    bild: AktenBild(
      datei: 'zeit/stasi.webp',
      breite: 500,
      hoehe: 341,
      text:
          'Bürger vor der Zentrale der Stasi in Berlin, Januar 1990.',
      herkunft: 'Bundesarchiv, Bild 183-1990-0116-013, Thomas Uhlemann, CC BY-SA '
          '3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Bundesarchiv_Bild_183-1990'
          '-0116-013%2C_Berlin%2C_St%C3%BCrmung_Stasi-Zentrale.jpg',
    ),
    verweise: [
      Verweis('Akte: Die Stasi', 'akte', 'deutschland/deutschland_stasi'),
      Verweis('Artikel: Stasi und Gifte', 'artikel', 'mat_013'),
    ],
  ),
  Enthuellung(
    id: 'tabak',
    jahr: 1994,
    titel: 'Die Akten der Tabakfirmen',
    filter: ['Firmen', 'Medizin'],
    geheim:
        'Sieben Firmenchefs schworen vor dem US-Kongress, Nikotin mache '
        'nicht abhängig. Ihre eigenen Labore wussten seit den sechziger '
        'Jahren das Gegenteil.',
    wie:
        '1994 bekam ein Professor in Kalifornien zwei Kisten mit rund 4.000 '
        'internen Papieren, Absender „Mr. Butts“. Ein früherer '
        'Forschungsleiter sagte öffentlich aus.',
    folge:
        '1998 versprachen die Firmen über 200 Milliarden Dollar an 46 '
        'Bundesstaaten und mussten ihre Archive öffnen. Heute sind Millionen '
        'Seiten frei lesbar.',
    dokument: AktenQuelle(
        'Alle Akten zum Durchsuchen, Universität von Kalifornien',
        'https://www.industrydocuments.ucsf.edu/tobacco/'),
    bild: AktenBild(
      datei: 'zeit/tabak.webp',
      breite: 912,
      hoehe: 1216,
      text:
          'Das Haus von Philip Morris in New York, seit 2003 heißt der '
          'Konzern Altria.',
      herkunft: 'Eden, Janine and Jim, CC BY 2.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Altria_Building_%288156028'
          '882%29.jpg',
    ),
  ),
  Enthuellung(
    id: 'spenden',
    jahr: 1999,
    titel: 'Die schwarzen Kassen der CDU',
    filter: ['Staat', 'Deutschland'],
    geheim:
        'Die Partei führte jahrelang Konten, die in keinem Bericht standen. '
        'Altkanzler Helmut Kohl gab zu, rund zwei Millionen Mark angenommen '
        'zu haben, und weigerte sich, die Spender zu nennen.',
    wie:
        'Die Staatsanwaltschaft in Augsburg ermittelte gegen einen früheren '
        'Schatzmeister und fand eine Million Mark in bar.',
    folge:
        'Der Bundestag setzte einen Untersuchungsausschuss ein. Die Partei '
        'zahlte Strafe. Die Namen der Spender sind bis heute nicht bekannt.',
    dokument: AktenQuelle(
        'Bericht des Bundestags, Drucksache 14/9300',
        'https://dserver.bundestag.de/btd/14/093/1409300.pdf'),
    bild: AktenBild(
      datei: 'zeit/spenden.webp',
      breite: 1216,
      hoehe: 832,
      text:
          'Ein Koffer in einem Büro der neunziger Jahre.',
      herkunft: 'Nachgestellt mit KI, kein freies Original',
      url:
          '',
    ),
  ),
  Enthuellung(
    id: 'abughuraib',
    jahr: 2004,
    titel: 'Abu Ghuraib',
    filter: ['Staat', 'Geheimdienste'],
    geheim:
        'Amerikanische Soldaten quälten irakische Gefangene im selben '
        'Gefängnis, in dem schon Saddam Husseins Leute gefoltert hatten.',
    wie:
        'Der Soldat Joseph Darby gab eine CD mit Fotos an die Ermittler. Im '
        'April 2004 zeigte der Sender CBS die Bilder.',
    folge:
        'Elf Soldaten wurden verurteilt. Ein Bericht des US-Senats stellte '
        '2008 fest, dass auch Entscheidungen von ganz oben zu den '
        'Misshandlungen beigetragen hatten.',
    dokument: AktenQuelle(
        'Bericht des Streitkräfte-Ausschusses, US-Senat',
        'https://www.armed-services.senate.gov/imo/media/doc/Detainee-Report-'
        'Final_April-22-2009.pdf'),
    bild: AktenBild(
      datei: 'zeit/abughuraib.webp',
      breite: 1216,
      hoehe: 810,
      text:
          'Gebäude im Gefängnis Abu Ghuraib im Juni 2004, zwei Monate nach '
          'den Berichten.',
      herkunft: 'US-Streitkräfte, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:A_view_of_the_releasing_fa'
          'cility_located_inside_the_Abu_Ghurayb_prison_%28Abu_Ghraib%29%2C_i'
          'n_the_Al_Anbar_Province_of_Iraq._Coalition_Forces%2C_in_an_effort_'
          'to_expedite_the_process_of_Iraq_-_DPLA_-_a6227b17f46ce4e58037296ba'
          '3618010.jpeg',
    ),
  ),
  Enthuellung(
    id: 'missbrauch',
    jahr: 2010,
    titel: 'Missbrauch in der Kirche',
    filter: ['Deutschland'],
    geheim:
        'In katholischen Einrichtungen wurden Kinder missbraucht. Täter '
        'wurden versetzt, Akten verschwanden, Eltern bat man um '
        'Stillschweigen.',
    wie:
        'Im Januar 2010 schrieb der Leiter des Canisius-Kollegs in Berlin '
        'ehemalige Schüler an. Danach meldeten sich im ganzen Land '
        'Betroffene.',
    folge:
        'Eine Studie im Auftrag der Bischöfe zählte 2018 in den Akten 3.677 '
        'betroffene Kinder und 1.670 beschuldigte Kleriker. Die Forscher '
        'schreiben, dass die wirkliche Zahl höher liegt. 2024 folgte eine '
        'Studie der evangelischen Kirche.',
    dokument: AktenQuelle(
        'Die MHG-Studie mit den Quellen',
        'https://de.wikipedia.org/wiki/MHG-Studie'),
    bild: AktenBild(
      datei: 'zeit/missbrauch.webp',
      breite: 1216,
      hoehe: 814,
      text:
          'Das Canisius-Kolleg in Berlin. Hier machte der Schulleiter die '
          'Fälle 2010 öffentlich.',
      herkunft: 'Quantité, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Canisius_kolleg_berlin_gym'
          'nasium_entrance.jpg',
    ),
  ),
  Enthuellung(
    id: 'wikileaks',
    jahr: 2010,
    titel: 'WikiLeaks',
    filter: ['Staat', 'Geheimdienste'],
    geheim:
        'Ein Video zeigte, wie ein US-Hubschrauber in Bagdad Zivilisten und '
        'zwei Mitarbeiter der Agentur Reuters erschoss. Dazu kamen fast '
        '400.000 Feldberichte aus dem Irak und rund 250.000 Depeschen aus '
        'Botschaften.',
    wie:
        'Die Soldatin Chelsea Manning gab die Dateien an WikiLeaks weiter. '
        'Zeitungen in mehreren Ländern werteten sie aus.',
    folge:
        'Manning wurde zu 35 Jahren verurteilt und nach sieben Jahren '
        'begnadigt. Julian Assange kam 2024 nach einer Einigung mit der '
        'US-Justiz frei.',
    dokument: AktenQuelle(
        'Die Irak-Berichte bei WikiLeaks',
        'https://wikileaks.org/irq/'),
    bild: AktenBild(
      datei: 'zeit/wikileaks.webp',
      breite: 1216,
      hoehe: 700,
      text:
          'Ein Künstler fuhr 2011 mit diesem Wagen am Weißen Haus vorbei, um '
          'für WikiLeaks zu werben.',
      herkunft: 'Wikileaks Mobile Information Collection Unit, CC BY 2.0',
      url:
          'https://commons.wikimedia.org/wiki/File:WikiLeaks_Truck_at_the_Whi'
          'tehouse_%285821453806%29.jpg',
    ),
  ),
  Enthuellung(
    id: 'nsu',
    jahr: 2011,
    titel: 'Der NSU und die geschredderten Akten',
    filter: ['Geheimdienste', 'Staat', 'Deutschland'],
    geheim:
        'Eine rechtsextreme Gruppe ermordete zwischen 2000 und 2007 zehn '
        'Menschen. Die Polizei suchte die Täter jahrelang im Umfeld der '
        'Opfer.',
    wie:
        'Am 4. November 2011 flog die Gruppe nach einem Banküberfall auf. '
        'Wenige Tage später ließ ein Referatsleiter im Bundesamt für '
        'Verfassungsschutz Akten über V-Leute vernichten.',
    folge:
        'Der Präsident des Amtes trat zurück. Der Bundestag sprach 2013 von '
        'einem schweren Versagen der Behörden und schlug fast fünfzig '
        'Änderungen vor.',
    dokument: AktenQuelle(
        'Bericht des Bundestags, Drucksache 17/14600',
        'https://dserver.bundestag.de/btd/17/146/1714600.pdf'),
    bild: AktenBild(
      datei: 'zeit/nsu.webp',
      breite: 1216,
      hoehe: 810,
      text:
          'Die Keupstraße in Köln. Hier zündete der NSU 2004 eine Bombe mit '
          'Nägeln.',
      herkunft: 'Wolfram.eberius, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:K%C3%B6ln_M%C3%BClheim_-_K'
          'eupstrasse.jpg',
    ),
  ),
  Enthuellung(
    id: 'libor',
    jahr: 2012,
    titel: 'Der gefälschte Zins',
    filter: ['Firmen'],
    geheim:
        'Nach dem Zinssatz Libor richteten sich Verträge über Hunderte '
        'Billionen Dollar. Händler großer Banken sprachen sich ab und '
        'meldeten erfundene Werte.',
    wie:
        'Im Juni 2012 zahlte Barclays als erste Bank 290 Millionen Pfund '
        'Strafe. Die Behörden veröffentlichten die E-Mails der Händler.',
    folge:
        'Weitere Banken folgten, darunter die Deutsche Bank. Seit 2024 wird '
        'der Libor nicht mehr berechnet.',
    dokument: AktenQuelle(
        'Strafbescheid der US-Aufsicht CFTC gegen Barclays',
        'https://www.cftc.gov/PressRoom/PressReleases/6289-12'),
    bild: AktenBild(
      datei: 'zeit/libor.webp',
      breite: 881,
      hoehe: 1216,
      text:
          'Der Sitz der Bank Barclays in London. Sie zahlte 2012 als erste '
          'eine hohe Strafe.',
      herkunft: 'Acabashi, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:1_Churchill_Place_Barclays'
          '_global_headquarters_Canary_Wharf_London_England.jpg',
    ),
  ),
  Enthuellung(
    id: 'snowden',
    jahr: 2013,
    titel: 'Edward Snowden',
    filter: ['Geheimdienste', 'Staat'],
    geheim:
        'Die NSA und ihr britischer Partner sammelten Verbindungsdaten und '
        'Inhalte von Millionen Menschen, auch in Deutschland. Die Chefs der '
        'Dienste hatten das vor dem Kongress bestritten.',
    wie:
        'Der 29-jährige Techniker Edward Snowden übergab in einem Hotel in '
        'Hongkong Tausende Dokumente an Journalisten.',
    folge:
        '2015 schränkte der US-Kongress die Sammlung ein, 2020 erklärte ein '
        'Berufungsgericht das Telefonprogramm für rechtswidrig. Der '
        'Bundestag setzte einen Untersuchungsausschuss ein. Snowden lebt in '
        'Russland.',
    dokument: AktenQuelle(
        'Bericht des Bundestags, Drucksache 18/12850',
        'https://dserver.bundestag.de/btd/18/128/1812850.pdf'),
    bild: AktenBild(
      datei: 'zeit/snowden.webp',
      breite: 1216,
      hoehe: 912,
      text:
          'Protest vor dem Reichstag im November 2013, während der Bundestag '
          'über die Überwachung spricht.',
      herkunft: 'Aktionsbündnis Freiheit statt Angst, CC BY 2.0',
      url:
          'https://commons.wikimedia.org/wiki/File:201311PrismBundestag56.jpg',
    ),
    verweise: [
      Verweis('Artikel: Das Programm Prism', 'artikel', 'mat_045'),
      Verweis(
          'Akte: Der NSA-Ausschuss',
          'akte',
          'deutschland/deutschland_nsa_ausschuss'),
    ],
  ),
  Enthuellung(
    id: 'luxleaks',
    jahr: 2014,
    titel: 'LuxLeaks',
    filter: ['Firmen', 'Staat'],
    geheim:
        'Hunderte internationale Konzerne hatten mit dem Finanzamt in '
        'Luxemburg Absprachen getroffen und zahlten auf Gewinne zum Teil '
        'weniger als ein Prozent Steuern. Das war nach luxemburgischem Recht '
        'erlaubt.',
    wie:
        'Zwei Mitarbeiter einer Beratungsfirma kopierten die Schreiben. Im '
        'November 2014 veröffentlichten Journalisten aus 26 Ländern rund '
        '28.000 Seiten.',
    folge:
        'Seit 2017 müssen sich die Staaten der EU solche Absprachen '
        'gegenseitig melden. Der Europäische Gerichtshof für Menschenrechte '
        'gab 2023 einem der beiden Hinweisgeber recht.',
    dokument: AktenQuelle(
        'Alle Dokumente beim Netzwerk ICIJ',
        'https://www.icij.org/investigations/luxembourg-leaks/'),
    bild: AktenBild(
      datei: 'zeit/luxleaks.webp',
      breite: 330,
      hoehe: 214,
      text:
          'Blick auf Luxemburg, oben die Hochhäuser im Viertel Kirchberg.',
      herkunft: 'Pudelek (Marcin Szala), CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Luxembourg_City_-_view_to_'
          'Kirchberg.jpg',
    ),
  ),
  Enthuellung(
    id: 'diesel',
    jahr: 2015,
    titel: 'Der Dieselskandal',
    filter: ['Firmen', 'Deutschland'],
    geheim:
        'Volkswagen hatte in rund elf Millionen Autos eine Software '
        'eingebaut, die den Prüfstand erkennt. Nur dort arbeitete die '
        'Abgasreinigung richtig. Auf der Straße kam ein Vielfaches der '
        'Stickoxide heraus.',
    wie:
        'Eine kleine Forschergruppe in West Virginia maß mit einem Gerät im '
        'Kofferraum nach. Am 18. September 2015 machte die amerikanische '
        'Umweltbehörde den Fall öffentlich.',
    folge:
        'Der Konzern zahlte weltweit über 30 Milliarden Euro. Mehrere '
        'frühere Manager wurden verurteilt.',
    dokument: AktenQuelle(
        'Die US-Umweltbehörde zum Fall',
        'https://www.epa.gov/vw/learn-about-volkswagen-violations'),
    bild: AktenBild(
      datei: 'zeit/diesel.webp',
      breite: 330,
      hoehe: 237,
      text:
          'Der Eingang zur Forschung und Entwicklung im Volkswagenwerk in '
          'Wolfsburg, 2011.',
      herkunft: 'Ralf Roletschek, GFDL 1.2',
      url:
          'https://commons.wikimedia.org/wiki/File:2011-07-18-wolfsburg-by-Ra'
          'lfR-05.jpg',
    ),
  ),
  Enthuellung(
    id: 'panamapapers',
    jahr: 2016,
    titel: 'Die Panama Papers',
    filter: ['Firmen', 'Staat'],
    geheim:
        'Eine Kanzlei in Panama hatte über 214.000 Briefkastenfirmen '
        'betreut. Dahinter versteckten sich Politiker, Sportler, Kriminelle '
        'und ganz gewöhnliche Reiche.',
    wie:
        'Ein Unbekannter schrieb der Süddeutschen Zeitung: „Interessiert an '
        'Daten?“ Rund 400 Journalisten aus 80 Ländern lasen ein Jahr lang '
        '11,5 Millionen Dokumente.',
    folge:
        'Der Regierungschef von Island trat zurück. Viele Staaten holten '
        'sich Steuern wieder, und Deutschland führte ein Register der wahren '
        'Eigentümer ein.',
    dokument: AktenQuelle(
        'Die Datenbank zum Selbersuchen',
        'https://offshoreleaks.icij.org/'),
    bild: AktenBild(
      datei: 'zeit/panamapapers.webp',
      breite: 1216,
      hoehe: 684,
      text:
          'Der Sitz der Kanzlei Mossack Fonseca in Panama, April 2016.',
      herkunft: 'Valenciano, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Mossack_Fonseca_HQ.JPG',
    ),
  ),
  Enthuellung(
    id: 'cumex',
    jahr: 2017,
    titel: 'Cum-Ex',
    filter: ['Firmen', 'Staat', 'Deutschland'],
    geheim:
        'Banken, Berater und Händler schoben Aktien rund um den Tag der '
        'Dividende so schnell hin und her, dass das Finanzamt Steuern '
        'erstattete, die nie jemand bezahlt hatte.',
    wie:
        'Eine Beamtin im Bundeszentralamt für Steuern wurde 2011 '
        'misstrauisch und hielt eine Auszahlung an. Der Bundestag legte 2017 '
        'seinen Bericht vor, Zeitungen machten das Ausmaß bekannt.',
    folge:
        'Am 28. Juli 2021 entschied der Bundesgerichtshof: Das war '
        'Steuerhinterziehung und kein Schlupfloch. Viele Verfahren laufen '
        'noch.',
    dokument: AktenQuelle(
        'Bericht des Bundestags, Drucksache 18/12700',
        'https://dserver.bundestag.de/btd/18/127/1812700.pdf'),
    bild: AktenBild(
      datei: 'zeit/cumex.webp',
      breite: 1216,
      hoehe: 675,
      text:
          'Das Landgericht Bonn um 1910. Dort fiel im März 2020 das erste '
          'Strafurteil zu Cum-Ex.',
      herkunft: 'Unbekannt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Bonn_Wilhelmstra%C3%9Fe_La'
          'ndgericht_Amtsgericht_1910.jpg',
    ),
  ),
  Enthuellung(
    id: 'cambridge',
    jahr: 2018,
    titel: 'Cambridge Analytica',
    filter: ['Firmen'],
    geheim:
        'Über ein harmloses Persönlichkeitsquiz gelangten die Daten von bis '
        'zu 87 Millionen Facebook-Nutzern an eine Firma, die damit '
        'Wahlwerbung machte.',
    wie:
        'Ein früherer Mitarbeiter ging im März 2018 an die Presse.',
    folge:
        'Die Firma meldete Insolvenz an. Facebook zahlte in den USA fünf '
        'Milliarden Dollar Strafe. Wie stark die Werbung wirklich gewirkt '
        'hat, ist unter Forschern umstritten.',
    dokument: AktenQuelle(
        'Die Strafe, US-Justizministerium',
        'https://www.justice.gov/archives/opa/pr/facebook-agrees-pay-5-billio'
        'n-and-implement-robust-new-protections-user-information'),
    bild: AktenBild(
      datei: 'zeit/cambridge.webp',
      breite: 684,
      hoehe: 1216,
      text:
          'Christopher Wylie spricht im März 2018 in London. Er hatte den '
          'Fall ins Rollen gebracht.',
      herkunft: 'Jwslubbock, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Cambridge_Analytica_protes'
          't_Parliament_Square5.jpg',
    ),
  ),
  Enthuellung(
    id: 'afghanistan',
    jahr: 2019,
    titel: 'Die Afghanistan-Papiere',
    filter: ['Staat'],
    geheim:
        'Öffentlich sprachen Generäle und Minister 18 Jahre lang von '
        'Fortschritten. In vertraulichen Gesprächen sagten sie, dass niemand '
        'wisse, was man dort eigentlich wolle.',
    wie:
        'Die Washington Post klagte drei Jahre lang, bis die '
        'Aufsichtsbehörde über 2.000 Seiten Gesprächsnotizen herausgeben '
        'musste.',
    folge:
        'Im August 2021 zogen die letzten Soldaten ab.',
    dokument: AktenQuelle(
        'Die Dokumente, Washington Post',
        'https://www.washingtonpost.com/graphics/2019/investigations/afghanis'
        'tan-papers/documents-database/'),
    bild: AktenBild(
      datei: 'zeit/afghanistan.webp',
      breite: 1216,
      hoehe: 809,
      text:
          'US-Soldaten im Korengal-Tal in Afghanistan, August 2009.',
      herkunft: 'US-Armee, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Flickr_-_The_U.S._Army_-_S'
          'oldiers_on_patrol_in_Korengal_Valley.jpg',
    ),
  ),
  Enthuellung(
    id: 'crypto',
    jahr: 2020,
    titel: 'Die Schweizer Verschlüsselung, die mitlas',
    filter: ['Geheimdienste', 'Firmen', 'Deutschland'],
    geheim:
        'Über hundert Staaten kauften Verschlüsselungsgeräte bei der Crypto '
        'AG in der Schweiz. Niemand ahnte, dass die Firma seit 1970 heimlich '
        'der CIA und dem BND gehörte und viele Geräte leicht zu knacken '
        'waren.',
    wie:
        'Im Februar 2020 werteten das ZDF, die Washington Post und das '
        'Schweizer Fernsehen einen geheimen Bericht aus. Die Aktion hieß '
        'erst „Thesaurus“, dann „Rubikon“.',
    folge:
        'Der BND war 1993 ausgestiegen. Die Aufsicht des Schweizer '
        'Parlaments stellte fest, dass auch der eigene Nachrichtendienst '
        'davon wusste.',
    dokument: AktenQuelle(
        'Das Schweizer Parlament zum Fall Crypto AG',
        'https://www.parlament.ch/press-releases/Pages/mm-gpdel-2020-11-10.as'
        'px'),
    bild: AktenBild(
      datei: 'zeit/crypto.webp',
      breite: 330,
      hoehe: 265,
      text:
          'Eine Chiffriermaschine der Firma Crypto AG, Modell CX-52.',
      herkunft: 'Rama, CC BY-SA 2.0 FR',
      url:
          'https://commons.wikimedia.org/wiki/File:Hagelin_CX-52-IMG_0568-whi'
          'te.jpg',
    ),
  ),
  Enthuellung(
    id: 'wirecard',
    jahr: 2020,
    titel: 'Wirecard',
    filter: ['Firmen', 'Staat', 'Deutschland'],
    geheim:
        'Ein Unternehmen aus dem DAX meldete Gewinne und 1,9 Milliarden Euro '
        'auf Konten in Asien. Das Geld gab es nicht.',
    wie:
        'Die Financial Times berichtete seit 2015 von Ungereimtheiten. Die '
        'Finanzaufsicht zeigte zuerst die Journalisten an. Im Juni 2020 fand '
        'auch der Wirtschaftsprüfer die Konten nicht.',
    folge:
        'Die Firma meldete am 25. Juni 2020 Insolvenz an. Der Bundestag warf '
        'den Aufsichtsbehörden schweres Versagen vor. Die Strafverfahren '
        'sind noch nicht abgeschlossen.',
    dokument: AktenQuelle(
        'Bericht des Bundestags, Drucksache 19/30900',
        'https://dserver.bundestag.de/btd/19/309/1930900.pdf'),
    bild: AktenBild(
      datei: 'zeit/wirecard.webp',
      breite: 1216,
      hoehe: 810,
      text:
          'Die Zentrale von Wirecard in Aschheim bei München, Februar 2019.',
      herkunft: 'Kaethe17, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Wirecard-aschheim-2019.jpg',
    ),
  ),
  Enthuellung(
    id: 'pegasus',
    jahr: 2021,
    titel: 'Pegasus, der Spion im Handy',
    filter: ['Geheimdienste', 'Firmen'],
    geheim:
        'Die Software einer israelischen Firma kann ein Telefon unbemerkt '
        'übernehmen. Verkauft wurde sie nur an Staaten, angeblich gegen '
        'Terror. Überwacht wurden auch Reporter, Anwälte und Politiker.',
    wie:
        'Amnesty International und ein Netz von Redaktionen prüften im Juli '
        '2021 Telefone und wiesen die Spuren nach.',
    folge:
        'Das Europäische Parlament untersuchte den Einsatz in mehreren '
        'Mitgliedstaaten und verlangte 2023 strengere Regeln.',
    dokument: AktenQuelle(
        'Empfehlung des Europäischen Parlaments vom 15. Juni 2023',
        'https://www.europarl.europa.eu/doceo/document/TA-9-2023-0244_DE.html'),
    bild: AktenBild(
      datei: 'zeit/pegasus.webp',
      breite: 1216,
      hoehe: 832,
      text:
          'Ein Handy in der Nacht. Wer überwacht wird, merkt davon nichts.',
      herkunft: 'Nachgestellt mit KI, kein freies Original',
      url:
          '',
    ),
  ),
  Enthuellung(
    id: 'blut',
    jahr: 2024,
    titel: 'Das verseuchte Blut',
    filter: ['Medizin', 'Staat'],
    geheim:
        'In Großbritannien bekamen seit den siebziger Jahren mehr als 30.000 '
        'Menschen Blut oder Blutmittel, die mit HIV oder Hepatitis C '
        'verseucht waren. Rund 3.000 starben. Ärzte und Minister kannten das '
        'Risiko und schwiegen.',
    wie:
        'Betroffene kämpften Jahrzehnte um eine Untersuchung. Am 20. Mai '
        '2024 lag der Bericht vor.',
    folge:
        'Der Regierungschef bat im Parlament um Verzeihung. Der Staat zahlt '
        'Entschädigungen in Milliardenhöhe.',
    dokument: AktenQuelle(
        'Der Bericht der Untersuchung',
        'https://www.infectedbloodinquiry.org.uk/reports/inquiry-report'),
    bild: AktenBild(
      datei: 'zeit/blut.webp',
      breite: 500,
      hoehe: 498,
      text:
          'Das Gerinnungsmittel Faktor VIII, wie es Bluter brauchen. Das '
          'Foto zeigt ein heutiges, sicheres Mittel.',
      herkunft: 'JJEv810, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Bottles_of_factor_viii_hae'
          'mophilia_treatment.jpg',
    ),
  ),
  Enthuellung(
    id: 'post',
    jahr: 2024,
    titel: 'Das falsche Kassenprogramm der Post',
    filter: ['Firmen', 'Staat'],
    geheim:
        'In Großbritannien wurden rund 900 Filialleiter der Post wegen '
        'Diebstahls verurteilt. In Wirklichkeit rechnete das Programm '
        'Horizon falsch. Die Post wusste von Fehlern und klagte weiter an.',
    wie:
        'Der Filialleiter Alan Bates sammelte zwanzig Jahre lang Beweise. '
        'Eine Fernsehserie machte den Fall im Januar 2024 allgemein bekannt.',
    folge:
        'Im Mai 2024 hob das Parlament die Urteile per Gesetz auf.',
    dokument: AktenQuelle(
        'Das Gesetz von 2024',
        'https://www.legislation.gov.uk/ukpga/2024/14'),
    bild: AktenBild(
      datei: 'zeit/post.webp',
      breite: 1216,
      hoehe: 810,
      text:
          'Eine rollende Filiale der britischen Post in Newlyn, 2025.',
      herkunft: 'Tom Page, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Post_Office_Mobile_branch_'
          'Newlyn_2025-08-19.jpg',
    ),
  ),
  Enthuellung(
    id: 'rki',
    jahr: 2024,
    titel: 'Die Protokolle des RKI',
    filter: ['Staat', 'Medizin', 'Deutschland'],
    geheim:
        'Das Robert Koch-Institut beriet in der Corona-Zeit in einem '
        'Krisenstab. Die Protokolle waren unter Verschluss oder geschwärzt.',
    wie:
        'Ein Online-Magazin klagte auf Herausgabe. Im März 2024 wurden die '
        'ersten Seiten bekannt. Im Juli 2024 veröffentlichte eine '
        'Journalistin den ganzen Satz ohne Schwärzungen.',
    folge:
        'Seitdem wird gestritten, wie frei die Fachleute entscheiden '
        'konnten. Am 30. Mai 2024 hatte das Institut selbst eine fast '
        'ungeschwärzte Fassung ins Netz gestellt.',
    dokument: AktenQuelle(
        'Antwort der Bundesregierung, Drucksache 20/12181',
        'https://dserver.bundestag.de/btd/20/121/2012181.pdf'),
    bild: AktenBild(
      datei: 'zeit/rki.webp',
      breite: 912,
      hoehe: 1216,
      text:
          'Ein Fernsehteam wartet im April 2020 vor dem Robert Koch-Institut '
          'in Berlin.',
      herkunft: 'Fridolin freudenfett, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Wedding_Robert_Koch-Instit'
          'ut_April_2020-005.jpg',
    ),
    verweise: [
      Verweis(
          'Akte: Die RKI-Protokolle',
          'akte',
          'akten_schrank/akten_schrank_rki'),
    ],
  ),
];
