import 'akten_modell.dart';
import 'akten_schrank.dart';
import 'elitentreffen_runden.dart';
import 'geheimbuende.dart';

const _biWiki = AktenQuelle(
  'Wikipedia (englisch): Bilderberg Meeting',
  'https://en.wikipedia.org/wiki/Bilderberg_Meeting',
);

const _biAcue = AktenQuelle(
  'Wikipedia (englisch): American Committee on United Europe',
  'https://en.wikipedia.org/wiki/American_Committee_on_United_Europe',
);

const _biSpook = AktenQuelle(
  'Wikispooks: Bilderberg',
  'https://wikispooks.com/wiki/Bilderberg',
);

const _biNds = AktenQuelle(
  'NachDenkSeiten, Marcus Klöckner: Bilderberg-Konferenz 2024',
  'https://www.nachdenkseiten.de/?p=116012',
);

const _biSwp = AktenQuelle(
  'Swiss Policy Research: Das American Empire und seine Medien',
  'https://swprs.org/das-american-empire-und-seine-medien/',
);

const _biOwn = AktenQuelle(
  'Bilderberg: eigene Seite über die Treffen',
  'https://www.bilderbergmeetings.org/meetings/meetings-overview',
);

const _daWiki = AktenQuelle(
  'Wikipedia (englisch): World Economic Forum',
  'https://en.wikipedia.org/wiki/World_Economic_Forum',
);

const _daDog = AktenQuelle(
  'Norbert Häring: DOGE blockiert Geld für das Weltwirtschaftsforum, 2025',
  'https://norberthaering.de/news/doge-weltwirtschaftsforum/',
);

const _daPan = AktenQuelle(
  'Norbert Häring: Weltwirtschaftsforum und WHO-Pandemievertrag',
  'https://norberthaering.de/news/wie-viel-weltwirtschaftsforum-steckt-im-who-pandemievertrag/',
);

const _boCare = AktenQuelle(
  'Wikipedia (englisch): Cremation of Care',
  'https://en.wikipedia.org/wiki/Cremation_of_Care',
);

const _boWiki = AktenQuelle(
  'Wikipedia (englisch): Bohemian Grove',
  'https://en.wikipedia.org/wiki/Bohemian_Grove',
);

const _boAtom = AktenQuelle(
  'Atomic Heritage Foundation: S-1 Committee',
  'https://ahf.nuclearmuseum.org/ahf/history/s-1-committee/',
);

const _boSpook = AktenQuelle(
  'Wikispooks: Bohemian Grove',
  'https://wikispooks.com/wiki/Bohemian_Grove',
);

const _boClub = AktenQuelle(
  'Wikipedia (englisch): Bohemian Club',
  'https://en.wikipedia.org/wiki/Bohemian_Club',
);

const _trOwn = AktenQuelle(
  'Trilaterale Kommission: Über uns',
  'https://www.trilateral.org/about/',
);

const _trWiki = AktenQuelle(
  'Wikipedia (englisch): Trilateral Commission',
  'https://en.wikipedia.org/wiki/Trilateral_Commission',
);

const _trBuch = AktenQuelle(
  'Crozier, Huntington, Watanuki: The Crisis of Democracy, 1975',
  'https://archive.org/stream/TheCrisisOfDemocracy-TrilateralCommission-1975/crisis_of_democracy_djvu.txt',
);

const _trKri = AktenQuelle(
  'Wikipedia (englisch): The Crisis of Democracy',
  'https://en.wikipedia.org/wiki/The_Crisis_of_Democracy',
);

const _cfWiki = AktenQuelle(
  'Wikipedia (englisch): Council on Foreign Relations',
  'https://en.wikipedia.org/wiki/Council_on_Foreign_Relations',
);

const _cfWar = AktenQuelle(
  'Wikipedia (englisch): War and Peace Studies',
  'https://en.wikipedia.org/wiki/War_and_Peace_Studies',
);

const _cfKen = AktenQuelle(
  'Foreign Affairs, X: The Sources of Soviet Conduct, 1947',
  'https://www.foreignaffairs.com/articles/russian-federation/1947-07-01/sources-soviet-conduct',
);

const _cfGeld = AktenQuelle(
  'Council on Foreign Relations: Finanzierung',
  'https://www.cfr.org/funding',
);

const _ceDe = AktenQuelle(
  'Wikipedia: Le Cercle',
  'https://de.wikipedia.org/wiki/Le_Cercle',
);

const _ceEn = AktenQuelle(
  'Wikipedia (englisch): Le Cercle',
  'https://en.wikipedia.org/wiki/Le_Cercle',
);

const _cePow = AktenQuelle(
  'Powerbase: Le Cercle',
  'https://www.powerbase.info/index.php/Le_Cercle',
);

const _ceAit = AktenQuelle(
  'Wikipedia (englisch): Jonathan Aitken',
  'https://en.wikipedia.org/wiki/Jonathan_Aitken',
);

const _ceSpook = AktenQuelle(
  'Wikispooks: Le Cercle',
  'https://wikispooks.com/wiki/Le_Cercle',
);

