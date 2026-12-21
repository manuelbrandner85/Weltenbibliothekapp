import 'akten_modell.dart';

const _bbInv = AktenQuelle(
  'Federation of American Scientists: Invention Secrecy',
  'https://sgp.fas.org/othergov/invention/',
);

const _bbStat = AktenQuelle(
  'Federation of American Scientists: Statistik der Geheimhaltungsbefehle',
  'https://sgp.fas.org/othergov/invention/stats.html',
);

const _bbIrp = AktenQuelle(
  'Federation of American Scientists: Die Geheimdiensthaushalte der USA',
  'https://irp.fas.org/budget/',
);

const _bbWiki = AktenQuelle(
  'Wikipedia (englisch): Black budget',
  'https://en.wikipedia.org/wiki/Black_budget',
);

const _stHai = AktenQuelle(
  'Gerald Haines: CIA\'s Role in the Study of UFOs, 1947-90',
  'https://sgp.fas.org/library/ciaufo.html',
);

const _stU2 = AktenQuelle(
  'National Security Archive: Die geheime Geschichte der U-2 und Area 51',
  'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB434/',
);

const _st117 = AktenQuelle(
  'Wikipedia (englisch): Lockheed F-117 Nighthawk',
  'https://en.wikipedia.org/wiki/Lockheed_F-117_Nighthawk',
);

const _stHave = AktenQuelle(
  'Wikipedia (englisch): Lockheed Have Blue',
  'https://en.wikipedia.org/wiki/Lockheed_Have_Blue',
);

const _stSte = AktenQuelle(
  'National Security Archive: Area 51 und die Tarnkappenflugzeuge',
  'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB443/',
);

const _agBrown = AktenQuelle(
  'Wikipedia (englisch): Thomas Townsend Brown',
  'https://en.wikipedia.org/wiki/Thomas_Townsend_Brown',
);

const _agPat = AktenQuelle(
  'US-Patent 2.949.550: Electrokinetic Apparatus, 1960',
  'https://patents.google.com/patent/US2949550A/en',
);

const _agNasa = AktenQuelle(
  'NASA: Asymmetrical Capacitors for Propulsion, 2004',
  'https://ntrs.nasa.gov/api/citations/20040171929/downloads/20040171929.pdf',
);

const _agWired = AktenQuelle(
  'Wired, Charles Platt: Breaking the Law of Gravity, 1998',
  'https://www.wired.com/1998/03/antigravity/',
);

const _agPodW = AktenQuelle(
  'Wikipedia (englisch): Eugene Podkletnov',
  'https://en.wikipedia.org/wiki/Eugene_Podkletnov',
);

const _agPod = AktenQuelle(
  'Podkletnov: Weak gravitation shielding properties, arXiv 1997',
  'https://arxiv.org/abs/cond-mat/9701074',
);

const _agBbc = AktenQuelle(
  'BBC: Project Greenglow, 2016',
  'https://www.bbc.com/news/magazine-35861334',
);

const _agLi = AktenQuelle(
  'Wikipedia (englisch): Ning Li',
  'https://en.wikipedia.org/wiki/Ning_Li_(physicist)',
);

const _haPat = AktenQuelle(
  'US-Patent 4.686.605, Bernard Eastlund, 1987',
  'https://patents.google.com/patent/US4686605A/en',
);

const _haWiki = AktenQuelle(
  'Wikipedia (englisch): HAARP',
  'https://en.wikipedia.org/wiki/High-frequency_Active_Auroral_Research_Program',
);

const _haFaq = AktenQuelle(
  'Universität von Alaska: HAARP, Fragen und Antworten',
  'https://haarp.gi.alaska.edu/faq',
);

const _haCorb = AktenQuelle(
  'The Corbett Report: Gespräch mit Nick Begich, 2012',
  'https://corbettreport.com/corbett-report-radio-080-haarp-earthquakes-and-mind-control-with-dr-nick-begich/',
);

const _miMos = AktenQuelle(
  'Wikipedia (englisch): Moscow Signal',
  'https://en.wikipedia.org/wiki/Moscow_Signal',
);

const _miFrey = AktenQuelle(
  'Wikipedia (englisch): Microwave auditory effect',
  'https://en.wikipedia.org/wiki/Microwave_auditory_effect',
);

const _miNsa = AktenQuelle(
  'National Security Archive: Secrets of Havana Syndrome, 2021',
  'https://nsarchive.gwu.edu/briefing-book/cuba/2021-02-10/secrets-havana-syndrome-how-trumps-state-department-cia-mishandled-mysterious-maladies-cuba',
);

const _miHav = AktenQuelle(
  'Wikipedia (englisch): Havana syndrome',
  'https://en.wikipedia.org/wiki/Havana_syndrome',
);

const _miIns = AktenQuelle(
  'The Insider: Recherche zur GRU-Einheit 29155, 2024',
  'https://theins.ru/en/politics/270425',
);

const _miCbs = AktenQuelle(
  'CBS News, 60 Minutes: Mitschrift der Sendung, 2024',
  'https://www.cbsnews.com/news/havana-syndrome-culprit-investigation-new-evidence-60-minutes-transcript/',
);

