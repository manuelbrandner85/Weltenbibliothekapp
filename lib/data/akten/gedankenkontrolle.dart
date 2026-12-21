import 'akten_modell.dart';

const _mkNsa = AktenQuelle(
  'National Security Archive: CIA-Versuche zur Verhaltenskontrolle, 2024',
  'https://nsarchive.gwu.edu/briefing-book/dnsa-intelligence/2024-12-23/cia-behavior-control-experiments-focus-new-scholarly',
);

const _mkWiki = AktenQuelle(
  'Wikipedia (englisch): Project MKUltra',
  'https://en.wikipedia.org/wiki/Project_MKUltra',
);

const _mkSen = AktenQuelle(
  'US-Senat, Church-Ausschuss: Abschlussbericht, Buch I, 1976',
  'https://archive.org/stream/finalreportofsel01unit/finalreportofsel01unit_djvu.txt',
);

const _mkWho = AktenQuelle(
  'WhoWhatWhy, Russ Baker: LSD and MK-ULTRA',
  'https://whowhatwhy.org/politics/government-integrity/classic-us-government-experiments-americans-lsd-mk-ultra/',
);

const _moCam = AktenQuelle(
  'Wikipedia (englisch): Donald Ewen Cameron',
  'https://en.wikipedia.org/wiki/Donald_Ewen_Cameron',
);

const _moWiki = AktenQuelle(
  'Wikipedia (englisch): Montreal experiments',
  'https://en.wikipedia.org/wiki/Montreal_experiments',
);

const _moOrl = AktenQuelle(
  'Wikipedia (englisch): David Orlikow',
  'https://en.wikipedia.org/wiki/David_Orlikow',
);

const _moCbc = AktenQuelle(
  'CBC News: Kanada entschädigt die Tochter eines Opfers, 2017',
  'https://www.cbc.ca/news/canada/after-60-years-ottawa-compensates-cia-brainwashing-1.4373590',
);

const _moGag = AktenQuelle(
  'CBC News: Streit um das Schweigegebot, 2017',
  'https://www.cbc.ca/news/canada/trudeau-government-gag-order-mk-ultra-1.4448933',
);

const _moAll = AktenQuelle(
  'Wikipedia (englisch): Allan Memorial Institute',
  'https://en.wikipedia.org/wiki/Allan_Memorial_Institute',
);

const _olWiki = AktenQuelle(
  'Wikipedia (englisch): Frank Olson',
  'https://en.wikipedia.org/wiki/Frank_Olson',
);

const _olGua = AktenQuelle(
  'The Guardian, Stephen Kinzer: From mind control to murder?, 2019',
  'https://www.theguardian.com/us-news/2019/sep/06/from-mind-control-to-murder-how-a-deadly-fall-revealed-the-cias-darkest-secrets',
);

const _deSa = AktenQuelle(
  'Scientific American, John Horgan: Tribute to Jose Delgado',
  'https://www.scientificamerican.com/blog/cross-check/tribute-to-jose-delgado-legendary-and-slightly-scary-pioneer-of-mind-control/',
);

const _deWiki = AktenQuelle(
  'Wikipedia (englisch): José Manuel Rodríguez Delgado',
  'https://en.wikipedia.org/wiki/José_Manuel_Rodríguez_Delgado',
);

const _deDbs = AktenQuelle(
  'Wikipedia (englisch): Deep brain stimulation',
  'https://en.wikipedia.org/wiki/Deep_brain_stimulation',
);

const _mnObr = AktenQuelle(
  'Wikipedia (englisch): Cathy O\'Brien',
  'https://en.wikipedia.org/wiki/Cathy_O\'Brien_(conspiracy_theorist)',
);

const _mnSpr = AktenQuelle(
  'Wikipedia (englisch): Fritz Springmeier',
  'https://en.wikipedia.org/wiki/Fritz_Springmeier',
);

const _mnWeb = AktenQuelle(
  'Eigene Seite von Cathy O\'Brien und Mark Phillips',
  'https://trance-formation.com/',
);

const _mnPan = AktenQuelle(
  'Wikipedia (englisch): Satanic panic',
  'https://en.wikipedia.org/wiki/Satanic_panic',
);

const _mnLan = AktenQuelle(
  'US-Justizministerium: Kenneth Lannings Leitfaden für Ermittler, 1992',
  'https://www.ojp.gov/ncjrs/virtual-library/abstracts/investigators-guide-allegations-ritual-child-abuse',
);

const _cxWhite = AktenQuelle(
  'Wikipedia (englisch): George Hunter White',
  'https://en.wikipedia.org/wiki/George_Hunter_White',
);

const _cxWiki = AktenQuelle(
  'Wikipedia (englisch): Operation Midnight Climax',
  'https://en.wikipedia.org/wiki/Operation_Midnight_Climax',
);

