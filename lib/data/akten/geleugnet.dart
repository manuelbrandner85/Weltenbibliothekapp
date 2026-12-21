import 'akten_modell.dart';

// Topics where an authority or company denied something and later confirmed it.
// Every topic carries a filled `wende` with a source that was opened.

const _uMile = AktenQuelle(
  'US-Außenministerium: Der U-2-Zwischenfall 1960',
  'https://history.state.gov/milestones/1953-1960/u2-incident',
);

const _uNsc = AktenQuelle(
  'US-Außenministerium, Aktenband: Der Nationale Sicherheitsrat zum '
      'U-2-Abschuss, Mai 1960',
  'https://history.state.gov/historicaldocuments/frus1958-60v10p1/d147',
);

const _uEis = AktenQuelle(
  'Eisenhower-Bibliothek: Dokumente zum U-2-Zwischenfall',
  'https://www.eisenhowerlibrary.gov/research/online-documents/u-2-spy-pla'
      'ne-incident',
);

const _bMile = AktenQuelle(
  'US-Außenministerium: Die Invasion in der Schweinebucht',
  'https://history.state.gov/milestones/1961-1968/bay-of-pigs',
);

const _bUn = AktenQuelle(
  'US-Außenministerium, Aktenband Kuba: Stevenson vor den Vereinten '
      'Nationen, April 1961',
  'https://history.state.gov/historicaldocuments/frus1961-63v10/d104',
);

const _bStev = AktenQuelle(
  'US-Außenministerium, Aktenband Kuba: Telegramm von Adlai Stevenson, '
      '16. April 1961',
  'https://history.state.gov/historicaldocuments/frus1961-63v10/d105',
);

const _bBundy = AktenQuelle(
  'US-Außenministerium, Aktenband Kuba: Vermerk von McGeorge Bundy, 18. '
      'April 1961',
  'https://history.state.gov/historicaldocuments/frus1961-63v10/d119',
);

const _bChru = AktenQuelle(
  'US-Außenministerium: Briefwechsel Chruschtschow und Kennedy, April 1961',
  'https://history.state.gov/historicaldocuments/frus1961-63v05/d58',
);

const _bNsa = AktenQuelle(
  'National Security Archive: Der Taylor-Bericht zur Schweinebucht',
  'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB29/',
);

const _bMill = AktenQuelle(
  'Miller Center, Universität von Virginia: Epic misadventure',
  'https://millercenter.org/issues-policy/foreign-policy/epic-misadventure',
);

const _tRede = AktenQuelle(
  'Lyndon B. Johnson: Fernsehansprache vom 4. August 1964',
  'https://www.presidency.ucsb.edu/documents/radio-and-television-report-t'
      'he-american-people-following-renewed-aggression-the-gulf',
);

const _tNsa = AktenQuelle(
  'National Security Archive: Freigabe der NSA-Akten zum Golf von Tonkin, '
      '1. Dezember 2005',
  'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB132/press20051201.htm',
);

const _tEss = AktenQuelle(
  'National Security Archive, John Prados: 40 Jahre Tonkin-Zwischenfall',
  'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB132/essay.htm',
);

const _sHans = AktenQuelle(
  'Britisches Unterhaus, Protokoll vom 20. Dezember 1956',
  'https://api.parliament.uk/historic-hansard/commons/1956/dec/20/israel-a'
      'nd-egypt-anglo-french-ultimatum',
);

const _sShl = AktenQuelle(
  'Avi Shlaim: The Protocol of Sèvres, International Affairs, 1997',
  'https://thesevresprotocol.blogspot.de/',
);

const _wNsa = AktenQuelle(
  'National Security Archive: Milzbrand in Swerdlowsk, die Akten',
  'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB61/',
);

const _wPbs = AktenQuelle(
  'PBS Frontline: Der Milzbrand-Ausbruch von 1979',
  'https://www.pbs.org/wgbh/pages/frontline/shows/plague/sverdlovsk/',
);

const _hDok = AktenQuelle(
  '1000 Schlüsseldokumente: Hitler-Stalin-Pakt mit Geheimem Zusatzprotokoll',
  'https://www.1000dokumente.de/index.html?c=dokument_ru&dokument=0025_pak'
      '&l=de',
);

const _kMos = AktenQuelle(
  'The Moscow Times: Der 13. April 1990',
  'https://www.themoscowtimes.com/2019/04/13/on-this-day-april-13-1990-a65218',
);

const _kHoo = AktenQuelle(
  'Hoover Institution: Remembering Katyn',
  'https://www.hoover.org/research/remembering-katyn',
);

const _kNar = AktenQuelle(
  'US-Nationalarchiv: Akten zum Massaker von Katyn',
  'https://www.archives.gov/research/foreign-policy/katyn-massacre',
);

const _kImt = AktenQuelle(
  'Nürnberger Prozess, Protokoll vom 14. Februar 1946',
  'https://avalon.law.yale.edu/imt/02-14-46.asp',
);

const _cKing = AktenQuelle(
  'Stanford, King Institute: Das FBI und Martin Luther King',
  'https://kinginstitute.stanford.edu/federal-bureau-investigation-fbi',
);

const _cSen = AktenQuelle(
  'US-Senat, Church-Ausschuss: Abschlussbericht, Buch III, 1976',
  'https://archive.org/stream/finalreportofsel03unit/finalreportofsel03uni'
      't_djvu.txt',
);

const _cEff = AktenQuelle(
  'Electronic Frontier Foundation: Der Brief des FBI an King, 2014',
  'https://www.eff.org/deeplinks/2014/11/fbis-suicide-letter-dr-martin-lut'
      'her-king-jr-and-dangers-unchecked-surveillance',
);

const _nRede = AktenQuelle(
  'Richard Nixon: Fragerunde mit Zeitungsredakteuren, 17. November 1973',
  'https://www.presidency.ucsb.edu/documents/question-and-answer-session-t'
      'he-annual-convention-the-associated-press-managing-editors',
);

const _nTape = AktenQuelle(
  'Nixon-Bibliothek: Abschrift des Tonbands vom 23. Juni 1972',
  'https://www.nixonlibrary.gov/sites/default/files/forresearchers/find/ta'
      'pes/watergate/wspf/741-002.pdf',
);

const _nList = AktenQuelle(
  'Nixon-Bibliothek: Die Tonbänder aus dem Watergate-Verfahren',
  'https://www.nixonlibrary.gov/watergate-trial-tapes',
);

const _iNov = AktenQuelle(
  'Ronald Reagan: Fernsehansprache vom 13. November 1986',
  'https://www.reaganlibrary.gov/archives/speech/address-nation-iran-arms-'
      'and-contra-aid-controversy-november-13-1986',
);

const _iMar = AktenQuelle(
  'Ronald Reagan: Fernsehansprache vom 4. März 1987',
  'https://www.presidency.ucsb.edu/documents/address-the-nation-the-iran-a'
      'rms-and-contra-aid-controversy-0',
);

const _iWal = AktenQuelle(
  'Sonderermittler Lawrence Walsh: Abschlussbericht, Zusammenfassung',
  'https://irp.fas.org/offdocs/walsh/execsum.htm',
);

const _qPow = AktenQuelle(
  'Colin Powell: Rede vor dem UN-Sicherheitsrat, 5. Februar 2003',
  'https://georgewbush-whitehouse.archives.gov/news/releases/2003/02/20030'
      '205-1.html',
);

const _qGua = AktenQuelle(
  'The Guardian: Überläufer gibt Lügen zu, 15. Februar 2011',
  'https://www.theguardian.com/world/2011/feb/15/defector-admits-wmd-lies-'
      'iraq-war',
);

const _qKom = AktenQuelle(
  'US-Kommission zu Massenvernichtungswaffen: Bericht an den Präsidenten, 2005',
  'https://govinfo.library.unt.edu/wmd/report/wmd_report.pdf',
);

const _qNsa = AktenQuelle(
  'National Security Archive: Die Akte Curveball',
  'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB234/index.htm',
);

const _xAnh = AktenQuelle(
  'US-Senat, Geheimdienstausschuss: Anhörung vom 12. März 2013',
  'https://www.congress.gov/113/chrg/CHRG-113shrg82721/CHRG-113shrg82721.htm',
);

const _xGua = AktenQuelle(
  'The Guardian: Die NSA sammelt Telefondaten von Millionen, 6. Juni 2013',
  'https://www.theguardian.com/world/2013/jun/06/nsa-phone-records-verizon'
      '-court-order',
);

const _yAnh = AktenQuelle(
  'PBS Frontline: Protokoll der Tabak-Anhörung vom 14. April 1994',
  'https://www.pbs.org/wgbh/pages/frontline/shows/settlement/timelines/apr'
      'il942.html',
);

const _yDoj = AktenQuelle(
  'US-Justizministerium: Das Verfahren gegen die Tabakkonzerne',
  'https://www.justice.gov/civil/case-4',
);

const _yLun = AktenQuelle(
  'American Lung Association: Die gerichtlich verordneten Anzeigen, 2017',
  'https://www.lung.org/media/press-releases/tobacco-company-corrective-st'
      'atements',
);

const _vDoj = AktenQuelle(
  'US-Justizministerium: Vereinbarung mit der Volkswagen AG und '
      'Sachverhalt, Januar 2017',
  'https://www.justice.gov/opa/press-release/file/924436/download',
);

const _vEpa = AktenQuelle(
  'US-Umweltbehörde EPA: Der Fall Volkswagen',
  'https://www.epa.gov/vw/learn-about-volkswagen-violations',
);

const _rUn = AktenQuelle(
  'Vereinte Nationen: Schiedsspruch im Fall Rainbow Warrior, 1986',
  'https://legal.un.org/riaa/cases/vol_XIX/199-221.pdf',
);

const _rGre = AktenQuelle(
  'Greenpeace Neuseeland: Der Anschlag auf die Rainbow Warrior',
  'https://www.greenpeace.org/aotearoa/about/our-history/bombing-of-the-ra'
      'inbow-warrior/',
);

const _lIdf = AktenQuelle(
  'Archiv der israelischen Armee: Die Lawon-Affäre',
  'https://archives.mod.gov.il/sites/English/Exhibitions/Pages/The-Lavon-a'
      'ffair.aspx',
);

const _lJew = AktenQuelle(
  'The Jewish Press: Das Erbe der Operation Susannah',
  'https://jewishpress.com/the-disturbing-legacy-of-operation-susannah-and'
      '-the-lavon-affair/',
);

const _lJta = AktenQuelle(
  'Jewish Telegraphic Agency: Ministerausschuss zur Affäre von 1954',
  'https://www.jta.org/archive/israel-ministerial-probe-begun-into-shamefu'
      'l-affair-of-1954',
);

const _lSta = AktenQuelle(
  'Universität Stanford, Leonard Weiss: The Lavon Affair, 2013',
  'https://cisac.fsi.stanford.edu/node/27104',
);

const _eTaz = AktenQuelle(
  'taz: Niedersachsen vor 43 Jahren',
  'https://taz.de/Niedersachsen-vor-43-Jahren/!5804723/',
);

const _eTaz87 = AktenQuelle(
  'taz vom 25. April 1987: Celler Loch war Albrechts Alleingang',
  'https://taz.de/Celler-Loch-war-Albrechts-Alleingang/!1867178/',
);

const _eBt = AktenQuelle(
  'Bundestag, Drucksache 10/5426: Antrag auf einen '
      'Untersuchungsausschuss, 30. April 1986',
  'https://dserver.bundestag.de/btd/10/054/1005426.pdf',
);

const _dBt = AktenQuelle(
  'Bundestag, Drucksache 17/7400: Bericht des '
      'Kunduz-Untersuchungsausschusses, 2011',
  'https://dserver.bundestag.de/btd/17/074/1707400.pdf',
);

const _dPl = AktenQuelle(
  'Bundestag, Plenarprotokoll 17/7 vom 26. November 2009',
  'https://dserver.bundestag.de/btp/17/17007.pdf',
);

const _jWid = AktenQuelle(
  'Widgery-Bericht, April 1972 (Archiv CAIN, Universität Ulster)',
  'https://cain.ulster.ac.uk/hmso/widgery.htm',
);

const _jCam = AktenQuelle(
  'Britische Regierung: Erklärung von David Cameron, 15. Juni 2010',
  'https://www.gov.uk/government/news/pm-statement-on-saville-inquiry',
);

const _jSav = AktenQuelle(
  'Bericht der Bloody-Sunday-Untersuchung, 2010',
  'https://www.gov.uk/government/publications/report-of-the-bloody-sunday-'
      'inquiry',
);

const _aEgmr = AktenQuelle(
  'Europäischer Gerichtshof für Menschenrechte: Übersicht zu geheimen '
      'Haftorten (englisch)',
  'https://www.echr.coe.int/documents/d/echr/FS_Secret_detention_ENG',
);

const _aGua = AktenQuelle(
  'The Guardian: Rice zu den Gefangenenflügen, 6. Dezember 2005',
  'https://www.theguardian.com/world/2005/dec/06/usa.politics',
);

const _aBush = AktenQuelle(
  'George W. Bush: Rede vom 6. September 2006',
  'https://georgewbush-whitehouse.archives.gov/news/releases/2006/09/20060'
      '906-3.html',
);

const _aSen = AktenQuelle(
  'US-Senat: Bericht zum Haft- und Verhörprogramm der CIA, 2014',
  'https://www.govinfo.gov/content/pkg/CRPT-113srpt288/pdf/CRPT-113srpt288.pdf',
);

const _pEpa4 = AktenQuelle(
  'US-Umweltbehörde EPA: Verfahren gegen DuPont, 8. Juli 2004',
  'https://www.epa.gov/archive/epapages/newsroom_archive/newsreleases/afdc'
      '5785fd9ee05585256ecb00522cee.html',
);

const _pEpa5 = AktenQuelle(
  'US-Umweltbehörde EPA: Vergleich mit DuPont, 14. Dezember 2005',
  'https://www.epa.gov/archive/epapages/newsroom_archive/newsreleases/fdcb'
      '2f665cac66bb852570d7005d6665.html',
);

const _pMemo = AktenQuelle(
  'US-Umweltbehörde EPA: Begründung des Vergleichs, 2005',
  'https://www.epa.gov/sites/production/files/2013-08/documents/eabmemodup'
      'ontpfoasettlement121405.pdf',
);

const _pWas = AktenQuelle(
  'US-Umweltbehörde EPA: Trinkwasser am Werk Washington Works',
  'https://www.epa.gov/enforcement/ei-dupont-de-nemours-and-company-pfoa-s'
      'ettlements',
);

const _nStat = AktenQuelle(
  'Richard Nixon: Erklärung zu den Tonbändern, 5. August 1974',
  'https://www.presidency.ucsb.edu/documents/statement-announcing-availabi'
      'lity-additional-transcripts-presidential-tape-recordings',
);

const _nRuek = AktenQuelle(
  'Richard Nixon: Ansprache zum Rücktritt, 8. August 1974',
  'https://www.presidency.ucsb.edu/documents/address-the-nation-announcing'
      '-decision-resign-the-office-president-the-united-states',
);

const _xCbs = AktenQuelle(
  'CBS News: Der Geheimdienstchef entschuldigt sich, 2. Juli 2013',
  'https://www.cbsnews.com/news/intel-chief-apologizes-for-erroneous-answe'
      'r-on-nsa-data/',
);

const _jCain = AktenQuelle(
  'Archiv CAIN, Universität Ulster: Bloody Sunday im Überblick',
  'https://cain.ulster.ac.uk/events/bsunday/sum.htm',
);

const _bGeleugnet1 = AktenBild(
  datei: 'akten/geleugnet_1.webp',
  breite: 1280,
  hoehe: 871,
  text:
      'Das Geheime Zusatzprotokoll vom 23. August 1939. In der Sowjetunion '
      'galt dieses Papier lange als Fälschung.',
  herkunft: 'ThoralfSchade, CC BY-SA 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Hitler_Stalin_Pakt_Geheimes_Zus'
      'atzprotokoll.jpg',
);