/// Secret budgets, hidden aircraft and disputed machines, with the files behind them.
const geheimtechnikBereich = AktenBereich(
  id: 'geheimtechnik',
  titel: 'Geheimtechnik',
  kurz: 'Was gebaut wurde, bevor es jemand wissen durfte',
  einleitung:
      'Schwarze Kassen, versiegelte Patente, unsichtbare Flugzeuge und '
      'Maschinen gegen die Schwerkraft: Hier liest du, was im Verborgenen '
      'gebaut wurde, was Erfinder behaupten und was Akten und Messungen dazu '
      'sagen.',
  foto: 'assets/images/tools/materie_fluege.webp',
  hinweis:
      'Die Anlage HAARP ist hier als Technik beschrieben. Echte '
      'Wetterprogramme des Militärs wie Popeye findest du bei den geheimen '
      'Orten, Nikola Tesla und das Wasserauto von Stan Meyer im Bereich Tesla.',
  themen: [
    AktenThema(
      id: 'geheimtechnik_schwarzkasse',
      titel: 'Schwarze Kassen und versiegelte Patente',
      zeit: 'seit 1951',
      kurz: 'Geld ohne Namen und Erfindungen unter Verschluss',
      frage: 'Welche Erfindung liegt gerade in einem Tresor?',
      erzaehlt:
          'Stell dir vor, du meldest eine Erfindung zum Patent an, und statt '
          'einer Urkunde kommt ein Brief: Du darfst mit niemandem darüber '
          'sprechen. Nicht einmal mit deinem Partner. Wer dagegen verstößt, '
          'dem droht Gefängnis. So etwas passiert in den USA jedes Jahr. '
          'Erfinder und Autoren sind überzeugt, dass auf diesem Weg auch '
          'Technik verschwindet, die uns allen nützen würde: neue '
          'Energiequellen, neue Antriebe, neue Werkstoffe.\n\n'
          'Dazu passt für sie die zweite Hälfte des Bildes, der schwarze '
          'Haushalt. Milliarden fließen in Projekte, die nur einen Decknamen '
          'haben. Abgeordnete stimmen über Zahlen ab, deren Zweck sie nicht '
          'kennen. Wer so viel Geld ohne Aufsicht ausgeben kann, sagen '
          'Kritiker, der kann der Öffentlichkeit um Jahrzehnte voraus sein. '
          'Als Beleg nennen sie die Tarnkappenflugzeuge, von denen lange '
          'niemand wissen durfte. Ihre Frage lautet deshalb nicht, ob etwas '
          'versteckt wird, sondern wie viel.',
      unterlagen:
          'Beides gibt es wirklich, und beides steht im Gesetz. Der Invention '
          'Secrecy Act von 1951 erlaubt es, eine Patentanmeldung für geheim '
          'zu erklären, wenn ihre Veröffentlichung der nationalen Sicherheit '
          'schaden könnte. Ende des Haushaltsjahres 2026 waren 6.653 solcher '
          'Befehle in Kraft. In dem Jahr kamen 123 neue dazu, nur 13 wurden '
          'aufgehoben. Diese Zahlen gibt das Patentamt auf Anfrage heraus. '
          'Der Verband amerikanischer Wissenschaftler FAS veröffentlicht sie '
          'seit Jahrzehnten.\n\n'
          'Auch die Geheimdiensthaushalte kennt man heute als Gesamtsumme. '
          '2025 waren es 101,1 Milliarden Dollar. Was damit gebaut wird, '
          'bleibt geheim. Dass unter den versiegelten Patenten freie Energie '
          'oder ein Wundermotor liegt, ist nicht belegt. Bekannt gewordene '
          'Fälle betrafen meist Verschlüsselung, Funk, Radar und Werkstoffe. '
          'Prüfen kann es von außen allerdings niemand, denn die Akten sind '
          'ja gerade geheim. Es bleibt eine Lücke im Wissen, und die füllt '
          'jede Seite anders.',
      titelbild: AktenBild(
        datei: 'akten/ufob_21.webp',
        breite: 1280,
        hoehe: 727,
        text:
            'Das Pentagon bei Washington. Ein Teil seines Haushalts erscheint '
            'nur als Summe oder unter Decknamen.',
        herkunft: 'Touch Of Light, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:The_Pentagon,_Headquarters_of_the_US_Department_of_Defense_(cropped2).jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Brief vom Patentamt',
          'Jede Anmeldung wird in den USA zuerst auf heikle Inhalte '
              'geprüft. Findet das Amt etwas, dürfen Militär und '
              'Geheimdienste einen Blick darauf werfen und einen '
              'Geheimhaltungsbefehl verlangen. Er gilt ein Jahr und kann '
              'immer wieder verlängert werden. Manche laufen seit '
              'Jahrzehnten.\n\n'
              'Die meisten betreffen Firmen und Labore, die ohnehin für das '
              'Militär arbeiten. Es gibt aber auch die sogenannten '
              'John-Doe-Befehle. Sie treffen Privatleute, die ohne Auftrag '
              'des Staates etwas erfunden haben. 2025 waren es 18 neue Fälle, '
              '2026 schon 38. Ein betroffener Erfinder darf Entschädigung '
              'verlangen, muss seinen Schaden aber belegen, ohne öffentlich '
              'sagen zu dürfen, worum es geht. Genau dieser Widerspruch macht '
              'viele misstrauisch.',
          quellen: [_bbInv, _bbStat],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_2.webp',
              breite: 1280,
              hoehe: 960,
              text:
                  'Gebäude des Patentamts der USA in Alexandria, Virginia. '
                  'Hier wird entschieden, welche Anmeldung geheim bleibt.',
              herkunft: 'עדירל, CC BY-SA 3.0, Wikimedia Commons',
              url: 'https://commons.wikimedia.org/wiki/File:USPTO3999.JPG',
            ),
          ],
        ),
        AktenAbschnitt(
          'Eine Zahl, die niemand nennen durfte',
          'Bis in die 2000er Jahre war schon die Gesamtsumme für die '
              'Geheimdienste geheim. Bürgerrechtler klagten jahrelang nur auf '
              'eine einzige Zahl. Erst seit 2007 wird sie jedes Jahr genannt. '
              'Damals waren es 63,5 Milliarden Dollar, 2024 dann 106,3 '
              'Milliarden und 2025 rund 101 Milliarden.\n\n'
              'Wie sich das Geld verteilt, zeigte 2013 der frühere Techniker '
              'Edward Snowden. Über ihn kam der geheime Haushaltsentwurf an '
              'die Washington Post: knapp 53 Milliarden Dollar für das eine '
              'Jahr, aufgeteilt auf 16 Dienste. Den größten Anteil hatte die '
              'CIA und nicht, wie viele geglaubt hatten, die NSA. Neben '
              'diesen Töpfen gibt es beim Militär noch geheime '
              'Rüstungsprojekte mit eigenen Zugangsregeln, die Special Access '
              'Programs. Wie viel sie zusammen kosten, wird nicht '
              'aufgeschlüsselt.',
          quellen: [_bbIrp, _bbWiki],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_3.webp',
              breite: 1280,
              hoehe: 853,
              text:
                  'Das riesige Rechenzentrum der NSA in Utah. Snowdens '
                  'Unterlagen zeigten erstmals, wie das Geld auf die Dienste '
                  'verteilt ist.',
              herkunft:
                  'Parker Higgins, Electronic Frontier Foundation, CC0, '
                  'Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:EFF_photograph_of_NSA\'s_Utah_Data_Center.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Was dafür und was dagegen spricht',
          'Für die Sicht der Skeptiker spricht die Geschichte. Das '
              'Manhattan-Projekt, die U-2, die Spionagesatelliten: Alles '
              'wurde über Tarnposten bezahlt, und selbst viele Abgeordnete '
              'wussten nichts davon. Große Vorhaben lassen sich also '
              'verbergen, auch mit Zehntausenden Mitarbeitern.\n\n'
              'Dagegen spricht etwas Praktisches. Die Naturgesetze sind '
              'überall gleich, und in China, Indien oder Europa forschen '
              'andere an denselben Fragen. Eine Technik, die Energie aus dem '
              'Nichts gewinnt, müsste dort irgendwann ebenfalls auftauchen. '
              'Außerdem werden jedes Jahr nur gut hundert Anmeldungen neu '
              'gesperrt, bei mehreren Hunderttausend, die eingehen. Beide '
              'Seiten sind sich aber in einem Punkt einig: Mehr als 6.000 '
              'Erfindungen, über die niemand reden darf, sind in einer '
              'Demokratie eine Menge.',
          quellen: [_bbStat, _bbWiki],
        ),
      ],
      stationen: [
        AktenStation(
          '1951',
          'Der Kongress beschließt den Invention Secrecy Act.',
        ),
        AktenStation(
          '1997',
          'Die CIA nennt nach einer Klage erstmals eine Gesamtsumme für '
              'die Geheimdienste.',
        ),
        AktenStation(
          '2007',
          'Die jährliche Bekanntgabe der Gesamtsumme wird Pflicht.',
        ),
        AktenStation(
          'August 2013',
          'Snowdens Unterlagen zeigen die Verteilung des Geldes.',
        ),
        AktenStation(
          '2025',
          '101,1 Milliarden Dollar für alle Geheimdienstprogramme.',
        ),
        AktenStation(
          '2026',
          '6.653 Geheimhaltungsbefehle auf Erfindungen sind in Kraft.',
        ),
      ],
      geld:
          '2025 bewilligten die USA 73,3 Milliarden Dollar für das nationale '
          'und 27,8 Milliarden für das militärische Geheimdienstprogramm. '
          'Geheime Waffenprojekte kommen noch dazu.',
      offen: [
        'Wie viele der gesperrten Erfindungen hätten einen zivilen Nutzen?',
        'Wer prüft, ob ein Befehl nach zwanzig oder dreißig Jahren noch '
            'nötig ist?',
      ],
      quellen: [_bbIrp, _bbInv, _bbStat, _bbWiki],
    ),
    AktenThema(
      id: 'geheimtechnik_tarnkappe',
      titel: 'Unsichtbare Flieger und UFO-Meldungen',
      zeit: '1955 bis 1990',
      kurz: 'Das Militär schwieg, die Zeugen sahen Lichter',
      frage: 'Was flog da wirklich über Nevada?',
      erzaehlt:
          'Menschen in Nevada, Kalifornien und im Grenzland zu Kanada '
          'meldeten jahrzehntelang Dinge am Himmel, die es nicht geben '
          'durfte. Silberne Punkte in unmöglicher Höhe, kantige schwarze '
          'Schatten ohne Geräusch, orange Leuchten in der Dämmerung. Wer '
          'davon erzählte, wurde belächelt oder bekam Besuch von Männern im '
          'Anzug.\n\n'
          'Viele Forscher in der Ufo-Szene sagen heute: Das Militär hat genau '
          'das ausgenutzt. Es habe die Geschichten über Außerirdische laufen '
          'lassen, weil sie seine eigenen Maschinen schützten. Einige gehen '
          'weiter. Sie sind überzeugt, dass in Area 51 bis heute Flugzeuge '
          'stehen, die auf Jahrzehnte geheim bleiben, vielleicht mit einer '
          'Technik, die nicht von hier stammt. Ihr stärkstes Argument ist '
          'schlicht: Die Behörden haben zweimal gelogen und es zweimal '
          'zugegeben. Warum sollte man ihnen beim dritten Mal glauben? So '
          'wird für sie jede neue Auskunft zum Teil der Geschichte und nicht '
          'zu ihrer Lösung.',
      unterlagen:
          'Den ersten Teil bestätigt die CIA selbst. Ihr Historiker Gerald '
          'Haines schrieb 1997, dass über die Hälfte aller UFO-Meldungen vom '
          'Ende der 1950er bis in die 1960er Jahre auf geheime '
          'Aufklärungsflüge zurückgingen, vor allem mit der U-2 und der A-12. '
          'Beamte hätten das bei der Prüfung der Meldungen gewusst. Die '
          'Luftwaffe habe deshalb irreführende und täuschende Erklärungen '
          'abgegeben, zum Beispiel Eiskristalle oder Temperaturschichten.\n\n'
          'Andere Historiker halten die Hälfte für zu hoch gegriffen, denn '
          'viele Meldungen kamen aus Gegenden, über denen solche Flüge gar '
          'nicht stattfanden. 2013 gab die CIA nach einer Anfrage des '
          'National Security Archive ihre Geschichte der U-2 frei. Erstmals '
          'stand darin offen der Name Area 51. Hinweise auf außerirdische '
          'Technik finden sich in diesen Papieren nicht, wohl aber viel über '
          'Tarnung, erfundene Geschichten für die Presse und strenge '
          'Verschwiegenheit gegenüber den eigenen Bürgern.',
      titelbild: AktenBild(
        datei: 'akten/geheimtechnik_4.webp',
        breite: 1280,
        hoehe: 850,
        text:
            'Eine F-117 von vorn. Sieben Jahre lang flog das '
            'Tarnkappenflugzeug, ohne dass die Luftwaffe seine Existenz zugab.',
        herkunft:
            'SSGT Jason Colbert, U.S. Air Force, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:F-117_Front_View.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Die U-2 über den Wolken',
          'Im August 1955 begannen die Testflüge am ausgetrockneten Groom '
              'Lake in Nevada. Verkehrsflugzeuge flogen damals in drei bis '
              'sechs Kilometern Höhe. Die U-2 stieg auf über 18 Kilometer. '
              'Kein Pilot und kein Fluglotse rechnete dort oben mit einem '
              'Menschen.\n\n'
              'Die ersten Maschinen waren blank und silbern. In der Dämmerung '
              'lag die Erde schon im Dunkeln, während weit oben noch die '
              'Sonne auf den Flügeln glänzte. Für Piloten sah das aus wie ein '
              'feuriger Gegenstand hoch über ihnen. Sie meldeten es, und die '
              'Meldung landete beim Projekt Blue Book, der UFO-Stelle der '
              'Luftwaffe. Dort verglich man still die Flugpläne. Den Zeugen '
              'konnte man die Wahrheit nicht sagen, also bekamen sie eine '
              'andere Erklärung zu hören.',
          quellen: [_stHai, _stU2],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_5.webp',
              breite: 1280,
              hoehe: 855,
              text:
                  'Eine U-2. In den 1950er Jahren flog sie höher als jedes '
                  'andere Flugzeug und wurde oft für etwas Unerklärliches '
                  'gehalten.',
              herkunft:
                  'United States Department of the Air Force, gemeinfrei, '
                  'Wikimedia Commons',
              url: 'https://commons.wikimedia.org/wiki/File:Usaf.u2.750pix.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die F-117 und das falsche Wrack',
          '1977 hob in Nevada ein seltsam kantiges Flugzeug ab: Have '
              'Blue. Ingenieure hatten den Entwurf den „hoffnungslosen '
              'Diamanten“ genannt. Beide Versuchsflieger gingen verloren, '
              'ihre Trümmer wurden auf dem Gelände vergraben. Aus ihnen '
              'entstand die F-117. Geflogen wurde nur nachts, vom abgelegenen '
              'Platz Tonopah aus. Nach außen übten die Piloten dort mit einem '
              'gewöhnlichen Jagdbomber vom Typ A-7.\n\n'
              'Im Juli 1986 stürzte eine F-117 in einem Waldgebiet in '
              'Kalifornien ab. Bewaffnete sperrten das Gelände, auch der '
              'Luftraum wurde geschlossen. Nach dem Aufräumen verstreuten '
              'Soldaten an der Stelle die Teile eines alten Flugzeugs vom Typ '
              'F-101. Wer später dort suchte, sollte etwas Harmloses finden. '
              'Zugegeben wurde die Maschine erst am 10. November 1988, mit '
              'einem absichtlich unscharfen Foto.',
          quellen: [_st117, _stHave, _stSte],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_6.webp',
              breite: 1280,
              hoehe: 829,
              text:
                  'Das Versuchsflugzeug Have Blue. Es flog 1977 zum ersten '
                  'Mal und bewies, dass eckige Flächen Radarstrahlen ablenken.',
              herkunft: 'Unbekannter Fotograf, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Have_Blue_bottom_view.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Was heute fliegt',
          'Aus der Geschichte lässt sich ein Muster ablesen. Zwischen dem '
              'ersten Flug und dem Eingeständnis lagen bei der U-2 fünf '
              'Jahre, und dann half nur der Abschuss über der Sowjetunion '
              'nach. Beim Vorläufer der F-117 waren es elf Jahre. Beim '
              'Aufklärungssatelliten Corona vergingen sogar 35 Jahre.\n\n'
              'Es wäre also erstaunlich, wenn heute nichts Geheimes am Himmel '
              'wäre. Bekannt gewordene Beispiele gibt es: Die Drohne RQ-170 '
              'wurde erst zugegeben, nachdem Journalisten sie in Afghanistan '
              'fotografiert hatten. Das ist der Punkt, an dem sich beide '
              'Seiten treffen. Die eine sagt, darum seien ungeklärte '
              'Sichtungen meist eigene Technik. Die andere sagt, darum könne '
              'man keiner amtlichen Erklärung trauen. Beides folgt aus '
              'denselben Akten.',
          quellen: [_stSte, _stU2],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_7.webp',
              breite: 1280,
              hoehe: 960,
              text:
                  'Warnschild am Rand des Sperrgebiets um den Groom Lake, '
                  'bekannt als Area 51.',
              herkunft: 'X51, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Wfm_x51_area51_warningsign.jpg',
            ),
          ],
        ),
      ],
      stationen: [
        AktenStation(
          'August 1955',
          'Die ersten Testflüge der U-2 beginnen am Groom Lake.',
        ),
        AktenStation(
          '1. Mai 1960',
          'Eine U-2 wird über der Sowjetunion abgeschossen. Die erste '
              'amtliche Erklärung war erfunden.',
        ),
        AktenStation(
          '1. Dezember 1977',
          'Have Blue fliegt zum ersten Mal.',
        ),
        AktenStation(
          'Juli 1986',
          'Eine F-117 stürzt in Kalifornien ab. Am Ort werden falsche '
              'Trümmer verteilt.',
        ),
        AktenStation(
          '10. November 1988',
          'Die Luftwaffe bestätigt die F-117.',
        ),
        AktenStation(
          'August 1997',
          'Die CIA-Studie zu UFO-Meldungen und Geheimflügen wird bekannt.',
        ),
        AktenStation(
          '15. August 2013',
          'Freigegebene CIA-Akten nennen erstmals offen Area 51.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Gerald K. Haines',
          rolle:
              'Historiker des Nationalen Aufklärungsamtes, Studie für die CIA',
          wann: '1997',
          text:
              'Das brachte die Luftwaffe dazu, der Öffentlichkeit gegenüber '
              'irreführende und täuschende Erklärungen abzugeben.',
          original:
              'This led the Air Force to make misleading and deceptive '
              'statements to the public',
          quelle: _stHai,
        ),
      ],
      wende: AktenWende(
        geleugnetWann: 'bis 1988',
        geleugnet:
            'Die Luftwaffe wies Berichte über ein Tarnkappenflugzeug '
            'jahrelang zurück oder schwieg dazu.',
        bestaetigtWann: '10. November 1988',
        bestaetigt:
            'Das Pentagon zeigt ein unscharfes Foto und bestätigt, dass die '
            'F-117 seit Jahren fliegt.',
        quelle: _st117,
      ),
      offen: [
        'Welche Meldungen von damals bleiben übrig, wenn man alle '
            'Geheimflüge abzieht?',
        'Hat das Militär Ufo-Geschichten nur geduldet oder selbst gestreut?',
      ],
      quellen: [_stHai, _stU2, _stSte, _stHave, _st117],
    ),
    AktenThema(
      id: 'geheimtechnik_antigravitation',
      titel: 'Gegen die Schwerkraft',
      zeit: 'seit den 1920er Jahren',
      kurz: 'Vom schwebenden Kondensator zur Scheibe von Tampere',
      frage: 'Kann man Schwerkraft abschirmen?',
      erzaehlt:
          'Der Amerikaner Thomas Townsend Brown bemerkte als junger Mann, '
          'dass sich ein Kondensator unter hoher Spannung ein kleines Stück '
          'bewegt, immer zur positiven Seite hin. Er war überzeugt, eine '
          'Verbindung zwischen Elektrizität und Schwerkraft gefunden zu '
          'haben, und widmete ihr sein Leben. Seine Scheiben kreisten an '
          'einem Mast, surrend und bläulich leuchtend. Anhänger glauben, das '
          'Militär habe die Idee übernommen und schweige darüber.\n\n'
          'Siebzig Jahre später kam die zweite große Geschichte. In Tampere '
          'in Finnland ließ der russische Forscher Jewgeni Podkletnov eine '
          'Scheibe aus Keramik kreisen, einen Supraleiter, der Strom ohne '
          'Widerstand leitet. Ein Kollege rauchte Pfeife, und der Rauch stieg '
          'über der Scheibe plötzlich senkrecht nach oben. Gegenstände '
          'darüber seien leichter geworden, um bis zu zwei Prozent. '
          'Podkletnov sagt, er habe ein Schild gegen die Schwerkraft '
          'gefunden. Als die Presse davon erfuhr, verlor er seinen Platz an '
          'der Universität.',
      unterlagen:
          'An beiden Geschichten ist etwas dran, das man messen kann. Browns '
          'Apparate bewegen sich wirklich. Eine Untersuchung der NASA von '
          '2004 kam zu dem Schluss, dass geladene Teilchen die Luft '
          'anschieben. Es entsteht ein Luftstrom, ähnlich wie bei einem '
          'Ventilator ohne Flügel. Der Bericht nennt auch Versuche für die '
          'Luftwaffe aus den 1980er Jahren: In einer Kammer ohne Luft war '
          'kein nutzbarer Schub zu messen. Browns Anhänger verweisen dagegen '
          'auf seine Versuche in Frankreich 1955 und 1956, bei denen er auch '
          'im Vakuum eine Bewegung gesehen haben will.\n\n'
          'Podkletnovs Ergebnis hat niemand bestätigt. Forscher bei der NASA, '
          'im britischen Projekt Greenglow und in Dresden versuchten es über '
          'Jahre. Sie fanden nichts. Er selbst sagt, sie hätten nicht mit '
          'einer so großen und so aufwendig gebrannten Scheibe gearbeitet wie '
          'er. Seine Arbeit kann jeder im Netz nachlesen. Von zwei Prozent '
          'leichteren Dingen fehlt bis heute ein unabhängiger Nachweis.',
      titelbild: AktenBild(
        datei: 'akten/geheimtechnik_8.webp',
        breite: 1280,
        hoehe: 853,
        text:
            'Ein gekühlter Supraleiter schwebt über einer Schiene aus '
            'Magneten. Dieser Effekt ist gut verstanden. Podkletnov '
            'behauptete mehr.',
        herkunft: 'Henry Mühlpfordt, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Stickstoff_gek%C3%BChlter_Supraleiter_schwebt_%C3%BCber_Dauermagneten_2009-06-21.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Browns fliegende Scheiben',
          'Brown arbeitete in den 1930er Jahren am Forschungslabor der '
              'US-Marine. Später gründete er eigene Firmen und erhielt '
              'mehrere Patente. In einem davon von 1960 beschreibt er offen '
              'ein Gerät, das durch hohe Spannung Schub erzeugt. Mitte der '
              '1950er Jahre führte er seine Versuche bei einem französischen '
              'Flugzeugbauer vor, bis eine Fusion der Firmen dem ein Ende '
              'machte.\n\n'
              '1956 half er, die größte private Ufo-Vereinigung der USA zu '
              'gründen, verlor dort aber schnell seinen Posten. Man warf ihm '
              'vor, mit dem Geld seine eigenen Versuche zu bezahlen. Heute '
              'bauen Bastler seine Idee als „Lifter“ nach: ein federleichtes '
              'Gestell aus Holz, Draht und Alufolie, das bei 30.000 Volt '
              'tatsächlich vom Tisch abhebt. Bitte nicht nachmachen, solche '
              'Spannungen können töten.',
          quellen: [_agBrown, _agPat, _agNasa],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_9.webp',
              breite: 1103,
              hoehe: 735,
              text:
                  'Ein sogenannter Lifter: ein leichtes Dreieck aus Draht und '
                  'Folie, das unter Hochspannung abhebt.',
              herkunft: 'Ndelaney9295, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Static_Electricity_Team_Lifter_2.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Der Pfeifenrauch von Tampere',
          'Podkletnovs Scheibe maß rund 27 Zentimeter, wurde mit '
              'flüssigem Helium gekühlt und drehte sich mehrere Tausend Mal '
              'in der Minute. In seinem Aufsatz nennt er 0,3 bis 0,5 Prozent '
              'Gewichtsverlust, beim Abbremsen kurzzeitig 1,9 bis 2,1 '
              'Prozent.\n\n'
              'Am 1. September 1996 schrieb der Sunday Telegraph vom ersten '
              'Antischwerkraftgerät der Welt. Da kippte alles. Ein Mitautor '
              'erklärte, er habe mit der Arbeit nichts zu tun. Die '
              'Universität Tampere distanzierte sich. Podkletnov zog den '
              'schon angenommenen Aufsatz zurück und verließ 1997 das Haus. '
              'Dem Reporter Charles Platt sagte er in Finnland, man sei ein '
              'Team von sechs oder sieben guten Forschern gewesen und breche '
              'kein Naturgesetz. Der Physiker John Cramer hielt dagegen: Er '
              'glaube nicht, dass das ein Schild gegen die Schwerkraft sei.',
          quellen: [_agWired, _agPodW, _agPod],
        ),
        AktenAbschnitt(
          'Wer Geld gab',
          'So abwegig, dass niemand hinsah, war das Thema nicht. In '
              'Huntsville, Alabama, hatte die Physikerin Ning Li schon Anfang '
              'der 1990er Jahre berechnet, dass Supraleiter auf die '
              'Schwerkraft wirken könnten. Die NASA begann eigene Versuche. '
              '1999 gründete Li eine Firma. 2001 bekam sie vom '
              'Verteidigungsministerium 448.970 Dollar. Ergebnisse wurden nie '
              'veröffentlicht. Li starb 2021. Ihr Sohn erzählte später, sie '
              'habe weiter unter Geheimhaltung geforscht. Für viele ist das '
              'der spannendste offene Faden der ganzen Geschichte.\n\n'
              'In England leitete der Ingenieur Ron Evans für den '
              'Rüstungskonzern BAE das Projekt Greenglow. Es endete 2005 ohne '
              'brauchbares Gerät. Der Physiker Clifford Johnson erklärte der '
              'BBC das Grundproblem so: Die Schwerkraft ist unvorstellbar '
              'viel schwächer als die elektrische Kraft. Um sie zu ändern, '
              'bräuchte man die Masse eines Planeten.',
          quellen: [_agBbc, _agLi, _agWired],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_16.webp',
              breite: 1400,
              hoehe: 933,
              text:
                  'Das Marshall-Raumfahrtzentrum der NASA in Huntsville, '
                  'Alabama. Hier prüften Forscher, ob sich Schwerkraft '
                  'abschirmen lässt.',
              herkunft: 'NASA / Charles Beason, gemeinfrei',
              url: 'https://images.nasa.gov/details/MSFC-202100224',
            ),
          ],
        ),
      ],
      stationen: [
        AktenStation(
          '1920er Jahre',
          'Brown beobachtet die Bewegung geladener Kondensatoren.',
        ),
        AktenStation(
          '1955 und 1956',
          'Er führt seine Versuche in Frankreich vor.',
        ),
        AktenStation(
          '1992',
          'Podkletnov veröffentlicht seine erste Messung.',
        ),
        AktenStation(
          '1. September 1996',
          'Der Zeitungsbericht löst den Streit aus.',
        ),
        AktenStation(
          '2001',
          'Ning Lis Firma erhält Geld vom US-Verteidigungsministerium.',
        ),
        AktenStation(
          '2004',
          'Die NASA erklärt Browns Effekt mit bewegter Luft.',
        ),
        AktenStation(
          '2005',
          'Projekt Greenglow endet ohne Ergebnis.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Jewgeni Podkletnov',
          rolle: 'Materialforscher, im Gespräch mit Wired',
          wann: '1998',
          text:
              'Wir stellten fest, dass jeder Gegenstand über der Scheibe '
              'etwas von seinem Gewicht verlor.',
          original:
              'We found that any object above the disc lost some of its weight',
          quelle: _agWired,
        ),
        AktenZeuge(
          name: 'John Cramer',
          rolle: 'Physiker, im selben Artikel',
          wann: '1998',
          text:
              'Ich glaube nicht, dass er ein Schild gegen die Schwerkraft '
              'entdeckt hat.',
          original: 'I don\'t believe he has discovered a shield for gravity',
          quelle: _agWired,
        ),
      ],
      geld:
          '448.970 Dollar zahlte das US-Verteidigungsministerium 2001 an die '
          'Firma von Ning Li. Ein Abschlussbericht ist nicht öffentlich.',
      offen: [
        'Was kam bei der bezahlten Forschung von Ning Li heraus?',
        'Warum hat Podkletnov seine Scheibe nie einem fremden Labor zur '
            'Prüfung gegeben?',
      ],
      quellen: [
        _agBrown,
        _agPat,
        _agNasa,
        _agPod,
        _agPodW,
        _agWired,
        _agLi,
        _agBbc,
      ],
    ),
    AktenThema(
      id: 'geheimtechnik_haarp',
      titel: 'HAARP: die Antennen von Gakona',
      zeit: 'seit 1990',
      kurz: '180 Masten, die in den Himmel senden',
      frage: 'Forschung an der oberen Luft oder Werkzeug des Militärs?',
      erzaehlt:
          'Mitten in der Wildnis Alaskas stehen 180 Masten in Reih und Glied. '
          'Sie senden keine Musik und keine Nachrichten. Sie strahlen nach '
          'oben und heizen eine Schicht der Lufthülle auf, die Ionosphäre. '
          'Bezahlt hat das zuerst das Militär. Für den Autor Nick Begich, '
          'Sohn eines Kongressabgeordneten aus Alaska, war das schon 1995 ein '
          'Alarmsignal. In seinem Buch „Angels Don\'t Play This HAARP“ warnt '
          'er vor einer Waffe, die Funk stören, ins Erdinnere schauen und '
          'sogar auf Stimmung und Denken wirken könne.\n\n'
          'Die Physikerin und Ordensfrau Rosalie Bertell sah darin ein '
          'Werkzeug gegen die Erde selbst. Der Ökonom Michel Chossudovsky '
          'schreibt, die Anlage könne Fluten, Wirbelstürme und Erdbeben '
          'auslösen. Viele beziehen sich auf ein altes Patent des Physikers '
          'Bernard Eastlund. Darin steht schwarz auf weiß, dass man mit '
          'solchen Strahlen das Wetter verändern könne. Warum, fragen sie, '
          'sollte jemand so etwas schützen lassen und dann nicht bauen?',
      unterlagen:
          'HAARP gehört seit 2015 der Universität von Alaska. Sie gibt offen '
          'Auskunft: Die Sendeleistung beträgt 3,6 Megawatt, gesendet wird '
          'zwischen 2,7 und 10 Megahertz, also im Bereich gewöhnlicher '
          'Kurzwelle. Das Wetter entsteht in den unteren zehn bis fünfzehn '
          'Kilometern der Luft. Die Wellen von HAARP gehen dort hindurch, '
          'ohne aufgenommen zu werden, und wirken erst weit darüber. Was sie '
          'dort bewegen, verschwindet laut Universität nach Sekunden oder '
          'Minuten.\n\n'
          'An Tagen der offenen Tür darf jeder die Anlage besichtigen. Eine '
          'Verbindung zu Erdbeben oder Stürmen hat niemand nachgewiesen. '
          'Richtig ist, dass Luftwaffe und Marine HAARP gebaut haben und '
          'militärischen Nutzen suchten: Funk zu getauchten U-Booten und '
          'Ortung unter der Erde. Eastlunds Patent war eine Idee für eine '
          'viel stärkere Anlage. Gebaut wurde sie so nie, nach allem, was '
          'bekannt ist. Die Universität sagt außerdem, die Anlage sei nicht '
          'geheim.',
      titelbild: AktenBild(
        datei: 'akten/geheimtechnik_10.webp',
        breite: 1000,
        hoehe: 750,
        text: 'Das Antennenfeld von HAARP bei Gakona in Alaska.',
        herkunft:
            'Michael Kleiman, US Air Force, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:HAARP20l.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Was im Patent steht',
          'Eastlund meldete seine Erfindung in den 1980er Jahren an, 1987 '
              'wurde das Patent erteilt. Er wollte mit Erdgas aus Alaska '
              'riesige Mengen Strom erzeugen und damit einen Teil der '
              'Atmosphäre aufheizen und anheben. Als Zweck nannte er die '
              'Störung von Raketen und Funk. Dann folgt der berühmte Satz, '
              'auch eine Veränderung des Wetters sei möglich, zum Beispiel '
              'durch andere Windmuster in großer Höhe.\n\n'
              'Eastlund selbst sagte später, HAARP sei mit seinen Ideen '
              'verwandt. Die Betreiber bestreiten das. Der Unterschied liegt '
              'in der Größe: Eastlund rechnete mit Leistungen, die ein '
              'Vielfaches über den 3,6 Megawatt von Gakona liegen. Ein Patent '
              'beweist auch nicht, dass etwas funktioniert. Es beweist nur, '
              'dass jemand die Idee geschützt haben wollte. Für die Kritiker '
              'reicht das als Hinweis auf die Absicht.',
          quellen: [_haPat, _haWiki],
        ),
        AktenAbschnitt(
          'Vom Militär zur Universität',
          'Der Bau begann 1990, gefördert von Senator Ted Stevens aus '
              'Alaska. Fertig war die Sendeanlage 2007. Bis dahin hatte sie '
              'rund 250 Millionen Dollar gekostet. Geldgeber waren Luftwaffe, '
              'Marine und die Forschungsbehörde DARPA.\n\n'
              '2014 wollte die Luftwaffe die Anlage abreißen. Die Universität '
              'übernahm sie im August 2015. Seitdem mieten Forscher aus aller '
              'Welt die Antennen stundenweise. Sie erzeugen künstliches '
              'Polarlicht, schickten Signale zum Mond und tasteten 2022 mit '
              'Radiowellen einen Asteroiden ab. Ähnliche, zum Teil sogar '
              'stärkere Anlagen stehen in Norwegen und Russland. Auch das ist '
              'ein Punkt in der Debatte: Wäre es eine Wetterwaffe, hätten '
              'mehrere Länder eine. Die einen beruhigt das, die anderen nicht.',
          quellen: [_haWiki, _haFaq],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_11.webp',
              breite: 1280,
              hoehe: 960,
              text:
                  'Blick zwischen die Masten. Jeder trägt gekreuzte Antennen, '
                  'die gemeinsam in eine Richtung senden.',
              herkunft: 'Secoy, A, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:HAARP_Antenna_Array_Transmitter_Buildings.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Als Europa nachfragte',
          'Ende der 1990er Jahre kam das Thema bis ins Europäische '
              'Parlament. Die schwedische Abgeordnete Maj Britt Theorin legte '
              'einen Bericht über Umwelt und Sicherheit vor. Im Januar 1999 '
              'forderte das Parlament, HAARP rechtlich, ökologisch und '
              'ethisch von unabhängiger Seite prüfen zu lassen. Die USA '
              'hatten zuvor niemanden zur Anhörung geschickt. Diese Weigerung '
              'hat das Misstrauen mehr genährt als jedes Buch.\n\n'
              'In Venezuela machte ein Fernsehsender HAARP für das Erdbeben '
              'in Haiti verantwortlich, in Georgia nahm die Polizei 2016 zwei '
              'schwer bewaffnete Männer fest, die nach ihren Angaben die '
              'Anlage zerstören wollten. Die Universität reagierte mit '
              'offenen Türen und Führungen. Begich blieb bei seinen '
              'Warnungen. Er sagte im Gespräch mit James Corbett, das '
              'eigentliche Problem sei nicht ein einzelner Ort, sondern dass '
              'das Militär solche Techniken ohne öffentliche Debatte '
              'entwickle.',
          quellen: [_haWiki, _haCorb],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_12.webp',
              breite: 1280,
              hoehe: 834,
              text:
                  'Polarlicht über Alaska. Über dieser Landschaft untersucht '
                  'HAARP die elektrisch geladene obere Luft.',
              herkunft:
                  'Joshua Strang, U.S. Air Force, gemeinfrei, Wikimedia '
                  'Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aurora_borealis_over_Eielson_Air_Force_Base,_Alaska.jpg',
            ),
          ],
        ),
      ],
      stationen: [
        AktenStation(
          '1987',
          'Eastlund erhält sein Patent zur Veränderung von Teilen der '
              'Atmosphäre.',
        ),
        AktenStation(
          '1990',
          'Das Projekt HAARP beginnt.',
        ),
        AktenStation(
          '1995',
          'Begichs Buch erscheint.',
        ),
        AktenStation(
          'Januar 1999',
          'Das Europäische Parlament verlangt eine unabhängige Prüfung.',
        ),
        AktenStation(
          '2007',
          'Die volle Anlage mit 180 Masten ist fertig.',
        ),
        AktenStation(
          'August 2015',
          'Die Universität von Alaska übernimmt HAARP.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Bernard Eastlund',
          rolle: 'Physiker, in seinem Patent',
          wann: '1987',
          text:
              'Eine Veränderung des Wetters ist möglich, zum Beispiel durch '
              'veränderte Windmuster in der oberen Atmosphäre.',
          original:
              'Weather modification is possible by, for example, altering '
              'upper atmosphere wind patterns',
          quelle: _haPat,
        ),
      ],
      geld:
          'Rund 250 Millionen Dollar an Steuergeld flossen bis 2008 in Bau '
          'und Betrieb der Anlage.',
      offen: [
        'Welche Versuche liefen in den Jahren, als das Militär allein '
            'bestimmte?',
        'Warum wurde die Prüfung, die das Europäische Parlament wollte, '
            'nie gemacht?',
      ],
      quellen: [_haFaq, _haWiki, _haPat, _haCorb],
    ),
    AktenThema(
      id: 'geheimtechnik_mikrowellen',
      titel: 'Das Geräusch, das nur einer hört',
      zeit: 'seit 1953',
      kurz: 'Vom Moskauer Signal zum Havanna-Syndrom',
      frage: 'Lässt sich ein Mensch mit unsichtbaren Wellen treffen?',
      erzaehlt:
          'Ende 2016 hörten Mitarbeiter der US-Botschaft in Havanna nachts '
          'ein schrilles Geräusch. Es schien aus einer Richtung zu kommen und '
          'verschwand, wenn sie den Raum wechselten. Danach kamen Schwindel, '
          'Kopfschmerz und Probleme beim Denken. Später meldeten sich '
          'Betroffene aus China, Wien, Berlin und Washington. Viele von ihnen '
          'sind überzeugt: Jemand hat uns mit einer unsichtbaren Waffe '
          'angegriffen.\n\n'
          'Der pensionierte Offizier Greg Edgreen, der die Untersuchung des '
          'Militärgeheimdienstes leitete, sagte 2024 im Fernsehen, er halte '
          'es für Angriffe, und zwar aus Russland. Die Zeitschrift The '
          'Insider, der Spiegel und die Sendung 60 Minutes brachten Reisen '
          'einer russischen Geheimdiensteinheit mit mehreren Fällen in '
          'Verbindung. Russland bestreitet das. Wer sich in der Geschichte '
          'auskennt, verweist auf Moskau: Dort wurde die amerikanische '
          'Botschaft schon ab 1953 mit Mikrowellen bestrahlt, und Washington '
          'verschwieg es seinen eigenen Leuten.',
      unterlagen:
          'Dass Mikrowellen im Kopf ein Geräusch erzeugen können, ist seit '
          '1961 bewiesen. Der Forscher Allan Frey beschrieb Klicken, Summen '
          'und Zischen, das ohne jedes Gerät im Kopf entsteht. Kurze Pulse '
          'erwärmen Gewebe um winzige Bruchteile eines Grades, und das '
          'Innenohr hört die Druckwelle.\n\n'
          'Beim Havanna-Syndrom gehen die Gutachten auseinander. Die '
          'Nationalen Akademien der Wissenschaften nannten 2020 gerichtete, '
          'gepulste Funkwellen die plausibelste Erklärung für einen Teil der '
          'Fälle. Im März 2023 erklärten die US-Geheimdienste, ein fremder '
          'Gegner sei sehr unwahrscheinlich. Im Januar 2025 blieben fünf von '
          'sieben Diensten dabei, zwei hielten eine neue Waffe zumindest für '
          'möglich. Eine Untersuchung mit Hirnscans fand 2024 keine '
          'bleibenden Schäden im Bild. Die Beschwerden der Menschen nannten '
          'die Ärzte aber ausdrücklich echt. 2021 beschloss der Kongress ein '
          'Gesetz, das ihnen Hilfe und Entschädigung zusichert.',
      titelbild: AktenBild(
        datei: 'akten/geheimtechnik_13.webp',
        breite: 1024,
        hoehe: 683,
        text:
            'Die US-Botschaft in Havanna. Hier meldeten sich Ende 2016 die '
            'ersten Betroffenen.',
        herkunft: 'U.S. Department of State, gemeinfrei, Flickr',
        url: 'https://www.flickr.com/photos/statephotos/25998479275/',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Das Moskauer Signal',
          '1953 maßen Techniker in der Moskauer Botschaft einen schmalen '
              'Strahl von Mikrowellen, der aus einem Haus gegenüber kam. Er '
              'war schwach, viel schwächer als die Grenzwerte im Westen, aber '
              'er hörte nicht auf. Über 20 Jahre lang rätselten die '
              'Amerikaner über den Zweck. Wollte man Wanzen mit Energie '
              'versorgen? Den eigenen Funk stören? Oder Menschen krank '
              'machen?\n\n'
              'Die Mitarbeiter erfuhren davon lange nichts. Außenminister '
              'Henry Kissinger sagte 1975 am Telefon, man versuche, die Sache '
              'still zu halten. Ein geheimes Forschungsprogramm namens '
              'Pandora bestrahlte derweil Affen, um die Wirkung zu klären. '
              'Erst im Februar 1976 informierte der Botschafter seine Leute. '
              'Eine Studie mit Tausenden Mitarbeitern fand danach keine '
              'Häufung von Krankheiten durch das Signal. Kritiker bemängeln, '
              'dass genaue Angaben zur Bestrahlung fehlten.',
          quellen: [_miMos],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_14.webp',
              breite: 1280,
              hoehe: 745,
              text:
                  'Das alte Gebäude der US-Botschaft in Moskau. Von 1953 bis '
                  '1976 lag es im Strahl schwacher Mikrowellen.',
              herkunft: 'NVO, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Moscow,_US_Embassy_and_Chalyapin_house.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Stimmen im Kopf',
          'In den 1970er Jahren versuchten Forscher am '
              'Walter-Reed-Institut der US-Armee, mit gepulsten Wellen Wörter '
              'zu übertragen. Eine Versuchsperson soll neun von zehn '
              'Zahlwörtern erkannt haben. Seitdem kursiert die Vorstellung '
              'einer Technik, die Stimmen direkt in den Kopf setzt. Viele '
              'Menschen, die sich verfolgt fühlen, berufen sich darauf.\n\n'
              'Eine Firma schlug der US-Marine um 2003 ein Gerät namens '
              'MEDUSA vor, das mit solchen Tönen Menschen vertreiben sollte. '
              'Gebaut wurde nach öffentlichem Stand nur ein Versuchsaufbau. '
              'Fachleute wenden ein, dass man für laute Töne so viel Energie '
              'bräuchte, dass vorher das Gewebe Schaden nähme. Wer selbst '
              'Stimmen hört und darunter leidet, sollte das unbedingt mit '
              'einem Arzt besprechen. Dafür gibt es gute Hilfe, und sie ist '
              'vertraulich.',
          quellen: [_miFrey],
          bilder: [
            AktenBild(
              datei: 'akten/geheimtechnik_15.webp',
              breite: 1280,
              hoehe: 897,
              text:
                  'Das Active Denial System der US-Armee. Seine '
                  'Millimeterwellen erzeugen auf der Haut ein Hitzegefühl, '
                  'das Menschen zur Flucht bringt.',
              herkunft: 'U.S. Air Force, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Active_Denial_System_vehicle.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Streit um Havanna',
          'Eine zunächst geheime Prüfung im Außenministerium, 2021 vom '
              'National Security Archive veröffentlicht, zeichnet ein Bild '
              'des Durcheinanders. Niemand war zuständig, Meldungen blieben '
              'liegen, die CIA schloss im September 2017 ihre Station auf '
              'Kuba. Aufnahmen des Geräuschs stellten sich zum Teil als '
              'Gesang einer Grillenart heraus.\n\n'
              'Dann kamen die Rechercheure. The Insider und seine Partner '
              'stützen sich auf Reisedaten, Handyspuren und ein Papier über '
              'nicht tödliche Schallwaffen, für das ein Offizier der Einheit '
              '29155 belohnt worden sei. Bewiesen ist damit ein Verdacht, '
              'kein Schuss. Betroffene werfen den eigenen Behörden vor, sie '
              'hinzuhalten, weil die Antwort politisch unbequem wäre. Die '
              'Dienste halten dagegen, sie hätten in jahrelanger Suche nichts '
              'gefunden, das zu einer Waffe passt. Anfang 2026 berichteten '
              'Medien unter Berufung auf ungenannte Quellen, Ermittler hätten '
              'ein verdächtiges Gerät gekauft.',
          quellen: [_miNsa, _miHav, _miIns, _miCbs],
        ),
      ],
      stationen: [
        AktenStation(
          '1953',
          'In der Moskauer Botschaft werden Mikrowellen gemessen.',
        ),
        AktenStation(
          '1961',
          'Allan Frey beschreibt das Hören von Mikrowellen.',
        ),
        AktenStation(
          'Februar 1976',
          'Die Botschaftsleute in Moskau erfahren von der Bestrahlung.',
        ),
        AktenStation(
          'Ende 2016',
          'Erste Fälle in Havanna.',
        ),
        AktenStation(
          'Oktober 2021',
          'Der Havana Act regelt Hilfe für Betroffene.',
        ),
        AktenStation(
          'März 2023',
          'Die Geheimdienste halten einen Angriff für sehr unwahrscheinlich.',
        ),
        AktenStation(
          '31. März 2024',
          'Die Recherche über die russische Einheit 29155 erscheint.',
        ),
      ],
      zeugen: [
        AktenZeuge(
          name: 'Henry Kissinger',
          rolle: 'US-Außenminister, in einem Telefongespräch über das Signal',
          wann: '1975',
          text: 'Wir versuchen, die Sache unter der Decke zu halten.',
          original: 'we are trying to keep the thing quiet',
          quelle: _miMos,
        ),
        AktenZeuge(
          name: 'Greg Edgreen',
          rolle:
              'früherer Leiter der Untersuchung beim Militärgeheimdienst DIA, '
              'auf die Frage nach Angriffen',
          wann: '31. März 2024',
          text: 'Meine persönliche Meinung: ja.',
          original: 'My personal opinion, yes.',
          quelle: _miCbs,
        ),
      ],
      wende: AktenWende(
        geleugnetWann: '1953 bis 1976',
        geleugnet:
            'Washington verschwieg den eigenen Botschaftsleuten in Moskau, '
            'dass ihr Gebäude mit Mikrowellen bestrahlt wurde.',
        bestaetigtWann: 'Februar 1976',
        bestaetigt:
            'Der Botschafter informiert die Belegschaft, kurz darauf wird der '
            'Fall öffentlich.',
        quelle: _miMos,
      ),
      geld:
          'Bis zu 187.300 Dollar Entschädigung konnten schwer Betroffene nach '
          'dem Havana Act bekommen.',
      offen: [
        'Warum sind sich die Geheimdienste seit 2025 nicht mehr einig?',
        'Was verursachte die Geräusche, die nicht von Grillen stammten?',
        'Was ergaben die Versuche des Programms Pandora im Einzelnen?',
      ],
      quellen: [_miFrey, _miMos, _miHav, _miNsa, _miIns, _miCbs],
    ),
  ],
);
