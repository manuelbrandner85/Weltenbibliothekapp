// Pictures, sources and links of the articles, by article id.

import '../akten/akten_modell.dart';
import 'artikel_beilage.dart';

const Map<String, ArtikelBeilage> materieBeilagen = {
  'mat_001': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'akten/massenlenkung_11.webp',
        breite: 845,
        hoehe: 1242,
        text: 'Titelseite der Senatsanhörung zu MK-Ultra vom 3. August 1977.',
        herkunft: 'US-Senat, 1977, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:ProjectMKULTRA_Senate_Report.pdf',
      ),
    ],
    quellen: [
      AktenQuelle(
        'National Security Archive: CIA Behavior Control Experiments (2024)',
        'https://nsarchive.gwu.edu/briefing-book/dnsa-intelligence/2024-12-23/cia-behavior-control-experiments-focus-new-scholarly',
      ),
      AktenQuelle(
        'Wikipedia (englisch): MKUltra',
        'https://en.wikipedia.org/wiki/MKUltra',
      ),
    ],
    weiter: [
      ArtikelVerweis(
        'Die Akte MK-Ultra mit Dokumenten',
        'akte:massenlenkung_mkultra',
      ),
      ArtikelVerweis('Operation Midnight Climax', 'artikel:mat_041'),
    ],
  ),
  'mat_002': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_002.webp',
        breite: 897,
        hoehe: 1216,
        text:
            'Die erste Seite des Papiers vom 13. März 1962, mit dem die '
            'Stabschefs dem Verteidigungsminister Vorwände für einen Krieg '
            'gegen Kuba vorschlugen.',
        herkunft:
            'Vereinigte Stabschefs der USA, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:NorthwoodsMemorandum.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'National Security Archive: Pentagon Proposed Pretexts for Cuba '
        'Invasion in 1962',
        'https://nsarchive2.gwu.edu/news/20010430/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Operation Northwoods',
        'https://en.wikipedia.org/wiki/Operation_Northwoods',
      ),
    ],
    weiter: [
      ArtikelVerweis('Der Zwischenfall im Golf von Tonkin', 'artikel:mat_029'),
    ],
  ),
  'mat_003': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_003.webp',
        breite: 500,
        hoehe: 589,
        text:
            'Der anonyme Brief, den das FBI 1964 an Martin Luther King '
            'schickte, in der Fassung mit geschwärzten Stellen.',
        herkunft: 'FBI, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Mlk-suicide-letter.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'FBI Records, The Vault: COINTELPRO',
        'https://vault.fbi.gov/cointel-pro',
      ),
      AktenQuelle(
        'Wikipedia (englisch): COINTELPRO',
        'https://en.wikipedia.org/wiki/COINTELPRO',
      ),
    ],
    weiter: [
      ArtikelVerweis('Prism und die Überwachung im Netz', 'artikel:mat_045'),
      ArtikelVerweis('Stasi und Gifte', 'artikel:mat_013'),
    ],
  ),
  'mat_004': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_004.webp',
        breite: 1216,
        hoehe: 797,
        text:
            'Helfer am Bahnhof von Bologna nach dem Anschlag vom 2. August '
            '1980.',
        herkunft:
            'Beppe Briguglio, Patrizia Pulga, Medardo Pedrini, Marco Vaccari, '
            'CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Stragedibologna-2.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Operation Gladio',
        'https://en.wikipedia.org/wiki/Operation_Gladio',
      ),
      AktenQuelle('Wikipedia: Gladio', 'https://de.wikipedia.org/wiki/Gladio'),
    ],
    weiter: [
      ArtikelVerweis('Die Loge P2', 'akte:geheimbuende_p2'),
      ArtikelVerweis('Das Celler Loch', 'artikel:mat_012'),
    ],
  ),
  'mat_005': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_005.webp',
        breite: 912,
        hoehe: 1216,
        text:
            'Der Sprachforscher Noam Chomsky am 8. Dezember 1977, gut zehn '
            'Jahre vor dem Erscheinen des Buches.',
        herkunft:
            'Hans Peters, Anefo, Nationaal Archief, CC0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Noam_Chomsky_(1977).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Auszug aus „Manufacturing Consent“ bei chomsky.info',
        'https://chomsky.info/consent01/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Propaganda model',
        'https://en.wikipedia.org/wiki/Propaganda_model',
      ),
      AktenQuelle(
        'Kommission zur Ermittlung der Konzentration im Medienbereich',
        'https://www.kek-online.de/',
      ),
    ],
    weiter: [
      ArtikelVerweis(
        'Wie Geheimdienste und Presse zusammenarbeiteten',
        'akte:massenlenkung_presse',
      ),
      ArtikelVerweis(
        'Edward Bernays und die Kunst der Beeinflussung',
        'akte:massenlenkung_bernays',
      ),
    ],
  ),
  'mat_006': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_006.webp',
        breite: 1216,
        hoehe: 813,
        text:
            'Präsident Ronald Reagan bespricht am 25. November 1986 mit seinen '
            'Beratern die Erklärung zur Iran-Contra-Affäre.',
        herkunft: 'Fotoarchiv des Weißen Hauses, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:President_Ronald_Reagan_meets_with_aides_on_Iran-Contra_(cropped).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Abschlussbericht des Sonderermittlers Lawrence Walsh',
        'https://irp.fas.org/offdocs/walsh/execsum.htm',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Iran–Contra affair',
        'https://en.wikipedia.org/wiki/Iran%E2%80%93Contra_affair',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Gary Webb',
        'https://en.wikipedia.org/wiki/Gary_Webb',
      ),
    ],
    weiter: [
      ArtikelVerweis('COINTELPRO', 'artikel:mat_003'),
    ],
  ),
  'mat_007': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_007.webp',
        breite: 472,
        hoehe: 512,
        text:
            'Der Sendeturm von Wardenclyffe auf Long Island im Jahr 1904. Er '
            'wurde nie fertig.',
        herkunft: 'Fotograf unbekannt, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Tesla_Broadcast_Tower_1904.jpeg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Patent US 685,957: Nutzung strahlender Energie (1901)',
        'https://patents.google.com/patent/US685957A/en',
      ),
      AktenQuelle(
        'FBI Records, The Vault: Nikola Tesla',
        'https://vault.fbi.gov/nikola-tesla',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Nikola Tesla',
        'https://en.wikipedia.org/wiki/Nikola_Tesla',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Wardenclyffe Tower',
        'https://en.wikipedia.org/wiki/Wardenclyffe_Tower',
      ),
    ],
    weiter: [
      ArtikelVerweis('Die Akte Wardenclyffe', 'akte:tesla_wardenclyffe'),
      ArtikelVerweis('Zimmer 3327: Teslas Papiere', 'akte:tesla_nachlass'),
      ArtikelVerweis('Royal Rife und sein Mikroskop', 'artikel:mat_034'),
      ArtikelVerweis('Stanley Meyer und das Wasserauto', 'artikel:mat_035'),
    ],
  ),
  'mat_008': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_008.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Ein Weltempfänger von Grundig, gebaut um 1985. Mit solchen '
            'Geräten hörte man Sendungen über Kurzwelle.',
        herkunft: 'Mattes, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Grundig_Satellit_Professional_400.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Milton William Cooper',
        'https://en.wikipedia.org/wiki/Milton_William_Cooper',
      ),
      AktenQuelle(
        'United States Holocaust Memorial Museum: Die Protokolle der Weisen '
        'von Zion',
        'https://encyclopedia.ushmm.org/content/de/article/protocols-of-the-elders-of-zion',
      ),
    ],
    weiter: [
      ArtikelVerweis('Wie prüfe ich eine Behauptung?', 'artikel:mat_050'),
      ArtikelVerweis(
        'Warum immer wieder Panik vor Geheimbünden entsteht',
        'akte:geheimbuende_panik',
      ),
    ],
  ),
  'mat_009': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_009.webp',
        breite: 1000,
        hoehe: 996,
        text:
            'Hermes Trismegistos auf dem Marmorboden des Doms von Siena, 1488.',
        herkunft: 'Giovanni di Stefano, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Hermes_Trismegistus_Sienna_Cathedral_Mosaic.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'The Kybalion bei Project Gutenberg (englischer Volltext)',
        'https://www.gutenberg.org/ebooks/14209',
      ),
      AktenQuelle(
        'Wikipedia (englisch): The Kybalion',
        'https://en.wikipedia.org/wiki/The_Kybalion',
      ),
    ],
    weiter: [
      ArtikelVerweis('Deine hermetischen Gesetze berechnen', 'seite:hermetik'),
      ArtikelVerweis(
        'In der Geheimen Bibliothek stöbern',
        'seite:geheime_bibliothek',
      ),
      ArtikelVerweis(
        'Die Smaragdtafel',
        'akte:verborgene_religion_smaragdtafel',
      ),
    ],
  ),
  'mat_010': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_010.webp',
        breite: 800,
        hoehe: 1063,
        text:
            'Ein Mann mit dem Baum der Sefirot. Titelblatt der „Portae Lucis“, '
            'gedruckt 1516 in Augsburg.',
        herkunft: 'Leonhard Beck zugeschrieben, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Portae_Lucis_1516.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Kabbalah',
        'https://en.wikipedia.org/wiki/Kabbalah',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Tree of life (Kabbalah)',
        'https://en.wikipedia.org/wiki/Tree_of_life_(Kabbalah)',
      ),
      AktenQuelle(
        'Wikipedia: Kabbala',
        'https://de.wikipedia.org/wiki/Kabbala',
      ),
    ],
    weiter: [
      ArtikelVerweis('Deinen Lebensbaum berechnen', 'seite:kabbala'),
      ArtikelVerweis('Das Kybalion', 'artikel:mat_009'),
    ],
  ),
  'mat_011': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_011.webp',
        breite: 960,
        hoehe: 642,
        text:
            'Studierende demonstrieren am 16. November 1962 in Freiburg gegen '
            'Verteidigungsminister Franz Josef Strauß.',
        herkunft:
            'Willy Pragher, Landesarchiv Baden-Württemberg, CC BY 3.0 de, '
            'Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Spiegel-Aff%C3%A4re,_Demonstration_Freiburger_Studenten_am_16._November_1962_-_Landesarchiv_Baden-Wuerttemberg_Staatsarchiv_Freiburg_W_134_Nr._068203e_Bild_1_(5-343025-1).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Haus der Geschichte, LeMO: Spiegel-Affäre',
        'https://www.hdg.de/lemo/kapitel/geteiltes-deutschland-modernisierung/bundesrepublik-im-wandel/spiegel-affaere.html',
      ),
      AktenQuelle(
        'Wikipedia: Spiegel-Affäre',
        'https://de.wikipedia.org/wiki/Spiegel-Aff%C3%A4re',
      ),
    ],
    weiter: [
      ArtikelVerweis(
        'Wer bestimmt, was in der Zeitung steht?',
        'artikel:mat_005',
      ),
      ArtikelVerweis('Das Celler Loch', 'artikel:mat_012'),
    ],
  ),
  'mat_012': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_012.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Mauer und Wachturm der Justizvollzugsanstalt Celle im Jahr 2021.',
        herkunft: 'CroutonSoup, CC BY-SA 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Celle_prison_2021.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia: Celler Loch',
        'https://de.wikipedia.org/wiki/Celler_Loch',
      ),
    ],
    weiter: [
      ArtikelVerweis('Gladio und die geheimen Armeen', 'artikel:mat_004'),
      ArtikelVerweis('Operation Northwoods', 'artikel:mat_002'),
    ],
  ),
  'mat_013': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_013.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Haus 1 der früheren Stasi-Zentrale in Berlin-Lichtenberg. Heute '
            'ist hier ein Museum.',
        herkunft: 'Nick-D, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Main_entrance_to_the_Stasi_Museum_October_2015.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Stasi-Unterlagen-Archiv im Bundesarchiv',
        'https://www.stasi-unterlagen-archiv.de/',
      ),
      AktenQuelle(
        'Wikipedia: Zersetzung (Ministerium für Staatssicherheit)',
        'https://de.wikipedia.org/wiki/Zersetzung_(Ministerium_f%C3%BCr_Staatssicherheit)',
      ),
      AktenQuelle(
        'Wikipedia: Jürgen Fuchs (Schriftsteller)',
        'https://de.wikipedia.org/wiki/J%C3%BCrgen_Fuchs_(Schriftsteller)',
      ),
      AktenQuelle(
        'Wikipedia: Wolfgang Welsch (Fluchthelfer)',
        'https://de.wikipedia.org/wiki/Wolfgang_Welsch_(Fluchthelfer)',
      ),
    ],
    weiter: [
      ArtikelVerweis('MK-Ultra in den USA', 'artikel:mat_001'),
      ArtikelVerweis('COINTELPRO', 'artikel:mat_003'),
    ],
  ),
  'mat_016': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_016.webp',
        breite: 1216,
        hoehe: 946,
        text:
            'Das Ehepaar Kennedy und der Gouverneur John Connally im offenen '
            'Wagen in Dallas, 22. November 1963.',
        herkunft:
            'Walt Cisco, Dallas Morning News, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:JFK_Motorcade_GettyImages-517330536.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Nationalarchiv der USA: Warren-Bericht, Kapitel 1',
        'https://www.archives.gov/research/jfk/warren-commission-report/chapter-1',
      ),
      AktenQuelle(
        'Nationalarchiv der USA: Ergebnisse des Untersuchungsausschusses von '
        '1979',
        'https://www.archives.gov/research/jfk/select-committee-report/summary.html',
      ),
      AktenQuelle(
        'Nationalarchiv der USA: Freigabe der Akten 2025',
        'https://www.archives.gov/research/jfk/release-2025',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Assassination of John F. Kennedy',
        'https://en.wikipedia.org/wiki/Assassination_of_John_F._Kennedy',
      ),
    ],
    weiter: [
      ArtikelVerweis('Operation Northwoods', 'artikel:mat_002'),
    ],
  ),
  'mat_017': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_017.webp',
        breite: 863,
        hoehe: 1216,
        text:
            'Das Gebäude 7 in der Mitte, aufgenommen im August 1992 von der '
            'Aussichtsplattform des World Trade Center.',
        herkunft: 'Fanghong, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Wtc7_from_wtc_observation_deck.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'NIST: Fragen und Antworten zu Gebäude 7',
        'https://www.nist.gov/world-trade-center-investigation/study-faqs/wtc-7-investigation',
      ),
      AktenQuelle(
        'Zusammenfassung des Berichts der 9/11-Kommission',
        'https://9-11commission.gov/report/911Report_Exec.htm',
      ),
      AktenQuelle(
        'Wikipedia (englisch): 7 World Trade Center (1987–2001)',
        'https://en.wikipedia.org/wiki/7_World_Trade_Center_(1987%E2%80%932001)',
      ),
    ],
    weiter: [
      ArtikelVerweis('Wie prüfe ich eine Behauptung?', 'artikel:mat_050'),
    ],
  ),
  'mat_018': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_018.webp',
        breite: 1216,
        hoehe: 854,
        text:
            'Die Bühne am See im Bohemian Grove. Links zwischen den Bäumen '
            'steht die große Eule.',
        herkunft: 'Aarkwilde, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Owl_Shrine.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Bohemian Grove',
        'https://en.wikipedia.org/wiki/Bohemian_Grove',
      ),
    ],
    weiter: [
      ArtikelVerweis('Skull & Bones', 'artikel:mat_028'),
      ArtikelVerweis('Die Bilderberg-Konferenz', 'artikel:mat_026'),
    ],
  ),
  'mat_019': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_019.webp',
        breite: 960,
        hoehe: 1201,
        text:
            'Wernher von Braun, seit 1960 Direktor eines Raumfahrtzentrums der '
            'NASA, in seinem Büro.',
        herkunft: 'NASA, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Wernher_von_Braun_crop.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Nationalarchiv der USA: Akten der Joint Intelligence Objectives Agency',
        'https://www.archives.gov/iwg/declassified-records/rg-330-defense-secretary',
      ),
      AktenQuelle(
        'NASA: Wernher von Braun',
        'https://www.nasa.gov/people/wernher-von-braun/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Operation Paperclip',
        'https://en.wikipedia.org/wiki/Operation_Paperclip',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Arthur Rudolph',
        'https://en.wikipedia.org/wiki/Arthur_Rudolph',
      ),
    ],
    weiter: [
      ArtikelVerweis(
        'Das Jonastal und die Suche nach Geheimwaffen',
        'akte:geheime_orte_jonastal',
      ),
      ArtikelVerweis('Einheit 731', 'artikel:mat_038'),
    ],
  ),
  'mat_020': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_020.webp',
        breite: 1216,
        hoehe: 876,
        text: 'Ein Arzt nimmt einem Teilnehmer der Tuskegee-Studie Blut ab.',
        herkunft: 'National Archives (USA), gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Tuskegee-syphilis-study_doctor-injecting-subject.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Tuskegee Syphilis Study',
        'https://en.wikipedia.org/wiki/Tuskegee_Syphilis_Study',
      ),
    ],
    weiter: [
      ArtikelVerweis(
        'Wie die Einwilligung Gesetz wurde',
        'akte:pharma_tuskegee',
      ),
      ArtikelVerweis(
        'Die Versuche in Guatemala',
        'akte:massenlenkung_guatemala',
      ),
      ArtikelVerweis('Project Sunshine', 'artikel:mat_040'),
    ],
  ),
  'mat_021': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_021.webp',
        breite: 400,
        hoehe: 266,
        text: 'Das Antennenfeld von HAARP bei Gakona in Alaska.',
        herkunft: 'US-Regierung, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:High_Frequency_Active_Auroral_Research_Program_site.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Universität Alaska Fairbanks: Fragen und Antworten zu HAARP',
        'https://haarp.gi.alaska.edu/faq',
      ),
      AktenQuelle(
        'Wikipedia (englisch): High-frequency Active Auroral Research Program',
        'https://en.wikipedia.org/wiki/High-frequency_Active_Auroral_Research_Program',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Operation Popeye',
        'https://en.wikipedia.org/wiki/Operation_Popeye',
      ),
    ],
    weiter: [
      ArtikelVerweis(
        'Wetterwaffen in unserer Akte',
        'akte:geheime_orte_wetterwaffe',
      ),
      ArtikelVerweis('Streifen am Himmel', 'artikel:mat_025'),
    ],
  ),
  'mat_022': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_022.webp',
        breite: 1216,
        hoehe: 687,
        text:
            'Die ausgetrockneten Seen Groom Lake und Papoose Lake in Nevada, '
            'aus einem Flugzeug aufgenommen.',
        herkunft: 'Doc Searls, CC BY 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Groom_Lake_and_Papoose_Lake.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'National Security Archive: Die geheime Geschichte der U-2 und Area 51',
        'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB434/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Area 51',
        'https://en.wikipedia.org/wiki/Area_51',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Bob Lazar',
        'https://en.wikipedia.org/wiki/Bob_Lazar',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Moscovium',
        'https://en.wikipedia.org/wiki/Moscovium',
      ),
    ],
    weiter: [
      ArtikelVerweis('Wie prüfe ich eine Behauptung?', 'artikel:mat_050'),
    ],
  ),
  'mat_023': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_023.webp',
        breite: 1216,
        hoehe: 863,
        text:
            'Pearl Harbor am 7. Dezember 1941, fotografiert aus einem '
            'japanischen Flugzeug zu Beginn des Angriffs.',
        herkunft: 'Kaiserlich Japanische Marine, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Attack_on_Pearl_Harbor_Japanese_planes_view.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Attack on Pearl Harbor',
        'https://en.wikipedia.org/wiki/Attack_on_Pearl_Harbor',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Pearl Harbor advance-knowledge conspiracy theory',
        'https://en.wikipedia.org/wiki/Pearl_Harbor_advance-knowledge_conspiracy_theory',
      ),
      AktenQuelle(
        'Wikipedia (englisch): McCollum memo',
        'https://en.wikipedia.org/wiki/McCollum_memo',
      ),
    ],
    weiter: [
      ArtikelVerweis('Der Golf von Tonkin', 'artikel:mat_029'),
      ArtikelVerweis('Operation Northwoods', 'artikel:mat_002'),
    ],
  ),
  'mat_024': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_024.webp',
        breite: 960,
        hoehe: 962,
        text:
            'Ein Glas Wasser. In Deutschland wird dem Trinkwasser kein Fluorid '
            'zugesetzt.',
        herkunft: 'jenny downing, CC BY 2.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Glass-half-full.jpeg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'National Toxicology Program: Fluorid und geistige Entwicklung (2024)',
        'https://ntp.niehs.nih.gov/whatwestudy/assessments/noncancer/completed/fluoride',
      ),
      AktenQuelle(
        'Cochrane: Hilft Fluorid im Trinkwasser gegen Karies?',
        'https://www.cochrane.org/CD010856/ORAL_does-adding-fluoride-water-supplies-prevent-tooth-decay',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Water fluoridation',
        'https://en.wikipedia.org/wiki/Water_fluoridation',
      ),
    ],
    weiter: [
      ArtikelVerweis('Die Zirbeldrüse und das dritte Auge', 'artikel:ene_050'),
    ],
  ),
  'mat_025': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_025.webp',
        breite: 1065,
        hoehe: 722,
        text:
            'Ein Airbus A340 und die Kondensstreifen seiner vier Triebwerke '
            'über London, März 2007.',
        herkunft: 'Adrian Pingstone, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Contrail.fourengined.arp.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Harvard, Keutsch-Gruppe: SCoPEx',
        'https://www.keutschgroup.com/scopex',
      ),
      AktenQuelle(
        'Umfrage unter 77 Fachleuten (Shearer u. a., 2016)',
        'https://iopscience.iop.org/article/10.1088/1748-9326/11/8/084011',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Chemtrail conspiracy theory',
        'https://en.wikipedia.org/wiki/Chemtrail_conspiracy_theory',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Operation LAC',
        'https://en.wikipedia.org/wiki/Operation_LAC',
      ),
    ],
    weiter: [
      ArtikelVerweis('HAARP', 'artikel:mat_021'),
      ArtikelVerweis(
        'Wetterwaffen in unserer Akte',
        'akte:geheime_orte_wetterwaffe',
      ),
    ],
  ),
  'mat_026': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_026.webp',
        breite: 1216,
        hoehe: 745,
        text:
            'Das Hotel de Bilderberg in Oosterbeek. Hier fand 1954 das erste '
            'Treffen statt.',
        herkunft: 'Michiel1972, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Bilderberg_-_Oosterbeek.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Offizielle Seite der Bilderberg-Treffen',
        'https://www.bilderbergmeetings.org/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Bilderberg Meeting',
        'https://en.wikipedia.org/wiki/Bilderberg_Meeting',
      ),
    ],
    weiter: [
      ArtikelVerweis('Der Council on Foreign Relations', 'artikel:mat_027'),
      ArtikelVerweis('The Great Reset', 'artikel:mat_049'),
    ],
  ),
  'mat_027': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_027.webp',
        breite: 1216,
        hoehe: 912,
        text: 'Das Harold Pratt House in New York, der Sitz des Rates.',
        herkunft: 'Gryffindor, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Harold_Pratt_House_004.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Council on Foreign Relations: Über uns',
        'https://www.cfr.org/about',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Council on Foreign Relations',
        'https://en.wikipedia.org/wiki/Council_on_Foreign_Relations',
      ),
    ],
    weiter: [
      ArtikelVerweis('Die Bilderberg-Konferenz', 'artikel:mat_026'),
      ArtikelVerweis('Das Federal Reserve System', 'artikel:mat_037'),
    ],
  ),
  'mat_028': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'akten/geheimbuende_10.webp',
        breite: 953,
        hoehe: 715,
        text: 'Das Haus der Verbindung in New Haven, das „Tomb“ genannt wird.',
        herkunft: 'BoolaBoola2, Wikimedia Commons, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Yale_Skull_and_Bones_facade_from_angle.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Skull and Bones',
        'https://en.wikipedia.org/wiki/Skull_and_Bones',
      ),
    ],
    weiter: [
      ArtikelVerweis(
        'Die ausführliche Akte zu Skull & Bones',
        'akte:geheimbuende_skull',
      ),
      ArtikelVerweis('Bohemian Grove', 'artikel:mat_018'),
    ],
  ),
  'mat_029': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_029.webp',
        breite: 1216,
        hoehe: 906,
        text: 'Der Zerstörer USS Maddox Anfang der 1960er Jahre.',
        herkunft: 'US Navy, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:USS_Maddox_(DD-731)_underway_at_sea,_circa_the_early_1960s_(NH_97900).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'National Security Archive: Die Akten der NSA zum Golf von Tonkin',
        'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB132/press20051201.htm',
      ),
      AktenQuelle(
        'Nationalarchiv der USA: Tonkin-Resolution von 1964',
        'https://www.archives.gov/milestone-documents/tonkin-gulf-resolution',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Gulf of Tonkin incident',
        'https://en.wikipedia.org/wiki/Gulf_of_Tonkin_incident',
      ),
    ],
    weiter: [
      ArtikelVerweis('Die USS Liberty', 'artikel:mat_030'),
      ArtikelVerweis('Operation Northwoods', 'artikel:mat_002'),
    ],
  ),
  'mat_030': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_030.webp',
        breite: 1216,
        hoehe: 910,
        text:
            'Ein Hubschrauber über der beschädigten USS Liberty im Juni 1967.',
        herkunft: 'US Navy, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:SH-3A_Sea_King_hovers_over_the_damaged_USS_Liberty_(AGTR-5)_on_8_June_1967_(USN_1123118).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): USS Liberty incident',
        'https://en.wikipedia.org/wiki/USS_Liberty_incident',
      ),
    ],
    weiter: [
      ArtikelVerweis('Der Golf von Tonkin', 'artikel:mat_029'),
    ],
  ),
  'mat_031': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_031.webp',
        breite: 829,
        hoehe: 1216,
        text: 'Das zerstörte Murrah-Gebäude in Oklahoma City im April 1995.',
        herkunft:
            'Preston Chasteen, US Air Force, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Oklahomacitybombing-DF-ST-98-01356.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'FBI: Oklahoma City Bombing',
        'https://www.fbi.gov/history/famous-cases/oklahoma-city-bombing',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Oklahoma City bombing',
        'https://en.wikipedia.org/wiki/Oklahoma_City_bombing',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Oklahoma City bombing conspiracy theories',
        'https://en.wikipedia.org/wiki/Oklahoma_City_bombing_conspiracy_theories',
      ),
    ],
    weiter: [
      ArtikelVerweis('COINTELPRO', 'artikel:mat_003'),
    ],
  ),
  'mat_032': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_032.webp',
        breite: 899,
        hoehe: 1216,
        text:
            'Jonas Salk, der den ersten Impfstoff gegen Kinderlähmung '
            'entwickelte, am Flughafen von Kopenhagen.',
        herkunft: 'SAS Scandinavian Airlines, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Jonas_Salk_candid.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Nationale Akademien der USA: SV40-Verunreinigung und Krebs',
        'https://pubmed.ncbi.nlm.nih.gov/25057632/',
      ),
      AktenQuelle(
        'Studie von 2001: Sterblichkeit 35 Jahre nach der Impfung',
        'https://pubmed.ncbi.nlm.nih.gov/11720463/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Polio-Impfstoff',
        'https://en.wikipedia.org/wiki/Polio_vaccine',
      ),
      AktenQuelle(
        'Wikipedia (englisch): SV40',
        'https://en.wikipedia.org/wiki/SV40',
      ),
    ],
    weiter: [
      ArtikelVerweis(
        'Impfungen: anerkannte Schäden und große Studien',
        'akte:pharma_impfungen',
      ),
      ArtikelVerweis('Tuskegee', 'artikel:mat_020'),
      ArtikelVerweis('Wie prüfe ich eine Behauptung?', 'artikel:mat_050'),
    ],
  ),
  'mat_033': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_033.webp',
        breite: 522,
        hoehe: 715,
        text: 'Abraham Flexner, der Verfasser des Berichts von 1910.',
        herkunft: 'W. M. Hollinger, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Picture_of_Abraham_Flexner.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Der Flexner-Bericht von 1910 im Original',
        'https://archive.org/details/medicaleducation00flexiala',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Flexner Report',
        'https://en.wikipedia.org/wiki/Flexner_Report',
      ),
    ],
    weiter: [
      ArtikelVerweis('Royal Rife', 'artikel:mat_034'),
    ],
  ),
  'mat_034': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_034.webp',
        breite: 960,
        hoehe: 1047,
        text: 'Royal Rife in seinem Labor, November 1929.',
        herkunft: 'Fotograf unbekannt, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Royal_Raymond_Rife_in_his_Lab_-_November_1929.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Royal Rife',
        'https://en.wikipedia.org/wiki/Royal_Rife',
      ),
    ],
    weiter: [
      ArtikelVerweis('Die Akte Royal Rife', 'akte:tesla_rife'),
      ArtikelVerweis(
        'Rockefeller, Flexner und die moderne Medizin',
        'artikel:mat_033',
      ),
      ArtikelVerweis('Klang, 432 Hertz und Solfeggio', 'artikel:ene_037'),
    ],
  ),
  'mat_035': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_035.webp',
        breite: 1216,
        hoehe: 1066,
        text:
            'Strom aus einer Batterie zerlegt Wasser in Wasserstoff und '
            'Sauerstoff. Dafür braucht man mehr Energie, als man später '
            'zurückbekommt.',
        herkunft: 'Rhetos, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Wasserzersetzer_(Firma_LCEM).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Patent US 4,936,961 von Stanley Meyer (1990)',
        'https://patents.google.com/patent/US4936961A/en',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Stanley Meyer\'s water fuel cell',
        'https://en.wikipedia.org/wiki/Stanley_Meyer%27s_water_fuel_cell',
      ),
    ],
    weiter: [
      ArtikelVerweis('Stanley Meyer vor Gericht', 'akte:tesla_meyer'),
      ArtikelVerweis('Eugene Mallove und die kalte Fusion', 'artikel:mat_036'),
      ArtikelVerweis('Nikola Tesla', 'artikel:mat_007'),
    ],
  ),
  'mat_036': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_036.webp',
        breite: 960,
        hoehe: 637,
        text:
            'Schweres Wasser des Herstellers Norsk Hydro in einer '
            'zugeschmolzenen Glasampulle. Solches schwere Wasser brauchten '
            'auch Fleischmann und Pons für ihren Versuch.',
        herkunft: 'Alchemist-hp, Freie Kunst Lizenz (FAL), Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Deuterium_oxide_Norsk.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Eugene Mallove',
        'https://en.wikipedia.org/wiki/Eugene_Mallove',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Cold fusion',
        'https://en.wikipedia.org/wiki/Cold_fusion',
      ),
    ],
    weiter: [
      ArtikelVerweis('Stanley Meyer und das Wasserauto', 'artikel:mat_035'),
    ],
  ),
  'mat_037': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_037.webp',
        breite: 1216,
        hoehe: 827,
        text:
            'Das Eccles-Gebäude in Washington, der Sitz der amerikanischen '
            'Notenbank.',
        herkunft: 'Federal Reserve, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Eccles_Building_(26088200676).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Federal Reserve: Wem gehört die Federal Reserve?',
        'https://www.federalreserve.gov/faqs/about_14986.htm',
      ),
      AktenQuelle(
        'Federal Reserve History: Das Treffen auf Jekyll Island',
        'https://www.federalreservehistory.org/essays/jekyll-island-conference',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Federal Reserve',
        'https://en.wikipedia.org/wiki/Federal_Reserve',
      ),
    ],
    weiter: [
      ArtikelVerweis('Titanic und die Bankiers', 'artikel:mat_039'),
      ArtikelVerweis('Der Council on Foreign Relations', 'artikel:mat_027'),
    ],
  ),
  'mat_038': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_038.webp',
        breite: 800,
        hoehe: 596,
        text: 'Das Gelände der Einheit 731 bei Harbin.',
        herkunft: 'Fotograf unbekannt, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Unit_731_Complex.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Nationalarchiv der USA: Akten zu japanischen Kriegsverbrechen',
        'https://www.archives.gov/iwg/japanese-war-crimes',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Unit 731',
        'https://en.wikipedia.org/wiki/Unit_731',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Khabarovsk war crimes trials',
        'https://en.wikipedia.org/wiki/Khabarovsk_war_crimes_trials',
      ),
    ],
    weiter: [
      ArtikelVerweis('Operation Paperclip', 'artikel:mat_019'),
      ArtikelVerweis('Tuskegee', 'artikel:mat_020'),
    ],
  ),
  'mat_039': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_039.webp',
        breite: 1216,
        hoehe: 745,
        text: 'Die „Titanic“ verlässt am 10. April 1912 Southampton.',
        herkunft:
            'Francis Godolphin Osbourne Stuart, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:RMS_Titanic_3_(cropped_to_ship).jpg',
      ),
      AktenBild(
        datei: 'artikel/mat_039_2.webp',
        breite: 1216,
        hoehe: 832,
        text:
            'Die „Olympic“, das Schwesterschiff, bei ihrer ersten Ankunft in '
            'New York 1911.',
        herkunft: 'Paul Thompson, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Olympic_in_New_York_cropped.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Titanic',
        'https://en.wikipedia.org/wiki/Titanic',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Titanic conspiracy theories',
        'https://en.wikipedia.org/wiki/Titanic_conspiracy_theories',
      ),
    ],
    weiter: [
      ArtikelVerweis('Das Federal Reserve System', 'artikel:mat_037'),
    ],
  ),
  'mat_040': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_040.webp',
        breite: 960,
        hoehe: 543,
        text:
            'Der amerikanische Wasserstoffbombentest Castle Bravo auf dem '
            'Bikini-Atoll am 1. März 1954.',
        herkunft: 'US-Regierung, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Castle_Bravo_005.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Beratender Ausschuss zu Strahlenversuchen an Menschen: '
        'Abschlussbericht, Kapitel 13',
        'https://bioethicsarchive.georgetown.edu/achre/final/chap13_2.html',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Project SUNSHINE',
        'https://en.wikipedia.org/wiki/Project_SUNSHINE',
      ),
    ],
    weiter: [
      ArtikelVerweis('Tuskegee', 'artikel:mat_020'),
      ArtikelVerweis('MK-Ultra', 'artikel:mat_001'),
    ],
  ),
  'mat_041': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_041.webp',
        breite: 960,
        hoehe: 587,
        text:
            'Der Telegraph Hill in San Francisco mit dem Coit Tower. In dieser '
            'Gegend lag die Wohnung der CIA.',
        herkunft: 'John Curley, CC BY 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:TelegraphHillbyJohnCurley.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Operation Midnight Climax',
        'https://en.wikipedia.org/wiki/Operation_Midnight_Climax',
      ),
    ],
    weiter: [
      ArtikelVerweis('MK-Ultra', 'artikel:mat_001'),
      ArtikelVerweis(
        'Die Akte MK-Ultra mit Dokumenten',
        'akte:massenlenkung_mkultra',
      ),
    ],
  ),
  'mat_042': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_042.webp',
        breite: 1216,
        hoehe: 761,
        text:
            'Straßenbahnen der Pacific Electric warten 1956 auf Terminal '
            'Island bei Los Angeles auf die Verschrottung.',
        herkunft: 'Los Angeles Times, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Pacific-Electric-Red-Cars-Awaiting-Destruction.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): General Motors streetcar conspiracy',
        'https://en.wikipedia.org/wiki/General_Motors_streetcar_conspiracy',
      ),
    ],
    weiter: [
      ArtikelVerweis('Das Federal Reserve System', 'artikel:mat_037'),
    ],
  ),
  'mat_043': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_043.webp',
        breite: 951,
        hoehe: 1216,
        text: 'Edwin Drake, der 1859 in Titusville nach Öl bohrte.',
        herkunft: 'Urheber unbekannt, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Edwindrake.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Abiogenic petroleum origin',
        'https://en.wikipedia.org/wiki/Abiogenic_petroleum_origin',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Peak oil',
        'https://en.wikipedia.org/wiki/Peak_oil',
      ),
      AktenQuelle(
        'NASA: Der Saturnmond Titan',
        'https://science.nasa.gov/saturn/moons/titan/',
      ),
    ],
    weiter: [
      ArtikelVerweis('Stanley Meyer und das Wasserauto', 'artikel:mat_035'),
    ],
  ),
  'mat_044': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_044.webp',
        breite: 833,
        hoehe: 625,
        text: 'Die Tür zu Raum 641A, fotografiert von Mark Klein.',
        herkunft: 'Mark Klein, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Room_641A_exterior.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Electronic Frontier Foundation: Hepting gegen AT&T',
        'https://www.eff.org/cases/hepting',
      ),
      AktenQuelle(
        'Electronic Frontier Foundation: Jewel gegen NSA',
        'https://www.eff.org/cases/jewel',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Room 641A',
        'https://en.wikipedia.org/wiki/Room_641A',
      ),
    ],
    weiter: [
      ArtikelVerweis('Prism', 'artikel:mat_045'),
      ArtikelVerweis('Wie mit Daten gelenkt wird', 'akte:massenlenkung_daten'),
    ],
  ),
  'mat_045': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_045.webp',
        breite: 500,
        hoehe: 375,
        text:
            'Folie der NSA, die Edward Snowden 2013 weitergab. Links stehen '
            'die Firmen, rechts die Arten von Daten.',
        herkunft: 'NSA, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:PRISM_Collection_Details.jpg',
      ),
      AktenBild(
        datei: 'artikel/mat_045_2.webp',
        breite: 626,
        hoehe: 834,
        text: 'Edward Snowden in Moskau, Oktober 2013.',
        herkunft: 'TheWikiLeaksChannel, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Edward_Snowden_2013-10-9_(1)_(cropped).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'The Guardian, 6. Juni 2013 (Glenn Greenwald, Ewen MacAskill)',
        'https://www.theguardian.com/world/2013/jun/06/us-tech-giants-nsa-data',
      ),
      AktenQuelle(
        'Wikipedia (englisch): PRISM',
        'https://en.wikipedia.org/wiki/PRISM',
      ),
    ],
    weiter: [
      ArtikelVerweis('Raum 641A', 'artikel:mat_044'),
      ArtikelVerweis('Wie mit Daten gelenkt wird', 'akte:massenlenkung_daten'),
    ],
  ),
  'mat_046': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'akten/versunkene_welten_4.webp',
        breite: 1000,
        hoehe: 758,
        text:
            'Die Karte Tartariae sive Magni Chami Regni typus von Abraham '
            'Ortelius zeigt das Land des Großen Khans von Osteuropa bis Japan.',
        herkunft:
            'Abraham Ortelius, Jan Baptista Vrients, gemeinfrei, Wikimedia '
            'Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Tartariae_sive_Magni_Chami_Regni_t%C3%BFpus._LOC_83690086.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Tartary',
        'https://en.wikipedia.org/wiki/Tartary',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Tartarian Empire',
        'https://en.wikipedia.org/wiki/Tartarian_Empire',
      ),
      AktenQuelle(
        'Wikipedia (englisch): World\'s Columbian Exposition',
        'https://en.wikipedia.org/wiki/World%27s_Columbian_Exposition',
      ),
    ],
    weiter: [
      ArtikelVerweis('Nikola Tesla', 'artikel:mat_007'),
      ArtikelVerweis('Die Bibliothek von Alexandria', 'artikel:mat_047'),
      ArtikelVerweis(
        'Die Akte Tartaria mit den Karten',
        'akte:versunkene_welten_tartaria',
      ),
    ],
  ),
  'mat_047': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_047.webp',
        breite: 960,
        hoehe: 976,
        text:
            'So stellte sich der Zeichner O. Von Corven im 19. Jahrhundert die '
            'Bibliothek vor. Ein Bild aus der Antike gibt es nicht.',
        herkunft: 'O. Von Corven, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Ancientlibraryalex.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Library of Alexandria',
        'https://en.wikipedia.org/wiki/Library_of_Alexandria',
      ),
    ],
    weiter: [
      ArtikelVerweis('Tartaria auf den alten Karten', 'artikel:mat_046'),
    ],
  ),
  'mat_048': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_048.webp',
        breite: 811,
        hoehe: 1216,
        text:
            'Überwachungskameras am Platz des Himmlischen Friedens in Peking, '
            '2009.',
        herkunft: 'Andrey Belenko, CC BY 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Surveillance_camera_at_Tiananmen_Square,_2009.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'MERICS: Chinas Sozialkreditsystem im Jahr 2021',
        'https://merics.org/en/report/chinas-social-credit-system-2021-fragmentation-towards-integration',
      ),
      AktenQuelle(
        'MERICS: Was am Sozialkredit stimmt und was nicht',
        'https://merics.org/en/comment/chinas-social-credit-score-untangling-myth-reality',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Social Credit System',
        'https://en.wikipedia.org/wiki/Social_Credit_System',
      ),
    ],
    weiter: [
      ArtikelVerweis('Prism', 'artikel:mat_045'),
      ArtikelVerweis('Wie mit Daten gelenkt wird', 'akte:massenlenkung_daten'),
    ],
  ),
  'mat_049': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_049.webp',
        breite: 960,
        hoehe: 643,
        text:
            'Das Kongresszentrum in Davos, in dem sich das '
            'Weltwirtschaftsforum trifft, Januar 2005.',
        herkunft: 'World Economic Forum, CC BY-SA 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Flickr_-_World_Economic_Forum_-_Congress_Centre_-_World_Economic_Forum_Annual_Meeting_Davos_2005.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Great Reset',
        'https://en.wikipedia.org/wiki/Great_Reset',
      ),
      AktenQuelle(
        'Wikipedia (englisch): You\'ll own nothing and be happy',
        'https://en.wikipedia.org/wiki/You%27ll_own_nothing_and_be_happy',
      ),
    ],
    weiter: [
      ArtikelVerweis('Die Bilderberg-Konferenz', 'artikel:mat_026'),
      ArtikelVerweis('Wie prüfe ich eine Behauptung?', 'artikel:mat_050'),
    ],
  ),
  'mat_050': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/mat_050.webp',
        breite: 1216,
        hoehe: 900,
        text:
            'Ein Lesegerät für Mikrofilm. Auf solchen Filmen bewahren Archive '
            'alte Zeitungen auf.',
        herkunft:
            'Ianaré Sévi, Lorien Technologies, CC BY-SA 2.5, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Microform_scanner.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Bundeszentrale für politische Bildung: Desinformation',
        'https://www.bpb.de/themen/medien-journalismus/desinformation/',
      ),
      AktenQuelle(
        'CORRECTIV Faktencheck',
        'https://correctiv.org/faktencheck/',
      ),
    ],
    weiter: [
      ArtikelVerweis('Operation Northwoods als Übungsfall', 'artikel:mat_002'),
      ArtikelVerweis(
        'Wer bestimmt, was in der Zeitung steht?',
        'artikel:mat_005',
      ),
      ArtikelVerweis('Der Mandela-Effekt', 'akte:bewusstsein_mandela'),
    ],
  ),
};