/// Private meetings of the powerful, what they publish and what critics suspect.
const elitentreffenBereich = AktenBereich(
  id: 'elitentreffen',
  titel: 'Treffen der Mächtigen',
  kurz: 'Wer sich hinter verschlossenen Türen trifft',
  einleitung: 'Ein Hotel in Holland, ein Bergdorf in der Schweiz, ein Wald in '
      'Kalifornien: Hier liest du, wer sich dort trifft, was die Kritiker '
      'vermuten und was die Veranstalter selbst dazu sagen.',
  foto: 'assets/images/tools/vorhang_lobby.webp',
  hinweis:
      'Wo die Runden, Banken und Medienhäuser sitzen, zeigt die Machtkarte. Stiftungen und die Frage, wem die Medien gehören, findest du unter „Netzwerke der Macht“. Geheimbünde haben einen eigenen Bereich.',
  themen: [
    AktenThema(
      id: 'elitentreffen_bilderberg',
      titel: 'Bilderberg: drei Tage ohne Protokoll',
      zeit: 'seit 1954',
      kurz: 'Das vertraulichste Treffen des Westens',
      frage: 'Harmloses Gespräch oder Vorentscheidung?',
      erzaehlt:
          'Jedes Jahr verschwinden rund 130 Menschen für drei Tage in einem '
          'abgeriegelten Hotel. Minister, Bankchefs, Militärs, Verleger und '
          'Leute, die über künstliche Intelligenz bestimmen. Kein Kamerateam, '
          'kein Protokoll, keine Pressekonferenz. Für Kritiker ist das der '
          'Ort, an dem der Westen sich abspricht, bevor die Wähler gefragt '
          'werden.\n\n'
          'Der Autor Marcus Klöckner fragt auf den NachDenkSeiten, warum '
          'deutsche Medien so wenig darüber berichten, obwohl deutsche '
          'Spitzenpolitiker teilnehmen. Die Seite Wikispooks sieht in '
          'Bilderberg einen Knoten des tiefen Staates und listet Gäste auf, '
          'die kurz nach ihrer Einladung in höchste Ämter kamen. Dass solche '
          'Karrieren reiner Zufall sind, glauben viele nicht. Und sie '
          'verweisen auf das Geld am Anfang: Die Bewegung für ein vereintes '
          'Europa, aus der die Gründer kamen, wurde heimlich von der CIA '
          'bezahlt. Wer so beginnt, sagen sie, bleibt nicht bei Kaffee und '
          'Kuchen.',
      unterlagen:
          'Die Veranstalter sagen auf ihrer Seite, es gebe keine Beschlüsse, '
          'keine Abstimmungen und keine Erklärungen. Man wolle offen reden '
          'können. Es gilt eine britische Hausregel: Was gesagt wurde, darf '
          'man verwenden, aber nicht verraten, von wem es kam. Seit einigen '
          'Jahren stehen die Namen der Teilnehmer und die Themen im Netz.\n\n'
          'Beschlüsse sind tatsächlich nie bekannt geworden. Belegt ist aber '
          'der Anspruch, etwas zu bewegen. Der Mitgründer Denis Healey sagte '
          '2001, der Vorwurf, man strebe eine Weltregierung an, sei '
          'übertrieben, aber nicht völlig unfair. Man habe geglaubt, eine '
          'einzige Gemeinschaft für die ganze Welt sei etwas Gutes. Auch eine '
          'Verbindung zur CIA steht in den Akten: Ihr damaliger Chef Walter '
          'Bedell Smith half beim Aufbau, bevor das erste Treffen stattfand. '
          'Wer eingeladen wird, entscheidet ein Lenkungsausschuss mit '
          'Mitgliedern aus rund 18 Ländern. Öffentlich begründet er seine '
          'Auswahl nicht.',
      titelbild: AktenBild(
        datei: 'artikel/mat_026.webp',
        breite: 1216,
        hoehe: 745,
        text: 'Das Hotel De Bilderberg in Oosterbeek, Niederlande. Hier fand '
            '1954 das erste Treffen statt.',
        herkunft: 'Michiel1972, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Bilderberg_-_Oosterbeek.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wie alles anfing',
          'Der Pole Józef Retinger machte sich Sorgen, weil in Westeuropa '
              'die Abneigung gegen Amerika wuchs. Er gewann Prinz Bernhard '
              'der Niederlande für ein vertrauliches Treffen. In den USA half '
              'Walter Bedell Smith, der Chef der CIA, und reichte die Aufgabe '
              'an C. D. Jackson weiter, einen Berater von Präsident '
              'Eisenhower. Im Mai 1954 kamen 50 Gäste aus elf Ländern '
              'Westeuropas und elf Amerikaner nach Oosterbeek.\n\n'
              '1957 traf man sich erstmals in den USA. Die Ford-Stiftung gab '
              '30.000 Dollar. Retinger war zugleich eine treibende Kraft der '
              'Europäischen Bewegung. Diese bekam über ein amerikanisches '
              'Komitee heimlich Geld von der CIA, zeitweise rund eine Million '
              'Dollar im Jahr. 1976 musste Prinz Bernhard den Vorsitz '
              'abgeben, weil er in eine Schmiergeldaffäre um den '
              'Flugzeugbauer Lockheed verwickelt war.',
          quellen: [_biWiki, _biAcue],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_2.webp',
              breite: 960,
              hoehe: 704,
              text: 'Józef Retinger auf einer Aufnahme ohne Datum. Der '
                  'polnische Politiker hatte die Idee zu den Treffen.',
              herkunft:
                  'Archiv Aleksander Janta, gemeinfrei, Wikimedia Commons',
              url: 'https://commons.wikimedia.org/wiki/File:Jozef_Retinger.jpg',
            ),
            AktenBild(
              datei: 'akten/eliten_3.webp',
              breite: 1118,
              hoehe: 1400,
              text: 'Prinz Bernhard der Niederlande, erster Vorsitzender von '
                  'Bilderberg.',
              herkunft:
                  'Rob Mieremet for Anefo, CC BY-SA 3.0 nl, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Bernhard_of_Lippe-Biesterfeld_1976.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Einladung und Aufstieg',
          'Bill Clinton war 1991 dabei, damals Gouverneur von Arkansas. '
              'Im Jahr darauf wurde er zum Präsidenten gewählt. Tony Blair '
              'kam 1993 und war vier Jahre später Premierminister. Emmanuel '
              'Macron war 2014 zu Gast und 2017 Präsident. Solche Beispiele '
              'erzählen Kritiker gern, denn sie sehen aus wie ein '
              'Vorsprechen. Der langjährige Vorsitzende Étienne Davignon '
              'sagte 2005 der BBC, solche privaten Netze hätten die Räder der '
              'Weltpolitik geölt.\n\n'
              'Man kann es auch umgekehrt sehen: Eingeladen wird, wer ohnehin '
              'auf dem Weg nach oben ist. Beide Deutungen passen zu denselben '
              'Fakten. Auffällig bleibt ein Abendessen im November 2009. Auf '
              'Schloss Val Duchesse bei Brüssel stellte sich Herman Van '
              'Rompuy nach Presseberichten einem Kreis von Bilderberg vor. '
              'Wenige Tage später wurde er der erste ständige Präsident des '
              'Europäischen Rates.',
          quellen: [_biSpook, _biWiki],
        ),
        AktenAbschnitt(
          'Das große Schweigen der Presse',
          'Ende Mai 2024 tagte Bilderberg in Madrid. Auf der Liste '
              'standen aus Deutschland unter anderem Justizminister Marco '
              'Buschmann, Kanzleramtschef Wolfgang Schmidt und Friedrich '
              'Merz, heute Bundeskanzler. Die NachDenkSeiten suchten am '
              'zweiten Tag nach Berichten und fanden bei den großen Medien '
              'keinen einzigen. Dabei sitzen oft Verlagschefs und '
              'Chefredakteure selbst im Saal.\n\n'
              'Swiss Policy Research hat Teilnehmerlisten von Bilderberg und '
              'verwandten Kreisen neben die Namen großer Medien gelegt. Das '
              'Bild zeigt viele Verbindungen in führende Häuser. Die '
              'Journalisten, die teilnehmen, halten dagegen: Ein '
              'Hintergrundgespräch sei ihr Beruf, und ohne Vertraulichkeit '
              'gebe es keine offenen Worte. Offen bleibt, warum sie dann '
              'nicht wenigstens schreiben, dass sie dort waren.',
          quellen: [_biNds, _biSwp, _biOwn],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_4.webp',
              breite: 1024,
              hoehe: 683,
              text: 'Polizei an der Zufahrt zum Tagungshotel beim '
                  'Bilderberg-Treffen 2012 in Chantilly, Virginia.',
              herkunft: 'Mark Taylor, CC BY 2.0, Flickr',
              url: 'https://www.flickr.com/photos/n3tel/7332498480/',
            ),
          ],
        ),
        ...bilderbergMappen,
        ...rundeBilderberg,
      ],
      stationen: [
        AktenStation(
          '29. Mai 1954',
          'Erstes Treffen im Hotel De Bilderberg.',
        ),
        AktenStation('September 1955',
            'Treffen in Garmisch-Partenkirchen mit Themen von Atomwaffen bis zur europäischen Einigung.'),
        AktenStation(
          '1957',
          'Erstes Treffen in den USA, mit Geld der Ford-Stiftung.',
        ),
        AktenStation(
          '1976',
          'Prinz Bernhard tritt nach der Lockheed-Affäre zurück, das '
              'Treffen fällt aus.',
        ),
        AktenStation('Bis in die 1990er Jahre',
            'Vor jedem Treffen gibt es eine Pressekonferenz, dann wird sie eingestellt.'),
        AktenStation(
          'November 2009',
          'Abendessen mit Herman Van Rompuy bei Brüssel.',
        ),
        AktenStation(
          '2024',
          'Treffen in Madrid mit mehreren deutschen Spitzenpolitikern.',
        ),
        AktenStation(
          'April 2026',
          'Das 72. Treffen findet in Washington statt.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Denis Healey',
          rolle: 'Mitgründer, 30 Jahre im Lenkungsausschuss',
          wann: '2001',
          text: 'Zu sagen, wir hätten eine Weltregierung angestrebt, ist '
              'übertrieben, aber nicht völlig unfair.',
          original: 'To say we were striving for a one-world government is '
              'exaggerated, but not wholly unfair.',
          quelle: _biWiki,
        ),
      ],
      geld: 'Die Ford-Stiftung gab 1957 rund 30.000 Dollar und zahlte auch für '
          'die Treffen 1959 und 1963 mit. Die Europäische Bewegung, aus der '
          'Retinger kam, erhielt über ein US-Komitee rund eine Million Dollar '
          'im Jahr, vor allem von der CIA.',
      offen: [
        'Warum gibt es kein Protokoll, das wenigstens nach Jahren '
            'freigegeben wird?',
        'Wer schlägt die Gäste vor, und wer lehnt sie ab?',
      ],
      quellen: [
        _biOwn,
        _biWiki,
        _biSpook,
        _biNds,
        _biSwp,
        _biAcue,
        ...bilderbergMappenQuellen
      ],
    ),
    AktenThema(
      id: 'elitentreffen_davos',
      titel: 'Davos: wem gehört die Weltbühne?',
      zeit: 'seit 1971',
      kurz: 'Das Weltwirtschaftsforum und seine Kritiker',
      frage: 'Dürfen Konzerne mitregieren?',
      erzaehlt:
          'Im Januar landen Privatjets und Hubschrauber in den Alpen, und '
          'Soldaten sperren ein ganzes Tal. Für Kritiker ist Davos mehr als '
          'eine teure Konferenz. Der Wirtschaftsjournalist Norbert Häring '
          'beschreibt es als Lobby der größten Konzerne der Welt, die sich '
          'Schritt für Schritt einen Platz am Tisch der Regierungen gesichert '
          'hat. Er belegt das mit den Papieren des Forums selbst.\n\n'
          'Drei Punkte nennen Kritiker immer wieder. 2017 rühmte sich Gründer '
          'Klaus Schwab, junge Führungskräfte seines Programms säßen in '
          'vielen Regierungen, man durchdringe die Kabinette. 2019 schlossen '
          'das Forum und die Vereinten Nationen ein Abkommen. Und 2020, '
          'mitten in der Pandemie, rief Schwab den „Great Reset“ aus, den '
          'großen Neustart. Für die einen klang das nach Hilfe, für die '
          'anderen nach einem Umbau der ganzen Welt, über den nie jemand '
          'abstimmen durfte. Beschlossen wurde er in keinem Parlament, und '
          'gewählt hat das Forum auch niemand.',
      unterlagen:
          'Das Forum ist eine Stiftung, gegründet 1971 vom Professor Klaus '
          'Schwab. Beschlüsse, die ein Land wirklich binden, kann es nicht '
          'fassen. Es versteht sich selbst als Treffpunkt von Wirtschaft, '
          'Politik, Wissenschaft und Verbänden. Dass dort Gutes begann, ist '
          'ebenfalls belegt: 1992 traten Nelson Mandela und Präsident de '
          'Klerk hier gemeinsam auf, noch vor dem Ende der Apartheid.\n\n'
          'Die Kritik am Gewicht der Konzerne kommt aber nicht nur von außen. '
          'Eine Studie für das EU-Parlament warnte, hier träfen Leute '
          'Entscheidungen, ohne Wählern oder Aktionären Rechenschaft zu '
          'schulden. Den Great Reset gibt es als Buch und Programm, ein '
          'geheimer Plan war er nicht. 2025 trat Schwab zurück, nachdem '
          'anonyme Vorwürfe laut wurden. Eine Untersuchung im Auftrag des '
          'Forums fand kein wesentliches Fehlverhalten bei ihm. Seither '
          'leiten Larry Fink, der Chef von BlackRock, und André Hoffmann von '
          'Roche übergangsweise den Rat.',
      titelbild: AktenBild(
        datei: 'akten/eliten_5.webp',
        breite: 1024,
        hoehe: 768,
        text: 'Davos in den Schweizer Alpen. Einmal im Jahr wird der Ort zur '
            'Hochsicherheitszone.',
        herkunft: 'Flyout, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Luftbild_Davos.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Eintritt und Einfluss',
          'Rund 1.000 Unternehmen tragen das Forum. Wer strategischer '
              'Partner sein will, zahlte 2014 schon 600.000 Schweizer Franken '
              'im Jahr. Dazu kommt der Eintritt für das Treffen, allein '
              '19.000 Dollar pro Kopf. Dafür sitzen die Partner in den '
              'Runden, in denen die Themen gesetzt werden. Die Einnahmen und '
              'Ausgaben veröffentlicht das Forum nur grob.\n\n'
              'Auch die Bevölkerung zahlt. Allein der Schweizer Bund gab 2018 '
              'rund 39 Millionen Franken für Polizei und Militär aus, dazu '
              'kommen etwa neun Millionen vom Kanton Graubünden. Das sorgt '
              'Jahr für Jahr für Streit und Proteste. Eine Denkfabrik in '
              'Amsterdam sprach spöttisch von einer „Mafiokratie“ aus '
              'Bankern, Industriellen und Politikern. Das Forum selbst sieht '
              'sich als neutrale Bühne, auf der auch Gegner miteinander reden.',
          quellen: [_daWiki],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_6.webp',
              breite: 683,
              hoehe: 1024,
              text: 'Klaus Schwab, Gründer des Weltwirtschaftsforums, beim '
                  'Jahrestreffen 2011.',
              herkunft: 'World Economic Forum, CC BY-SA 2.0, Flickr',
              url:
                  'https://www.flickr.com/photos/worldeconomicforum/5434145240/',
            ),
          ],
        ),
        AktenAbschnitt(
          'Junge Führungskräfte',
          'Das Forum wählt Menschen aus, die als Führungskräfte von '
              'morgen gelten. Sie heißen Young Global Leaders. Rund 800 '
              'gehören dazu, nach fünf Jahren zählen sie als Ehemalige. '
              'Darunter sind spätere Regierungschefs, Konzerngründer und '
              'Medienleute.\n\n'
              'Schwab sagte 2017, man dringe damit in die Regierungen ein. '
              'Mehr als die Hälfte der damaligen kanadischen Regierung habe '
              'dem Programm angehört. Das ist als Video erhalten und wird bis '
              'heute oft geteilt. Kritiker sehen darin eine Kaderschmiede. '
              'Befürworter sagen, das sei nichts anderes als ein Stipendium '
              'mit gutem Adressbuch. Prüfbar ist beides nur, wenn Politiker '
              'offenlegen, was sie dort gelernt und zugesagt haben. Eine '
              'Pflicht dazu gibt es in kaum einem Land.',
          quellen: [_daWiki, _daDog],
        ),
        AktenAbschnitt(
          'Der Vertrag mit den Vereinten Nationen',
          '2009 startete das Forum eine große Arbeitsgruppe zur '
              'Neuordnung der Welt. Ihr Ergebnis: Probleme sollten nicht mehr '
              'nur Staaten lösen, sondern Bündnisse aus Regierungen, '
              'Konzernen und Verbänden. Zehn Jahre später, am 13. Juni 2019, '
              'unterschrieben die Vereinten Nationen und das Forum eine '
              'Partnerschaft. Mehr als 400 Organisationen protestierten. Sie '
              'befürchteten, dass Firmen sich so ihre eigenen Regeln '
              'schreiben.\n\n'
              'Norbert Häring zeigt am Beispiel des Pandemievertrags der WHO, '
              'wie Ideen aus Papieren des Forums später in Entwürfen '
              'auftauchen. Ein Beweis für eine Lenkung ist das nicht, die '
              'Texte können gemeinsame Vorläufer haben. Die Vereinten '
              'Nationen sagen, ohne die Wirtschaft ließen sich Klima, Hunger '
              'und Seuchen nicht bekämpfen. Die Frage dahinter bleibt '
              'spannend: Wer sitzt am Tisch, wenn die Regeln entstehen?',
          quellen: [_daWiki, _daPan],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_7.webp',
              breite: 1280,
              hoehe: 905,
              text: 'Der Hauptsitz des Weltwirtschaftsforums in Cologny bei '
                  'Genf.',
              herkunft: 'Alexey M., CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:World_Economic_Forum_headquarters_(cropped).jpg',
            ),
          ],
        ),
        ...rundeDavos,
      ],
      stationen: [
        AktenStation(
          '1971',
          'Klaus Schwab lädt 450 Manager nach Davos ein.',
        ),
        AktenStation(
          '1987',
          'Aus dem Europäischen Management-Forum wird das '
              'Weltwirtschaftsforum.',
        ),
        AktenStation(
          '1992',
          'Mandela und de Klerk treten gemeinsam in Davos auf.',
        ),
        AktenStation(
          '13. Juni 2019',
          'Partnerschaft mit den Vereinten Nationen.',
        ),
        AktenStation(
          'Mai 2020',
          'Das Forum stellt den „Great Reset“ vor.',
        ),
        AktenStation(
          'April 2025',
          'Schwab tritt zurück.',
        ),
        AktenStation(
          'Februar 2026',
          'Der Chef des Forums, Børge Brende, geht nach Berichten über '
              'Kontakte zu Jeffrey Epstein.',
        ),
      ],
      geld: 'Ein strategischer Partner zahlte 2014 bis zu 600.000 Franken im '
          'Jahr. Den Schweizer Bund kostete die Sicherheit 2018 rund 39 '
          'Millionen Franken.',
      offen: [
        'Welche Vorschläge aus Davos landeten in Gesetzen, ohne dass es '
            'jemand sagte?',
        'Warum legt das Forum seine Geldgeber und Verträge nicht '
            'vollständig offen?',
      ],
      quellen: [_daWiki, _daDog, _daPan],
    ),
    AktenThema(
      id: 'elitentreffen_bohemian',
      titel: 'Bohemian Grove: die Eule im Mammutwald',
      zeit: 'seit 1878',
      kurz: 'Ein Sommerlager für mächtige Männer',
      frage: 'Theater unter Bäumen oder mehr?',
      erzaehlt:
          'Ein Boot gleitet über einen dunklen See. Männer in Roben tragen '
          'eine Figur zu einer zwölf Meter hohen Eule am Ufer. Musik setzt '
          'ein, eine Stimme spricht, dann brennt die Figur lichterloh. Aus '
          'dem Dunkel sehen Bankiers, frühere Präsidenten und Konzernchefs '
          'zu. So hat es der amerikanische Radiomacher Alex Jones im Juli '
          '2000 heimlich gefilmt. Für ihn war es ein alter heidnischer Kult '
          'mit gespieltem Menschenopfer.\n\n'
          'Andere Kritiker lassen die Eule beiseite und schauen auf die '
          'Gästeliste. Der Soziologe William Domhoff beschrieb das Lager 1974 '
          'als Ort, an dem eine herrschende Schicht zusammenwächst. Hier '
          'knüpfe man ohne Zeugen die Freundschaften, aus denen später Posten '
          'und Aufträge werden. Dazu passt, was im Wald nachweislich geschah: '
          'Im September 1942 trafen sich hier die Männer, die den Bau der '
          'Atombombe vorbereiteten. Wer behauptet, hier werde nur gefeiert, '
          'kenne die Geschichte des Ortes nicht.',
      unterlagen:
          'Der Bohemian Club wurde 1872 in San Francisco von Journalisten und '
          'Künstlern gegründet. Seit 1878 fährt man im Sommer in den Wald. '
          'Heute gehören dem Club rund 1.100 Hektar mit uralten Mammutbäumen. '
          'Etwa 2.500 Männer verbringen dort zwei Wochen im Juli mit Theater, '
          'Vorträgen und viel Alkohol. Frauen dürfen nicht Mitglied sein.\n\n'
          'Die Feier mit der Eule heißt „Cremation of Care“, die Verbrennung '
          'der Sorge. Seit 1881 gibt es sie. Verbrannt wird eine Puppe, die '
          'für die Sorgen des Alltags steht. Das bestätigen auch Reporter, '
          'die sich eingeschlichen haben. Jon Ronson, der 2000 mit Alex Jones '
          'dort war, sah kein Opfer, sondern gealterte Studenten beim Feiern. '
          'Der Club hat das Motto, dass Geschäfte draußen bleiben. Dass sich '
          'daran nicht jeder hält, schreiben sogar wohlwollende Beobachter. '
          'Gespräche über Geschäfte gebe es durchaus, nur eben im kleinen '
          'Kreis. Eine Liste der Gäste veröffentlicht der Club nicht, '
          'einzelne Listen sind aber durchgesickert.',
      titelbild: AktenBild(
        datei: 'akten/eliten_8.webp',
        breite: 1148,
        hoehe: 812,
        text: 'Mitglieder des Bohemian Club bei einem Frühlingstreffen im '
            'Mammutwald.',
        herkunft: 'Brianhama, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Bohemian_Grove_Members_During_Spring_Jinx_Encampment.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Die Sorge wird verbrannt',
          'Der Ablauf ist inzwischen gut bekannt. Am ersten Abend bringt '
              'ein Fährmann eine Puppe über den See. Sie steht für „Care“, '
              'die Sorge. Vermummte Gestalten nehmen sie entgegen, legen sie '
              'auf einen Altar und zünden sie am Ende an. Der Fernsehmann '
              'Walter Cronkite lieh der Eule lange seine Stimme vom Band.\n\n'
              'Die Eule ist seit jeher das Zeichen des Clubs. Aus kleinen '
              'Theaterabenden wurde ab 1893 ein großes Schauspiel mit '
              'Druiden, Musik und Feuerwerk. Für Kritiker bleibt ein ungutes '
              'Gefühl. Warum, fragen sie, spielen gerade Menschen mit so viel '
              'Macht, dass sie sich von Sorge und Mitgefühl befreien? Der '
              'Club antwortet, es gehe um zwei Wochen ohne Büro. Beides kann '
              'man sehen, wenn man die alten Fotos betrachtet.',
          quellen: [_boCare, _boWiki],
          bilder: [
            AktenBild(
              datei: 'artikel/mat_018.webp',
              breite: 1216,
              hoehe: 854,
              text: 'Die Eulenfigur am See des Bohemian Grove.',
              herkunft: 'Aarkwilde, CC BY-SA 3.0, Wikimedia Commons',
              url: 'https://commons.wikimedia.org/wiki/File:Owl_Shrine.jpg',
            ),
            AktenBild(
              datei: 'akten/eliten_10.webp',
              breite: 997,
              hoehe: 587,
              text: 'Die „Cremation of Care“ auf einem Foto von 1907.',
              herkunft: 'Gabriel Moulin, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:1907_Cremation_of_Care.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die Bombe und der Kandidat',
          'Im September 1942 lag kein Fest an. Im Wald trafen sich Ernest '
              'Lawrence, Robert Oppenheimer und Mitglieder des S-1-Komitees. '
              'Das Komitee leitete die amerikanische Forschung an der '
              'Atombombe. Die beiden Physiker waren die Gastgeber. Kurz '
              'darauf übernahm die Armee das ganze Vorhaben, das heute als '
              'Manhattan-Projekt bekannt ist.\n\n'
              'Im Juli 1950 saßen Dwight Eisenhower und Richard Nixon hier '
              'als Gäste von Herbert Hoover beim Mittagessen, es war ihre '
              'erste Begegnung. Zwei Jahre später traten sie zusammen zur '
              'Wahl an. Ein Foto von 1967 zeigt Nixon mit Ronald Reagan an '
              'einem Tisch im Lager, beide wurden später Präsident. Ein '
              'Beschluss ist nirgends überliefert. Aber ganz so sorgenfrei '
              'war der Wald dann doch nicht.',
          quellen: [_boAtom, _boWiki],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_11.webp',
              breite: 1024,
              hoehe: 767,
              text: 'Der Bohemian Grove von oben. Zwischen den Mammutbäumen '
                  'sind einzelne Dächer zu erkennen.',
              herkunft: 'Brianhama, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aerial_Image_of_Bohemian_Grove_Buildings.jpg',
            ),
            AktenBild(
              datei: 'akten/eliten_12.webp',
              breite: 1120,
              hoehe: 1400,
              text: 'Der frühere US-Präsident Herbert Hoover, 1958. In seinem '
                  'Lager lernten sich Eisenhower und Nixon 1950 kennen.',
              herkunft: 'Herbert Hoover Presidential Library, gemeinfrei',
              url:
                  'https://hoover.blogs.archives.gov/2025/09/17/hoover-on-liberalism/',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die sich hineinschlichen',
          '1980 begann die Aktivistin Mary Moore mit Protesten am Tor. '
              'Sie nannte sie „Auferstehung der Sorge“, denn sorglos sollten '
              'Mächtige gerade nicht sein. Im selben Sommer schlich sich der '
              'Reporter Rick Clogher als Arbeiter ein, sein Bericht erschien '
              'im Magazin Mother Jones. 1989 blieb Philip Weiss für das '
              'Magazin Spy sieben Tage lang. Er gab sich als Gast aus und '
              'beschrieb das Lagerleben aus nächster Nähe.\n\n'
              'Im Januar 2002 drang nachts ein bewaffneter Mann mit '
              'Totenkopfmaske ein und legte mehrere Feuer. Er nannte sich '
              '„Phantom Patriot“ und wurde festgenommen. Der Fall zeigt, wie '
              'gefährlich es werden kann, wenn aus einem Verdacht Gewissheit '
              'wird. Auch der Club selbst stand vor Gericht, dabei ging es '
              'darum, ob er Frauen als Angestellte ablehnen darf.',
          quellen: [_boWiki, _boSpook, _boClub],
        ),
        ...rundeBohemiangrove,
      ],
      stationen: [
        AktenStation(
          '1872',
          'Gründung des Bohemian Club in San Francisco.',
        ),
        AktenStation(
          '1878',
          'Erstes Sommerlager im Wald.',
        ),
        AktenStation(
          '1881',
          'Die „Cremation of Care“ wird zum ersten Mal gefeiert.',
        ),
        AktenStation(
          'September 1942',
          'Besprechung zum Atomprogramm im Wald.',
        ),
        AktenStation(
          'Juli 1950',
          'Eisenhower und Nixon treffen sich hier zum ersten Mal.',
        ),
        AktenStation(
          '15. Juli 2000',
          'Alex Jones und Jon Ronson filmen die Feier heimlich.',
        ),
        AktenStation(
          '2019',
          'Die Polizei des Bezirks beendet ihren bezahlten Dienst für das '
              'Lager.',
        ),
      ],
      offen: [
        'Was sagen aktive Politiker in den Vorträgen am See, das sie '
            'öffentlich nicht sagen?',
        'Warum gibt es keine Liste der Gäste, wenn doch alles harmlos ist?',
      ],
      quellen: [_boWiki, _boClub, _boCare, _boSpook, _boAtom],
    ),
    AktenThema(
      id: 'elitentreffen_trilateral',
      titel: 'Trilaterale Kommission: zu viel Demokratie?',
      zeit: 'seit 1973',
      kurz: 'Rockefeller, Brzezinski und drei Erdteile',
      frage: 'Wer entscheidet, wie viel Mitsprache gesund ist?',
      erzaehlt:
          '1973 holte der Bankier David Rockefeller Fachleute und Firmenchefs '
          'aus Nordamerika, Westeuropa und Japan an einen Tisch. Drei Jahre '
          'später zog ein wenig bekannter Erdnussfarmer aus Georgia ins Weiße '
          'Haus ein: Jimmy Carter, Mitglied der Kommission. Er brachte seinen '
          'Vizepräsidenten, seinen Außenminister, den Verteidigungsminister '
          'und den Sicherheitsberater aus demselben Kreis mit.\n\n'
          'Der konservative Senator Barry Goldwater schrieb 1980, die '
          'Kommission sei der geschickte Versuch, die vier Zentren der Macht '
          'zu übernehmen: Politik, Geld, Wissen und Kirche. Von der anderen '
          'Seite des Spektrums kam Noam Chomsky zu einem ähnlichen Urteil. Er '
          'verwies auf ein Buch der Kommission von 1975. Darin stehe schwarz '
          'auf weiß, dass zu viele Bürger mitreden wollten. Für beide war das '
          'kein Kaffeekränzchen, sondern ein Plan von oben. So kamen zwei '
          'Männer von ganz verschiedenen Seiten zu einem ähnlichen Verdacht.',
      unterlagen:
          'Die Kommission veröffentlicht Mitgliederlisten und Berichte. Sie '
          'hat über 390 Mitglieder aus drei Regionen und trifft sich einmal '
          'im Jahr. Wer ein öffentliches Amt antritt, soll nach den Regeln '
          'austreten. Beschlüsse, an die sich ein Staat halten müsste, kann '
          'sie nicht fassen. Ihre Berichte sind nichts als Vorschläge. Das '
          'erklärte Ziel sei, dass demokratische Staaten besser '
          'zusammenarbeiten.\n\n'
          'Dass so viele Mitglieder in Carters Regierung saßen, ist '
          'unbestritten. Historiker erklären das damit, dass Carter als '
          'Gouverneur kaum Außenpolitik kannte und dort seine Fachleute fand. '
          'Sein Sicherheitsberater Zbigniew Brzezinski hatte die Kommission '
          'mit aufgebaut. Auch das umstrittene Buch ist echt und frei lesbar. '
          'Es heißt „The Crisis of Democracy“. Im Mai 1975 wurde es bei einer '
          'Sitzung in Kyoto besprochen. Im Vorwort steht, dass die drei '
          'Autoren nur für sich selbst sprechen, nicht für die Kommission.',
      titelbild: AktenBild(
        datei: 'akten/eliten_13.webp',
        breite: 1072,
        hoehe: 1400,
        text: 'David Rockefeller 1984. Der Bankier gründete die Trilaterale '
            'Kommission.',
        herkunft: 'Bernard Gotfryd, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:David_Rockefeller,_1984_(cropped)_(2).jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Drei Erdteile, ein Tisch',
          'Rockefeller hatte die Idee zuerst bei Bilderberg vorgetragen. '
              'Er wollte Japan dazuholen, denn das Land war zur '
              'Wirtschaftsmacht geworden. Bilderberg lehnte ab. Also gründete '
              'er im Juli 1973 kurzerhand einen eigenen Kreis. Brzezinski, '
              'damals Professor an der Columbia University, wurde der erste '
              'Direktor.\n\n'
              'Das erste Treffen des Führungsausschusses fand schon im '
              'Oktober 1973 in Tokio statt, wenige Monate später. Heute '
              'gehören auch Menschen aus Südostasien und China dazu. '
              'Vorsitzende waren zuletzt der frühere Chef der Europäischen '
              'Zentralbank Jean-Claude Trichet, die Amerikanerin Meghan '
              'O\'Sullivan und der Japaner Takeshi Niinami. Jede der drei '
              'Regionen hat ein eigenes Büro: in Tokio, Paris und Washington.',
          quellen: [_trOwn, _trWiki],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_14.webp',
              breite: 1280,
              hoehe: 852,
              text: 'Zbigniew Brzezinski, erster Direktor der Kommission, beim '
                  'Schach mit Menachem Begin in Camp David 1978.',
              herkunft:
                  'Unbekannter Fotograf, Weißes Haus, gemeinfrei, Wikimedia '
                  'Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Begin_Brzezinski_Camp_David_Chess.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Das Buch, das alle zitieren',
          '1975 erschien der Bericht über die Regierbarkeit der '
              'Demokratien. Drei Professoren schrieben je einen Teil: Michel '
              'Crozier über Europa, Samuel Huntington über die USA und Joji '
              'Watanuki über Japan. Huntington blickte auf die 1960er Jahre '
              'zurück, auf Proteste, Bürgerrechte und den Streit um Vietnam. '
              'Die Probleme kämen, schrieb er, von einem Überschuss an '
              'Demokratie.\n\n'
              'Seine Folgerung: Eine Demokratie arbeite besser, wenn einige '
              'Gruppen sich nicht so stark beteiligten. Er räumte ein, dass '
              'dies ungerecht sei. Für Kritiker ist das die offenste Stelle, '
              'die je aus so einem Kreis nach außen drang. Seine Verteidiger '
              'sagen, er habe eine Diagnose gestellt und keinen Befehl '
              'gegeben. Lies am besten selbst, der ganze Text ist frei im '
              'Internet.',
          quellen: [_trBuch, _trKri],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_15.webp',
              breite: 1024,
              hoehe: 721,
              text: 'Samuel Huntington. Er schrieb den Teil über die USA im '
                  'Bericht von 1975.',
              herkunft: 'World Economic Forum, CC BY-SA 2.0, Flickr',
              url:
                  'https://www.flickr.com/photos/worldeconomicforum/3142723130/',
            ),
          ],
        ),
        AktenAbschnitt(
          'Carter und seine Leute',
          'Der Ökonom Antony Sutton zählte Ende der 1970er Jahre die '
              'Namen aus und nannte die Kommission einen Club reicher Männer. '
              'Interessant ist, was er dazu schrieb: Eine heimliche '
              'Verabredung sei das gerade nicht. Die Mitgliederliste sei '
              'völlig öffentlich, es koste nur eine Briefmarke, sie zu '
              'bekommen.\n\n'
              'Im Wahlkampf 1980 wurde die Nähe zu Rockefeller zum Vorwurf, '
              'auch innerhalb der Republikaner. Danach ist es ruhiger '
              'geworden. Die Kommission tagt weiter, mal in Europa, mal in '
              'Asien, mal in Amerika, und kaum eine Zeitung berichtet '
              'darüber. Wer wissen will, wer dazugehört, findet die Namen auf '
              'der eigenen Internetseite. Doch die Frage von 1975 kehrt mit '
              'jeder Krise zurück: Stören zu viele Stimmen, oder fehlen sie?',
          quellen: [_trWiki],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_16.webp',
              breite: 960,
              hoehe: 1400,
              text: 'Außenminister Cyrus Vance und Sicherheitsberater Zbigniew '
                  'Brzezinski, 1977. Beide kamen wie Präsident Carter aus der '
                  'Kommission.',
              herkunft: 'Unbekannter Fotograf, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Secretary_of_State_Cyrus_Vance_and_National_Security_Council_Advisor_Zbigniew_Brzezinski._-_NARA_-_175514.tif',
            ),
          ],
        ),
      ],
      stationen: [
        AktenStation(
          'Juli 1973',
          'David Rockefeller und Zbigniew Brzezinski gründen die Kommission.',
        ),
        AktenStation(
          'Oktober 1973',
          'Der Führungsausschuss trifft sich in Tokio.',
        ),
        AktenStation(
          '1975',
          'Der Bericht „The Crisis of Democracy“ erscheint.',
        ),
        AktenStation(
          'Januar 1977',
          'Mit Jimmy Carter wird ein Mitglied US-Präsident.',
        ),
        AktenStation(
          '1980',
          'Barry Goldwater greift die Kommission in seinem Buch an.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Samuel Huntington',
          rolle: 'Professor in Harvard, Bericht an die Kommission',
          wann: '1975',
          text: 'Nötig ist stattdessen ein größeres Maß an Mäßigung in der '
              'Demokratie.',
          original: 'Needed, instead, is a greater degree of moderation in '
              'democracy.',
          quelle: _trBuch,
        ),
        AktenZeuge(
          name: 'Barry Goldwater',
          rolle: 'Senator, in seinem Buch „With No Apologies“',
          wann: '1980',
          text: 'Ein geschickter, abgestimmter Versuch, die vier Zentren der '
              'Macht zu übernehmen und zu bündeln.',
          original: 'a skillful, coordinated effort to seize control and '
              'consolidate the four centers of power',
          quelle: _trWiki,
        ),
      ],
      offen: [
        'Wie viel von Carters Außenpolitik entstand schon in den Papieren '
            'der Kommission?',
        'Wer soll entscheiden, wann eine Demokratie zu viel Beteiligung hat?',
      ],
      quellen: [_trOwn, _trWiki, _trBuch, _trKri],
    ),
    AktenThema(
      id: 'elitentreffen_cfr',
      titel: 'Council on Foreign Relations: das Vorzimmer der Macht',
      zeit: 'seit 1921',
      kurz: 'Der Club, aus dem Außenminister kommen',
      frage: 'Berät er die Regierung, oder stellt er sie?',
      erzaehlt:
          'An der Ecke Park Avenue und 68. Straße steht ein elegantes altes '
          'Stadthaus aus hellem Kalkstein. Wer hier Mitglied ist, wird oft '
          'Minister, General oder Bankchef. Die Autoren Laurence Shoup und '
          'William Minter nannten den Council 1977 die Denkfabrik eines '
          'Imperiums. Präsidenten kämen und gingen, der Council bleibe, und '
          'mit ihm die Linie der Außenpolitik, egal welche Partei gerade '
          'regiert.\n\n'
          'Die Seite Swiss Policy Research geht weiter. Sie zeigt in '
          'Schaubildern, wie Mitglieder des Council in Regierungen, Banken, '
          'Rüstungsfirmen und großen Medien sitzen. Daraus entstehe eine '
          'gemeinsame Sicht auf die Welt, ohne dass jemand jemals einen '
          'Befehl geben müsse. Als Beleg dient ihnen auch ein Mann aus dem '
          'Inneren: Der Ombudsmann der Washington Post, Richard Harwood, '
          'schrieb, diese Mitglieder seien am ehesten das, was in Amerika ein '
          'herrschendes Establishment ausmache. Er meinte das übrigens '
          'anerkennend.',
      unterlagen:
          'Der Council ist ein privater Verein mit rund 5.400 Mitgliedern. Er '
          'gibt die Zeitschrift Foreign Affairs heraus, veröffentlicht '
          'Studien und nennt seine Einnahmen und seine Firmenmitglieder. Er '
          'vertritt nach eigener Aussage keine gemeinsame Meinung. In seinen '
          'Reihen streiten Republikaner mit Demokraten, oft auch öffentlich '
          'in der eigenen Zeitschrift.\n\n'
          'Dass er eine Drehscheibe für Personal ist, bestreitet kaum jemand. '
          'Eine kritische Studie zählte 502 hohe Beamte aus den Jahren 1945 '
          'bis 1972, mehr als die Hälfte waren Mitglieder. Belegt ist auch, '
          'dass der Council im Zweiten Weltkrieg geheime Planungen für das '
          'Außenministerium schrieb. Umstritten ist die Deutung. Die einen '
          'sehen eine steuernde Macht, die anderen sagen, dass sich in einem '
          'Fachclub eben Fachleute treffen. In einer eigenen Rückschau betont '
          'der Council, seine Mitglieder hätten bei den meisten großen Fragen '
          'auf beiden Seiten gestanden.',
      titelbild: AktenBild(
        datei: 'artikel/mat_027.webp',
        breite: 1216,
        hoehe: 912,
        text: 'Das Harold Pratt House an der Park Avenue in New York, Sitz des '
            'Council on Foreign Relations.',
        herkunft: 'Gryffindor, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Harold_Pratt_House_004.JPG',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Die Untersuchung',
          'Im September 1917 bat Präsident Woodrow Wilson seinen '
              'Vertrauten Edward House, still eine Gruppe von Gelehrten zu '
              'sammeln. Sie sollten den Frieden planen, während der Krieg '
              'noch lief. Rund 150 Fachleute arbeiteten in New York an über '
              '2.000 Papieren und Karten. Der junge Journalist Walter '
              'Lippmann war dabei. Man nannte die Gruppe schlicht „The '
              'Inquiry“, die Untersuchung.\n\n'
              'In Paris trafen sich einige von ihnen am 30. Mai 1919 mit '
              'britischen Kollegen im Hotel Majestic. Sie wollten ein '
              'gemeinsames Institut. Daraus wurden zwei: in London das '
              'Chatham House, in New York 1921 der Council. Bankiers und '
              'Anwälte gaben das Geld, Professoren das Wissen. Von Anfang an '
              'saßen damit Wirtschaft und Politik im selben Raum.',
          quellen: [_cfWiki],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_18.webp',
              breite: 696,
              hoehe: 1024,
              text: 'Edward M. House, Berater von Präsident Wilson. Er stellte '
                  '1917 die Gruppe „The Inquiry“ zusammen.',
              herkunft: 'Bain News Service, gemeinfrei, Library of Congress',
              url: 'https://www.loc.gov/pictures/item/2014700618/',
            ),
          ],
        ),
        AktenAbschnitt(
          'Geheime Pläne für die Nachkriegszeit',
          'Kurz nach Kriegsbeginn 1939 bot der Council dem '
              'Außenministerium seine Hilfe an. Das Projekt hieß „War and '
              'Peace Studies“. Die Rockefeller-Stiftung zahlte fast 350.000 '
              'Dollar. Bis 1945 entstanden 682 Denkschriften. Sie waren als '
              'geheim eingestuft und gingen nur an die zuständigen Stellen '
              'der Regierung.\n\n'
              'Mehr als hundert Männer arbeiteten daran, unter ihnen Allen '
              'Dulles, der spätere Chef der CIA. Sie überlegten, welchen Raum '
              'die USA nach dem Krieg wirtschaftlich brauchten und wie eine '
              'Organisation der Völker aussehen könnte. Kritiker sehen darin '
              'die Geburtsurkunde der amerikanischen Weltmacht. Wie viel von '
              'den Papieren wirklich zu Politik wurde, ist unter Historikern '
              'umstritten. Ab 1942 saßen Mitarbeiter des Projekts jedenfalls '
              'direkt im Außenministerium.',
          quellen: [_cfWar, _cfWiki],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_19.webp',
              breite: 1024,
              hoehe: 810,
              text: 'Der Geograf Isaiah Bowman (Mitte) 1939 mit Außenminister '
                  'Cordell Hull (links) und Sumner Welles. Er leitete eine '
                  'Arbeitsgruppe der Kriegs- und Friedensstudien.',
              herkunft: 'Harris & Ewing, gemeinfrei, Library of Congress',
              url: 'https://www.loc.gov/pictures/item/2016876580/',
            ),
          ],
        ),
        AktenAbschnitt(
          'Ein Aufsatz mit dem Buchstaben X',
          'Im Juli 1947 erschien in Foreign Affairs ein Artikel, der nur '
              'mit einem X gezeichnet war. Geschrieben hatte ihn der Diplomat '
              'George Kennan. Er riet, die Sowjetunion geduldig und fest '
              'einzudämmen. Das Wort Eindämmung wurde zur Leitlinie der USA '
              'für mehr als vierzig Jahre.\n\n'
              'Zehn Jahre später machte eine Studiengruppe des Council einen '
              'jungen Professor bekannt. Er hieß Henry Kissinger und schrieb '
              'über Atomwaffen und Außenpolitik. Das Buch wurde ein Erfolg, '
              'Kissinger ein Machtmensch. An solchen Beispielen lässt sich '
              'gut sehen, wie der Club wirkt: nicht durch Befehle, sondern '
              'indem er Ideen und Köpfe nach vorn bringt. Wer nie eingeladen '
              'wird, dessen Ideen haben es schwerer. Das ist die leisere und '
              'vielleicht wichtigere Kritik.',
          quellen: [_cfKen, _cfWiki],
        ),
      ],
      stationen: [
        AktenStation(
          '1917',
          '„The Inquiry“ plant heimlich den Frieden.',
        ),
        AktenStation(
          '1921',
          'Der Council on Foreign Relations wird in New York gegründet.',
        ),
        AktenStation(
          '1939 bis 1945',
          'Die geheimen Kriegs- und Friedensstudien entstehen.',
        ),
        AktenStation(
          'Juli 1947',
          'Der Aufsatz von „X“ prägt den Kalten Krieg.',
        ),
        AktenStation(
          '1977',
          'Shoup und Minter veröffentlichen ihre kritische Studie.',
        ),
      ],
      geld: 'Nach eigenen Angaben stammen 29 Prozent der Einnahmen aus dem '
          'Vermögen, 18 Prozent aus Spenden und 7 Prozent aus Beiträgen von '
          'Firmen. Die geheimen Kriegsstudien bezahlte die '
          'Rockefeller-Stiftung.',
      offen: [
        'Welche Denkschriften von 1939 bis 1945 wurden wirklich zur Politik?',
        'Warum nennen Medien selten, dass ein befragter Fachmann Mitglied ist?',
      ],
      quellen: [_cfWiki, _cfWar, _cfGeld, _cfKen, _biSwp],
    ),
    AktenThema(
      id: 'elitentreffen_cercle',
      titel: 'Le Cercle: der Club, den kaum jemand kennt',
      zeit: 'seit den 1950er Jahren',
      kurz: 'Politiker, Bankiers und Geheimdienstler',
      frage: 'Warum schweigen selbst seine Vorsitzenden?',
      erzaehlt:
          'Bilderberg hat inzwischen eine Internetseite, Le Cercle hat bis '
          'heute keine Öffentlichkeit. Zweimal im Jahr treffen sich '
          'Politiker, Bankiers, Militärs und Geheimdienstleute, mal in '
          'Washington, mal anderswo. Der Forscher David Teacher hat dem Kreis '
          'ein ganzes Buch mit dem Titel „Rogue Agents“ gewidmet. Er '
          'beschreibt ihn als verborgenes Netz, das im Kalten Krieg rechte '
          'Politiker in Westeuropa an die Macht bringen wollte.\n\n'
          'Wikispooks hält Le Cercle für geheimer und gefährlicher als '
          'Bilderberg, weil hier vor allem Leute aus den Diensten sitzen. Der '
          'britische Abgeordnete Alan Clark notierte in seinem Tagebuch, die '
          'CIA bezahle den Club. Und 2021 berichtete die Plattform '
          'Declassified UK, zwei britische Abgeordnete hätten den Vorsitz '
          'geführt, ohne ihn dem Parlament zu melden. Beide saßen damals im '
          'Ausschuss für Außenpolitik. Warum sagt man so etwas nicht, fragen '
          'Kritiker, wenn doch nichts dabei ist?',
      unterlagen:
          'Dass es den Kreis gibt, ist unbestritten. Er entstand in den '
          '1950er oder 1960er Jahren um den früheren französischen '
          'Regierungschef Antoine Pinay und den Anwalt Jean Violet, der für '
          'den französischen Geheimdienst arbeitete. Dabei waren auch Konrad '
          'Adenauer und Franz Josef Strauß. Teilnehmerlisten und Protokolle '
          'werden nicht veröffentlicht. Zuerst ging es um die Versöhnung '
          'zwischen Frankreich und Deutschland und um den Kampf gegen den '
          'Kommunismus.\n\n'
          '1980 druckte der Spiegel Auszüge aus Notizen des bayerischen '
          'Verfassungsschützers Hans Langemann. Dadurch wurde bekannt, dass '
          'der britische Publizist Brian Crozier Einfluss auf Wahlen nehmen '
          'wollte. Ob seine Pläne den ganzen Kreis banden, ist offen. '
          'Teilnehmer beschreiben Le Cercle als Gesprächsrunde ohne '
          'Beschlüsse. Eine eigene Darstellung, die man prüfen könnte, hat '
          'der Club nie veröffentlicht. Das macht es Kritikern und '
          'Verteidigern gleich schwer.',
      titelbild: AktenBild(
        datei: 'akten/eliten_20.webp',
        breite: 1280,
        hoehe: 968,
        text:
            'Antoine Pinay und Konrad Adenauer 1955 in Bonn. Beide gelten als '
            'Männer der ersten Stunde.',
        herkunft:
            'Irwin Tress, International News Photo, gemeinfrei, Wikimedia '
            'Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Antoine_Pinay_and_Konrad_Adenauer_1955.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Pinay, Violet und der Anfang',
          'Jean Violet war Anwalt in Paris und verkehrte in höchsten '
              'Kreisen. Der italienische Industrielle Carlo Pesenti gab Geld. '
              'Man traf sich anfangs mit höchstens zwanzig Leuten, so blieb '
              'jedes Wort im Raum. Wann genau es begann, darüber streiten die '
              'Quellen: Manche nennen 1952 oder 1953, der Historiker Johannes '
              'Großmann hält die Mitte der 1960er Jahre für '
              'wahrscheinlicher.\n\n'
              '1967 kam als erster Amerikaner David Rockefeller dazu, später '
              'auch Henry Kissinger. Strauß war für viele der '
              'Hoffnungsträger, er sollte Bundeskanzler werden. Seine Freunde '
              'organisierten Artikel, Reisen und Kontakte. Das ist zunächst '
              'nichts Verbotenes. Heikel wird es dort, wo Mitarbeiter von '
              'Geheimdiensten in ihrer Freizeit Politik machen.',
          quellen: [_ceDe, _ceEn],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_21.webp',
              breite: 900,
              hoehe: 1400,
              text: 'Antoine Pinay 1952, damals französischer Regierungschef. '
                  'Nach ihm hieß der Kreis zuerst Cercle Pinay.',
              herkunft: 'Unbekannter Fotograf (Central Press), gemeinfrei, '
                  'Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Antoine_Pinay_1952.jpg',
            ),
            AktenBild(
              datei: 'akten/eliten_22.webp',
              breite: 1280,
              hoehe: 1286,
              text: 'Franz Josef Strauß (mit verschränkten Armen) 1963 bei '
                  'einem Besuch in Israel. Der CSU-Chef gehörte zum Umfeld '
                  'des Kreises.',
              herkunft: 'Boris Carmi, CC BY 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/Datei:Franz_Josef_Strau%C3%9F_visit_to_Israel_(997009764682105171).jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Croziers Arbeitspapier',
          'Im Herbst 1979 schrieb Brian Crozier ein Papier für den Kreis. '
              'Er war Journalist und hatte beste Kontakte zu westlichen '
              'Geheimdiensten. In dem Text freute er sich, dass mit Margaret '
              'Thatcher ein Ziel erreicht sei. Dann listete er weitere Mittel '
              'auf: verdeckte Geldgeschäfte für politische Zwecke, '
              'internationale Kampagnen gegen unliebsame Personen und ein '
              'privater Nachrichtendienst.\n\n'
              'Notizen über solche Pläne landeten beim bayerischen '
              'Verfassungsschutz und von dort in der Presse. Crozier schrieb '
              'später selbst ein Buch über seine Arbeit und stand zu vielem '
              'davon. Aus seiner Sicht wehrte er sich gegen die Sowjetunion, '
              'die im Westen ebenfalls heimlich zahlte und Stimmung machte. '
              'Für Kritiker beweist der Text, dass sich Private hier '
              'Werkzeuge anmaßten, die nicht einmal Regierungen offen '
              'benutzen dürfen.',
          quellen: [_ceEn, _cePow],
        ),
        AktenAbschnitt(
          'Vorsitzende im Unterhaus',
          'Ab den 1980er Jahren führten Briten den Kreis: erst Crozier, '
              'dann der Abgeordnete Julian Amery, später Jonathan Aitken. '
              'Aitken war gleichzeitig Minister und musste zurücktreten. Er '
              'hatte vor Gericht über eine Hotelrechnung gelogen, die ein '
              'saudischer Geschäftspartner bezahlt hatte. Dafür kam er 1999 '
              'wegen Meineids ins Gefängnis. In den Zeitungen fiel dabei auch '
              'der Name Le Cercle.\n\n'
              'Danach wurde es wieder still, bis 2021 eine Recherche die '
              'Reihe der Vorsitzenden nannte. Darunter waren Rory Stewart und '
              'Nadhim Zahawi. Ein Gesetz haben sie nach allem, was bekannt '
              'ist, nicht gebrochen. Doch gerade wer Außenminister '
              'kontrollieren soll, sollte sagen, mit wem er sich hinter '
              'verschlossenen Türen trifft, meinen die Kritiker. Der Club '
              'selbst hat keine Internetseite und keine Pressestelle, die man '
              'fragen könnte.',
          quellen: [_ceEn, _ceAit, _ceSpook],
          bilder: [
            AktenBild(
              datei: 'akten/eliten_23.webp',
              breite: 1050,
              hoehe: 1400,
              text: 'Der frühere britische Minister Rory Stewart. Er war 2013 '
                  'bis 2014 Vorsitzender von Le Cercle.',
              herkunft: 'Chris McAndrew, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Official_portrait_of_Rory_Stewart_crop_2.jpg',
            ),
          ],
        ),
        ...rundeLecercle,
      ],
      stationen: [
        AktenStation(
          '1950er Jahre',
          'Pinay, Violet, Adenauer und andere beginnen mit vertraulichen '
              'Treffen.',
        ),
        AktenStation(
          '1971',
          'Jean Violet übernimmt den Vorsitz.',
        ),
        AktenStation(
          '1979',
          'Croziers Papier nennt verdeckte Mittel für politische Ziele.',
        ),
        AktenStation(
          '1980',
          'Der Spiegel berichtet über den Kreis.',
        ),
        AktenStation(
          '1993 bis 1996',
          'Jonathan Aitken führt Le Cercle.',
        ),
        AktenStation(
          '2021',
          'Declassified UK nennt die Namen der letzten Vorsitzenden.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Brian Crozier',
          rolle: 'Vorsitzender 1980 bis 1985, Auszug aus seinem Arbeitspapier',
          wann: '1979',
          text: 'Verdeckte Geldgeschäfte für politische Ziele.',
          original: 'Undercover financial transactions for political aims',
          quelle: _ceEn,
        ),
      ],
      geld: 'Am Anfang zahlte der italienische Unternehmer Carlo Pesenti. Der '
          'britische Politiker Alan Clark schrieb in seinem Tagebuch, das '
          'Geld komme von der CIA. Der Club hat sich dazu nie geäußert.',
      offen: [
        'Wer bezahlt die Treffen heute?',
        'Welche von Croziers Plänen wurden wirklich ausgeführt?',
        'Wer führt den Kreis seit 2018?',
      ],
      quellen: [_ceDe, _ceEn, _ceSpook, _cePow, _ceAit],
    ),
    akteWeltordnung,
  ],
);