/// Programmes that tried to steer the human mind, and the files that survived.
const gedankenkontrolleBereich = AktenBereich(
  id: 'gedankenkontrolle',
  titel: 'Gedankenkontrolle',
  kurz: 'Der Griff nach dem menschlichen Willen',
  einleitung:
      'Drogen im Glas, Tonbänder unter dem Kopfkissen, Elektroden im Gehirn: '
      'Hier liest du, was Geheimdienste und Forscher versucht haben, was '
      'Betroffene erzählen und was die geretteten Akten davon bestätigen.',
  foto: 'assets/images/tools/materie_manipulation.webp',
  hinweis:
      'Den Überblick über MKUltra findest du bei der Massenlenkung, die '
      'Zersetzung durch die Stasi im Bereich Deutschland. Einige Texte '
      'handeln von Missbrauch und seelischer Gewalt. Wenn dich das belastet: '
      'Die Telefonseelsorge ist unter 0800 1110111 rund um die Uhr kostenlos '
      'da.',
  themen: [
    AktenThema(
      id: 'gedankenkontrolle_unterprojekte',
      titel: '149 Unterprojekte: was in den Kisten lag',
      zeit: '1950 bis 1973',
      kurz: 'Kliniken, Gefängnisse und Stiftungen als Tarnung',
      frage: 'Wer wusste, für wen er da forschte?',
      erzaehlt:
          'Der Autor John Marks und später der Journalist Stephen Kinzer '
          'beschreiben MKUltra als das größte Menschenexperiment eines '
          'westlichen Geheimdienstes. Nicht in Folterkellern habe es '
          'stattgefunden, sondern dort, wo Menschen Hilfe suchten: in '
          'Universitätskliniken, Suchtstationen und Gefängnissen. Die Ärzte '
          'trugen weiße Kittel, die Rechnung ging an eine Stiftung mit '
          'freundlichem Namen, und bezahlt hat am Ende die CIA.\n\n'
          'Kritiker sind überzeugt, dass wir nur einen Bruchteil kennen. 1973 '
          'ließ CIA-Chef Richard Helms die Akten vernichten. Was heute '
          'bekannt ist, stammt aus sieben Kisten mit Rechnungen, die jemand '
          'übersehen hatte. Wenn schon die Quittungen so etwas zeigen, fragen '
          'sie, was stand dann in den Protokollen? Kinzer zieht außerdem eine '
          'Linie bis in die Gegenwart: Aus diesen Versuchen seien '
          'Verhörmethoden geworden, die später in Vietnam, in Lateinamerika '
          'und in Guantanamo wieder auftauchten.',
      unterlagen:
          'Das National Security Archive hat 2024 mehr als 1.200 Dokumente '
          'geordnet veröffentlicht. Sie belegen 149 Unterprojekte. Viele '
          'liefen an bekannten Universitäten wie Cornell, Georgetown, Rutgers '
          'und Emory. Ein Papier von 1956 zeigt, wie der Leiter Sidney '
          'Gottlieb hohe Dosen LSD an Häftlingen in Atlanta genehmigte. Ein '
          'anderes handelt von einem Klinikneubau.\n\n'
          'Belegt ist auch, dass viele Beteiligte nicht wussten, woher das '
          'Geld kam. Gottlieb sagte 1983 unter Eid aus, eine der Stiftungen '
          'habe nur dazu gedient, die Rolle der CIA zu verdecken. Ob MKUltra '
          'sein Ziel erreichte, ist eine andere Frage. Die CIA erklärte '
          'später, eine zuverlässige Methode zur Steuerung von Menschen sei '
          'nie gefunden worden. Gottlieb selbst sah das bei seinem Abschied '
          'ähnlich. Vor ein Strafgericht kam niemand. Das National Security '
          'Archive spricht von fast völliger Straflosigkeit für unzählige '
          'Übergriffe über Jahrzehnte hinweg.',
      titelbild: AktenBild(
        datei: 'akten/gedanken_1.webp',
        breite: 1024,
        hoehe: 675,
        text:
            'Das Hauptquartier der CIA in Langley, Virginia. Von hier wurden '
            'Forscher in Kliniken und Gefängnissen bezahlt.',
        herkunft: 'Carol M. Highsmith, gemeinfrei, Library of Congress',
        url: 'https://www.loc.gov/pictures/item/2011633981/',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Krankenhausflügel für die CIA',
          'Der Krebsforscher Charles Geschickter leitete an der '
              'Georgetown University eine Stiftung. Durch sie floss Geld der '
              'CIA in Versuche mit Drogen und Verhalten. Als die Klinik einen '
              'Neubau plante, den Gorman Annex, bot Geschickter dem Dienst '
              'ein Geschäft an. Die CIA gab 375.000 Dollar, getarnt als '
              'Spende der Stiftung. Nach außen sah alles nach einem '
              'wohltätigen Zweck aus. In den Papieren des Dienstes heißt so '
              'eine Stiftung schlicht Zwischenstelle.\n\n'
              'Im Gegenzug sollte ein Sechstel des Gebäudes dem Dienst zur '
              'Verfügung stehen. Im Papier ist von einem „sicheren Haus im '
              'Krankenhaus“ die Rede. Geschickter bot dazu „menschliche '
              'Patienten und Freiwillige für Versuche“ an. Ob alles so '
              'umgesetzt wurde, ist aus den Akten nicht klar zu erkennen.',
          quellen: [_mkNsa],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_2.webp',
              breite: 1280,
              hoehe: 812,
              text:
                  'Das Universitätskrankenhaus der Georgetown University in '
                  'Washington. Für einen Anbau gab die CIA heimlich Geld.',
              herkunft: 'AgnosticPreachersKid, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Georgetown_University_Hospital_-_Washington,_D.C..jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die Häftlinge von Atlanta',
          'Carl Pfeiffer, Leiter der Pharmakologie an der Emory '
              'University, führte vier Unterprojekte. Seine Versuchspersonen '
              'waren Häftlinge im Bundesgefängnis von Atlanta und Jugendliche '
              'in einer Anstalt in New Jersey. Er suchte nach Mitteln, die '
              'einen Zustand wie bei einer Geisteskrankheit auslösen, und '
              'nach einem Gegenmittel für Verhöre.\n\n'
              'Im Vermerk von Gottlieb stehen sie als „normale menschliche '
              'Freiwillige“. Doch wie frei entscheidet jemand, der hinter '
              'Gittern sitzt? Dass die CIA dahinterstand, erfuhren sie nicht. '
              'Das National Security Archive schreibt, viele seien für ihr '
              'Leben gezeichnet gewesen. Einer der Teilnehmer in Atlanta war '
              'der spätere Bandenchef James „Whitey“ Bulger. Er schilderte '
              'seine Erlebnisse 2017 in einem Zeitungsbeitrag unter der '
              'Überschrift, wie die CIA ihn für Drogenversuche benutzt habe.',
          quellen: [_mkNsa, _mkWiki],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_3.webp',
              breite: 640,
              hoehe: 435,
              text:
                  'Der Eingang des Bundesgefängnisses in Atlanta auf einem '
                  'Foto um 1910. Hier nahmen Häftlinge an Versuchen mit LSD '
                  'teil.',
              herkunft:
                  'George Grantham Bain Collection, gemeinfrei, Library of '
                  'Congress',
              url: 'https://www.loc.gov/pictures/item/2002698072/',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die Stiftung für den guten Zweck',
          'Die Society for the Investigation of Human Ecology klang nach '
              'Wissenschaft und Menschenliebe. Gegründet hatte sie der '
              'Nervenarzt Harold Wolff vom Cornell Medical Center. Er hatte '
              'zuvor für CIA-Chef Allen Dulles untersucht, wie in China und '
              'der Sowjetunion Gefangene umgedreht wurden. Daraus wurde eine '
              'Geldleitung für Forscher in Nordamerika und Europa.\n\n'
              'Manche von ihnen arbeiteten an harmlosen Themen und dienten so '
              'als Tarnung für die anderen. Schon 1957 nannte der '
              'Generalinspekteur der CIA einige Projekte unethisch und '
              'unerlaubt. Von LSD an Ahnungslosen sagte man seinen Prüfern '
              'damals nichts. Darauf stieß erst 1963 ein Prüfer, eher '
              'zufällig, wie der Church-Ausschuss festhielt. Die Versuche an '
              'Ahnungslosen liefen also mindestens zehn Jahre, bevor im '
              'eigenen Haus jemand Stopp sagte.',
          quellen: [_mkNsa, _mkSen],
        ),
      ],
      stationen: [
        AktenStation(
          '1950',
          'Die CIA stellt Verhörteams mit Lügendetektor, Drogen und '
              'Hypnose auf.',
        ),
        AktenStation(
          'April 1953',
          'CIA-Chef Allen Dulles genehmigt MKUltra.',
        ),
        AktenStation(
          '1956',
          'Gottlieb unterschreibt für LSD-Versuche an Häftlingen in Atlanta.',
        ),
        AktenStation(
          '1963',
          'Der Generalinspekteur der CIA kritisiert das Programm scharf.',
        ),
        AktenStation(
          'Januar 1973',
          'Helms und Gottlieb lassen die Akten vernichten.',
        ),
        AktenStation(
          '1977',
          'Sieben vergessene Kisten mit Rechnungen tauchen auf.',
        ),
        AktenStation(
          '23. Dezember 2024',
          'Das National Security Archive veröffentlicht über 1.200 Dokumente.',
        ),
      ],
      wende: AktenWende(
        geleugnetWann: 'bis 1975',
        geleugnet:
            'Die CIA hielt das Programm geheim und vernichtete 1973 die '
            'Akten, sodass Nachfragen ins Leere liefen.',
        bestaetigtWann: '1975 bis 1977',
        bestaetigt:
            'Zwei Untersuchungen und die gefundenen Rechnungen zwingen die '
            'CIA zum Eingeständnis vor dem Senat.',
        quelle: _mkWiki,
      ),
      geld:
          '375.000 Dollar gab die CIA für den Klinikbau in Georgetown. '
          'Weiteres Geld lief über mindestens zwei Tarnstiftungen an '
          'Universitäten und Kliniken.',
      offen: [
        'Was stand in den Unterlagen, die 1973 vernichtet wurden?',
        'Wie viele Menschen waren Versuchspersonen, ohne es zu wissen?',
      ],
      quellen: [_mkNsa, _mkSen, _mkWiki, _mkWho],
    ),
    AktenThema(
      id: 'gedankenkontrolle_montreal',
      titel: 'Das Haus auf dem Hügel: Montreal',
      zeit: '1957 bis 1964',
      kurz: 'Gelöschte Erinnerungen in einer Klinik',
      frage: 'Kann man einen Menschen leeren und neu beschreiben?',
      erzaehlt:
          'Jean Steel war 33, fröhlich und voller Kraft. 1957 ging sie in das '
          'Allan Memorial Institute in Montreal, eine Klinik in einer alten '
          'Villa am Hang des Mont Royal. Ihre Tochter Alison erzählt, die '
          'Mutter sei nie wieder zurückgekommen, jedenfalls nicht als der '
          'Mensch, der sie gewesen war. Sie saß im Dunkeln und schrieb '
          'Zeichen an die Wände.\n\n'
          'Betroffene und ihre Familien sprechen von Gehirnwäsche im Auftrag '
          'der CIA. Der Chefarzt Ewen Cameron habe Kranke wochenlang in '
          'künstlichen Schlaf versetzt, sie mit Strom geschockt und ihnen '
          'dann über Lautsprecher immer wieder dieselben Sätze vorgespielt. '
          'Er wollte alte Muster löschen und neue einsetzen. Für viele ist '
          'Montreal der Beweis, dass es nicht bei Theorie blieb. Und sie '
          'werfen Kanada vor, bis heute mit Geld und Schweigeverträgen Ruhe '
          'zu kaufen, statt um Verzeihung zu bitten. Viele Angehörige '
          'erfuhren erst als Erwachsene, warum ihre Mutter oder ihr Vater so '
          'anders war als andere Eltern.',
      unterlagen:
          'Der Kern ist belegt. Cameron erhielt ab 1957 über eine '
          'Tarnstiftung 69.000 Dollar von der CIA, geführt als Unterprojekt '
          '68. Vom kanadischen Staat bekam seine Abteilung zwischen 1950 und '
          '1965 mehr als 500.000 Dollar. Er war kein Außenseiter, sondern '
          'Präsident der amerikanischen, der kanadischen und später der '
          'Weltvereinigung der Psychiater.\n\n'
          'Ob er wusste, dass die CIA mitzahlte, ist nicht geklärt. Manche '
          'Fachleute meinen, er hätte dieselben Versuche auch ohne dieses '
          'Geld gemacht. Ein Gutachten für die kanadische Regierung kam 1986 '
          'zu dem Schluss, die Behörden hätten nicht genau gewusst, was in '
          'der Klinik geschah. Die CIA einigte sich 1988 mit mehreren Klägern '
          'auf eine Zahlung. Kanada zahlte ab 1992 an 77 Menschen je 100.000 '
          'Dollar, aber ausdrücklich ohne ein Schuldeingeständnis. Camerons '
          'eigene Akten zu den Versuchen sind nicht erhalten. Vieles weiß man '
          'darum nur aus Berichten der Betroffenen und aus Prozessen.',
      titelbild: AktenBild(
        datei: 'akten/gedanken_4.webp',
        breite: 1280,
        hoehe: 960,
        text:
            'Ravenscrag in Montreal, die Villa des Reeders Hugh Allan. Hier '
            'war das Allan Memorial Institute untergebracht.',
        herkunft: 'Thomas1313, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Hugh_Allan_House_01.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Entmustern und neu besprechen',
          'Cameron nannte den ersten Schritt „Depatterning“, also '
              'Entmustern. Dafür nutzte er Schlafmittel, Lähmungsgift und '
              'Elektroschocks mit dem Dreißig- bis Vierzigfachen der üblichen '
              'Stärke. Manche lagen wochenlang im künstlichen Koma, in einem '
              'Fall drei Monate. Viele wussten danach nicht mehr, wer ihre '
              'Eltern waren. Manche mussten neu lernen, zur Toilette zu '
              'gehen.\n\n'
              'Der zweite Schritt hieß „Psychic Driving“. Vom Tonband liefen '
              'Geräusche oder kurze Botschaften in endloser Schleife. '
              'Aufgenommen waren die Menschen oft wegen Ängsten oder einer '
              'Niedergeschlagenheit nach einer Geburt. Niemand hatte ihnen '
              'gesagt, dass sie Teil eines Versuchs waren. Cameron beendete '
              'das Projekt plötzlich, Jahre vor dem Ablauf seines Vertrags. '
              'Er starb 1967. Vor Gericht musste er nie aussagen.',
          quellen: [_moCam, _moWiki],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_5.webp',
              breite: 1280,
              hoehe: 990,
              text:
                  'Ein Gerät für Elektroschocks aus der Mitte des 20. '
                  'Jahrhunderts. Cameron setzte Strom weit über das übliche '
                  'Maß hinaus ein.',
              herkunft: 'Nasko, CC0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Siemens_konvulsator_III_(ECT_machine).jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Val Orlikow klagt an',
          'Velma Orlikow, genannt Val, war Patientin im Allan Memorial '
              'Institute. Man gab ihr mehrmals LSD und ließ sie mit einem '
              'Tonband allein. Ihr Mann David saß als Abgeordneter im '
              'kanadischen Parlament. Als bekannt wurde, wer mitgezahlt '
              'hatte, zog Val Orlikow gegen die CIA vor Gericht. Andere '
              'Betroffene schlossen sich an.\n\n'
              'Das Verfahren brachte seltene Einblicke. 1983 musste Sidney '
              'Gottlieb, der Leiter von MKUltra, unter Eid Fragen '
              'beantworten. Das Protokoll liegt heute im National Security '
              'Archive. Dort erklärt er, eine Stiftung sei zwischengeschaltet '
              'worden, damit die Rolle der CIA nicht sichtbar werde. 1988 '
              'endete der Streit mit einem Vergleich. Jede Person erhielt '
              '67.000 Dollar. Förmlich entschuldigt hat sich der Dienst bis '
              'heute nicht.',
          quellen: [_mkNsa, _moWiki, _moOrl],
        ),
        AktenAbschnitt(
          'Schweigen gegen Geld',
          'Rund 250 weitere Menschen gingen in Kanada leer aus. Ihre '
              'Anträge lehnte man ab, weil sie nicht schwer genug geschädigt '
              'gewesen seien, zu spät kamen oder keine Krankenakten mehr '
              'vorlegen konnten. 2017 wurde bekannt, dass die Regierung in '
              'Ottawa der Tochter von Jean Steel 100.000 Dollar gezahlt '
              'hatte.\n\n'
              'Dafür musste Alison Steel unterschreiben, dass sie über die '
              'Einigung nicht spricht. Ihr Anwalt Alan Stein sagt, so bringe '
              'man die Opfer zum Schweigen. In mindestens fünf seiner Fälle '
              'habe der Staat das verlangt. Wären die Zahlungen bekannt '
              'geworden, hätten sich viel mehr Betroffene gemeldet. 2025 ließ '
              'ein Gericht in Québec eine Sammelklage zu. Sie steht für alle, '
              'die in der Klinik behandelt wurden, und für ihre Familien.',
          quellen: [_moCbc, _moGag],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_6.webp',
              breite: 1280,
              hoehe: 994,
              text:
                  'Das Allan Memorial Institute in Montreal, vom Hang aus '
                  'gesehen im Winter 2018.',
              herkunft: 'The Cosmonaut, CC BY-SA 2.5 ca, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Allan_Memorial_Institute.jpg',
            ),
          ],
        ),
      ],
      stationen: [
        AktenStation(
          '1953',
          'Cameron beschreibt seine Methode der ständigen Wiederholung.',
        ),
        AktenStation(
          '1957',
          'Die CIA beginnt, über eine Stiftung mitzuzahlen.',
        ),
        AktenStation(
          '1964',
          'Die Zahlungen der CIA enden.',
        ),
        AktenStation(
          '1977',
          'Der Zusammenhang mit MKUltra wird öffentlich.',
        ),
        AktenStation(
          '1988',
          'Die CIA einigt sich mit kanadischen Klägern.',
        ),
        AktenStation(
          '1992',
          'Kanada bietet Betroffenen je 100.000 Dollar an.',
        ),
        AktenStation(
          '2017',
          'Der geheime Vergleich mit Alison Steel wird bekannt.',
        ),
        AktenStation(
          '2025',
          'Ein Gericht in Québec lässt eine Sammelklage zu.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Alison Steel',
          rolle: 'Tochter der Patientin Jean Steel',
          wann: '2017',
          text:
              'Sie konnte nie wieder wirklich wie ein gesunder Mensch leben, '
              'wegen dem, was man ihr angetan hatte.',
          original:
              'She was never able to really function as a healthy human being '
              'because of what they did to her.',
          quelle: _moCbc,
        ),
      ],
      geld:
          '69.000 Dollar kamen von der CIA, über 500.000 Dollar vom '
          'kanadischen Staat. Entschädigt wurden 77 Menschen mit je 100.000 '
          'Dollar.',
      offen: [
        'Wusste Cameron, wer ihn bezahlte?',
        'Warum gibt es bis heute keine Entschuldigung der beiden Staaten?',
        'Was geschah mit Camerons Unterlagen nach seinem Tod?',
      ],
      quellen: [_moWiki, _moCam, _moCbc, _moGag, _moAll, _mkNsa],
    ),
    AktenThema(
      id: 'gedankenkontrolle_olson',
      titel: 'Frank Olson und das Fenster im zehnten Stock',
      zeit: '1953 bis heute',
      kurz: 'Ein Forscher stirbt neun Tage nach der Droge',
      frage: 'Sprang er, fiel er, oder wurde er gestoßen?',
      erzaehlt:
          'Frank Olson arbeitete in Fort Detrick an Biowaffen, die man '
          'versprühen kann. Nach Reisen zu geheimen Verhörorten in Europa sei '
          'er verändert zurückgekommen, erzählt sein Sohn Eric. Der Vater '
          'habe kündigen wollen. Er habe zu viel gesehen und zu viel gewusst. '
          'Dann kam ein Treffen in einer Hütte am See, ein Glas Likör mit '
          'LSD, und neun Tage später der Sturz aus einem Hotelfenster in New '
          'York.\n\n'
          'Eric Olson hat sein ganzes Leben der Frage gewidmet, was in jener '
          'Nacht geschah. Er ist überzeugt, dass sein Vater ermordet wurde. '
          'Der Reporter Seymour Hersh sagt in der Netflix-Serie „Wormwood“, '
          'ein Informant habe ihm das bestätigt, er könne die Quelle aber '
          'nicht nennen. Und der Nachtportier des Hotels meinte, in all den '
          'Jahren habe er nie erlebt, dass jemand im Dunkeln durch ein '
          'geschlossenes Fenster samt Rollo springt. Für den Sohn passt das '
          'alles zu einem Plan, nicht zu einem Unglück mit einer Droge.',
      unterlagen:
          'Zugegeben ist die Hälfte der Geschichte. 1975 stand im Bericht '
          'einer Kommission des Präsidenten ohne Namen, ein ziviler '
          'Mitarbeiter der Armee sei nach heimlich verabreichtem LSD in den '
          'Tod gestürzt. Die Familie erkannte ihn. Präsident Gerald Ford bat '
          'sie im Weißen Haus um Entschuldigung, der Kongress bewilligte '
          '750.000 Dollar. Offiziell gilt der Tod als Selbsttötung unter dem '
          'Einfluss der Droge.\n\n'
          '1994 ließ der Sohn den Leichnam noch einmal untersuchen. Der '
          'Gerichtsmediziner James Starrs fand eine Verletzung am Kopf, die '
          'nach Ansicht der meisten in seinem Team schon vor dem Sturz '
          'entstand. Einer widersprach. Starrs selbst nannte die Spuren einen '
          'deutlichen Hinweis auf ein Tötungsdelikt. Die Staatsanwaltschaft '
          'in New York prüfte den Fall ab 1996, sah aber zu wenig für eine '
          'Anklage gegen irgendjemanden. 2013 wies ein Bundesrichter die '
          'Klage der Söhne ab, weil der Vergleich von 1976 sie ausschloss.',
      titelbild: AktenBild(
        datei: 'akten/gedanken_7.webp',
        breite: 1017,
        hoehe: 1400,
        text:
            'Das frühere Hotel Statler in New York, später Hotel '
            'Pennsylvania. Hier starb Frank Olson in der Nacht zum 28. '
            'November 1953.',
        herkunft:
            'Italianfreak00 at English Wikipedia, gemeinfrei, Wikimedia '
            'Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Hotel_Pennsylvania,_NY_(external_view,_ca_1919).jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Abend am Deep Creek Lake',
          'Vom 18. bis 20. November 1953 trafen sich Forscher aus Fort '
              'Detrick und Männer der CIA in einer abgelegenen Hütte in '
              'Maryland. Am zweiten Abend schenkte Robert Lashbrook, der '
              'Vertreter von Sidney Gottlieb, Likör aus. Nach etwa 20 Minuten '
              'sagte Gottlieb den Männern, was im Glas gewesen war: LSD. Er '
              'wollte sehen, was ein Mensch unter der Droge preisgibt.\n\n'
              'Olson kam verstört nach Hause. Am Montag sagte er seinem '
              'Vorgesetzten, er wolle aufhören. Statt zu einem Psychiater '
              'brachte man ihn in New York zu Harold Abramson, einem Arzt mit '
              'Verbindung zur CIA. Dieser hatte früher mit Olson an '
              'Sprühnebeln geforscht. Nach Angaben von Lashbrook besuchten '
              'sie auch einen Zauberkünstler, der den Dienst beriet. Die '
              'letzte Nacht verbrachte er mit Lashbrook im Zimmer 1018A. Kurz '
              'nach halb drei lag er auf dem Gehweg.',
          quellen: [_olWiki, _olGua],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_8.webp',
              breite: 1280,
              hoehe: 867,
              text:
                  'Schild an einem Tor von Fort Detrick in Maryland. Hier '
                  'forschte Olson für die Armee an biologischen Waffen.',
              herkunft: 'Clem Gaines, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Fort_Detrick_Nallin_Farm_Gate.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Eine Entschuldigung mit Hintergedanken',
          'Am 21. Juli 1975 empfing Ford die Witwe Alice und ihre drei '
              'Kinder im Oval Office. Nie zuvor hatte ein Präsident sich bei '
              'einer Familie für so etwas entschuldigt. Freigegebene Papiere '
              'zeigen, was dahinter besprochen wurde. Dick Cheney warnte '
              'seinen Chef Donald Rumsfeld in einem Vermerk: Bei einem '
              'Prozess könne die CIA gezwungen sein, streng geheime '
              'Informationen offenzulegen. Er riet zu einem öffentlichen '
              'Ausdruck des Bedauerns.\n\n'
              'So kam es. CIA-Chef William Colby gab der Familie noch einen '
              'Stapel Akten. Sie verzichtete im Gegenzug auf weitere '
              'Ansprüche. Eric Olson nennt das heute den Moment, in dem man '
              'seine Mutter beruhigt und die eigentliche Frage begraben habe. '
              'In den Akten stand nichts darüber, woran sein Vater wirklich '
              'gearbeitet hatte.',
          quellen: [_olGua, _olWiki],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_9.webp',
              breite: 1280,
              hoehe: 846,
              text:
                  'Präsident Gerald Ford mit Donald Rumsfeld und Dick Cheney '
                  'im Weißen Haus, 1975.',
              herkunft: 'David Hume Kennerly, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:President_Ford_meets_with_Rumsfeld_and_Cheney_-_NARA_-_7140637.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Was der Richter schrieb',
          '2012 klagten die Söhne Eric und Nils gegen die Regierung. Sie '
              'warfen der CIA vor, den Vater getötet und danach Unterlagen '
              'verschwiegen zu haben. Im Juli 2013 wies Richter James '
              'Boasberg die Klage aus formalen Gründen ab. In seine '
              'Entscheidung schrieb er aber einen ungewöhnlichen Satz: Der '
              'skeptische Leser möge wissen, dass die öffentlichen Akten '
              'viele der Vorwürfe der Familie stützen, so weit hergeholt sie '
              'klingen.\n\n'
              'Ein Beweis für Mord ist das nicht. Es zeigt aber, wie schmal '
              'der Boden der amtlichen Fassung ist. Dagegen steht, dass Olson '
              'in den Tagen nach dem Treffen tatsächlich in großer seelischer '
              'Not war. Das berichteten sein Vorgesetzter und seine Familie. '
              'Auch die beteiligten Männer der CIA sprachen von einer '
              'Selbsttötung.',
          quellen: [_olWiki, _mkNsa],
        ),
      ],
      stationen: [
        AktenStation(
          '19. November 1953',
          'Olson trinkt ahnungslos Likör mit LSD.',
        ),
        AktenStation(
          '28. November 1953',
          'Er stürzt aus dem zehnten Stock des Hotels Statler.',
        ),
        AktenStation(
          '11. Juni 1975',
          'Der Rockefeller-Bericht erwähnt den Fall ohne Namen.',
        ),
        AktenStation(
          '21. Juli 1975',
          'Ford entschuldigt sich bei der Familie.',
        ),
        AktenStation(
          '1994',
          'Eine zweite Untersuchung findet eine Verletzung vor dem Sturz.',
        ),
        AktenStation(
          'Juli 2013',
          'Ein Bundesgericht weist die Klage der Söhne ab.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Der Nachtportier des Hotels Statler',
          rolle: 'erster Zeuge auf der Straße, spätere Aussage',
          text:
              'In all meinen Jahren im Hotelgeschäft habe ich nie erlebt, '
              'dass jemand mitten in der Nacht aufsteht, in Unterwäsche durch '
              'ein dunkles Zimmer rennt, zwei Betten ausweicht und durch ein '
              'geschlossenes Fenster mit zugezogenem Rollo und Vorhang '
              'springt.',
          original:
              'I never encountered a case where someone got up in the middle '
              'of the night, ran across a dark room in his underwear, '
              'avoiding two beds, and dove through a closed window with the '
              'shade and curtains drawn.',
          quelle: _olGua,
        ),
        AktenZeuge(
          name: 'James Boasberg',
          rolle: 'Bundesrichter, in der Abweisung der Klage',
          wann: 'Juli 2013',
          text:
              'Der skeptische Leser möchte vielleicht wissen, dass die '
              'öffentlichen Akten viele der Vorwürfe stützen, so weit '
              'hergeholt sie klingen mögen.',
          original:
              'the skeptical reader may wish to know that the public record '
              'supports many of the allegations',
          quelle: _olWiki,
        ),
      ],
      wende: AktenWende(
        geleugnetWann: '1953 bis 1975',
        geleugnet:
            'Der Familie sagte man, der Vater sei nach einem Unfall oder aus '
            'eigenem Entschluss aus dem Fenster gestürzt. Von einer Droge war '
            'keine Rede.',
        bestaetigtWann: 'Juli 1975',
        bestaetigt:
            'Der Präsident räumt ein, dass Olson ohne sein Wissen LSD '
            'bekommen hatte, und entschuldigt sich.',
        quelle: _olWiki,
      ),
      geld:
          'Der Familie waren 1,25 Millionen Dollar in Aussicht gestellt. Der '
          'Kongress bewilligte 1976 davon 750.000.',
      offen: [
        'Woher stammt die Verletzung am Kopf?',
        'Was sah Olson auf seinen Reisen nach Europa?',
        'Warum brachte man einen Mann in Not zu einem Vertrauten der CIA '
            'statt in eine Klinik?',
      ],
      quellen: [_olGua, _olWiki, _mkNsa, _mkWho],
    ),
    AktenThema(
      id: 'gedankenkontrolle_delgado',
      titel: 'Der Mann, der den Stier anhielt',
      zeit: '1950 bis 1974',
      kurz: 'José Delgado und die Elektroden im Gehirn',
      frage: 'Wo endet Heilung, wo beginnt Steuerung?',
      erzaehlt:
          'Ein Mann steht mit einem roten Tuch in der Arena. Der Stier senkt '
          'den Kopf und rennt los. Der Mann drückt einen Knopf, und das Tier '
          'bleibt wenige Meter vor ihm stehen. So geschehen 1963 bei Córdoba '
          'in Spanien. Der Mann war kein Stierkämpfer, sondern Hirnforscher '
          'an der Universität Yale: José Delgado.\n\n'
          'Für Kritiker ist dieses Bild die Geburtsstunde der ferngesteuerten '
          'Kreatur. Der Psychiater Peter Breggin nannte Delgado 1972 den '
          'großen Fürsprecher einer totalitären Technik. Delgados eigenes '
          'Buch goss Öl ins Feuer. Es heißt übersetzt „Physische Kontrolle '
          'des Geistes. Auf dem Weg zu einer psychozivilisierten '
          'Gesellschaft“. Darin schrieb er, der Mensch solle sich nicht mehr '
          'nur erkennen, sondern sich selbst bauen. Wer heute vor Chips im '
          'Kopf warnt, beginnt die Geschichte meistens bei ihm. Die Sorge '
          'dahinter ist alt: Wer an die Schalter im Kopf kommt, braucht keine '
          'Ketten und keine Mauern mehr.',
      unterlagen:
          'Der Versuch mit dem Stier ist gefilmt und echt. Umstritten ist, '
          'was er zeigt. Delgado sagte, er habe den Angriffswillen gedämpft. '
          'Andere Forscher meinen, der Strom habe eine Hirnregion getroffen, '
          'die Bewegungen steuert. Der Stier sei also nicht friedlich '
          'geworden, er habe nur nicht weiterlaufen können.\n\n'
          'Delgado setzte Elektroden auch bei etwa 25 Menschen ein, meist in '
          'einer Klinik in Rhode Island bei schwerer Epilepsie oder '
          'Schizophrenie, wenn nichts anderes mehr half. Geld kam von der '
          'Marine, der Luftwaffe und zivilen Stellen. Eine Verbindung zu '
          'MKUltra ist nicht belegt. Delgado sagte, das Militär habe von ihm '
          'nie eine Waffe verlangt. Gedanken lesen oder Menschen wie Roboter '
          'lenken könne die Technik nicht. Heute hilft ein Nachfahre dieser '
          'Methode vielen Kranken: Die tiefe Hirnstimulation lindert das '
          'Zittern bei Parkinson. Zehntausende Menschen leben heute mit '
          'solchen Elektroden im Kopf.',
      titelbild: AktenBild(
        datei: 'akten/gedanken_10.webp',
        breite: 1280,
        hoehe: 853,
        text:
            'Ein Kampfstier auf der Weide. Vor so einem Tier stand Delgado '
            '1963 nur mit einem Funksender in der Hand.',
        herkunft: 'PEPE GADEIRAS, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Toro_bravo_en_el_campo.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Knopfdruck von Córdoba',
          'Delgado stammte aus Ronda, einer Hochburg des Stierkampfs. '
              'Eine spanische Universität gab Geld, ein Züchter stellte vier '
              'Stiere und eine kleine Arena. Drei Tage lang arbeitete Delgado '
              'dort mit seiner Frau und Helfern. Er betäubte die Tiere, '
              'setzte ihnen Elektroden ein und testete sie danach einzeln.\n\n'
              'Er habe Angst gehabt, gab er später zu, als ein Stier trotz '
              'Knopfdruck erst dicht vor ihm stehen blieb. Weltberühmt wurde '
              'die Szene erst zwei Jahre danach, als die New York Times sie '
              'auf die Titelseite brachte. Sein Gerät nannte er Stimoceiver, '
              'ein Kunstwort aus Reizgeber und Empfänger. Es war klein wie '
              'eine Münze, funkte in beide Richtungen und war seiner Zeit '
              'weit voraus. Für ihn selbst war ein ruhigeres Experiment mit '
              'einer Schimpansin wichtiger.',
          quellen: [_deSa, _deWiki],
        ),
        AktenAbschnitt(
          '„Stärker als mein Wille“',
          'Bei einem Patienten ließ der Strom die Hand zur Faust werden. '
              'Delgado bat ihn, die Finger bei der nächsten Reizung gestreckt '
              'zu halten. Es ging nicht. Der Mann sagte darauf den Satz, der '
              'bis heute zitiert wird: Ihre Elektrizität sei wohl stärker als '
              'sein Wille.\n\n'
              'Andere lachten plötzlich, wurden gesprächig oder ängstlich, je '
              'nachdem, wo die Elektrode saß. Ein schweigsamer elfjähriger '
              'Junge wurde redselig und fröhlich. Delgado betonte, dass man '
              'damit Stimmungen auslösen, aber keine bestimmten Gedanken '
              'eingeben könne. Das Ergebnis schwankte sogar bei derselben '
              'Person. Aus heutiger Sicht fehlte vor allem eines: Menschen in '
              'geschlossenen Anstalten konnten kaum frei zustimmen. Solche '
              'Versuche würde keine Ethikkommission mehr genehmigen.',
          quellen: [_deSa, _deWiki],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_11.webp',
              breite: 1024,
              hoehe: 768,
              text:
                  'Die medizinische Fakultät der Universität Yale. Hier '
                  'arbeitete Delgado von etwa 1950 bis 1974.',
              herkunft: 'ajay_suresh, CC BY 2.0, Flickr',
              url: 'https://www.flickr.com/photos/ajay_suresh/54106346034/',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die Angst der 1970er Jahre',
          'Anfang der 1970er Jahre kippte die Stimmung. Zwei Ärzte aus '
              'Harvard schlugen vor, Gewalttätigkeit in armen Vierteln mit '
              'Eingriffen am Gehirn zu bekämpfen. Der Psychiater Robert Heath '
              'in New Orleans behauptete, er könne die sexuelle Neigung eines '
              'Mannes verändern. Mitten in diese Debatte platzten die '
              'Enthüllungen über geheime Versuche des Staates.\n\n'
              'Delgado geriet in denselben Topf. Fremde Menschen '
              'beschuldigten ihn, ihnen heimlich Sender eingesetzt zu haben. '
              'Eine Frau verklagte ihn sogar, obwohl er sie nie gesehen '
              'hatte. 1974 nahm er ein Angebot aus Madrid an und verließ die '
              'USA. Seine Arbeit geriet in Vergessenheit, bis in den 1990er '
              'Jahren die Hirnstimulation zurückkam. Er starb 2011. Die '
              'Frage, die er stellte, ist mit den Hirnchips unserer Zeit '
              'wieder da.',
          quellen: [_deSa, _deDbs],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_12.webp',
              breite: 756,
              hoehe: 790,
              text:
                  'Röntgenbild eines Menschen mit tiefer Hirnstimulation. Die '
                  'Elektroden lindern hier das Zittern bei Parkinson.',
              herkunft: 'Hellerhoff, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Tiefe_Hirnstimulation_-_Sonden_RoeSchaedel_ap.jpg',
            ),
          ],
        ),
      ],
      stationen: [
        AktenStation(
          '1952',
          'Delgado beschreibt als einer der Ersten die Reizung des '
              'Gehirns beim Menschen.',
        ),
        AktenStation(
          '1963',
          'Versuche mit Stieren auf einer Zucht bei Córdoba.',
        ),
        AktenStation(
          '1965',
          'Die New York Times bringt den Stier auf die Titelseite.',
        ),
        AktenStation(
          '1969',
          'Sein Buch über die physische Kontrolle des Geistes erscheint.',
        ),
        AktenStation(
          '1972',
          'Peter Breggin greift ihn vor dem US-Kongress scharf an.',
        ),
        AktenStation(
          '1974',
          'Delgado zieht nach Madrid.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Ein Patient von José Delgado',
          rolle: 'während der Reizung einer Bewegungsregion',
          text:
              'Ich glaube, Herr Doktor, Ihre Elektrizität ist stärker als '
              'mein Wille.',
          original:
              'I guess, doctor, that your electricity is stronger than my '
              'will.',
          quelle: _deWiki,
        ),
      ],
      offen: [
        'Haben die Geldgeber beim Militär auf eigene Faust weitergeforscht?',
        'Wer darf in Zukunft entscheiden, was ein Chip im Gehirn auslöst?',
      ],
      quellen: [_deSa, _deWiki, _deDbs],
    ),
    AktenThema(
      id: 'gedankenkontrolle_monarch',
      titel: 'Monarch: eine Behauptung und ihre Geschichte',
      zeit: 'seit den 1990er Jahren',
      kurz: 'Das Programm, zu dem keine Akte existiert',
      frage: 'Fortsetzung von MKUltra oder Legende?',
      erzaehlt:
          '1995 erschien in den USA ein Buch mit dem Titel „Trance Formation '
          'of America“. Darin schreibt Cathy O\'Brien mit ihrem Partner Mark '
          'Phillips, sie sei seit ihrer Kindheit Opfer eines geheimen '
          'Programms namens Projekt Monarch gewesen. Durch schwere Gewalt '
          'habe man ihre Persönlichkeit gespalten, um sie später mit '
          'Schlüsselworten steuern zu können. Phillips, der nach eigener '
          'Aussage für das Verteidigungsministerium gearbeitet hatte, habe '
          'sie befreit.\n\n'
          'Der Autor Fritz Springmeier baute die Erzählung aus. Er spricht '
          'von einem Netz mächtiger Familien. In Musikvideos und Filmen sehen '
          'Anhänger bis heute Hinweise: Schmetterlinge, zerbrochene Spiegel, '
          'Puppen, ein verdecktes Auge. Ihr wichtigstes Argument lautet: '
          'MKUltra klang auch unglaublich und war wahr. Warum sollte danach '
          'Schluss gewesen sein, wenn doch die Akten vernichtet wurden? '
          'Gerade das Fehlen von Papieren ist für sie kein Gegenbeweis, '
          'sondern ein Hinweis.',
      unterlagen:
          'In den freigegebenen Unterlagen zu MKUltra kommt ein Unterprojekt '
          'Monarch nicht vor. Weder der Church-Ausschuss noch die Anhörungen '
          'von 1977 oder die Sammlung von 2024 enthalten einen Hinweis '
          'darauf. O\'Briens Vorwürfe hat kein Gericht bestätigt. Forscher, '
          'die sich mit ihrem Buch befasst haben, fanden keinen glaubwürdigen '
          'Beleg und verweisen auf Widersprüche. In der App nennen wir die '
          'Namen nicht, die sie beschuldigt.\n\n'
          'Fachleute ordnen die Erzählung in eine größere Welle ein. In den '
          '1980er und 1990er Jahren gab es in den USA über 12.000 Berichte '
          'von rituellem Missbrauch durch geheime Gruppen. Die Polizei konnte '
          'keinen organisierten Kult nachweisen. Der FBI-Fachmann Kenneth '
          'Lanning schrieb dennoch, dass viele der Betroffenen wirklich '
          'Gewalt erlebt hätten, nur eben anders. Das ist ein wichtiger '
          'Gedanke für alle, die solche Geschichten hören: Wer leidet, '
          'verdient Hilfe, auch wenn sich die Erklärung nicht belegen lässt.',
      titelbild: AktenBild(
        datei: 'akten/gedanken_13.webp',
        breite: 1280,
        hoehe: 851,
        text:
            'Ein Monarchfalter. Nach ihm soll das behauptete Programm benannt '
            'sein, denn er verwandelt sich vollständig.',
        herkunft: 'Kenneth Dwain Harrelson, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Monarch_In_May.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Woher der Name kommt',
          'Bekannt wurde das Wort Monarch in diesem Zusammenhang vor '
              'allem durch O\'Brien und Phillips. Sie erklärten den Namen mit '
              'dem Schmetterling: Menschen würden wie eine Raupe aufgelöst '
              'und neu geformt. Beide hielten jahrzehntelang Vorträge. '
              'O\'Brien betreibt weiter eine Internetseite mit Büchern und '
              'Gesprächen, in denen es vor allem um den Weg aus dem Trauma '
              'geht.\n\n'
              'Springmeier veröffentlichte eigene Bücher, die viele spätere '
              'Texte im Netz abschreiben. Er selbst wurde 2003 wegen '
              'Beteiligung an einem bewaffneten Banküberfall zu Haft '
              'verurteilt. Für seine Anhänger war das eine Falle, das '
              'Berufungsgericht bestätigte die Verurteilung. Über den '
              'Wahrheitsgehalt seiner Bücher sagt das Urteil nichts, wohl '
              'aber sollte man es wissen.',
          quellen: [_mnObr, _mnSpr, _mnWeb],
        ),
        AktenAbschnitt(
          'Wie Erinnerungen entstehen',
          'In den 1980er Jahren arbeiteten manche Therapeuten mit Hypnose '
              'und Suggestivfragen, um verschüttete Erlebnisse ans Licht zu '
              'holen. Den Anstoß gab 1980 ein kanadisches Buch mit dem Titel '
              '„Michelle Remembers“. Später zeigten Versuche, dass Menschen '
              'sich auf diesem Weg auch an Dinge erinnern können, die nie '
              'geschehen sind. Sie lügen nicht. Für sie ist es wahr.\n\n'
              'Mehrere Urteile gegen Erzieher und Eltern wurden aufgehoben, '
              'Betroffene verklagten ihre Therapeuten. Zugleich warnen '
              'Opferverbände davor, daraus das Gegenteil zu folgern. '
              'Organisierte Gewalt gegen Kinder gibt es, das zeigen echte '
              'Verfahren in vielen Ländern. Lanning riet Ermittlern deshalb, '
              'jedes Kind ernst zu nehmen, jeden Hinweis zu prüfen und sich '
              'trotzdem nicht auf eine fertige Erklärung festzulegen.',
          quellen: [_mnPan, _mnLan],
        ),
        AktenAbschnitt(
          'Was wirklich belegt ist',
          'Dass die CIA mit Hypnose arbeitete, steht in den Akten. Ziel '
              'war unter anderem, Ängste einzupflanzen, das Gedächtnis zu '
              'verbessern oder zu löschen und Geheimnisse sicher zu '
              'verwahren. In einem Bericht von 1952 heißt es, man habe zwei '
              'mutmaßliche Doppelagenten mit Betäubung und Hypnose in ihre '
              'Vergangenheit zurückversetzt und danach vergessen lassen.\n\n'
              'Auch die Idee eines unfreiwilligen Attentäters wurde '
              'durchgespielt. Einen Nachweis, dass es je gelang, gibt es '
              'nicht. Von hier aus lässt sich verstehen, warum die '
              'Monarch-Erzählung so viele überzeugt: Sie nimmt echte '
              'Bausteine und setzt sie zu einem Gebäude zusammen, für das der '
              'Bauplan fehlt. Wer mag, kann beides nebeneinander lesen, die '
              'Akten hier und die Bücher dort, und selbst abwägen.',
          quellen: [_mkNsa, _mkWiki],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_14.webp',
              breite: 1280,
              hoehe: 951,
              text:
                  'Die Raupe des Monarchfalters. In den Akten zu MKUltra '
                  'sucht man ein Projekt mit diesem Namen bisher vergeblich.',
              herkunft: 'Rhododendrites, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Monarch_caterpillar_(23229).jpg',
            ),
            AktenBild(
              datei: 'akten/gedanken_15.webp',
              breite: 1065,
              hoehe: 1400,
              text:
                  'Die Puppe eines Monarchfalters. Die Raupe löst sich in der '
                  'Puppe fast ganz auf, daher das Bild von der Verwandlung.',
              herkunft: 'Greyson Orlando, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Monarch_Butterfly_Cocoon_3.jpg',
            ),
          ],
        ),
      ],
      stationen: [
        AktenStation(
          '1977',
          'Der Senat macht MKUltra umfassend öffentlich. Von Monarch ist '
              'keine Rede.',
        ),
        AktenStation(
          '1980',
          '„Michelle Remembers“ löst eine Welle ähnlicher Berichte aus.',
        ),
        AktenStation(
          '1992',
          'Das FBI gibt Lannings Leitfaden für Ermittler heraus.',
        ),
        AktenStation(
          '1995',
          '„Trance Formation of America“ erscheint.',
        ),
        AktenStation(
          'November 2003',
          'Fritz Springmeier wird wegen eines Banküberfalls verurteilt.',
        ),
        AktenStation(
          'Dezember 2024',
          'Über 1.200 MKUltra-Dokumente werden veröffentlicht, ohne einen '
              'Hinweis auf Monarch.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Kenneth Lanning',
          rolle: 'Fachmann des FBI, Leitfaden für Ermittler',
          wann: '1992',
          text:
              'Es war bisher unmöglich, das verbreitete Vorkommen dieses '
              'Problems zu belegen.',
          original:
              'it has been impossible to document the widespread existence of '
              'this problem',
          quelle: _mnLan,
        ),
      ],
      offen: [
        'Lief nach 1973 ein Nachfolger von MKUltra unter anderem Namen?',
        'Was hat Cathy O\'Brien wirklich erlebt?',
      ],
      quellen: [_mnWeb, _mnObr, _mnSpr, _mnLan, _mnPan, _mkNsa],
    ),
    AktenThema(
      id: 'gedankenkontrolle_midnight',
      titel: 'Mitternacht in der Chestnut Street',
      zeit: '1954 bis 1966',
      kurz: 'Das Bordell mit dem Einwegspiegel',
      frage: 'Wer schützt Bürger vor den eigenen Beschützern?',
      erzaehlt:
          'In der Chestnut Street in San Francisco gab es eine Wohnung mit '
          'Blick auf die Bucht, Bildern von Toulouse-Lautrec und gelben '
          'Vorhängen. Frauen brachten Männer aus den Bars hierher. Was die '
          'Gäste nicht wussten: In ihrem Getränk war LSD, und hinter dem '
          'Spiegel saß ein Mann und schrieb mit. Die CIA bezahlte heimlich '
          'die Miete, die Drinks und die Frauen. Selbst der Deckname klingt '
          'heute wie ein schlechter Witz: Operation Midnight Climax, auf '
          'Deutsch etwa Höhepunkt um Mitternacht.\n\n'
          'Der Mann hieß George Hunter White und war Rauschgiftfahnder. Er '
          'nannte sich hier Morgan Hall. Für Autoren wie John Marks zeigt der '
          'Fall, wie weit ein Dienst geht, wenn niemand zuschaut. Ausgewählt '
          'habe man bewusst Menschen, die sich nicht beschweren würden: '
          'Freier, Kleinkriminelle, Süchtige. Kritiker fragen bis heute, ob '
          'dort nur beobachtet wurde. Sie vermuten, dass man dort auch '
          'Material zum Erpressen gesammelt hat.',
      unterlagen:
          'Die Operation Midnight Climax ist durch Rechnungen, Tagebücher und '
          'Anhörungen belegt. Sie begann um 1954. Neben der Chestnut Street '
          'gab es Wohnungen in Mill Valley und New York. Ein Papier der CIA '
          'von 1956 beschreibt den Zweck sachlich: Man wolle Stoffe heimlich '
          'an Ahnungslosen erproben. Beobachtet wurde auch, ob Menschen nach '
          'dem Sex eher Geheimnisse verraten.\n\n'
          '1963 stieß der Generalinspekteur John Earman auf die Wohnungen und '
          'verlangte ihr Ende. Sidney Gottlieb und seine Vorgesetzten wehrten '
          'sich. Geschlossen wurde in San Francisco 1965, in New York 1966. '
          'Ergebnisse von irgendeinem Wert sind nicht bekannt geworden. Weil '
          'Aufzeichnungen vernichtet wurden, lässt sich nicht sagen, wie '
          'viele Menschen betroffen waren. Bestraft wurde niemand. Vor dem '
          'Senat beriefen sich viele Beteiligte darauf, sie könnten sich '
          'nicht erinnern. Für gezielte Erpressung mit dem Material fehlt '
          'bisher ein Beleg in den Akten.',
      titelbild: AktenBild(
        datei: 'akten/gedanken_16.webp',
        breite: 1200,
        hoehe: 799,
        text:
            'Blick auf Telegraph Hill in San Francisco. In der nahen Chestnut '
            'Street lag die geheime Wohnung der CIA.',
        herkunft: 'Julius Reque, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:TelegraphHillByJuliusReque.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Mann hinter dem Spiegel',
          'George Hunter White war im Zweiten Weltkrieg beim Geheimdienst '
              'OSS und hatte dort schon ein Wahrheitsserum gesucht. Danach '
              'jagte er Drogenhändler auf mehreren Kontinenten. Bekannt wurde '
              'er auch durch sein Vorgehen gegen die Sängerin Billie Holiday '
              '1949. Sein eigener Chef Harry Anslinger soll ihn manchmal '
              'nicht im Griff gehabt haben.\n\n'
              'Gottlieb holte ihn 1952 zur CIA dazu, zunächst in New York. '
              'White hatte dort eine heimlich überwachte Wohnung im Greenwich '
              'Village. Dort gab er Gästen Drogen, ohne es ihnen zu sagen. '
              'Sein Umgang mit Alkohol und Rauschmitteln war selbst unter '
              'Kollegen berüchtigt. 1955 wechselte er nach San Francisco und '
              'richtete die neue Wohnung ein. Seine Papiere gab die Witwe '
              'später an ein College in Kalifornien. Sie sind eine der '
              'wichtigsten Quellen.',
          quellen: [_cxWhite, _cxWiki],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_17.webp',
              breite: 485,
              hoehe: 640,
              text:
                  'Harry Anslinger, Chef der US-Rauschgiftbehörde. Er ließ '
                  'seinem Fahnder George White viel freie Hand.',
              herkunft: 'Unbekannter Fotograf, gemeinfrei, Library of Congress',
              url: 'https://hdl.loc.gov/loc.pnp/cph.3b33780',
            ),
          ],
        ),
        AktenAbschnitt(
          'Drinks auf Kosten des Staates',
          'Im August 1956 regelte ein geheimer Vermerk zu Unterprojekt 42 '
              'sogar die Buchhaltung. Er handelt davon, wie White sein Geld '
              'abrechnen darf, wenn er heimlich Stoffe an Ahnungslosen '
              'erprobt. Mit der Polizei von San Francisco hatte White eine '
              'Abmachung: Wurde eine der Frauen festgenommen, kam sie auf '
              'seinen Wunsch wieder frei. Bei den Beamten hießen sie „Georges '
              'Mädchen“.\n\n'
              'Angeworben wurden die Frauen vom Drogenfahnder Ike Feldman, '
              'der sich als Zuhälter Joe Capone ausgab. Ausprobiert wurden '
              'nicht nur Drogen. In den Steckdosen saßen Mikrofone, und der '
              'Dienst lernte, wie man Menschen in peinlichen Lagen überwacht. '
              'So verschwamm die Grenze zwischen Versuch und Vergnügen, und '
              'nur ein Prüfer aus dem eigenen Haus zog sie wieder.',
          quellen: [_cxWiki, _mkNsa],
        ),
        AktenAbschnitt(
          'Die Tagebücher eines Agenten',
          'White starb 1975. Zwei Jahre später las die Washington Post '
              'seine Tagebücher und druckte die Geschichte. Im selben Jahr '
              'ließ Senator Edward Kennedy frühere Mitarbeiter vorladen. '
              'Viele konnten sich nicht erinnern. Unterlagen, die man ihnen '
              'hätte zeigen können, waren verbrannt.\n\n'
              'Schon 1976 hatte Präsident Ford per Erlass verboten, dass '
              'Geheimdienste Drogen an Menschen testen, die nicht schriftlich '
              'und vor Zeugen zugestimmt haben. Wer damals in den Wohnungen '
              'war, weiß man bis heute nicht. Ein früherer Beamter namens '
              'Wayne Ritchie klagte Jahrzehnte später, man habe ihm heimlich '
              'LSD gegeben, danach habe er eine Bar überfallen wollen. Die '
              'Richterin wies die Klage 2005 ab. Er konnte nicht beweisen, '
              'dass er ein Opfer des Programms war.',
          quellen: [_cxWiki, _mkSen],
          bilder: [
            AktenBild(
              datei: 'akten/gedanken_18.webp',
              breite: 1280,
              hoehe: 873,
              text:
                  'Senator Edward Kennedy im Dezember 1977 bei Präsident '
                  'Jimmy Carter. Er leitete 1977 die Anhörungen zu MKUltra.',
              herkunft: 'Unbekannter Fotograf, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Senator_Edward_Kennedy_meets_with_Jimmy_Carter_-_NARA_-_177025.tif',
            ),
          ],
        ),
      ],
      stationen: [
        AktenStation(
          '1952',
          'White beginnt für die CIA in New York zu arbeiten.',
        ),
        AktenStation(
          '1954 bis 1955',
          'Die Wohnungen in San Francisco werden eingerichtet.',
        ),
        AktenStation(
          '17. August 1956',
          'Ein geheimer Vermerk regelt die Abrechnung der Versuche.',
        ),
        AktenStation(
          '1963',
          'Der Generalinspekteur verlangt die Schließung.',
        ),
        AktenStation(
          '1965 und 1966',
          'Die Wohnungen in San Francisco und New York werden aufgegeben.',
        ),
        AktenStation(
          '5. September 1977',
          'Die Washington Post berichtet über Whites Tagebücher.',
        ),
      ],
      wende: AktenWende(
        geleugnetWann: '1954 bis 1963',
        geleugnet:
            'Innerhalb der CIA wussten nur wenige davon, nach außen war das '
            'Programm völlig geheim.',
        bestaetigtWann: '1977',
        bestaetigt:
            'Vor dem Senat und in der Presse werden die Wohnungen mit '
            'Rechnungen und Tagebüchern belegt.',
        quelle: _cxWiki,
      ),
      geld:
          'White eröffnete unter dem Namen Morgan Hall ein Konto mit 3.000 '
          'Dollar. Miete, Einrichtung und die Bezahlung der Frauen kamen von '
          'der CIA, abgerechnet über das Unterprojekt 42.',
      offen: [
        'Wie viele Menschen wurden in diesen Wohnungen heimlich unter '
            'Drogen gesetzt?',
        'Wurden Aufnahmen genutzt, um jemanden unter Druck zu setzen?',
      ],
      quellen: [_cxWiki, _cxWhite, _mkNsa, _mkSen],
    ),
  ],
);