const _bGeleugnet2 = AktenBild(
  datei: 'akten/geleugnet_2.webp',
  breite: 968,
  hoehe: 1400,
  text:
      'Seite aus dem Moskauer Archiv zum Beschluss vom März 1940. Das Papier '
      'blieb jahrzehntelang geheim.',
  herkunft: 'NKWD der Sowjetunion, 5. März 1940, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Katyn_-_decision_of_massacre_p3'
      '.jpg',
);

const _bGeleugnet3 = AktenBild(
  datei: 'akten/geleugnet_3.webp',
  breite: 1280,
  hoehe: 995,
  text:
      'Boris Jelzin mit George Bush und Barbara Bush am Weißen Haus, Juni '
      '1992. Wenige Monate vorher hatte er Bush gesagt, dass die Vorwürfe '
      'stimmten.',
  herkunft: 'David Valdez, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:President_and_Mrs._Bush_show_Ru'
      'ssian_President_Boris_Yeltsin_the_South_Grounds_of_the_White_House_and_'
      'stop_at_the..._-_NARA_-_186451.jpg',
);

const _bGeleugnet4 = AktenBild(
  datei: 'akten/geleugnet_4.webp',
  breite: 1280,
  hoehe: 941,
  text:
      'Brennende Öltanks am Suezkanal bei Port Said, aufgenommen am 5. '
      'November 1956 beim britisch-französischen Angriff.',
  herkunft: 'Fleet Air Arm (britische Marine), gemeinfrei, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Port_Said_from_air.jpg',
);

const _bGeleugnet5 = AktenBild(
  datei: 'akten/geleugnet_5.webp',
  breite: 933,
  hoehe: 1400,
  text:
      'Pinchas Lawon, 1954 Verteidigungsminister Israels. Er bestritt, von '
      'der Aktion gewusst zu haben.',
  herkunft: 'Théodore Brauner, gemeinfrei, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Pinhas_Lavon.jpg',
);

const _bGeleugnet6 = AktenBild(
  datei: 'akten/geleugnet_6.webp',
  breite: 1280,
  hoehe: 978,
  text:
      'Eine U-2 mit erfundenen Kennzeichen der NASA. Sie sollte im Mai 1960 '
      'die Geschichte vom Wetterflug stützen.',
  herkunft: 'NASA, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:U-2_Spy_Plane_With_Fictitious_N'
      'ASA_Markings_-_GPN-2000-000112.jpg',
);

const _bGeleugnet7 = AktenBild(
  datei: 'akten/geleugnet_7.webp',
  breite: 1000,
  hoehe: 727,
  text:
      'John F. Kennedy begrüßt am 29. Dezember 1962 Mitglieder der Brigade '
      '2506, die er in den Kampf geschickt hatte.',
  herkunft: 'Cecil Stoughton, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Kennedy_greet_2506_Brigade_(196'
      '2-12-29).jpg',
);

const _bGeleugnet8 = AktenBild(
  datei: 'akten/geleugnet_8.webp',
  breite: 1280,
  hoehe: 947,
  text:
      'Ein nordvietnamesisches Torpedoboot unter Beschuss des Zerstörers '
      'Maddox am 2. August 1964. Dieser erste Angriff fand statt, der zweite '
      'nicht.',
  herkunft: 'U.S. Navy, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:North_Vietnamese_P-4_under_fire'
      '_from_USS_Maddox_(2_August_1964).jpg',
);

const _bGeleugnet9 = AktenBild(
  datei: 'akten/geleugnet_9.webp',
  breite: 1280,
  hoehe: 854,
  text:
      'Martin Luther King bei Präsident Lyndon B. Johnson im Weißen Haus, 18. '
      'März 1966. Zu dieser Zeit lief das geheime Programm des FBI noch.',
  herkunft: 'Yoichi Okamoto, Weißes Haus, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Martin_Luther_King,_Jr._and_Lyn'
      'don_Johnson_2.jpg',
);

const _bGeleugnet10 = AktenBild(
  datei: 'akten/geleugnet_10.webp',
  breite: 1280,
  hoehe: 956,
  text:
      'Ein Tonbandgerät aus dem Oval Office. Mit solchen Geräten zeichnete '
      'Nixon seine eigenen Gespräche auf.',
  herkunft: 'Unbekannter Fotograf, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Tape_recorder_from_President_Ni'
      'xon\'s_Oval_Office.jpg',
);

const _bGeleugnet11 = AktenBild(
  datei: 'akten/geleugnet_11.webp',
  breite: 1280,
  hoehe: 1277,
  text:
      'Ronald Reagan am 4. März 1987 im Oval Office, bei der Rede, in der er '
      'seine frühere Aussage zurücknahm.',
  herkunft: 'Fotostab des Weißen Hauses, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:President_Ronald_Reagan_making_'
      'an_address_to_the_nation_on_the_Iran-Contra_Controversy_in_Oval_Office_'
      '(cropped).jpg',
);

const _bGeleugnet12 = AktenBild(
  datei: 'akten/geleugnet_12.webp',
  breite: 1280,
  hoehe: 552,
  text: 'Die Justizvollzugsanstalt in Celle, aufgenommen 2022.',
  herkunft: 'Torbenbrinker, CC BY-SA 4.0, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:CelleWerck-UndZuchthaus2.jpg',
);

const _bGeleugnet13 = AktenBild(
  datei: 'akten/geleugnet_13.webp',
  breite: 1280,
  hoehe: 849,
  text:
      'Die Rainbow Warrior am 2. März 1981 im Hafen von Amsterdam, vier Jahre '
      'vor ihrer Versenkung.',
  herkunft: 'Hans van Dijk for Anefo, CC0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:RainbowWarriorAmsterdam1981.jpg',
);

const _bGeleugnet14 = AktenBild(
  datei: 'akten/geleugnet_14.webp',
  breite: 1280,
  hoehe: 1061,
  text:
      'Transparent und Kreuze, die Angehörige beim jährlichen Gedenkmarsch in '
      'Derry tragen, 2007. Darauf stehen die Namen der Opfer.',
  herkunft: 'SeanMack, CC BY 3.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Bloody_Sunday_Banner_and_Crosse'
      's.jpg',
);

const _bGeleugnet15 = AktenBild(
  datei: 'akten/geleugnet_15.webp',
  breite: 600,
  hoehe: 450,
  text:
      'Folie aus der Rede vor den Vereinten Nationen: angebliche rollende '
      'Biowaffenlabore. Der Zeuge dafür hatte sie erfunden.',
  herkunft:
      'US-Außenministerium, 5. Februar 2003, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Powell_UN_Iraq_presentation,_al'
      'leged_Mobile_Production_Facilities.jpg',
);

const _bGeleugnet16 = AktenBild(
  datei: 'akten/geleugnet_16.webp',
  breite: 1140,
  hoehe: 752,
  text:
      'Eingezäunter See bei Stare Kiejkuty in Polen, 2008. Zwei frühere '
      'Gefangene gaben an, in der Anlage dort von der CIA festgehalten worden '
      'zu sein.',
  herkunft: 'mamik, CC BY-SA 3.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Stare_Kiejkuty_-_fotopolska.eu_'
      '(121752).jpg',
);

const _bGeleugnet17 = AktenBild(
  datei: 'akten/geleugnet_17.webp',
  breite: 1280,
  hoehe: 853,
  text:
      'Das Datenzentrum der NSA in Utah, fotografiert am 27. Juni 2014 aus '
      'einem Luftschiff.',
  herkunft:
      'Parker Higgins (Electronic Frontier Foundation), CC0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:EFF_photograph_of_NSA\'s_Utah_D'
      'ata_Center.jpg',
);

const _bGeleugnet18 = AktenBild(
  datei: 'akten/geleugnet_18.webp',
  breite: 1280,
  hoehe: 852,
  text:
      'Ein Kampfflugzeug vom Typ F-15E über Afghanistan im November 2008. Ein '
      'Flugzeug dieses Typs warf die Bomben bei Kunduz ab.',
  herkunft: 'Aaron Allmon, US-Luftwaffe, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:F-15E_-_Controlling_The_Sky.JPG',
);

const _bGeleugnet19 = AktenBild(
  datei: 'akten/geleugnet_19.webp',
  breite: 1166,
  hoehe: 792,
  text:
      'Generalstaatsanwälte mehrerer US-Staaten geben am 20. Juni 1997 eine '
      'Einigung mit der Tabakindustrie bekannt.',
  herkunft: 'Scott J. Ferrell, gemeinfrei, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:State_AGs_Tobacco.png',
);

const _bGeleugnet20 = AktenBild(
  datei: 'akten/geleugnet_20.webp',
  breite: 1280,
  hoehe: 560,
  text:
      'Einfahrt zum Werk Washington Works in West Virginia, 2014. Hier wurde '
      'PFOA jahrzehntelang verwendet.',
  herkunft: 'Snoopywv, CC BY-SA 3.0, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Dupont_Washington_Works.JPG',
);

const _bGeleugnet21 = AktenBild(
  datei: 'akten/geleugnet_21.webp',
  breite: 1280,
  hoehe: 853,
  text:
      'Ein VW Golf TDI auf der Automesse in Washington, Januar 2010. '
      'Volkswagen warb damals mit sauberem Diesel.',
  herkunft:
      'Mario Roberto Durán Ortiz (Mariordo), CC BY-SA 3.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:VW_Golf_TDI_Clean_Diesel_WAS_20'
      '10_8982.JPG',
);

