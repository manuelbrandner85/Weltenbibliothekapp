// Places of the Vorhang map: think tanks, banks, secret services, orders,
// media houses and universities. Every connection names its source.

import 'karten_modell.dart';

const allVorhangCenters = <KartenOrt>[
  KartenOrt(
    name: 'Weltwirtschaftsforum',
    badge: 'WEF',
    founded: '1971 von Klaus Schwab gegründet, Sitz in Cologny bei Genf',
    influence: 'Wirtschaft, Politik, Medien',
    description:
        'Jeden Januar treffen sich in Davos Vorstände, Regierungschefs, Forscher und Journalisten. Das Forum ist eine Schweizer Stiftung, die von zahlenden Mitgliedsfirmen getragen wird. Beschlüsse fasst es nicht. Sein Gewicht liegt darin, wer sich dort kennenlernt und welche Themen danach überall auf dem Tisch liegen.\n\nBekannt wurden vor allem zwei Schlagworte: die „Vierte industrielle Revolution“ und 2020 der „Great Reset“. Das zweite war der Titel einer Initiative zum Neustart nach der Pandemie. Viele Menschen lesen darin einen Plan zur Umgestaltung der Gesellschaft von oben. Das Forum selbst beschreibt es als Vorschlagssammlung.\n\nKlaus Schwab gab im April 2025 alle Ämter ab. Sein Nachfolger Peter Brabeck-Letmathe ging schon im August 2025 wieder und sprach von einem vergifteten Arbeitsklima.',
    category: 'thinktank',
    land: 'Schweiz',
    lat: 46.80,
    lng: 9.84,
    punkte: [
      'Seit August 2025 führen Larry Fink (BlackRock) und André Hoffmann (Roche) das Kuratorium übergangsweise.',
      'Im Frühjahr 2027 soll Christine Lagarde den Vorsitz übernehmen.',
    ],
    leute: [
      'Klaus Schwab (Gründer, Vorsitz bis April 2025)',
      'Larry Fink (Vorsitz übergangsweise seit August 2025)',
      'André Hoffmann (Vorsitz übergangsweise seit August 2025)',
    ],
    verbindungen: [
      KartenVerbindung(
        'BlackRock',
        'Larry Fink leitet BlackRock und seit August 2025 gemeinsam mit André Hoffmann das Kuratorium des Forums.',
        '2025',
        'Wikipedia: Weltwirtschaftsforum | https://de.wikipedia.org/wiki/Weltwirtschaftsforum',
      ),
      KartenVerbindung(
        'Europäische Zentralbank',
        'Christine Lagarde soll nach ihrer Zeit an der Spitze der EZB den Vorsitz des Forums übernehmen.',
        '2026',
        'Wikipedia: Weltwirtschaftsforum | https://de.wikipedia.org/wiki/Weltwirtschaftsforum',
      ),
    ],
    quellen: [
      'Wikipedia: Weltwirtschaftsforum | https://de.wikipedia.org/wiki/Weltwirtschaftsforum',
      'Weltwirtschaftsforum, eigene Seite | https://www.weforum.org/about/world-economic-forum/',
    ],
    videos: [
      'ZV-aFIl6ZD4',
      'guVZnac1zdM',
    ],
    alteNamen: [
      'World Economic Forum',
    ],
    auch: [
      'materie|Davos - World Economic Forum',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/51/World_Economic_Forum_headquarters_%28cropped%29.jpg/960px-World_Economic_Forum_headquarters_%28cropped%29.jpg',
  ),
  KartenOrt(
    name: 'Bilderberg-Konferenz',
    badge: 'Bilderberg',
    founded: 'Mai 1954, Hotel de Bilderberg in Oosterbeek (Niederlande)',
    influence: 'Politik, Wirtschaft, Militär, Medien',
    description:
        '''Einmal im Jahr treffen sich rund 120 bis 150 Geladene aus Europa und Nordamerika für drei Tage in einem abgeschirmten Hotel. Eingeladen hatte 1954 Prinz Bernhard der Niederlande, die Idee kam von Józef Retinger. Es gibt keine Mitglieder, keine Abstimmungen und keine Erklärung am Ende.

Anders als oft erzählt wird, veröffentlicht die Konferenz heute vorab die Themen und die Teilnehmerliste. Was im Saal gesagt wird, bleibt vertraulich: Wer teilnimmt, darf Gehörtes verwenden, aber nicht sagen, von wem es stammt. Genau das ist der Kern der Kritik. Minister und Konzernchefs reden dort über öffentliche Fragen, ohne dass die Öffentlichkeit erfährt, was besprochen wurde.

Die Bilderberg-Konferenz ist ein jährliches privates Treffen von ca. 120-150 Spitzenpolitikern, Industriellen, Bankern und Medienmagnaten. Gegründet 1954. Was dort gesprochen wird, bleibt vertraulich. Themen und Teilnehmer stehen heute vorab im Netz.

Was Forschung und Behörden sagen
Bilderberg-Treffen fördern Dialog zwischen Europa und Nordamerika. Informelle Diskussionen über Politik, Wirtschaft, Sicherheit. Keine Beschlüsse, nur Gedankenaustausch. Teilnehmer: Staats- und Regierungschefs, CEOs, Nobelpreisträger. Chatham House Rule: Vertrauliche Diskussionen für offenen Dialog. Ziel: Transatlantische Verständigung.

Was andere vermuten
Weltregierung und neue Weltordnung
Schattenregierung: Die echten Machthaber treffen sich bei Bilderberg - nicht bei UN oder G7. Neue Weltordnung: Bilderberg plant Weltregierung, Abschaffung von Nationalstaaten, globale Kontrolle. Teilnehmer-Korrelation: Viele Politiker werden NACH Bilderberg-Teilnahme zu Kanzlern/Präsidenten - Auswahl der Kandidaten? Tony Blair, Bill Clinton, Angela Merkel: Alle bei Bilderberg vor Amtsantritt. Elite-Zirkel: Überschneidung mit Council on Foreign Relations, Trilaterale Kommission, Skull & Bones. 2008 Finanzkrise: Bei Bilderberg 2006 diskutiert - geplanter Crash? EU-Integration: Bilderberg förderte seit 1950er EU-Superstaat. Brexit: Bilderberg wollte Remain - scheiterte. Migration: Bilderberg diskutierte Migrationsströme VOR 2015. Medien-Kontrolle: Chefredakteure & Verleger nehmen teil - berichten sie noch frei darüber?

Worauf sich das stützt
• Erstes Treffen: Hotel de Bilderberg, Niederlande (29.-31. Mai 1954) - 50 Teilnehmer
• Teilnehmerlisten: Seit 2010 teilweise veröffentlicht (Druck von Aktivisten)
• Henry Kissinger: Regelmäßiger Teilnehmer seit 1957 - Steering Committee
• Angela Merkel: Teilnahme 2005 - wurde Kanzlerin im selben Jahr
• Tony Blair: Teilnahme 1993 - wurde Premier 1997
• Chatham House Rule: "Participants are free to use information, but cannot identify source"
• Große Medien berichteten jahrzehntelang kaum über die Treffen''',
    category: 'secret',
    land: 'Niederlande',
    lat: 51.98,
    lng: 5.83,
    punkte: [
      'Prinz Bernhard verlor den Vorsitz 1976, als seine Rolle im Lockheed-Bestechungsskandal herauskam.',
      'Die Teilnehmerlisten der letzten Jahre kannst du auf der Seite der Konferenz selbst nachlesen.',
    ],
    leute: [
      'Prinz Bernhard der Niederlande (Vorsitz 1954 bis 1976)',
      'Józef Retinger (Ideengeber)',
      'Étienne Davignon (früherer Vorsitzender)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Trilaterale Kommission',
        'David Rockefeller regte die Trilaterale Kommission an, nachdem er bei Bilderberg keine japanischen Gäste durchsetzen konnte.',
        '1973',
        'Wikipedia: Trilaterale Kommission | https://de.wikipedia.org/wiki/Trilaterale_Kommission',
      ),
      KartenVerbindung(
        'Chatham House',
        'Bei den Konferenzen gilt die Regel von Chatham House: Inhalte ja, Namen nein.',
        'seit 1954',
        'Wikipedia: Bilderberg-Konferenz | https://de.wikipedia.org/wiki/Bilderberg-Konferenz',
      ),
      KartenVerbindung(
        'Googleplex',
        'Eric Schmidt, lange Chef von Google, nahm mehrfach teil.',
        'ab 2007',
        'Wikipedia: Eric Schmidt | https://de.wikipedia.org/wiki/Eric_Schmidt',
      ),
    ],
    quellen: [
      'Wikipedia: Bilderberg-Konferenz | https://de.wikipedia.org/wiki/Bilderberg-Konferenz',
      'Bilderberg Meetings, eigene Seite mit Teilnehmerlisten | https://www.bilderbergmeetings.org/',
      'Bilderberg Participant Lists (2010-2024) - Offizielle Website (teilweise)',
      'Daniel Estulin: "The True Story of the Bilderberg Group" (2009) - 350 Seiten',
      'Jim Tucker: "Bilderberg Diary" (2012) - Investigativer Journalist, 50 Jahre Recherche',
      'Chatham House Rule: Official Bilderberg Conference Website',
      'Steering Committee Members: Henry Kissinger (seit 1957), David Rockefeller (1954-2017)',
      'Pre-Bilderberg Politicians: Tony Blair (1993), Bill Clinton (1991), Angela Merkel (2005)',
    ],
    videos: [
      'MVE9MZjzTvA',
    ],
    akten: [
      'elitentreffen_bilderberg',
      'akten_schrank_kissinger',
    ],
    alteNamen: [
      'Bilderberg-Gruppe',
      'Bilderberg-Treffen - Verschiedene Orte',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Bilderberg_-_Oosterbeek.jpg/960px-Bilderberg_-_Oosterbeek.jpg',
    stichworte: [
      'Bilderberg',
      'Elite',
      'Geheimtreffen',
      'NWO',
      'Illuminati',
      'Globalisten',
      'Kissinger',
    ],
    bilder: [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/58/Bernhard_of_Lippe-Biesterfeld_1976.jpg/960px-Bernhard_of_Lippe-Biesterfeld_1976.jpg',
    ],
  ),
  KartenOrt(
    name: 'Council on Foreign Relations',
    badge: 'CFR',
    founded: '1921 in New York gegründet',
    influence: 'Außenpolitik der USA',
    description:
        'Der Rat ist eine private Denkfabrik mit Sitz in New York und Washington. Zu den Gründern gehörten Präsidentenberater Edward M. House, der Bankier Paul Warburg und der Journalist Walter Lippmann. Der CFR gibt die Zeitschrift „Foreign Affairs“ heraus, in der viele außenpolitische Ideen zuerst auftauchten.\n\nIm Zweiten Weltkrieg arbeitete der Rat in einem eigenen Projekt der US-Regierung zu, bezahlt von der Rockefeller-Stiftung. Laurence Shoup und William Minter zählten später nach: Von 502 hohen Regierungsleuten der Jahre 1945 bis 1972 war mehr als die Hälfte Mitglied. Das zeigt Nähe. Ob daraus Steuerung wird, darüber streiten Historiker bis heute.',
    category: 'thinktank',
    land: 'USA',
    lat: 40.769,
    lng: -73.966,
    punkte: [
      'Präsident ist seit Juni 2023 Michael Froman, Vorsitzender des Vorstands ist David Rubenstein von der Beteiligungsfirma Carlyle.',
    ],
    leute: [
      'Michael Froman (Präsident seit 2023)',
      'David Rubenstein (Vorsitzender des Vorstands)',
      'Henry Kissinger (schrieb hier 1957 sein erstes bekanntes Buch)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Rockefeller Foundation',
        'Die Stiftung bezahlte die Kriegs- und Friedensstudien, mit denen der CFR der US-Regierung zuarbeitete.',
        '1939',
        'Wikipedia: Council on Foreign Relations | https://de.wikipedia.org/wiki/Council_on_Foreign_Relations',
      ),
      KartenVerbindung(
        'Chatham House',
        'Beide Häuser gehen auf dieselbe Gruppe von Beratern der Pariser Friedenskonferenz zurück.',
        '1920 und 1921',
        'Wikipedia: Chatham House | https://de.wikipedia.org/wiki/Chatham_House',
      ),
      KartenVerbindung(
        'Trilaterale Kommission',
        'David Rockefeller führte den CFR und gründete gleichzeitig die Trilaterale Kommission.',
        '1973',
        'Wikipedia (englisch): Trilateral Commission | https://en.wikipedia.org/wiki/Trilateral_Commission',
      ),
      KartenVerbindung(
        'Brookings Institution',
        'Leo Pasvolsky arbeitete für beide Häuser und entwarf im Außenministerium die Grundzüge der Vereinten Nationen.',
        '1943 bis 1945',
        'Wikipedia: Council on Foreign Relations | https://de.wikipedia.org/wiki/Council_on_Foreign_Relations',
      ),
    ],
    quellen: [
      'Wikipedia: Council on Foreign Relations | https://de.wikipedia.org/wiki/Council_on_Foreign_Relations',
      'Council on Foreign Relations, eigene Seite | https://www.cfr.org/about',
    ],
    akten: [
      'akten_schrank_kissinger',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/Harold_Pratt_House_004.JPG/960px-Harold_Pratt_House_004.JPG',
  ),
  KartenOrt(
    name: 'Trilaterale Kommission',
    badge: 'Trilateral',
    founded: 'Juli 1973, David Rockefeller und Zbigniew Brzeziński',
    influence: 'Absprache zwischen Nordamerika, Europa und Asien',
    description:
        'Rund 400 Mitglieder aus Nordamerika, Europa und dem asiatisch-pazifischen Raum gehören dazu: Unternehmer, Wissenschaftler, Politiker außer Dienst. Wer in eine Regierung eintritt, lässt die Mitgliedschaft ruhen. Einen einzigen Sitz gibt es nicht, jede Region hat ein eigenes Büro. Der Punkt auf der Karte zeigt das Büro in Washington.\n\nAuffällig wurde die Kommission 1977. Präsident Jimmy Carter war Mitglied gewesen und holte eine ganze Reihe weiterer Mitglieder in seine Regierung, darunter Brzeziński. Der Bericht „Die Krise der Demokratie“ von 1975 klagte, die Bürger verlangten zu viel von ihren Regierungen. Kritiker zitieren ihn bis heute.',
    category: 'thinktank',
    land: 'USA',
    lat: 38.9065,
    lng: -77.0420,
    punkte: [
      'Vorsitzender der europäischen Gruppe ist seit Januar 2022 Axel Weber, früher Präsident der Bundesbank.',
    ],
    leute: [
      'David Rockefeller (Gründer)',
      'Zbigniew Brzeziński (Gründungsdirektor)',
      'Jimmy Carter (Mitglied vor seiner Präsidentschaft)',
      'Axel Weber (Vorsitz Europa seit 2022)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Council on Foreign Relations',
        'David Rockefeller führte den CFR und gründete gleichzeitig die Trilaterale Kommission.',
        '1973',
        'Wikipedia (englisch): Trilateral Commission | https://en.wikipedia.org/wiki/Trilateral_Commission',
      ),
      KartenVerbindung(
        'Bilderberg-Konferenz',
        'David Rockefeller regte die Trilaterale Kommission an, nachdem er bei Bilderberg keine japanischen Gäste durchsetzen konnte.',
        '1973',
        'Wikipedia: Trilaterale Kommission | https://de.wikipedia.org/wiki/Trilaterale_Kommission',
      ),
      KartenVerbindung(
        'Atlantik-Brücke',
        'Sigmar Gabriel leitet die Atlantik-Brücke und gehört der Trilateralen Kommission an.',
        'seit 2019',
        'Wikipedia: Trilaterale Kommission | https://de.wikipedia.org/wiki/Trilaterale_Kommission',
      ),
      KartenVerbindung(
        'Harvard Kennedy School',
        'Graham Allison und Joseph Nye von der Kennedy School gehörten zu den Mitgliedern, Nye leitete die nordamerikanische Gruppe.',
        'ab 2008',
        'Wikipedia (englisch): Trilateral Commission | https://en.wikipedia.org/wiki/Trilateral_Commission',
      ),
    ],
    quellen: [
      'Wikipedia: Trilaterale Kommission | https://de.wikipedia.org/wiki/Trilaterale_Kommission',
      'Wikipedia (englisch): Trilateral Commission | https://en.wikipedia.org/wiki/Trilateral_Commission',
      'Trilaterale Kommission, eigene Seite | https://www.trilateral.org/about/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a3/David_Rockefeller%2C_1984_%28cropped%29_%282%29.jpg/960px-David_Rockefeller%2C_1984_%28cropped%29_%282%29.jpg',
  ),
  KartenOrt(
    name: 'Chatham House',
    badge: 'RIIA',
    founded: '1920 in London als Royal Institute of International Affairs',
    influence: 'Britische Außenpolitik',
    description:
        'Chatham House ist das britische Gegenstück zum CFR. Es forscht zu Außen- und Sicherheitspolitik, berät Regierungen und lädt Staatsgäste ein. Geld kommt von Firmenmitgliedern, Stiftungen und Regierungen.\n\nWeltbekannt ist die Regel des Hauses: Du darfst verwenden, was du in einer Sitzung hörst, aber nicht verraten, wer es gesagt hat und wer dabei war. Sie soll offene Gespräche möglich machen. Gleichzeitig sorgt sie dafür, dass Außenstehende nicht nachvollziehen können, wer welche Idee eingebracht hat. Viele Konferenzen weltweit haben sie übernommen.',
    category: 'thinktank',
    land: 'Großbritannien',
    lat: 51.507,
    lng: -0.135,
    punkte: [
      '2022 erklärte Russland das Institut zur unerwünschten Organisation.',
    ],
    leute: [
      'Lionel Curtis (Mitgründer)',
      'Robert Cecil (erster Vorsitz)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Gates Foundation',
        'Die Stiftung hat einzelne Projekte des Instituts bezahlt.',
        'ohne festes Jahr',
        'Wikipedia: Chatham House | https://de.wikipedia.org/wiki/Chatham_House',
      ),
      KartenVerbindung(
        'Rockefeller Foundation',
        'Auch die Rockefeller-Stiftung förderte einzelne Projekte des Instituts.',
        'ohne festes Jahr',
        'Wikipedia: Chatham House | https://de.wikipedia.org/wiki/Chatham_House',
      ),
      KartenVerbindung(
        'Bilderberg-Konferenz',
        'Bei den Konferenzen gilt die Regel von Chatham House: Inhalte ja, Namen nein.',
        'seit 1954',
        'Wikipedia: Bilderberg-Konferenz | https://de.wikipedia.org/wiki/Bilderberg-Konferenz',
      ),
      KartenVerbindung(
        'Council on Foreign Relations',
        'Beide Häuser gehen auf dieselbe Gruppe von Beratern der Pariser Friedenskonferenz zurück.',
        '1920 und 1921',
        'Wikipedia: Chatham House | https://de.wikipedia.org/wiki/Chatham_House',
      ),
      KartenVerbindung(
        'All Souls College in Oxford',
        'Lionel Curtis war Mitglied von All Souls und gründete Chatham House mit.',
        '1920',
        'Wikipedia (englisch): Lionel Curtis | https://en.wikipedia.org/wiki/Lionel_Curtis',
      ),
    ],
    quellen: [
      'Wikipedia: Chatham House | https://de.wikipedia.org/wiki/Chatham_House',
      'Chatham House, die Regel im Wortlaut | https://www.chathamhouse.org/about-us/chatham-house-rule',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Chatham_House_over_the_Jubilee_weekend_%287345325368%29.jpg/960px-Chatham_House_over_the_Jubilee_weekend_%287345325368%29.jpg',
  ),
  KartenOrt(
    name: 'Mont Pelerin Society',
    badge: 'MPS',
    founded:
        'April 1947 am Mont Pèlerin in der Schweiz, Friedrich August von Hayek',
    influence: 'Wirtschaftsdenken',
    description:
        '1947 lud der Ökonom Friedrich von Hayek 36 Gleichgesinnte in ein Hotel über dem Genfersee ein. Sie waren überzeugt, dass der Staat nach dem Krieg zu viel lenkt, und wollten dem freien Markt wieder Geltung verschaffen. Daraus wurde ein dauerhaftes Netz von heute über 1000 Wissenschaftlern, Unternehmern und Publizisten.\n\nBeschlüsse fasst die Gesellschaft nicht, sie wirkt über Ideen und Bekanntschaften. Acht Mitglieder bekamen bis 2014 den Wirtschaftspreis im Gedenken an Alfred Nobel, unter ihnen Hayek und Milton Friedman. Ihre Gedanken prägten ab 1979 die Politik von Margaret Thatcher und Ronald Reagan.',
    category: 'thinktank',
    land: 'Schweiz',
    lat: 46.50,
    lng: 6.62,
    leute: [
      'Friedrich August von Hayek (Gründer)',
      'Milton Friedman',
      'Ludwig von Mises',
      'Karl Popper (Teilnehmer 1947)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Heritage Foundation',
        'Edwin Feulner, Mitgründer der Heritage Foundation, leitete auch die Mont Pelerin Society.',
        '2014',
        'Wikipedia (englisch): Edwin Feulner | https://en.wikipedia.org/wiki/Edwin_Feulner',
      ),
      KartenVerbindung(
        'London School of Economics',
        'Hayek lehrte an der LSE, als er die Gesellschaft gründete.',
        '1947',
        'Wikipedia: Mont Pelerin Society | https://de.wikipedia.org/wiki/Mont_Pelerin_Society',
      ),
    ],
    quellen: [
      'Wikipedia: Mont Pelerin Society | https://de.wikipedia.org/wiki/Mont_Pelerin_Society',
      'Mont Pelerin Society, eigene Seite | https://www.montpelerin.org/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7f/Friedrich_Hayek_portrait.jpg/960px-Friedrich_Hayek_portrait.jpg',
  ),
  KartenOrt(
    name: 'Atlantic Council',
    badge: 'AC',
    founded: '1961 in Washington gegründet',
    influence: 'NATO und Sicherheitspolitik',
    description:
        'Diese Denkfabrik will die Führungsrolle der USA und das Bündnis mit Europa stärken. Im Vorstand sitzen frühere Minister, Generäle und Konzernchefs. Der Wechsel zwischen Haus und Regierung ist üblich: Chuck Hagel ging 2013 vom Vorsitz ins Verteidigungsministerium.\n\nWer bezahlt, steht jedes Jahr in einer eigenen Spenderliste. Darauf findest du Regierungen, Rüstungsfirmen und Technikkonzerne. 2014 beschrieb die New York Times, wie ausländische Regierungen US-Denkfabriken Geld geben und so Gehör finden. Der Atlantic Council gehörte zu den genannten Häusern.',
    category: 'thinktank',
    land: 'USA',
    lat: 38.901,
    lng: -77.038,
    leute: [
      'Brent Scowcroft (früherer Vorsitzender)',
      'Chuck Hagel (Vorsitz bis 2013, dann Verteidigungsminister)',
      'Jon Huntsman (Vorsitz ab 2014)',
    ],
    verbindungen: [
      KartenVerbindung(
        'NATO-Hauptquartier',
        'Die Denkfabrik wurde gegründet, um in den USA für das Bündnis zu werben.',
        '1961',
        'Wikipedia: Atlantic Council | https://de.wikipedia.org/wiki/Atlantic_Council',
      ),
      KartenVerbindung(
        'Pentagon',
        'Chuck Hagel wechselte vom Vorsitz des Atlantic Council an die Spitze des Verteidigungsministeriums.',
        '2013',
        'Wikipedia: Atlantic Council | https://de.wikipedia.org/wiki/Atlantic_Council',
      ),
    ],
    quellen: [
      'Wikipedia: Atlantic Council | https://de.wikipedia.org/wiki/Atlantic_Council',
      'Wikipedia (englisch): Atlantic Council | https://en.wikipedia.org/wiki/Atlantic_Council',
      'Atlantic Council, Liste der Spender | https://www.atlanticcouncil.org/in-depth-research-reports/report/annual-report/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/72/Atlantic_Council_%2855265049794%29.jpg/960px-Atlantic_Council_%2855265049794%29.jpg',
  ),
  KartenOrt(
    name: 'Brookings Institution',
    badge: 'Brookings',
    founded: '1916 in Washington, Robert Somers Brookings',
    influence: 'Innen- und Wirtschaftspolitik der USA',
    description:
        'Brookings ist eine der ältesten und größten Denkfabriken der Vereinigten Staaten. Hier arbeiten Ökonomen, frühere Minister und Diplomaten. Das Haus nennt sich unabhängig, steht aber der Demokratischen Partei näher als der Republikanischen.\n\n2014 berichtete die New York Times, dass Katar der Denkfabrik 14,8 Millionen Dollar zugesagt hatte. Forscher des Hauses sagten, sie hätten danach auf Kritik an der Regierung in Doha verzichtet. Brookings widersprach. Im Juni 2022 trat Präsident John Allen zurück, weil gegen ihn wegen Werbung für Katar ermittelt wurde. Das Verfahren endete 2023 ohne Anklage.',
    category: 'thinktank',
    land: 'USA',
    lat: 38.906,
    lng: -77.040,
    punkte: [
      'Präsidentin ist seit 2023 Cecilia Rouse, zuvor Beraterin von Joe Biden.',
    ],
    leute: [
      'Robert Somers Brookings (Gründer)',
      'Cecilia Rouse (Präsidentin seit 2023)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Council on Foreign Relations',
        'Leo Pasvolsky arbeitete für beide Häuser und entwarf im Außenministerium die Grundzüge der Vereinten Nationen.',
        '1943 bis 1945',
        'Wikipedia: Council on Foreign Relations | https://de.wikipedia.org/wiki/Council_on_Foreign_Relations',
      ),
    ],
    quellen: [
      'Wikipedia: Brookings Institution | https://de.wikipedia.org/wiki/Brookings_Institution',
      'Brookings, eigene Seite | https://www.brookings.edu/about-us/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/98/The_Brookings_Institution_%2853822779298%29.jpg/960px-The_Brookings_Institution_%2853822779298%29.jpg',
  ),
  KartenOrt(
    name: 'RAND Corporation',
    badge: 'RAND',
    founded: '1946 als Projekt der US-Luftwaffe, seit 1948 eigenständig',
    influence: 'Militär, Technik, Planung',
    description:
        'Nach dem Zweiten Weltkrieg wollte die US-Luftwaffe ihre klügsten Forscher behalten und gab beim Flugzeugbauer Douglas das Projekt RAND in Auftrag. Daraus wurde 1948 eine gemeinnützige Firma in Santa Monica. Hier rechneten Mathematiker durch, wie ein Atomkrieg verlaufen könnte, und entwickelten dabei die Spieltheorie weiter.\n\n1971 brachte ausgerechnet ein Mitarbeiter von RAND die Regierung ins Wanken: Daniel Ellsberg kopierte die geheimen Pentagon-Papiere und gab sie der Presse. Sie zeigten, dass die Öffentlichkeit über den Vietnamkrieg jahrelang getäuscht worden war.',
    category: 'thinktank',
    land: 'USA',
    lat: 34.013,
    lng: -118.491,
    punkte: [
      'Präsident ist seit Juli 2022 Jason Matheny.',
    ],
    leute: [
      'Daniel Ellsberg (gab die Pentagon-Papiere weiter)',
      'Herman Kahn (dachte den Atomkrieg durch)',
      'John Nash (Mathematiker)',
      'Jason Matheny (Präsident seit 2022)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Pentagon',
        'RAND entstand für die US-Luftwaffe und arbeitet bis heute im Auftrag des Verteidigungsministeriums.',
        'seit 1946',
        'Wikipedia: RAND Corporation | https://de.wikipedia.org/wiki/RAND_Corporation',
      ),
    ],
    quellen: [
      'Wikipedia: RAND Corporation | https://de.wikipedia.org/wiki/RAND_Corporation',
      'RAND, eigene Geschichte | https://www.rand.org/about/history.html',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/62/Randcorporationsantamonica.JPG/960px-Randcorporationsantamonica.JPG',
  ),
  KartenOrt(
    name: 'Heritage Foundation',
    badge: 'Heritage',
    founded: '1973 in Washington, Paul Weyrich, Edwin Feulner und Joseph Coors',
    influence: 'Konservative Politik der USA',
    description:
        'Die Heritage Foundation schreibt Regierungen fertige Programme. 1981 übergab sie Ronald Reagan ein mehr als 1000 Seiten dickes Handbuch mit Vorschlägen, von denen seine Regierung viele übernahm.\n\n2023 erschien der Nachfolger: „Project 2025“, gut 900 Seiten für einen Umbau der US-Verwaltung unter einem republikanischen Präsidenten. Donald Trump sagte im Wahlkampf, er habe damit nichts zu tun. Nach seinem Amtsantritt im Januar 2025 berief er mehrere Autoren in wichtige Ämter, darunter Russell Vought als Haushaltsdirektor. Das Handbuch steht vollständig im Netz, du kannst also selbst vergleichen.',
    category: 'thinktank',
    land: 'USA',
    lat: 38.892,
    lng: -77.005,
    leute: [
      'Edwin Feulner (Mitgründer)',
      'Kevin Roberts (Präsident seit 2021)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Mont Pelerin Society',
        'Edwin Feulner, Mitgründer der Heritage Foundation, leitete auch die Mont Pelerin Society.',
        '2014',
        'Wikipedia (englisch): Edwin Feulner | https://en.wikipedia.org/wiki/Edwin_Feulner',
      ),
    ],
    quellen: [
      'Wikipedia: Heritage Foundation | https://de.wikipedia.org/wiki/Heritage_Foundation',
      'Project 2025, das Handbuch | https://www.project2025.org/',
    ],
    videos: [
      'AXe6-DiPojE',
      'PdhkvAOgJgs',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/73/The_Heritage_Foundation_%2855266725606%29.jpg/960px-The_Heritage_Foundation_%2855266725606%29.jpg',
  ),
  KartenOrt(
    name: 'CSIS',
    badge: 'CSIS',
    founded: '1962 als Teil der Georgetown University in Washington',
    influence: 'Geopolitik und Rüstung',
    description:
        'Das Zentrum für strategische und internationale Studien untersucht Kriege, Handel, Energie und neue Waffen. Seit 1987 ist es von der Universität unabhängig. Bekannt sind seine Planspiele, etwa 2023 zu einem chinesischen Angriff auf Taiwan.\n\nDas Haus nennt sich überparteilich. Seine Geldgeber legt es offen: Regierungen, Stiftungen und viele Rüstungsfirmen. Über 25 Jahre lang leitete es John Hamre, vorher stellvertretender Verteidigungsminister. 2026 sollte General Joseph Dunford folgen, der frühere oberste Soldat der USA.',
    category: 'thinktank',
    land: 'USA',
    lat: 38.902,
    lng: -77.044,
    leute: [
      'John Hamre (Präsident seit 2000)',
      'Henry Kissinger (war im Aufsichtsrat)',
      'Zbigniew Brzeziński (arbeitete hier als Berater)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Pentagon',
        'John Hamre war stellvertretender Verteidigungsminister, bevor er das CSIS übernahm.',
        '2000',
        'Wikipedia: Center for Strategic and International Studies | https://de.wikipedia.org/wiki/Center_for_Strategic_and_International_Studies',
      ),
    ],
    quellen: [
      'Wikipedia: Center for Strategic and International Studies | https://de.wikipedia.org/wiki/Center_for_Strategic_and_International_Studies',
      'CSIS, eigene Seite mit Geldgebern | https://www.csis.org/about',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6d/Center_for_Strategic_and_International_Studies_%28CSIS%29_%2853820665676%29.jpg/960px-Center_for_Strategic_and_International_Studies_%28CSIS%29_%2853820665676%29.jpg',
  ),
  KartenOrt(
    name: 'Hoover Institution',
    badge: 'Hoover',
    founded: '1919 an der Stanford University, Herbert Hoover',
    influence: 'Konservative Politik und Archiv',
    description:
        'Der spätere Präsident Herbert Hoover sammelte nach dem Ersten Weltkrieg in Europa Flugblätter, Akten und Plakate, damit man verstehen kann, wie Kriege entstehen. Aus der Sammlung wurde eines der größten Archive zur Geschichte des 20. Jahrhunderts, mit Tagebüchern, Geheimpolizeiakten und Nachlässen.\n\nDaneben ist das Haus eine Denkfabrik, die Steuersenkungen und einen schlanken Staat vertritt. Viele Mitarbeiter wechselten in republikanische Regierungen. An der Universität gab es deshalb immer wieder Protest. 2006 verhinderten Studenten ein Treffen mit George W. Bush.',
    category: 'thinktank',
    land: 'USA',
    lat: 37.428,
    lng: -122.166,
    leute: [
      'Herbert Hoover (Gründer)',
      'Condoleezza Rice (Leiterin seit 2020)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Stanford University',
        'Die Hoover Institution ist Teil der Stanford University und hat ihren Turm auf dem Gelände.',
        '1919',
        'Wikipedia: Stanford University | https://de.wikipedia.org/wiki/Stanford_University',
      ),
      KartenVerbindung(
        'Federal Reserve System',
        'Kevin Warsh, seit 2026 Chef der US-Notenbank, war Forscher an der Hoover Institution.',
        '2026',
        'Wikipedia: Hoover Institution | https://de.wikipedia.org/wiki/Hoover_Institution',
      ),
    ],
    quellen: [
      'Wikipedia: Hoover Institution | https://de.wikipedia.org/wiki/Hoover_Institution',
      'Hoover Institution, eigene Seite | https://www.hoover.org/about',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1e/Hoover_Tower_Stanford_January_2013.jpg/960px-Hoover_Tower_Stanford_January_2013.jpg',
  ),
  KartenOrt(
    name: 'Club of Rome',
    badge: 'CoR',
    founded: '1968 von Aurelio Peccei und Alexander King',
    influence: 'Umwelt und Wachstum',
    description:
        '1972 erschien „Die Grenzen des Wachstums“. Ein Team um Dennis und Donella Meadows hatte am Computer durchgerechnet, was geschieht, wenn Bevölkerung, Verbrauch und Verschmutzung immer weiter wachsen. Bezahlt hatte die Studie die Volkswagenstiftung mit einer Million Mark. Das Buch wurde in viele Sprachen übersetzt und stand am Anfang der Umweltbewegung.\n\nGegner werfen dem Club vor, er male Katastrophen aus und wolle die Bevölkerung begrenzen. Tatsächlich sprach sich der Bericht für sinkende Geburtenzahlen aus. Der Club selbst ist klein: Er hat rund hundert Mitglieder und kann nichts beschließen, nur anregen.',
    category: 'thinktank',
    land: 'Schweiz',
    lat: 47.495,
    lng: 8.728,
    punkte: [
      'Sitz ist seit 2008 Winterthur in der Schweiz.',
    ],
    leute: [
      'Aurelio Peccei (Gründer)',
      'Dennis Meadows (Leiter der Studie von 1972)',
      'Ernst Ulrich von Weizsäcker (früherer Ko-Präsident)',
    ],
    quellen: [
      'Wikipedia: Club of Rome | https://de.wikipedia.org/wiki/Club_of_Rome',
      'Club of Rome, eigene Seite | https://www.clubofrome.org/about-us/',
    ],
    videos: [
      'ImugMSgFtmk',
      '3IcAz9DO-S4',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Aurelio_Peccei_%281976%29.jpg/960px-Aurelio_Peccei_%281976%29.jpg',
  ),
  KartenOrt(
    name: 'Aspen Institute',
    badge: 'Aspen',
    founded: '1949 und 1950 in Aspen (Colorado), Walter Paepcke',
    influence: 'Treffpunkt von Politik, Technik und Medien',
    description:
        'Der Unternehmer Walter Paepcke wollte in einer verfallenen Bergbaustadt einen Ort schaffen, an dem Manager, Künstler und Philosophen gemeinsam alte Bücher lesen. Aus der Idee wurde ein Netz von Seminaren, Stipendien und Konferenzen mit eigenen Häusern in mehreren Ländern, auch in Berlin.\n\nJeden Sommer sprechen beim Aspen Security Forum Geheimdienstchefs und Minister. Kritiker sehen darin einen Ort, an dem eine gut vernetzte Oberschicht unter sich bleibt. Die großen Veranstaltungen laufen allerdings als Video im Netz.',
    category: 'thinktank',
    land: 'USA',
    lat: 39.190,
    lng: -106.825,
    leute: [
      'Walter Paepcke (Gründer)',
      'Walter Isaacson (Präsident 2003 bis 2017)',
      'Daniel Porterfield (Präsident seit 2018)',
    ],
    quellen: [
      'Wikipedia: Aspen Institute | https://de.wikipedia.org/wiki/Aspen_Institute',
      'Aspen Institute, eigene Seite | https://www.aspeninstitute.org/about/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fe/Aspen_Institute_HQ_%2855264579171%29.jpg/960px-Aspen_Institute_HQ_%2855264579171%29.jpg',
  ),
  KartenOrt(
    name: 'Wilson Center',
    badge: 'Wilson',
    founded: '1968 durch ein Gesetz des US-Kongresses',
    influence: 'Forschung zwischen Wissenschaft und Politik',
    description:
        'Das Zentrum erinnert an Präsident Woodrow Wilson und wurde zum Teil vom Staat bezahlt. Über Jahrzehnte holte es Forscher aus aller Welt nach Washington. Besonders wertvoll ist sein digitales Archiv zum Kalten Krieg mit Dokumenten aus Moskau, Peking und Ost-Berlin.\n\nIm März 2025 ordnete Präsident Donald Trump an, das Zentrum auf das gesetzliche Mindestmaß zu schrumpfen. Anfang April 2025 trat der Leiter zurück und die Arbeit kam weitgehend zum Erliegen. Das Kennan-Institut, der älteste Teil des Hauses, machte sich im November 2025 selbstständig. Seitdem besteht nur noch ein kleiner Rest unter neuer Leitung.',
    category: 'thinktank',
    land: 'USA',
    lat: 38.894,
    lng: -77.029,
    quellen: [
      'Wikipedia: Woodrow Wilson International Center for Scholars | https://de.wikipedia.org/wiki/Woodrow_Wilson_International_Center_for_Scholars',
      'Wikipedia (englisch): Wilson Center | https://en.wikipedia.org/wiki/Wilson_Center',
      'Anordnung des US-Präsidenten vom 14. März 2025 | https://www.whitehouse.gov/presidential-actions/2025/03/continuing-the-reduction-of-the-federal-bureaucracy/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/60/Ronald_Reagan_Building_-_Washington%2C_DC.jpg/960px-Ronald_Reagan_Building_-_Washington%2C_DC.jpg',
  ),
  KartenOrt(
    name: 'Atlantik-Brücke',
    videos: [
      'qeiCltdg8zU',
    ],
    badge: 'Atlantik-Brücke',
    founded:
        '1952 in Hamburg, Eric M. Warburg, Marion Gräfin Dönhoff und andere',
    influence: 'Verbindung zwischen Deutschland und den USA',
    description:
        'Der Verein bringt deutsche und amerikanische Entscheider zusammen: Abgeordnete, Vorstände, Chefredakteure, Offiziere. Aufgenommen wirst du nur auf Vorschlag. Etwa 800 Menschen gehören dazu, dazu kommt ein Programm für junge Führungskräfte.\n\nKritisch gesehen wird vor allem, dass auch führende Journalisten Mitglied sind und damit denen nahestehen, über die sie berichten. Der Verein sagt, er diene dem Gespräch und vertrete keine Firmen. Vor der Wahl 2021 wurde bekannt, dass mehrere Parteispitzen dazugehörten. Den Vorstand und die Jahresberichte veröffentlicht der Verein selbst.',
    category: 'thinktank',
    land: 'Deutschland',
    lat: 52.5187,
    lng: 13.3970,
    punkte: [
      'Vorsitzender ist seit 2019 der frühere Außenminister Sigmar Gabriel.',
      'Friedrich Merz führte den Verein von 2009 bis 2019.',
    ],
    leute: [
      'Eric M. Warburg (Mitgründer)',
      'Marion Gräfin Dönhoff (Mitgründerin)',
      'Friedrich Merz (Vorsitz 2009 bis 2019)',
      'Sigmar Gabriel (Vorsitz seit 2019)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Konrad-Adenauer-Stiftung',
        'Mehrere Vorsitzende der Atlantik-Brücke kamen aus der CDU und dem Umfeld der Stiftung.',
        '2009',
        'Wikipedia: Konrad-Adenauer-Stiftung | https://de.wikipedia.org/wiki/Konrad-Adenauer-Stiftung',
      ),
      KartenVerbindung(
        'Trilaterale Kommission',
        'Sigmar Gabriel leitet die Atlantik-Brücke und gehört der Trilateralen Kommission an.',
        'seit 2019',
        'Wikipedia: Trilaterale Kommission | https://de.wikipedia.org/wiki/Trilaterale_Kommission',
      ),
      KartenVerbindung(
        'Axel Springer',
        'Mathias Döpfner, Chef von Axel Springer, wird als Mitglied der Atlantik-Brücke genannt.',
        '2026',
        'Wikipedia: Atlantik-Brücke | https://de.wikipedia.org/wiki/Atlantik-Br%C3%BCcke',
      ),
    ],
    quellen: [
      'Wikipedia: Atlantik-Brücke | https://de.wikipedia.org/wiki/Atlantik-Br%C3%BCcke',
      'Atlantik-Brücke, eigene Seite | https://www.atlantik-bruecke.org/',
    ],
    akten: [
      'massenlenkung_presse',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ae/Berlin%2C_Mitte%2C_Am_Kupfergraben%2C_Magnushaus_02.jpg/960px-Berlin%2C_Mitte%2C_Am_Kupfergraben%2C_Magnushaus_02.jpg',
  ),
  KartenOrt(
    name: 'Skull & Bones',
    badge: 'Order 322',
    founded: '1832 an der Universität Yale',
    influence: 'Amerikanische Oberschicht',
    description:
        '''Jedes Jahr nimmt der Bund 15 Studenten des letzten Studienjahres auf. Sie treffen sich in einem fensterlosen Bau auf dem Campus, den alle „das Grab“ nennen. Was dort geschieht, erzählen die Mitglieder nicht.

Aus dem kleinen Kreis gingen auffällig viele Mächtige hervor: drei US-Präsidenten, Senatoren, Richter und Bankiers. 2004 traten mit George W. Bush und John Kerry sogar zwei Mitglieder gegeneinander zur Präsidentschaftswahl an. Beide wurden im Fernsehen darauf angesprochen und wichen aus. Das stärkste Argument der Kritiker ist nicht ein geheimes Ritual, sondern diese Dichte an Beziehungen.

Jedes Jahr wählt der Bund fünfzehn Studierende aus. Sie treffen sich in einem fensterarmen Haus auf dem Campus, das sie die Gruft nennen. Was dort geschieht, erzählen Mitglieder kaum. William Huntington Russell hatte 1832 den Bund mit Alphonso Taft gegründet, nachdem er in Deutschland das Leben der Studentenverbindungen kennengelernt hatte.

Zwei Präsidenten namens Bush und William Howard Taft gehörten dazu. 2004 traten mit George W. Bush und John Kerry sogar zwei Mitglieder gegeneinander an. Beide wollten über den Bund nicht sprechen. Auch Männer aus der Frühzeit der CIA und der Verleger Henry Luce waren dabei.

Es wird erzählt, Prescott Bush habe 1918 den Schädel des Apachen Geronimo aus dem Grab geholt. Nachgewiesen wurde der Raub nie.

Seit den 1990er-Jahren sind auch Frauen dabei. Viele sehen in dem Bund eine geheime Regierung. Sichtbar ist vor allem, wie gut sich Menschen helfen, die als Studenten etwas Geheimes geteilt haben. Mehr dazu liest du in der Akte.''',
    category: 'secret',
    land: 'USA',
    lat: 41.311,
    lng: -72.928,
    punkte: [
      'Frauen werden seit 1991 aufgenommen.',
    ],
    leute: [
      'William Howard Taft (Jahrgang 1878, US-Präsident)',
      'George H. W. Bush (Jahrgang 1948, US-Präsident)',
      'George W. Bush (Jahrgang 1968, US-Präsident)',
      'John Kerry (Jahrgang 1966, Außenminister)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Yale University',
        'Der Bund nimmt nur Studenten der Universität Yale auf.',
        'seit 1832',
        'Wikipedia: Skull & Bones | https://de.wikipedia.org/wiki/Skull_%26_Bones',
      ),
      KartenVerbindung(
        'CIA-Zentrale',
        'George H. W. Bush, Mitglied seit 1948, leitete später die CIA.',
        '1976',
        'Wikipedia: Skull & Bones | https://de.wikipedia.org/wiki/Skull_%26_Bones',
      ),
    ],
    quellen: [
      'Wikipedia: Skull & Bones | https://de.wikipedia.org/wiki/Skull_%26_Bones',
      'Wikipedia (englisch): Skull and Bones | https://en.wikipedia.org/wiki/Skull_and_Bones',
    ],
    videos: [
      'Irdf_pmVpYU',
    ],
    akten: [
      'geheimbuende_skull',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Yale_Skull_and_Bones_facade_from_angle.JPG/960px-Yale_Skull_and_Bones_facade_from_angle.JPG',
    alteNamen: [
      'Skull and Bones - Yale University',
    ],
    stichworte: [
      'Skull and Bones',
      'Yale',
      'Bush',
      'Kerry',
      'Geronimo',
      '322',
    ],
    bilder: [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8e/Skull_and_Bones_Class_of_1920.jpg/960px-Skull_and_Bones_Class_of_1920.jpg',
    ],
  ),
  KartenOrt(
    name: 'Bohemian Grove',
    badge: 'Bohemian Club',
    founded: 'Lager im Wald seit 1878, heutiger Platz bei Monte Rio seit 1899',
    influence: 'Treffen mächtiger Männer',
    description:
        '''Jeden Juli verbringen Mitglieder des Bohemian Club aus San Francisco gut zwei Wochen in einem Mammutbaumwald in Kalifornien. Zugelassen sind nur Männer. Mehrere US-Präsidenten, Konzernchefs und auch Helmut Schmidt waren zu Gast. Auf die Aufnahme wartet man oft 15 Jahre und länger.

Zur Eröffnung wird vor einer großen Steineule ein Theaterstück aufgeführt, bei dem eine Puppe verbrannt wird, die für die Sorgen steht. Aufnahmen davon machten im Jahr 2000 die Runde und sorgten für viele Deutungen. Politisch wichtig war ein Treffen im September 1942: Hier plante eine Gruppe um Ernest Lawrence wesentliche Schritte des Manhattan-Projekts.

Bohemian Grove ist ein 1.100 Hektar großes abgeschirmtes Waldgebiet in Monte Rio, Kalifornien, das dem exklusiven Bohemian Club gehört. Jeden Juli versammeln sich hier seit 1899 die mächtigsten Männer der Welt für ein zweiwöchiges "Summer Camp" - Politiker, Industrielle, Banker, Künstler.

Was Forschung und Behörden sagen
Bohemian Grove ist ein privater Retreat für erfolgreiche Männer zum Entspannen, Networking und künstlerischen Austausch. Der Bohemian Club (gegründet 1872) war ursprünglich ein Künstlerclub in San Francisco. Das "Cremation of Care"-Ritual ist eine theatralische Aufführung - eine Allegorie, um Alltagssorgen symbolisch zu "verbrennen" und das Camp zu eröffnen. Mitglieder halten Vorträge ("Lakeside Talks"), genießen Natur, Musik, Theater. Es ist wie ein exklusives Feriencamp für erfolgreiche Menschen - private Zeit ohne Medien, Telefone, Geschäfte. Kein politischer Einfluss - nur persönliche Freundschaften und Entspannung.

Was andere vermuten
Kritiker sehen im Bohemian Grove einen Ort, an dem mächtige Männer unbeobachtet Absprachen treffen und dunkle Rituale feiern. "Cremation of Care": Bizarre Zeremonie vor einer 12-Meter-Eule-Statue (manche deuten sie als Moloch), bei der in Kostümen eine Puppe verbrannt wird. Sie steht für die Sorgen des Alltags. Alex Jones (2000): Infiltrierte Grove, filmte das Ritual - und zeigte seine Aufnahmen im Internet. Manhattan-Projekt (Atombombe): Wurde 1942 in Bohemian Grove geplant - wichtige Entscheidungen werden hier getroffen, nicht in Parlamenten. Mitgliederliste liest sich wie "Who is Who" der Macht: mehrere US-Präsidenten, Henry Kissinger, Donald Rumsfeld, Dick Cheney, CEOs von Exxon, Bank of America, etc. "Weaving Spiders Come Not Here" (Motto): Offiziell "keine Geschäfte", Kritiker halten das für eine Ausrede. Manche erzählen sogar von echten Opfern. Dafür gibt es keinen einzigen Hinweis, verbrannt wird eine Puppe.

Worauf sich das stützt
• Alex Jones Infiltration (2000): Video zeigt "Cremation of Care" - Druidenroben, 12m Eule, "Leichen"-Verbrennung, okkulte Symbolik
• Member Lists (geleakt): Richard Nixon, Ronald Reagan, beide Bushs, Gerald Ford, Colin Powell, Henry Kissinger, Dick Cheney
• Manhattan Project: Das Atombomben-Programm wurde September 1942 in Bohemian Grove diskutiert
• "Weaving Spiders": Trotz Motto wurde nachweislich Politik gemacht - Nixon-Eisenhower-Treffen führte zu Nixons Vizepräsidentschaft
• Eule-Symbolik: 12-Meter-Statue = Moloch (alter Gott, dem Kinder geopfert wurden)? Oder Minerva (Weisheit)?
• Extremer Geheimhaltungs-Aufwand: Privatpolizei, keine Kameras, totales Medienverbot - warum, wenn nur "Feriencamp"?
• Lakeside Talks: Dort halten Politiker Reden, die Weltpolitik beeinflussen - aber kein öffentliches Protokoll
• Mock-Menschenopfer-Ritual: Selbst wenn "nur Theater" - warum dieses spezifische Ritual? Kultureller/okkulter Hintergrund?''',
    category: 'secret',
    land: 'USA',
    lat: 38.527,
    lng: -123.003,
    punkte: [
      'Der Club selbst wurde 1872 gegründet, zuerst als Kreis von Journalisten und Künstlern.',
    ],
    leute: [
      'Richard Nixon',
      'Ronald Reagan',
      'Henry Kissinger',
      'Helmut Schmidt',
    ],
    quellen: [
      'Wikipedia: Bohemian Grove | https://de.wikipedia.org/wiki/Bohemian_Grove',
      'Wikipedia (englisch): Bohemian Grove | https://en.wikipedia.org/wiki/Bohemian_Grove',
      'Alex Jones Infiltration Footage (2000) - "Dark Secrets: Inside Bohemian Grove"',
      'Member Lists (leaked multiple times)',
      'Manhattan Project Documentation (1942) - National Archives',
      'Mary Moore Bohemian Grove Action Network - Documented Research',
      'Historical Bohemian Club Records',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8e/Owl_Shrine.jpg/960px-Owl_Shrine.jpg',
    alteNamen: [
      'Bohemian Grove - Kalifornien',
    ],
    stichworte: [
      'Bohemian Grove',
      'Elite',
      'Ritual',
      'Cremation of Care',
      'Moloch',
      'Alex Jones',
      'Manhattan Project',
      'Geheimgesellschaft',
    ],
    bilder: [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/1907_Cremation_of_Care.jpg/960px-1907_Cremation_of_Care.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/Bohemian_Grove_Members_During_Spring_Jinx_Encampment.jpg/960px-Bohemian_Grove_Members_During_Spring_Jinx_Encampment.jpg',
    ],
  ),
  KartenOrt(
    name: 'Vereinigte Großloge von England',
    badge: 'UGLE',
    founded: 'erste Großloge 1717, heutige Form 1813 in London',
    influence: 'Freimaurerei in England und Wales',
    description:
        'Am 24. Juni 1717 schlossen sich in einem Londoner Wirtshaus vier Logen zusammen. Daraus wurde die erste Großloge der Welt. Nach einer Spaltung fanden sich die beiden englischen Großlogen am 27. Dezember 1813 wieder zusammen. Freemasons’ Hall in der Great Queen Street ist ihr Sitz, und du kannst das Haus samt Museum besuchen.\n\nEine Weltzentrale der Freimaurer gibt es nicht, jede Großloge entscheidet für sich. Die Londoner legt aber fest, welche anderen sie anerkennt, und das hat Gewicht. An der Spitze stehen seit Jahrhunderten Adlige. Seit 1967 ist es der Herzog von Kent, ein Vetter der verstorbenen Königin.',
    category: 'secret',
    land: 'Großbritannien',
    lat: 51.515,
    lng: -0.122,
    leute: [
      'Eduard VII. (Großmeister, als er noch Prinz von Wales war)',
      'Winston Churchill (1901 in eine Londoner Loge aufgenommen)',
      'Herzog von Kent (Großmeister seit 1967)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Grand Orient de France',
        'Die englische Großloge brach 1877 die Beziehungen ab, weil der Grand Orient den Gottesglauben nicht mehr verlangte.',
        '1877',
        'Wikipedia: Grand Orient de France | https://de.wikipedia.org/wiki/Grand_Orient_de_France',
      ),
      KartenVerbindung(
        'Haus des Tempels in Washington',
        'Der Schottische Ritus baut auf den drei Graden auf, die alle regulären Logen in der Tradition der englischen Großloge vergeben.',
        '1801',
        'Wikipedia: House of the Temple | https://en.wikipedia.org/wiki/House_of_the_Temple',
      ),
      KartenVerbindung(
        'Royal Society',
        'John Theophilus Desaguliers war Forscher der Royal Society und einer der ersten Großmeister.',
        '1719',
        'Wikipedia (englisch): John Theophilus Desaguliers | https://en.wikipedia.org/wiki/John_Theophilus_Desaguliers',
      ),
    ],
    quellen: [
      'Wikipedia: Vereinigte Großloge von England | https://de.wikipedia.org/wiki/Vereinigte_Gro%C3%9Floge_von_England',
      'Wikipedia (englisch): United Grand Lodge of England | https://en.wikipedia.org/wiki/United_Grand_Lodge_of_England',
      'UGLE, eigene Seite | https://www.ugle.org.uk/',
    ],
    videos: [
      'NVCsSu_X9Lg',
      'iy9Dpimk2PI',
    ],
    akten: [
      'geheimbuende_freimaurer',
    ],
    alteNamen: [
      'United Grand Lodge of England',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8e/Freemasons_Hall_%28West_Entrance_-_01%29.jpg/960px-Freemasons_Hall_%28West_Entrance_-_01%29.jpg',
  ),
  KartenOrt(
    name: 'Rosenkreuzerorden AMORC',
    badge: 'AMORC',
    founded: '1915 in New York, Harvey Spencer Lewis',
    influence: 'Mystik und Selbststudium',
    description:
        'Harvey Spencer Lewis war Journalist und Werbefachmann, als er 1915 einen eigenen Rosenkreuzerorden ins Leben rief. Mitglieder bekommen Lehrbriefe nach Hause und studieren sie allein. Themen sind Meditation, Symbole, altes Ägypten und die Kräfte des Menschen.\n\nDer Orden führt sich auf das Ägypten der Pharaonen zurück. Nachweisen lässt sich nur die Gründung von 1915. Die berühmten Rosenkreuzerschriften erschienen ab 1614 in Deutschland und haben mit AMORC keine nachgewiesene direkte Verbindung. Sehenswert ist das ägyptische Museum am Sitz in San José.',
    category: 'secret',
    land: 'USA',
    lat: 37.336,
    lng: -121.911,
    punkte: [
      'Die deutschsprachige Großloge sitzt seit 1963 in Baden-Baden.',
      'Um 1990 spaltete sich ein großer Teil der Mitglieder ab.',
    ],
    leute: [
      'Harvey Spencer Lewis (Gründer)',
    ],
    quellen: [
      'Wikipedia: AMORC | https://de.wikipedia.org/wiki/AMORC',
      'Rosicrucian Egyptian Museum | https://egyptianmuseum.org/',
    ],
    videos: [
      'q3Z2LhyTGS0',
    ],
    akten: [
      'geheimbuende_rosenkreuzer',
    ],
    alteNamen: [
      'Rosicrucian Order AMORC',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Rosicrucian_Egyptian_Museum_entrance.jpg/960px-Rosicrucian_Egyptian_Museum_entrance.jpg',
  ),
  KartenOrt(
    name: 'Theosophische Gesellschaft Adyar',
    badge: 'TS Adyar',
    founded: '1875 in New York, Sitz in Adyar bei Chennai seit 1882',
    influence: 'Esoterik in aller Welt',
    description:
        'Helena Blavatsky, Henry Steel Olcott und William Judge wollten das gemeinsame Wissen hinter allen Religionen finden. Blavatskys „Geheimlehre“ brachte Begriffe wie Karma und Wiedergeburt nach Europa. Ohne sie sähen Anthroposophie, moderne Esoterik und Yoga im Westen anders aus.\n\nZur Geschichte gehören auch Schatten. 1885 warf ein Bericht der Londoner Gesellschaft für psychische Forschung Blavatsky Täuschung vor. 100 Jahre später nannte ein Mitglied derselben Gesellschaft den Bericht unfair. Und ihre Lehre von den „Wurzelrassen“ wurde später von völkischen Gruppen missbraucht.',
    category: 'secret',
    land: 'Indien',
    lat: 13.011,
    lng: 80.255,
    punkte: [
      'Annie Besant, Präsidentin ab 1907, kämpfte auch für die Unabhängigkeit Indiens.',
    ],
    leute: [
      'Helena Petrovna Blavatsky (Mitgründerin)',
      'Henry Steel Olcott (Mitgründer)',
      'Annie Besant (Präsidentin ab 1907)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Goetheanum',
        'Rudolf Steiner leitete die deutsche Abteilung der Theosophen, bevor er die Anthroposophische Gesellschaft gründete.',
        '1902 bis 1913',
        'Wikipedia: Theosophische Gesellschaft | https://de.wikipedia.org/wiki/Theosophische_Gesellschaft',
      ),
    ],
    quellen: [
      'Wikipedia: Theosophische Gesellschaft | https://de.wikipedia.org/wiki/Theosophische_Gesellschaft',
      'Theosophische Gesellschaft Adyar, eigene Seite | https://www.ts-adyar.org/',
    ],
    videos: [
      'UixUuUET--s',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5a/Adyar_TG.jpg/960px-Adyar_TG.jpg',
  ),
  KartenOrt(
    name: 'Goetheanum',
    badge: 'Anthroposophie',
    founded: 'heutiger Bau 1925 bis 1928, Entwurf von Rudolf Steiner',
    influence: 'Bildung, Landwirtschaft, Medizin',
    description:
        'Das Goetheanum in Dornach bei Basel ist der Sitz der Allgemeinen Anthroposophischen Gesellschaft. Der erste Bau aus Holz brannte in der Silvesternacht 1922 auf 1923 ab. Der zweite besteht aus Sichtbeton und kommt fast ohne rechte Winkel aus.\n\nVon hier gingen Waldorfschulen, die biologisch-dynamische Landwirtschaft mit der Marke Demeter und die anthroposophische Medizin aus. Millionen Menschen haben damit zu tun, oft ohne die Lehre dahinter zu kennen. Kritisch diskutiert werden Aussagen Steiners über Rassen und Heilmittel, deren Wirkung in Studien nicht nachgewiesen ist.',
    category: 'secret',
    land: 'Schweiz',
    lat: 47.486,
    lng: 7.626,
    punkte: [
      'Bei ernsten Beschwerden geh bitte zu Ärztin oder Arzt.',
    ],
    leute: [
      'Rudolf Steiner (Gründer der Anthroposophie)',
      'Ita Wegman (Ärztin, Mitbegründerin der anthroposophischen Medizin)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Theosophische Gesellschaft Adyar',
        'Rudolf Steiner leitete die deutsche Abteilung der Theosophen, bevor er die Anthroposophische Gesellschaft gründete.',
        '1902 bis 1913',
        'Wikipedia: Theosophische Gesellschaft | https://de.wikipedia.org/wiki/Theosophische_Gesellschaft',
      ),
    ],
    quellen: [
      'Wikipedia: Goetheanum | https://de.wikipedia.org/wiki/Goetheanum',
      'Goetheanum, eigene Seite | https://goetheanum.ch/de',
    ],
    alteNamen: [
      'Anthroposophische Gesellschaft / Goetheanum',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Goetheanum_Dornach2.jpg/960px-Goetheanum_Dornach2.jpg',
  ),
  KartenOrt(
    name: 'Souveräner Malteserorden',
    videos: [
      'NYSXxBH4-do',
    ],
    badge: 'SMOM',
    founded: 'im 11. Jahrhundert in Jerusalem, Sitz in Rom',
    influence: 'Diplomatie und Hilfsdienste',
    description:
        'Aus einem Pilgerspital in Jerusalem wurde ein Ritterorden, der Rhodos und später Malta regierte. 1798 verlor er mit Malta sein letztes Land. Trotzdem gilt er im Völkerrecht bis heute als eigenständig: Er stellt Pässe aus, hat Botschafter in 115 Staaten und einen Beobachterplatz bei den Vereinten Nationen.\n\nRund 13.500 Mitglieder und viele Helfer betreiben Krankenhäuser, Rettungsdienste und Flüchtlingshilfe. Die Malteser in Deutschland gehören dazu. Weil auch Geheimdienstchefs und Politiker Mitglied waren, wurde der Orden oft als verdecktes Netz beschrieben. Ein Beweis für eine gemeinsame Steuerung ist nie aufgetaucht.',
    category: 'religion',
    land: 'Italien',
    lat: 41.905,
    lng: 12.484,
    punkte: [
      'Großmeister ist John Dunlap, der erste aus Nordamerika.',
    ],
    leute: [
      'John Dunlap (Großmeister)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Vatikan',
        'Der Orden ist selbstständig, seine Ordensleute unterstehen aber dem Papst.',
        'Stand 2026',
        'Wikipedia: Souveräner Malteserorden | https://de.wikipedia.org/wiki/Souver%C3%A4ner_Malteserorden',
      ),
      KartenVerbindung(
        'Vereinte Nationen',
        'Der Orden hat einen festen Platz als Beobachter.',
        'seit 1994',
        'Wikipedia: Souveräner Malteserorden | https://de.wikipedia.org/wiki/Souver%C3%A4ner_Malteserorden',
      ),
    ],
    quellen: [
      'Wikipedia: Souveräner Malteserorden | https://de.wikipedia.org/wiki/Souver%C3%A4ner_Malteserorden',
      'Malteserorden, eigene Seite | https://www.orderofmalta.int/',
    ],
    alteNamen: [
      'Sovereign Military Order of Malta',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Palazzo_Magistrale_%28Rome%29_1.jpg/960px-Palazzo_Magistrale_%28Rome%29_1.jpg',
  ),
  KartenOrt(
    name: 'Opus Dei',
    badge: 'Opus Dei',
    founded: '2. Oktober 1928, Josemaría Escrivá',
    influence: 'Katholische Laien in Beruf und Politik',
    description:
        'Das „Werk Gottes“ will, dass Menschen ihren Glauben im Beruf leben. Gut 95.000 Mitglieder in 70 Ländern gehören dazu, die meisten verheiratet und mit gewöhnlichem Beruf. Ein kleinerer Teil lebt ehelos in Häusern der Gemeinschaft.\n\nIn Spanien saßen ab 1957 mehrere Mitglieder in der Regierung des Diktators Franco. Aussteiger berichten von Druck, Kontrolle der Post und Selbstgeißelung. In Argentinien haben über 40 Frauen geklagt, sie hätten jahrelang ohne Lohn als Hausangestellte gearbeitet. Das Opus Dei weist den Vorwurf der Ausbeutung zurück.',
    category: 'religion',
    land: 'Italien',
    lat: 41.917,
    lng: 12.479,
    punkte: [
      '2022 nahm Papst Franziskus der Leitung das Vorrecht auf einen eigenen Bischof und unterstellte das Werk der Behörde für den Klerus.',
    ],
    leute: [
      'Josemaría Escrivá (Gründer, 2002 heiliggesprochen)',
      'Fernando Ocáriz (Leiter seit 2017)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Vatikan',
        'Papst Franziskus ordnete die Stellung des Werks in der Kirche neu.',
        '2022',
        'Wikipedia: Opus Dei | https://de.wikipedia.org/wiki/Opus_Dei',
      ),
    ],
    quellen: [
      'Wikipedia: Opus Dei | https://de.wikipedia.org/wiki/Opus_Dei',
      'National Catholic Reporter, Anklage in Argentinien | https://www.ncronline.org/news/argentine-prosecutors-accuse-opus-dei-leaders-south-america-trafficking-and-labor-exploitation',
      'Opus Dei, Antworten zum Verfahren in Argentinien | https://opusdei.org/en/article/questions-and-answers-legal-investigation-argentina/',
      'Wikipedia (englisch): Opus Dei | https://en.wikipedia.org/wiki/Opus_Dei',
      'Opus Dei, eigene Seite | https://opusdei.org/de-de/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6e/Opusdeicentralhqrome.jpg/960px-Opusdeicentralhqrome.jpg',
  ),
  KartenOrt(
    name: 'Jesuiten',
    videos: [
      '1f1JuVyoHYk',
    ],
    badge: 'SJ',
    founded: '1540 vom Papst bestätigt, Ignatius von Loyola',
    influence: 'Bildung und Mission',
    description:
        'Die Gesellschaft Jesu ist die größte katholische Männerordensgemeinschaft und hat gut 13.000 Mitglieder. Neben Armut, Ehelosigkeit und Gehorsam versprechen viele von ihnen dem Papst besonderen Gehorsam. Früh setzten sie auf Schulen und Universitäten und berieten Könige.\n\nDieser Einfluss machte ihnen Feinde. Im 18. Jahrhundert warfen mehrere Länder sie hinaus, und 1773 löste der Papst selbst den Orden auf. 1814 wurde er wieder zugelassen. Mit Franziskus wurde 2013 zum ersten Mal ein Jesuit Papst. Er starb im April 2025. Sein Nachfolger Leo XIV. gehört den Augustinern an.',
    category: 'religion',
    land: 'Italien',
    lat: 41.901,
    lng: 12.476,
    leute: [
      'Ignatius von Loyola (Gründer)',
      'Papst Franziskus, bürgerlich Jorge Mario Bergoglio (Papst 2013 bis 2025)',
      'Arturo Sosa (Generaloberer seit 2016)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Vatikan',
        'Mit Franziskus stand erstmals ein Jesuit an der Spitze der Kirche.',
        '2013 bis 2025',
        'Wikipedia: Jesuiten | https://de.wikipedia.org/wiki/Jesuiten',
      ),
    ],
    quellen: [
      'Wikipedia: Jesuiten | https://de.wikipedia.org/wiki/Jesuiten',
      'Jesuiten in Zentraleuropa, eigene Seite | https://www.jesuiten.org/',
    ],
    alteNamen: [
      'Jesuiten-Orden',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c0/Church_of_the_Ges%C3%B9%2C_Rome.jpg/960px-Church_of_the_Ges%C3%B9%2C_Rome.jpg',
  ),
  KartenOrt(
    name: 'Pilgrims Society',
    badge: 'Pilgrims',
    founded: '16. Juli 1902 im Hotel Carlton in London',
    influence: 'Freundschaft zwischen Großbritannien und den USA',
    description:
        'Die Pilgrims sind ein Club für festliche Essen. Nach alter Sitte hält jeder neue US-Botschafter in London hier seine erste Rede, und jeder neue britische Botschafter spricht bei den Pilgrims in New York. Zu den Mitgliedern gehörten Henry Kissinger, Margaret Thatcher und der frühere Notenbankchef Paul Volcker.\n\nDer Club ist wenig bekannt, obwohl er seit über hundert Jahren die Spitzen beider Länder an einen Tisch bringt. Beschlüsse sind nicht überliefert. Sein Wert liegt in den Bekanntschaften.',
    category: 'secret',
    land: 'Großbritannien',
    lat: 51.5077,
    lng: -0.1321,
    leute: [
      'Harry Brittain (Gründer)',
      'Henry Kissinger',
      'Margaret Thatcher',
      'Paul Volcker',
    ],
    quellen: [
      'Wikipedia (englisch): Pilgrims Society | https://en.wikipedia.org/wiki/Pilgrims_Society',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b1/H%C3%B4tel_Savoy_The_Strand_Londres_-_edited.jpg/960px-H%C3%B4tel_Savoy_The_Strand_Londres_-_edited.jpg',
  ),
  KartenOrt(
    name: 'Bank für Internationalen Zahlungsausgleich',
    badge: 'BIZ',
    founded: '1930 in Basel',
    influence: 'Zusammenarbeit der Zentralbanken',
    description:
        'Die BIZ ist die Bank der Zentralbanken. 63 Notenbanken sind Mitglied und legen dort Geld an. Alle zwei Monate treffen sich ihre Chefs in Basel zu vertraulichen Gesprächen. Auch die Regeln, wie viel eigenes Geld eine Bank zurücklegen muss, entstehen hier.\n\nGegründet wurde sie, um die deutschen Zahlungen nach dem Ersten Weltkrieg abzuwickeln. Im Zweiten Weltkrieg nahm sie Gold von der Reichsbank an, das zum Teil aus besetzten Ländern geraubt war. Das Gebäude genießt einen Schutz wie eine Botschaft: Schweizer Behörden dürfen es nur mit Erlaubnis der Bank betreten.',
    category: 'finance',
    land: 'Schweiz',
    lat: 47.544,
    lng: 7.601,
    punkte: [
      'Der runde Turm am Basler Bahnhof ist seit 1977 ihr Sitz.',
    ],
    leute: [
      'Gates McGarrah (erster Präsident)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Schweizerische Nationalbank',
        'Die Nationalbank gehört zu den Gründern der BIZ in Basel und sitzt in ihrem Verwaltungsrat.',
        '1930',
        'Wikipedia: Schweizerische Nationalbank | https://de.wikipedia.org/wiki/Schweizerische_Nationalbank',
      ),
      KartenVerbindung(
        'Federal Reserve System',
        'Die US-Notenbank ist Mitglied und sitzt im Verwaltungsrat.',
        'Stand 2026',
        'Wikipedia: Bank für Internationalen Zahlungsausgleich | https://de.wikipedia.org/wiki/Bank_f%C3%BCr_Internationalen_Zahlungsausgleich',
      ),
      KartenVerbindung(
        'Europäische Zentralbank',
        'Die EZB ist Mitglied der BIZ.',
        'Stand 2026',
        'Wikipedia: Bank für Internationalen Zahlungsausgleich | https://de.wikipedia.org/wiki/Bank_f%C3%BCr_Internationalen_Zahlungsausgleich',
      ),
      KartenVerbindung(
        'Bank of England',
        'Der britische Notenbankchef Montagu Norman gehörte zu den Gründern, die Bank ist bis heute Mitglied.',
        'seit 1930',
        'Wikipedia: Bank für Internationalen Zahlungsausgleich | https://de.wikipedia.org/wiki/Bank_f%C3%BCr_Internationalen_Zahlungsausgleich',
      ),
    ],
    quellen: [
      'Wikipedia: Bank für Internationalen Zahlungsausgleich | https://de.wikipedia.org/wiki/Bank_f%C3%BCr_Internationalen_Zahlungsausgleich',
      'BIZ, eigene Seite | https://www.bis.org/about/index.htm',
      'BIZ, die Bank im Zweiten Weltkrieg | https://www.bis.org/about/history_2ww2.htm',
    ],
    auch: [
      'materie|Bank für Internationalen Zahlungsausgleich - Basel',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b5/Bank_for_International_Settlements_in_the_late_afternoon.jpg/960px-Bank_for_International_Settlements_in_the_late_afternoon.jpg',
  ),
  KartenOrt(
    name: 'Federal Reserve System',
    badge: 'Fed',
    founded: '23. Dezember 1913 durch ein Gesetz des Kongresses',
    influence: 'Dollar und Leitzins',
    description:
        'Die Fed legt den Leitzins der USA fest. Weil die ganze Welt mit Dollar handelt, spürst du ihre Entscheidungen auch beim eigenen Kredit. Die Vorarbeit begann heimlich: Im November 1910 trafen sich Bankiers und ein Senator auf Jekyll Island vor Georgia. Jahrzehntelang hielten sie das Treffen geheim.\n\nIst sie privat? Die Antwort ist halb und halb. Die zwölf regionalen Banken gehören formal ihren Mitgliedsbanken. Der Vorstand in Washington ist eine Behörde, seine Mitglieder ernennt der Präsident und bestätigt der Senat. Was nach Kosten und einer festen Dividende übrig bleibt, geht an den Staat.',
    category: 'finance',
    land: 'USA',
    lat: 38.892,
    lng: -77.045,
    punkte: [
      'Vorsitzender ist seit Mai 2026 Kevin Warsh. Vorgänger Jerome Powell blieb zunächst im Vorstand.',
    ],
    leute: [
      'Paul Warburg (Vordenker)',
      'Jerome Powell (Vorsitz 2018 bis 2026)',
      'Kevin Warsh (Vorsitz seit 2026)',
    ],
    verbindungen: [
      KartenVerbindung(
        'JPMorgan Chase',
        'Die Bankenpanik von 1907, die J.P. Morgan stoppte, war der Anlass für die Gründung der Notenbank 1913.',
        '1913',
        'Wikipedia: JPMorgan Chase | https://de.wikipedia.org/wiki/JPMorgan_Chase',
      ),
      KartenVerbindung(
        'Hoover Institution',
        'Kevin Warsh, seit 2026 Chef der US-Notenbank, war Forscher an der Hoover Institution.',
        '2026',
        'Wikipedia: Hoover Institution | https://de.wikipedia.org/wiki/Hoover_Institution',
      ),
      KartenVerbindung(
        'Bank für Internationalen Zahlungsausgleich',
        'Die US-Notenbank ist Mitglied und sitzt im Verwaltungsrat.',
        'Stand 2026',
        'Wikipedia: Bank für Internationalen Zahlungsausgleich | https://de.wikipedia.org/wiki/Bank_f%C3%BCr_Internationalen_Zahlungsausgleich',
      ),
      KartenVerbindung(
        'BlackRock',
        'Die Fed beauftragte BlackRock in zwei Krisen damit, Wertpapiere für sie zu kaufen und zu verwalten.',
        '2008 und 2020',
        'Wikipedia (englisch): BlackRock | https://en.wikipedia.org/wiki/BlackRock',
      ),
    ],
    quellen: [
      'Wikipedia: Federal Reserve System | https://de.wikipedia.org/wiki/Federal_Reserve_System',
      'Federal Reserve, wem gehört sie | https://www.federalreserve.gov/faqs/about_14986.htm',
    ],
    auch: [
      'materie|Federal Reserve - Washington',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/89/Eccles_Building_%2826088200676%29.jpg/960px-Eccles_Building_%2826088200676%29.jpg',
  ),
  KartenOrt(
    name: 'Europäische Zentralbank',
    badge: 'EZB',
    founded: '1. Juni 1998 in Frankfurt am Main',
    influence: 'Euro und Leitzins',
    description:
        'Die EZB steuert den Euro für 21 Staaten. Als letzter kam am 1. Januar 2026 Bulgarien dazu. Ihr wichtigstes Ziel ist eine Teuerung von zwei Prozent. In der Schuldenkrise versprach Präsident Mario Draghi 2012, alles Nötige zu tun, und kaufte später Staatsanleihen in Billionenhöhe.\n\nDie Unabhängigkeit ist vertraglich garantiert: Keine Regierung darf Weisungen geben. Genau das stört viele, denn gewählt werden die Entscheider nicht von den Bürgern. 2020 rügte das Bundesverfassungsgericht, die Bank habe ihre Anleihekäufe nicht ausreichend begründet.',
    category: 'finance',
    land: 'Deutschland',
    lat: 50.109,
    lng: 8.701,
    punkte: [
      'Ende Oktober 2026 wurde bekannt, dass Christine Lagarde ihr Amt zum 7. Februar 2027 abgibt.',
    ],
    leute: [
      'Wim Duisenberg (erster Präsident)',
      'Mario Draghi (Präsident 2011 bis 2019)',
      'Christine Lagarde (Präsidentin seit November 2019)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Deutsche Bundesbank',
        'Der Präsident der Bundesbank sitzt im Rat der EZB und stimmt über die Zinsen mit ab.',
        '1999',
        'Wikipedia: Deutsche Bundesbank | https://de.wikipedia.org/wiki/Deutsche_Bundesbank',
      ),
      KartenVerbindung(
        'Goldman Sachs',
        'Mario Draghi arbeitete von 2002 bis 2005 für Goldman Sachs International.',
        '2002 bis 2005',
        'Wikipedia: Mario Draghi | https://de.wikipedia.org/wiki/Mario_Draghi',
      ),
      KartenVerbindung(
        'Internationaler Währungsfonds',
        'Christine Lagarde leitete den IWF, bevor sie zur EZB ging.',
        '2011 bis 2019',
        'Wikipedia: Europäische Zentralbank | https://de.wikipedia.org/wiki/Europ%C3%A4ische_Zentralbank',
      ),
      KartenVerbindung(
        'Weltwirtschaftsforum',
        'Christine Lagarde soll nach ihrer Zeit an der Spitze der EZB den Vorsitz des Forums übernehmen.',
        '2026',
        'Wikipedia: Weltwirtschaftsforum | https://de.wikipedia.org/wiki/Weltwirtschaftsforum',
      ),
      KartenVerbindung(
        'Bank für Internationalen Zahlungsausgleich',
        'Die EZB ist Mitglied der BIZ.',
        'Stand 2026',
        'Wikipedia: Bank für Internationalen Zahlungsausgleich | https://de.wikipedia.org/wiki/Bank_f%C3%BCr_Internationalen_Zahlungsausgleich',
      ),
      KartenVerbindung(
        'EU-Kommission',
        'Kommission, EZB und IWF überwachten gemeinsam als „Troika“ die Kredite für Griechenland.',
        '2010 bis 2015',
        'Wikipedia (englisch): European troika | https://en.wikipedia.org/wiki/Troika_(European_group)',
      ),
    ],
    quellen: [
      'Wikipedia: Europäische Zentralbank | https://de.wikipedia.org/wiki/Europ%C3%A4ische_Zentralbank',
      'EZB, eigene Seite | https://www.ecb.europa.eu/ecb/html/index.de.html',
      'Bundesverfassungsgericht, Urteil vom 5. Mai 2020 | https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2020/bvg20-032.html',
    ],
    videos: [
      'MPjPwk1DKm4',
      '93ArQu7Ql4k',
    ],
    auch: [
      'materie|Europäische Zentralbank - Frankfurt',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Europ%C3%A4ische_Zentralbank_-_European_Central_Bank_%2819190136328%29_%28cropped%29.jpg/960px-Europ%C3%A4ische_Zentralbank_-_European_Central_Bank_%2819190136328%29_%28cropped%29.jpg',
  ),
  KartenOrt(
    name: 'Internationaler Währungsfonds',
    badge: 'IWF',
    founded: 'Juli 1944 auf der Konferenz von Bretton Woods',
    influence: 'Kredite für Staaten in Not',
    description:
        'Wenn einem Land das Geld ausgeht, springt der IWF ein. 191 Staaten sind Mitglied. Die Stimmen richten sich nach dem eingezahlten Anteil: Die USA haben 16,49 Prozent, Deutschland 5,31 Prozent. Weil wichtige Beschlüsse 85 Prozent brauchen, können die USA sie allein verhindern.\n\nDie Kredite sind an Bedingungen geknüpft, etwa Kürzungen im Haushalt oder den Verkauf von Staatsbetrieben. In vielen Ländern des Südens und in Griechenland gingen Menschen dagegen auf die Straße. 2013 räumte der Fonds selbst ein, er habe die Folgen des Sparens in Griechenland unterschätzt.',
    category: 'finance',
    land: 'USA',
    lat: 38.899,
    lng: -77.043,
    leute: [
      'Kristalina Georgiewa (Direktorin seit 2019)',
      'Christine Lagarde (Direktorin 2011 bis 2019)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Chinesische Volksbank',
        'Seit 2016 gehört der Renminbi zum Währungskorb der Sonderziehungsrechte des IWF.',
        '2016',
        'Wikipedia: Chinesische Volksbank | https://de.wikipedia.org/wiki/Chinesische_Volksbank',
      ),
      KartenVerbindung(
        'OECD',
        'IWF und OECD arbeiten bei Wirtschaftszahlen und Steuerfragen zusammen.',
        '1961',
        'Wikipedia: Organisation für wirtschaftliche Zusammenarbeit und Entwicklung | https://de.wikipedia.org/wiki/Organisation_f%C3%BCr_wirtschaftliche_Zusammenarbeit_und_Entwicklung',
      ),
      KartenVerbindung(
        'Weltbank',
        'Beide wurden auf derselben Konferenz beschlossen und liegen in Washington nebeneinander.',
        '1944',
        'Wikipedia: Internationaler Währungsfonds | https://de.wikipedia.org/wiki/Internationaler_W%C3%A4hrungsfonds',
      ),
      KartenVerbindung(
        'Europäische Zentralbank',
        'Christine Lagarde leitete den IWF, bevor sie zur EZB ging.',
        '2011 bis 2019',
        'Wikipedia: Europäische Zentralbank | https://de.wikipedia.org/wiki/Europ%C3%A4ische_Zentralbank',
      ),
      KartenVerbindung(
        'Vereinte Nationen',
        'Auch der IWF ist eine Sonderorganisation der Vereinten Nationen, entscheidet aber selbstständig.',
        'seit 1947',
        'Wikipedia: Internationaler Währungsfonds | https://de.wikipedia.org/wiki/Internationaler_W%C3%A4hrungsfonds',
      ),
    ],
    quellen: [
      'Wikipedia: Internationaler Währungsfonds | https://de.wikipedia.org/wiki/Internationaler_W%C3%A4hrungsfonds',
      'IWF, Stimmen der Mitglieder | https://www.imf.org/en/About/executive-board/members-quotas',
    ],
    videos: [
      'j5THd9xTRmA',
      'AyUbF04ELCQ',
    ],
    alteNamen: [
      'IMF',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5e/International_Monetary_Fund_%28IMF%29_%2853844898894%29.jpg/960px-International_Monetary_Fund_%28IMF%29_%2853844898894%29.jpg',
  ),
  KartenOrt(
    name: 'Weltbank',
    videos: [
      'dW-jN546HBs',
    ],
    badge: 'Weltbank',
    founded: '1944 auf der Konferenz von Bretton Woods',
    influence: 'Entwicklung und Großprojekte',
    description:
        'Zuerst half die Weltbank beim Wiederaufbau Europas, heute gibt sie Kredite für Straßen, Schulen und Kraftwerke in ärmeren Ländern. Fünf Organisationen gehören zur Gruppe. Den Präsidenten stellt seit der Gründung immer ein von den USA vorgeschlagener Kandidat.\n\nViele Projekte gingen schief. Für Staudämme wurden Menschen umgesiedelt, ohne dass man sie anständig entschädigte. Seit 1993 können Betroffene sich bei einer eigenen Prüfstelle beschweren. Joseph Stiglitz, früher Chefökonom der Bank, wurde mit seiner Kritik an den harten Auflagen weltberühmt.',
    category: 'finance',
    land: 'USA',
    lat: 38.8990,
    lng: -77.0425,
    leute: [
      'Ajay Banga (Präsident seit Juni 2023)',
      'Joseph Stiglitz (Chefökonom 1997 bis 2000)',
      'Robert McNamara (Präsident 1968 bis 1981)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Welthandelsorganisation',
        'WTO, Weltbank und IWF stimmen sich seit 1996 in Handelsfragen ab.',
        '1996',
        'Wikipedia: Welthandelsorganisation | https://de.wikipedia.org/wiki/Welthandelsorganisation',
      ),
      KartenVerbindung(
        'Pentagon',
        'Robert McNamara wechselte als Verteidigungsminister direkt an die Spitze der Weltbank.',
        '1968',
        'Wikipedia: Robert McNamara | https://de.wikipedia.org/wiki/Robert_McNamara',
      ),
      KartenVerbindung(
        'Internationaler Währungsfonds',
        'Beide wurden auf derselben Konferenz beschlossen und liegen in Washington nebeneinander.',
        '1944',
        'Wikipedia: Internationaler Währungsfonds | https://de.wikipedia.org/wiki/Internationaler_W%C3%A4hrungsfonds',
      ),
    ],
    quellen: [
      'Wikipedia: Weltbank | https://de.wikipedia.org/wiki/Weltbank',
      'Wikipedia (englisch): World Bank | https://en.wikipedia.org/wiki/World_Bank_Group',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/The_World_Bank_Group_%2853844804648%29.jpg/960px-The_World_Bank_Group_%2853844804648%29.jpg',
  ),
  KartenOrt(
    name: 'BlackRock',
    videos: [
      'Hnx5KYva8nQ',
    ],
    badge: 'BLK',
    founded: '1988 in New York, Larry Fink und sieben Partner',
    influence: 'Geldanlage für Millionen Menschen',
    description:
        'BlackRock verwaltet mehr Geld als jede andere Firma: 15,3 Billionen Dollar, Stand 30. Juni 2026. Das Geld gehört nicht BlackRock, sondern Pensionskassen, Versicherungen und Sparern. Aber die Firma stimmt auf den Hauptversammlungen mit ab. Bei fast allen großen deutschen Konzernen gehört sie zu den größten Aktionären.\n\nDazu kommt Aladdin, ein Computersystem, das Risiken berechnet und auch von Konkurrenten und Behörden genutzt wird. Kritiker fürchten, dass zu viel Wissen und Stimmrecht an einer Stelle zusammenlaufen. BlackRock hält dagegen, dass die Anleger jederzeit gehen können.',
    category: 'finance',
    land: 'USA',
    lat: 40.7545,
    lng: -74.0005,
    punkte: [
      'Friedrich Merz leitete von 2016 bis 2020 den Aufsichtsrat der deutschen Tochter.',
    ],
    leute: [
      'Larry Fink (Gründer und Chef)',
      'Friedrich Merz (Aufsichtsrat der deutschen Tochter 2016 bis 2020)',
    ],
    verbindungen: [
      KartenVerbindung(
        'State Street',
        'BlackRock, Vanguard und State Street halten zusammen in neun von zehn großen US-Firmen die größten Anteile.',
        '2017',
        'Wikipedia: State Street Corporation | https://en.wikipedia.org/wiki/State_Street_Corporation',
      ),
      KartenVerbindung(
        'Federal Reserve System',
        'Die Fed beauftragte BlackRock in zwei Krisen damit, Wertpapiere für sie zu kaufen und zu verwalten.',
        '2008 und 2020',
        'Wikipedia (englisch): BlackRock | https://en.wikipedia.org/wiki/BlackRock',
      ),
      KartenVerbindung(
        'Vanguard',
        'Die beiden größten Vermögensverwalter halten oft Anteile an denselben Firmen. Vanguard-Chef Salim Ramji kam von BlackRock.',
        '2024',
        'Wikipedia (englisch): The Vanguard Group | https://en.wikipedia.org/wiki/The_Vanguard_Group',
      ),
      KartenVerbindung(
        'Weltwirtschaftsforum',
        'Larry Fink leitet BlackRock und seit August 2025 gemeinsam mit André Hoffmann das Kuratorium des Forums.',
        '2025',
        'Wikipedia: Weltwirtschaftsforum | https://de.wikipedia.org/wiki/Weltwirtschaftsforum',
      ),
    ],
    quellen: [
      'Wikipedia: BlackRock | https://de.wikipedia.org/wiki/BlackRock',
      'Wikipedia (englisch): BlackRock | https://en.wikipedia.org/wiki/BlackRock',
      'BlackRock, Seite für Anleger | https://ir.blackrock.com/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4b/50_Hudson_Yards_%2855379880087%29.jpg/960px-50_Hudson_Yards_%2855379880087%29.jpg',
  ),
  KartenOrt(
    name: 'Vanguard',
    badge: 'Vanguard',
    founded: '1975 in Pennsylvania, John Bogle',
    influence: 'Indexfonds',
    description:
        'John Bogle hatte eine einfache Idee: Statt teurer Fachleute kauft ein Fonds einfach alle Aktien eines Index. Das spart Gebühren und wurde zum Vorbild für die ganze Branche. Mehr als 50 Millionen Anleger haben hier fast zehn Billionen Dollar liegen.\n\nUngewöhnlich ist die Eigentümerfrage. Vanguard gehört den eigenen Fonds und damit den Menschen, die darin sparen. Es gibt also keinen geheimen Besitzer. Trotzdem haben wenige Verwalter sehr viel Stimmrecht: BlackRock, Vanguard und State Street sind zusammen bei den meisten großen US-Firmen der größte Aktionär.',
    category: 'finance',
    land: 'USA',
    lat: 40.082,
    lng: -75.430,
    leute: [
      'John Bogle (Gründer)',
      'Salim Ramji (Chef seit Juli 2024)',
    ],
    verbindungen: [
      KartenVerbindung(
        'State Street',
        'Vanguard, BlackRock und State Street werden in der Forschung als die drei großen Fondsanbieter zusammen untersucht.',
        '2017',
        'Wikipedia: State Street Corporation | https://en.wikipedia.org/wiki/State_Street_Corporation',
      ),
      KartenVerbindung(
        'BlackRock',
        'Die beiden größten Vermögensverwalter halten oft Anteile an denselben Firmen. Vanguard-Chef Salim Ramji kam von BlackRock.',
        '2024',
        'Wikipedia (englisch): The Vanguard Group | https://en.wikipedia.org/wiki/The_Vanguard_Group',
      ),
    ],
    quellen: [
      'Wikipedia: The Vanguard Group | https://de.wikipedia.org/wiki/The_Vanguard_Group',
      'Wikipedia (englisch): The Vanguard Group | https://en.wikipedia.org/wiki/The_Vanguard_Group',
      'Vanguard, über die Firma | https://investor.vanguard.com/about-us',
    ],
    alteNamen: [
      'Vanguard Group',
    ],
    imageUrl: 'assets/images/karten/vorhang_vanguard.jpg',
  ),
  KartenOrt(
    name: 'Goldman Sachs',
    videos: [
      '3KNY_EAp3dU',
    ],
    badge: 'GS',
    founded: '1869 in New York, Marcus Goldman',
    influence: 'Investmentbank mit Draht zur Politik',
    description:
        'Auffällig viele frühere Manager wechselten in hohe Ämter: Robert Rubin, Henry Paulson und Steven Mnuchin wurden US-Finanzminister, Mario Draghi ging zur Notenbank, Mario Monti wurde Regierungschef in Italien. Kritiker sprechen von einer Drehtür.\n\nDie Bank zahlte mehrfach hohe Strafen. 2016 waren es rund fünf Milliarden Dollar wegen fauler Hypothekenpapiere, 2020 noch einmal 2,9 Milliarden wegen des Skandals um den malaysischen Staatsfonds 1MDB. Für Griechenland hatte sie 2001 ein Geschäft entworfen, das Schulden unsichtbar machte.',
    category: 'finance',
    land: 'USA',
    lat: 40.715,
    lng: -74.014,
    leute: [
      'David Solomon (Chef seit 2018)',
      'Henry Paulson (Finanzminister 2006 bis 2009)',
      'Robert Rubin (Finanzminister 1995 bis 1999)',
      'Steven Mnuchin (Finanzminister 2017 bis 2021)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Europäische Zentralbank',
        'Mario Draghi arbeitete von 2002 bis 2005 für Goldman Sachs International.',
        '2002 bis 2005',
        'Wikipedia: Mario Draghi | https://de.wikipedia.org/wiki/Mario_Draghi',
      ),
    ],
    quellen: [
      'Wikipedia: Goldman Sachs | https://de.wikipedia.org/wiki/Goldman_Sachs',
      'Wikipedia (englisch): Goldman Sachs | https://en.wikipedia.org/wiki/Goldman_Sachs',
      'US-Justizministerium, Vergleich zu 1MDB | https://www.justice.gov/archives/opa/pr/goldman-sachs-charged-foreign-bribery-case-and-agrees-pay-over-29-billion',
    ],
    auch: [
      'materie|Wall Street - New York',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/80/Goldman_Sachs_%2855312935052%29.jpg/960px-Goldman_Sachs_%2855312935052%29.jpg',
  ),
  KartenOrt(
    name: 'City of London',
    badge: 'Square Mile',
    founded: 'alte Rechte, 1067 von Wilhelm dem Eroberer bestätigt',
    influence: 'Finanzplatz mit Sonderrechten',
    description:
        'Die City ist der älteste Teil Londons, gut zweieinhalb Quadratkilometer groß. Nur einige Tausend Menschen wohnen hier, aber Hunderttausende arbeiten in Banken und Versicherungen. Oft heißt es, sie sei ein eigener Staat. Das stimmt nicht: Es gelten die Gesetze des britischen Parlaments.\n\nEigen ist sie trotzdem. Sie hat einen eigenen Bürgermeister, eine eigene Polizei und eine Verwaltung, die älter ist als das Parlament. Als einziger Ort in Großbritannien dürfen hier Firmen bei der Gemeindewahl mitstimmen. Im Unterhaus sitzt zudem ein Vertreter der City hinter dem Stuhl des Präsidenten, der Remembrancer.',
    category: 'finance',
    land: 'Großbritannien',
    lat: 51.5155,
    lng: -0.092,
    punkte: [
      'Der Lord Mayor wechselt jedes Jahr und ist nicht der Bürgermeister von ganz London.',
    ],
    verbindungen: [
      KartenVerbindung(
        'Bank of England',
        'Die Bank steht seit 1734 mitten in der City.',
        'seit 1734',
        'Wikipedia: Bank of England | https://de.wikipedia.org/wiki/Bank_of_England',
      ),
    ],
    quellen: [
      'Wikipedia: City of London | https://de.wikipedia.org/wiki/City_of_London',
      'City of London, wer wählen darf | https://www.cityoflondon.gov.uk/about-us/voting-elections',
    ],
    videos: [
      'c1JYxbWOZXc',
    ],
    auch: [
      'materie|City of London - Finanzdistrikt',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Banco_de_Inglaterra%2C_Londres%2C_Inglaterra%2C_2014-08-11%2C_DD_141.JPG/960px-Banco_de_Inglaterra%2C_Londres%2C_Inglaterra%2C_2014-08-11%2C_DD_141.JPG',
  ),
  KartenOrt(
    name: 'Bank of England',
    badge: 'BoE',
    founded: '27. Juli 1694, William Paterson',
    influence: 'Britisches Pfund',
    description:
        'König Wilhelm III. brauchte Geld für den Krieg gegen Frankreich. 1268 Geldgeber liehen es ihm und durften dafür eine Bank gründen, die Banknoten ausgibt. Das Modell machte Schule. Zweieinhalb Jahrhunderte lang gehörte die Bank privaten Aktionären, erst 1946 wurde sie verstaatlicht.\n\nSeit 1997 entscheidet sie allein über den Zins. In ihren Kellern liegt eines der größten Goldlager der Welt, auch für andere Staaten. Das wurde politisch, als die Bank Venezuela ab 2018 die Herausgabe seines Goldes verweigerte.',
    category: 'finance',
    land: 'Großbritannien',
    lat: 51.514,
    lng: -0.088,
    leute: [
      'William Paterson (Gründer)',
      'Andrew Bailey (Gouverneur seit März 2020)',
      'Mark Carney (Gouverneur 2013 bis 2020, seit 2025 Premierminister von Kanada)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Bank für Internationalen Zahlungsausgleich',
        'Der britische Notenbankchef Montagu Norman gehörte zu den Gründern, die Bank ist bis heute Mitglied.',
        'seit 1930',
        'Wikipedia: Bank für Internationalen Zahlungsausgleich | https://de.wikipedia.org/wiki/Bank_f%C3%BCr_Internationalen_Zahlungsausgleich',
      ),
      KartenVerbindung(
        'City of London',
        'Die Bank steht seit 1734 mitten in der City.',
        'seit 1734',
        'Wikipedia: Bank of England | https://de.wikipedia.org/wiki/Bank_of_England',
      ),
    ],
    quellen: [
      'Wikipedia: Bank of England | https://de.wikipedia.org/wiki/Bank_of_England',
      'Bank of England, eigene Geschichte | https://www.bankofengland.co.uk/about/history',
    ],
    auch: [
      'materie|City of London - Finanzdistrikt',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/A_view_of_the_Bank_of_England%2C_Threadneedle_Street%2C_London_%28NYPL_Hades-280166-1253467%29.tiff/lossy-page1-960px-A_view_of_the_Bank_of_England%2C_Threadneedle_Street%2C_London_%28NYPL_Hades-280166-1253467%29.tiff.jpg',
  ),
  KartenOrt(
    name: 'CIA-Zentrale',
    badge: 'Langley',
    founded: 'September 1947 durch den National Security Act',
    influence: 'Auslandsgeheimdienst der USA',
    description:
        'Die CIA sammelt Nachrichten im Ausland und greift verdeckt ein. Beides ist heute gut erforscht, weil viele Akten frei sind. 1953 half sie, den iranischen Regierungschef Mossadegh zu stürzen, 1954 die Regierung von Guatemala. In Chile arbeitete sie vor dem Putsch von 1973 gegen Präsident Allende.\n\nIm Programm MKULTRA gab sie Menschen ohne deren Wissen LSD. 1975 machte der Church-Ausschuss des Senats vieles davon öffentlich. Seitdem wacht ein eigener Ausschuss über die Geheimdienste. Der Bericht des Senats von 2014 über Folter in geheimen Gefängnissen zeigte, dass Kontrolle allein nicht reicht.',
    category: 'intel',
    land: 'USA',
    lat: 38.952,
    lng: -77.146,
    leute: [
      'Allen Dulles (Direktor 1953 bis 1961)',
      'George H. W. Bush (Direktor 1976 bis 1977)',
      'John Ratcliffe (Direktor seit Januar 2025)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Amazon',
        'Die CIA ließ ab 2013 eine eigene Cloud von Amazon Web Services bauen.',
        '2013',
        'Wikipedia: Amazon | https://de.wikipedia.org/wiki/Amazon',
      ),
      KartenVerbindung(
        'Palantir',
        'In-Q-Tel, die Kapitalfirma der CIA, gehörte zu den ersten Geldgebern von Palantir.',
        '2005',
        'Wikipedia: Palantir Technologies | https://de.wikipedia.org/wiki/Palantir_Technologies',
      ),
      KartenVerbindung(
        'BND',
        'CIA und BND kauften heimlich die Schweizer Firma Crypto AG und lasen jahrzehntelang verschlüsselte Nachrichten anderer Staaten mit.',
        '1970 bis 1993',
        'Wikipedia: Operation Rubikon | https://de.wikipedia.org/wiki/Operation_Rubikon',
      ),
      KartenVerbindung(
        'Googleplex',
        'Der Geldgeber In-Q-Tel, aus der CIA entstanden, finanzierte die Firma Keyhole, aus der Google Earth wurde.',
        '2003 und 2004',
        'Wikipedia (englisch): In-Q-Tel | https://en.wikipedia.org/wiki/In-Q-Tel',
      ),
      KartenVerbindung(
        'Skull & Bones',
        'George H. W. Bush, Mitglied seit 1948, leitete später die CIA.',
        '1976',
        'Wikipedia: Skull & Bones | https://de.wikipedia.org/wiki/Skull_%26_Bones',
      ),
      KartenVerbindung(
        'MI6',
        'Beide Dienste planten gemeinsam den Sturz des iranischen Regierungschefs Mossadegh.',
        '1953',
        'Wikipedia: Operation Ajax | https://de.wikipedia.org/wiki/Operation_Ajax',
      ),
      KartenVerbindung(
        'Yale University',
        'Viele Mitarbeiter der ersten Jahre kamen von der Universität Yale, der bekannteste war James Angleton.',
        'ab 1947',
        'Wikipedia (englisch): James Jesus Angleton | https://en.wikipedia.org/wiki/James_Jesus_Angleton',
      ),
    ],
    quellen: [
      'Wikipedia: Central Intelligence Agency | https://de.wikipedia.org/wiki/Central_Intelligence_Agency',
      'Wikipedia (englisch): Central Intelligence Agency | https://en.wikipedia.org/wiki/Central_Intelligence_Agency',
      'US-Senat, der Church-Ausschuss | https://www.senate.gov/about/powers-procedures/investigations/church-committee.htm',
    ],
    videos: [
      'TXq5STIFiTo',
      '5L17fM4RK3k',
    ],
    akten: [
      'massenlenkung_mkultra',
    ],
    alteNamen: [
      'CIA HQ',
    ],
    auch: [
      'materie|CIA Hauptquartier - Langley',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/04/Original_Headquarters_Building_%28OHB%29_-_Flickr_-_The_Central_Intelligence_Agency_%282%29.jpg/960px-Original_Headquarters_Building_%28OHB%29_-_Flickr_-_The_Central_Intelligence_Agency_%282%29.jpg',
  ),
  KartenOrt(
    name: 'NSA-Zentrale',
    videos: [
      'OuO135_5Rxk',
    ],
    badge: 'Fort Meade',
    founded: '4. November 1952, geheime Anordnung von Präsident Truman',
    influence: 'Abhören und Entschlüsseln',
    description:
        'Die NSA hört weltweit Funk, Telefon und Internet ab. Ihre Gründung war so geheim, dass die drei Buchstaben scherzhaft als „No Such Agency“ gelesen wurden, also „So eine Behörde gibt es nicht“.\n\n2013 gab ihr Mitarbeiter Edward Snowden Tausende Dokumente an Journalisten. Sie zeigten Programme wie PRISM, mit dem die Behörde an Daten großer Internetfirmen kam, und das Abhören befreundeter Regierungen, auch des Handys von Angela Merkel. Ein US-Berufungsgericht erklärte 2020 das massenhafte Sammeln von Telefondaten für rechtswidrig. Snowden lebt seitdem in Russland.',
    category: 'intel',
    land: 'USA',
    lat: 39.108,
    lng: -76.771,
    leute: [
      'Keith Alexander (Direktor 2005 bis 2014)',
      'Edward Snowden (brachte die Programme ans Licht)',
    ],
    verbindungen: [
      KartenVerbindung(
        'GCHQ',
        'Beide Dienste teilen seit 1946 ihre Ergebnisse, zusammen mit Kanada, Australien und Neuseeland.',
        'seit 1946',
        'Wikipedia (englisch): GCHQ | https://en.wikipedia.org/wiki/GCHQ',
      ),
      KartenVerbindung(
        'BND',
        'In Bad Aibling arbeiteten NSA und BND jahrelang zusammen. Der Bundestag untersuchte das ab 2014.',
        '2002 bis 2015',
        'Wikipedia: Bundesnachrichtendienst | https://de.wikipedia.org/wiki/Bundesnachrichtendienst',
      ),
      KartenVerbindung(
        'Googleplex',
        'Die Snowden-Dokumente nannten Google als eine der Firmen im Programm PRISM. Google bestritt einen direkten Zugriff.',
        '2013',
        'Wikipedia (englisch): National Security Agency | https://en.wikipedia.org/wiki/National_Security_Agency',
      ),
    ],
    quellen: [
      'Wikipedia: National Security Agency | https://de.wikipedia.org/wiki/National_Security_Agency',
      'Wikipedia (englisch): National Security Agency | https://en.wikipedia.org/wiki/National_Security_Agency',
      'Deutscher Bundestag, Bericht des NSA-Ausschusses | https://dserver.bundestag.de/btd/18/128/1812850.pdf',
    ],
    akten: [
      'deutschland_nsa_ausschuss',
    ],
    alteNamen: [
      'NSA HQ',
    ],
    auch: [
      'materie|NSA Hauptquartier - Fort Meade',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/National_Security_Agency_headquarters%2C_Fort_Meade%2C_Maryland.jpg/960px-National_Security_Agency_headquarters%2C_Fort_Meade%2C_Maryland.jpg',
  ),
  KartenOrt(
    name: 'MI6',
    badge: 'MI6',
    founded: '1909 als Teil des Secret Service Bureau',
    influence: 'Britischer Auslandsgeheimdienst',
    description:
        'Der Secret Intelligence Service wurde erst 1994 amtlich zugegeben. Da war er 85 Jahre alt. Sein Haus an der Themse in Vauxhall kennt jeder aus den Bond-Filmen. Der erste Leiter Mansfield Cumming unterschrieb mit grüner Tinte und dem Buchstaben C. So heißt der Chef bis heute.\n\nIm Kalten Krieg erlebte der Dienst seine größte Niederlage: Kim Philby, einer der höchsten Beamten, spionierte für Moskau. 2002 lieferte MI6 falsche Angaben über irakische Massenvernichtungswaffen, mit denen der Krieg begründet wurde. Das hielt 2016 der Chilcot-Bericht fest.',
    category: 'intel',
    land: 'Großbritannien',
    lat: 51.487,
    lng: -0.124,
    punkte: [
      'Seit Herbst 2025 leitet mit Blaise Metreweli erstmals eine Frau den Dienst.',
    ],
    leute: [
      'Mansfield Cumming (erster Leiter)',
      'Kim Philby (Doppelagent)',
      'Blaise Metreweli (Leiterin seit 2025)',
    ],
    verbindungen: [
      KartenVerbindung(
        'DGSE',
        'MI6 und DGSE arbeiten als Auslandsdienste zweier Atommächte im Rahmen der NATO zusammen.',
        '2010',
        'Wikipedia: Direction générale de la Sécurité extérieure | https://fr.wikipedia.org/wiki/Direction_g%C3%A9n%C3%A9rale_de_la_S%C3%A9curit%C3%A9_ext%C3%A9rieure',
      ),
      KartenVerbindung(
        'CIA-Zentrale',
        'Beide Dienste planten gemeinsam den Sturz des iranischen Regierungschefs Mossadegh.',
        '1953',
        'Wikipedia: Operation Ajax | https://de.wikipedia.org/wiki/Operation_Ajax',
      ),
    ],
    quellen: [
      'Wikipedia: Secret Intelligence Service | https://de.wikipedia.org/wiki/Secret_Intelligence_Service',
      'MI6, eigene Seite | https://www.sis.gov.uk/',
    ],
    videos: [
      'ebFVJPZxh0Q',
    ],
    alteNamen: [
      'MI6 / SIS',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/01/SIS_building_%2826327425611%29.jpg/960px-SIS_building_%2826327425611%29.jpg',
  ),
  KartenOrt(
    name: 'GCHQ',
    videos: [
      'ou41KovchUs',
    ],
    badge: 'GCHQ',
    founded: '1. November 1919 als Government Code and Cypher School',
    influence: 'Britischer Abhördienst',
    description:
        'Im Zweiten Weltkrieg knackten die Leute dieses Dienstes in Bletchley Park die deutschen Enigma-Schlüssel. Seit 1946 heißt er GCHQ, seit 1952 sitzt er in Cheltenham. Der runde Bau von 2003 wird „Doughnut“ genannt.\n\nDurch Edward Snowden wurde 2013 das Programm Tempora bekannt. Damit zapfte der Dienst Glasfaserkabel an, durch die große Teile des Internetverkehrs laufen. 2021 entschied der Europäische Gerichtshof für Menschenrechte, dass diese Massenüberwachung das Recht auf Privatleben verletzte, weil die Kontrolle fehlte.',
    category: 'intel',
    land: 'Großbritannien',
    lat: 51.899,
    lng: -2.124,
    leute: [
      'Alan Turing (arbeitete in Bletchley Park)',
      'Anne Keast-Butler (Leiterin seit 2023)',
    ],
    verbindungen: [
      KartenVerbindung(
        'NSA-Zentrale',
        'Beide Dienste teilen seit 1946 ihre Ergebnisse, zusammen mit Kanada, Australien und Neuseeland.',
        'seit 1946',
        'Wikipedia (englisch): GCHQ | https://en.wikipedia.org/wiki/GCHQ',
      ),
    ],
    quellen: [
      'Wikipedia: Government Communications Headquarters | https://de.wikipedia.org/wiki/Government_Communications_Headquarters',
      'Wikipedia (englisch): GCHQ | https://en.wikipedia.org/wiki/GCHQ',
      'GCHQ, eigene Geschichte | https://www.gchq.gov.uk/section/history/our-origins-and-wwi',
    ],
    alteNamen: [
      'GCHQ Cheltenham',
    ],
    auch: [
      'materie|GCHQ - Cheltenham',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/72/GCHQ-aerial.jpg/960px-GCHQ-aerial.jpg',
  ),
  KartenOrt(
    name: 'Mossad',
    badge: 'Mossad',
    founded: 'Dezember 1949, David Ben-Gurion',
    influence: 'Israelischer Auslandsgeheimdienst',
    description:
        'Das „Institut“ sammelt Nachrichten im Ausland und führt verdeckte Einsätze durch. 1960 entführte es Adolf Eichmann, den Organisator des Massenmords an den europäischen Juden, aus Argentinien. Der Prozess in Jerusalem zeigte der Welt erstmals ausführlich, was geschehen war.\n\nNach dem Attentat bei den Olympischen Spielen 1972 ließ Israel Beteiligte töten. In Lillehammer traf es 1973 einen Unschuldigen, den Kellner Ahmed Bouchiki. Norwegen verurteilte mehrere Agenten. Solche Einsätze bestätigt der Dienst selten. Den Namen des Chefs nennt er seit 1996 öffentlich.',
    category: 'intel',
    land: 'Israel',
    lat: 32.157,
    lng: 34.831,
    punkte: [
      'Seit Juni 2026 leitet Roman Gofman den Dienst.',
    ],
    leute: [
      'Reuven Schiloach (erster Direktor)',
      'David Barnea (Direktor 2021 bis 2026)',
      'Roman Gofman (Direktor seit 2026)',
    ],
    quellen: [
      'Wikipedia: Mossad | https://de.wikipedia.org/wiki/Mossad',
      'Mossad, eigene Seite | https://www.mossad.gov.il/en',
    ],
    videos: [
      'h3fAHeQIAu4',
      'KLsm3dDTkMY',
    ],
    alteNamen: [
      'Mossad / Glilot',
    ],
    imageUrl: 'assets/images/karten/vorhang_mossad.jpg',
  ),
  KartenOrt(
    name: 'BND',
    badge: 'BND',
    founded: '1. April 1956, hervorgegangen aus der Organisation Gehlen',
    influence: 'Deutscher Auslandsgeheimdienst',
    description:
        'Reinhard Gehlen war im Krieg Chef der Abteilung „Fremde Heere Ost“. 1946 baute er für die US-Armee einen Nachrichtendienst auf, später übernahm ihn die CIA und 1956 die Bundesrepublik. In den ersten Jahren arbeiteten dort viele ehemalige SS- und Gestapo-Leute. Eine unabhängige Historikerkommission hat das bis 2022 in vielen Bänden aufgearbeitet.\n\nHeute hat der Dienst rund 7000 Beschäftigte. 2019 zog er aus Pullach in die neue Zentrale in Berlin-Mitte. 2020 entschied das Bundesverfassungsgericht, dass auch Ausländer im Ausland vor grenzenloser Überwachung geschützt sind. Das Gesetz musste geändert werden.',
    category: 'intel',
    land: 'Deutschland',
    lat: 52.534,
    lng: 13.371,
    punkte: [
      'Präsident ist seit September 2025 Martin Jäger.',
    ],
    leute: [
      'Reinhard Gehlen (erster Präsident)',
      'Bruno Kahl (Präsident 2016 bis 2025)',
      'Martin Jäger (Präsident seit 2025)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Bundesamt für Verfassungsschutz',
        'Der Verfassungsschutz arbeitet im Inland, der BND im Ausland. Beide tauschen Erkenntnisse im Gemeinsamen Terrorismusabwehrzentrum aus.',
        '2004',
        'Wikipedia: Bundesamt für Verfassungsschutz | https://de.wikipedia.org/wiki/Bundesamt_f%C3%BCr_Verfassungsschutz',
      ),
      KartenVerbindung(
        'Stiftung Wissenschaft und Politik',
        'Die Gründung der SWP 1962 wurde vom BND unterstützt, ihr erster Direktor kam aus seinem Umfeld.',
        '1962',
        'Wikipedia: Stiftung Wissenschaft und Politik | https://de.wikipedia.org/wiki/Stiftung_Wissenschaft_und_Politik',
      ),
      KartenVerbindung(
        'CIA-Zentrale',
        'CIA und BND kauften heimlich die Schweizer Firma Crypto AG und lasen jahrzehntelang verschlüsselte Nachrichten anderer Staaten mit.',
        '1970 bis 1993',
        'Wikipedia: Operation Rubikon | https://de.wikipedia.org/wiki/Operation_Rubikon',
      ),
      KartenVerbindung(
        'NSA-Zentrale',
        'In Bad Aibling arbeiteten NSA und BND jahrelang zusammen. Der Bundestag untersuchte das ab 2014.',
        '2002 bis 2015',
        'Wikipedia: Bundesnachrichtendienst | https://de.wikipedia.org/wiki/Bundesnachrichtendienst',
      ),
    ],
    quellen: [
      'Wikipedia: Bundesnachrichtendienst | https://de.wikipedia.org/wiki/Bundesnachrichtendienst',
      'BND, eigene Seite | https://www.bnd.bund.de/',
      'Bundesverfassungsgericht, Urteil vom 19. Mai 2020 | https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2020/bvg20-037.html',
    ],
    videos: [
      'iv-22PPfpYE',
      'JgxagKDlUsY',
    ],
    akten: [
      'deutschland_nsa_ausschuss',
    ],
    auch: [
      'materie|Abhörstation Bad Aibling',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Zentrale_des_Bundesnachrichtendienst%2C_Berlin.jpg/960px-Zentrale_des_Bundesnachrichtendienst%2C_Berlin.jpg',
  ),
  KartenOrt(
    name: 'FSB in der Lubjanka',
    badge: 'FSB',
    founded: '1995, Nachfolger des sowjetischen KGB im Inland',
    influence: 'Russischer Inlandsgeheimdienst',
    description:
        'Das gelbe Haus am Moskauer Lubjanka-Platz ist seit 1918 Sitz der Geheimpolizei. In seinem Keller saßen unter Stalin Gefangene, viele wurden erschossen. Heute arbeitet hier der FSB, zuständig für Terrorabwehr, Grenzschutz und das Überwachen von Gegnern der Regierung.\n\nWladimir Putin leitete den Dienst 1998 und 1999, bevor er Regierungschef wurde. Recherchen von Bellingcat und dem Spiegel nannten 2020 Beamte des FSB als Täter beim Giftanschlag auf Alexei Nawalny. Moskau wies das zurück. Gegenüber der Zentrale erinnert seit 1990 ein Stein von den Solowezki-Inseln an die Opfer.',
    category: 'intel',
    land: 'Russland',
    lat: 55.760,
    lng: 37.628,
    leute: [
      'Wladimir Putin (Direktor 1998 bis 1999)',
      'Nikolai Patruschew (Direktor 1999 bis 2008)',
      'Alexander Bortnikow (Direktor seit 2008)',
    ],
    quellen: [
      'Wikipedia: FSB (Geheimdienst) | https://de.wikipedia.org/wiki/FSB_(Geheimdienst)',
      'Bellingcat, Recherche zum Anschlag auf Nawalny | https://www.bellingcat.com/news/uk-and-europe/2020/12/14/fsb-team-of-chemical-weapon-experts-implicated-in-alexey-navalny-novichok-poisoning/',
    ],
    videos: [
      'EN6HgULDHsA',
      '0mPNkJwDRSo',
    ],
    alteNamen: [
      'FSB Lubjanka',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Lubyanka_Building.jpg/960px-Lubyanka_Building.jpg',
  ),
  KartenOrt(
    name: 'Pentagon',
    badge: 'DoD',
    founded: 'Januar 1943 in Arlington',
    influence: 'Militär der USA',
    description:
        'In nur 16 Monaten entstand während des Krieges dieser fünfeckige Bau. Rund 26.000 Menschen arbeiten darin. Acht Jahrzehnte lang war er das größte Bürogebäude der Welt. Seit 2023 hält diesen Titel die Diamantenbörse im indischen Surat.\n\nIm Haushalt 2025 standen rund 850 Milliarden Dollar, mehr als bei den nächsten Ländern der Liste zusammen. Eine Buchprüfung hat das Ministerium seit der ersten im Jahr 2018 noch nie ohne Beanstandung bestanden. Präsident Eisenhower, selbst General, warnte schon 1961 vor dem Einfluss des „militärisch-industriellen Komplexes“.',
    category: 'intel',
    land: 'USA',
    lat: 38.871,
    lng: -77.056,
    punkte: [
      'Seit September 2025 darf sich das Ministerium nach einer Anordnung von Präsident Trump auch „Kriegsministerium“ nennen.',
    ],
    verbindungen: [
      KartenVerbindung(
        'DARPA',
        'Die DARPA ist die Forschungsabteilung des Ministeriums.',
        'seit 1958',
        'Wikipedia: Defense Advanced Research Projects Agency | https://de.wikipedia.org/wiki/Defense_Advanced_Research_Projects_Agency',
      ),
      KartenVerbindung(
        'NATO-Hauptquartier',
        'Den obersten Befehl über die Truppen der NATO in Europa hat immer ein US-General.',
        'seit 1951',
        'Wikipedia (englisch): Supreme Allied Commander Europe | https://en.wikipedia.org/wiki/Supreme_Allied_Commander_Europe',
      ),
      KartenVerbindung(
        'Atlantic Council',
        'Chuck Hagel wechselte vom Vorsitz des Atlantic Council an die Spitze des Verteidigungsministeriums.',
        '2013',
        'Wikipedia: Atlantic Council | https://de.wikipedia.org/wiki/Atlantic_Council',
      ),
      KartenVerbindung(
        'RAND Corporation',
        'RAND entstand für die US-Luftwaffe und arbeitet bis heute im Auftrag des Verteidigungsministeriums.',
        'seit 1946',
        'Wikipedia: RAND Corporation | https://de.wikipedia.org/wiki/RAND_Corporation',
      ),
      KartenVerbindung(
        'CSIS',
        'John Hamre war stellvertretender Verteidigungsminister, bevor er das CSIS übernahm.',
        '2000',
        'Wikipedia: Center for Strategic and International Studies | https://de.wikipedia.org/wiki/Center_for_Strategic_and_International_Studies',
      ),
      KartenVerbindung(
        'Weltbank',
        'Robert McNamara wechselte als Verteidigungsminister direkt an die Spitze der Weltbank.',
        '1968',
        'Wikipedia: Robert McNamara | https://de.wikipedia.org/wiki/Robert_McNamara',
      ),
    ],
    quellen: [
      'Wikipedia: Pentagon | https://de.wikipedia.org/wiki/Pentagon',
      'Wikipedia (englisch): The Pentagon | https://en.wikipedia.org/wiki/The_Pentagon',
      'Wikipedia (englisch): Surat Diamond Bourse | https://en.wikipedia.org/wiki/Surat_Diamond_Bourse',
      'US-Rechnungshof zu den Buchprüfungen | https://www.gao.gov/products/gao-24-106890',
    ],
    videos: [
      '0i-8lAQWDnU',
    ],
    auch: [
      'materie|Pentagon - Arlington',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/The_Pentagon%2C_Headquarters_of_the_US_Department_of_Defense_%28cropped2%29.jpg/960px-The_Pentagon%2C_Headquarters_of_the_US_Department_of_Defense_%28cropped2%29.jpg',
  ),
  KartenOrt(
    name: 'DARPA',
    badge: 'DARPA',
    founded: 'Februar 1958, Antwort auf den Sputnik',
    influence: 'Forschung für das Militär',
    description:
        'Als die Sowjetunion 1957 den ersten Satelliten startete, wollte sich die US-Regierung nie wieder überraschen lassen. Die neue Behörde bezahlt seitdem Ideen, die anderen zu verrückt sind. Aus dem ARPANET von 1969 wurde das Internet. Auch Tarnkappenflugzeuge und Vorläufer der Satellitennavigation kamen von hier.\n\nMit etwa vier Milliarden Dollar im Jahr und nur gut 200 festen Leuten vergibt sie Aufträge an Universitäten und Firmen. Manche Projekte weckten Angst, etwa „Total Information Awareness“, das 2002 Daten aller Bürger verknüpfen sollte. Der Kongress strich dafür 2003 das Geld.',
    category: 'tech',
    land: 'USA',
    lat: 38.881,
    lng: -77.108,
    verbindungen: [
      KartenVerbindung(
        'Massachusetts Institute of Technology',
        'Viele Forschungsprojekte des MIT werden seit den 1960er-Jahren von der DARPA bezahlt.',
        '1963',
        'Wikipedia: Massachusetts Institute of Technology | https://de.wikipedia.org/wiki/Massachusetts_Institute_of_Technology',
      ),
      KartenVerbindung(
        'Pentagon',
        'Die DARPA ist die Forschungsabteilung des Ministeriums.',
        'seit 1958',
        'Wikipedia: Defense Advanced Research Projects Agency | https://de.wikipedia.org/wiki/Defense_Advanced_Research_Projects_Agency',
      ),
    ],
    quellen: [
      'Wikipedia: Defense Advanced Research Projects Agency | https://de.wikipedia.org/wiki/Defense_Advanced_Research_Projects_Agency',
      'Wikipedia (englisch): DARPA | https://en.wikipedia.org/wiki/DARPA',
      'DARPA, eigene Seite | https://www.darpa.mil/about',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5d/DARPA_HQ_%2852368078715%29.jpg/960px-DARPA_HQ_%2852368078715%29.jpg',
  ),
  KartenOrt(
    name: 'Googleplex',
    badge: 'Alphabet',
    founded: 'Google 1998, Mutterfirma Alphabet seit Oktober 2015',
    influence: 'Suche, Werbung, YouTube, Android',
    description:
        'Fast jede Suche im Netz läuft über Google. Dazu kommen YouTube, Android, der Browser Chrome und das Geschäft mit Werbung. 2025 nahm die Mutterfirma Alphabet 403 Milliarden Dollar ein und behielt davon 132 Milliarden als Gewinn.\n\nWas du auf Seite eins findest, entscheidet ein Rechenverfahren, das niemand außerhalb kennt. Ein US-Gericht stellte im August 2024 fest, dass Google sein Monopol bei der Suche verbotenerweise abgesichert hat. Die EU verhängte seit 2017 mehrere Strafen in Milliardenhöhe.',
    category: 'tech',
    land: 'USA',
    lat: 37.422,
    lng: -122.084,
    punkte: [
      'Larry Page und Sergey Brin halten zusammen die Mehrheit der Stimmen, obwohl ihnen nur ein kleiner Teil der Aktien gehört.',
    ],
    leute: [
      'Larry Page (Gründer)',
      'Sergey Brin (Gründer)',
      'Sundar Pichai (Chef seit 2015, von Alphabet seit 2019)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Stanford University',
        'Google entstand aus dem Forschungsprojekt zweier Doktoranden in Stanford.',
        '1998',
        'Wikipedia: Stanford University | https://de.wikipedia.org/wiki/Stanford_University',
      ),
      KartenVerbindung(
        'Bilderberg-Konferenz',
        'Eric Schmidt, lange Chef von Google, nahm mehrfach teil.',
        'ab 2007',
        'Wikipedia: Eric Schmidt | https://de.wikipedia.org/wiki/Eric_Schmidt',
      ),
      KartenVerbindung(
        'CIA-Zentrale',
        'Der Geldgeber In-Q-Tel, aus der CIA entstanden, finanzierte die Firma Keyhole, aus der Google Earth wurde.',
        '2003 und 2004',
        'Wikipedia (englisch): In-Q-Tel | https://en.wikipedia.org/wiki/In-Q-Tel',
      ),
      KartenVerbindung(
        'NSA-Zentrale',
        'Die Snowden-Dokumente nannten Google als eine der Firmen im Programm PRISM. Google bestritt einen direkten Zugriff.',
        '2013',
        'Wikipedia (englisch): National Security Agency | https://en.wikipedia.org/wiki/National_Security_Agency',
      ),
      KartenVerbindung(
        'Meta',
        'Beide verdienen ihr Geld vor allem mit Werbung im Netz. Das Bundeskartellamt nannte die Stellung von Google dort außerordentlich stark.',
        '2023',
        'Bundeskartellamt | https://www.bundeskartellamt.de/SharedDocs/Meldung/DE/Pressemitteilungen/2023/31_05_2023_SU_Online_Werbung.html',
      ),
    ],
    quellen: [
      'Wikipedia: Alphabet Inc. | https://de.wikipedia.org/wiki/Alphabet_Inc.',
      'Wikipedia (englisch): Alphabet Inc. | https://en.wikipedia.org/wiki/Alphabet_Inc.',
      'US-Justizministerium zum Urteil vom August 2024 | https://www.justice.gov/opa/pr/department-justice-prevails-landmark-antitrust-case-against-google',
    ],
    videos: [
      'tCd_t9dGr74',
      'tBl3c-84e9M',
    ],
    akten: [
      'massenlenkung_daten',
    ],
    alteNamen: [
      'Google HQ Mountain View',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e2/Google_Campus%2C_Mountain_View%2C_CA.jpg/960px-Google_Campus%2C_Mountain_View%2C_CA.jpg',
  ),
  KartenOrt(
    name: 'Meta',
    badge: 'Meta',
    founded: '2004 als Facebook, Mark Zuckerberg',
    influence: 'Facebook, Instagram, WhatsApp',
    description:
        'Mehr als drei Milliarden Menschen benutzen jeden Tag mindestens eine App dieser Firma. Was sie dort sehen, wählt ein Rechenverfahren aus, das auf möglichst lange Nutzung zielt. Mark Zuckerberg kann allein entscheiden, weil seine Aktien zehnfaches Stimmrecht haben.\n\n2018 kam heraus, dass Cambridge Analytica Daten von bis zu 87 Millionen Menschen für Wahlwerbung bekommen hatte. Meta zahlte dafür fünf Milliarden Dollar Strafe. 2021 legte Mitarbeiterin Frances Haugen interne Studien vor. Danach wusste die Firma, dass Instagram manchen Mädchen schadet. Im Januar 2025 beendete Meta in den USA die Zusammenarbeit mit unabhängigen Faktenprüfern.',
    category: 'media',
    land: 'USA',
    lat: 37.485,
    lng: -122.148,
    leute: [
      'Mark Zuckerberg (Gründer und Chef)',
      'Frances Haugen (brachte interne Studien ans Licht)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Googleplex',
        'Beide verdienen ihr Geld vor allem mit Werbung im Netz. Das Bundeskartellamt nannte die Stellung von Google dort außerordentlich stark.',
        '2023',
        'Bundeskartellamt | https://www.bundeskartellamt.de/SharedDocs/Meldung/DE/Pressemitteilungen/2023/31_05_2023_SU_Online_Werbung.html',
      ),
    ],
    quellen: [
      'Wikipedia: Meta Platforms | https://de.wikipedia.org/wiki/Meta_Platforms',
      'Wikipedia (englisch): Meta Platforms | https://en.wikipedia.org/wiki/Meta_Platforms',
      'US-Handelsaufsicht, Strafe von 2019 | https://www.ftc.gov/news-events/news/press-releases/2019/07/ftc-imposes-5-billion-penalty-sweeping-new-privacy-restrictions-facebook',
    ],
    videos: [
      'RkHjSQjDK8w',
      'xCHxug5_8gM',
    ],
    akten: [
      'massenlenkung_daten',
    ],
    alteNamen: [
      'Meta HQ Menlo Park',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Meta_Platforms_Headquarters_Menlo_Park_California.jpg/960px-Meta_Platforms_Headquarters_Menlo_Park_California.jpg',
  ),
  KartenOrt(
    name: 'Microsoft',
    badge: 'MSFT',
    founded: 'April 1975, Bill Gates und Paul Allen',
    influence: 'Software, Cloud, künstliche Intelligenz',
    description:
        'Windows und Office laufen in fast jedem Büro, auch in deutschen Ämtern. Damit hängt der Staat an einer einzigen US-Firma. Der Bund lässt deshalb eine eigene Arbeitsumgebung aus freier Software entwickeln.\n\nNach dem Umbau von OpenAI im Oktober 2025 hält Microsoft rund 27 Prozent an der Firma hinter ChatGPT. Wer künstliche Intelligenz im großen Stil nutzen will, landet oft in den Rechenzentren von Microsoft. Bill Gates verließ den Verwaltungsrat 2020 und hat im Unternehmen kein Amt mehr.',
    category: 'tech',
    land: 'USA',
    lat: 47.640,
    lng: -122.130,
    leute: [
      'Bill Gates (Mitgründer, bis 2020 im Verwaltungsrat)',
      'Satya Nadella (Chef seit 2014)',
    ],
    verbindungen: [
      KartenVerbindung(
        'OpenAI',
        'Microsoft investierte ab 2019 mehr als zehn Milliarden Dollar in OpenAI.',
        '2019',
        'Wikipedia: OpenAI | https://de.wikipedia.org/wiki/OpenAI',
      ),
      KartenVerbindung(
        'Gates Foundation',
        'Das Geld der Stiftung stammt zum großen Teil aus dem Vermögen, das Bill Gates mit Microsoft verdiente.',
        'seit 2000',
        'Wikipedia: Bill & Melinda Gates Foundation | https://de.wikipedia.org/wiki/Gates_Foundation',
      ),
    ],
    quellen: [
      'Wikipedia: Microsoft | https://de.wikipedia.org/wiki/Microsoft',
      'Wikipedia (englisch): Microsoft | https://en.wikipedia.org/wiki/Microsoft',
      'Microsoft, die Vereinbarung mit OpenAI | https://blogs.microsoft.com/blog/2025/10/28/the-next-chapter-of-the-microsoft-openai-partnership/',
    ],
    videos: [
      'yVKEGLgGUcA',
    ],
    alteNamen: [
      'Microsoft HQ Redmond',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/64/Microsoft_Redmond_Campus_redevelopment_aerial_view%2C_Sept._2021.jpg/960px-Microsoft_Redmond_Campus_redevelopment_aerial_view%2C_Sept._2021.jpg',
  ),
  KartenOrt(
    name: 'Gates Foundation',
    badge: 'Gates',
    founded: '2000 in Seattle, seit Januar 2025 unter heutigem Namen',
    influence: 'Gesundheit, Impfungen, Landwirtschaft',
    description:
        'Die Stiftung bezahlt Impfprogramme, Malariaforschung und Saatgut. Millionen Kinder wurden mit ihrem Geld geimpft. Zugleich bestimmt ein privater Geldgeber mit, worum sich die Gesundheitspolitik kümmert. Zeitweise war sie nach den Staaten der größte Geldgeber der Weltgesundheitsorganisation, meist mit festem Zweck.\n\nMelinda French Gates verließ die Stiftung im Juni 2024. Im Mai 2025 kündigte Bill Gates an, fast sein ganzes Vermögen auszugeben und die Stiftung Ende 2045 zu schließen.',
    category: 'finance',
    land: 'USA',
    lat: 47.622,
    lng: -122.349,
    leute: [
      'Bill Gates (Vorsitzender)',
      'Melinda French Gates (bis Juni 2024)',
      'Mark Suzman (Geschäftsführer)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Weltgesundheitsorganisation',
        'Die Stiftung gehört zu den größten Geldgebern der WHO.',
        'seit etwa 2000',
        'Wikipedia: Bill & Melinda Gates Foundation | https://de.wikipedia.org/wiki/Gates_Foundation',
      ),
      KartenVerbindung(
        'Chatham House',
        'Die Stiftung hat einzelne Projekte des Instituts bezahlt.',
        'ohne festes Jahr',
        'Wikipedia: Chatham House | https://de.wikipedia.org/wiki/Chatham_House',
      ),
      KartenVerbindung(
        'Microsoft',
        'Das Geld der Stiftung stammt zum großen Teil aus dem Vermögen, das Bill Gates mit Microsoft verdiente.',
        'seit 2000',
        'Wikipedia: Bill & Melinda Gates Foundation | https://de.wikipedia.org/wiki/Gates_Foundation',
      ),
    ],
    quellen: [
      'Wikipedia: Bill & Melinda Gates Foundation | https://de.wikipedia.org/wiki/Gates_Foundation',
      'Gates Foundation, wen sie fördert | https://www.gatesfoundation.org/about/committed-grants',
    ],
    videos: [
      'yVKEGLgGUcA',
    ],
    alteNamen: [
      'Bill & Melinda Gates Foundation',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/67/Bill_%26_Melinda_Gates_Foundation_NE.jpg/960px-Bill_%26_Melinda_Gates_Foundation_NE.jpg',
  ),
  KartenOrt(
    name: 'Rockefeller Foundation',
    badge: 'Rockefeller',
    founded: '14. Mai 1913, John D. Rockefeller',
    influence: 'Medizin, Landwirtschaft, Politikberatung',
    description:
        'Mit dem Geld aus Standard Oil bekämpfte die Stiftung Hakenwurm und Gelbfieber und baute Hochschulen für Gesundheit auf. Ab den 1940er-Jahren bezahlte sie ertragreiche Getreidesorten, die „Grüne Revolution“.\n\nZur Geschichte gehört auch, dass sie Forscher der Eugenik unterstützte, in den USA und in Deutschland. Bis Mitte der 1930er-Jahre floss Geld an das Kaiser-Wilhelm-Institut für Anthropologie in Berlin, aus dem später Täter der NS-Medizin kamen.\n\n2010 beschrieb ein Bericht der Stiftung mehrere erfundene Zukunftsbilder. Eines hieß „Lock Step“ und handelte von einer Seuche und strengen Regierungen. Seit 2020 lesen viele es als Plan für Corona. Der Text selbst nennt sich ein Gedankenspiel.',
    category: 'finance',
    land: 'USA',
    lat: 40.760,
    lng: -73.978,
    leute: [
      'John D. Rockefeller (Gründer)',
      'Rajiv Shah (Präsident seit 2017)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Council on Foreign Relations',
        'Die Stiftung bezahlte die Kriegs- und Friedensstudien, mit denen der CFR der US-Regierung zuarbeitete.',
        '1939',
        'Wikipedia: Council on Foreign Relations | https://de.wikipedia.org/wiki/Council_on_Foreign_Relations',
      ),
      KartenVerbindung(
        'Chatham House',
        'Auch die Rockefeller-Stiftung förderte einzelne Projekte des Instituts.',
        'ohne festes Jahr',
        'Wikipedia: Chatham House | https://de.wikipedia.org/wiki/Chatham_House',
      ),
      KartenVerbindung(
        'Tavistock Institute',
        'Die Stiftung gab das Startgeld für das Institut.',
        '1946',
        'Wikipedia (englisch): Tavistock Institute | https://en.wikipedia.org/wiki/Tavistock_Institute',
      ),
    ],
    quellen: [
      'Wikipedia: Rockefeller Foundation | https://de.wikipedia.org/wiki/Rockefeller-Stiftung',
      'Wikipedia (englisch): Rockefeller Foundation | https://en.wikipedia.org/wiki/Rockefeller_Foundation',
      'Rockefeller Archive Center | https://rockarch.org/',
    ],
    videos: [
      'bcm2ZXeynB0',
      'Ekpp3OYN_Bc',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f0/John_D._Rockefeller%2C_full-length_portrait%2C_walking_on_street_with_John_D._Rockefeller%2C_Jr._LCCN2005685460.tif/lossy-page1-960px-John_D._Rockefeller%2C_full-length_portrait%2C_walking_on_street_with_John_D._Rockefeller%2C_Jr._LCCN2005685460.tif.jpg',
  ),
  KartenOrt(
    name: 'Open Society Foundations',
    badge: 'OSF',
    founded: 'erste Stiftung 1979, Dach seit 1993, George Soros',
    influence: 'Demokratie und Bürgerrechte',
    description:
        'Der Investor George Soros überlebte als Kind die deutsche Besatzung Ungarns. Mit seinem Vermögen fördert er weltweit Gruppen, die sich für Bürgerrechte, freie Presse und Minderheiten einsetzen. 2017 übertrug er rund 18 Milliarden Dollar an die Stiftungen. Seit 2023 leitet sein Sohn Alexander das Haus.\n\nGegner werfen den Stiftungen vor, sich in die Politik fremder Länder einzumischen. Wer gefördert wird, veröffentlichen sie in einer Datenbank, du kannst also nachsehen. Achte dabei auf den Ton: Erzählungen von Soros als heimlichem Drahtzieher der Welt greifen oft ein altes judenfeindliches Bild auf.',
    category: 'thinktank',
    land: 'USA',
    lat: 40.762,
    lng: -73.965,
    punkte: [
      'Ungarns Regierung verdrängte 2018 das Büro in Budapest, es zog nach Berlin.',
    ],
    leute: [
      'George Soros (Gründer)',
      'Alexander Soros (Vorsitz seit 2023)',
    ],
    verbindungen: [
      KartenVerbindung(
        'London School of Economics',
        'George Soros studierte an der LSE und lernte dort die Gedanken von Karl Popper kennen, nach dessen Buch die Stiftungen heißen.',
        'um 1950',
        'Wikipedia (englisch): Open Society Foundations | https://en.wikipedia.org/wiki/Open_Society_Foundations',
      ),
    ],
    quellen: [
      'Wikipedia: Open Society Foundations | https://de.wikipedia.org/wiki/Open_Society_Foundations',
      'Wikipedia (englisch): Open Society Foundations | https://en.wikipedia.org/wiki/Open_Society_Foundations',
      'Open Society Foundations, wen sie fördern | https://www.opensocietyfoundations.org/grants/past',
    ],
    videos: [
      'ozXzE2oy7sU',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/97/George_Soros%2C_Founder_and_Chairman_of_the_Open_Society_Foundations%2C_visits_the_EC_%283x4_cropped%29.jpg/960px-George_Soros%2C_Founder_and_Chairman_of_the_Open_Society_Foundations%2C_visits_the_EC_%283x4_cropped%29.jpg',
  ),
  KartenOrt(
    name: 'Tavistock Institute',
    badge: 'Tavistock',
    founded: 'September 1947 in London',
    influence: 'Gruppen und Organisationen',
    description:
        'Im Zweiten Weltkrieg halfen Psychiater der Tavistock-Klinik der britischen Armee, Offiziere auszuwählen und Heimkehrer zu betreuen. Danach gründeten sie ein Institut, das Gruppen in Betrieben und Behörden untersucht. Von hier stammt die Einsicht, dass Technik und Zusammenarbeit zusammenpassen müssen. Das Startgeld kam von der Rockefeller-Stiftung.\n\nIn Büchern seit den 1990er-Jahren gilt Tavistock als Zentrale der Massenlenkung, die sogar die Beatles erfunden habe. Dafür hat niemand Unterlagen vorgelegt. Das Archiv des Instituts liegt heute offen in der Wellcome-Bibliothek in London.',
    category: 'thinktank',
    land: 'Großbritannien',
    lat: 51.527,
    lng: -0.131,
    punkte: [
      'Die Tavistock-Klinik ist eine eigene Einrichtung des staatlichen Gesundheitsdienstes.',
    ],
    leute: [
      'John Rawlings Rees (Mitgründer)',
      'Wilfred Bion (Mitgründer)',
      'Eric Trist (Mitgründer)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Rockefeller Foundation',
        'Die Stiftung gab das Startgeld für das Institut.',
        '1946',
        'Wikipedia (englisch): Tavistock Institute | https://en.wikipedia.org/wiki/Tavistock_Institute',
      ),
    ],
    quellen: [
      'Wikipedia (englisch): Tavistock Institute | https://en.wikipedia.org/wiki/Tavistock_Institute',
      'Tavistock Institute, eigene Seite | https://tavinstitute.org/who-we-are',
    ],
    akten: [
      'massenlenkung_tavistock',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a6/The_office_of_the_Tavistock_Institute_of_Human_Relations.jpg/960px-The_office_of_the_Tavistock_Institute_of_Human_Relations.jpg',
  ),
  KartenOrt(
    name: 'Institut für Sozialforschung',
    badge: 'IfS',
    founded: '1923 in Frankfurt, Hermann und Felix Weil',
    influence: 'Kritische Theorie',
    description:
        'Der Kaufmann Hermann Weil und sein Sohn Felix bezahlten das erste Institut in Deutschland, das die Gesellschaft mit den Gedanken von Karl Marx erforschte. Max Horkheimer leitete es ab 1930 und holte Denker wie Theodor W. Adorno und Herbert Marcuse. 1933 schloss die Gestapo das Haus. Die meisten Mitarbeiter waren Juden und flohen. In New York fanden sie an der Columbia-Universität Aufnahme.\n\nSeit 1951 arbeitet das Institut wieder in Frankfurt. Es untersuchte, warum Menschen autoritären Führern folgen und wie Werbung und Unterhaltung das Denken formen. Die Studentenbewegung von 1968 berief sich auf diese Schriften, stritt aber auch heftig mit Adorno.',
    category: 'edu',
    land: 'Deutschland',
    lat: 50.121,
    lng: 8.647,
    leute: [
      'Max Horkheimer (Direktor ab 1930)',
      'Theodor W. Adorno',
      'Herbert Marcuse',
      'Jürgen Habermas (früher Assistent)',
    ],
    verbindungen: [
      KartenVerbindung(
        'London School of Economics',
        'Die Eigentumsrechte an der Bibliothek gingen 1933 auf die LSE über, um sie vor dem Zugriff der Nationalsozialisten zu schützen.',
        '1933',
        'Wikipedia: Institut für Sozialforschung | https://de.wikipedia.org/wiki/Institut_f%C3%BCr_Sozialforschung',
      ),
    ],
    quellen: [
      'Wikipedia: Institut für Sozialforschung | https://de.wikipedia.org/wiki/Institut_f%C3%BCr_Sozialforschung',
      'Institut für Sozialforschung, eigene Seite | https://www.ifs.uni-frankfurt.de/',
    ],
    videos: [
      '7khxVkUDgI8',
    ],
    alteNamen: [
      'Frankfurt School',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Institut_fuer_Sozialforschung_02_%28fcm%29.jpg/960px-Institut_fuer_Sozialforschung_02_%28fcm%29.jpg',
  ),
  KartenOrt(
    name: 'Vatikan',
    badge: 'Heiliger Stuhl',
    founded: 'Staat seit dem Lateranvertrag von 1929',
    influence: 'Kirche, Diplomatie, Finanzen',
    description:
        'Der kleinste Staat der Welt ist 0,44 Quadratkilometer groß. Sein Einfluss reicht weit darüber hinaus: Rund 1,4 Milliarden Katholiken gehören zur Kirche, und der Heilige Stuhl unterhält Beziehungen zu über 180 Staaten. 2014 half er bei der Annäherung zwischen den USA und Kuba.\n\nDie Vatikanbank IOR brachte ihn immer wieder in Verruf. In den 1980er-Jahren war sie in den Zusammenbruch der Banco Ambrosiano verwickelt. 2010 beschlagnahmte die italienische Justiz 23 Millionen Euro, weil Regeln gegen Geldwäsche verletzt waren. Danach ließ Papst Franziskus Tausende Konten schließen und jährlich Berichte veröffentlichen.',
    category: 'religion',
    land: 'Vatikanstadt',
    lat: 41.902,
    lng: 12.453,
    punkte: [
      'Seit dem 8. Mai 2025 ist Leo XIV. Papst, geboren als Robert Francis Prevost in Chicago.',
    ],
    leute: [
      'Leo XIV. (Papst seit Mai 2025)',
      'Franziskus (Papst 2013 bis 2025)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Ökumenischer Rat der Kirchen',
        'Der Vatikan ist nicht Mitglied, entsendet aber seit 1968 Theologen in die Kommission für Glauben und Kirchenverfassung.',
        '1968',
        'Wikipedia: Ökumenischer Rat der Kirchen | https://de.wikipedia.org/wiki/%C3%96kumenischer_Rat_der_Kirchen',
      ),
      KartenVerbindung(
        'Al-Azhar',
        'Großscheich al-Tayyeb und Papst Franziskus unterzeichneten 2019 gemeinsam das Dokument über die Brüderlichkeit.',
        '2019',
        'Wikipedia: Azhar (Ägypten) | https://de.wikipedia.org/wiki/Azhar_(%C3%84gypten)',
      ),
      KartenVerbindung(
        'Vereinte Nationen',
        'Der Heilige Stuhl ist Beobachterstaat. Er darf mitreden, aber nicht abstimmen.',
        'seit 1964',
        'Wikipedia: Heiliger Stuhl | https://de.wikipedia.org/wiki/Heiliger_Stuhl',
      ),
      KartenVerbindung(
        'Souveräner Malteserorden',
        'Der Orden ist selbstständig, seine Ordensleute unterstehen aber dem Papst.',
        'Stand 2026',
        'Wikipedia: Souveräner Malteserorden | https://de.wikipedia.org/wiki/Souver%C3%A4ner_Malteserorden',
      ),
      KartenVerbindung(
        'Opus Dei',
        'Papst Franziskus ordnete die Stellung des Werks in der Kirche neu.',
        '2022',
        'Wikipedia: Opus Dei | https://de.wikipedia.org/wiki/Opus_Dei',
      ),
      KartenVerbindung(
        'Jesuiten',
        'Mit Franziskus stand erstmals ein Jesuit an der Spitze der Kirche.',
        '2013 bis 2025',
        'Wikipedia: Jesuiten | https://de.wikipedia.org/wiki/Jesuiten',
      ),
    ],
    quellen: [
      'Wikipedia: Heiliger Stuhl | https://de.wikipedia.org/wiki/Heiliger_Stuhl',
      'Wikipedia (englisch): Institute for the Works of Religion | https://en.wikipedia.org/wiki/Institute_for_the_Works_of_Religion',
      'Der Heilige Stuhl, eigene Seite auf Deutsch | https://www.vatican.va/content/vatican/de.html',
    ],
    videos: [
      'PTD0wTDiy_o',
    ],
    akten: [
      'akten_schrank_vatikanarchiv',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d6/St_Peter%27s_Square%2C_Vatican_City_-_April_2007.jpg/960px-St_Peter%27s_Square%2C_Vatican_City_-_April_2007.jpg',
  ),
  KartenOrt(
    name: 'EU-Kommission',
    videos: [
      '-NLbbW-WHmU',
    ],
    badge: 'EU',
    founded: '1958, Sitz im Berlaymont-Gebäude in Brüssel',
    influence: 'Vorschläge für Gesetze der EU',
    description:
        'Nur die Kommission darf neue EU-Gesetze vorschlagen. Beschließen müssen sie das Parlament und die Minister der Mitgliedsländer. 27 Kommissare führen rund 32.000 Beschäftigte. Die Regierungen schlagen sie vor, das Parlament stimmt zu. Direkt gewählt werden sie nicht.\n\nUm die Kommission herum arbeiten über 12.000 eingetragene Interessengruppen. Im öffentlichen Register kannst du nachsehen, wer wie viel Geld dafür ausgibt. Im Mai 2025 entschied das Gericht der EU, dass die Kommission den Zugang zu Textnachrichten zwischen Ursula von der Leyen und dem Pfizer-Chef zu Unrecht verweigert hatte.',
    category: 'thinktank',
    land: 'Belgien',
    lat: 50.844,
    lng: 4.382,
    leute: [
      'Walter Hallstein (erster Präsident)',
      'Ursula von der Leyen (Präsidentin seit 2019)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Europol',
        'Europol ist eine Agentur der EU, ihr Haushalt wird mit der Kommission und dem Parlament festgelegt.',
        '2017',
        'Wikipedia: Europol | https://de.wikipedia.org/wiki/Europol',
      ),
      KartenVerbindung(
        'Apple Park',
        'Die Kommission verhängte 2024 eine Strafe von 1,8 Milliarden Euro wegen der Regeln im App Store.',
        '2024',
        'Wikipedia: Apple Park | https://de.wikipedia.org/wiki/Apple_Park',
      ),
      KartenVerbindung(
        'Europäische Zentralbank',
        'Kommission, EZB und IWF überwachten gemeinsam als „Troika“ die Kredite für Griechenland.',
        '2010 bis 2015',
        'Wikipedia (englisch): European troika | https://en.wikipedia.org/wiki/Troika_(European_group)',
      ),
    ],
    quellen: [
      'Wikipedia: Europäische Kommission | https://de.wikipedia.org/wiki/Europ%C3%A4ische_Kommission',
      'Transparenzregister der EU | https://transparency-register.europa.eu/index_de',
    ],
    akten: [
      'akten_schrank_von_der_leyen',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Belgique_-_Bruxelles_-_Schuman_-_Berlaymont_-_01.jpg/960px-Belgique_-_Bruxelles_-_Schuman_-_Berlaymont_-_01.jpg',
  ),
  KartenOrt(
    name: 'NATO-Hauptquartier',
    badge: 'NATO',
    founded: '4. April 1949 in Washington, seit 1967 in Brüssel',
    influence: 'Militärbündnis',
    description:
        '32 Staaten haben versprochen, einen Angriff auf einen von ihnen als Angriff auf alle zu behandeln. Ausgelöst wurde dieser Artikel 5 nur einmal: nach dem 11. September 2001. Beschlossen wird einstimmig.\n\nSeit 1999 kamen viele Länder Osteuropas dazu, zuletzt Finnland 2023 und Schweden 2024. Moskau nennt das einen Bruch von Zusagen aus dem Jahr 1990. Schriftlich gibt es eine solche Zusage nicht, aber Gesprächsnotizen zeigen, dass westliche Politiker mündlich davon sprachen. Im Juni 2025 beschlossen die Mitglieder, ihre Ausgaben bis 2035 auf fünf Prozent der Wirtschaftsleistung zu steigern.',
    category: 'intel',
    land: 'Belgien',
    lat: 50.879,
    lng: 4.420,
    punkte: [
      'Generalsekretär ist seit Oktober 2024 Mark Rutte.',
    ],
    leute: [
      'Mark Rutte (Generalsekretär seit 2024)',
      'Jens Stoltenberg (Generalsekretär 2014 bis 2024)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Münchner Sicherheitskonferenz',
        'Der Generalsekretär der NATO spricht fast jedes Jahr auf der Konferenz.',
        '1963',
        'Wikipedia: Münchner Sicherheitskonferenz | https://de.wikipedia.org/wiki/M%C3%BCnchner_Sicherheitskonferenz',
      ),
      KartenVerbindung(
        'Atlantic Council',
        'Die Denkfabrik wurde gegründet, um in den USA für das Bündnis zu werben.',
        '1961',
        'Wikipedia: Atlantic Council | https://de.wikipedia.org/wiki/Atlantic_Council',
      ),
      KartenVerbindung(
        'Pentagon',
        'Den obersten Befehl über die Truppen der NATO in Europa hat immer ein US-General.',
        'seit 1951',
        'Wikipedia (englisch): Supreme Allied Commander Europe | https://en.wikipedia.org/wiki/Supreme_Allied_Commander_Europe',
      ),
    ],
    quellen: [
      'Wikipedia: NATO | https://de.wikipedia.org/wiki/NATO',
      'NATO, Erklärung von Den Haag 2025 | https://www.nato.int/cps/en/natohq/official_texts_236705.htm',
      'National Security Archive, Gesprächsnotizen von 1990 | https://nsarchive.gwu.edu/briefing-book/russia-programs/2017-12-12/nato-expansion-what-gorbachev-heard-western-leaders-early',
    ],
    videos: [
      'xrGqXrUdqlw',
      '1AweFEmI0cE',
    ],
    alteNamen: [
      'NATO HQ',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f1/New_NATO_HQ.jpg/960px-New_NATO_HQ.jpg',
  ),
  KartenOrt(
    name: 'Vereinte Nationen',
    badge: 'UN',
    founded: '24. Oktober 1945, Sitz in New York',
    influence: 'Frieden, Völkerrecht, Entwicklung',
    description:
        '193 Staaten sitzen an einem Tisch, in der Vollversammlung hat jeder eine Stimme. Verbindlich entscheiden kann aber nur der Sicherheitsrat. Dort haben die USA, Russland, China, Frankreich und Großbritannien ein Veto. Deshalb bleibt der Rat oft stumm, wenn eine dieser Mächte beteiligt ist.\n\nReformiert wurde das bisher nicht, weil die fünf selbst zustimmen müssten. Dazu kommt Geldnot: Weil große Zahler ihre Beiträge spät überweisen, wurden 2025 Tausende Stellen gestrichen.',
    category: 'thinktank',
    land: 'USA',
    lat: 40.749,
    lng: -73.968,
    punkte: [
      'Die zweite Amtszeit von António Guterres endet am 31. Dezember 2026.',
    ],
    leute: [
      'António Guterres (Generalsekretär 2017 bis 2026)',
      'Dag Hammarskjöld (Generalsekretär 1953 bis 1961)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Weltgesundheitsorganisation',
        'Die WHO ist eine Sonderorganisation der Vereinten Nationen.',
        'seit 1948',
        'Wikipedia: Weltgesundheitsorganisation | https://de.wikipedia.org/wiki/Weltgesundheitsorganisation',
      ),
      KartenVerbindung(
        'Internationaler Währungsfonds',
        'Auch der IWF ist eine Sonderorganisation der Vereinten Nationen, entscheidet aber selbstständig.',
        'seit 1947',
        'Wikipedia: Internationaler Währungsfonds | https://de.wikipedia.org/wiki/Internationaler_W%C3%A4hrungsfonds',
      ),
      KartenVerbindung(
        'Souveräner Malteserorden',
        'Der Orden hat einen festen Platz als Beobachter.',
        'seit 1994',
        'Wikipedia: Souveräner Malteserorden | https://de.wikipedia.org/wiki/Souver%C3%A4ner_Malteserorden',
      ),
      KartenVerbindung(
        'Vatikan',
        'Der Heilige Stuhl ist Beobachterstaat. Er darf mitreden, aber nicht abstimmen.',
        'seit 1964',
        'Wikipedia: Heiliger Stuhl | https://de.wikipedia.org/wiki/Heiliger_Stuhl',
      ),
    ],
    quellen: [
      'Wikipedia: Vereinte Nationen | https://de.wikipedia.org/wiki/Vereinte_Nationen',
      'Wikipedia (englisch): 2026 United Nations Secretary-General selection | https://en.wikipedia.org/wiki/2026_United_Nations_Secretary-General_selection',
      'Deutsche Texte der Vereinten Nationen | https://www.un.org/depts/german/',
    ],
    videos: [
      'HspzFX9v8es',
      'nZBpTEyUdyo',
    ],
    alteNamen: [
      'UN HQ NYC',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b6/UN_HQ_NYC.jpg/960px-UN_HQ_NYC.jpg',
  ),
  KartenOrt(
    name: 'Weltgesundheitsorganisation',
    badge: 'WHO',
    founded: '7. April 1948 in Genf',
    influence: 'Gesundheit weltweit',
    description:
        'Die WHO rottete mit ihren Mitgliedern die Pocken aus. Sie empfiehlt, warnt und sammelt Daten, befehlen kann sie nicht. Nur ein kleiner Teil ihres Geldes kommt aus festen Beiträgen. Der große Rest sind freiwillige Zahlungen, meist für einen bestimmten Zweck. Wer zahlt, bestimmt also mit.\n\nIm Januar 2026 traten die USA aus, bis dahin der größte Geldgeber, im Februar folgte Argentinien. Im Mai 2025 hatte die Versammlung das Pandemieabkommen angenommen. Darin steht ausdrücklich, dass die WHO keine Ausgangssperren oder Impfpflichten anordnen darf. In Kraft treten kann es erst, wenn ein Anhang fertig ist und 60 Staaten zugestimmt haben.',
    category: 'thinktank',
    land: 'Schweiz',
    lat: 46.232,
    lng: 6.142,
    leute: [
      'Tedros Adhanom Ghebreyesus (Generaldirektor seit 2017)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Gates Foundation',
        'Die Stiftung gehört zu den größten Geldgebern der WHO.',
        'seit etwa 2000',
        'Wikipedia: Bill & Melinda Gates Foundation | https://de.wikipedia.org/wiki/Gates_Foundation',
      ),
      KartenVerbindung(
        'Vereinte Nationen',
        'Die WHO ist eine Sonderorganisation der Vereinten Nationen.',
        'seit 1948',
        'Wikipedia: Weltgesundheitsorganisation | https://de.wikipedia.org/wiki/Weltgesundheitsorganisation',
      ),
    ],
    quellen: [
      'Wikipedia: Weltgesundheitsorganisation | https://de.wikipedia.org/wiki/Weltgesundheitsorganisation',
      'Wikipedia (englisch): WHO Pandemic Agreement | https://en.wikipedia.org/wiki/WHO_Pandemic_Agreement',
      'WHO, woher das Geld kommt | https://www.who.int/about/funding',
    ],
    videos: [
      'c9LdhHJcfjg',
    ],
    akten: [
      'pharma_schweinegrippe',
    ],
    alteNamen: [
      'WHO Genf',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/88/World_Health_Organization_%40_Pregny-Chamb%C3%A9sy_%2850636746028%29.jpg/960px-World_Health_Organization_%40_Pregny-Chamb%C3%A9sy_%2850636746028%29.jpg',
  ),
  KartenOrt(
    name: 'Harvard Kennedy School',
    badge: 'HKS',
    founded: '1936 in Cambridge bei Boston',
    influence: 'Ausbildung für Politik und Verwaltung',
    description:
        'Hier lernen künftige Minister, Diplomaten und Beamte aus aller Welt. Die Schule gehört zur Universität Harvard und trägt den Namen von John F. Kennedy. Ihr Belfer Center forscht zu Atomwaffen und Geheimdiensten, viele Mitarbeiter pendeln zwischen Campus und Weißem Haus.\n\nDas schafft Nähe, nicht nur zu Regierungen: Auch Öl- und Finanzfirmen geben Geld. 2025 kürzte die US-Regierung der Universität Milliarden und wollte ihr ausländische Studenten verbieten. Ein Bundesgericht erklärte die Kürzungen im September 2025 für rechtswidrig.',
    category: 'edu',
    land: 'USA',
    lat: 42.372,
    lng: -71.121,
    leute: [
      'Graham Allison (prägte die Schule als Dekan)',
      'Ban Ki-moon (Absolvent, später UN-Generalsekretär)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Massachusetts Institute of Technology',
        'MIT und Harvard liegen in Cambridge nur zwei Kilometer auseinander und forschen oft gemeinsam.',
        '1861',
        'Wikipedia: Massachusetts Institute of Technology | https://de.wikipedia.org/wiki/Massachusetts_Institute_of_Technology',
      ),
      KartenVerbindung(
        'Trilaterale Kommission',
        'Graham Allison und Joseph Nye von der Kennedy School gehörten zu den Mitgliedern, Nye leitete die nordamerikanische Gruppe.',
        'ab 2008',
        'Wikipedia (englisch): Trilateral Commission | https://en.wikipedia.org/wiki/Trilateral_Commission',
      ),
    ],
    quellen: [
      'Wikipedia: John F. Kennedy School of Government | https://de.wikipedia.org/wiki/Harvard_Kennedy_School',
      'Harvard Kennedy School, eigene Seite | https://www.hks.harvard.edu/about',
    ],
    videos: [
      'DQTL5XeASQk',
      'VZwLzMLbh9s',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/02/Harvard_Kennedy_School_Littauer_Building.jpg/960px-Harvard_Kennedy_School_Littauer_Building.jpg',
  ),
  KartenOrt(
    name: 'Yale University',
    badge: 'Yale',
    founded: '9. Oktober 1701 in Connecticut',
    influence: 'Amerikanische Oberschicht',
    description:
        'Fünf spätere Präsidenten und 19 Richter des Obersten Gerichtshofs haben in Yale studiert. Auf dem Campus stehen mehrere fensterlose „Gräber“, die Häuser der Studentenbünde: Skull & Bones, Scroll and Key, Wolf’s Head und andere.\n\nIn den ersten Jahren der CIA kamen auffällig viele Mitarbeiter von hier, oft angeworben von Professoren und Rudertrainern. Darüber hat der Historiker Robin Winks ein ganzes Buch geschrieben. Wer heute hineinwill, hat es leichter, wenn schon die Eltern dort waren. Diese Bevorzugung steht in den USA zunehmend in der Kritik.',
    category: 'edu',
    land: 'USA',
    lat: 41.311,
    lng: -72.927,
    verbindungen: [
      KartenVerbindung(
        'CIA-Zentrale',
        'Viele Mitarbeiter der ersten Jahre kamen von der Universität Yale, der bekannteste war James Angleton.',
        'ab 1947',
        'Wikipedia (englisch): James Jesus Angleton | https://en.wikipedia.org/wiki/James_Jesus_Angleton',
      ),
      KartenVerbindung(
        'Skull & Bones',
        'Der Bund nimmt nur Studenten der Universität Yale auf.',
        'seit 1832',
        'Wikipedia: Skull & Bones | https://de.wikipedia.org/wiki/Skull_%26_Bones',
      ),
    ],
    quellen: [
      'Wikipedia: Yale University | https://de.wikipedia.org/wiki/Yale_University',
      'Yale, eigene Geschichte | https://www.yale.edu/about-yale/traditions-history',
    ],
    auch: [
      'materie|Skull and Bones - Yale University',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e7/Harkness_Tower_in_full.jpg/960px-Harkness_Tower_in_full.jpg',
  ),
  KartenOrt(
    name: 'All Souls College in Oxford',
    badge: 'Oxford',
    founded: 'Universität um 1096, All Souls 1438',
    influence: 'Britische Oberschicht',
    description:
        'Oxford ist die älteste Universität im englischen Sprachraum. Die meisten britischen Premierminister haben hier studiert. Das All Souls College ist darin eine Besonderheit: Es hat keine Studenten, nur gewählte Mitglieder. Wer aufgenommen werden will, schreibt eine Prüfung, die als eine der schwersten der Welt gilt. Höchstens zwei schaffen es im Jahr.\n\nIn den 1920er- und 1930er-Jahren trafen sich hier Politiker, Herausgeber der Times und Professoren an den Wochenenden. Der Historiker Carroll Quigley schrieb darüber und sah darin den Kern der britischen Außenpolitik. Andere Historiker halten das für überzeichnet.',
    category: 'edu',
    land: 'Großbritannien',
    lat: 51.7548,
    lng: -1.2544,
    leute: [
      'Lionel Curtis (Mitglied von All Souls)',
      'Lawrence von Arabien (Mitglied ab 1919)',
      'Isaiah Berlin (Philosoph, Mitglied ab 1932)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Chatham House',
        'Lionel Curtis war Mitglied von All Souls und gründete Chatham House mit.',
        '1920',
        'Wikipedia (englisch): Lionel Curtis | https://en.wikipedia.org/wiki/Lionel_Curtis',
      ),
      KartenVerbindung(
        'Eton College',
        'Viele Oxforder Studenten kamen aus Eton, darunter die Premierminister David Cameron und Boris Johnson.',
        'Stand 2026',
        'Wikipedia: Eton College | https://de.wikipedia.org/wiki/Eton_College',
      ),
    ],
    quellen: [
      'Wikipedia: All Souls College | https://de.wikipedia.org/wiki/All_Souls_College',
      'All Souls College, die Prüfung | https://www.asc.ox.ac.uk/examination-fellowships-general-information',
    ],
    videos: [
      'VTQNF8TlklI',
      'vbnlgqSeCSM',
    ],
    alteNamen: [
      'University of Oxford / All Souls',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/UK-2014-Oxford-All_Souls_College_03.jpg/960px-UK-2014-Oxford-All_Souls_College_03.jpg',
  ),
  KartenOrt(
    name: 'London School of Economics',
    badge: 'LSE',
    founded: '1895, Beatrice und Sidney Webb, George Bernard Shaw',
    influence: 'Wirtschaft und Politik',
    description:
        'Die Gründer gehörten zur Fabian Society. Das waren Sozialisten, die keine Revolution wollten, sondern langsame Reformen durch gut ausgebildete Beamte. Ausgerechnet an ihrer Schule lehrte später Friedrich von Hayek, der schärfste Gegner staatlicher Planung.\n\nViele Regierungschefs und Notenbanker haben hier studiert. Mick Jagger brach sein Studium für die Musik ab. John F. Kennedy war 1935 eingeschrieben, musste aber nach kurzer Zeit krank nach Hause. 2011 trat der Direktor zurück, weil die Schule Geld aus der Familie Gaddafi angenommen hatte.',
    category: 'edu',
    land: 'Großbritannien',
    lat: 51.514,
    lng: -0.117,
    leute: [
      'Beatrice Webb (Mitgründerin)',
      'George Bernard Shaw (Mitgründer)',
      'Friedrich August von Hayek (lehrte 1931 bis 1950)',
      'George Soros (Absolvent)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Mont Pelerin Society',
        'Hayek lehrte an der LSE, als er die Gesellschaft gründete.',
        '1947',
        'Wikipedia: Mont Pelerin Society | https://de.wikipedia.org/wiki/Mont_Pelerin_Society',
      ),
      KartenVerbindung(
        'Open Society Foundations',
        'George Soros studierte an der LSE und lernte dort die Gedanken von Karl Popper kennen, nach dessen Buch die Stiftungen heißen.',
        'um 1950',
        'Wikipedia (englisch): Open Society Foundations | https://en.wikipedia.org/wiki/Open_Society_Foundations',
      ),
      KartenVerbindung(
        'Institut für Sozialforschung',
        'Die Eigentumsrechte an der Bibliothek gingen 1933 auf die LSE über, um sie vor dem Zugriff der Nationalsozialisten zu schützen.',
        '1933',
        'Wikipedia: Institut für Sozialforschung | https://de.wikipedia.org/wiki/Institut_f%C3%BCr_Sozialforschung',
      ),
    ],
    quellen: [
      'Wikipedia: London School of Economics and Political Science | https://de.wikipedia.org/wiki/London_School_of_Economics_and_Political_Science',
      'LSE, eigene Geschichte | https://www.lse.ac.uk/about-lse/our-history',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/LSE_main_entrance.jpg/960px-LSE_main_entrance.jpg',
  ),
  KartenOrt(
    name: 'Sciences Po',
    badge: 'Sciences Po',
    founded: '1872 in Paris, Émile Boutmy',
    influence: 'Französische Oberschicht',
    description:
        'Nach der Niederlage von 1871 wollte Émile Boutmy eine neue Führungsschicht ausbilden. Das gelang: Sechs der acht Präsidenten der Fünften Republik waren hier, zuletzt Emmanuel Macron. Wer danach noch die Verwaltungshochschule ENA besuchte, hatte seinen Platz im Staat fast sicher.\n\nMacron schaffte die ENA Ende 2021 ab und ersetzte sie durch eine neue Schule, weil der Kreis zu klein geworden war. Sciences Po nimmt seit 2001 mehr junge Leute aus ärmeren Vororten auf. Ein Missbrauchsskandal um den Politologen Olivier Duhamel kostete 2021 den Direktor das Amt.',
    category: 'edu',
    land: 'Frankreich',
    lat: 48.854,
    lng: 2.328,
    leute: [
      'Émile Boutmy (Gründer)',
      'Emmanuel Macron (Absolvent 2001)',
      'François Hollande (Absolvent)',
      'Jacques Chirac (Absolvent)',
    ],
    quellen: [
      'Wikipedia: Institut d’études politiques de Paris | https://de.wikipedia.org/wiki/Institut_d%E2%80%99%C3%A9tudes_politiques_de_Paris',
      'Sciences Po, eigene Geschichte | https://www.sciencespo.fr/en/about/history/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Entree_scpo.jpg/960px-Entree_scpo.jpg',
  ),
  KartenOrt(
    name: 'Eton College',
    badge: 'Eton',
    founded: '1440, König Heinrich VI.',
    influence: 'Britische Politik',
    description:
        'Der König gründete die Schule einst für 70 arme Jungen. Heute kostet ein Jahr gut 65.000 Pfund, und rund 1300 Jungen tragen dort noch immer den Frack. 20 Premierminister gingen hier zur Schule, zuletzt Boris Johnson. Auch die Prinzen William und Harry waren da.\n\nAus Eton nach Oxford und von dort in die Regierung: Diesen Weg gingen so viele, dass er selbst zum politischen Thema wurde. Die Schule vergibt inzwischen mehr Plätze ohne Gebühren. Der Schriftsteller George Orwell, der ebenfalls hier war, hat das britische Klassendenken später scharf beschrieben.',
    category: 'edu',
    land: 'Großbritannien',
    lat: 51.4845,
    lng: -0.609,
    leute: [
      'David Cameron (Premierminister 2010 bis 2016)',
      'Boris Johnson (Premierminister 2019 bis 2022)',
      'George Orwell (Schriftsteller)',
    ],
    verbindungen: [
      KartenVerbindung(
        'All Souls College in Oxford',
        'Viele Oxforder Studenten kamen aus Eton, darunter die Premierminister David Cameron und Boris Johnson.',
        'Stand 2026',
        'Wikipedia: Eton College | https://de.wikipedia.org/wiki/Eton_College',
      ),
    ],
    quellen: [
      'Wikipedia: Eton College | https://de.wikipedia.org/wiki/Eton_College',
      'Wikipedia (englisch): Eton College | https://en.wikipedia.org/wiki/Eton_College',
      'Eton College, eigene Geschichte | https://www.etoncollege.com/about-us/our-history/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/58/Eton_College.jpg/960px-Eton_College.jpg',
  ),
  KartenOrt(
    name: 'Royal Society',
    videos: [
      'LrfSHJiVrug',
    ],
    badge: 'FRS',
    founded: '28. November 1660 in London',
    influence: 'Wissenschaft',
    description:
        'Zwölf Männer, darunter Christopher Wren und Robert Boyle, beschlossen 1660, sich jede Woche zu treffen und Versuche zu machen. Ihr Motto heißt „Nullius in verba“, frei übersetzt: Glaube niemandem aufs Wort. Ihre Zeitschrift erscheint seit 1665 und ist die älteste wissenschaftliche Zeitschrift, die es noch gibt.\n\nIsaac Newton leitete die Gesellschaft von 1703 bis 1727. Dabei zeigte sich auch die Macht des Amtes: Im Streit mit Leibniz um die Erfindung der Infinitesimalrechnung schrieb Newton den Bericht der Kommission heimlich selbst. Heute berät die Gesellschaft die britische Regierung.',
    category: 'edu',
    land: 'Großbritannien',
    lat: 51.506,
    lng: -0.131,
    leute: [
      'Isaac Newton (Präsident 1703 bis 1727)',
      'Robert Boyle (Mitgründer)',
      'Christopher Wren (Mitgründer)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Vereinigte Großloge von England',
        'John Theophilus Desaguliers war Forscher der Royal Society und einer der ersten Großmeister.',
        '1719',
        'Wikipedia (englisch): John Theophilus Desaguliers | https://en.wikipedia.org/wiki/John_Theophilus_Desaguliers',
      ),
    ],
    quellen: [
      'Wikipedia: Royal Society | https://de.wikipedia.org/wiki/Royal_Society',
      'Royal Society, eigene Geschichte | https://royalsociety.org/about-us/who-we-are/history/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6a/Royal_Society_entrance.jpg/960px-Royal_Society_entrance.jpg',
  ),
  KartenOrt(
    name: 'Reuters',
    badge: 'Reuters',
    founded: '1851 in London, Paul Julius Reuter',
    influence: 'Nachrichten für Zeitungen und Börsen',
    description:
        'Paul Julius Reuter aus Kassel schickte Börsenkurse zuerst mit Brieftauben. Heute liefert die Agentur Meldungen und Bilder in alle Welt. Was sie nicht meldet, steht oft auch nirgends sonst. Eigene Artikel anderer Medien beruhen häufig Wort für Wort auf Agenturtexten.\n\nSeit 2008 gehört Reuters zum Konzern Thomson Reuters in Toronto. Ihr Geld verdient die Firma vor allem mit Datenbanken für Anwälte und Firmen, nicht mit Nachrichten. Ein eigener Verein wacht seit 1984 darüber, dass die Eigentümer nicht in die Berichte hineinreden.',
    category: 'media',
    land: 'Großbritannien',
    lat: 51.5017,
    lng: -0.0178,
    punkte: [
      'Die Familie Thomson hält über ihre Firma Woodbridge die Mehrheit am Konzern.',
    ],
    leute: [
      'Paul Julius Reuter (Gründer)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Agence France-Presse',
        'Reuters, AP und AFP liefern gemeinsam den größten Teil der Auslandsmeldungen in den Zeitungen der Welt.',
        '1944',
        'Wikipedia: Agence France-Presse | https://de.wikipedia.org/wiki/Agence_France-Presse',
      ),
      KartenVerbindung(
        'Associated Press',
        'Die beiden Agenturen und die französische AFP liefern einen großen Teil der Auslandsnachrichten in aller Welt.',
        'Stand 2026',
        'Wikipedia: Associated Press | https://de.wikipedia.org/wiki/Associated_Press',
      ),
    ],
    quellen: [
      'Wikipedia: Thomson Reuters | https://de.wikipedia.org/wiki/Thomson_Reuters',
      'Thomson Reuters, die Treuhänder der Agentur | https://www.thomsonreuters.com/en/about-us/trust-principles',
    ],
    akten: [
      'massenlenkung_presse',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Thomson_Reuters_building%2C_30_South_Colonnade%2C_Canary_Wharf_in_London%2C_June_2013_%281%29.JPG/960px-Thomson_Reuters_building%2C_30_South_Colonnade%2C_Canary_Wharf_in_London%2C_June_2013_%281%29.JPG',
  ),
  KartenOrt(
    name: 'Associated Press',
    badge: 'AP',
    founded: 'Mai 1846 in New York',
    influence: 'Nachrichtenagentur',
    description:
        'Fünf New Yorker Zeitungen legten 1846 zusammen, um Nachrichten aus dem Krieg gegen Mexiko schneller zu bekommen. Daraus wurde eine Genossenschaft, die bis heute ihren Mitgliedern gehört, also Zeitungen und Sendern in den USA. Gewinn ist nicht ihr Ziel.\n\nSeit 1848 zählt die AP bei US-Wahlen die Stimmen und ruft den Sieger aus. Eine amtliche Stelle dafür gibt es am Wahlabend nicht. Im Februar 2025 schloss das Weiße Haus ihre Reporter von Terminen aus, weil die Agentur den Golf von Mexiko weiter so nannte. Darüber stritten beide Seiten vor Gericht.',
    category: 'media',
    land: 'USA',
    lat: 40.7106,
    lng: -74.0155,
    verbindungen: [
      KartenVerbindung(
        'Agence France-Presse',
        'AP, Reuters und AFP gelten als die drei Weltagenturen.',
        '1944',
        'Wikipedia: Agence France-Presse | https://de.wikipedia.org/wiki/Agence_France-Presse',
      ),
      KartenVerbindung(
        'Reuters',
        'Die beiden Agenturen und die französische AFP liefern einen großen Teil der Auslandsnachrichten in aller Welt.',
        'Stand 2026',
        'Wikipedia: Associated Press | https://de.wikipedia.org/wiki/Associated_Press',
      ),
    ],
    quellen: [
      'Wikipedia: Associated Press | https://de.wikipedia.org/wiki/Associated_Press',
      'AP, eigene Seite | https://www.ap.org/about/',
    ],
    imageUrl: 'assets/images/karten/vorhang_associated_press.jpg',
  ),
  KartenOrt(
    name: 'Deutsche Presse-Agentur',
    badge: 'dpa',
    founded: '1949, Sitz in Hamburg',
    influence: 'Nachrichten für fast alle deutschen Medien',
    description:
        'Fast jede deutsche Zeitung und jeder Sender bekommt die Meldungen der dpa. Darum liest du denselben Satz oft an vielen Stellen. Das ist kein Zeichen für Absprachen, es ist derselbe Einkauf. Es hat aber eine Folge: Ein Fehler verbreitet sich überall, und ein Thema, das die dpa auslässt, hat es schwer.\n\nDie Agentur gehört rund 170 Medienhäusern, die zugleich ihre Kunden sind. Kein Verlag darf mehr als 1,5 Prozent halten. Alle Rundfunksender zusammen dürfen höchstens ein Viertel besitzen, damit keiner bestimmt.',
    category: 'media',
    land: 'Deutschland',
    lat: 53.5697,
    lng: 9.9957,
    punkte: [
      'NDR, WDR und ZDF halten je 3,8 Prozent.',
    ],
    verbindungen: [
      KartenVerbindung(
        'ARD',
        'Auch Sender der ARD sind Miteigentümer und Kunden der dpa.',
        'Stand 2026',
        'Wikipedia: Deutsche Presse-Agentur | https://de.wikipedia.org/wiki/Deutsche_Presse-Agentur',
      ),
      KartenVerbindung(
        'ZDF',
        'Das ZDF hält 3,8 Prozent der Anteile.',
        'Stand 2026',
        'Wikipedia: Deutsche Presse-Agentur | https://de.wikipedia.org/wiki/Deutsche_Presse-Agentur',
      ),
    ],
    quellen: [
      'Wikipedia: Deutsche Presse-Agentur | https://de.wikipedia.org/wiki/Deutsche_Presse-Agentur',
      'dpa, eigene Seite | https://www.dpa.com/de/',
    ],
    videos: [
      'iQ6IdY6HrDk',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3f/Mittelweg_38_in_Rotherbaum_Agentur_dpa_%281%29.jpg/960px-Mittelweg_38_in_Rotherbaum_Agentur_dpa_%281%29.jpg',
  ),
  KartenOrt(
    name: 'Axel Springer',
    badge: 'Springer',
    founded: '1946 in Hamburg, Axel und Hinrich Springer',
    influence: 'Bild, Welt, Politico, Business Insider',
    description:
        'Mit „Bild“ gehört dem Haus die auflagenstärkste Tageszeitung Deutschlands. 2021 kaufte es das US-Medium Politico, Ende Juni 2026 schloss es den Kauf der britischen Zeitung „The Daily Telegraph“ für 575 Millionen Pfund ab.\n\nIm Arbeitsvertrag stehen Grundsätze, zu denen sich Mitarbeiter bekennen, darunter ein vereintes Europa, das Existenzrecht Israels, die freie Marktwirtschaft und das Bündnis mit den USA. Das ist ungewöhnlich offen. 2023 veröffentlichte die „Zeit“ Nachrichten von Konzernchef Mathias Döpfner, in denen er vor der Wahl 2021 eine Stärkung der FDP wünschte.',
    category: 'media',
    land: 'Deutschland',
    lat: 52.5078,
    lng: 13.3980,
    punkte: [
      'Seit der Aufspaltung 2025 halten Friede Springer und Mathias Döpfner zusammen 95 Prozent.',
    ],
    leute: [
      'Friede Springer (Haupteigentümerin)',
      'Mathias Döpfner (Haupteigentümer und Chef)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Atlantik-Brücke',
        'Mathias Döpfner, Chef von Axel Springer, wird als Mitglied der Atlantik-Brücke genannt.',
        '2026',
        'Wikipedia: Atlantik-Brücke | https://de.wikipedia.org/wiki/Atlantik-Br%C3%BCcke',
      ),
    ],
    quellen: [
      'Wikipedia: Axel Springer SE | https://de.wikipedia.org/wiki/Axel_Springer_SE',
      'Axel Springer, die Grundsätze | https://www.axelspringer.com/de/werte',
      'KEK, wem welche Medien gehören | https://www.kek-online.de/',
    ],
    videos: [
      '6plAk6eOtkI',
      'tRARE3pNbsk',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c0/Berlin%2C_Kreuzberg%2C_Rudi-Dutschke-Strasse%2C_Axel-Springer-Hochhaus.jpg/960px-Berlin%2C_Kreuzberg%2C_Rudi-Dutschke-Strasse%2C_Axel-Springer-Hochhaus.jpg',
  ),
  KartenOrt(
    name: 'Bertelsmann',
    badge: 'Bertelsmann',
    founded: '1835 in Gütersloh, Carl Bertelsmann',
    influence: 'RTL, Bücher, Dienstleistungen',
    description:
        'Aus einem kleinen Verlag für fromme Bücher wurde Europas größter Medienkonzern mit rund 75.000 Beschäftigten. Dazu gehören RTL, n-tv, der „Stern“ und Penguin Random House, der größte Buchverlag der Welt. In der NS-Zeit verdiente das Haus viel Geld mit Heften für die Wehrmacht. Jahrzehntelang stellte es sich als Opfer dar, bis eine Historikerkommission 2002 das Gegenteil zeigte.\n\nRund 80 Prozent des Kapitals gehören Stiftungen. Die Bertelsmann Stiftung berät zugleich die Politik, etwa bei Schulen, Krankenhäusern und Wahlen. Kritiker fragen, wer diese Stimme gewählt hat.',
    category: 'media',
    land: 'Deutschland',
    lat: 51.9066,
    lng: 8.4181,
    punkte: [
      'Die Familie Mohn behält über eine eigene Gesellschaft die Kontrolle über die Stimmrechte.',
    ],
    leute: [
      'Reinhard Mohn (baute den Konzern nach 1946 auf)',
      'Liz Mohn (Vertreterin der Familie)',
      'Thomas Rabe (langjähriger Vorstandschef)',
    ],
    quellen: [
      'Wikipedia: Bertelsmann | https://de.wikipedia.org/wiki/Bertelsmann',
      'Wikipedia: Bertelsmann Stiftung | https://de.wikipedia.org/wiki/Bertelsmann_Stiftung',
      'Bertelsmann, eigene Seite | https://www.bertelsmann.com/de/unternehmen/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/Bertelsmann_Corporate_Center_G%C3%BCtersloh_2011.jpg/960px-Bertelsmann_Corporate_Center_G%C3%BCtersloh_2011.jpg',
  ),
  KartenOrt(
    name: 'ARD',
    badge: 'ARD',
    founded: 'Juni 1950, Verbund der Landesrundfunkanstalten',
    influence: 'Das Erste, Tagesschau, Radio',
    description:
        'Neun Sender wie WDR, NDR und BR bilden zusammen die ARD. Sie leben vor allem vom Rundfunkbeitrag, den jeder Haushalt zahlt. Zusammen haben sie rund 6,3 Milliarden Euro im Jahr. Der Punkt auf der Karte zeigt das Hauptstadtstudio in Berlin.\n\nÜber die Sender wachen Rundfunkräte mit Vertretern von Kirchen, Gewerkschaften, Verbänden und Parteien. 2014 begrenzte das Bundesverfassungsgericht den Anteil staatsnaher Mitglieder auf ein Drittel. 2022 stürzte RBB-Intendantin Patricia Schlesinger über teure Dienstwagen und Boni. Danach wurden die Regeln für die Aufsicht strenger.',
    category: 'media',
    land: 'Deutschland',
    lat: 52.5185,
    lng: 13.3818,
    verbindungen: [
      KartenVerbindung(
        'Deutsche Presse-Agentur',
        'Auch Sender der ARD sind Miteigentümer und Kunden der dpa.',
        'Stand 2026',
        'Wikipedia: Deutsche Presse-Agentur | https://de.wikipedia.org/wiki/Deutsche_Presse-Agentur',
      ),
      KartenVerbindung(
        'ZDF',
        'Beide Anstalten leben vom selben Rundfunkbeitrag und betreiben gemeinsam Phoenix und Kika.',
        'seit 1997',
        'Wikipedia: ZDF | https://de.wikipedia.org/wiki/ZDF',
      ),
    ],
    quellen: [
      'Wikipedia: ARD | https://de.wikipedia.org/wiki/ARD',
      'ARD, eigene Zahlen | https://www.ard.de/die-ard/',
      'Bundesverfassungsgericht, Urteil vom 25. März 2014 | https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2014/bvg14-026.html',
    ],
    videos: [
      'GapZpufG5Ps',
    ],
    akten: [
      'massenlenkung_presse',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/61/Photograph_ARD_Hauptstadtstudio_Berlin_Germany.jpg/960px-Photograph_ARD_Hauptstadtstudio_Berlin_Germany.jpg',
  ),
  KartenOrt(
    name: 'ZDF',
    badge: 'ZDF',
    founded:
        '1961 durch einen Vertrag der Bundesländer, Sendestart 1. April 1963',
    influence: 'Zweites Deutsches Fernsehen',
    description:
        'Bundeskanzler Konrad Adenauer wollte einen Fernsehsender unter Einfluss der Bundesregierung. Das Bundesverfassungsgericht verbot das 1961. Danach gründeten die Länder das ZDF. Die Regel dahinter gilt noch heute: Rundfunk muss vom Staat unabhängig sein.\n\n2009 verhinderten Politiker im Verwaltungsrat, dass Chefredakteur Nikolaus Brender einen neuen Vertrag bekam. Das Gericht entschied 2014, dass zu viele Politiker in den Gremien saßen. Seither müssen mindestens zwei Drittel der Plätze an andere gehen.',
    category: 'media',
    land: 'Deutschland',
    lat: 49.9890,
    lng: 8.1950,
    punkte: [
      'Finanziert wird das ZDF vom Rundfunkbeitrag und zu einem kleinen Teil durch Werbung.',
    ],
    leute: [
      'Norbert Himmler (Intendant seit 2022)',
    ],
    verbindungen: [
      KartenVerbindung(
        'ARD',
        'Beide Anstalten leben vom selben Rundfunkbeitrag und betreiben gemeinsam Phoenix und Kika.',
        'seit 1997',
        'Wikipedia: ZDF | https://de.wikipedia.org/wiki/ZDF',
      ),
      KartenVerbindung(
        'Deutsche Presse-Agentur',
        'Das ZDF hält 3,8 Prozent der Anteile.',
        'Stand 2026',
        'Wikipedia: Deutsche Presse-Agentur | https://de.wikipedia.org/wiki/Deutsche_Presse-Agentur',
      ),
    ],
    quellen: [
      'Wikipedia: ZDF | https://de.wikipedia.org/wiki/ZDF',
      'ZDF, wer im Fernsehrat sitzt | https://www.zdf.de/zdfunternehmen/zdf-fernsehrat-aufgaben-100.html',
      'Bundesverfassungsgericht, Urteil vom 25. März 2014 | https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2014/bvg14-026.html',
    ],
    videos: [
      'GapZpufG5Ps',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/32/ZDF_auf_dem_Lerchenberg_in_Mainz.jpg/960px-ZDF_auf_dem_Lerchenberg_in_Mainz.jpg',
  ),
  KartenOrt(
    name: 'BBC',
    verbindungen: [
      KartenVerbindung(
        'Al Jazeera',
        'Viele der ersten Mitarbeiter kamen 1996 vom eingestellten arabischen Fernsehen der BBC.',
        '1996',
        'Wikipedia: Al Jazeera | https://de.wikipedia.org/wiki/Al_Jazeera',
      ),
    ],
    badge: 'BBC',
    founded: 'Oktober 1922 in London',
    influence: 'Britischer Rundfunk, Nachrichten in 43 Sprachen',
    description:
        'Die BBC wurde von Radioherstellern gegründet und 1927 in öffentliche Hand überführt. Sie lebt von einer Gebühr pro Haushalt. Ihr Auslandsdienst sendet in 43 Sprachen und wird zum Teil vom britischen Außenministerium bezahlt.\n\nDas Haus steht immer wieder unter Druck von allen Seiten. Im November 2025 traten Generaldirektor Tim Davie und die Nachrichtenchefin zurück, weil eine Dokumentation zwei Stellen einer Rede von Donald Trump so zusammengeschnitten hatte, dass ein falscher Eindruck entstand. 2026 kündigte der Sender den Abbau von bis zu 2000 Stellen an.',
    category: 'media',
    land: 'Großbritannien',
    lat: 51.5186,
    lng: -0.1433,
    leute: [
      'John Reith (erster Generaldirektor)',
      'Tim Davie (Generaldirektor 2020 bis 2026)',
    ],
    quellen: [
      'Wikipedia: BBC | https://de.wikipedia.org/wiki/British_Broadcasting_Corporation',
      'Wikipedia (englisch): BBC | https://en.wikipedia.org/wiki/BBC',
      'BBC, eigene Geschichte | https://www.bbc.com/historyofthebbc',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b2/BBC_Broadcasting_House_%28geograph_4148807%29.jpg/960px-BBC_Broadcasting_House_%28geograph_4148807%29.jpg',
  ),
  KartenOrt(
    name: 'News Corp und Fox',
    badge: 'Murdoch',
    founded: '1979 von Rupert Murdoch, 2013 geteilt',
    influence: 'Wall Street Journal, Times, Sun, Fox News',
    description:
        'Rupert Murdoch erbte 1952 eine Zeitung in Australien und baute daraus ein Reich auf drei Kontinenten. 2013 wurde es geteilt: News Corp hat die Zeitungen und Buchverlage, Fox das Fernsehen. Politiker in Großbritannien, Australien und den USA warben jahrzehntelang um seine Gunst.\n\n2011 musste er das Blatt „News of the World“ schließen, weil Reporter Tausende Telefone abgehört hatten. 2023 zahlte Fox News 787,5 Millionen Dollar an den Hersteller Dominion, weil der Sender falsche Behauptungen über Wahlmaschinen verbreitet hatte. Im September 2025 einigte sich die Familie: Lachlan Murdoch behält die Kontrolle, drei Geschwister bekamen Geld.',
    category: 'media',
    land: 'USA',
    lat: 40.7586,
    lng: -73.9822,
    leute: [
      'Rupert Murdoch (Gründer)',
      'Lachlan Murdoch (Vorsitzender seit 2023)',
    ],
    quellen: [
      'Wikipedia: News Corp | https://de.wikipedia.org/wiki/News_Corporation',
      'Wikipedia (englisch): News Corp | https://en.wikipedia.org/wiki/News_Corp',
      'Wikipedia (englisch): Lachlan Murdoch | https://en.wikipedia.org/wiki/Lachlan_Murdoch',
      'Wikipedia (englisch): Dominion Voting Systems v. Fox News Network | https://en.wikipedia.org/wiki/Dominion_Voting_Systems_v._Fox_News_Network',
      'Wikipedia (englisch): Murdoch family | https://en.wikipedia.org/wiki/Murdoch_family',
    ],
    videos: [
      'H3WmpYDdpaA',
      'R48kweRg0wg',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/66/1211_Avenue_of_the_Americas.jpg/960px-1211_Avenue_of_the_Americas.jpg',
  ),
  KartenOrt(
    name: 'Comcast',
    badge: 'Comcast',
    founded: '28. Juni 1963, Ralph J. Roberts',
    influence: 'Internet, NBC, Universal, Sky',
    description:
        'Comcast verkauft Millionen Haushalten in den USA den Internetanschluss. Zugleich gehören dem Konzern der Sender NBC, die Universal-Filmstudios samt Freizeitparks und in Europa Sky. Wer Leitung und Inhalt besitzt, kann beides zu seinem Vorteil nutzen. Genau darüber streitet man in den USA unter dem Stichwort Netzneutralität.\n\nAnfang 2026 gliederte Comcast seine Kabelsender in die neue Firma Versant aus, darunter CNBC und den früheren Sender MSNBC.',
    category: 'media',
    land: 'USA',
    lat: 39.9547,
    lng: -75.1685,
    punkte: [
      'Brian Roberts, der Sohn des Gründers, besitzt etwa ein Prozent der Aktien, aber ein Drittel der Stimmen. Dieses Drittel kann nicht verwässert werden.',
    ],
    leute: [
      'Brian Roberts (Chef und Großaktionär)',
    ],
    quellen: [
      'Wikipedia: Comcast | https://de.wikipedia.org/wiki/Comcast',
      'Wikipedia (englisch): Comcast | https://en.wikipedia.org/wiki/Comcast',
      'Wikipedia (englisch): Versant | https://en.wikipedia.org/wiki/Versant',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ed/Comcast_Philly.JPG/960px-Comcast_Philly.JPG',
  ),
  KartenOrt(
    name: 'ByteDance',
    badge: 'TikTok',
    founded: '2012 in Peking, Zhang Yiming',
    influence: 'TikTok, Douyin',
    description:
        'TikTok zeigt dir nicht, was deine Freunde teilen, sondern was ein Rechenverfahren für dich aussucht. Das machte die App zum Vorbild für alle anderen. TikTok und die chinesische Schwester Douyin kommen zusammen auf knapp drei Milliarden Nutzer im Monat.\n\nIn der Firma gibt es wie in jedem großen chinesischen Unternehmen eine Gruppe der Kommunistischen Partei. Die USA fürchteten, dass Peking an Daten kommt oder die Auswahl beeinflusst, und erzwangen einen Verkauf. Seit dem 22. Januar 2026 gehört das US-Geschäft zu über 80 Prozent einer Gruppe um Oracle, Silver Lake und den Staatsfonds MGX aus Abu Dhabi.',
    category: 'media',
    land: 'China',
    lat: 39.9670,
    lng: 116.3340,
    punkte: [
      'ByteDance selbst behielt in den USA 19,9 Prozent.',
      'Das Bild zeigt das Büro von TikTok in Culver City bei Los Angeles.',
    ],
    leute: [
      'Zhang Yiming (Gründer, Chef bis 2021)',
      'Liang Rubo (Chef seit 2021)',
    ],
    quellen: [
      'Wikipedia: ByteDance | https://de.wikipedia.org/wiki/ByteDance',
      'Wikipedia (englisch): TikTok | https://en.wikipedia.org/wiki/TikTok',
    ],
    videos: [
      '36cwh1ti_RI',
      'qvC-vvczAHU',
    ],
    akten: [
      'massenlenkung_daten',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0b/TikTok_Headquarters.jpg/960px-TikTok_Headquarters.jpg',
  ),
  KartenOrt(
    name: 'Grand Orient de France',
    badge: 'GODF',
    founded: '1773 in Paris gegründet, Sitz in der Rue Cadet',
    influence: 'Freimaurerei, Laizität, Debatten',
    description:
        'Der Grand Orient de France ist der größte Freimaurerbund Frankreichs mit rund 50.000 Mitgliedern. Anders als die englische Großloge verlangt er seit 1877 keinen Glauben an Gott mehr. Damit trennten sich die Wege der beiden großen Richtungen der Freimaurerei.\n\nIm 19. Jahrhundert setzten sich viele seiner Mitglieder für die Schule ohne Kirche und die Trennung von Staat und Religion ein, die 1905 Gesetz wurde. Daraus entstand die Erzählung von einer geheimen Logenherrschaft. Die Logen sind aber eingetragene Vereine, die Zentrale in der Rue Cadet hat ein öffentliches Museum. Historiker beschreiben den Einfluss als den eines politischen Debattierclubs, nicht als Steuerung des Staates.',
    category: 'secret',
    land: 'Frankreich',
    lat: 48.8748,
    lng: 2.3435,
    jahr: 1773,
    punkte: [
      'Das Museum der Freimaurerei in der Rue Cadet steht allen offen.',
      'Seit 2010 dürfen Logen des Grand Orient auch Frauen aufnehmen.',
    ],
    leute: [
      'Victor Schœlcher (Gegner der Sklaverei, Mitglied)',
      'Léon Gambetta (Politiker, Mitglied)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Vereinigte Großloge von England',
        'Die englische Großloge brach 1877 die Beziehungen ab, weil der Grand Orient den Gottesglauben nicht mehr verlangte.',
        '1877',
        'Wikipedia: Grand Orient de France | https://de.wikipedia.org/wiki/Grand_Orient_de_France',
      ),
    ],
    zeitleiste: [
      '1773: Gründung in Paris',
      '1877: Pflicht zum Gottesglauben gestrichen',
      '2010: Frauen dürfen aufgenommen werden',
    ],
    quellen: [
      'Wikipedia: Grand Orient de France | https://de.wikipedia.org/wiki/Grand_Orient_de_France',
      'Musée de la franc-maçonnerie | https://www.museefm.org/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/05/Grand_Orient_de_France_2.jpg/960px-Grand_Orient_de_France_2.jpg',
  ),
  KartenOrt(
    name: 'Haus des Tempels in Washington',
    badge: 'Schottischer Ritus',
    founded: '1915 fertig, Sitz des Obersten Rates des Schottischen Ritus',
    influence: 'Freimaurerei, Bibliothek, Architektur',
    description:
        'Das Haus des Tempels ist ein Bau nach dem Vorbild des Mausoleums von Halikarnassos, entworfen von John Russell Pope. Hier sitzt der Oberste Rat des Schottischen Ritus für den Süden der USA, eine Gemeinschaft innerhalb der Freimaurerei mit Graden bis zum 33.\n\nDurch Romane wie „Das verlorene Symbol“ gilt das Haus vielen als geheimer Ort. Tatsächlich bietet es kostenlose Führungen an, und seine Bibliothek gehört zu den ältesten öffentlichen Bibliotheken Washingtons. Der 33. Grad ist eine Ehrung für Verdienste, keine Befehlsstufe. Dass Freimaurer von hier aus die Regierung lenken, lässt sich mit keinem Dokument zeigen.',
    category: 'secret',
    land: 'USA',
    lat: 38.9138,
    lng: -77.0359,
    jahr: 1915,
    punkte: [
      'Führungen sind kostenlos und für alle offen.',
      'Im Haus liegt Albert Pike begraben, der den Ritus im 19. Jahrhundert prägte.',
    ],
    leute: [
      'John Russell Pope (Architekt)',
      'Albert Pike (Großkommandeur bis 1891)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Vereinigte Großloge von England',
        'Der Schottische Ritus baut auf den drei Graden auf, die alle regulären Logen in der Tradition der englischen Großloge vergeben.',
        '1801',
        'Wikipedia: House of the Temple | https://en.wikipedia.org/wiki/House_of_the_Temple',
      ),
    ],
    zeitleiste: [
      '1911: Baubeginn',
      '1915: Einweihung',
      '2009: Roman von Dan Brown macht das Haus bekannt',
    ],
    quellen: [
      'Wikipedia: House of the Temple | https://en.wikipedia.org/wiki/House_of_the_Temple',
      'Scottish Rite NMJ, Erklärung der Grade | https://scottishrite.org/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d0/House_of_the_Temple.JPG/960px-House_of_the_Temple.JPG',
  ),
  KartenOrt(
    name: 'Deutsche Bundesbank',
    badge: 'Bundesbank',
    founded: '1957 gegründet, Sitz in Frankfurt am Main',
    influence: 'Geld, Bankenaufsicht, Goldreserven',
    description:
        'Bis 1999 bestimmte die Bundesbank allein, wie viel die D-Mark kostet. Heute ist sie Teil des Eurosystems: Ihr Präsident stimmt im Rat der Europäischen Zentralbank mit. Sie prüft Banken, bringt Bargeld in Umlauf und verwaltet die zweitgrößten Goldreserven der Welt.\n\nUm das Gold gab es lange Streit. Ein Teil lag in New York, London und Paris. Viele vermuteten, es sei längst verliehen oder verschwunden. Zwischen 2013 und 2017 holte die Bundesbank 674 Tonnen nach Frankfurt und veröffentlichte eine Liste aller Barren.',
    category: 'finance',
    land: 'Deutschland',
    lat: 50.1339,
    lng: 8.6597,
    jahr: 1957,
    punkte: [
      'Rund 3.350 Tonnen Gold gehören der Bundesbank.',
      'Etwa die Hälfte davon liegt seit 2017 in Frankfurt.',
    ],
    leute: [
      'Joachim Nagel (Präsident seit 2022)',
      'Karl Otto Pöhl (Präsident 1980 bis 1991)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Europäische Zentralbank',
        'Der Präsident der Bundesbank sitzt im Rat der EZB und stimmt über die Zinsen mit ab.',
        '1999',
        'Wikipedia: Deutsche Bundesbank | https://de.wikipedia.org/wiki/Deutsche_Bundesbank',
      ),
    ],
    zeitleiste: [
      '1957: Gründung',
      '1999: Der Euro kommt, die Bundesbank geht ins Eurosystem',
      '2017: Verlagerung des Goldes abgeschlossen',
    ],
    quellen: [
      'Wikipedia: Deutsche Bundesbank | https://de.wikipedia.org/wiki/Deutsche_Bundesbank',
      'Bundesbank: Die Goldreserven | https://www.bundesbank.de/de/aufgaben/themen/entwicklung-der-goldbestaende-645380',
    ],
    videos: ['YVhFJmIjLPM'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/19/Deutsche_Bundesbank_03.jpg/960px-Deutsche_Bundesbank_03.jpg',
  ),
  KartenOrt(
    name: 'Schweizerische Nationalbank',
    videos: [
      'LkenNgjV8wA',
    ],
    badge: 'SNB',
    founded: '1907 eröffnet, Sitze in Bern und Zürich',
    influence: 'Franken, Devisen, Aktien',
    description:
        'Die Nationalbank sorgt dafür, dass der Franken stabil bleibt. Weil viele Anleger in Krisen Franken kaufen, druckte sie über Jahre Geld und tauschte es in Euro und Dollar. So wurde sie zu einem der größten Aktienbesitzer der Welt, auch an Apple oder Microsoft.\n\nUngewöhnlich ist, dass die Nationalbank an der Börse gehandelt wird. Die Mehrheit der Aktien gehört aber den Kantonen und Kantonalbanken, private Aktionäre haben kaum Stimmrecht. Im Januar 2015 gab sie überraschend den festen Mindestkurs zum Euro auf. Der Franken stieg an einem Tag um rund 20 Prozent.',
    category: 'finance',
    land: 'Schweiz',
    lat: 46.9471,
    lng: 7.4449,
    jahr: 1907,
    punkte: [
      'Die Bilanz lag zeitweise über dem Wert der gesamten Schweizer Wirtschaftsleistung eines Jahres.',
      'Private Aktionäre dürfen höchstens 100 Stimmen abgeben, egal wie viele Aktien sie haben.',
    ],
    leute: [
      'Thomas Jordan (Präsident 2012 bis 2024)',
      'Martin Schlegel (Präsident seit Oktober 2024)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Bank für Internationalen Zahlungsausgleich',
        'Die Nationalbank gehört zu den Gründern der BIZ in Basel und sitzt in ihrem Verwaltungsrat.',
        '1930',
        'Wikipedia: Schweizerische Nationalbank | https://de.wikipedia.org/wiki/Schweizerische_Nationalbank',
      ),
    ],
    zeitleiste: [
      '1907: Eröffnung',
      '2011: Mindestkurs zum Euro',
      '2015: Mindestkurs aufgehoben',
    ],
    quellen: [
      'Wikipedia: Schweizerische Nationalbank | https://de.wikipedia.org/wiki/Schweizerische_Nationalbank',
      'Schweizerische Nationalbank, eigene Seite | https://www.snb.ch/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/96/Schweizerische_Nationalbank_Swiss_National_Bank_in_Bern_by_Robbie_Conceptuel.png/960px-Schweizerische_Nationalbank_Swiss_National_Bank_in_Bern_by_Robbie_Conceptuel.png',
  ),
  KartenOrt(
    name: 'Chinesische Volksbank',
    badge: 'PBoC',
    founded: '1948 gegründet, Sitz in Peking',
    influence: 'Renminbi, digitales Geld, Kredit',
    description:
        'Die Volksbank ist die Zentralbank Chinas. Anders als die EZB oder die amerikanische Notenbank ist sie nicht unabhängig: Sie untersteht dem Staatsrat, also der Regierung. Entscheidungen über Zinsen und Kredit folgen den Plänen der Kommunistischen Partei.\n\nSeit 2020 testet sie den digitalen Yuan, eines der ersten Zentralbankgelder für das Handy. Fachleute sehen darin eine Chance für schnelles Bezahlen, aber auch ein Werkzeug, mit dem der Staat jede Zahlung sehen kann. China verwaltet über die Volksbank die größten Devisenreserven der Welt.',
    category: 'finance',
    land: 'China',
    lat: 39.9067,
    lng: 116.3539,
    jahr: 1948,
    punkte: [
      'Die Devisenreserven Chinas liegen bei rund 3.000 Milliarden Dollar.',
      'Der digitale Yuan heißt offiziell e-CNY.',
    ],
    leute: [
      'Pan Gongsheng (Gouverneur seit 2023)',
      'Zhou Xiaochuan (Gouverneur 2002 bis 2018)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Internationaler Währungsfonds',
        'Seit 2016 gehört der Renminbi zum Währungskorb der Sonderziehungsrechte des IWF.',
        '2016',
        'Wikipedia: Chinesische Volksbank | https://de.wikipedia.org/wiki/Chinesische_Volksbank',
      ),
    ],
    zeitleiste: [
      '1948: Gründung',
      '1983: Wird zur reinen Zentralbank',
      '2020: Erste Tests des digitalen Yuan',
    ],
    quellen: [
      'Wikipedia: Chinesische Volksbank | https://de.wikipedia.org/wiki/Chinesische_Volksbank',
      'People’s Bank of China, englische Seite | https://www.pbc.gov.cn/en/3688006/index.html',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/42/People%27s_Bank_of_China_Headquarter%2C_Beijing.jpg/960px-People%27s_Bank_of_China_Headquarter%2C_Beijing.jpg',
  ),
  KartenOrt(
    name: 'JPMorgan Chase',
    badge: 'JPMorgan',
    founded:
        '2000 aus J.P. Morgan und Chase Manhattan entstanden, Sitz in New York',
    influence: 'Banken, Anleihen, Krisenrettung',
    description:
        'JPMorgan Chase ist die größte Bank der USA. Ihre Wurzeln reichen zu John Pierpont Morgan, der 1907 eine Bankenpanik stoppte, indem er die Chefs der großen Banken in seiner Bibliothek festhielt, bis sie Geld zusagten. Aus diesem Schock entstand 1913 die amerikanische Notenbank.\n\nIn der Finanzkrise 2008 übernahm JPMorgan Bear Stearns und Washington Mutual, mit Hilfe des Staates. Seit 2023 gehört ihr auch die zusammengebrochene First Republic Bank. Die Bank zahlte in den letzten zwanzig Jahren Milliarden an Strafen, unter anderem für Geschäfte mit Hypotheken und für die Beziehungen zu Jeffrey Epstein.',
    category: 'finance',
    land: 'USA',
    lat: 40.7558,
    lng: -73.9754,
    jahr: 2000,
    punkte: [
      '2023 zahlte die Bank 290 Millionen Dollar an Opfer von Jeffrey Epstein.',
      'Seit 2025 hat die Bank ihren Sitz im neuen Turm 270 Park Avenue.',
    ],
    leute: [
      'Jamie Dimon (Chef seit 2005)',
      'John Pierpont Morgan (Gründer der Vorläuferbank)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Federal Reserve System',
        'Die Bankenpanik von 1907, die J.P. Morgan stoppte, war der Anlass für die Gründung der Notenbank 1913.',
        '1913',
        'Wikipedia: JPMorgan Chase | https://de.wikipedia.org/wiki/JPMorgan_Chase',
      ),
    ],
    zeitleiste: [
      '1907: Morgan beendet die Bankenpanik',
      '2000: Fusion zu JPMorgan Chase',
      '2008: Übernahme von Bear Stearns',
      '2023: Vergleich mit Opfern Epsteins',
    ],
    quellen: [
      'Wikipedia: JPMorgan Chase | https://de.wikipedia.org/wiki/JPMorgan_Chase',
      'Reuters: JPMorgan settles with Epstein victims | https://www.reuters.com/legal/jpmorgan-reaches-settlement-with-epstein-victims-2023-06-12/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/30/25_Bank_Street_2012.JPG/960px-25_Bank_Street_2012.JPG',
  ),
  KartenOrt(
    name: 'State Street',
    badge: 'State Street',
    founded: '1792 als Union Bank in Boston gegründet',
    influence: 'Fonds, Verwahrung, Stimmrechte',
    description:
        'State Street ist nach BlackRock und Vanguard der dritte der großen Fondsanbieter, die gemeinsam in fast jedem großen Unternehmen der USA größter Aktionär sind. Dazu verwahrt die Bank Wertpapiere von mehr als 40.000 Milliarden Dollar für andere.\n\nForscher der Universität Amsterdam zeigten 2017, dass diese drei zusammen in neun von zehn Firmen des S&P-500 die größten Anteile halten. Die Anbieter sagen, das Geld gehöre ihren Kunden. Kritiker fragen, wer bei Hauptversammlungen über so viele Stimmen entscheidet.',
    category: 'finance',
    land: 'USA',
    lat: 42.3525,
    lng: -71.0581,
    jahr: 1792,
    punkte: [
      'Der Fonds SPY von State Street war 1993 der erste börsengehandelte Indexfonds der USA.',
      'Die Statue „Fearless Girl“ an der Wall Street wurde 2017 von State Street aufgestellt.',
    ],
    leute: [
      'Ron O’Hanley (Chef seit 2019)',
    ],
    verbindungen: [
      KartenVerbindung(
        'BlackRock',
        'BlackRock, Vanguard und State Street halten zusammen in neun von zehn großen US-Firmen die größten Anteile.',
        '2017',
        'Wikipedia: State Street Corporation | https://en.wikipedia.org/wiki/State_Street_Corporation',
      ),
      KartenVerbindung(
        'Vanguard',
        'Vanguard, BlackRock und State Street werden in der Forschung als die drei großen Fondsanbieter zusammen untersucht.',
        '2017',
        'Wikipedia: State Street Corporation | https://en.wikipedia.org/wiki/State_Street_Corporation',
      ),
    ],
    zeitleiste: [
      '1792: Gründung in Boston',
      '1993: Erster Indexfonds SPY',
      '2017: Studie zu den drei großen Fondsanbietern',
    ],
    quellen: [
      'Wikipedia: State Street Corporation | https://en.wikipedia.org/wiki/State_Street_Corporation',
      'Fichtner, Heemskerk, Garcia-Bernardo: Hidden power of the Big Three | https://doi.org/10.1017/bap.2017.6',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/State_Street_Bank_-_One_Congress%2C_Boston%2C_MA.jpg/960px-State_Street_Bank_-_One_Congress%2C_Boston%2C_MA.jpg',
  ),
  KartenOrt(
    name: 'Interpol',
    badge: 'Interpol',
    founded: '1923 in Wien gegründet, seit 1989 Sitz in Lyon',
    influence: 'Polizei, Fahndung, Datenbanken',
    description:
        'Interpol ist keine Polizei mit eigenen Ermittlern. Sie verbindet die Polizeien von 196 Ländern und betreibt Datenbanken, etwa zu gestohlenen Pässen, Fingerabdrücken und gesuchten Personen. Bekannt ist die „Rote Ausschreibung“, mit der ein Land weltweit um die Festnahme eines Gesuchten bittet.\n\nGenau das wird kritisiert. Staaten wie Russland, China oder die Türkei nutzten Ausschreibungen, um Oppositionelle im Ausland verfolgen zu lassen. Interpol hat deshalb eine eigene Prüfstelle eingerichtet. Ihr Statut verbietet Fälle mit politischem, militärischem oder religiösem Hintergrund.',
    category: 'intel',
    land: 'Frankreich',
    lat: 45.7828,
    lng: 4.8484,
    jahr: 1923,
    punkte: [
      'Während der Nazizeit kontrollierte die SS die Organisation, der Sitz lag in Berlin.',
      'Ein früherer Präsident aus China, Meng Hongwei, wurde 2018 in seiner Heimat festgenommen.',
    ],
    leute: [
      'Valdecy Urquiza (Generalsekretär seit 2024)',
      'Meng Hongwei (Präsident bis 2018)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Europol',
        'Interpol und Europol tauschen seit 2001 auf Grund eines Abkommens Daten aus.',
        '2001',
        'Wikipedia: Interpol | https://de.wikipedia.org/wiki/Interpol',
      ),
    ],
    zeitleiste: [
      '1923: Gründung in Wien',
      '1938: Unter Kontrolle der SS',
      '1956: Neugründung als Interpol',
      '1989: Umzug nach Lyon',
    ],
    quellen: [
      'Wikipedia: Interpol | https://de.wikipedia.org/wiki/Interpol',
      'Interpol: Red Notices | https://www.interpol.int/How-we-work/Notices/Red-Notices',
    ],
    videos: ['mX4NC24bn8g'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/23/ICPO-Interpol_Lione.JPG/960px-ICPO-Interpol_Lione.JPG',
  ),
  KartenOrt(
    name: 'Europol',
    badge: 'Europol',
    founded: '1999 eröffnet, Sitz in Den Haag',
    influence: 'Polizei der EU, Daten, Cyberkriminalität',
    description:
        'Europol hilft den Polizeien der EU-Länder bei schweren Fällen, die über Grenzen gehen: Drogenhandel, Menschenhandel, Terror und Betrug im Netz. Festnahmen machen die Länder selbst. Europol sammelt Daten, wertet sie aus und bringt Ermittler zusammen.\n\n2022 stellte der Europäische Datenschutzbeauftragte fest, dass Europol jahrelang riesige Datenmengen auch über Unbeteiligte gespeichert hatte. Statt die Daten zu löschen, änderte die EU das Gesetz und erlaubte die Speicherung nachträglich. Datenschützer kritisieren das bis heute.',
    category: 'intel',
    land: 'Niederlande',
    lat: 52.0925,
    lng: 4.2811,
    jahr: 1999,
    punkte: [
      'Rund 1.700 Menschen arbeiten in Den Haag.',
      'Europol koordinierte 2021 das Knacken des Kryptohandys EncroChat mit.',
    ],
    leute: [
      'Catherine De Bolle (Direktorin seit 2018)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Interpol',
        'Europol und Interpol tauschen seit 2001 Daten aus und arbeiten in Fällen zusammen.',
        '2001',
        'Wikipedia: Europol | https://de.wikipedia.org/wiki/Europol',
      ),
      KartenVerbindung(
        'EU-Kommission',
        'Europol ist eine Agentur der EU, ihr Haushalt wird mit der Kommission und dem Parlament festgelegt.',
        '2017',
        'Wikipedia: Europol | https://de.wikipedia.org/wiki/Europol',
      ),
    ],
    zeitleiste: [
      '1999: Beginn der Arbeit',
      '2017: Europol wird Agentur der EU',
      '2022: Anordnung zum Löschen von Daten',
    ],
    quellen: [
      'Wikipedia: Europol | https://de.wikipedia.org/wiki/Europol',
      'Europäischer Datenschutzbeauftragter zu Europol 2022 | https://www.edps.europa.eu/press-publications/press-news/press-releases/2022/edps-orders-europol-erase-data-concerning_en',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0b/Europol_building%2C_The_Hague%2C_the_Netherlands_-_931.jpg/960px-Europol_building%2C_The_Hague%2C_the_Netherlands_-_931.jpg',
  ),
  KartenOrt(
    name: 'DGSE',
    badge: 'DGSE',
    founded: '1982 gegründet, Sitz am Boulevard Mortier in Paris',
    influence: 'Auslandsgeheimdienst Frankreichs',
    description:
        'Die DGSE ist der Auslandsgeheimdienst Frankreichs. Wegen des Schwimmbads, das früher neben ihrem Sitz lag, nennen Pariser ihn „la piscine“. Sie spioniert im Ausland, wehrt Angriffe im Netz ab und führt verdeckte Einsätze durch.\n\nAm bekanntesten wurde ein Anschlag: 1985 versenkten Taucher der DGSE im Hafen von Auckland das Schiff „Rainbow Warrior“ von Greenpeace, das gegen Atomtests protestieren wollte. Ein Fotograf starb. Frankreich leugnete zuerst und gab die Tat dann zu. Der Verteidigungsminister trat zurück.',
    category: 'intel',
    land: 'Frankreich',
    lat: 48.8745,
    lng: 2.4071,
    jahr: 1982,
    punkte: [
      'Rund 7.000 Menschen arbeiten für die DGSE.',
      'Nach dem Anschlag 1985 zahlte Frankreich Neuseeland eine Entschädigung.',
    ],
    leute: [
      'Nicolas Lerner (Direktor seit 2024)',
      'Fernando Pereira (Fotograf, starb 1985)',
    ],
    verbindungen: [
      KartenVerbindung(
        'MI6',
        'MI6 und DGSE arbeiten als Auslandsdienste zweier Atommächte im Rahmen der NATO zusammen.',
        '2010',
        'Wikipedia: Direction générale de la Sécurité extérieure | https://fr.wikipedia.org/wiki/Direction_g%C3%A9n%C3%A9rale_de_la_S%C3%A9curit%C3%A9_ext%C3%A9rieure',
      ),
    ],
    zeitleiste: [
      '1982: Gründung',
      '1985: Anschlag auf die Rainbow Warrior',
      '1985: Rücktritt des Verteidigungsministers',
    ],
    quellen: [
      'Wikipedia: Direction générale de la Sécurité extérieure | https://fr.wikipedia.org/wiki/Direction_g%C3%A9n%C3%A9rale_de_la_S%C3%A9curit%C3%A9_ext%C3%A9rieure',
      'Wikipedia: Versenkung der Rainbow Warrior | https://de.wikipedia.org/wiki/Versenkung_der_Rainbow_Warrior',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Caserne_Mortier_Paris_1900.jpg/960px-Caserne_Mortier_Paris_1900.jpg',
  ),
  KartenOrt(
    name: 'Bundesamt für Verfassungsschutz',
    badge: 'BfV',
    founded: '1950 gegründet, Sitz in Köln',
    influence: 'Inlandsgeheimdienst, Extremismus, Spionageabwehr',
    description:
        'Der Verfassungsschutz beobachtet Gruppen, die die Demokratie abschaffen wollen, und wehrt Spionage fremder Staaten ab. Festnehmen darf er niemanden. Er sammelt Wissen, auch mit V-Leuten, und berichtet jedes Jahr öffentlich, welche Gruppen er beobachtet.\n\nSchwer wog der Fall NSU: Eine rechte Terrorgruppe ermordete zwischen 2000 und 2007 zehn Menschen, obwohl Verfassungsschützer Informanten in ihrem Umfeld hatten. Kurz nach dem Auffliegen 2011 ließ ein Referatsleiter Akten vernichten. Der Präsident trat 2012 zurück, mehrere Untersuchungsausschüsse folgten.',
    category: 'intel',
    land: 'Deutschland',
    lat: 51.0194,
    lng: 6.8914,
    jahr: 1950,
    punkte: [
      'Der jährliche Verfassungsschutzbericht ist frei im Netz lesbar.',
      'Kontrolliert wird das Amt vom Parlamentarischen Kontrollgremium des Bundestags.',
    ],
    leute: [
      'Heinz Fromm (Präsident bis 2012)',
      'Hans-Georg Maaßen (Präsident 2012 bis 2018)',
    ],
    verbindungen: [
      KartenVerbindung(
        'BND',
        'Der Verfassungsschutz arbeitet im Inland, der BND im Ausland. Beide tauschen Erkenntnisse im Gemeinsamen Terrorismusabwehrzentrum aus.',
        '2004',
        'Wikipedia: Bundesamt für Verfassungsschutz | https://de.wikipedia.org/wiki/Bundesamt_f%C3%BCr_Verfassungsschutz',
      ),
    ],
    zeitleiste: [
      '1950: Gründung',
      '2011: Der NSU fliegt auf, Akten werden vernichtet',
      '2012: Rücktritt des Präsidenten',
    ],
    quellen: [
      'Wikipedia: Bundesamt für Verfassungsschutz | https://de.wikipedia.org/wiki/Bundesamt_f%C3%BCr_Verfassungsschutz',
      'Verfassungsschutz, eigene Seite | https://www.verfassungsschutz.de/',
      'Wikipedia: Nationalsozialistischer Untergrund | https://de.wikipedia.org/wiki/Nationalsozialistischer_Untergrund',
    ],
    videos: ['mq6PYubNbG0'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/56/Bundesamt_fuer_Verfassungsschutz.jpg/960px-Bundesamt_fuer_Verfassungsschutz.jpg',
  ),
  KartenOrt(
    name: 'Amazon',
    badge: 'Amazon',
    founded: '1994 von Jeff Bezos gegründet, Sitz in Seattle',
    influence: 'Handel, Cloud, Daten',
    description:
        'Amazon begann als Buchhandel in einer Garage. Heute verkauft es fast alles und betreibt mit Amazon Web Services die größte Cloud der Welt. Ein großer Teil des Internets läuft auf ihren Rechnern, auch Dienste von Behörden und Geheimdiensten.\n\n2013 erhielt Amazon einen Auftrag der CIA über 600 Millionen Dollar für eine eigene Cloud. Die EU verhängte Strafen wegen Steuern und wegen der Art, wie Amazon Daten der Händler auf seiner Seite nutzt. Gewerkschaften kritisieren die Arbeitsbedingungen in den Lagern.',
    category: 'tech',
    land: 'USA',
    lat: 47.6227,
    lng: -122.3362,
    jahr: 1994,
    punkte: [
      'Amazon Web Services erzielt den größten Teil des Gewinns.',
      'Seit 2013 gehört Jeff Bezos auch die Zeitung „Washington Post“.',
    ],
    leute: [
      'Jeff Bezos (Gründer)',
      'Andy Jassy (Chef seit 2021)',
    ],
    verbindungen: [
      KartenVerbindung(
        'CIA-Zentrale',
        'Die CIA ließ ab 2013 eine eigene Cloud von Amazon Web Services bauen.',
        '2013',
        'Wikipedia: Amazon | https://de.wikipedia.org/wiki/Amazon',
      ),
    ],
    zeitleiste: [
      '1994: Gründung',
      '2006: Start von Amazon Web Services',
      '2013: Cloud-Auftrag der CIA',
    ],
    quellen: [
      'Wikipedia: Amazon | https://de.wikipedia.org/wiki/Amazon',
      'The Atlantic: The Details About the CIA’s Deal With Amazon | https://www.theatlantic.com/technology/archive/2014/07/the-details-about-the-cias-deal-with-amazon/374632/',
    ],
    videos: ['JzvSQZKFHOc'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b4/Amazon_spheres_W.jpg/960px-Amazon_spheres_W.jpg',
  ),
  KartenOrt(
    name: 'Apple Park',
    badge: 'Apple',
    founded: '2017 eröffnet, Sitz von Apple in Cupertino',
    influence: 'Handys, Software, Datenschutz',
    description:
        'Der runde Bau in Cupertino ist der Sitz von Apple, eines der wertvollsten Unternehmen der Welt. Über das iPhone und den App Store entscheidet Apple, welche Programme Milliarden Menschen nutzen können und welchen Anteil die Entwickler abgeben müssen.\n\n2016 weigerte sich Apple, dem FBI eine Hintertür in das iPhone eines Attentäters zu bauen. Das FBI ließ das Handy dann von einer Firma knacken. Gleichzeitig zeigte sich, dass Apple in China Daten seiner Kunden auf Rechnern eines staatlichen Partners speichert. Die EU zwang Apple 2024, andere App-Läden zuzulassen.',
    category: 'tech',
    land: 'USA',
    lat: 37.3356,
    lng: -122.0092,
    jahr: 2017,
    punkte: [
      'Der Ring ist rund 1,6 Kilometer lang.',
      'Die EU-Kommission verhängte 2024 eine Strafe von 1,8 Milliarden Euro wegen Musikstreamings.',
    ],
    leute: [
      'Tim Cook (Chef seit 2011)',
      'Steve Jobs (Mitgründer, plante den Bau)',
    ],
    verbindungen: [
      KartenVerbindung(
        'EU-Kommission',
        'Die Kommission verhängte 2024 eine Strafe von 1,8 Milliarden Euro wegen der Regeln im App Store.',
        '2024',
        'Wikipedia: Apple Park | https://de.wikipedia.org/wiki/Apple_Park',
      ),
    ],
    zeitleiste: [
      '1976: Gründung von Apple',
      '2016: Streit mit dem FBI',
      '2017: Einzug in den Apple Park',
    ],
    quellen: [
      'Wikipedia: Apple Park | https://de.wikipedia.org/wiki/Apple_Park',
      'EU-Kommission: Strafe gegen Apple 2024 | https://ec.europa.eu/commission/presscorner/detail/de/ip_24_1161',
    ],
    videos: ['2TeaEFEIYHY'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/eb/Apple_park_cupertino_2019.jpg/960px-Apple_park_cupertino_2019.jpg',
  ),
  KartenOrt(
    name: 'Palantir',
    badge: 'Palantir',
    founded:
        '2003 von Peter Thiel, Alex Karp und anderen gegründet, Sitz in Denver',
    influence: 'Datenauswertung für Polizei, Militär, Geheimdienste',
    description:
        'Palantir baut Programme, die riesige Datenmengen verknüpfen und durchsuchbar machen. Das erste Geld kam von In-Q-Tel, der Risikokapitalfirma der CIA. Kunden sind Armeen, Geheimdienste, Polizeien und große Konzerne.\n\nIn Deutschland nutzen Hessen, Nordrhein-Westfalen und Bayern Palantir für die Polizei. 2023 entschied das Bundesverfassungsgericht, dass die Regeln in Hessen und Hamburg zu weit gingen, weil auch Unbeteiligte erfasst werden. Die Länder mussten ihre Gesetze ändern.',
    category: 'tech',
    land: 'USA',
    lat: 39.7505,
    lng: -104.9997,
    jahr: 2003,
    punkte: [
      'Der Name kommt von den sehenden Steinen aus „Der Herr der Ringe“.',
      'Palantir lieferte der Ukraine Software für die Zielauswahl.',
    ],
    leute: [
      'Peter Thiel (Mitgründer)',
      'Alex Karp (Chef)',
    ],
    verbindungen: [
      KartenVerbindung(
        'CIA-Zentrale',
        'In-Q-Tel, die Kapitalfirma der CIA, gehörte zu den ersten Geldgebern von Palantir.',
        '2005',
        'Wikipedia: Palantir Technologies | https://de.wikipedia.org/wiki/Palantir_Technologies',
      ),
    ],
    zeitleiste: [
      '2003: Gründung',
      '2005: Geld von In-Q-Tel',
      '2023: Urteil des Bundesverfassungsgerichts',
    ],
    quellen: [
      'Wikipedia: Palantir Technologies | https://de.wikipedia.org/wiki/Palantir_Technologies',
      'Bundesverfassungsgericht, Urteil vom 16. Februar 2023 | https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2023/bvg23-018.html',
    ],
    videos: ['vT1aw9fkd3Y'],
    imageUrl: 'assets/images/karten/vorhang_palantir.jpg',
  ),
  KartenOrt(
    name: 'OpenAI',
    badge: 'OpenAI',
    founded: '2015 in San Francisco gegründet',
    influence: 'Künstliche Intelligenz',
    description:
        'OpenAI wurde 2015 als gemeinnützige Forschungsgruppe gegründet, unter anderem mit Geld von Elon Musk. Mit ChatGPT brachte sie 2022 die Sprach-KI zu Hunderten Millionen Menschen. Microsoft steckte mehr als zehn Milliarden Dollar in das Unternehmen.\n\nIm November 2023 setzte der Vorstand den Chef Sam Altman ab, weil er ihm nicht mehr traute. Nach fünf Tagen und dem Druck fast aller Mitarbeiter war er zurück, der Vorstand wurde ausgetauscht. Seitdem wird gestritten, ob die gemeinnützige Idee noch gilt. 2025 wurde der Geschäftsteil in eine gewinnorientierte Firma umgebaut.',
    category: 'tech',
    land: 'USA',
    lat: 37.7622,
    lng: -122.4147,
    jahr: 2015,
    punkte: [
      'ChatGPT erreichte zwei Monate nach dem Start rund 100 Millionen Nutzer.',
      'Elon Musk klagte 2024 gegen OpenAI.',
    ],
    leute: [
      'Sam Altman (Chef)',
      'Ilya Sutskever (Mitgründer, ging 2024)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Microsoft',
        'Microsoft investierte ab 2019 mehr als zehn Milliarden Dollar in OpenAI.',
        '2019',
        'Wikipedia: OpenAI | https://de.wikipedia.org/wiki/OpenAI',
      ),
      KartenVerbindung(
        'The New York Times',
        'Die Zeitung verklagte OpenAI 2023 wegen der Nutzung ihrer Artikel zum Training.',
        '2023',
        'Wikipedia: The New York Times | https://de.wikipedia.org/wiki/The_New_York_Times',
      ),
    ],
    zeitleiste: [
      '2015: Gründung',
      '2022: Start von ChatGPT',
      '2023: Altman fünf Tage abgesetzt',
    ],
    quellen: [
      'Wikipedia: OpenAI | https://de.wikipedia.org/wiki/OpenAI',
      'Reuters: OpenAI’s board ousts Altman | https://www.reuters.com/technology/openai-ceo-sam-altman-step-down-2023-11-17/',
    ],
    videos: ['lC86fyXgQxQ'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/33/Pioneer_Building%2C_San_Francisco_%282019%29_-1.jpg/960px-Pioneer_Building%2C_San_Francisco_%282019%29_-1.jpg',
  ),
  KartenOrt(
    name: 'The New York Times',
    badge: 'NYT',
    founded: '1851 in New York gegründet',
    influence: 'Zeitung, Recherche, Meinung',
    description:
        'Die New York Times gilt als einflussreichste Zeitung der USA. Seit 1896 gehört sie der Familie Ochs-Sulzberger, die über besondere Aktien die Kontrolle behält. Rund zehn Millionen Menschen bezahlen für sie, die meisten im Netz.\n\n1971 druckte sie die Pentagon-Papiere, geheime Akten über den Vietnamkrieg. Die Regierung zog vor Gericht und verlor. 2003 aber berichtete sie über angebliche Massenvernichtungswaffen im Irak, die es nicht gab, und entschuldigte sich später bei ihren Lesern. Beides gehört zur Geschichte der Zeitung.',
    category: 'media',
    land: 'USA',
    lat: 40.7561,
    lng: -73.99,
    jahr: 1851,
    punkte: [
      'Die Zeitung hat mehr als 130 Pulitzer-Preise gewonnen.',
      'Sie verklagte 2023 OpenAI und Microsoft wegen der Nutzung ihrer Texte für KI.',
    ],
    leute: [
      'A. G. Sulzberger (Herausgeber seit 2018)',
      'Judith Miller (Reporterin der Irak-Berichte)',
    ],
    verbindungen: [
      KartenVerbindung(
        'OpenAI',
        'Die Zeitung verklagte OpenAI 2023 wegen der Nutzung ihrer Artikel zum Training.',
        '2023',
        'Wikipedia: The New York Times | https://de.wikipedia.org/wiki/The_New_York_Times',
      ),
    ],
    zeitleiste: [
      '1851: Gründung',
      '1971: Pentagon-Papiere',
      '2004: Entschuldigung wegen der Irak-Berichte',
    ],
    quellen: [
      'Wikipedia: The New York Times | https://de.wikipedia.org/wiki/The_New_York_Times',
      'NYT: From the Editors, The Times and Iraq (2004) | https://www.nytimes.com/2004/05/26/world/from-the-editors-the-times-and-iraq.html',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ec/The_New_York_Times_building_2.jpg/960px-The_New_York_Times_building_2.jpg',
  ),
  KartenOrt(
    name: 'Al Jazeera',
    badge: 'Al Jazeera',
    founded: '1996 in Doha gegründet',
    influence: 'Fernsehen, arabische Welt',
    description:
        'Al Jazeera war der erste arabische Nachrichtensender, der offen über Regierungen der Region berichtete. Bezahlt wird er vom Emir von Katar. Weltweit bekannt wurde er nach 2001 durch Videos von Osama bin Laden und durch Bilder aus dem Irakkrieg.\n\nNachbarländer wie Saudi-Arabien forderten 2017 die Schließung des Senders. Kritiker sagen, er berichte hart über andere, aber nicht über Katar selbst. Israel verbot den Sender 2024. Journalistenverbände verurteilten das Verbot und zählten mehrere getötete Reporter des Senders in Gaza.',
    category: 'media',
    land: 'Katar',
    lat: 25.2819,
    lng: 51.5175,
    jahr: 1996,
    punkte: [
      'Der Sender sendet auf Arabisch und Englisch.',
      'Katar ist Eigentümer, die Redaktion nennt sich unabhängig.',
    ],
    leute: [
      'Hamad bin Chalifa Al Thani (Emir, gründete den Sender)',
    ],
    verbindungen: [
      KartenVerbindung(
        'BBC',
        'Viele der ersten Mitarbeiter kamen 1996 vom eingestellten arabischen Fernsehen der BBC.',
        '1996',
        'Wikipedia: Al Jazeera | https://de.wikipedia.org/wiki/Al_Jazeera',
      ),
    ],
    zeitleiste: [
      '1996: Sendestart',
      '2006: Englischer Kanal',
      '2017: Nachbarländer fordern die Schließung',
      '2024: Verbot in Israel',
    ],
    quellen: [
      'Wikipedia: Al Jazeera | https://de.wikipedia.org/wiki/Al_Jazeera',
      'Reporter ohne Grenzen zu Al Jazeera | https://rsf.org/en/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/Al_Jazeera_English_Newsdesk.jpg/960px-Al_Jazeera_English_Newsdesk.jpg',
  ),
  KartenOrt(
    name: 'Agence France-Presse',
    badge: 'AFP',
    founded: '1835 als Agentur Havas in Paris gegründet',
    influence: 'Nachrichten, Fotos, Faktencheck',
    description:
        'Die AFP ist nach Reuters und AP die dritte große Nachrichtenagentur der Welt. Ihre Meldungen und Fotos erscheinen täglich in Tausenden Zeitungen. Sie geht auf Charles-Louis Havas zurück, der 1835 die erste Agentur der Welt gründete.\n\nNach einem Gesetz von 1957 darf der Staat die AFP nicht lenken, er bezahlt aber einen großen Teil ihrer Kosten. Die Agentur betreibt eines der größten Faktencheck-Teams der Welt. Wer ihr folgt, sollte wissen, dass Faktenchecks dort von Journalisten kommen, die selbst Fehler machen können.',
    category: 'media',
    land: 'Frankreich',
    lat: 48.8686,
    lng: 2.3417,
    jahr: 1835,
    punkte: [
      'Die AFP hat Büros in rund 150 Ländern.',
      'Der deutsche Dienst sitzt in Berlin.',
    ],
    leute: [
      'Charles-Louis Havas (Gründer)',
      'Fabrice Fries (Präsident seit 2018)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Reuters',
        'Reuters, AP und AFP liefern gemeinsam den größten Teil der Auslandsmeldungen in den Zeitungen der Welt.',
        '1944',
        'Wikipedia: Agence France-Presse | https://de.wikipedia.org/wiki/Agence_France-Presse',
      ),
      KartenVerbindung(
        'Associated Press',
        'AP, Reuters und AFP gelten als die drei Weltagenturen.',
        '1944',
        'Wikipedia: Agence France-Presse | https://de.wikipedia.org/wiki/Agence_France-Presse',
      ),
    ],
    zeitleiste: [
      '1835: Agentur Havas',
      '1944: Neugründung als AFP',
      '1957: Gesetz zur Unabhängigkeit',
    ],
    quellen: [
      'Wikipedia: Agence France-Presse | https://de.wikipedia.org/wiki/Agence_France-Presse',
      'AFP: Statut von 1957 | https://www.afp.com/de/die-agentur/ueber-afp',
    ],
    imageUrl: 'assets/images/karten/vorhang_agence_france_presse.jpg',
  ),
  KartenOrt(
    name: 'Stanford University',
    badge: 'Stanford',
    founded: '1891 von Leland und Jane Stanford eröffnet',
    influence: 'Technik, Silicon Valley, Gründer',
    description:
        'Stanford ist die Hochschule des Silicon Valley. Aus ihr gingen Google, Hewlett-Packard, Yahoo und Instagram hervor. Viele Risikokapitalgeber sitzen in der Sand Hill Road gleich neben dem Gelände.\n\nZur Stanford gehört auch die Hoover Institution, eine einflussreiche Denkfabrik. Das Stanford Research Institute forschte im Kalten Krieg für das Militär, auch zur Fernwahrnehmung. Es trennte sich 1970 nach Protesten gegen den Vietnamkrieg von der Universität.',
    category: 'edu',
    land: 'USA',
    lat: 37.4289,
    lng: -122.1694,
    jahr: 1891,
    punkte: [
      'Google entstand 1998 aus einem Forschungsprojekt von zwei Doktoranden in Stanford.',
      'Die Hochschule besitzt ein Stiftungsvermögen von über 35 Milliarden Dollar.',
    ],
    leute: [
      'Larry Page und Sergey Brin (Doktoranden, gründeten Google)',
      'Frederick Terman (Professor, Vater des Silicon Valley)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Hoover Institution',
        'Die Hoover Institution ist Teil der Stanford University und hat ihren Turm auf dem Gelände.',
        '1919',
        'Wikipedia: Stanford University | https://de.wikipedia.org/wiki/Stanford_University',
      ),
      KartenVerbindung(
        'Googleplex',
        'Google entstand aus dem Forschungsprojekt zweier Doktoranden in Stanford.',
        '1998',
        'Wikipedia: Stanford University | https://de.wikipedia.org/wiki/Stanford_University',
      ),
    ],
    zeitleiste: [
      '1891: Eröffnung',
      '1939: Hewlett-Packard entsteht in einer Garage in Palo Alto',
      '1998: Google wird gegründet',
    ],
    quellen: [
      'Wikipedia: Stanford University | https://de.wikipedia.org/wiki/Stanford_University',
      'Stanford University, Geschichte | https://www.stanford.edu/about/history/',
    ],
    videos: ['u3y9s1IJ0eE'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/86/Les-bourgeois-de-Calais.jpg/960px-Les-bourgeois-de-Calais.jpg',
  ),
  KartenOrt(
    name: 'Massachusetts Institute of Technology',
    videos: [
      'TZgCC6SYh_o',
    ],
    badge: 'MIT',
    founded: '1861 gegründet, Cambridge bei Boston',
    influence: 'Technik, Rüstung, Forschung',
    description:
        'Das MIT gilt als eine der besten technischen Hochschulen der Welt. Im Zweiten Weltkrieg entwickelte das Radiation Laboratory dort das Radar, später entstanden hier wichtige Teile der Computer- und Raketentechnik. Das Lincoln Laboratory forscht bis heute für das Pentagon.\n\n2019 wurde bekannt, dass das Media Lab Geld von Jeffrey Epstein angenommen und verschleiert hatte, auch nach seiner ersten Verurteilung. Der Leiter Joi Ito trat zurück. Eine Untersuchung der Hochschule bestätigte die Spenden.',
    category: 'edu',
    land: 'USA',
    lat: 42.3589,
    lng: -71.0928,
    jahr: 1861,
    punkte: [
      'Das MIT hat mehr als 100 Nobelpreisträger hervorgebracht oder beschäftigt.',
      'Die Untersuchung zu Epstein wurde 2020 veröffentlicht.',
    ],
    leute: [
      'Joi Ito (Leiter des Media Lab, trat 2019 zurück)',
      'Vannevar Bush (Professor, plante die Kriegsforschung)',
    ],
    verbindungen: [
      KartenVerbindung(
        'DARPA',
        'Viele Forschungsprojekte des MIT werden seit den 1960er-Jahren von der DARPA bezahlt.',
        '1963',
        'Wikipedia: Massachusetts Institute of Technology | https://de.wikipedia.org/wiki/Massachusetts_Institute_of_Technology',
      ),
      KartenVerbindung(
        'Harvard Kennedy School',
        'MIT und Harvard liegen in Cambridge nur zwei Kilometer auseinander und forschen oft gemeinsam.',
        '1861',
        'Wikipedia: Massachusetts Institute of Technology | https://de.wikipedia.org/wiki/Massachusetts_Institute_of_Technology',
      ),
    ],
    zeitleiste: [
      '1861: Gründung',
      '1940: Radiation Laboratory',
      '2019: Spenden Epsteins werden bekannt',
    ],
    quellen: [
      'Wikipedia: Massachusetts Institute of Technology | https://de.wikipedia.org/wiki/Massachusetts_Institute_of_Technology',
      'MIT: Bericht zu den Epstein-Spenden 2020 | https://news.mit.edu/2020/mit-releases-results-fact-finding-report-jeffrey-epstein-0110',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/MIT_Dome_night1_Edit.jpg/960px-MIT_Dome_night1_Edit.jpg',
  ),
  KartenOrt(
    name: 'Konrad-Adenauer-Stiftung',
    videos: [
      'cBvIZkk_1hg',
    ],
    badge: 'KAS',
    founded: '1955 gegründet, Sitz in Sankt Augustin und Berlin',
    influence: 'Politische Bildung, Auslandsbüros',
    description:
        'Die Konrad-Adenauer-Stiftung steht der CDU nahe. Wie die anderen Parteistiftungen bekommt sie fast ihr ganzes Geld vom Bund, zusammen mehr als 600 Millionen Euro im Jahr. Sie bietet Seminare an, vergibt Stipendien und unterhält Büros in rund 100 Ländern.\n\nWeil die Stiftungen so viel Steuergeld erhalten, entschied das Bundesverfassungsgericht 2023, dass dafür ein eigenes Gesetz nötig ist. Kritiker sehen in den Auslandsbüros eine Art zweite Außenpolitik der Parteien. Die Stiftungen sagen, sie stärkten Demokratie und Rechtsstaat.',
    category: 'thinktank',
    land: 'Deutschland',
    lat: 50.77,
    lng: 7.1867,
    jahr: 1955,
    punkte: [
      'Die Stiftung betreibt das Archiv für Christlich-Demokratische Politik.',
      'Ihr Nachbar in Berlin ist die Friedrich-Ebert-Stiftung der SPD.',
    ],
    leute: [
      'Norbert Lammert (Vorsitzender seit 2018)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Atlantik-Brücke',
        'Mehrere Vorsitzende der Atlantik-Brücke kamen aus der CDU und dem Umfeld der Stiftung.',
        '2009',
        'Wikipedia: Konrad-Adenauer-Stiftung | https://de.wikipedia.org/wiki/Konrad-Adenauer-Stiftung',
      ),
    ],
    zeitleiste: [
      '1955: Gründung',
      '1964: Name Konrad-Adenauer-Stiftung',
      '2023: Urteil zur Finanzierung',
    ],
    quellen: [
      'Wikipedia: Konrad-Adenauer-Stiftung | https://de.wikipedia.org/wiki/Konrad-Adenauer-Stiftung',
      'Bundesverfassungsgericht zu den Parteistiftungen 2023 | https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2023/bvg23-018.html',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/Konrad-Adenauer-Stiftung_Ostseite.jpg/960px-Konrad-Adenauer-Stiftung_Ostseite.jpg',
  ),
  KartenOrt(
    name: 'Stiftung Wissenschaft und Politik',
    videos: [
      'O3oq9yQ3YrY',
    ],
    badge: 'SWP',
    founded: '1962 gegründet, Sitz in Berlin',
    influence: 'Beratung von Bundestag und Regierung',
    description:
        'Die SWP ist die größte außenpolitische Denkfabrik Deutschlands. Sie wird fast ganz vom Kanzleramt bezahlt und berät Bundestag und Ministerien. Ihre Studien zu Russland, China oder dem Nahen Osten sind frei im Netz lesbar.\n\nGegründet wurde sie 1962 mit Unterstützung des Bundesnachrichtendienstes, was lange kaum bekannt war. Heute arbeiten rund 200 Menschen für sie. Kritiker sagen, eine vom Staat bezahlte Denkfabrik könne der Regierung kaum widersprechen. Die SWP verweist auf ihre wissenschaftliche Freiheit.',
    category: 'thinktank',
    land: 'Deutschland',
    lat: 52.4982,
    lng: 13.3215,
    jahr: 1962,
    punkte: [
      'Bis 2001 saß die Stiftung in Ebenhausen bei München.',
      'Ihre Studien erscheinen auf Deutsch und Englisch.',
    ],
    leute: [
      'Klaus Ritter (Gründungsdirektor)',
      'Stefan Mair (Direktor seit 2020)',
    ],
    verbindungen: [
      KartenVerbindung(
        'BND',
        'Die Gründung der SWP 1962 wurde vom BND unterstützt, ihr erster Direktor kam aus seinem Umfeld.',
        '1962',
        'Wikipedia: Stiftung Wissenschaft und Politik | https://de.wikipedia.org/wiki/Stiftung_Wissenschaft_und_Politik',
      ),
    ],
    zeitleiste: [
      '1962: Gründung',
      '2001: Umzug nach Berlin',
    ],
    quellen: [
      'Wikipedia: Stiftung Wissenschaft und Politik | https://de.wikipedia.org/wiki/Stiftung_Wissenschaft_und_Politik',
      'SWP, eigene Seite | https://www.swp-berlin.org/',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Stiftung_Wissenschaft_und_Politik_Berlin.jpg/960px-Stiftung_Wissenschaft_und_Politik_Berlin.jpg',
  ),
  KartenOrt(
    name: 'Münchner Sicherheitskonferenz',
    badge: 'MSC',
    founded:
        '1963 von Ewald-Heinrich von Kleist gegründet, Hotel Bayerischer Hof',
    influence: 'Sicherheit, Militär, Diplomatie',
    description:
        'Jeden Februar treffen sich im Hotel Bayerischer Hof Staatschefs, Minister, Militärs und Fachleute. Die Konferenz fasst keine Beschlüsse, aber dort werden Reden gehalten, die die Welt aufhorchen lassen.\n\n2007 warf Wladimir Putin dem Westen in München vor, die Welt allein bestimmen zu wollen. Die Rede gilt rückblickend als Wendepunkt. 2025 kritisierte der US-Vizepräsident J. D. Vance an gleicher Stelle die Europäer. Vor dem Hotel demonstrieren jedes Jahr Tausende gegen die Konferenz.',
    category: 'thinktank',
    land: 'Deutschland',
    lat: 48.1446,
    lng: 11.5678,
    jahr: 1963,
    punkte: [
      'Rund 450 Gäste nehmen teil.',
      'Die Konferenz wird zum großen Teil von Firmen und dem Bund bezahlt.',
    ],
    leute: [
      'Ewald-Heinrich von Kleist (Gründer)',
      'Wolfgang Ischinger (Leiter 2008 bis 2022)',
      'Christoph Heusgen (Leiter seit 2022)',
    ],
    verbindungen: [
      KartenVerbindung(
        'NATO-Hauptquartier',
        'Der Generalsekretär der NATO spricht fast jedes Jahr auf der Konferenz.',
        '1963',
        'Wikipedia: Münchner Sicherheitskonferenz | https://de.wikipedia.org/wiki/M%C3%BCnchner_Sicherheitskonferenz',
      ),
    ],
    zeitleiste: [
      '1963: Erste Wehrkundetagung',
      '2007: Rede Putins',
      '2025: Rede von J. D. Vance',
    ],
    quellen: [
      'Wikipedia: Münchner Sicherheitskonferenz | https://de.wikipedia.org/wiki/M%C3%BCnchner_Sicherheitskonferenz',
      'MSC, eigene Seite | https://securityconference.org/',
    ],
    videos: ['27aA5WaLEl8'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9f/MSC_Hotel_Bayerischer_Hof_2010.jpg/960px-MSC_Hotel_Bayerischer_Hof_2010.jpg',
  ),
  KartenOrt(
    name: 'OECD',
    badge: 'OECD',
    founded: '1961 gegründet, Sitz im Château de la Muette in Paris',
    influence: 'Wirtschaft, Bildung, Steuern',
    description:
        'Die OECD ist ein Zusammenschluss von 38 meist reichen Ländern. Sie sammelt Zahlen, vergleicht und gibt Empfehlungen, die die Länder oft übernehmen. Bekannt ist sie vielen durch PISA, den Test, der seit 2000 die Leistungen von Schülern vergleicht.\n\nDer „PISA-Schock“ 2001 veränderte die deutsche Schulpolitik. Ein anderes großes Projekt ist die weltweite Mindeststeuer für Konzerne von 15 Prozent, auf die sich 2021 rund 140 Länder einigten. Kritiker sagen, eine Organisation ohne Wähler bestimme so über Schulen und Steuern mit.',
    category: 'thinktank',
    land: 'Frankreich',
    lat: 48.8619,
    lng: 2.2696,
    jahr: 1961,
    punkte: [
      'Die OECD ging aus der Organisation für den Marshallplan hervor.',
      'Deutschland ist seit 1961 Mitglied.',
    ],
    leute: [
      'Mathias Cormann (Generalsekretär seit 2021)',
      'Andreas Schleicher (Leiter von PISA)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Internationaler Währungsfonds',
        'IWF und OECD arbeiten bei Wirtschaftszahlen und Steuerfragen zusammen.',
        '1961',
        'Wikipedia: Organisation für wirtschaftliche Zusammenarbeit und Entwicklung | https://de.wikipedia.org/wiki/Organisation_f%C3%BCr_wirtschaftliche_Zusammenarbeit_und_Entwicklung',
      ),
    ],
    zeitleiste: [
      '1948: Vorläufer für den Marshallplan',
      '1961: Gründung',
      '2001: Erste PISA-Ergebnisse',
      '2021: Einigung auf die Mindeststeuer',
    ],
    quellen: [
      'Wikipedia: Organisation für wirtschaftliche Zusammenarbeit und Entwicklung | https://de.wikipedia.org/wiki/Organisation_f%C3%BCr_wirtschaftliche_Zusammenarbeit_und_Entwicklung',
      'OECD: Mindeststeuer | https://www.oecd.org/tax/beps/',
    ],
    videos: ['gag0KWrlRy4'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d3/Ch%C3%A2teau_de_la_Muette%2C_Paris_2012.jpg/960px-Ch%C3%A2teau_de_la_Muette%2C_Paris_2012.jpg',
  ),
  KartenOrt(
    name: 'Welthandelsorganisation',
    badge: 'WTO',
    founded: '1995 gegründet, Sitz im Centre William Rappard in Genf',
    influence: 'Handel, Zölle, Streitschlichtung',
    description:
        'Die WTO legt die Regeln für den Welthandel fest und schlichtet Streit zwischen Ländern. 166 Länder sind Mitglied. Beschlüsse brauchen die Zustimmung aller, deshalb geht es oft nur langsam voran.\n\n1999 legten Proteste in Seattle eine Konferenz lahm, sie gelten als Beginn der Bewegung gegen die Globalisierung. Seit 2019 ist das Berufungsgericht der WTO nicht mehr arbeitsfähig, weil die USA keine neuen Richter zulassen. Damit fehlt dem Welthandel die letzte Instanz.',
    category: 'finance',
    land: 'Schweiz',
    lat: 46.2242,
    lng: 6.1494,
    jahr: 1995,
    punkte: [
      'China trat 2001 bei.',
      'Das Gebäude in Genf beherbergte früher das Internationale Arbeitsamt.',
    ],
    leute: [
      'Ngozi Okonjo-Iweala (Generaldirektorin seit 2021)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Weltbank',
        'WTO, Weltbank und IWF stimmen sich seit 1996 in Handelsfragen ab.',
        '1996',
        'Wikipedia: Welthandelsorganisation | https://de.wikipedia.org/wiki/Welthandelsorganisation',
      ),
    ],
    zeitleiste: [
      '1947: Vorläufer GATT',
      '1995: Gründung',
      '1999: Proteste in Seattle',
      '2019: Berufungsgericht steht still',
    ],
    quellen: [
      'Wikipedia: Welthandelsorganisation | https://de.wikipedia.org/wiki/Welthandelsorganisation',
      'WTO, eigene Seite | https://www.wto.org/',
    ],
    videos: ['YQ3QE1hcAHM'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/Centre_William-Rappard_1.jpg/960px-Centre_William-Rappard_1.jpg',
  ),
  KartenOrt(
    name: 'Ökumenischer Rat der Kirchen',
    videos: [
      'D7R_cjngFI4',
    ],
    badge: 'ÖRK',
    founded: '1948 in Amsterdam gegründet, Sitz in Genf',
    influence: 'Kirchen, Frieden, Entwicklung',
    description:
        'Im Ökumenischen Rat sind rund 350 Kirchen verbunden, darunter Protestanten, Orthodoxe und Anglikaner. Zusammen vertreten sie mehr als 580 Millionen Christen. Die katholische Kirche ist nicht Mitglied, arbeitet aber in Ausschüssen mit.\n\nIm Kalten Krieg geriet der Rat in Streit, weil er mit seinem Programm gegen Rassismus auch Befreiungsbewegungen im südlichen Afrika unterstützte. Kritiker warfen ihm vor, Gewalt zu fördern. Der Rat sagte, das Geld sei für Schulen und Krankenhäuser bestimmt gewesen.',
    category: 'religion',
    land: 'Schweiz',
    lat: 46.2297,
    lng: 6.1283,
    jahr: 1948,
    punkte: [
      'Die Vollversammlung tritt etwa alle acht Jahre zusammen, 2022 war sie in Karlsruhe.',
      'Die russisch-orthodoxe Kirche ist trotz des Krieges weiter Mitglied.',
    ],
    leute: [
      'Jerry Pillay (Generalsekretär seit 2023)',
      'Willem Visser ’t Hooft (erster Generalsekretär)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Vatikan',
        'Der Vatikan ist nicht Mitglied, entsendet aber seit 1968 Theologen in die Kommission für Glauben und Kirchenverfassung.',
        '1968',
        'Wikipedia: Ökumenischer Rat der Kirchen | https://de.wikipedia.org/wiki/%C3%96kumenischer_Rat_der_Kirchen',
      ),
    ],
    zeitleiste: [
      '1948: Gründung in Amsterdam',
      '1969: Programm gegen Rassismus',
      '2022: Vollversammlung in Karlsruhe',
    ],
    quellen: [
      'Wikipedia: Ökumenischer Rat der Kirchen | https://de.wikipedia.org/wiki/%C3%96kumenischer_Rat_der_Kirchen',
      'ÖRK, eigene Seite | https://www.oikoumene.org/de',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/32/World_Council_of_Churches_Headquarters-05.jpg/960px-World_Council_of_Churches_Headquarters-05.jpg',
  ),
  KartenOrt(
    name: 'Al-Azhar',
    badge: 'Al-Azhar',
    founded: '972 als Moschee in Kairo gegründet',
    influence: 'Sunnitische Lehre, Rechtsgutachten',
    description:
        'Die Al-Azhar ist eine der ältesten Hochschulen der Welt und die wichtigste Lehrstätte des sunnitischen Islam. Ihre Gelehrten geben Rechtsgutachten, die von Marokko bis Indonesien gelesen werden. Studenten aus mehr als hundert Ländern lernen hier.\n\nDer Großscheich wird vom ägyptischen Präsidenten ernannt. Deshalb fragen Beobachter, wie frei die Al-Azhar vom Staat ist. 2019 unterzeichnete Großscheich Ahmad al-Tayyeb mit Papst Franziskus in Abu Dhabi ein Dokument über die Brüderlichkeit aller Menschen.',
    category: 'religion',
    land: 'Ägypten',
    lat: 30.0458,
    lng: 31.2625,
    jahr: 972,
    punkte: [
      'Rund 300.000 Menschen studieren an der Universität.',
      'Die Moschee wurde von den Fatimiden gebaut.',
    ],
    leute: [
      'Ahmad al-Tayyeb (Großscheich seit 2010)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Vatikan',
        'Großscheich al-Tayyeb und Papst Franziskus unterzeichneten 2019 gemeinsam das Dokument über die Brüderlichkeit.',
        '2019',
        'Wikipedia: Azhar (Ägypten) | https://de.wikipedia.org/wiki/Azhar_(%C3%84gypten)',
      ),
    ],
    zeitleiste: [
      '972: Gründung der Moschee',
      '1961: Umbau zur staatlichen Universität',
      '2019: Erklärung mit Papst Franziskus',
    ],
    quellen: [
      'Wikipedia: Azhar (Ägypten) | https://de.wikipedia.org/wiki/Azhar_(%C3%84gypten)',
      'Vatikan: Dokument über die Brüderlichkeit 2019 | https://www.vatican.va/content/francesco/de/travels/2019/outside/documents/papa-francesco_20190204_documento-fratellanza-umana.html',
    ],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e6/AlAzhar_Mosque.jpg/960px-AlAzhar_Mosque.jpg',
  ),
];
