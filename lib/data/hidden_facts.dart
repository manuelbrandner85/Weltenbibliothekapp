// "Schon gewusst?": short true stories with an original picture and source.

import 'akten/akten_modell.dart';
import 'erklaert/erklaert_modell.dart';

class Fakt {
  const Fakt({
    required this.id,
    required this.titel,
    required this.kategorie,
    required this.text,
    required this.quelle,
    this.bild,
    this.verweise = const [],
  });

  /// Stored for read and starred facts. The first twelve keep their old
  /// title as id, so nothing that was starred gets lost.
  final String id;
  final String titel;
  final String kategorie;
  final String text;
  final AktenQuelle quelle;
  final AktenBild? bild;
  final List<Verweis> verweise;
}

const fakten = <Fakt>[
  Fakt(
    id: '🏛️ Operation Ajax (1953)',
    titel: 'Ein Umsturz mit dem Decknamen Ajax',
    kategorie: 'Geheimdienste',
    text:
        '1953 halfen der amerikanische und der britische Geheimdienst, den '
        'gewählten Regierungschef des Iran zu stürzen. Mohammad Mossadegh '
        'hatte das Öl verstaatlicht. Die CIA räumte ihre Rolle erst 2013 '
        'offiziell ein.',
    quelle: AktenQuelle(
        'National Security Archive',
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
  Fakt(
    id: '🧠 MK-Ultra (1953-1973)',
    titel: 'Das Programm MK-Ultra',
    kategorie: 'Geheimdienste',
    text:
        'Zwanzig Jahre lang ließ die CIA erproben, ob man Menschen mit '
        'Drogen und Verhören lenken kann. Viele wussten nichts davon. 1973 '
        'befahl der Direktor, die Akten zu vernichten. Rund 20.000 Blätter '
        'lagen im falschen Lager und blieben erhalten.',
    quelle: AktenQuelle(
        'Anhörung im US-Senat 1977',
        'https://www.intelligence.senate.gov/sites/default/files/hearings/95m'
        'kultra.pdf'),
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
  Fakt(
    id: '📡 Operation Mockingbird',
    titel: 'Die CIA und die Journalisten',
    kategorie: 'Medien',
    text:
        'Ein Ausschuss des US-Senats stellte 1976 fest, dass die CIA mit '
        'einigen Hundert ausländischen Journalisten und rund fünfzig '
        'amerikanischen Medienleuten Verbindungen hatte. Der Name '
        'Mockingbird steht in den Akten für eine Abhöraktion gegen zwei '
        'Reporter im Jahr 1963.',
    quelle: AktenQuelle(
        'Bericht des Church-Ausschusses',
        'https://www.intelligence.senate.gov/resources/intelligence-related-c'
        'ommissions'),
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
    verweise: [
      Verweis(
          'Wie die Presse gelenkt wurde',
          'akte',
          'massenlenkung/massenlenkung_presse'),
    ],
  ),
  Fakt(
    id: '🚀 Operation Paperclip (1945)',
    titel: 'Aus Peenemünde zum Mond',
    kategorie: 'Geschichte',
    text:
        'Nach dem Krieg holten die USA rund 1.600 deutsche Fachleute ins '
        'Land, auch frühere Mitglieder der NSDAP. Wernher von Braun hatte '
        'die V2 gebaut, bei deren Fertigung Tausende Häftlinge starben. '
        'Später leitete er den Bau der Mondrakete.',
    quelle: AktenQuelle(
        'Operation Paperclip mit Quellen',
        'https://en.wikipedia.org/wiki/Operation_Paperclip'),
    bild: AktenBild(
      datei: 'fakten/paperclip.webp',
      breite: 960,
      hoehe: 278,
      text:
          'Die deutschen Raketenforscher in Fort Bliss, 1946. Wernher von '
          'Braun steht vorn, der Siebte von rechts.',
      herkunft: 'US-Armee, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Project_Paperclip_Team_at_'
          'Fort_Bliss_crop.jpg',
    ),
    verweise: [
      Verweis('Artikel: Paperclip', 'artikel', 'mat_019'),
    ],
  ),
  Fakt(
    id: '💰 Panama Papers (2016)',
    titel: '11,5 Millionen Dokumente',
    kategorie: 'Geld',
    text:
        'Ein Unbekannter gab der „Süddeutschen Zeitung“ die Akten einer '
        'Kanzlei in Panama. Fast 400 Journalisten werteten sie ein Jahr lang '
        'heimlich aus. Am selben Abend im April 2016 erschienen die ersten '
        'Berichte überall auf der Welt. In Island trat der Regierungschef '
        'zurück.',
    quelle: AktenQuelle(
        'Die Datenbank des Recherchenetzes ICIJ',
        'https://www.icij.org/investigations/panama-papers/'),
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
  Fakt(
    id: '🔬 Tuskegee-Experiment (1932-1972)',
    titel: 'Vierzig Jahre ohne Behandlung',
    kategorie: 'Medizin',
    text:
        'Der öffentliche Gesundheitsdienst der USA beobachtete 399 schwarze '
        'Männer mit Syphilis und behandelte sie nicht, auch als Penicillin '
        'längst half. Man sagte ihnen, sie hätten „schlechtes Blut“. 1997 '
        'bat Präsident Clinton um Verzeihung.',
    quelle: AktenQuelle(
        'Die Geschichte der Studie, US-Gesundheitsbehörde',
        'https://www.cdc.gov/tuskegee/about/timeline.html'),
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
  Fakt(
    id: '🌍 COINTELPRO (1956-1971)',
    titel: 'Ein Einbruch deckt das FBI auf',
    kategorie: 'Geheimdienste',
    text:
        'Am 8. März 1971 brachen acht Bürger in ein Büro des FBI ein, '
        'während das ganze Land einen Boxkampf hörte. In den gestohlenen '
        'Akten stand, wie das FBI Bürgerrechtler bespitzelte und '
        'gegeneinander aufhetzte. Die Einbrecher wurden nie gefasst.',
    quelle: AktenQuelle(
        'Akten des FBI',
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
  Fakt(
    id: '🛢️ Iran-Contra-Affäre (1985-1987)',
    titel: 'Waffen hin, Geld her',
    kategorie: 'Politik',
    text:
        'Die Regierung Reagan verkaufte heimlich Waffen an den Iran. Einen '
        'Teil des Geldes bekamen Rebellen in Nicaragua, obwohl der Kongress '
        'das verboten hatte. Elf Beteiligte wurden verurteilt, mehrere '
        'später begnadigt.',
    quelle: AktenQuelle(
        'Die Iran-Contra-Affäre, National Security Archive',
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
  Fakt(
    id: '📞 NSA-Überwachung (seit 2001)',
    titel: 'Wer wen anrief',
    kategorie: 'Geheimdienste',
    text:
        '2013 veröffentlichte Edward Snowden einen geheimen '
        'Gerichtsbeschluss. Der Telefonkonzern Verizon musste dem '
        'Geheimdienst NSA täglich melden, wer wann mit wem telefoniert '
        'hatte, auch bei unverdächtigen Amerikanern. 2015 beendete der '
        'Kongress diese Sammlung.',
    quelle: AktenQuelle(
        'Der Aufseher über das Programm, Bericht von 2014',
        'https://en.wikipedia.org/wiki/Privacy_and_Civil_Liberties_Oversight_'
        'Board'),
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
      Verweis(
          'Akte: Der NSA-Ausschuss',
          'akte',
          'deutschland/deutschland_nsa_ausschuss'),
    ],
  ),
  Fakt(
    id: '🎭 Operation Northwoods (1962)',
    titel: 'Ein Plan für vorgetäuschte Anschläge',
    kategorie: 'Militär',
    text:
        'Die Spitze des US-Militärs schlug vor, Anschläge vorzutäuschen und '
        'sie Kuba anzulasten. So sollte das Volk einen Krieg wollen. Die '
        'zivile Führung setzte den Plan nicht um. Das Papier wurde 1997 '
        'freigegeben.',
    quelle: AktenQuelle(
        'Das Papier im Original',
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
      Verweis('Artikel: Northwoods', 'artikel', 'mat_002'),
    ],
  ),
  Fakt(
    id: '🔐 PRISM-Programm (2007)',
    titel: 'Neun Firmen auf einer Folie',
    kategorie: 'Technik',
    text:
        'Auf einer geheimen Folie der NSA standen Microsoft, Yahoo, Google, '
        'Facebook, PalTalk, YouTube, Skype, AOL und Apple. Der Dienst konnte '
        'dort Daten ausländischer Nutzer anfordern. Die Firmen sagten, sie '
        'hätten keinen freien Zugriff gewährt.',
    quelle: AktenQuelle(
        'PRISM mit Quellen',
        'https://en.wikipedia.org/wiki/PRISM'),
    bild: AktenBild(
      datei: 'fakten/prism.webp',
      breite: 500,
      hoehe: 375,
      text:
          'Eine Folie der NSA zeigt, wann welche Firma dazukam.',
      herkunft: 'NSA, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Prism_slide_5.jpg',
    ),
    verweise: [
      Verweis('Artikel: Prism', 'artikel', 'mat_045'),
    ],
  ),
  Fakt(
    id: '💣 Tonkin-Zwischenfall (1964)',
    titel: 'Der Angriff, den es nicht gab',
    kategorie: 'Militär',
    text:
        'Am 4. August 1964 meldeten zwei US-Schiffe einen Angriff aus '
        'Nordvietnam. Er fand nach heutiger Kenntnis nicht statt. Drei Tage '
        'später gab der Kongress dem Präsidenten freie Hand für den Krieg. '
        'Die NSA veröffentlichte ihre eigene Untersuchung dazu 2005.',
    quelle: AktenQuelle(
        'National Security Archive',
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
      Verweis('Artikel: Tonkin', 'artikel', 'mat_029'),
    ],
  ),
  Fakt(
    id: 'glomar',
    titel: 'Das Schiff, das keine Manganknollen suchte',
    kategorie: 'Geheimdienste',
    text:
        '1974 hob die CIA im Pazifik Teile eines gesunkenen sowjetischen '
        'U-Boots aus rund 5.000 Metern Tiefe. Zur Tarnung hieß es, der '
        'Milliardär Howard Hughes suche am Meeresboden nach Erz. Seitdem '
        'nennt man den Satz „Das können wir weder bestätigen noch verneinen“ '
        'eine Glomar-Antwort.',
    quelle: AktenQuelle(
        'Das Azorian-Projekt',
        'https://de.wikipedia.org/wiki/Azorian-Projekt'),
    bild: AktenBild(
      datei: 'fakten/glomar.webp',
      breite: 960,
      hoehe: 693,
      text:
          'Die Glomar Explorer 1976 im Hafen von Long Beach.',
      herkunft: 'Tequask, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Hughes_Glomar_Explorer_At_'
          'Port_of_Long_Beach_A.jpg',
    ),
  ),
  Fakt(
    id: 'mincemeat',
    titel: 'Der Offizier, der nie gelebt hat',
    kategorie: 'Militär',
    text:
        '1943 ließen die Briten vor Spanien einen Toten mit falschen '
        'Papieren antreiben. In der Aktentasche lagen Briefe über eine '
        'Landung in Griechenland. Hitler verlegte Truppen dorthin. Die '
        'Alliierten landeten auf Sizilien.',
    quelle: AktenQuelle(
        'Operation Mincemeat',
        'https://de.wikipedia.org/wiki/Operation_Mincemeat'),
    bild: AktenBild(
      datei: 'fakten/mincemeat.webp',
      breite: 960,
      hoehe: 681,
      text:
          'Der Ausweis des erfundenen Majors William Martin, 1943.',
      herkunft: 'Britischer Geheimdienst, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Major_Martin.jpg',
    ),
  ),
  Fakt(
    id: 'duga',
    titel: 'Der Specht von Tschernobyl',
    kategorie: 'Technik',
    text:
        'Ab 1976 störte ein Klopfen den Kurzwellenfunk auf der ganzen Welt. '
        'Es kam von einer sowjetischen Radaranlage, die Raketenstarts '
        'jenseits des Horizonts erkennen sollte. Die Antennen stehen bis '
        'heute im Wald bei Tschernobyl.',
    quelle: AktenQuelle(
        'Duga-Radar',
        'https://de.wikipedia.org/wiki/Duga-Radar'),
    bild: AktenBild(
      datei: 'fakten/duga.webp',
      breite: 960,
      hoehe: 640,
      text:
          'Die Antennen von Duga ragen bis heute aus dem Wald bei '
          'Tschernobyl.',
      herkunft: 'Ingmar Runge, CC BY 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:DUGA_Radar_Array_near_Cher'
          'nobyl%2C_Ukraine_2014.jpg',
    ),
  ),
  Fakt(
    id: 'siegel',
    titel: 'Das Geschenk mit dem Ohr',
    kategorie: 'Geheimdienste',
    text:
        '1945 schenkten sowjetische Kinder dem US-Botschafter in Moskau ein '
        'geschnitztes Wappen. Es hing sieben Jahre in seinem Arbeitszimmer. '
        'Darin steckte eine Wanze ohne Batterie und Kabel, die nur '
        'arbeitete, wenn man sie von außen mit Funkwellen anstrahlte. Gebaut '
        'hatte sie Leon Theremin.',
    quelle: AktenQuelle(
        'The Thing',
        'https://en.wikipedia.org/wiki/The_Thing_(listening_device)'),
    bild: AktenBild(
      datei: 'fakten/siegel.webp',
      breite: 960,
      hoehe: 720,
      text:
          'Ein Nachbau des geschnitzten Wappens. Im Holz steckte das '
          'Mikrofon.',
      herkunft: 'Boevaya mashina, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:The_Thing_Great_seal.jpg',
    ),
  ),
  Fakt(
    id: 'tunnel',
    titel: 'Ein Tunnel, den der Gegner kannte',
    kategorie: 'Geheimdienste',
    text:
        'Amerikaner und Briten gruben 1955 in Berlin einen fast 450 Meter '
        'langen Tunnel nach Osten und zapften sowjetische Telefonleitungen '
        'an. Der KGB wusste durch einen britischen Doppelagenten von Anfang '
        'an davon. Er ließ die Leitungen trotzdem weiterlaufen, um den '
        'Agenten nicht zu verraten.',
    quelle: AktenQuelle(
        'Operation Gold',
        'https://de.wikipedia.org/wiki/Operation_Gold'),
    bild: AktenBild(
      datei: 'fakten/tunnel.webp',
      breite: 500,
      hoehe: 692,
      text:
          '24. April 1956: Ein sowjetischer Offizier im Tunnel von '
          'Altglienicke.',
      herkunft: 'Bundesarchiv, Bild 183-37695-0003, Peter Heinz Junge, CC BY-SA '
          '3.0 DE',
      url:
          'https://commons.wikimedia.org/wiki/File:Bundesarchiv_Bild_183-3769'
          '5-0003%2C_Altglienicke%2C_Sowjetischer_Offizier_in_Spionagetunnel.'
          'jpg',
    ),
  ),
  Fakt(
    id: 'tuerke',
    titel: 'Die Schachmaschine mit dem Menschen darin',
    kategorie: 'Technik',
    text:
        '1769 baute Wolfgang von Kempelen eine Figur, die jeden im Schach '
        'schlug. Auch Napoleon verlor gegen sie. Man öffnete vor jedem Spiel '
        'die Türen und zeigte Zahnräder. Der Spieler saß auf einem Schlitten '
        'im Kasten und rutschte zur Seite.',
    quelle: AktenQuelle(
        'Schachtürke',
        'https://de.wikipedia.org/wiki/Schacht%C3%BCrke'),
    bild: AktenBild(
      datei: 'fakten/tuerke.webp',
      breite: 960,
      hoehe: 875,
      text:
          'So stellte sich Joseph Racknitz 1789 vor, wo der Spieler saß.',
      herkunft: 'Joseph Racknitz, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Racknitz_-_The_Turk_3.jpg',
    ),
  ),
  Fakt(
    id: 'piltdown',
    titel: 'Der gefälschte Urmensch',
    kategorie: 'Wissenschaft',
    text:
        '1912 stellten Forscher in London den „ersten Engländer“ vor. Der '
        'Schädel gehörte einem Menschen, der Kiefer einem Orang-Utan. Die '
        'Zähne waren abgefeilt. Erst 1953 flog die Fälschung auf.',
    quelle: AktenQuelle(
        'Piltdown-Mensch',
        'https://de.wikipedia.org/wiki/Piltdown-Mensch'),
    bild: AktenBild(
      datei: 'fakten/piltdown.webp',
      breite: 811,
      hoehe: 960,
      text:
          'Der zusammengesetzte Schädel von Piltdown, 1921.',
      herkunft: 'James Howard McGregor, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Piltdown_Man_-_McGregor_re'
          'construction.jpg',
    ),
  ),
  Fakt(
    id: 'luegensteine',
    titel: 'Die Lügensteine von Würzburg',
    kategorie: 'Wissenschaft',
    text:
        '1725 fand der Professor Johann Beringer Steine mit Spinnen, Sternen '
        'und hebräischen Buchstaben. Er schrieb ein Buch darüber. Zwei '
        'Kollegen hatten sie schnitzen und vergraben lassen, um ihn zu '
        'blamieren.',
    quelle: AktenQuelle(
        'Würzburger Lügensteine',
        'https://de.wikipedia.org/wiki/W%C3%BCrzburger_L%C3%BCgensteine'),
    bild: AktenBild(
      datei: 'fakten/luegensteine.webp',
      breite: 500,
      hoehe: 327,
      text:
          'Drei der gefälschten Versteinerungen im Museum Senckenberg.',
      herkunft: 'MBq, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Luegensteine_Senckenberg.j'
          'pg',
    ),
  ),
  Fakt(
    id: 'antikythera',
    titel: 'Ein Rechner aus der Antike',
    kategorie: 'Wissenschaft',
    text:
        '1901 holten Taucher vor einer griechischen Insel einen Klumpen '
        'Bronze aus einem Wrack. Darin stecken mindestens 30 Zahnräder. Das '
        'Gerät ist rund 2.000 Jahre alt und zeigte Sonne, Mond und '
        'Finsternisse an. Vergleichbare Technik kennt man erst wieder aus '
        'dem Mittelalter.',
    quelle: AktenQuelle(
        'Mechanismus von Antikythera',
        'https://de.wikipedia.org/wiki/Mechanismus_von_Antikythera'),
    bild: AktenBild(
      datei: 'fakten/antikythera.webp',
      breite: 960,
      hoehe: 856,
      text:
          'Das größte Bruchstück des Rechners liegt in Athen im Museum.',
      herkunft: 'Marsyas, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:NAMA_Machine_d%27Anticyth%'
          'C3%A8re_1.jpg',
    ),
  ),
  Fakt(
    id: 'phaistos',
    titel: 'Der Diskos von Phaistos',
    kategorie: 'Rätsel',
    text:
        'Auf einer Tonscheibe aus Kreta sind 241 Zeichen mit Stempeln '
        'eingedrückt, Jahrtausende vor Gutenberg. Was dort steht, konnte bis '
        'heute niemand lesen. Es gibt nur dieses eine Stück.',
    quelle: AktenQuelle(
        'Diskos von Phaistos',
        'https://de.wikipedia.org/wiki/Diskos_von_Phaistos'),
    bild: AktenBild(
      datei: 'fakten/phaistos.webp',
      breite: 330,
      hoehe: 246,
      text:
          'Die Vorderseite der Scheibe im Museum von Heraklion.',
      herkunft: 'C messier, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:%CE%94%CE%AF%CF%83%CE%BA%C'
          'E%BF%CF%82_%CF%84%CE%B7%CF%82_%CE%A6%CE%B1%CE%B9%CF%83%CF%84%CE%BF'
          '%CF%8D_%CF%80%CE%BB%CE%B5%CF%85%CF%81%CE%AC_%CE%91_6380.JPG',
    ),
  ),
  Fakt(
    id: 'voynich',
    titel: 'Das Buch, das keiner lesen kann',
    kategorie: 'Rätsel',
    text:
        'Rund 200 Seiten voller unbekannter Pflanzen, Sternkreise und einer '
        'Schrift, die nirgends sonst vorkommt. Das Pergament stammt aus dem '
        'frühen 15. Jahrhundert. Auch Entschlüssler aus den Weltkriegen '
        'scheiterten daran. Du kannst jede Seite online ansehen.',
    quelle: AktenQuelle(
        'Das Buch in der Bibliothek der Universität Yale',
        'https://collections.library.yale.edu/catalog/2002046'),
    bild: AktenBild(
      datei: 'fakten/voynich.webp',
      breite: 714,
      hoehe: 960,
      text:
          'Eine Seite aus dem Voynich-Manuskript.',
      herkunft: 'Beinecke Library, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Voynich_Manuscript_%2832%2'
          '9.jpg',
    ),
  ),
  Fakt(
    id: 'carrington',
    titel: 'Als die Telegrafen ohne Strom liefen',
    kategorie: 'Natur',
    text:
        'Am 1. September 1859 sah Richard Carrington auf der Sonne einen '
        'Lichtblitz und zeichnete ihn. Am nächsten Tag leuchteten '
        'Polarlichter bis nach Rom und Havanna. Telegrafen sprühten Funken, '
        'manche sendeten ohne Batterie. Heute wären Satelliten und '
        'Stromnetze in Gefahr.',
    quelle: AktenQuelle(
        'Carrington-Ereignis',
        'https://de.wikipedia.org/wiki/Carrington-Ereignis'),
    bild: AktenBild(
      datei: 'fakten/carrington.webp',
      breite: 960,
      hoehe: 623,
      text:
          'Richard Carrington zeichnete am 1. September 1859 die '
          'Sonnenflecken, über denen er den Blitz sah.',
      herkunft: 'Richard Carrington, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Carrington_Richard_drawing'
          '_of_1859_sunspots.jpeg',
    ),
  ),
  Fakt(
    id: 'mond',
    titel: 'Fledermausmenschen auf dem Mond',
    kategorie: 'Medien',
    text:
        '1835 schrieb die New Yorker Zeitung „The Sun“, ein Astronom habe '
        'auf dem Mond Einhörner und geflügelte Menschen gesehen. Viele Leser '
        'glaubten es. Die Zeitung nahm die Geschichte nie zurück.',
    quelle: AktenQuelle(
        'Great Moon Hoax',
        'https://de.wikipedia.org/wiki/Great_Moon_Hoax'),
    bild: AktenBild(
      datei: 'fakten/mond.webp',
      breite: 960,
      hoehe: 683,
      text:
          'Ein Bild zur Zeitungsente der New York Sun von 1835.',
      herkunft: 'Unbekannt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Great-Moon-Hoax-1835-New-Y'
          'ork-Sun-lithograph-298px.jpg',
    ),
  ),
  Fakt(
    id: 'norton',
    titel: 'Der Kaiser von Amerika',
    kategorie: 'Geschichte',
    text:
        '1859 erklärte sich der verarmte Händler Joshua Norton in San '
        'Francisco zum Kaiser der Vereinigten Staaten. Gasthäuser ließen ihn '
        'umsonst essen, Läden nahmen sein selbst gedrucktes Geld. Zu seiner '
        'Beerdigung 1880 kamen Tausende.',
    quelle: AktenQuelle(
        'Joshua Norton',
        'https://de.wikipedia.org/wiki/Joshua_Norton'),
    bild: AktenBild(
      datei: 'fakten/norton.webp',
      breite: 500,
      hoehe: 758,
      text:
          'Joshua Norton in seiner Uniform.',
      herkunft: 'Bradley und Rulofson, um 1875, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Emperor_Joshua_A._Norton_I'
          '.jpg',
    ),
  ),
  Fakt(
    id: 'tulpe',
    titel: 'Eine Zwiebel zum Preis eines Hauses',
    kategorie: 'Geld',
    text:
        'In den Niederlanden wurden 1637 Tulpenzwiebeln für Summen '
        'gehandelt, für die man ein Haus bekam. Im Februar blieb bei einer '
        'Versteigerung plötzlich jeder Käufer aus. Historiker halten den '
        'Schaden für kleiner, als spätere Erzähler behaupteten.',
    quelle: AktenQuelle(
        'Tulpenmanie',
        'https://de.wikipedia.org/wiki/Tulpenmanie'),
    bild: AktenBild(
      datei: 'fakten/tulpe.webp',
      breite: 500,
      hoehe: 953,
      text:
          'Die Semper Augustus war die teuerste Tulpe ihrer Zeit.',
      herkunft: 'Unbekannt, 17. Jahrhundert, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:%22Semper_Augustus%22_%28b'
          'reaking_tulip%2C_diseased_by_Potyvirus%29.jpg',
    ),
    verweise: [
      Verweis('Geld einfach verstehen', 'erklaert', 'geld'),
    ],
  ),
  Fakt(
    id: 'emu',
    titel: 'Maschinengewehre gegen Laufvögel',
    kategorie: 'Militär',
    text:
        '1932 schickte Australien Soldaten gegen rund 20.000 Emus, die die '
        'Weizenfelder leer fraßen. Die Vögel teilten sich in kleine Gruppen '
        'und liefen davon. Nach wenigen Wochen brach das Militär den Einsatz '
        'ab.',
    quelle: AktenQuelle(
        'Emu-Krieg',
        'https://de.wikipedia.org/wiki/Emu-Krieg'),
    bild: AktenBild(
      datei: 'fakten/emu.webp',
      breite: 500,
      hoehe: 290,
      text:
          'Soldaten ruhen sich 1932 während des Einsatzes aus.',
      herkunft: 'Unbekannt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Australian_soldiers_restin'
          'g_during_Emu_War.jpg',
    ),
  ),
  Fakt(
    id: 'taube',
    titel: 'Luftbilder von der Brieftaube',
    kategorie: 'Technik',
    text:
        'Der Apotheker Julius Neubronner aus Kronberg im Taunus schnallte '
        '1907 seinen Tauben kleine Kameras um. Sie lösten von allein aus. '
        'Auf manchen Bildern sieht man die Flügelspitzen.',
    quelle: AktenQuelle(
        'Brieftaubenfotografie',
        'https://de.wikipedia.org/wiki/Brieftaubenfotografie'),
    bild: AktenBild(
      datei: 'fakten/taube.webp',
      breite: 500,
      hoehe: 471,
      text:
          'Julius Neubronner mit Taube und Kamera, 1914.',
      herkunft: 'Agence Rol, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Julius_Neubronner_with_pig'
          'eon_and_camera_1914_cropped.jpg',
    ),
  ),
  Fakt(
    id: 'skinner',
    titel: 'Tauben sollten Bomben lenken',
    kategorie: 'Militär',
    text:
        'Im Zweiten Weltkrieg brachte der Psychologe B. F. Skinner Tauben '
        'bei, auf das Bild eines Schiffes zu picken. In der Spitze einer '
        'Bombe sollten sie das Ziel halten. Die Versuche gelangen, aber das '
        'Militär nahm die Idee nicht ernst.',
    quelle: AktenQuelle(
        'Project Pigeon',
        'https://en.wikipedia.org/wiki/Project_Pigeon'),
    bild: AktenBild(
      datei: 'fakten/skinner.webp',
      breite: 1216,
      hoehe: 832,
      text:
          'Eine Taube in der Spitze einer Versuchsbombe.',
      herkunft: 'Nachgestellt mit KI, kein freies Original',
      url:
          '',
    ),
  ),
  Fakt(
    id: 'enigma',
    titel: 'Das Geheimnis, das dreißig Jahre hielt',
    kategorie: 'Geheimdienste',
    text:
        'Polnische Mathematiker knackten die deutsche Enigma schon Ende '
        '1932. Später lasen Tausende in Bletchley Park die Funksprüche mit. '
        'Nach dem Krieg mussten alle schweigen. Erst 1974 erfuhr die '
        'Öffentlichkeit davon.',
    quelle: AktenQuelle(
        'Enigma',
        'https://de.wikipedia.org/wiki/Enigma_(Maschine)'),
    bild: AktenBild(
      datei: 'fakten/enigma.webp',
      breite: 699,
      hoehe: 960,
      text:
          'Eine Enigma aus dem erbeuteten U-Boot U 505.',
      herkunft: 'Daderot, CC0',
      url:
          'https://commons.wikimedia.org/wiki/File:M4_Enigma_machine%2C_2_of_'
          '2%2C_U-505_-_Museum_of_Science_and_Industry_%28Chicago%29_-_DSC067'
          '69.JPG',
    ),
  ),
  Fakt(
    id: 'geister',
    titel: 'Eine Armee aus Luft',
    kategorie: 'Militär',
    text:
        '1.100 Künstler, Tontechniker und Funker zogen 1944 mit aufblasbaren '
        'Panzern und riesigen Lautsprechern durch Europa. Sie täuschten '
        'ganze Divisionen vor. Bis in die neunziger Jahre blieb das geheim. '
        '2024 bekamen die letzten Überlebenden die Goldmedaille des '
        'Kongresses.',
    quelle: AktenQuelle(
        'Ghost Army',
        'https://en.wikipedia.org/wiki/Ghost_Army'),
    bild: AktenBild(
      datei: 'fakten/geister.webp',
      breite: 960,
      hoehe: 720,
      text:
          'Die Goldmedaille für die Geisterarmee zeigt ihre Ballonpanzer und '
          'Lautsprecher.',
      herkunft: 'Bedelstein, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Ghost_Army_Medal.jpg',
    ),
  ),
  Fakt(
    id: 'melasse',
    titel: 'Die Flut aus Zuckersirup',
    kategorie: 'Geschichte',
    text:
        'Am 15. Januar 1919 platzte in Boston ein Tank. Fast neun Millionen '
        'Liter Melasse schossen mit über 50 Kilometern pro Stunde durch die '
        'Straßen. 21 Menschen starben. Die Firma gab Anarchisten die Schuld, '
        'das Gericht glaubte ihr nicht.',
    quelle: AktenQuelle(
        'Melassekatastrophe von Boston',
        'https://de.wikipedia.org/wiki/Melassekatastrophe_von_Boston'),
    bild: AktenBild(
      datei: 'fakten/melasse.webp',
      breite: 960,
      hoehe: 764,
      text:
          'Boston im Januar 1919 nach der Flut.',
      herkunft: 'Boston Public Library, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:BostonMolassesDisaster.jpg',
    ),
  ),
  Fakt(
    id: 'wow',
    titel: '72 Sekunden aus dem All',
    kategorie: 'Rätsel',
    text:
        'Am 15. August 1977 empfing ein Radioteleskop in Ohio ein starkes '
        'Signal. Der Astronom Jerry Ehman kreiste es auf dem Ausdruck ein '
        'und schrieb „Wow!“ daneben. Es kam nie wieder. Eine sichere '
        'Erklärung gibt es nicht.',
    quelle: AktenQuelle(
        'Wow-Signal',
        'https://de.wikipedia.org/wiki/Wow!-Signal'),
    bild: AktenBild(
      datei: 'fakten/wow.webp',
      breite: 960,
      hoehe: 542,
      text:
          'Der Ausdruck von 1977 mit der Randnotiz „Wow!“.',
      herkunft: 'Big Ear Radio Observatory und NAAPO, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Wow_signal.jpg',
    ),
  ),
  Fakt(
    id: 'zar',
    titel: 'Die größte Explosion der Menschen',
    kategorie: 'Militär',
    text:
        'Am 30. Oktober 1961 zündete die Sowjetunion eine Bombe mit rund 50 '
        'Megatonnen. Das war mehr als das Dreitausendfache von Hiroshima. '
        'Noch in hundert Kilometern Entfernung hätte man Verbrennungen '
        'erlitten. Geplant war sie doppelt so stark.',
    quelle: AktenQuelle(
        'Zar-Bombe',
        'https://de.wikipedia.org/wiki/AN602'),
    bild: AktenBild(
      datei: 'fakten/zar.webp',
      breite: 960,
      hoehe: 777,
      text:
          'Der Feuerball vom 30. Oktober 1961.',
      herkunft: 'Ministerium für mittleren Maschinenbau der UdSSR, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Tsar_Bomba_fireball_1961.j'
          'pg',
    ),
  ),
  Fakt(
    id: 'petrow',
    titel: 'Der Mann, der nicht anrief',
    kategorie: 'Militär',
    text:
        'In der Nacht zum 26. September 1983 meldete der sowjetische '
        'Computer anfliegende US-Raketen. Oberstleutnant Stanislaw Petrow '
        'hielt das für einen Fehler und meldete Fehlalarm. Er hatte recht. '
        'Sonnenlicht auf Wolken hatte den Satelliten getäuscht.',
    quelle: AktenQuelle(
        'Stanislaw Petrow',
        'https://de.wikipedia.org/wiki/Stanislaw_Jewgrafowitsch_Petrow'),
    bild: AktenBild(
      datei: 'fakten/petrow.webp',
      breite: 500,
      hoehe: 547,
      text:
          'Stanislaw Petrow im Jahr 2016.',
      herkunft: 'Queery-54, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Stanislaw-jewgrafowitsch-p'
          'etrow-2016.jpg',
    ),
  ),
  Fakt(
    id: 'hela',
    titel: 'Die unsterblichen Zellen der Henrietta Lacks',
    kategorie: 'Medizin',
    text:
        '1951 entnahmen Ärzte in Baltimore einer schwarzen Patientin '
        'Krebszellen, ohne sie zu fragen. Die Zellen teilen sich bis heute '
        'und halfen bei unzähligen Arzneien. Die Familie erfuhr erst in den '
        'siebziger Jahren davon. 2023 einigte sie sich mit einer Firma, die '
        'daran verdiente.',
    quelle: AktenQuelle(
        'Henrietta Lacks',
        'https://de.wikipedia.org/wiki/Henrietta_Lacks'),
    bild: AktenBild(
      datei: 'fakten/hela.webp',
      breite: 761,
      hoehe: 626,
      text:
          'HeLa-Zellen unter dem Elektronenmikroskop.',
      herkunft: 'National Cancer Institute, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Hela_cells_with_adenovirus'
          '.jpg',
    ),
  ),
  Fakt(
    id: 'gigas',
    titel: 'Die Bibel mit dem Teufel',
    kategorie: 'Rätsel',
    text:
        'Der Codex Gigas wiegt 75 Kilogramm und ist die größte erhaltene '
        'Handschrift des Mittelalters. Auf einer ganzen Seite sitzt der '
        'Teufel. Die Sage erzählt, ein Mönch habe das Buch in einer Nacht '
        'mit seiner Hilfe geschrieben. Forscher schätzen eher zwanzig Jahre.',
    quelle: AktenQuelle(
        'Codex Gigas, Nationalbibliothek Schweden',
        'https://www.kb.se/in-english/the-codex-gigas.html'),
    bild: AktenBild(
      datei: 'fakten/gigas.webp',
      breite: 500,
      hoehe: 344,
      text:
          'Der Codex Gigas ist fast einen Meter hoch. Rechts sitzt der '
          'Teufel.',
      herkunft: 'Königliche Bibliothek, Stockholm',
      url:
          'https://commons.wikimedia.org/wiki/File:Devil_codex_Gigas.jpg',
    ),
  ),
  Fakt(
    id: 'kupfer',
    titel: 'Eine Schatzliste aus Kupfer',
    kategorie: 'Rätsel',
    text:
        '1952 fand man in einer Höhle bei Qumran eine Rolle aus Kupferblech. '
        'Sie nennt über 60 Verstecke mit Gold und Silber. Man musste sie in '
        'Streifen sägen, um sie zu lesen. Gefunden hat bisher niemand etwas '
        'davon.',
    quelle: AktenQuelle(
        'Kupferrolle',
        'https://de.wikipedia.org/wiki/Kupferrolle'),
    bild: AktenBild(
      datei: 'fakten/kupfer.webp',
      breite: 719,
      hoehe: 960,
      text:
          'Streifen der zersägten Kupferrolle in Amman.',
      herkunft: 'Mohammad hajeer, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:The_Copper_Scroll_04.jpg',
    ),
  ),
  Fakt(
    id: 'ward',
    titel: 'Der größte Diebstahl der Teegeschichte',
    kategorie: 'Geld',
    text:
        'China hütete das Geheimnis des Tees. 1848 reiste der Schotte Robert '
        'Fortune verkleidet ins Landesinnere und schmuggelte Tausende '
        'Pflanzen nach Indien. Sie überlebten in kleinen Glashäusern wie '
        'diesem. Bald überholte Indien China als Lieferant.',
    quelle: AktenQuelle(
        'Robert Fortune',
        'https://en.wikipedia.org/wiki/Robert_Fortune'),
    bild: AktenBild(
      datei: 'fakten/ward.webp',
      breite: 720,
      hoehe: 960,
      text:
          'Ein nachgebauter Pflanzenkasten nach Nathaniel Ward in Amsterdam.',
      herkunft: 'Michaelberry, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Wardian_Case_-_Hortus_Bota'
          'nicus_Amsterdam_-_July_2011.jpg',
    ),
  ),
  Fakt(
    id: 'rohrpost',
    titel: 'Briefe mit Druckluft unter der Stadt',
    kategorie: 'Technik',
    text:
        'In Berlin sausten ab 1865 Telegramme in Büchsen durch Rohre unter '
        'der Straße. Um 1940 war das Netz rund 400 Kilometer lang. Ein Brief '
        'war oft in einer Stunde am anderen Ende der Stadt. Im Ostteil lief '
        'die Anlage bis 1976.',
    quelle: AktenQuelle(
        'Rohrpost in Berlin',
        'https://de.wikipedia.org/wiki/Rohrpost_in_Berlin'),
    bild: AktenBild(
      datei: 'fakten/rohrpost.webp',
      breite: 960,
      hoehe: 754,
      text:
          'Das Berliner Netz im Jahr 1885.',
      herkunft: 'Preußische Telegraphendirektion, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Rohrpost_Berlin_1885.jpg',
    ),
  ),
  Fakt(
    id: 'chappe',
    titel: 'Der erste Hackerangriff, 1834',
    kategorie: 'Technik',
    text:
        'Frankreich schickte Nachrichten mit Signalarmen von Turm zu Turm. '
        'Nur der Staat durfte das nutzen. Zwei Bankiers aus Bordeaux '
        'bestachen einen Telegrafisten, der heimlich Börsenkurse einbaute. '
        'Das ging zwei Jahre gut. Vor Gericht kamen sie glimpflich davon, '
        'weil es kein Gesetz dagegen gab.',
    quelle: AktenQuelle(
        'Optische Telegrafie',
        'https://de.wikipedia.org/wiki/Optische_Telegrafie'),
    bild: AktenBild(
      datei: 'fakten/chappe.webp',
      breite: 500,
      hoehe: 679,
      text:
          'Claude Chappe führt seinen Telegrafen vor.',
      herkunft: 'Unbekannt, 19. Jahrhundert, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Chappe_semaphore.jpg',
    ),
  ),
  Fakt(
    id: 'stasi',
    titel: 'Gerüche in Einmachgläsern',
    kategorie: 'Geheimdienste',
    text:
        'Die Stasi fotografierte aus Koffern, Knopflöchern und Gießkannen. '
        'Sie sammelte sogar den Körpergeruch von Verdächtigen auf gelben '
        'Tüchern in Gläsern, damit Hunde sie wiedererkennen konnten. Wer '
        'wissen will, ob es eine Akte über ihn gibt, kann das bis heute '
        'beantragen.',
    quelle: AktenQuelle(
        'Stasi-Unterlagen-Archiv',
        'https://www.stasi-unterlagen-archiv.de/'),
    bild: AktenBild(
      datei: 'fakten/stasi.webp',
      breite: 814,
      hoehe: 960,
      text:
          'Ein Koffer der Stasi mit versteckter Kamera.',
      herkunft: 'Appaloosa, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:GDR_Stasi_briefcase_with_c'
          'amera.jpg',
    ),
    verweise: [
      Verweis('Akte: Die Stasi', 'akte', 'deutschland/deutschland_stasi'),
    ],
  ),
  Fakt(
    id: 'reichelt',
    titel: 'Der Schneider, der vom Eiffelturm sprang',
    kategorie: 'Geschichte',
    text:
        'Franz Reichelt hatte einen Mantel genäht, der sich zum Fallschirm '
        'öffnen sollte. Am 4. Februar 1912 sprang er damit vom ersten Stock '
        'des Eiffelturms und starb. Den Behörden hatte er gesagt, er werde '
        'eine Puppe werfen.',
    quelle: AktenQuelle(
        'Franz Reichelt',
        'https://de.wikipedia.org/wiki/Franz_Reichelt'),
    bild: AktenBild(
      datei: 'fakten/reichelt.webp',
      breite: 864,
      hoehe: 960,
      text:
          'Franz Reichelt in seinem Fallschirmanzug, 1912.',
      herkunft: 'Unbekannt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Franz_Reichelt_%28high_res'
          '%29.jpg',
    ),
  ),
  Fakt(
    id: 'vasa',
    titel: 'Das Prunkschiff, das 1.300 Meter weit kam',
    kategorie: 'Geschichte',
    text:
        'Am 10. August 1628 sank die „Vasa“ noch im Hafen von Stockholm. Sie '
        'war zu schmal und oben zu schwer. Bei der Probe waren Männer über '
        'das Deck gerannt, und das Schiff schwankte bedenklich. Gesagt hat '
        'es dem König niemand. 1961 wurde sie fast vollständig gehoben.',
    quelle: AktenQuelle(
        'Vasa-Museum Stockholm',
        'https://www.vasamuseet.se/en'),
    bild: AktenBild(
      datei: 'fakten/vasa.webp',
      breite: 960,
      hoehe: 896,
      text:
          'Das Heck der Vasa im Museum in Stockholm.',
      herkunft: 'Jules Verne Times Two, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Stern_of_the_Vasa_ship%2C_'
          'Vasa_Museum%2C_Stockholm%2C_Sweden_julesvernex2.jpg',
    ),
  ),
  Fakt(
    id: 'derweze',
    titel: 'Das Feuer, das nicht ausgeht',
    kategorie: 'Natur',
    text:
        'In der Wüste Turkmenistans brennt ein rund 70 Meter breites Loch. '
        'Vermutlich brach dort 1971 bei einer Gasbohrung der Boden ein. Man '
        'zündete das Gas an und dachte, es brenne nach ein paar Tagen aus. '
        'Sichere Unterlagen darüber fehlen.',
    quelle: AktenQuelle(
        'Krater von Derweze',
        'https://de.wikipedia.org/wiki/Krater_von_Derweze'),
    bild: AktenBild(
      datei: 'fakten/derweze.webp',
      breite: 330,
      hoehe: 137,
      text:
          'Der brennende Krater von Derweze, 2011.',
      herkunft: 'Tormod Sandtorv, CC BY-SA 2.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Darvasa_gas_crater_panoram'
          'a_crop.jpg',
    ),
  ),
  Fakt(
    id: 'nanmadol',
    titel: 'Eine Stadt auf hundert künstlichen Inseln',
    kategorie: 'Rätsel',
    text:
        'Vor der Pazifikinsel Pohnpei stapelten Menschen Säulen aus Basalt '
        'zu Mauern und Grabkammern auf einem Riff. Manche Blöcke wiegen '
        'viele Tonnen. Die Insulaner erzählen, zwei Zauberer hätten sie mit '
        'einem Drachen fliegen lassen. Seit 2016 ist Nan Madol Welterbe.',
    quelle: AktenQuelle(
        'Nan Madol, Welterbe der UNESCO',
        'https://whc.unesco.org/en/list/1503/'),
    bild: AktenBild(
      datei: 'fakten/nanmadol.webp',
      breite: 960,
      hoehe: 720,
      text:
          'Mauern aus Basaltsäulen in Nan Madol.',
      herkunft: 'Uhooep, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Nan_Madol_ruins_6.jpg',
    ),
  ),
  Fakt(
    id: 'derinkuyu',
    titel: 'Die Stadt unter dem Keller',
    kategorie: 'Rätsel',
    text:
        '1963 riss ein Mann in der Türkei bei Umbauarbeiten eine Wand ein '
        'und stand in einem fremden Raum. Dahinter lag eine Stadt, die rund '
        '85 Meter in die Tiefe reicht. Dort gab es Ställe, Kapellen und '
        'runde Steintüren, die man von innen vorrollte.',
    quelle: AktenQuelle(
        'Derinkuyu',
        'https://en.wikipedia.org/wiki/Derinkuyu_underground_city'),
    bild: AktenBild(
      datei: 'fakten/derinkuyu.webp',
      breite: 960,
      hoehe: 720,
      text:
          'Ein Luftschacht führt tief in die unterirdische Stadt.',
      herkunft: 'Nevit Dilmen, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Derinkuyu_Underground_City'
          '_9831_Nevit_Enhancer.jpg',
    ),
  ),
  Fakt(
    id: 'terrakotta',
    titel: 'Die Armee unter dem Brunnen',
    kategorie: 'Geschichte',
    text:
        '1974 gruben Bauern in China nach Wasser und stießen auf einen Kopf '
        'aus Ton. Es wurden mehrere Tausend Soldaten, jeder mit eigenem '
        'Gesicht. Das eigentliche Grab des Kaisers ist bis heute '
        'geschlossen. Im Boden darüber fanden Forscher ungewöhnlich viel '
        'Quecksilber.',
    quelle: AktenQuelle(
        'Mausoleum Qin Shihuangdis',
        'https://de.wikipedia.org/wiki/Mausoleum_Qin_Shihuangdis'),
    bild: AktenBild(
      datei: 'fakten/terrakotta.webp',
      breite: 640,
      hoehe: 960,
      text:
          'Krieger in Grube 1. Jeder hat ein eigenes Gesicht.',
      herkunft: 'Gary Lee Todd, CC0',
      url:
          'https://commons.wikimedia.org/wiki/File:Qin_Terracotta_Army%2C_Pit'
          '_1_04.jpg',
    ),
  ),
  Fakt(
    id: 'timbuktu',
    titel: 'Bibliothek auf Eseln',
    kategorie: 'Geschichte',
    text:
        'Als Kämpfer 2012 Timbuktu besetzten, drohte alten Handschriften das '
        'Feuer. Bibliothekare und Nachbarn schmuggelten Hunderttausende '
        'Blätter in Blechkisten mit Autos, Eseln und Booten aus der Stadt. '
        'Verbrannt wurde nur ein kleiner Teil.',
    quelle: AktenQuelle(
        'Manuskripte von Timbuktu',
        'https://en.wikipedia.org/wiki/Timbuktu_Manuscripts'),
    bild: AktenBild(
      datei: 'fakten/timbuktu.webp',
      breite: 960,
      hoehe: 640,
      text:
          'Eine Handschrift aus Timbuktu über Sterne und Zahlen.',
      herkunft: 'Elias Altmimi, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Timbuktu-manuscripts-astro'
          'nomy-mathematics.jpg',
    ),
  ),
  Fakt(
    id: 'nyos',
    titel: 'Der See, der den Atem nahm',
    kategorie: 'Natur',
    text:
        'In der Nacht des 21. August 1986 stieg aus dem Nyos-See in Kamerun '
        'eine unsichtbare Wolke aus Kohlendioxid. Sie kroch durch die Täler. '
        'Rund 1.700 Menschen und Tausende Tiere erstickten im Schlaf. Heute '
        'lassen Rohre das Gas in kleinen Mengen ab.',
    quelle: AktenQuelle(
        'Nyos-See',
        'https://de.wikipedia.org/wiki/Nyos-See'),
    bild: AktenBild(
      datei: 'fakten/nyos.webp',
      breite: 500,
      hoehe: 337,
      text:
          'Der See Nyos kurz nach dem Unglück von 1986.',
      herkunft: 'Jack Lockwood, USGS, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Lake_Nyos_1986_001.jpg',
    ),
  ),
  Fakt(
    id: 'quipu',
    titel: 'Ein Reich, das mit Knoten schrieb',
    kategorie: 'Rätsel',
    text:
        'Die Inka kannten keine Schrift auf Papier. Steuern, Vorräte und '
        'Volkszählungen hielten sie mit Knoten in farbigen Schnüren fest. '
        'Die Zahlen kann man lesen. Ob manche Schnüre auch Geschichten '
        'erzählen, wird noch erforscht.',
    quelle: AktenQuelle(
        'Quipu',
        'https://de.wikipedia.org/wiki/Quipu'),
    bild: AktenBild(
      datei: 'fakten/quipu.webp',
      breite: 500,
      hoehe: 304,
      text:
          'Ein Quipu der Inka.',
      herkunft: 'Claus Ableiter, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Inca_Quipu.jpg',
    ),
  ),
  Fakt(
    id: 'rongorongo',
    titel: 'Die stumme Schrift der Osterinsel',
    kategorie: 'Rätsel',
    text:
        'Auf Holztafeln von der Osterinsel stehen kleine Vögel, Fische und '
        'Menschen in Reihen. Man musste die Tafel nach jeder Zeile umdrehen. '
        'Nur gut zwei Dutzend Stücke sind erhalten. Wer sie lesen konnte, '
        'starb nach Sklavenraub und Seuchen im 19. Jahrhundert.',
    quelle: AktenQuelle(
        'Rongorongo',
        'https://de.wikipedia.org/wiki/Rongorongo'),
    bild: AktenBild(
      datei: 'fakten/rongorongo.webp',
      breite: 500,
      hoehe: 234,
      text:
          'Zeichen der Rongorongo-Schrift auf Holz.',
      herkunft: 'Unbekannt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Rongorongo_O_Boomerang_%28'
          'closeup%29.jpg',
    ),
  ),
  Fakt(
    id: 'zimbabwe',
    titel: 'Die Ruinen, die keiner Afrikaner zutrauen wollte',
    kategorie: 'Geschichte',
    text:
        'Die Mauern von Groß-Simbabwe bauten Vorfahren der Shona ab dem 11. '
        'Jahrhundert. Die weiße Regierung Rhodesiens setzte Forscher unter '
        'Druck, das zu verschweigen. Lieber sollte von Phöniziern die Rede '
        'sein. Das heutige Land trägt den Namen der Stadt.',
    quelle: AktenQuelle(
        'Groß-Simbabwe',
        'https://de.wikipedia.org/wiki/Gro%C3%9F-Simbabwe'),
    bild: AktenBild(
      datei: 'fakten/zimbabwe.webp',
      breite: 960,
      hoehe: 603,
      text:
          'Der Westeingang der Großen Einfriedung von Great Zimbabwe.',
      herkunft: 'Andrew Moore, CC BY-SA 2.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Western_Entrance_to_the_Gr'
          'eat_Enclosure_-_Great_Zimbabwe_II_%2846698655045%29.jpg',
    ),
  ),
  Fakt(
    id: 'blacktom',
    titel: 'Warum niemand mehr in die Fackel darf',
    kategorie: 'Geheimdienste',
    text:
        'Am 30. Juli 1916 flog im Hafen von New York ein Munitionslager in '
        'die Luft. Fenster zersprangen noch in Manhattan. Deutsche Agenten '
        'hatten es angezündet. Splitter trafen die Freiheitsstatue, ihre '
        'Fackel ist seitdem gesperrt. Die letzte Entschädigung zahlte '
        'Deutschland 1979.',
    quelle: AktenQuelle(
        'Black-Tom-Explosion',
        'https://de.wikipedia.org/wiki/Black-Tom-Explosion'),
    bild: AktenBild(
      datei: 'fakten/blacktom.webp',
      breite: 500,
      hoehe: 330,
      text:
          'Trümmer nach der Explosion von 1916.',
      herkunft: 'US-Regierung, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Black_Tom_explosion_-_1916'
          '.jpg',
    ),
  ),
  Fakt(
    id: 'banqiao',
    titel: 'Der Dammbruch, den China verschwieg',
    kategorie: 'Politik',
    text:
        'Im August 1975 brach nach einem Taifun der Banqiao-Damm und riss '
        'Dutzende weitere mit. Zehntausende ertranken, noch viel mehr '
        'starben an Hunger und Seuchen. Die genauen Zahlen hielt China '
        'jahrzehntelang geheim. Ein Ingenieur hatte vorher vor zu wenigen '
        'Schleusen gewarnt.',
    quelle: AktenQuelle(
        'Banqiao-Staudamm',
        'https://de.wikipedia.org/wiki/Banqiao-Staudamm'),
    bild: AktenBild(
      datei: 'fakten/banqiao.webp',
      breite: 1216,
      hoehe: 832,
      text:
          'Ein gebrochener Erddamm nach einem Taifun.',
      herkunft: 'Nachgestellt mit KI, kein freies Original',
      url:
          '',
    ),
  ),
  Fakt(
    id: 'haiti',
    titel: 'Ein Land zahlt für seine Freiheit',
    kategorie: 'Geld',
    text:
        'Die Sklaven von Haiti besiegten die Armee Napoleons und gründeten '
        '1804 einen eigenen Staat. 1825 kamen französische Kriegsschiffe und '
        'forderten 150 Millionen Francs als Entschädigung für die früheren '
        'Sklavenhalter. An den Krediten dafür zahlte Haiti bis 1947.',
    quelle: AktenQuelle(
        'Haitis Unabhängigkeitsschuld',
        'https://en.wikipedia.org/wiki/Haiti_indemnity_controversy'),
    bild: AktenBild(
      datei: 'fakten/haiti.webp',
      breite: 548,
      hoehe: 960,
      text:
          'Toussaint Louverture führte den Aufstand in Haiti an. Kupferstich '
          'von 1806.',
      herkunft: 'Unbekannt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Toussaint_Louverture._Kupf'
          'er%2C_1806.jpg',
    ),
  ),
  Fakt(
    id: 'benin',
    titel: 'Geraubte Bronzen',
    kategorie: 'Geschichte',
    text:
        '1897 plünderten britische Soldaten den Palast von Benin im heutigen '
        'Nigeria. Tausende Kunstwerke landeten in Museen in London, Berlin '
        'und anderswo. 2022 übertrug Deutschland über tausend Stücke an '
        'Nigeria zurück.',
    quelle: AktenQuelle(
        'Benin-Bronzen',
        'https://de.wikipedia.org/wiki/Benin-Bronzen'),
    bild: AktenBild(
      datei: 'fakten/benin.webp',
      breite: 330,
      hoehe: 367,
      text:
          'Bronzen aus Benin im British Museum, 2024.',
      herkunft: 'Mike Peel, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:At_the_British_Museum_2024'
          '_020.jpg',
    ),
  ),
  Fakt(
    id: 'aral',
    titel: 'Schiffe in der Wüste',
    kategorie: 'Natur',
    text:
        'Der Aralsee war einmal so groß wie Bayern. Ab den sechziger Jahren '
        'leitete die Sowjetunion seine Flüsse auf Baumwollfelder. Der See '
        'schrumpfte auf ungefähr ein Zehntel. Wo früher Fischer ausliefen, '
        'liegen heute rostige Schiffe im Sand.',
    quelle: AktenQuelle(
        'Aralsee',
        'https://de.wikipedia.org/wiki/Aralsee'),
    bild: AktenBild(
      datei: 'fakten/aral.webp',
      breite: 960,
      hoehe: 640,
      text:
          'Ein gestrandetes Schiff bei Moynaq, wo früher der Aralsee war.',
      herkunft: 'Arian Zwegers, CC BY 2.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Moynaq%2C_Aral_Sea_%286226'
          '807306%29.jpg',
    ),
  ),
  Fakt(
    id: 'lamarr',
    titel: 'Ein Filmstar erfindet den Frequenzsprung',
    kategorie: 'Technik',
    text:
        'Hedy Lamarr war in Hollywood berühmt. 1942 bekam sie mit einem '
        'Komponisten ein Patent auf eine Funksteuerung für Torpedos, die '
        'ständig die Frequenz wechselt. Die Marine legte es zur Seite. '
        'Ähnliche Verfahren stecken heute in Bluetooth.',
    quelle: AktenQuelle(
        'Das Patent 2.292.387',
        'https://patents.google.com/patent/US2292387A/en'),
    bild: AktenBild(
      datei: 'fakten/lamarr.webp',
      breite: 500,
      hoehe: 524,
      text:
          'Das Patent von 1942. Hedy Lamarr steht dort unter ihrem Ehenamen '
          'Markey.',
      herkunft: 'US-Patentamt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Lamarr_patent.png',
    ),
  ),
  Fakt(
    id: 'kola',
    titel: 'Das tiefste Loch der Erde',
    kategorie: 'Wissenschaft',
    text:
        'Auf der Halbinsel Kola bohrten sowjetische Forscher ab 1970 fast '
        'zwanzig Jahre lang. Bei 12.262 Metern war Schluss, weil das Gestein '
        'dort 180 Grad heiß und weich war. Geschichten über Schreie aus der '
        'Hölle stammen aus einem Sender in den USA. Das Loch ist heute mit '
        'einem Deckel verschraubt.',
    quelle: AktenQuelle(
        'Kola-Bohrung',
        'https://de.wikipedia.org/wiki/Kola-Bohrung'),
    bild: AktenBild(
      datei: 'fakten/kola.webp',
      breite: 500,
      hoehe: 427,
      text:
          'Der Bohrturm stand über dem Loch. Heute ist er verfallen.',
      herkunft: 'Andre Belozeroff, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:%D0%9A%D0%BE%D0%BB%D1%8C%D'
          '1%81%D0%BA%D0%B0%D1%8F_%D1%81%D0%B2%D0%B5%D1%80%D1%85%D0%B3%D0%BB%'
          'D1%83%D0%B1%D0%BE%D0%BA%D0%B0%D1%8F_%D1%81%D0%BA%D0%B2%D0%B0%D0%B6'
          '%D0%B8%D0%BD%D0%B0_crop.jpg',
    ),
  ),
  Fakt(
    id: 'semmelweis',
    titel: 'Der Arzt, der zum Händewaschen riet',
    kategorie: 'Medizin',
    text:
        '1847 bemerkte Ignaz Semmelweis in Wien, dass Ärzte das '
        'Kindbettfieber selbst übertrugen. Er ließ sie die Hände mit '
        'Chlorkalk waschen, und viel weniger Frauen starben. Die Kollegen '
        'lachten ihn aus. Er endete in einer Anstalt. Recht bekam er erst '
        'nach seinem Tod.',
    quelle: AktenQuelle(
        'Ignaz Semmelweis',
        'https://de.wikipedia.org/wiki/Ignaz_Semmelweis'),
    bild: AktenBild(
      datei: 'fakten/semmelweis.webp',
      breite: 710,
      hoehe: 960,
      text:
          'Ignaz Semmelweis um 1860.',
      herkunft: 'Unbekannt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Ignaz_Semmelweis_1860.jpg',
    ),
  ),
];