const geleugnetBereich = AktenBereich(
  id: 'geleugnet',
  titel: 'Erst geleugnet, dann bestätigt',
  kurz:
      '21 Fälle, in denen Regierungen, Geheimdienste oder Konzerne etwas '
      'abstritten oder verschwiegen und es später zugeben mussten.',
  einleitung:
      'Nicht jede Vermutung stimmt. Aber manche stimmte, und die Zuständigen '
      'wussten es. Hier findest du nur Fälle, bei denen am Ende eine Akte, '
      'ein Gericht, ein Ausschuss oder ein Geständnis steht. Zu jedem Fall '
      'siehst du, wer wann was bestritt und wer es wann bestätigte. Oft lagen '
      'dazwischen Jahre, manchmal ein halbes Jahrhundert.',
  foto: 'assets/images/tools/materie_faelle.webp',
  hinweis:
      'Ein bestätigter Fall beweist nicht den nächsten. Er zeigt nur, dass '
      'Nachfragen sich lohnt und welche Belege am Ende gezählt haben.',
  themen: [
    AktenThema(
      id: 'geleugnet_pakt',
      titel: 'Das geheime Zusatzprotokoll von 1939',
      zeit: '1939 bis 1989',
      kurz:
          'Hitler und Stalin teilten Osteuropa auf dem Papier auf. Die '
          'sowjetische Seite nannte das Papier jahrzehntelang eine Fälschung.',
      titelbild: _bGeleugnet1,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Am 23. August 1939 schlossen Deutschland und die Sowjetunion einen '
          'Nichtangriffsvertrag. Den Vertrag konnte jeder lesen. Verschwiegen '
          'wurde der Anhang: ein Geheimes Zusatzprotokoll, das den Osten '
          'Europas in Interessensphären teilte. Wenige Wochen später rückte '
          'die Wehrmacht von Westen und die Rote Armee von Osten in Polen '
          'ein. Im Westen war das Protokoll seit 1945 bekannt. Allerdings '
          'hatten die Amerikaner nur eine Kopie erbeutet. Das Original lag, '
          'wie man heute weiß, unter Verschluss in Moskau. Öffentlich '
          'zugegeben wurde es dort bis 1989 nicht.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Die sowjetische Geschichtswissenschaft bezeichnete das Protokoll '
          'lange Zeit als Fälschung. Der Vertrag selbst wurde als '
          'Schutzmaßnahme gegen einen drohenden deutschen Angriff '
          'dargestellt. Ihr stärkstes Argument war die Beweislage: Es gab im '
          'Westen nur eine Kopie, kein Original. Erst unter Gorbatschow '
          'durfte offen darüber gesprochen werden. 1989 setzte sich in der '
          'Sowjetunion eine amtliche Neubewertung durch, die die Echtheit '
          'bestätigte. Für Estland, Lettland und Litauen war das mehr als '
          'Geschichte. Es beschleunigte ihre Loslösung von Moskau.',
      wende: AktenWende(
        geleugnetWann: '1945 bis 1989',
        geleugnet:
            'Die sowjetische Geschichtswissenschaft nannte das Geheime '
            'Zusatzprotokoll eine Fälschung.',
        bestaetigtWann: '1989',
        bestaetigt:
            'Eine amtliche Neubewertung in der Sowjetunion bestätigte die '
            'Echtheit des Protokolls.',
        quelle: _hDok,
      ),
      stationen: [
        AktenStation(
          '23. August 1939',
          'Der Vertrag wird mit dem geheimen Zusatz unterschrieben.',
        ),
        AktenStation(
          '17. September 1939',
          'Die Rote Armee marschiert in den Osten Polens ein.',
        ),
        AktenStation(
          '28. September 1939',
          'Ein zweiter Vertrag regelt die Teilung Polens.',
        ),
        AktenStation(
          '1945',
          'Eine Kopie des Protokolls wird im Westen bekannt.',
        ),
        AktenStation(
          '1989',
          'Die Sowjetunion bestätigt amtlich die Echtheit.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Was abgesprochen war',
          'Das Papier skizzierte, welche Gebiete zur deutschen und welche '
              'zur sowjetischen Seite gehören sollten. Am 17. September 1939 '
              'besetzten sowjetische Truppen den Osten Polens, so wie es '
              'abgesprochen war. Am 28. September folgte ein Grenz- und '
              'Freundschaftsvertrag, wieder mit geheimen Zusätzen. Er '
              'besiegelte die Teilung Polens.',
          quellen: [_hDok],
        ),
        AktenAbschnitt(
          'Der Streit ist nicht vorbei',
          'Die Dokumentensammlung schreibt, dass die Deutungen in Ost und '
              'West wieder auseinandergehen. In Russland werde Geschichte '
              'erneut nach patriotischen Maßgaben umgeschrieben. Bestätigt '
              'ist die Echtheit des Protokolls seit 1989 trotzdem auf beiden '
              'Seiten.',
          quellen: [_hDok],
        ),
      ],
      offen: [
        'Wer in Moskau wusste all die Jahre, dass das Original im Archiv lag?',
        'Welche weiteren Absprachen dieser Zeit sind bis heute nicht '
            'zugänglich?',
      ],
      frage:
          'Wie lange darf ein Staat über ein Papier schweigen, das andere '
          'Völker ihre Freiheit kostete?',
      quellen: [_hDok],
    ),
    AktenThema(
      id: 'geleugnet_katyn',
      titel: 'Katyn: fast 50 Jahre die falschen Täter',
      zeit: '1940 bis 1990',
      kurz:
          'Der sowjetische Geheimdienst erschoss polnische Offiziere. Moskau '
          'schob die Tat den Deutschen zu und trug das sogar in Nürnberg vor.',
      titelbild: _bGeleugnet2,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Im Frühjahr 1940 erschoss der sowjetische Geheimdienst NKWD '
          'Tausende gefangene polnische Offiziere, Polizisten und Gebildete. '
          'Den Beschluss vom 5. März 1940 unterschrieb Stalin selbst. Als '
          'deutsche Truppen 1943 die Gräber im Wald von Katyn fanden, wies '
          'Moskau jede Schuld von sich. 1959 hielt KGB-Chef Schelepin die '
          'Zahl der Toten in einem geheimen Vermerk an Chruschtschow fest: '
          '21.857. Die Führung kannte also die Wahrheit bis auf die letzte '
          'Stelle. Nach außen blieb sie trotzdem bei ihrer Fassung.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Eine sowjetische Kommission erklärte, deutsche Truppen hätten die '
          'Polen im Herbst 1941 erschossen. Sie berief sich auf über 100 '
          'Zeugen und auf Gutachten. Der sowjetische Ankläger legte das am '
          '14. Februar 1946 dem Gericht in Nürnberg vor. Misstrauen gegen die '
          'Meldung von 1943 war verständlich, denn sie kam von der Propaganda '
          'der Nazis. Ein Ausschuss des US-Kongresses kam Anfang der 1950er '
          'Jahre einstimmig zu dem Schluss, dass der NKWD verantwortlich war. '
          'Moskau gab es erst am 13. April 1990 zu, über die '
          'Nachrichtenagentur TASS.',
      wende: AktenWende(
        geleugnetWann: '1943 bis 1990',
        geleugnet:
            'Die Sowjetunion erklärte, deutsche Truppen hätten die Polen 1941 '
            'ermordet.',
        bestaetigtWann: '13. April 1990',
        bestaetigt:
            'Die Regierung in Moskau übernahm über TASS die Verantwortung und '
            'sprach von tiefem Bedauern.',
        quelle: _kMos,
      ),
      stationen: [
        AktenStation(
          '5. März 1940',
          'Stalin und Mitglieder des Politbüros unterschreiben den Beschluss.',
        ),
        AktenStation(
          'April und Mai 1940',
          'Die Gefangenen werden erschossen.',
        ),
        AktenStation(
          '13. April 1943',
          'Deutschland meldet den Fund der Gräber.',
        ),
        AktenStation(
          '14. Februar 1946',
          'Der sowjetische Ankläger beschuldigt in Nürnberg deutsche Truppen.',
        ),
        AktenStation(
          '3. März 1959',
          'Der KGB-Chef nennt Chruschtschow intern die genaue Zahl der Toten.',
        ),
        AktenStation(
          '13. April 1990',
          'Die Sowjetunion übernimmt die Verantwortung.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Auch der Westen schwieg',
          'Roosevelt nannte die Meldung von 1943 laut Hoover Institution '
              'deutsche Propaganda und ein deutsches Komplott. Churchill '
              'meinte, je weniger man darüber rede, desto besser. Die '
              'Sowjetunion war damals Verbündeter. Der Ausschuss des '
              'US-Kongresses hielt später fest, dass auch amerikanische '
              'Stellen in der Sache versagt hatten.',
          quellen: [_kHoo, _kNar],
        ),
        AktenAbschnitt(
          'Die Zahlen',
          'Die Erklärung von 1990 nannte weniger Tote als der geheime '
              'Vermerk von 1959. Heute sprechen die Quellen von fast 22.000 '
              'Ermordeten an mehreren Orten. Katyn ist nur der bekannteste '
              'Name dafür.',
          quellen: [_kHoo, _kMos],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'TASS, amtliche Erklärung',
          rolle: 'Sowjetische Nachrichtenagentur',
          text:
              'Die sowjetische Seite spricht ihr tiefes Bedauern über die '
              'Tragödie von Katyn aus und erklärt, dass dies eines der '
              'schwersten Verbrechen des Stalinismus war.',
          original:
              'The Soviet side, expressing profound regret over the Katyn '
              'tragedy, declares that this was one of the gravest crimes of '
              'Stalinism.',
          wann: '13. April 1990',
          quelle: _kHoo,
        ),
      ],
      offen: [
        'Wo liegen alle Toten der Beschlüsse vom Frühjahr 1940?',
        'Wie viel wussten London und Washington schon während des Krieges?',
      ],
      frage: 'Was wiegt schwerer: die Tat oder fast 50 Jahre Lüge darüber?',
      quellen: [_kMos, _kHoo, _kNar, _kImt],
    ),
    AktenThema(
      id: 'geleugnet_swerdlowsk',
      titel: 'Swerdlowsk: Milzbrand aus der Fabrik',
      zeit: '1979 bis 1992',
      kurz:
          'Mindestens 64 Menschen starben. Moskau sprach von verdorbenem '
          'Fleisch. In Wahrheit kam der Erreger aus einer Militäranlage.',
      titelbild: _bGeleugnet3,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Anfang April 1979 starben in Swerdlowsk, dem heutigen '
          'Jekaterinburg, Menschen an Milzbrand. Der Geheimdienst KGB '
          'beschlagnahmte die Krankenakten. Nach Darstellung des früheren '
          'Biowaffenforschers Kanatschan Alibekow hatte in einer '
          'Militäranlage jemand vergessen, einen Filter in der Abluft wieder '
          'einzusetzen. Sporen gelangten ins Freie. Bei anderem Wind hätten '
          'laut Alibekow Hunderttausende sterben können. 94 Menschen '
          'erkrankten, mindestens 64 starben. Alle Opfer hatten sich entlang '
          'einer Linie aufgehalten, in Windrichtung der Anlage.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Als die USA 1980 nachfragten, antwortete die Nachrichtenagentur '
          'Tass mit dem Artikel „Ein Keim der Lüge“. Danach war es ein '
          'natürlicher Ausbruch, verursacht durch verseuchtes Fleisch. Noch '
          '1988 trugen sowjetische Forscher das in Washington vor. Die '
          'Fassung klang nicht unsinnig: Milzbrand kommt in der Gegend bei '
          'Tieren vor, und auch ein angesehener westlicher Fachmann hielt sie '
          'zunächst für glaubhaft. Im Februar 1992 sagte Präsident Boris '
          'Jelzin seinem US-Kollegen George Bush, dass die Vorwürfe stimmten. '
          'Danach durften westliche Forscher ins Land.',
      wende: AktenWende(
        geleugnetWann: '24. März 1980',
        geleugnet:
            'Tass und später sowjetische Forscher erklärten den Ausbruch mit '
            'verseuchtem Fleisch.',
        bestaetigtWann: 'Februar 1992',
        bestaetigt:
            'Präsident Jelzin sagte Präsident Bush, dass es ein Unfall in '
            'einer sowjetischen Biowaffenanlage war.',
        quelle: _wNsa,
      ),
      stationen: [
        AktenStation(
          '2. April 1979',
          'Sporen entweichen aus der Militäranlage.',
        ),
        AktenStation(
          '24. März 1980',
          'Tass weist die Vorwürfe als Lüge zurück.',
        ),
        AktenStation(
          'April 1988',
          'Sowjetische Forscher wiederholen in Washington die '
              'Fleisch-Erklärung.',
        ),
        AktenStation(
          'Februar 1992',
          'Jelzin gibt gegenüber Bush den Unfall zu.',
        ),
        AktenStation(
          '27. Mai 1992',
          'Jelzin spricht in einem Interview darüber.',
        ),
        AktenStation(
          '1992 und 1993',
          'Westliche Forscher untersuchen den Ort.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Wie der Beweis gelang',
          'Ein Team um Matthew Meselson reiste 1992 und 1993 an den Ort. '
              'Krankenakten fehlten. Also fragten die Forscher, wo jedes '
              'Opfer an dem Tag gewesen war. Auf der Karte lagen die Punkte '
              'in einer geraden Linie vom Werk aus. Auch Tiere waren in '
              'dieser Richtung gestorben. Meselson hatte vorher selbst das '
              'Fleisch für möglich gehalten.',
          quellen: [_wPbs, _wNsa],
        ),
        AktenAbschnitt(
          'Ein Vertrag, der nicht galt',
          '1972 hatte auch die Sowjetunion das Verbot biologischer Waffen '
              'unterschrieben. Trotzdem lief das Programm während all der '
              'Jahre der Leugnung weiter. Jelzin war zur Zeit des Unglücks '
              'Parteichef in der Region. Er sagte, KGB und Militär hätten '
              'auch ihn belogen.',
          quellen: [_wNsa, _wPbs],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Boris Jelzin',
          rolle: 'Präsident Russlands, über sein Gespräch mit George Bush',
          text:
              'Wir täuschen Sie immer noch, Mr. Bush. Wir haben versprochen, '
              'bakteriologische Waffen zu beseitigen. Aber einige unserer '
              'Experten taten alles, um zu verhindern, dass ich die Wahrheit '
              'erfahre.',
          original:
              'We are still deceiving you, Mr. Bush. We promised to eliminate '
              'bacteriological weapons. But some of our experts did '
              'everything possible to prevent me from learning the truth.',
          wann: '27. Mai 1992',
          quelle: _wNsa,
        ),
      ],
      offen: [
        'Wie viele Menschen starben wirklich? Die Krankenakten sind '
            'verschwunden.',
        'Was genau wurde an diesem Tag in der Anlage gemacht?',
      ],
      frage:
          'Wem hättest du 1980 geglaubt, wenn beide Seiten im Kalten Krieg '
          'einander Lügen vorwarfen?',
      quellen: [_wNsa, _wPbs],
    ),
    AktenThema(
      id: 'geleugnet_suez',
      titel: 'Suez 1956: das vernichtete Protokoll',
      zeit: '1956 bis 1996',
      kurz:
          'Drei Staaten sprachen einen Krieg ab. Der britische Premier '
          'bestritt das im Parlament und ließ das Papier vernichten.',
      titelbild: _bGeleugnet4,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Im Oktober 1956 trafen sich Vertreter von Großbritannien, '
          'Frankreich und Israel heimlich in Sèvres bei Paris. Der Plan: '
          'Israel greift die ägyptische Armee nahe dem Suezkanal an. Dieser '
          'Angriff dient London und Paris als Vorwand, selbst einzugreifen. '
          'Das Ganze wurde auf Französisch getippt und unterschrieben, in '
          'drei Ausfertigungen. Der britische Premier Anthony Eden wollte '
          'aber keine Spuren. Die britische Ausfertigung wurde auf seine '
          'Anweisung vernichtet, die französische ging verloren. Die '
          'israelische lag weggeschlossen im Archiv.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Am 20. Dezember 1956 fragte die Opposition im britischen Unterhaus '
          'nach. Eden verwies auf Anzeichen für eine gefährliche Lage, vor '
          'allem zwischen Israel und Jordanien, und auf Warnungen an die '
          'israelische Regierung. Eine Absprache wies er scharf zurück. Bis '
          'zu seinem Lebensende blieb er dabei. 1996 durfte das israelische '
          'Exemplar für eine Dokumentation der BBC kopiert werden. Seitdem '
          'kann jeder den Text lesen. Der Historiker Avi Shlaim nennt das '
          'Treffen das am besten belegte Kriegskomplott der neueren '
          'Geschichte.',
      wende: AktenWende(
        geleugnetWann: '20. Dezember 1956',
        geleugnet:
            'Premierminister Eden sagte im Unterhaus, der Vorwurf einer '
            'unehrenhaften Absprache sei völlig unwahr.',
        bestaetigtWann: '1996',
        bestaetigt:
            'Das israelische Exemplar des Protokolls von Sèvres wurde für '
            'eine BBC-Dokumentation freigegeben.',
        quelle: _sShl,
      ),
      stationen: [
        AktenStation(
          '24. Oktober 1956',
          'Das Protokoll von Sèvres wird unterschrieben.',
        ),
        AktenStation(
          'Ende Oktober 1956',
          'Israel greift auf der Halbinsel Sinai an.',
        ),
        AktenStation(
          'November 1956',
          'Britische und französische Truppen landen am Kanal.',
        ),
        AktenStation(
          '20. Dezember 1956',
          'Eden bestreitet im Unterhaus jede Absprache.',
        ),
        AktenStation(
          '1996',
          'Die israelische Ausfertigung wird freigegeben.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Wer unterschrieb',
          'Für Großbritannien unterzeichnete der Beamte Patrick Dean, für '
              'Frankreich Außenminister Christian Pineau und für Israel '
              'Ministerpräsident David Ben-Gurion. Der britische '
              'Außenminister Selwyn Lloyd fuhr nicht noch einmal nach Sèvres. '
              'Er schickte Beamte.',
          quellen: [_sShl],
        ),
        AktenAbschnitt(
          'Der Riss im Schweigen',
          'Schon am Tag vor Edens Auftritt hatte Pineau in Paris '
              'Andeutungen gemacht. Oppositionsführer Hugh Gaitskell hielt '
              'sie Eden im Unterhaus vor. Er fragte auch nach privaten '
              'Treffen am 16. und 23. Oktober.',
          quellen: [_sHans],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Anthony Eden',
          rolle:
              'Britischer Premierminister, vor dem Unterhaus, zum Vorwurf '
              'einer Absprache',
          text:
              '… ist völlig unwahr, und ich weise das mit größtem Nachdruck '
              'zurück.',
          original: 'is completely untrue, and I most emphatically deny it.',
          wann: '20. Dezember 1956',
          quelle: _sHans,
        ),
      ],
      offen: [
        'Wer genau vernichtete die britische Ausfertigung, und wer wusste '
            'davon?',
        'Was geschah mit dem französischen Exemplar?',
      ],
      frage:
          'Wäre die Absprache je bewiesen worden, wenn auch Israel sein '
          'Exemplar vernichtet hätte?',
      quellen: [_sShl, _sHans],
    ),
    AktenThema(
      id: 'geleugnet_lawon',
      titel: 'Die Lawon-Affäre: Bomben unter falscher Flagge',
      zeit: '1954 bis 2005',
      kurz:
          'Agenten des israelischen Militärgeheimdienstes legten 1954 Bomben '
          'in Ägypten, um andere beschuldigen zu lassen. Die Rolle des '
          'Staates blieb lange unausgesprochen.',
      titelbild: _bGeleugnet5,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Im Sommer 1954 warb der israelische Militärgeheimdienst in Ägypten '
          'eine Gruppe an, die Bomben legen sollte. Ziele waren Kinos, '
          'Büchereien und amerikanische Bildungseinrichtungen, gezündet nach '
          'Ladenschluss. Die Schuld sollte bei anderen landen: bei der '
          'Muslimbruderschaft, bei Kommunisten oder bei „örtlichen '
          'Nationalisten“. So steht es heute auf der Seite des Archivs der '
          'israelischen Armee. Die Gruppe flog auf. Zwei Beteiligte wurden '
          'hingerichtet, andere saßen lange in Haft. In Israel hielt die '
          'Militärzensur Einzelheiten aus den Zeitungen heraus.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Israel räumte damals nicht öffentlich ein, dass die Hingerichteten '
          'in seinem Dienst gestanden hatten. Verteidigungsminister Pinchas '
          'Lawon bestritt, etwas gewusst zu haben. Der Chef des '
          'Geheimdienstes sagte, er habe den Befehl mündlich von ihm '
          'bekommen. Eine erste Untersuchung fand keine klare Antwort. Lawon '
          'trat 1955 zurück. Später kam heraus, dass gefälschte Papiere und '
          'falsche Aussagen im Spiel gewesen sein könnten. Am 30. März 2005 '
          'ehrte Israel die Überlebenden der Gruppe mit militärischen Rängen '
          'und Urkunden. Damit endeten laut The Jewish Press Jahrzehnte des '
          'amtlichen Bestreitens.',
      wende: AktenWende(
        geleugnetWann: 'Ab 1954',
        geleugnet:
            'Israel gab seine Beteiligung öffentlich nicht zu. Die '
            'Militärzensur hielt Einzelheiten zurück.',
        bestaetigtWann: '30. März 2005',
        bestaetigt:
            'Israel verlieh den Überlebenden der Gruppe militärische Ränge '
            'und Urkunden für ihren Dienst am Staat.',
        quelle: _lJew,
      ),
      stationen: [
        AktenStation(
          'Sommer 1954',
          'Die Aktion in Ägypten scheitert, die Gruppe wird gefasst.',
        ),
        AktenStation(
          '11. Dezember 1954',
          'Der Prozess beginnt.',
        ),
        AktenStation(
          '27. Januar 1955',
          'Der Prozess endet, zwei Angeklagte werden zum Tod verurteilt.',
        ),
        AktenStation(
          'Februar 1955',
          'Pinchas Lawon tritt zurück.',
        ),
        AktenStation(
          '1960',
          'Ein Ausschuss von Ministern untersucht den Fall neu.',
        ),
        AktenStation(
          '30. März 2005',
          'Israel ehrt die Überlebenden.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Warum das Ganze',
          'Ägypten verhandelte 1954 mit Großbritannien über den Abzug der '
              'Truppen vom Suezkanal. Die Anschläge sollten das Verhältnis '
              'zwischen Ägypten und dem Westen stören. So lautete auch der '
              'Vorwurf im Prozess. Premierminister Mosche Scharett erfuhr '
              'davon offenbar nichts, schreibt das Armeearchiv.',
          quellen: [_lIdf],
        ),
        AktenAbschnitt(
          'Die Folgen reichten weit',
          'Der Forscher Leonard Weiss von der Universität Stanford sieht '
              'eine ganze Kette von Folgen: der israelische Angriff in Gaza '
              '1955, ägyptische Waffenkäufe in Moskau, die Verstaatlichung '
              'des Kanals und der Krieg von 1956. Danach arbeitete Frankreich '
              'enger mit Israel bei der Atomtechnik zusammen.',
          quellen: [_lSta],
        ),
      ],
      offen: [
        'Wer gab den Befehl? Das Armeearchiv stellt diese Frage selbst '
            'und lässt sie offen.',
        'Welche Papiere der ersten Untersuchung waren gefälscht, und von wem?',
      ],
      frage:
          'Kann ein Staat Menschen ehren und trotzdem die Frage nach dem '
          'Befehl offenlassen?',
      quellen: [_lIdf, _lJew, _lJta, _lSta],
    ),
    AktenThema(
      id: 'geleugnet_u2',
      titel: 'U-2: das Wetterflugzeug, das keines war',
      zeit: '1956 bis 1960',
      kurz:
          'Washington sprach von einem verirrten Wetterflug. Dann zeigte '
          'sich, dass der Pilot in Moskau lebte.',
      titelbild: _bGeleugnet6,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Ab dem 4. Juli 1956 flogen Spionageflugzeuge vom Typ U-2 über '
          'Moskau und Leningrad, in gut 21 Kilometern Höhe. Am 1. Mai 1960 '
          'wurde eine dieser Maschinen abgeschossen. Der Pilot Francis Gary '
          'Powers sollte mehr als 4.600 Kilometer quer über das Land fliegen. '
          'Washington wollte das Programm nicht zugeben und gab eine '
          'Geschichte vom Wetterflug aus. Um sie zu stützen, bemalte man '
          'sogar eine U-2 mit erfundenen Kennzeichen der Raumfahrtbehörde '
          'NASA. Was man nicht wusste: Moskau hatte den Piloten lebend '
          'gefasst.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'US-Stellen erklärten, die Maschine sei auf einem normalen '
          'Wetterflug gewesen. Die Sauerstoffversorgung sei ausgefallen, der '
          'Pilot ohnmächtig geworden und über die Grenze getrieben. Am 7. Mai '
          'gab Nikita Chruschtschow bekannt, dass der Pilot lebte. Am 11. Mai '
          '1960 räumte Präsident Eisenhower ein, dass er das ganze Programm '
          'und auch diesen Flug kannte. Er begründete es mit der '
          'Verteidigung, weil es kein Abkommen über offene Lufträume gab. Das '
          'Gipfeltreffen in Paris scheiterte wenige Tage später, noch bevor '
          'es richtig begonnen hatte.',
      wende: AktenWende(
        geleugnetWann: 'Anfang Mai 1960',
        geleugnet:
            'US-Stellen sprachen von einem Wetterflug, dessen Pilot '
            'ohnmächtig geworden sei.',
        bestaetigtWann: '11. Mai 1960',
        bestaetigt:
            'Präsident Eisenhower räumte ein, dass er das Programm und den '
            'Flug von Powers kannte.',
        quelle: _uMile,
      ),
      stationen: [
        AktenStation(
          '4. Juli 1956',
          'Eine U-2 fliegt erstmals über Moskau und Leningrad.',
        ),
        AktenStation(
          '1. Mai 1960',
          'Die Maschine von Francis Gary Powers wird abgeschossen.',
        ),
        AktenStation(
          '5. Mai 1960',
          'Chruschtschow meldet den Abschuss.',
        ),
        AktenStation(
          '7. Mai 1960',
          'Moskau gibt bekannt, dass der Pilot lebt.',
        ),
        AktenStation(
          '11. Mai 1960',
          'Eisenhower gibt zu, von allem gewusst zu haben.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Die Falle',
          'Chruschtschow meldete am 5. Mai zunächst den Abschuss eines '
              'Spionageflugzeugs. Washington blieb bei einem Wetterflug aus '
              'der Türkei. Zwei Tage später war diese Fassung nicht mehr zu '
              'halten. Das Protokoll des Nationalen Sicherheitsrats zeigt, '
              'wie die Spitze der Regierung danach über die Lage beriet.',
          quellen: [_uMile, _uNsc, _uEis],
        ),
        AktenAbschnitt(
          'Was danach geschah',
          'Chruschtschow verlangte eine Entschuldigung. Eisenhower '
              'erklärte solche Flüge dagegen für notwendig. Der Gipfel '
              'platzte, und mit ihm die Hoffnung auf eine Entspannung. Der '
              'Präsident der USA hatte öffentlich einräumen müssen, dass die '
              'Darstellung seiner eigenen Behörden falsch war.',
          quellen: [_uMile],
        ),
      ],
      offen: [
        'Wer entschied, bei der Wettergeschichte zu bleiben, obwohl das '
            'Schicksal des Piloten unklar war?',
        'Hätte der Gipfel von Paris ohne den Abschuss Erfolg gehabt?',
      ],
      frage:
          'Hätte Washington den Flug je zugegeben, wenn der Pilot tot gewesen '
          'wäre?',
      quellen: [_uMile, _uNsc, _uEis],
    ),
    AktenThema(
      id: 'geleugnet_schweinebucht',
      titel: 'Schweinebucht: die erfundenen Überläufer',
      zeit: '1961 bis 2000',
      kurz:
          'Die USA bestritten vor den Vereinten Nationen, hinter den '
          'Luftangriffen auf Kuba zu stecken. Ihr eigener Botschafter fühlte '
          'sich getäuscht.',
      titelbild: _bGeleugnet7,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Im April 1961 landete eine Truppe von Exilkubanern auf Kuba, die '
          'Brigade 2506. Die CIA hatte sie ausgebildet und bezahlt. Schon '
          'zwei Tage vorher fielen Bomben auf kubanische Flugplätze. Damit '
          'niemand auf die USA kam, gab es eine Geschichte: Kubanische '
          'Piloten seien übergelaufen und hätten ihre eigenen Plätze '
          'angegriffen. Der amerikanische UN-Botschafter Adlai Stevenson trug '
          'das vor aller Welt vor. Eingeweiht hatte man ihn nur in groben '
          'Zügen. Am 16. April schrieb er ein wütendes Telegramm nach '
          'Washington.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Vor den Vereinten Nationen hieß es, die Angriffe seien von '
          'Überläufern der kubanischen Luftwaffe geflogen worden. Kennedy '
          'schrieb noch am 18. April an Chruschtschow, die USA planten kein '
          'militärisches Eingreifen in Kuba. Am selben Tag rechnete sein '
          'Berater mit neuen Bitten der CIA um Hilfe aus der Luft. Die '
          'Landung scheiterte innerhalb von zwei Tagen. Kennedy nahm die '
          'Schuld öffentlich auf sich. Ein geheimer Bericht unter General '
          'Maxwell Taylor hielt fest, dass man so ein Unternehmen gar nicht '
          'verdeckt führen konnte. Vollständig lesbar ist er erst seit dem '
          'Jahr 2000.',
      wende: AktenWende(
        geleugnetWann: 'April 1961',
        geleugnet:
            'Botschafter Stevenson sagte vor den Vereinten Nationen, '
            'kubanische Überläufer hätten die Angriffe geflogen.',
        bestaetigtWann: 'April 1961 und 2000',
        bestaetigt:
            'Kennedy nahm die Schuld öffentlich auf sich. Der Taylor-Bericht '
            'belegte die Rolle der CIA später im Einzelnen.',
        quelle: _bMill,
      ),
      stationen: [
        AktenStation(
          '15. April 1961',
          'Flugzeuge greifen kubanische Flugplätze an. Die USA sprechen '
              'von Überläufern.',
        ),
        AktenStation(
          '16. April 1961',
          'Stevenson beschwert sich in einem geheimen Telegramm.',
        ),
        AktenStation(
          '17. April 1961',
          'Die Brigade 2506 landet in der Schweinebucht.',
        ),
        AktenStation(
          '18. April 1961',
          'Kennedy schreibt an Chruschtschow, die USA planten kein Eingreifen.',
        ),
        AktenStation(
          'November 1961',
          'Washington beschließt die Operation Mongoose.',
        ),
        AktenStation(
          '2000',
          'Der Taylor-Bericht wird freigegeben.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Ein Berater wird deutlich',
          'McGeorge Bundy, Berater des Präsidenten, schrieb am 18. April, '
              'man könne die erbetene Hilfe gewähren, weil sie nicht leicht '
              'nachzuweisen sei. Er schlug sogar vor, Castros Luftwaffe '
              'notfalls mit neutral gestrichenen US-Flugzeugen auszuschalten. '
              'So offen klang es nur in den internen Papieren.',
          quellen: [_bBundy],
        ),
        AktenAbschnitt(
          'Der verlorene Bericht',
          'Der Taylor-Bericht wurde 1977 und 1986 nur mit großen '
              'Schwärzungen freigegeben. Bei der letzten Prüfung stellte sich '
              'laut National Security Archive heraus, dass das Pentagon sein '
              'Exemplar verloren hatte. Nach der Niederlage folgte im '
              'November 1961 das nächste geheime Programm gegen Castro, die '
              'Operation Mongoose.',
          quellen: [_bNsa, _bMile],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Adlai Stevenson',
          rolle:
              'US-Botschafter bei den Vereinten Nationen, geheimes Telegramm',
          text:
              'Niemand wird glauben, dass die Bombenangriffe auf Kuba von '
              'außen ohne unsere Mittäterschaft organisiert werden konnten.',
          original:
              'No one will believe the bombing attacks on Cuba from outside '
              'could have been organized without our complicity.',
          wann: '16. April 1961',
          quelle: _bStev,
        ),
      ],
      offen: [
        'Wer entschied, Stevenson nicht die ganze Wahrheit zu sagen?',
        'Glaubte die CIA wirklich an einen Erfolg, oder rechnete sie mit '
            'dem Eingreifen der US-Armee?',
      ],
      frage:
          'Was sagt es über ein Geheimunternehmen, wenn sogar der eigene '
          'Botschafter getäuscht wird?',
      quellen: [_bMile, _bUn, _bStev, _bBundy, _bChru, _bNsa, _bMill],
    ),
    AktenThema(
      id: 'geleugnet_tonkin',
      titel: 'Tonkin: der zweite Angriff, den es nicht gab',
      zeit: '1964 bis 2005',
      kurz:
          'Mit einem Seegefecht begründete Präsident Johnson den großen Krieg '
          'in Vietnam. Der Abhördienst NSA gab 2005 Papiere frei, nach denen '
          'es nie stattfand.',
      titelbild: _bGeleugnet8,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'In der Nacht des 4. August 1964 meldeten zwei US-Zerstörer im Golf '
          'von Tonkin Torpedos und feindliche Boote. Sie schossen lange auf '
          'einen vermuteten Gegner. Der Historiker der NSA, Robert Hanyok, '
          'ging später die abgefangenen Funksprüche noch einmal durch. Sein '
          'Ergebnis: Dieser zweite Angriff geschah nicht. Die Meldungen seien '
          'so dargestellt worden, dass sie zur Behauptung passten. Der '
          'Aufsatz entstand Anfang 2001 und blieb unter Verschluss. Nach '
          'Presseberichten fürchteten NSA-Leute Vergleiche mit der Lage vor '
          'dem Irakkrieg.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Am 2. August 1964 hatten nordvietnamesische Boote den Zerstörer '
          'Maddox wirklich angegriffen. Dafür gibt es sogar Fotos. Am 4. '
          'August sprach Präsident Lyndon B. Johnson im Fernsehen von einem '
          'erneuten Angriff, diesmal auf zwei Schiffe. Er kündigte '
          'Luftschläge an und bat den Kongress um eine Vollmacht. Mit ihr '
          'führte er später den Krieg. Am 1. Dezember 2005 gab die NSA über '
          '140 früher streng geheime Dokumente frei, darunter Hanyoks '
          'Aufsatz. Damit bestätigte das Haus selbst, was Historiker lange '
          'gesagt hatten.',
      wende: AktenWende(
        geleugnetWann: '4. August 1964',
        geleugnet:
            'Präsident Johnson sagte, der Angriff vom 2. August habe sich '
            'gegen zwei Zerstörer wiederholt.',
        bestaetigtWann: '1. Dezember 2005',
        bestaetigt:
            'Die NSA gab Papiere frei, nach denen es am 4. August keinen '
            'Angriff gab.',
        quelle: _tNsa,
      ),
      stationen: [
        AktenStation(
          '2. August 1964',
          'Nordvietnamesische Boote greifen die Maddox an.',
        ),
        AktenStation(
          '4. August 1964',
          'Ein zweiter Angriff wird gemeldet. Johnson spricht im Fernsehen.',
        ),
        AktenStation(
          'August 1964',
          'Der Kongress erteilt die Vollmacht für den Einsatz.',
        ),
        AktenStation(
          'Anfang 2001',
          'Hanyok schreibt seinen Aufsatz, er bleibt geheim.',
        ),
        AktenStation(
          '1. Dezember 2005',
          'Die NSA gibt über 140 Dokumente frei.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Zweifel gab es früh',
          'Das National Security Archive zeigt in seiner Sammlung, dass '
              'die Gewissheit über den zweiten Angriff nie so klar war, wie '
              'es im Fernsehen klang. Die Vollmacht des Kongresses kam '
              'trotzdem. Schon in den 1970er Jahren fragten Mitarbeiter des '
              'Senats bei der NSA nach. Der Dienst sträubte sich lange gegen '
              'eine Freigabe.',
          quellen: [_tEss, _tNsa],
        ),
        AktenAbschnitt(
          'Irrtum oder Absicht',
          'Laut Hanyok haben Mitarbeiter der NSA Meldungen falsch '
              'dargestellt. Dass Johnson den Zwischenfall wissentlich '
              'erfunden habe, ist damit nicht gesagt. Die Papiere zeigen, wie '
              'ein Fehler unten zu einer Gewissheit oben wurde.',
          quellen: [_tNsa, _tEss],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Lyndon B. Johnson',
          rolle: 'Präsident der USA, Fernsehansprache',
          text:
              'Der erste Angriff auf den Zerstörer Maddox am 2. August wurde '
              'heute wiederholt, von mehreren feindlichen Schiffen, die zwei '
              'US-Zerstörer mit Torpedos angriffen.',
          original:
              'The initial attack on the destroyer Maddox, on August 2, was '
              'repeated today by a number of hostile vessels attacking two '
              'U.S. destroyers with torpedoes.',
          wann: '4. August 1964',
          quelle: _tRede,
        ),
      ],
      offen: [
        'Wann erfuhr Johnson, dass die Belege wackelten?',
        'Warum blieb Hanyoks Aufsatz mehrere Jahre geheim?',
      ],
      frage:
          'Wie viele Beweise sollte ein Land verlangen, bevor es in einen '
          'Krieg zieht?',
      quellen: [_tRede, _tNsa, _tEss],
    ),
    AktenThema(
      id: 'geleugnet_king',
      titel: 'Das FBI und der Brief an Martin Luther King',
      zeit: '1956 bis 1976',
      kurz:
          'Ein Brief ohne Absender drängte King, seinem Leben ein Ende zu '
          'machen. Geschrieben hatte ihn das FBI.',
      titelbild: _bGeleugnet9,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Das FBI führte von 1956 bis 1971 geheime Programme mit dem Namen '
          'COINTELPRO. Ziel waren politische Gruppen im eigenen Land. Ab '
          'Oktober 1963 hörte das FBI auch Martin Luther King ab. 1964 kam '
          'bei Kings Leuten ein Päckchen an: eine Tonaufnahme aus einem '
          'Hotelzimmer und ein Brief ohne Absender. Darin stand, es bleibe '
          'ihm nur noch eines zu tun, und er habe 34 Tage Zeit. Kings Umfeld '
          'verstand das als Aufforderung zum Selbstmord. Der Schreiber tat '
          'so, als sei er selbst Schwarzer. In Wahrheit kam das Päckchen vom '
          'FBI.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'FBI-Chef J. Edgar Hoover griff King auch offen an. Im November '
          '1964 nannte er ihn den berüchtigtsten Lügner des Landes. Begründet '
          'wurde die Überwachung mit angeblichen Kommunisten in Kings Nähe. '
          'Von den geheimen Störaktionen erfuhr die Öffentlichkeit nichts. Im '
          'März 1971 drangen Unbekannte in ein FBI-Büro in Media in '
          'Pennsylvania ein und machten Akten bekannt. Das Programm endete im '
          'selben Jahr. 1976 legte der Church-Ausschuss des Senats alles '
          'offen, auch den Brief. Er sprach von einer „ausgeklügelten '
          'Selbstjustiz“ gegen Bürgerrechte.',
      wende: AktenWende(
        geleugnetWann: '1964 bis 1971',
        geleugnet:
            'Der Brief trug keinen Absender, und das FBI hielt seine '
            'Störprogramme geheim.',
        bestaetigtWann: '1976',
        bestaetigt:
            'Der Church-Ausschuss des US-Senats belegte die Aktion gegen King '
            'mit Akten des FBI.',
        quelle: _cSen,
      ),
      stationen: [
        AktenStation(
          '1956',
          'COINTELPRO beginnt.',
        ),
        AktenStation(
          'Oktober 1963',
          'Das FBI darf Kings Telefone abhören.',
        ),
        AktenStation(
          'November 1964',
          'Hoover nennt King öffentlich einen Lügner.',
        ),
        AktenStation(
          '1964',
          'Der Brief ohne Absender wird verschickt.',
        ),
        AktenStation(
          '8. März 1971',
          'Akten aus dem FBI-Büro in Media werden bekannt, das Programm endet.',
        ),
        AktenStation(
          '1976',
          'Der Church-Ausschuss veröffentlicht seinen Bericht.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Was der Senat feststellte',
          'Der Ausschuss schrieb, das FBI habe eine merkwürdige Taktik '
              'gewählt: Statt die angeblichen Kommunisten bloßzustellen, '
              'versuchte es, King selbst in Verruf zu bringen. Es ging um '
              'Spender, Kirchen, Behörden und die Presse. Viele Methoden '
              'wären laut Bericht selbst dann unerträglich gewesen, wenn alle '
              'Ziele Gewalttäter gewesen wären.',
          quellen: [_cSen, _cKing],
        ),
        AktenAbschnitt(
          'Der volle Wortlaut kam erst 2014',
          'Lange war der Brief nur mit Schwärzungen bekannt. Die '
              'Historikerin Beverly Gage fand eine vollständige Fassung. Die '
              'New York Times druckte sie 2014. Die Einzelheiten aus Kings '
              'Privatleben, mit denen das FBI ihn unter Druck setzte, lassen '
              'wir hier weg.',
          quellen: [_cEff],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Church-Ausschuss',
          rolle: 'Untersuchungsausschuss des US-Senats',
          text:
              'Viele der eingesetzten Methoden wären in einer demokratischen '
              'Gesellschaft selbst dann unerträglich, wenn alle Ziele an '
              'Gewalttaten beteiligt gewesen wären.',
          original:
              'Many of the techniques used would be intolerable in a '
              'democratic society even if all of the targets had been '
              'involved in violent activity',
          wann: '1976',
          quelle: _cSen,
        ),
        AktenZeuge(
          name: 'Brief ohne Absender',
          rolle: 'Vom FBI an Martin Luther King geschickt',
          text:
              'Es gibt nur noch eines, das du tun kannst. Du weißt, was es '
              'ist.',
          original:
              'there is only one thing left for you to do. You know what it '
              'is.',
          wann: '1964',
          quelle: _cSen,
        ),
      ],
      offen: [
        'Wer außerhalb des FBI wusste davon? Das FBI erklärte dem '
            'Ausschuss, dazu keine Unterlagen zu finden.',
        'Wie viele andere bekamen solche Briefe?',
      ],
      frage: 'Wer kontrolliert die, die im Geheimen kontrollieren?',
      quellen: [_cSen, _cKing, _cEff],
    ),
    AktenThema(
      id: 'geleugnet_watergate',
      titel: 'Watergate: das Band, das alles bewies',
      zeit: '1972 bis 1974',
      kurz:
          'Der Präsident erklärte, er habe die Justiz nie behindert. Sein '
          'eigenes Tonband sagte das Gegenteil.',
      titelbild: _bGeleugnet10,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Am 17. Juni 1972 wurden Einbrecher im Watergate-Gebäude in '
          'Washington gefasst, im Büro der Demokratischen Partei. Sechs Tage '
          'später saß Präsident Richard Nixon mit seinem Stabschef H. R. '
          'Haldeman zusammen. Das FBI kam der Herkunft des Geldes näher, das '
          'man bei den Einbrechern gefunden hatte. Die beiden besprachen '
          'einen Ausweg: Die CIA solle dem FBI sagen, es möge die Finger '
          'davon lassen. Was sie sagten, lief auf Band mit. Von den Aufnahmen '
          'im Oval Office wusste kaum jemand, und Nixon gab dieses Band lange '
          'nicht heraus.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Öffentlich stritt der Präsident alles ab. Am 17. November 1973 '
          'sagte er vor Zeitungsredakteuren, er habe in all seinen Jahren im '
          'öffentlichen Leben nie die Justiz behindert. Dann fiel der Satz, '
          'er sei kein Gauner. Sein Lager verwies auf die nationale '
          'Sicherheit. Das Band vom 23. Juni 1972 zeigte etwas anderes. Die '
          'Nixon-Bibliothek führt es heute selbst als „Smoking Gun“, als '
          'rauchenden Colt. Dort steht, die beiden hätten vorgeschlagen, die '
          'CIA vorzuschicken und eine Sache der nationalen Sicherheit '
          'vorzutäuschen. Am 5. August 1974 veröffentlichte Nixon die '
          'Abschrift selbst. Er räumte ein, dass sie früheren Aussagen '
          'widersprach. Drei Tage später kündigte er seinen Rücktritt an.',
      wende: AktenWende(
        geleugnetWann: '17. November 1973',
        geleugnet:
            'Nixon erklärte, er habe die Justiz nie behindert und sei kein '
            'Gauner.',
        bestaetigtWann: '5. August 1974',
        bestaetigt:
            'Nixon veröffentlichte die Abschrift und räumte ein, dass sie '
            'früheren Erklärungen widersprach. Es ging auch darum, die Folgen '
            'für sein Wahlkampfteam zu begrenzen.',
        quelle: _nStat,
      ),
      stationen: [
        AktenStation(
          '17. Juni 1972',
          'Einbrecher werden im Watergate-Gebäude gefasst.',
        ),
        AktenStation(
          '23. Juni 1972',
          'Nixon und Haldeman sprechen über die CIA und das FBI.',
        ),
        AktenStation(
          '17. November 1973',
          'Nixon sagt vor Redakteuren, er habe nie die Justiz behindert.',
        ),
        AktenStation(
          '5. August 1974',
          'Nixon macht die Abschrift öffentlich.',
        ),
        AktenStation(
          '8. August 1974',
          'Nixon kündigt im Fernsehen seinen Rücktritt an.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Was auf dem Band zu hören ist',
          'Haldeman schlägt vor, dass der stellvertretende CIA-Chef '
              'Walters beim FBI anruft. Nixon hört zu und stimmt ein. Der '
              'amtliche FBI-Chef Pat Gray wolle ja helfen, sagt Haldeman, er '
              'wisse nur nicht, wie. Mit dem Anruf hätte er eine Begründung.',
          quellen: [_nTape],
        ),
        AktenAbschnitt(
          'Warum es ohne Band vielleicht gereicht hätte',
          'Bis dahin stand Aussage gegen Aussage. Die Abschriften aus dem '
              'Verfahren sind heute frei lesbar. Sie zeigen, wie ein '
              'Präsident im Büro redete und wie anders er vor Kameras sprach.',
          quellen: [_nList, _nRede],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Richard Nixon',
          rolle: 'Präsident der USA',
          text:
              'Die Leute müssen wissen, ob ihr Präsident ein Gauner ist oder '
              'nicht. Nun, ich bin kein Gauner.',
          original:
              'people have got to know whether or not their President is a '
              'crook. Well, I am not a crook.',
          wann: '17. November 1973',
          quelle: _nRede,
        ),
        AktenZeuge(
          name: 'H. R. Haldeman',
          rolle: 'Stabschef im Weißen Haus, zu Nixon',
          text:
              'Der Weg, damit umzugehen, ist jetzt, dass wir Walters bei Pat '
              'Gray anrufen lassen und er einfach sagt: „Haltet euch da '
              'verdammt noch mal raus.“',
          original:
              'the way to handle this now is for us to have Walters call Pat '
              'Gray and just say, "Stay the hell out of this',
          wann: '23. Juni 1972',
          quelle: _nTape,
        ),
        AktenZeuge(
          name: 'Richard Nixon',
          rolle: 'Präsident der USA, schriftliche Erklärung',
          text:
              'Teile der Bänder dieser Gespräche vom 23. Juni stehen im '
              'Widerspruch zu einigen meiner früheren Aussagen.',
          original:
              'portions of the tapes of these June 23 conversations are at '
              'variance with certain of my previous statements',
          wann: '5. August 1974',
          quelle: _nStat,
        ),
      ],
      offen: [
        'Wer gab den Auftrag für den Einbruch?',
        'Was enthielten die Aufnahmen, die nie vollständig freigegeben '
            'oder gelöscht wurden?',
      ],
      frage:
          'Hätte man dem Präsidenten geglaubt, wenn er sich nicht selbst '
          'aufgenommen hätte?',
      quellen: [_nRede, _nTape, _nStat, _nRuek, _nList],
    ),
    AktenThema(
      id: 'geleugnet_iran',
      titel: 'Iran-Contra: „kein Tausch gegen Geiseln“',
      zeit: '1985 bis 1993',
      kurz:
          'Präsident Reagan versprach, es habe keinen Handel Waffen gegen '
          'Geiseln gegeben. Vier Monate später nahm er das zurück.',
      titelbild: _bGeleugnet11,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Die Regierung Reagan verkaufte ab 1985 heimlich Waffen an den '
          'Iran. Das widersprach der eigenen Politik. Im Libanon wurden '
          'amerikanische Geiseln festgehalten, und der Iran sollte bei ihrer '
          'Freilassung helfen. Gleichzeitig unterstützten Mitarbeiter des '
          'Weißen Hauses die Contras, bewaffnete Gegner der Regierung in '
          'Nicaragua. Der Kongress hatte diese Hilfe verboten. '
          'Verteidigungsminister Caspar Weinberger hatte den Präsidenten '
          'schon 1985 gewarnt, dass die Lieferungen gegen das Gesetz '
          'verstießen. Trotzdem gingen sie weiter.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Im November 1986 wurde der Waffenhandel bekannt. Reagan sprach am '
          '13. November im Fernsehen von wilden und falschen Geschichten über '
          'Waffen gegen Geiseln. Am 4. März 1987 trat er noch einmal vor die '
          'Kamera. Ein Ausschuss, den er selbst eingesetzt hatte, war zu '
          'einem anderen Ergebnis gekommen. Sein Herz sage ihm noch immer, '
          'dass es nicht so gewesen sei, erklärte er, aber die Tatsachen '
          'sprächen dagegen. Sonderermittler Lawrence Walsh kam zu dem '
          'Schluss, dass beide Geschäfte auf höchster Ebene der Regierung '
          'geplant und geprüft wurden.',
      wende: AktenWende(
        geleugnetWann: '13. November 1986',
        geleugnet:
            'Reagan sagte, man habe weder Waffen noch irgendetwas anderes '
            'gegen Geiseln getauscht.',
        bestaetigtWann: '4. März 1987',
        bestaetigt:
            'Reagan erklärte, die Tatsachen und Beweise zeigten, dass seine '
            'Aussage nicht stimmte.',
        quelle: _iMar,
      ),
      stationen: [
        AktenStation(
          '1985',
          'Die ersten Waffen gehen an den Iran.',
        ),
        AktenStation(
          '13. November 1986',
          'Reagan bestreitet einen Tausch.',
        ),
        AktenStation(
          '4. März 1987',
          'Reagan räumt ein, dass es darauf hinauslief.',
        ),
        AktenStation(
          '24. Dezember 1992',
          'Präsident Bush begnadigt Weinberger und andere.',
        ),
        AktenStation(
          '1993',
          'Der Sonderermittler schließt seinen Bericht ab.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Verurteilt und begnadigt',
          'Mehrere Beteiligte wurden wegen falscher Aussagen oder '
              'zurückgehaltener Informationen belangt. An Heiligabend 1992 '
              'begnadigte Präsident George Bush Weinberger und andere. '
              'Weinbergers Prozess fand nicht mehr statt. Die Verteidigung '
              'hatte vor, dort Bush selbst als Zeugen zu laden.',
          quellen: [_iWal],
        ),
        AktenAbschnitt(
          'Wer wusste davon',
          'Laut Walsh kannten der Präsident, der Vizepräsident und '
              'weitere Spitzen der Regierung die Geschäfte mit dem Iran. Für '
              'die Hilfe an die Contras fand er weniger Belege, dass alle im '
              'Bild waren. Widersprochen habe der Linie dahinter aber niemand.',
          quellen: [_iWal],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Ronald Reagan',
          rolle: 'Präsident der USA, erste Rede',
          text:
              'Wir haben keine Waffen oder irgendetwas anderes gegen Geiseln '
              'getauscht, ich wiederhole: nicht getauscht, und wir werden es '
              'nicht tun.',
          original:
              'We did not -- repeat -- did not trade weapons or anything else '
              'for hostages, nor will we.',
          wann: '13. November 1986',
          quelle: _iNov,
        ),
        AktenZeuge(
          name: 'Ronald Reagan',
          rolle: 'Präsident der USA, zweite Rede',
          text:
              'Mein Herz und meine besten Absichten sagen mir immer noch, '
              'dass das wahr ist, aber die Tatsachen und die Beweise sagen '
              'mir, dass es nicht so ist.',
          original:
              'My heart and my best intentions still tell me that\'s true, '
              'but the facts and the evidence tell me it is not.',
          wann: '4. März 1987',
          quelle: _iMar,
        ),
      ],
      offen: [
        'Wie viel wusste Reagan von der Hilfe für die Contras?',
        'Was wäre in den Prozessen ans Licht gekommen, die durch '
            'Begnadigungen endeten?',
      ],
      frage:
          'Reicht es, wenn ein Präsident sagt, sein Herz sehe das anders als '
          'die Beweise?',
      quellen: [_iNov, _iMar, _iWal],
    ),
    AktenThema(
      id: 'geleugnet_celler_loch',
      titel: 'Das Celler Loch: die Bombe vom Verfassungsschutz',
      zeit: '1978 bis 1986',
      kurz:
          'An der Gefängnismauer in Celle explodierte eine Bombe. Alle '
          'dachten an die RAF. Gelegt hatte sie der Staat.',
      titelbild: _bGeleugnet12,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'In der Nacht zum 25. Juli 1978 riss ein Sprengsatz ein Loch in die '
          'Außenmauer des Gefängnisses von Celle. Sofort fiel der Verdacht '
          'auf Helfer der Roten Armee Fraktion. Dort saß der Häftling Sigurd '
          'Debus. In seiner Zelle fand man Ausbruchswerkzeug. Acht Jahre lang '
          'blieb es bei dieser Fassung. Dann bekam der Reporter Ulrich '
          'Neufert von der Hannoverschen Allgemeinen einen Hinweis. Der '
          'niedersächsische Verfassungsschutz hatte die Bombe selbst legen '
          'lassen, mit Hilfe der Spezialeinheit GSG 9. Der Deckname war '
          '„Aktion Feuerzauber“.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Mit dem erfundenen Befreiungsversuch sollten zwei V-Leute das '
          'Vertrauen der RAF gewinnen. Ministerpräsident Ernst Albrecht '
          'verteidigte die Aktion, nachdem sie 1986 bekannt geworden war. Der '
          'Landtag setzte einen Untersuchungsausschuss ein. Dort sagte der '
          'frühere Innenminister Rötger Groß 1987 aus, er habe erst 1986 '
          'davon erfahren, zwei Tage vor dem ersten Zeitungsbericht. Der '
          'Verfassungsschutz hatte damals eigentlich ihm unterstanden. Im '
          'Bundestag beantragten die Grünen am 30. April 1986 ebenfalls eine '
          'Untersuchung.',
      wende: AktenWende(
        geleugnetWann: 'Ab dem 25. Juli 1978',
        geleugnet: 'Der Anschlag wurde öffentlich Helfern der RAF zugerechnet.',
        bestaetigtWann: 'April 1986',
        bestaetigt:
            'Eine Zeitung deckte auf, dass der Verfassungsschutz die Bombe '
            'legen ließ. Ministerpräsident Albrecht verteidigte die Aktion.',
        quelle: _eTaz,
      ),
      stationen: [
        AktenStation(
          '25. Juli 1978',
          'Eine Bombe sprengt ein Loch in die Gefängnismauer.',
        ),
        AktenStation(
          'April 1986',
          'Die Hannoversche Allgemeine deckt die Rolle des '
              'Verfassungsschutzes auf.',
        ),
        AktenStation(
          '30. April 1986',
          'Die Grünen beantragen im Bundestag eine Untersuchung.',
        ),
        AktenStation(
          'April 1987',
          'Der frühere Innenminister sagt im Ausschuss aus.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Der Mann in der Zelle',
          'Sigurd Debus schlief laut taz, als die Bombe hochging. Dass '
              'ein Mann seinen eigenen Ausbruch verschläft, galt nur als '
              'kleiner Widerspruch. Die Behörden verwiesen auf ein angeblich '
              'abgefangenes Papier, das weitere Aktionen ankündigte. Dieses '
              'Papier kannte laut taz nicht einmal der angebliche Verfasser.',
          quellen: [_eTaz],
        ),
        AktenAbschnitt(
          'Wer davon wusste',
          'Der Antrag im Bundestag stellte die Fragen, um die es bis '
              'heute geht: Welche Behörden waren beteiligt? Wer stimmte zu? '
              'Welche Ergebnisse gab es? Die Quelle des Reporters blieb '
              'geheim. Er sagte nur, sie sei aus Kreisen der Geheimdienste '
              'gekommen. Der Ausschuss des Landtags zog eine bittere Bilanz: '
              'Den beiden V-Leuten gelang es nie, wirklich an die RAF '
              'heranzukommen.',
          quellen: [_eBt, _eTaz],
        ),
      ],
      offen: [
        'Welche Bundesbehörden waren eingeweiht?',
        'Wer gab dem Reporter 1986 den Hinweis, und warum gerade kurz vor '
            'der Landtagswahl?',
      ],
      frage:
          'Darf der Staat einen Anschlag vortäuschen, um echte Anschläge zu '
          'verhindern?',
      quellen: [_eTaz, _eTaz87, _eBt],
    ),
    AktenThema(
      id: 'geleugnet_rainbow',
      titel: 'Rainbow Warrior: Agenten einer befreundeten Regierung',
      zeit: '1985 bis 1986',
      kurz:
          'Frankreichs Geheimdienst sprengte ein Schiff von Greenpeace. Ein '
          'Fotograf ertrank. Paris wusste angeblich von nichts.',
      titelbild: _bGeleugnet13,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Am 10. Juli 1985 lag die Rainbow Warrior im Hafen von Auckland. '
          'Das Schiff von Greenpeace wollte gegen französische Atomtests im '
          'Pazifik protestieren. Agenten des französischen Geheimdienstes '
          'DGSE brachten zwei Sprengladungen am Rumpf an, eine an der '
          'Schraube, eine am Maschinenraum. Das Schiff sank. Der Fotograf '
          'Fernando Pereira ertrank. Zwei Tage später befragte die Polizei '
          'zwei Agenten der DGSE und nahm sie danach fest. In Paris hieß es '
          'zunächst, man wisse von nichts. Die meisten Beteiligten standen '
          'nie vor Gericht.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Präsident Mitterrand schrieb dem neuseeländischen Premier, die '
          'Sache müsse mit größter Strenge behandelt werden, und versprach '
          'die volle Hilfe Frankreichs. Am 22. September 1985 bestätigte '
          'Premierminister Laurent Fabius, dass Agenten der DGSE das Schiff '
          'auf Befehl versenkt hatten. Zwei Agenten bekamen in Neuseeland '
          'zehn Jahre Haft wegen Totschlags und Sachbeschädigung. 1986 '
          'entschied der Generalsekretär der Vereinten Nationen: Frankreich '
          'zahlt sieben Millionen Dollar und entschuldigt sich. Die Agenten '
          'kamen auf die Militärinsel Hao.',
      wende: AktenWende(
        geleugnetWann: 'Juli und August 1985',
        geleugnet:
            'Die französische Regierung erklärte, von dem Anschlag nichts zu '
            'wissen.',
        bestaetigtWann: '22. September 1985',
        bestaetigt:
            'Premierminister Fabius bestätigte, dass Agenten der DGSE das '
            'Schiff auf Befehl versenkt hatten.',
        quelle: _rUn,
      ),
      stationen: [
        AktenStation(
          '10. Juli 1985',
          'Zwei Sprengladungen versenken das Schiff.',
        ),
        AktenStation(
          '12. Juli 1985',
          'Die Polizei befragt zwei Agenten der DGSE.',
        ),
        AktenStation(
          '8. August 1985',
          'Mitterrand schreibt nach Neuseeland und verurteilt den Anschlag.',
        ),
        AktenStation(
          '22. September 1985',
          'Frankreichs Premier bestätigt die Tat.',
        ),
        AktenStation(
          'Juli 1986',
          'Der Generalsekretär der Vereinten Nationen legt die '
              'Bedingungen fest.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Warum das so schwer wog',
          'Neuseeland schrieb in seiner Eingabe, zum ersten Mal habe die '
              'Streitmacht eines fremden Staates auf seinem Boden Gewalt '
              'verübt. Und dieser Staat galt als enger Freund. Die '
              'Ermittlungen waren damals die größten in der Geschichte des '
              'Landes.',
          quellen: [_rUn],
        ),
        AktenAbschnitt(
          'Druck über Butter',
          'Die Akten zeigen auch den Streit danach. Ein französischer '
              'Minister dachte laut darüber nach, in Europa die Einfuhr '
              'neuseeländischer Butter sperren zu lassen, solange die Agenten '
              'in Haft saßen. Frankreich bestritt, dass Handel mit dem Fall '
              'verknüpft wurde.',
          quellen: [_rUn],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Laurent Fabius',
          rolle: 'Premierminister Frankreichs, im Fernsehen',
          text:
              'Agenten der DGSE haben dieses Schiff versenkt. Sie handelten '
              'auf Befehl.',
          original:
              'Agents of the DGSE (Secret Service) sank this boat. They acted '
              'on orders.',
          wann: '22. September 1985',
          quelle: _rGre,
        ),
      ],
      offen: [
        'Wer an der Spitze Frankreichs gab den Befehl?',
        'Was geschah mit den übrigen Beteiligten, die nie vor Gericht standen?',
      ],
      geld:
          'Neuseeland verlangte mindestens neun Millionen Dollar. Frankreich '
          'hielt das für viel zu hoch. Festgesetzt wurden sieben Millionen '
          'Dollar.',
      frage:
          'Wie würdest du reagieren, wenn ein befreundeter Staat in deiner '
          'Stadt eine Bombe legte?',
      quellen: [_rUn, _rGre],
    ),
    AktenThema(
      id: 'geleugnet_bloody_sunday',
      titel: 'Bloody Sunday: 38 Jahre bis zur Entschuldigung',
      zeit: '1972 bis 2010',
      kurz:
          'Britische Soldaten erschossen in Derry unbewaffnete Menschen. Der '
          'erste amtliche Bericht nahm die Soldaten in Schutz.',
      titelbild: _bGeleugnet14,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Am 30. Januar 1972 gab es in Derry in Nordirland einen Marsch für '
          'Bürgerrechte. Soldaten der britischen Armee rückten in das Viertel '
          'Bogside vor. In etwa 30 Minuten erschossen sie 13 Männer und '
          'verletzten 13 weitere Menschen. Die Soldaten sagten, sie seien '
          'unter Beschuss geraten. Leute aus Derry widersprachen. Der '
          'amtliche Bericht vom April 1972 folgte trotzdem weitgehend den '
          'Soldaten. Die Familien der Toten kämpften jahrzehntelang für eine '
          'neue Untersuchung. Erst 1998 kündigte Premierminister Tony Blair '
          'sie an.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Der oberste Richter Lord Widgery schrieb 1972, es gebe keinen '
          'Grund anzunehmen, dass die Soldaten geschossen hätten, wenn nicht '
          'zuerst auf sie geschossen worden wäre. Bei einem Teil der Schüsse '
          'sprach allerdings auch er von Leichtfertigkeit. Eine zweite, viel '
          'längere Untersuchung unter Lord Saville kam 2010 zu einem anderen '
          'Ergebnis. Keiner der Getroffenen war mit einer Schusswaffe '
          'bewaffnet. Niemand wurde vorher gewarnt. Viele Soldaten hatten '
          'wissentlich falsche Angaben gemacht. Premierminister David Cameron '
          'bat noch am selben Tag im Parlament um Entschuldigung.',
      wende: AktenWende(
        geleugnetWann: 'April 1972',
        geleugnet:
            'Der amtliche Widgery-Bericht erklärte, die Soldaten hätten erst '
            'geschossen, nachdem auf sie geschossen worden war.',
        bestaetigtWann: '15. Juni 2010',
        bestaetigt:
            'Der Saville-Bericht stellte fest, dass die Opfer unbewaffnet '
            'waren. Premierminister Cameron bat um Entschuldigung.',
        quelle: _jCam,
      ),
      stationen: [
        AktenStation(
          '30. Januar 1972',
          'Soldaten schießen bei einem Bürgerrechtsmarsch in Derry.',
        ),
        AktenStation(
          '18. April 1972',
          'Der Widgery-Bericht entlastet die Soldaten weitgehend.',
        ),
        AktenStation(
          '29. Januar 1998',
          'Tony Blair kündigt eine neue Untersuchung an.',
        ),
        AktenStation(
          '15. Juni 2010',
          'Der Saville-Bericht erscheint, Cameron bittet um Entschuldigung.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Was der zweite Bericht nicht fand',
          'Saville sah keinen Beleg dafür, dass die Tötungen vorher '
              'geplant waren. Er schrieb, die Soldaten hätten die '
              'Beherrschung verloren und ihre Regeln vergessen oder '
              'missachtet. Er hielt auch fest, dass es an diesem Tag auch '
              'einzelne Schüsse von republikanischen Bewaffneten gab. Keiner '
              'davon rechtfertigte die Schüsse auf die Opfer.',
          quellen: [_jCam, _jSav],
        ),
        AktenAbschnitt(
          'Warum der erste Bericht so schadete',
          'Der Widgery-Bericht erschien nur elf Wochen nach den Schüssen. '
              'Er entlastete die Soldaten und ließ den Verdacht auf den '
              'Opfern liegen. Beide Berichte lassen sich heute vollständig '
              'nachlesen, der von 1972 und der von 2010.',
          quellen: [_jWid, _jSav, _jCain],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Lord Widgery',
          rolle: 'Oberster Richter, erster amtlicher Bericht',
          text:
              'Es gibt keinen Grund anzunehmen, dass die Soldaten das Feuer '
              'eröffnet hätten, wenn nicht zuerst auf sie geschossen worden '
              'wäre.',
          original:
              'There is no reason to suppose that the soldiers would have '
              'opened fire if they had not been fired upon first.',
          wann: 'April 1972',
          quelle: _jWid,
        ),
        AktenZeuge(
          name: 'David Cameron',
          rolle: 'Britischer Premierminister, vor dem Unterhaus',
          text:
              'Was am Bloody Sunday geschah, war ungerechtfertigt und nicht '
              'zu rechtfertigen. Es war falsch.',
          original:
              'What happened on Bloody Sunday was both unjustified and '
              'unjustifiable. It was wrong.',
          wann: '15. Juni 2010',
          quelle: _jCam,
        ),
      ],
      offen: [
        'Warum glaubte die erste Untersuchung den Soldaten mehr als den '
            'Menschen aus Derry?',
        'Welche Verantwortung tragen die Vorgesetzten der Soldaten?',
      ],
      frage:
          'Was hilft Angehörigen mehr: ein Urteil oder ein ehrlicher Satz vom '
          'Staat?',
      quellen: [_jSav, _jCam, _jWid, _jCain],
    ),
    AktenThema(
      id: 'geleugnet_curveball',
      titel: 'Curveball: ein Lügner und ein Krieg',
      zeit: '2000 bis 2011',
      kurz:
          'Ein Überläufer in Deutschland erfand rollende Biowaffenlabore. Vor '
          'den Vereinten Nationen wurden daraus Tatsachen.',
      titelbild: _bGeleugnet15,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Im Jahr 2000 erzählte ein irakischer Chemieingenieur in '
          'Deutschland dem Bundesnachrichtendienst von Lastwagen, auf denen '
          'Saddam Hussein Biowaffen herstellen lasse. Er bekam den Decknamen '
          'Curveball. Der BND gab die Berichte an die Amerikaner weiter. Dort '
          'warnten einige Leute, dass die Angaben nicht zusammenpassten. '
          'Diese Zweifel kamen laut einer US-Kommission bei der Politik nicht '
          'an. Auch die Aussage einer zweiten Quelle wurde verwendet, obwohl '
          'sie fast ein Jahr vorher als Fälschung eingestuft worden war.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Am 5. Februar 2003 sprach US-Außenminister Colin Powell vor dem '
          'Sicherheitsrat. Er zeigte Zeichnungen der angeblichen Labore und '
          'berief sich auf solide Quellen. Wenige Wochen später begann der '
          'Krieg. Gefunden wurden solche Waffen nicht. 2005 schrieb die '
          'Kommission des Präsidenten, die Geheimdienste hätten in fast allen '
          'Urteilen über irakische Massenvernichtungswaffen völlig falsch '
          'gelegen. Belege für eine absichtliche Fälschung durch die Dienste '
          'fand sie nicht. 2011 gab Curveball gegenüber dem Guardian zu, dass '
          'er alles erfunden hatte.',
      wende: AktenWende(
        geleugnetWann: '5. Februar 2003',
        geleugnet:
            'US-Außenminister Powell sagte, hinter jeder seiner Aussagen '
            'stünden solide Quellen.',
        bestaetigtWann: '2005 und 2011',
        bestaetigt:
            'Eine US-Kommission nannte Curveball einen Fälscher. 2011 gab er '
            'selbst zu, gelogen zu haben.',
        quelle: _qGua,
      ),
      stationen: [
        AktenStation(
          '2000',
          'Curveball berichtet dem BND von rollenden Laboren.',
        ),
        AktenStation(
          '5. Februar 2003',
          'Powell spricht vor dem Sicherheitsrat.',
        ),
        AktenStation(
          'März 2003',
          'Der Krieg gegen den Irak beginnt.',
        ),
        AktenStation(
          '31. März 2005',
          'Die US-Kommission nennt Curveball einen Fälscher.',
        ),
        AktenStation(
          '15. Februar 2011',
          'Curveball gibt die Erfindung öffentlich zu.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Warum er log',
          'Der Mann sagte, er habe das Regime stürzen wollen, vor dem er '
              '1995 geflohen war. Man habe ihm eine Chance gegeben, und er '
              'habe sie genutzt. Über den BND sagte er, die Beamten hätten '
              'ihm sogar ein Handbuch der Verfahrenstechnik gegeben. Er sei '
              'stolz auf das, was er getan habe.',
          quellen: [_qGua],
        ),
        AktenAbschnitt(
          'Warum man ihm glaubte',
          'Die Kommission nennt mehrere Gründe. Die einen fühlten sich '
              'nicht zuständig, den Zeugen zu prüfen. Andere hielten seine '
              'Geschichten für wahr, weil sie zu dem passten, was sie ohnehin '
              'dachten. Und die Spitze gab die Bedenken nicht weiter. Die '
              'Vereinigten Staaten hatten die Quelle vor dem Krieg nicht '
              'selbst verhören können.',
          quellen: [_qKom, _qNsa],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Colin Powell',
          rolle: 'US-Außenminister, vor dem Sicherheitsrat',
          text:
              'Jede Aussage, die ich heute mache, ist durch Quellen gestützt, '
              'durch solide Quellen. Das sind keine Behauptungen.',
          original:
              'every statement I make today is backed up by sources, solid '
              'sources. These are not assertions.',
          wann: '5. Februar 2003',
          quelle: _qPow,
        ),
        AktenZeuge(
          name: 'Curveball',
          rolle: 'Früherer Informant des Bundesnachrichtendienstes',
          text:
              'Ich hatte die Chance, etwas zu erfinden, um das Regime zu '
              'stürzen.',
          original:
              'I had the chance to fabricate something to topple the regime.',
          wann: '15. Februar 2011',
          quelle: _qGua,
        ),
      ],
      offen: [
        'Wer entschied, dass die Warnungen den Außenminister nicht erreichten?',
        'Was wusste Berlin über die Zweifel an seinem Informanten, und '
            'wann sagte man es Washington?',
      ],
      frage:
          'Wer trägt die Schuld: der Lügner oder die, die ihm glauben wollten?',
      quellen: [_qPow, _qKom, _qGua, _qNsa],
    ),
    AktenThema(
      id: 'geleugnet_cia_gefaengnisse',
      titel: 'Die geheimen Gefängnisse der CIA',
      zeit: '2002 bis 2014',
      kurz:
          'Die US-Regierung wollte die Berichte über geheime Gefängnisse '
          'nicht kommentieren. Neun Monate später gab der Präsident das '
          'Programm zu.',
      titelbild: _bGeleugnet16,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Nach dem 11. September 2001 hielt die CIA Verdächtige außerhalb '
          'der USA fest, ohne Anklage und ohne dass jemand davon erfuhr. '
          'Mindestens 119 Menschen durchliefen das Programm. Bei Verhören '
          'wurden Methoden eingesetzt, die der Senat später im Einzelnen '
          'beschrieb. Selbst die meisten Abgeordneten, die den Geheimdienst '
          'überwachen sollten, bekamen auf ihre Fragen keine Antwort. Der '
          'Ausschuss des Senats hielt fest, dass 117 der 119 bekannten '
          'Gefangenen schon in Haft waren, bevor er insgesamt eingeweiht '
          'wurde.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Am 5. Dezember 2005 wurde US-Außenministerin Condoleezza Rice zu '
          'Berichten über geheime Gefängnisse gefragt. Sie ging nicht darauf '
          'ein und verwies auf laufende Einsätze. Flüge mit Gefangenen räumte '
          'sie ein, Folter wies sie zurück. Am 6. September 2006 bestätigte '
          'Präsident George W. Bush das Programm. Er sagte, es habe Leben '
          'gerettet, und die USA folterten nicht. Der Senatsbericht von 2014 '
          'kam zu anderen Ergebnissen: Die harten Methoden seien kein '
          'wirksames Mittel gewesen, und die CIA habe ihre Wirkung mit '
          'unrichtigen Angaben begründet.',
      wende: AktenWende(
        geleugnetWann: '5. Dezember 2005',
        geleugnet:
            'Außenministerin Rice verweigerte eine Antwort auf die Berichte '
            'über geheime Gefängnisse.',
        bestaetigtWann: '6. September 2006',
        bestaetigt:
            'Präsident Bush bestätigte, dass die CIA Verdächtige außerhalb '
            'der USA festhielt und verhörte.',
        quelle: _aBush,
      ),
      stationen: [
        AktenStation(
          '5. Dezember 2005',
          'Außenministerin Rice will nichts zu geheimen Gefängnissen sagen.',
        ),
        AktenStation(
          '6. September 2006',
          'Präsident Bush bestätigt das Programm der CIA.',
        ),
        AktenStation(
          '24. Juli 2014',
          'Der Europäische Gerichtshof für Menschenrechte entscheidet '
              'gegen Polen.',
        ),
        AktenStation(
          '9. Dezember 2014',
          'Der Senat veröffentlicht die Zusammenfassung seines Berichts.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Zwei Darstellungen',
          'Präsident Bush und die CIA verteidigten das Programm als '
              'notwendig. Der Ausschuss prüfte über sechs Millionen Seiten '
              'interner Akten und widersprach. Eine Minderheit im Ausschuss '
              'hielt den Bericht für fehlerhaft. Der volle Bericht hat über '
              '6.700 Seiten und blieb geheim. Veröffentlicht wurde eine '
              'Zusammenfassung mit Schwärzungen.',
          quellen: [_aSen, _aBush],
        ),
        AktenAbschnitt(
          'Spuren nach Europa',
          'Der Guardian berichtete 2005 über Vorwürfe, Verdächtige seien '
              'über europäische Flughäfen zu Verhören in frühere sowjetische '
              'Anlagen gebracht worden. Namen der Länder nennt der '
              'veröffentlichte Senatsbericht nicht. Sie sind geschwärzt oder '
              'durch Farben ersetzt. Der Europäische Gerichtshof für '
              'Menschenrechte wurde deutlicher: 2014 entschied er in zwei '
              'Fällen, dass Polen bei der geheimen Haft auf seinem Gebiet '
              'mitgewirkt hatte. Die Kläger hatten die Anlage Stare Kiejkuty '
              'genannt.',
          quellen: [_aGua, _aSen, _aEgmr],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'George W. Bush',
          rolle: 'Präsident der USA',
          text:
              'Zusätzlich zu den Terroristen, die in Guantanamo festgehalten '
              'werden, wurde eine kleine Zahl mutmaßlicher Anführer und '
              'Helfer von Terroristen, die im Krieg gefasst wurden, außerhalb '
              'der Vereinigten Staaten festgehalten und verhört, in einem '
              'eigenen Programm der Central Intelligence Agency.',
          original:
              'a small number of suspected terrorist leaders and operatives '
              'captured during the war have been held and questioned outside '
              'the United States, in a separate program operated by the '
              'Central Intelligence Agency.',
          wann: '6. September 2006',
          quelle: _aBush,
        ),
        AktenZeuge(
          name: 'Geheimdienstausschuss des US-Senats',
          rolle: 'Ergebnis Nummer 1 des Berichts',
          text:
              'Der Einsatz der verschärften Verhörmethoden durch die CIA war '
              'kein wirksames Mittel, um Erkenntnisse zu gewinnen oder '
              'Gefangene zur Zusammenarbeit zu bringen.',
          original:
              'The CIA\'s use of its enhanced interrogation techniques was '
              'not an effective means of acquiring intelligence or gaining '
              'cooperation from detainees.',
          wann: '2014',
          quelle: _aSen,
        ),
      ],
      offen: [
        'Was steht in den Teilen des Berichts, die geheim geblieben sind?',
        'Wer in Europa wusste, was auf eigenem Boden geschah?',
      ],
      frage:
          'Kann ein Land seine Werte verteidigen, indem es sie heimlich '
          'aussetzt?',
      quellen: [_aBush, _aSen, _aGua, _aEgmr],
    ),
    AktenThema(
      id: 'geleugnet_nsa',
      titel: 'NSA: „Nein, Sir“',
      zeit: '2013',
      kurz:
          'Unter Eid verneinte der Geheimdienstchef, dass Daten von Millionen '
          'Amerikanern gesammelt werden. Drei Monate später stand der Beleg '
          'in der Zeitung.',
      titelbild: _bGeleugnet17,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Seit Jahren ließ sich der Abhördienst NSA Telefondaten liefern: '
          'wer wann mit wem wie lange sprach. Erlaubt hatte das ein Gericht, '
          'das geheim tagt. Senator Ron Wyden saß im Geheimdienstausschuss '
          'und durfte nicht öffentlich sagen, was er dort erfahren hatte. '
          'Also stellte er am 12. März 2013 in offener Sitzung eine Frage, '
          'auf die man nur mit Ja oder Nein antworten konnte. James Clapper, '
          'der oberste Geheimdienstchef der USA, sagte Nein. Das Protokoll '
          'der Sitzung hält Frage und Antwort Wort für Wort fest. Wyden hakte '
          'noch einmal nach, und Clapper blieb dabei.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Die NSA hatte schon vorher erklärt, Akten über Millionen '
          'Amerikaner gebe es nicht. Am 6. Juni 2013 druckte der Guardian den '
          'geheimen Beschluss eines Gerichts. Danach musste der Anbieter '
          'Verizon täglich Daten zu allen Gesprächen seiner Kunden an die NSA '
          'geben, egal ob jemand verdächtig war. Die Unterlagen stammten von '
          'Edward Snowden. Clapper entschuldigte sich schriftlich beim '
          'Ausschuss. Seine Antwort sei eindeutig falsch gewesen. Die '
          'Regierung verteidigte die Sammlung als wichtiges Mittel gegen '
          'Terror.',
      wende: AktenWende(
        geleugnetWann: '12. März 2013',
        geleugnet:
            'Geheimdienstchef Clapper verneinte, dass die NSA Daten von '
            'Millionen Amerikanern sammle.',
        bestaetigtWann: '6. Juni 2013',
        bestaetigt:
            'Der Guardian druckte den Gerichtsbeschluss, der genau das '
            'anordnete.',
        quelle: _xGua,
      ),
      stationen: [
        AktenStation(
          '12. März 2013',
          'Clapper antwortet Wyden im Senat mit Nein.',
        ),
        AktenStation(
          '25. April 2013',
          'Das geheime Gericht erlaubt die Abfrage bei Verizon für drei '
              'Monate.',
        ),
        AktenStation(
          '6. Juni 2013',
          'Der Guardian veröffentlicht den Beschluss.',
        ),
        AktenStation(
          '2. Juli 2013',
          'Clappers Entschuldigung wird bekannt.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Metadaten oder Inhalte',
          'Der Beschluss betraf nicht den Inhalt der Gespräche. '
              'Gespeichert wurden Nummern, Zeitpunkt, Dauer und weitere '
              'Merkmale. Die Regierung nannte das harmlos. Kritiker sagten, '
              'aus solchen Daten lasse sich ablesen, wer krank ist, wer sich '
              'trennt und wer mit Reportern spricht.',
          quellen: [_xGua],
        ),
        AktenAbschnitt(
          'Warum die Frage so gestellt war',
          'Wyden erinnerte zuerst an den Satz des NSA-Chefs über '
              'angebliche Akten. Er wisse nicht, was damit gemeint sei, sagte '
              'er, deshalb wolle er ein klares Ja oder Nein. Was die '
              'Enthüllungen für Deutschland bedeuteten, liest du in der '
              'Deutschland-Akte.',
          quellen: [_xAnh],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Ron Wyden und James Clapper',
          rolle: 'Senator und Geheimdienstchef, öffentliche Anhörung',
          text:
              'Frage: „Sammelt die NSA irgendeine Art von Daten über '
              'Millionen oder Hunderte Millionen Amerikaner?“ Antwort: „Nein, '
              'Sir.“ „Nicht?“ „Nicht wissentlich.“',
          original:
              'does the NSA collect any type of data at all on millions, or '
              'hundreds of millions, of Americans? Director Clapper. No, sir. '
              'Senator Wyden. It does not? Director Clapper. Not wittingly.',
          wann: '12. März 2013',
          quelle: _xAnh,
        ),
        AktenZeuge(
          name: 'James Clapper',
          rolle: 'Geheimdienstchef, Brief an den Ausschuss',
          text:
              'Meine Antwort war eindeutig falsch, und dafür entschuldige ich '
              'mich.',
          original: 'My response was clearly erroneous - For which I apologize',
          wann: '2. Juli 2013',
          quelle: _xCbs,
        ),
      ],
      offen: [
        'Wie viele Abgeordnete kannten den Umfang der Sammlung und schwiegen?',
        'Welche Programme sind bis heute nicht bekannt?',
      ],
      frage:
          'Was soll ein Senator tun, wenn er die Wahrheit kennt, sie aber '
          'nicht sagen darf?',
      quellen: [_xAnh, _xGua, _xCbs],
    ),
    AktenThema(
      id: 'geleugnet_kunduz',
      titel: 'Kunduz: „ausschließlich Taliban“',
      zeit: '2009 bis 2011',
      kurz:
          'Nach einem Luftangriff, den ein deutscher Oberst angefordert '
          'hatte, sprach der Minister nur von toten Taliban. Das hielt nicht '
          'lange.',
      titelbild: _bGeleugnet18,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'In der Nacht zum 4. September 2009 steckten bei Kunduz zwei '
          'entführte Tanklaster auf einer Sandbank fest. Der deutsche Oberst '
          'vor Ort ließ sie aus der Luft bombardieren. Viele Menschen '
          'starben, darunter Bewohner der umliegenden Dörfer. Die Bundeswehr '
          'meldete am Morgen einen erfolgreichen Einsatz, bei dem '
          'Unbeteiligte vermutlich nicht zu Schaden gekommen seien. Berichte, '
          'die auf Zivilisten hindeuteten, lagen im Ministerium. Öffentlich '
          'wurde das erst nach und nach. Der Bundestag brauchte einen '
          'Untersuchungsausschuss und zwei Jahre, um den Ablauf zu klären.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Verteidigungsminister Franz Josef Jung sagte der Bild am Sonntag, '
          'nach seinen Informationen seien ausschließlich terroristische '
          'Taliban getötet worden. Schon am Tag nach dem Erscheinen schwächte '
          'er das ab. Am 26. November 2009 druckte die Bild-Zeitung einen '
          'Bericht, nach dem man im Ministerium schon früh von zivilen Opfern '
          'wusste. Einen Tag später trat Jung zurück. Sein Nachfolger '
          'Karl-Theodor zu Guttenberg nannte den Angriff erst angemessen, '
          'dann militärisch nicht angemessen. Ein Untersuchungsausschuss '
          'legte 2011 seinen Bericht vor.',
      wende: AktenWende(
        geleugnetWann: '6. September 2009',
        geleugnet:
            'Verteidigungsminister Jung sagte, es seien ausschließlich '
            'terroristische Taliban getötet worden.',
        bestaetigtWann: 'Ab dem 7. September 2009',
        bestaetigt:
            'Jung schwächte die Aussage ab. Die Ermittler des '
            'Generalbundesanwalts stellten Zivilisten unter den Opfern fest.',
        quelle: _dBt,
      ),
      stationen: [
        AktenStation(
          '4. September 2009',
          'Zwei Tanklaster werden bei Kunduz bombardiert.',
        ),
        AktenStation(
          '6. September 2009',
          'Jung spricht in der Zeitung ausschließlich von toten Taliban.',
        ),
        AktenStation(
          '26. November 2009',
          'Der Bundestag debattiert über zurückgehaltene Berichte.',
        ),
        AktenStation(
          '27. November 2009',
          'Jung tritt zurück.',
        ),
        AktenStation(
          '2011',
          'Der Untersuchungsausschuss legt seinen Bericht vor.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Wie viele Tote es gab',
          'Eine genaue Zahl gibt es nicht. Die unabhängige '
              'Menschenrechtskommission Afghanistans kam auf 102 Tote. Der '
              'Generalbundesanwalt stellte fest, dass Taliban und Zivilisten '
              'unter den Opfern waren, und beendete seine Ermittlungen.',
          quellen: [_dBt],
        ),
        AktenAbschnitt(
          'Wie der Oberst beurteilt wurde',
          'Die Mehrheit im Ausschuss kam zu dem Ergebnis, der Oberst habe '
              'nach bestem Wissen gehandelt, um seine Soldaten zu schützen. '
              'Die Opposition bewertete den Fall in eigenen Berichten anders. '
              'Beides steht im selben Dokument.',
          quellen: [_dBt],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Franz Josef Jung',
          rolle: 'Verteidigungsminister, in der Bild am Sonntag',
          text: 'ausschließlich terroristische Taliban getötet worden',
          wann: '6. September 2009',
          quelle: _dBt,
        ),
      ],
      offen: [
        'Wer im Ministerium wusste wann von zivilen Opfern?',
        'Wie viele Dorfbewohner starben in dieser Nacht?',
      ],
      frage:
          'Wie schnell muss eine Regierung zugeben, dass die erste Meldung '
          'nicht stimmte?',
      quellen: [_dBt, _dPl],
    ),
    AktenThema(
      id: 'geleugnet_tabak',
      titel: 'Tabak: „Ich glaube, Nikotin macht nicht süchtig“',
      zeit: '1994 bis 2017',
      kurz:
          'Sieben Konzernchefs verneinten vor dem Kongress, dass Nikotin '
          'süchtig macht. Ein Gericht verurteilte die Branche später wegen '
          'jahrzehntelanger Täuschung.',
      titelbild: _bGeleugnet19,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Am 14. April 1994 saßen die Chefs der sieben großen Tabakfirmen '
          'der USA vor einem Ausschuss des Kongresses. Einer nach dem anderen '
          'sollte sagen, ob Nikotin süchtig macht. Alle verneinten. Die '
          'eigenen Akten der Firmen erzählten eine andere Geschichte. Ein '
          'Bundesgericht wertete sie später aus. Es kam zu dem Schluss, dass '
          'die Konzerne die Öffentlichkeit jahrzehntelang über die Folgen des '
          'Rauchens getäuscht hatten. Sie hatten Zigaretten sogar absichtlich '
          'so gebaut, dass sie noch stärker süchtig machen.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Die Firmen sagten, Raucher könnten jederzeit aufhören. Zigaretten '
          'seien nicht mit harten Drogen vergleichbar. Am 22. September 1999 '
          'verklagte die US-Regierung die Branche. Am 17. August 2006 '
          'urteilte Richterin Gladys Kessler gegen die Konzerne. 2009 '
          'bestätigte das Berufungsgericht das Urteil in weiten Teilen, 2010 '
          'lehnte der Oberste Gerichtshof eine Prüfung ab. Um den Wortlaut '
          'der angeordneten Richtigstellungen stritten die Firmen noch '
          'jahrelang weiter. Erst im November 2017 liefen sie in Zeitungen '
          'und im Fernsehen.',
      wende: AktenWende(
        geleugnetWann: '14. April 1994',
        geleugnet:
            'Sieben Konzernchefs sagten im Kongress, sie glaubten nicht, dass '
            'Nikotin süchtig macht.',
        bestaetigtWann: '17. August 2006 und November 2017',
        bestaetigt:
            'Ein US-Bundesgericht stellte die Täuschung fest. Später mussten '
            'die Firmen sie in Anzeigen selbst richtigstellen.',
        quelle: _yDoj,
      ),
      stationen: [
        AktenStation(
          '14. April 1994',
          'Sieben Konzernchefs verneinen vor dem Kongress, dass Nikotin '
              'süchtig macht.',
        ),
        AktenStation(
          '22. September 1999',
          'Die US-Regierung klagt gegen die Branche.',
        ),
        AktenStation(
          '17. August 2006',
          'Das Gericht verurteilt die Konzerne.',
        ),
        AktenStation(
          '2010',
          'Der Oberste Gerichtshof lehnt eine Prüfung ab.',
        ),
        AktenStation(
          'November 2017',
          'Die ersten Richtigstellungen erscheinen.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Was in den Anzeigen stand',
          'Die Firmen mussten öffentlich mitteilen, wie Rauchen der '
              'Gesundheit schadet, dass es süchtig macht und dass leichte '
              'Zigaretten kaum Vorteile haben. Auch zum Passivrauchen und zur '
              'gezielten Bauart der Zigaretten gab es eine Anzeige. Zwischen '
              'Urteil und Anzeige lagen elf Jahre voller Einsprüche.',
          quellen: [_yLun, _yDoj],
        ),
        AktenAbschnitt(
          'Was die Richterin schrieb',
          'Kessler nannte die Folgen unermesslich: erschütternd viele '
              'Tote in jedem Jahr, Leid, wirtschaftlicher Schaden und eine '
              'schwere Last für das Gesundheitswesen. Ihr Urteil stützt sich '
              'auf ein Gesetz, das eigentlich gegen organisierte Kriminalität '
              'gemacht wurde.',
          quellen: [_yLun],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'William Campbell',
          rolle: 'Chef von Philip Morris USA, vor dem Kongress',
          text: 'Ich glaube, dass Nikotin nicht süchtig macht, ja.',
          original: 'I believe nicotine is not addictive, yes.',
          wann: '14. April 1994',
          quelle: _yAnh,
        ),
      ],
      offen: [
        'Wie viele Menschen hätten nicht angefangen, wenn die Firmen '
            'früher ehrlich gewesen wären?',
        'Wiederholt sich das Muster heute bei neuen Produkten mit Nikotin?',
      ],
      geld:
          '2016 gaben Philip Morris und R. J. Reynolds laut American Lung '
          'Association über 90 Millionen Dollar aus, um in drei Abstimmungen '
          'höhere Tabaksteuern zu verhindern.',
      frage: 'Wie viel ist ein Satz wert, der mit „Ich glaube“ anfängt?',
      quellen: [_yAnh, _yDoj, _yLun],
    ),
    AktenThema(
      id: 'geleugnet_pfas',
      titel: 'PFAS: das Gift im Trinkwasser',
      zeit: '1981 bis 2005',
      kurz:
          'DuPont fand eine Chemikalie im Blut von Schwangeren und im '
          'Trinkwasser der Nachbarn. Die Behörde erfuhr es erst durch einen '
          'Anwalt.',
      titelbild: _bGeleugnet20,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Im Werk Washington Works in West Virginia benutzte DuPont die '
          'Chemikalie PFOA, unter anderem für Teflon-Produkte. 1981 fand die '
          'Firma den Stoff im Blut schwangerer Arbeiterinnen. Mindestens eine '
          'Frau hatte ihn an ihr ungeborenes Kind weitergegeben. Mitte der '
          '1980er Jahre wies DuPont PFOA im Trinkwasser von Nachbargemeinden '
          'nach. Die Werte lagen teils über der Grenze, die sich die Firma '
          'selbst gesetzt hatte. Gemeldet hat DuPont das der Umweltbehörde '
          'EPA nicht. So blieb das Wissen in der Firma, während die Leute '
          'weiter aus der Leitung tranken.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          '1997 fragte die EPA ausdrücklich nach Daten zu PFOA. Laut EPA '
          'legte DuPont nicht alles vor. Erst am 6. März 2001 schickte der '
          'Anwalt Robert Bilott der Behörde Papiere aus einem Prozess, den er '
          'für Anwohner führte. 2004 ging die EPA gegen DuPont vor. Am 14. '
          'Dezember 2005 zahlte die Firma 10,25 Millionen Dollar Strafe und '
          'sagte 6,25 Millionen für Umweltprojekte zu. Es war damals die '
          'höchste Verwaltungsstrafe in der Geschichte der Behörde. Es war '
          'ein Vergleich, kein Urteil. Ein Gericht hat die Vorwürfe der '
          'Behörde in diesem Verfahren also nicht geprüft.',
      wende: AktenWende(
        geleugnetWann: '1981 bis 2001',
        geleugnet:
            'DuPont meldete der EPA die Funde im Blut und im Trinkwasser '
            'nicht, auch nicht vollständig auf Nachfrage.',
        bestaetigtWann: '14. Dezember 2005',
        bestaetigt:
            'Im Vergleich mit der EPA zahlte DuPont 10,25 Millionen Dollar '
            'wegen der nicht gemeldeten Informationen.',
        quelle: _pEpa5,
      ),
      stationen: [
        AktenStation(
          '1981',
          'DuPont findet PFOA im Blut schwangerer Arbeiterinnen.',
        ),
        AktenStation(
          'Mitte der 1980er Jahre',
          'Der Stoff wird im Trinkwasser der Umgebung nachgewiesen.',
        ),
        AktenStation(
          '1997',
          'Die EPA fragt nach Daten, bekommt aber nicht alle.',
        ),
        AktenStation(
          '6. März 2001',
          'Der Anwalt Robert Bilott schickt der EPA die Papiere.',
        ),
        AktenStation(
          '8. Juli 2004',
          'Die EPA geht gegen DuPont vor.',
        ),
        AktenStation(
          '14. Dezember 2005',
          'DuPont stimmt dem Vergleich zu.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Der Grenzwert schrumpft',
          '2002 galten an diesem Ort 150 Teile pro Milliarde im '
              'Trinkwasser als Schwelle. 2006 waren es nur noch 0,50 und 2009 '
              'noch 0,40. 2017 wurde die Schwelle dort auf 70 Teile pro '
              'Billion gesenkt. Das ist rund zweitausendmal strenger als am '
              'Anfang. So schnell änderte sich das Wissen, als die Daten '
              'endlich auf dem Tisch lagen.',
          quellen: [_pWas],
        ),
        AktenAbschnitt(
          'Warum die Probe von 1981 so wichtig war',
          'Die EPA schrieb, bis dahin habe es keine Daten vom Menschen '
              'gegeben, die den Übergang von der Mutter auf das Kind zeigen. '
              'Genau diese Information blieb 20 Jahre lang in der Firma '
              'liegen. Das Gesetz verlangt, solche Hinweise sofort zu melden.',
          quellen: [_pMemo, _pEpa4],
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'US-Umweltbehörde EPA',
          rolle: 'Mitteilung zum Vergleich mit DuPont',
          text:
              'die höchste Verwaltungsstrafe, die die EPA je nach einem '
              'Umweltgesetz des Bundes erwirkt hat',
          original:
              'the largest civil administrative penalty EPA has ever obtained '
              'under any federal environmental statute',
          wann: '14. Dezember 2005',
          quelle: _pEpa5,
        ),
      ],
      offen: [
        'Wie viele Menschen tranken das Wasser, ohne es zu wissen?',
        'Bei welchen Stoffen liegen heute Daten in Firmenarchiven, die '
            'niemand kennt?',
      ],
      geld:
          '10,25 Millionen Dollar Strafe und 6,25 Millionen Dollar für '
          'Umweltprojekte. Das Gesetz erlaubte bis zu 27.500 Dollar für jeden '
          'Tag, an dem eine Meldung fehlte.',
      frage:
          'Wer sollte prüfen, was Firmen über ihre eigenen Stoffe '
          'herausfinden?',
      quellen: [_pEpa4, _pEpa5, _pMemo, _pWas],
    ),
    AktenThema(
      id: 'geleugnet_diesel',
      titel: 'Der Abgasbetrug von Volkswagen',
      zeit: '2006 bis 2017',
      kurz:
          'Auf dem Prüfstand sauber, auf der Straße bis zu 40-mal '
          'schmutziger. Volkswagen wusste es und führte die Behörden in die '
          'Irre.',
      titelbild: _bGeleugnet21,
      erzaehltTitel: 'Was verborgen wurde',
      erzaehlt:
          'Volkswagen warb in den USA mit sauberem Diesel. In den Autos '
          'steckte eine Software, die erkannte, ob der Wagen auf dem '
          'Prüfstand stand. Nur dann arbeitete die Abgasreinigung voll. Auf '
          'der Straße stießen die Autos bis zu 40-mal so viel Stickoxid aus '
          'wie erlaubt. 2014 fiel Forschern der Universität von West Virginia '
          'der Unterschied auf. In Wolfsburg wusste man, warum. Vorgesetzte '
          'beschlossen laut dem späteren Schuldeingeständnis, den Behörden '
          'den Grund nicht zu nennen, sondern nur scheinbar mitzuarbeiten.',
      unterlagenTitel: 'Was gesagt wurde und was herauskam',
      unterlagen:
          'Mehr als ein Jahr lang erklärte Volkswagen die Werte mit anderen '
          'Ursachen. Am 3. September 2015 räumte die Firma gegenüber den '
          'Behörden ein, dass es eine Abschalteinrichtung gab. Am 18. '
          'September machte die EPA den Fall öffentlich. Kurz davor hatten '
          'Mitarbeiter in Deutschland noch Unterlagen vernichtet. Im Januar '
          '2017 bekannte sich Volkswagen in den USA schuldig und stimmte '
          'einer Strafe von 2,8 Milliarden Dollar zu. Betroffen waren dort '
          'rund 590.000 Autos. Gegen Zahlung und Auflagen endete damit das '
          'Strafverfahren gegen die Firma.',
      wende: AktenWende(
        geleugnetWann: '2014 bis Sommer 2015',
        geleugnet:
            'Volkswagen verschwieg den US-Behörden auf ihre Fragen, dass eine '
            'Abschalteinrichtung die Ursache war.',
        bestaetigtWann: '3. September 2015',
        bestaetigt:
            'Volkswagen gab die Software gegenüber den Behörden zu. Am 18. '
            'September machte die EPA sie öffentlich.',
        quelle: _vDoj,
      ),
      stationen: [
        AktenStation(
          'Ab 2009',
          'Die Autos mit der Software werden in den USA verkauft.',
        ),
        AktenStation(
          'März 2014',
          'Eine Studie zeigt zu hohe Werte auf der Straße.',
        ),
        AktenStation(
          '3. September 2015',
          'Volkswagen räumt die Software gegenüber den Behörden ein.',
        ),
        AktenStation(
          '18. September 2015',
          'Die EPA macht den Verstoß öffentlich.',
        ),
        AktenStation(
          'Januar 2017',
          'Volkswagen bekennt sich in den USA schuldig.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Wie der Betrug entstand',
          'Laut Vereinbarung mit der US-Justiz merkten die Ingenieure, '
              'dass der neue Motor die Grenzwerte in den USA nicht einhalten '
              'konnte, ohne an anderer Stelle zu leiden. Also bauten sie die '
              'Prüfstandserkennung ein. Ingenieure, die Bedenken vorbrachten, '
              'sollten ihre Unterlagen vernichten.',
          quellen: [_vDoj],
        ),
        AktenAbschnitt(
          'Kleines Labor, großer Fall',
          'Aufgeflogen ist alles durch Messungen auf der Straße. Der '
              'Forschungsverein ICCT hatte sie bei der Universität in Auftrag '
              'gegeben. Ohne diese Studie wäre der Unterschied zwischen Labor '
              'und Straße vielleicht noch lange unbemerkt geblieben.',
          quellen: [_vDoj, _vEpa],
        ),
      ],
      offen: [
        'Wie weit nach oben reichte das Wissen in der Firma?',
        'Wie viele Menschen wurden durch die zusätzlichen Abgase krank?',
      ],
      geld:
          '2,8 Milliarden Dollar Strafe im US-Strafverfahren. Dazu kamen '
          'zivile Vergleiche und Rückkäufe.',
      frage:
          'Wem traust du bei Messwerten: dem Hersteller, dem Staat oder '
          'unabhängigen Forschern?',
      quellen: [_vDoj, _vEpa],
    ),
  ],
);
