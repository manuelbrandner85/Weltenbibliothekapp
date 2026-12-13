import 'akten_modell.dart';

const _ilLmu = AktenQuelle(
  'Universität München: Das Jahr 1776, Gründung des Ordens',
  'https://www.lmu.de/de/die-lmu/die-lmu-auf-einen-blick/geschichte/1776/index.html',
);

const _ilEngel = AktenQuelle(
  'Leopold Engel: Geschichte des Illuminaten-Ordens, 1906, mit dem Wortlaut '
      'der Verbote',
  'https://de.wikisource.org/wiki/Geschichte_des_Illuminaten-Ordens/Die_Ordensverfolgung_in_Bayern',
);

const _ilErfurt = AktenQuelle(
  'Universität Erfurt, Forschungszentrum Gotha: 250 Jahre Illuminatenorden, '
      '2026',
  'https://www.uni-erfurt.de/universitaet/arbeiten-an-der-universitaet/personal-und-kompetenzentwicklung/veranstaltungen/event-detail/250-jahre-illuminatenorden-neue-forschung-rueckt-gotha-ins-zentrum',
);

const _ilWiki = AktenQuelle(
  'Wikipedia: Illuminatenorden',
  'https://de.wikipedia.org/wiki/Illuminatenorden',
);

const _teChinon = AktenQuelle(
  'Wikipedia (englisch): Chinon Parchment',
  'https://en.wikipedia.org/wiki/Chinon_Parchment',
);

const _teWiki = AktenQuelle(
  'Wikipedia: Templerorden',
  'https://de.wikipedia.org/wiki/Templerorden',
);

const _frUshmm = AktenQuelle(
  'United States Holocaust Memorial Museum: Freimaurerei im NS-Staat',
  'https://encyclopedia.ushmm.org/content/en/article/freemasonry-under-the-nazi-regime',
);

const _frVat = AktenQuelle(
  'Vatikan, Kongregation für die Glaubenslehre: Erklärung vom 26. November '
      '1983',
  'https://www.vatican.va/roman_curia/congregations/cfaith/documents/rc_con_cfaith_doc_19831126_declaration-masonic_ge.html',
);

const _frWiki = AktenQuelle(
  'Wikipedia: Geschichte der Freimaurerei',
  'https://de.wikipedia.org/wiki/Geschichte_der_Freimaurerei',
);

const _frAllg = AktenQuelle(
  'Wikipedia: Freimaurerei',
  'https://de.wikipedia.org/wiki/Freimaurerei',
);

const _frProt = AktenQuelle(
  'United States Holocaust Memorial Museum: Die „Protokolle der Weisen von '
      'Zion“',
  'https://encyclopedia.ushmm.org/content/en/article/protocols-of-the-elders-of-zion',
);

const _frBern = AktenQuelle(
  'Wikipedia (englisch): Berner Prozess',
  'https://en.wikipedia.org/wiki/Berne_Trial',
);

const _roWiki = AktenQuelle(
  'Wikipedia: Rosenkreuzer',
  'https://de.wikipedia.org/wiki/Rosenkreuzer',
);

const _roSpec = AktenQuelle(
  'Wikipedia: Daniel Mögling, der als Theophilus Schweighardt schrieb',
  'https://de.wikipedia.org/wiki/Daniel_M%C3%B6gling',
);

const _roFama = AktenQuelle(
  'Wikipedia (englisch): Fama Fraternitatis',
  'https://en.wikipedia.org/wiki/Fama_Fraternitatis',
);

const _skWiki = AktenQuelle(
  'Wikipedia (englisch): Skull and Bones',
  'https://en.wikipedia.org/wiki/Skull_and_Bones',
);

const _p2Rel = AktenQuelle(
  'Italienisches Parlament: Mehrheitsbericht der Kommission Anselmi, 1984',
  'https://www.stragi.it/archivio/doc/508.pdf',
);

const _p2Fil = AktenQuelle(
  'Filodiritto: Die Schlussfolgerungen der Kommission Anselmi',
  'https://www.filodiritto.com/loggia-p2-le-conclusioni-della-commissione-anselmi',
);

const _p2Wiki = AktenQuelle(
  'Wikipedia (englisch): Propaganda Due',
  'https://en.wikipedia.org/wiki/Propaganda_Due',
);

const _saHilfe = AktenQuelle(
  'Hilfe-Portal Sexueller Missbrauch: Hilfe-Telefon',
  'https://www.hilfe-portal-missbrauch.de/hilfe-telefon',
);

const _saLan = AktenQuelle(
  'FBI, Kenneth Lanning: Investigator’s Guide to Allegations of „Ritual“ '
      'Child Abuse, Januar 1992',
  'https://www.ojp.gov/pdffiles1/Digitization/136592NCJRS.pdf',
);

const _saAbs = AktenQuelle(
  'US-Justizministerium: Zusammenfassung des Lanning-Berichts',
  'https://www.ojp.gov/ncjrs/virtual-library/abstracts/investigators-guide-allegations-ritual-child-abuse',
);

const _saMc = AktenQuelle(
  'Wikipedia (englisch): Der McMartin-Prozess',
  'https://en.wikipedia.org/wiki/McMartin_preschool_trial',
);

const _saWiki = AktenQuelle(
  'Wikipedia (englisch): Satanic panic',
  'https://en.wikipedia.org/wiki/Satanic_panic',
);

/// Secret societies: what is told and what edicts, trials and reports say.
const geheimbuendeBereich = AktenBereich(
  id: 'geheimbuende',
  titel: 'Geheimbünde',
  kurz: 'Orden, Logen und ihre Prozesse',
  einleitung:
      'Über geheime Gesellschaften wird seit Jahrhunderten viel erzählt. Oft '
      'gibt es dazu Edikte, Verhörprotokolle und Parlamentsberichte. Hier '
      'liest du beides nebeneinander.',
  foto: 'assets/images/tools/vorhang_symbole.webp',
  hinweis:
      'In vielen Erzählungen über Geheimbünde stecken alte Feindbilder gegen '
      'Juden. Die Schrift „Die Protokolle der Weisen von Zion“ wurde 1935 '
      'von einem Gericht in Bern als Fälschung eingestuft. Solche Deutungen '
      'haben hier keinen Platz.',
  themen: [
    AktenThema(
      id: 'geheimbuende_illuminaten',
      titel: 'Der Illuminatenorden',
      zeit: '1776 bis 1787',
      kurz: 'Elf Jahre Orden, 250 Jahre Erzählung',
      erzaehlt: 'Kaum ein Name taucht in Videos so oft auf. Erzählt wird, der '
          'Orden sei nach dem Verbot nur abgetaucht und lenke seither '
          'Revolutionen, Banken und Popmusik. Die ersten, die so etwas '
          'schrieben, waren der frühere Jesuit Augustin Barruel und der '
          'Schotte John Robison. Beide erklärten in den 1790er Jahren die '
          'Französische Revolution als Werk der Illuminaten. Heute gelten '
          'Auge und Pyramide auf der Ein-Dollar-Note als ihr Zeichen. Viele '
          'Erzähler verweisen auch auf das Gründungsdatum 1. Mai 1776, zwei '
          'Monate vor der Unabhängigkeitserklärung der USA.',
      unterlagen: 'Adam Weishaupt, Professor für Kirchenrecht in Ingolstadt, '
          'gründete den Bund am 1. Mai 1776 mit fünf Studenten. Die '
          'Universität München beschreibt sein Ziel so: Eine durch Erziehung '
          'und Überwachung geformte Elite sollte Schlüsselstellen im Staat '
          'besetzen und die Fürstenherrschaft Schritt für Schritt aushöhlen. '
          'Das gelang zum Teil, in der bayerischen Zensurbehörde saßen '
          'zeitweise überwiegend Mitglieder. Kurfürst Karl Theodor verbot '
          '1784 alle Verbindungen ohne Genehmigung und nannte 1785 die '
          'Illuminaten beim Namen. Seine Regierung ließ die beschlagnahmten '
          'Papiere 1787 drucken. Nach Forschungen in Gotha, die 2026 '
          'vorgestellt wurden, bestand der Orden noch bis 1787 und hatte '
          'dort seine letzte Zentrale. Als Zeichen benutzte er die Eule der '
          'Minerva.',
      titelbild: AktenBild(
        datei: 'akten/geheimbuende_1.webp',
        breite: 670,
        hoehe: 1327,
        text: 'Titelblatt von Weishaupts Verteidigungsschrift, 1788. Die Eule '
            'auf dem Buch war das Zeichen des Ordens.',
        herkunft: 'Adam Weishaupt, 1788, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Minerval_insignia.png',
      ),
      stationen: [
        AktenStation(
          '1. Mai 1776',
          'Weishaupt gründet den Bund der Perfektibilisten, der später '
              'Illuminatenorden heißt.',
        ),
        AktenStation(
          '1780',
          'Etwa 60 Mitglieder. Adolph Freiherr Knigge tritt ein und wirbt '
              'erfolgreich unter Freimaurern.',
        ),
        AktenStation(
          '1784',
          'Knigge verlässt den Orden im Streit mit Weishaupt.',
        ),
        AktenStation(
          '22. Juni 1784',
          'Erstes Edikt gegen geheime Verbindungen.',
        ),
        AktenStation(
          '2. März 1785',
          'Das zweite Edikt nennt Illuminaten und Freimaurer. Weishaupt '
              'verliert seinen Lehrstuhl und flieht.',
        ),
        AktenStation(
          'März 1787',
          'Die Regierung veröffentlicht die „Originalschriften“ aus den '
              'Hausdurchsuchungen.',
        ),
        AktenStation(
          '16. August 1787',
          'Ein drittes Edikt droht für das Anwerben mit dem Tod.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Wie der Orden arbeitete',
          'Neue Mitglieder kamen in Minervalkirchen, lasen vorgeschriebene '
              'Bücher und schrieben Berichte über sich und andere. Alle trugen '
              'Decknamen, Weishaupt hieß Spartacus. Niederlassungen oder '
              'einzelne Mitglieder sind an etwa 90 Orten bekannt, allein in Wien '
              'waren es vier Gruppen. Auch Goethe, Herder und Herzog Ernst von '
              'Sachsen-Gotha gehörten zeitweise dazu.',
          quellen: [
            _ilWiki,
          ],
          bilder: [
            AktenBild(
              datei: 'akten/geheimbuende_3.webp',
              breite: 452,
              hoehe: 596,
              text: 'Adolph Freiherr Knigge, der erfolgreichste Werber des '
                  'Ordens.',
              herkunft: 'Unbekannter Maler, Wikimedia Commons, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Knigge_Freiherr.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Der Wortlaut der Verbote',
          'Das Edikt vom 22. Juni 1784 erklärt jede Verbindung ohne '
              '„öffentliche Authorität“ für verdächtig und gefährlich. Am 16. '
              'August 1785 folgten Strafen für Beamte, die sich nicht meldeten, '
              'und Belohnungen für Anzeigen. Wer anzeigte, dessen Name blieb '
              'geheim. Der Text steht in der Darstellung von Leopold Engel.',
          quellen: [
            _ilEngel,
          ],
          bilder: [
            AktenBild(
              datei: 'akten/geheimbuende_2.webp',
              breite: 395,
              hoehe: 553,
              text: 'Kurfürst Karl Theodor von Bayern, der die geheimen '
                  'Verbindungen verbot.',
              herkunft: 'Heinrich Carl Brandt, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:1724_Carl_Theodor.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die beschlagnahmten Papiere',
          'Bei dem Hofrat Franz Xaver von Zwackh fanden die Behörden Briefe, '
              'Gradtexte und Listen. Die Regierung druckte sie, damit jeder sie '
              'prüfen konnte. Eine zweite große Sammlung, die Schwedenkiste, kam '
              'aus Gotha und ist seit 1990 zugänglich. Aus ihr stammt viel von '
              'dem, was Forscher heute über die letzten Jahre wissen.',
          quellen: [
            _ilWiki,
            _ilErfurt,
          ],
        ),
        AktenAbschnitt(
          'Auge und Pyramide',
          'Die Verbindung zur Ein-Dollar-Note ist vor allem durch Romane '
              'bekannt geworden, ebenso die Zahl 23. In den überlieferten '
              'Papieren des Ordens kommen diese Zeichen nicht vor. Dort steht '
              'nur die Eule der Minerva, das Tier der römischen Göttin der '
              'Weisheit.',
          quellen: [
            _ilWiki,
          ],
        ),
      ],
      frage:
          'Warum wird gerade ein Bund, der verboten und dessen Post gedruckt '
          'wurde, für allmächtig gehalten?',
      quellen: [
        _ilErfurt,
        _ilLmu,
        _ilEngel,
        _ilWiki,
      ],
    ),
    AktenThema(
      id: 'geheimbuende_templer',
      titel: 'Der Prozess gegen die Templer',
      zeit: '1307 bis 1314',
      kurz: 'Verhaftung am Freitag, dem 13.',
      erzaehlt:
          'Romane und Dokumentarfilme erzählen, die Templer hätten unter dem '
          'Tempelberg in Jerusalem etwas gefunden: den Gral, die Bundeslade '
          'oder Schriften, die der Kirche gefährlich waren. Kurz vor der '
          'Verhaftung soll eine Flotte mit dem Schatz aus La Rochelle '
          'ausgelaufen sein, nach Schottland, Portugal oder über den '
          'Atlantik. Der letzte Großmeister Jacques de Molay habe auf dem '
          'Scheiterhaufen König und Papst verflucht, und beide starben noch '
          'im selben Jahr. Manche leiten den Unglückstag Freitag, der 13. '
          'von der Verhaftung ab. Andere sehen die Freimaurer als Erben des '
          'Ordens.',
      unterlagen:
          'König Philipp IV. ließ die Templer in Frankreich am 13. Oktober '
          '1307 festnehmen. Der Befehl war schon am 14. September versiegelt '
          'verschickt worden. Vorgeworfen wurden ihnen unter anderem das '
          'Verleugnen Christi, das Anspucken des Kreuzes und die Anbetung '
          'eines Götzen. Viele gestanden unter Folter und widerriefen '
          'später. Im August 1308 befragten drei Kardinäle die Ordensleitung '
          'in der Burg Chinon und sprachen sie von der Kirchenstrafe los. '
          'Das Pergament darüber fand die Historikerin Barbara Frale 2001 im '
          'Vatikanischen Archiv. Trotzdem hob Papst Clemens V. den Orden '
          '1312 auf, ohne ihn zu verurteilen, und gab die Güter an die '
          'Johanniter.',
      titelbild: AktenBild(
        datei: 'akten/geheimbuende_5.webp',
        breite: 777,
        hoehe: 810,
        text: 'Das Pergament von Chinon aus dem August 1308.',
        herkunft: 'Vatikanisches Archiv, 1308, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Pergamino_de_chinon.jpg',
      ),
      stationen: [
        AktenStation(
          '14. September 1307',
          'Geheimer Haftbefehl des Königs.',
        ),
        AktenStation(
          '13. Oktober 1307',
          'Verhaftungen in ganz Frankreich.',
        ),
        AktenStation(
          '24. Dezember 1307',
          'De Molay widerruft sein Geständnis.',
        ),
        AktenStation(
          '17. bis 20. August 1308',
          'Verhöre in Chinon.',
        ),
        AktenStation(
          '12. Mai 1310',
          '54 Templer werden bei Paris verbrannt.',
        ),
        AktenStation(
          '22. März 1312',
          'Papst Clemens V. hebt den Orden auf.',
        ),
        AktenStation(
          '18. März 1314',
          'De Molay und Geoffroy de Charnay sterben auf dem Scheiterhaufen.',
        ),
        AktenStation(
          '25. Oktober 2007',
          'Der Vatikan gibt die Prozessakten als Druck heraus.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Was im Pergament von Chinon steht',
          'Das Blatt trägt im Archiv die Nummer D 217, eine Abschrift D 218. '
              'De Molay sagte aus, er sei nicht durch Drohung zum Geständnis '
              'gebracht worden. Mehrere Befragte gaben zu, Christus bei der '
              'Aufnahme verleugnet zu haben, aber nur mit Worten. Nur Hugues de '
              'Pairaud wollte den Kopf eines Götzen gesehen haben. Die Kardinäle '
              'nahmen sie wieder in die Gemeinschaft der Kirche auf. Schon 1693 '
              'hatte Étienne Baluze einen Brief der Kardinäle gedruckt, in dem '
              'sie dem König von der Lossprechung berichten.',
          quellen: [
            _teChinon,
          ],
        ),
        AktenAbschnitt(
          'Warum der König zugriff',
          'Die Templer verwalteten Geld und erfanden eine Art Kreditbrief. '
              'Rund 15.000 Mitglieder betreuten etwa 9.000 Besitzungen in ganz '
              'Europa. Viele sehen in diesem Reichtum das Motiv des Königs. '
              'Todesurteile wurden nur in Frankreich vollstreckt, am Papstsitz '
              'Avignon kein einziges.',
          quellen: [
            _teWiki,
          ],
          bilder: [
            AktenBild(
              datei: 'akten/geheimbuende_4.webp',
              breite: 500,
              hoehe: 370,
              text: 'Verbrennung von Templern, Zeichnung aus einer Chronik des '
                  '14. Jahrhunderts.',
              herkunft: 'Unbekannter Zeichner, 14. Jahrhundert, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Templars_on_Stake.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Was aus den Templern wurde',
          'Überlebende Brüder schlossen sich anderen Orden an, in '
              'Deutschland teilweise dem Deutschen Orden. In Portugal ging aus '
              'ehemaligen Templern der Christusorden hervor. Dass Freimaurer von '
              'ihnen abstammen, schrieb im 18. Jahrhundert als einer der Ersten '
              'der Freiherr von Hund. Er berief sich auf unbekannte Obere, die '
              'nur er kenne.',
          quellen: [
            _teWiki,
          ],
        ),
      ],
      frage: 'Wem würdest du ein Geständnis glauben, das unter Folter entstand '
          'und später widerrufen wurde?',
      quellen: [
        _teChinon,
        _teWiki,
      ],
    ),
    AktenThema(
      id: 'geheimbuende_freimaurer',
      titel: 'Freimaurer, Grade und Verbote',
      zeit: '1717 bis heute',
      kurz: 'Warum Päpste und Diktatoren die Logen verboten',
      erzaehlt:
          'Videos erzählen von einem inneren Kreis, der erst ab dem 33. Grad '
          'die Wahrheit erfahre. Die unteren Mitglieder wüssten nicht, wem '
          'sie dienen. Als Hinweise gelten Handschläge, Winkel und Zirkel an '
          'Gebäuden und berühmte Brüder wie George Washington. Frühere '
          'Mitglieder haben ganze Bücher über Rituale veröffentlicht. '
          'Freimaurer antworten, ihre Arbeit sei nicht geheim, sondern '
          'vertraulich. Sie beschreiben sie als Schule der Selbsterziehung '
          'mit Symbolen aus dem Bauhandwerk.',
      unterlagen:
          'Am 24. Juni 1717 schlossen sich vier Londoner Logen zusammen, '
          '1723 erschienen ihre Regeln als Buch. Zwischen 1720 und 1730 '
          'entstanden die drei Grade Lehrling, Geselle und Meister. Weitere '
          'Stufen wie der 33. Grad gehören zu zusätzlichen Systemen. Papst '
          'Clemens XII. verbot Katholiken 1738 den Beitritt, und der Vatikan '
          'bestätigte 1983, dass sich sein negatives Urteil nicht geändert '
          'hat. Das NS-Regime erklärte die Logen am 28. Oktober 1934 für '
          'staatsfeindlich und löste am 17. August 1935 die letzten auf. Ihr '
          'Besitz wurde beschlagnahmt. Wie viele Menschen allein wegen ihrer '
          'Logenzugehörigkeit in Lager kamen, ist nach Angabe des '
          'Holocaust-Museums in Washington nicht bekannt.',
      titelbild: AktenBild(
        datei: 'akten/geheimbuende_6.webp',
        breite: 852,
        hoehe: 1137,
        text: 'Das Londoner Wirtshaus „Goose and Gridiron“, in dem 1717 die '
            'Großloge gegründet wurde.',
        herkunft: 'Unbekannter Zeichner, Wikimedia Commons, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Goose_and_Gridiron.jpg',
      ),
      stationen: [
        AktenStation(
          '24. Juni 1717',
          'Gründung der Großloge in London.',
        ),
        AktenStation(
          '1723',
          'James Anderson veröffentlicht die „Alten Pflichten“.',
        ),
        AktenStation(
          '1738',
          'Die päpstliche Bulle „In eminenti“ verbietet die Mitgliedschaft.',
        ),
        AktenStation(
          'Anfang 1934',
          'Das Parteigericht der NSDAP schließt Freimaurer aus, die 1933 '
              'noch in einer Loge waren.',
        ),
        AktenStation(
          '17. August 1935',
          'Innenminister Frick lässt alle Logen auflösen.',
        ),
        AktenStation(
          '1940 und 1941',
          'In Paris und Brüssel zeigen die Besatzer Ausstellungen mit '
              'geraubtem Logenbesitz.',
        ),
        AktenStation(
          '26. November 1983',
          'Erklärung des Vatikans.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Drei Grade und mehr',
          'Alle Systeme beginnen mit Lehrling, Geselle und Meister. Manche '
              'kennen neun Stufen, die schottischen 33. Etwa einmal im Monat '
              'kommen die Mitglieder zu ihrer Zeremonie zusammen, der '
              'Tempelarbeit. Wie eine Aufnahme ablief, zeigten schon im 18. '
              'Jahrhundert gedruckte Verräterschriften und Kupferstiche.',
          quellen: [
            _frWiki,
            _frAllg,
          ],
          bilder: [
            AktenBild(
              datei: 'akten/geheimbuende_7.webp',
              breite: 945,
              hoehe: 594,
              text: 'Aufnahme eines Bewerbers, farbiger Stich um 1805 nach '
                  'einer französischen Vorlage von 1745.',
              herkunft: 'Unbekannter Künstler, um 1805, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Freimaurer_Initiation.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die Logen im NS-Staat',
          'Einige konservative Logen versuchten sich anzupassen und '
              'bestanden dadurch nur wenig länger. Viele Beamte wurden in den '
              'Ruhestand gedrängt, Soldaten wurde die Mitgliedschaft im Mai 1934 '
              'verboten. Die Gestapo beschlagnahmte Bibliotheken und Archive, '
              'und der Sicherheitsdienst richtete eine eigene Abteilung gegen '
              'Freimaurer ein. Das Vergissmeinnicht gilt vielen Freimaurern als '
              'Erinnerungszeichen an diese Zeit.',
          quellen: [
            _frUshmm,
            _frWiki,
          ],
        ),
        AktenAbschnitt(
          'Eine Fälschung und ihr Prozess',
          'Die NS-Propaganda behauptete eine Verschwörung von Juden und '
              'Freimaurern und stützte sich auf die „Protokolle der Weisen von '
              'Zion“. Jüdische Gemeinden klagten in Bern gegen Verbreiter der '
              'Schrift. Der Richter Walter Meyer stufte sie 1935 als Fälschung '
              'ein, nachdem Gutachter gezeigt hatten, dass sie aus älteren '
              'Texten abgeschrieben war. Das Obergericht hob die Strafen 1937 '
              'aus formalen Gründen auf und ließ die Verbreiter trotzdem eigene '
              'Kosten tragen.',
          quellen: [
            _frProt,
            _frBern,
          ],
          bilder: [
            AktenBild(
              datei: 'akten/geheimbuende_13.webp',
              breite: 732,
              hoehe: 768,
              text: 'Der Gutachter Carl Albert Loosli im Berner Prozess, 10. '
                  'Mai 1935.',
              herkunft:
                  'Staatsarchiv des Kantons Bern, FN Jost N 9895, CC BY-SA '
                  '4.0',
              url:
                  'https://commons.wikimedia.org/wiki/File:Carl_Albert_Loosli_-_Staatsarchiv_Bern_FN_Jost_N_9895.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Der Einspruch der Kirche',
          'Die Erklärung von 1983 trägt die Unterschrift von Kardinal Joseph '
              'Ratzinger. Sie nennt die Prinzipien der Logen mit der Lehre der '
              'Kirche unvereinbar. Gläubige, die beitreten, befinden sich '
              'demnach im Stand der schweren Sünde.',
          quellen: [
            _frVat,
          ],
        ),
      ],
      frage: 'Was unterscheidet ein Geheimnis von einer vertraulichen Feier?',
      quellen: [
        _frUshmm,
        _frVat,
        _frWiki,
        _frBern,
      ],
    ),
    AktenThema(
      id: 'geheimbuende_rosenkreuzer',
      titel: 'Die Rosenkreuzer',
      zeit: '1614 bis heute',
      kurz: 'Ein Bund, der vielleicht erst auf Papier entstand',
      erzaehlt:
          'Die Rosenkreuzer gelten in vielen Büchern als Bruderschaft von '
          'Weisen, die seit dem Mittelalter geheimes Wissen hüten. Ihr '
          'Gründer Christian Rosenkreuz soll den Orient bereist und dort '
          'Heilkunst und Alchemie gelernt haben. 120 Jahre nach seinem Tod '
          'habe man sein Grab gefunden, erleuchtet und unversehrt. Heutige '
          'Orden berufen sich darauf und lehren Meditation und Symbolkunde. '
          'Einige führen ihre Linie bis ins alte Ägypten zurück. Andere '
          'Erzähler sehen in ihnen die eigentlichen Gründer der '
          'Freimaurerei.',
      unterlagen:
          'Greifbar wird der Bund 1614, als bei dem Drucker Wilhelm Wessel '
          'in Kassel die „Fama Fraternitatis“ ohne Verfassernamen erschien. '
          '1615 folgte die „Confessio“, 1616 die „Chymische Hochzeit“. Eine '
          'Handschrift der Fama kannte Adam Haslmayr schon 1610. Die '
          'Forschung führt die Texte auf einen Freundeskreis in Tübingen um '
          'den Theologen Johann Valentin Andreae zurück. Sie fordern eine '
          'Erneuerung von Wissenschaft, Religion und Gesellschaft. Für einen '
          'Orden vor dieser Zeit sind keine Unterlagen bekannt. Den ersten '
          'nachweisbaren Orden mit diesem Namen, die Gold- und Rosenkreuzer, '
          'gab es um 1760.',
      titelbild: AktenBild(
        datei: 'akten/geheimbuende_8.webp',
        breite: 298,
        hoehe: 500,
        text: 'Titelblatt der „Fama Fraternitatis“, Kassel 1614.',
        herkunft: 'Druck von Wilhelm Wessel, 1614, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Fama-fraternitatis.jpg',
      ),
      stationen: [
        AktenStation(
          '1610',
          'Adam Haslmayr besitzt eine Abschrift der „Fama“.',
        ),
        AktenStation(
          '1614',
          'Erstdruck in Kassel.',
        ),
        AktenStation(
          '1615',
          'Die „Confessio Fraternitatis“ erscheint.',
        ),
        AktenStation(
          '1616',
          'Die „Chymische Hochzeit“ erscheint.',
        ),
        AktenStation(
          'Um 1760',
          'Die Gold- und Rosenkreuzer entstehen im Umfeld der Freimaurer.',
        ),
        AktenStation(
          '1888',
          'In Paris und London gründen sich neue Orden mit Bezug auf das '
              'Rosenkreuz.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Ein Aufruf und viele Antworten',
          'Die Schriften luden Gelehrte ein, sich zu melden, nannten aber '
              'keine Adresse. Bald erschienen Antworten, Anfragen und '
              'Gegenschriften. Bis 1625 waren es mehr als vierhundert Drucke. '
              'Weil niemand wusste, wohin man schreiben sollte, lief das ganze '
              'Gespräch öffentlich.',
          quellen: [
            _roWiki,
          ],
        ),
        AktenAbschnitt(
          'Das Haus auf Rädern',
          '1618 erschien unter dem Namen Theophilus Schweighardt der '
              '„Rosenkreuzerische Weisheitsspiegel“. Dazu gehört ein Kupferstich '
              'des „Collegium Fraternitatis“. Er zeigt ein Haus auf Rädern mit '
              'Flügeln, das am Himmel hängt. Ein Ort, zu dem man reisen könnte, '
              'ist das nicht.',
          quellen: [
            _roSpec,
          ],
          bilder: [
            AktenBild(
              datei: 'akten/geheimbuende_9.webp',
              breite: 751,
              hoehe: 937,
              text: 'Das „Collegium Fraternitatis“, Kupferstich zu '
                  'Schweighardts Buch von 1618.',
              herkunft: 'Theophilus Schweighardt, 1618, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Templeofrosycross.png',
            ),
          ],
        ),
        AktenAbschnitt(
          'Macht am Hof',
          'In Preußen gewannen die Gold- und Rosenkreuzer unter König '
              'Friedrich Wilhelm II. für kurze Zeit Einfluss. Sie verstanden '
              'sich als Gegenpol zur Aufklärung und damit auch zu den '
              'Illuminaten. Schon 1787 endete der Orden.',
          quellen: [
            _roWiki,
          ],
          bilder: [
            AktenBild(
              datei: 'akten/geheimbuende_17.webp',
              breite: 700,
              hoehe: 695,
              text: 'Blatt aus den „Geheimen Figuren der Rosenkreuzer“, Altona '
                  '1785.',
              herkunft: 'Foto Christophe Dioux, Vorlage gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Extrait_Altona_1785_v3.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Was die „Fama“ selbst verspricht',
          'Wer genau liest, findet eine Warnung vor Goldmachern, die '
              'Einfältigen das Geld abnehmen. Die Brüder sollen Kranke '
              'unentgeltlich heilen, kein besonderes Kleid tragen und sich '
              'einmal im Jahr treffen. Thomas Vaughan übersetzte die Schrift '
              '1652 ins Englische.',
          quellen: [
            _roFama,
            _roWiki,
          ],
        ),
      ],
      frage:
          'Kann eine erfundene Gemeinschaft echt werden, wenn genug Menschen '
          'nach ihr suchen?',
      quellen: [
        _roWiki,
        _roFama,
      ],
    ),
    AktenThema(
      id: 'geheimbuende_skull',
      titel: 'Skull and Bones',
      zeit: '1832 bis heute',
      kurz: 'Fünfzehn Studenten und ein Haus namens Tomb',
      erzaehlt:
          'In Videos ist die Verbindung an der Universität Yale der Ort, an '
          'dem Amerikas Führung ausgewählt wird. Wer dort aufgenommen werde, '
          'habe ausgesorgt und schulde den anderen lebenslang Gehorsam. Der '
          'Autor Antony Sutton stellte in den 1980er Jahren Mitgliederlisten '
          'zusammen und zog Linien zu Banken, Stiftungen und Geheimdiensten. '
          '2004 traten zwei Mitglieder gegeneinander zur Präsidentenwahl an. '
          'John Kerry sagte auf die Frage, was das bedeute: nicht viel, denn '
          'es sei ein Geheimnis. Dazu kommen Geschichten über gestohlene '
          'Schädel im Keller.',
      unterlagen: 'Gegründet wurde die Verbindung im Dezember 1832 von William '
          'Huntington Russell und Alphonso Taft nach einem Streit zwischen '
          'Debattierklubs. Jedes Jahr kommen fünfzehn Studenten des letzten '
          'Jahrgangs dazu. Rechtsträger ist die Russell Trust Association, '
          'eingetragen 1856. Die Zahl 322 im Wappen steht nach einem Brief '
          'früher Mitglieder im Archiv von Yale für das Jahr 322 vor '
          'Christus, in dem der Redner Demosthenes starb. Die Namen der '
          'Mitglieder waren lange öffentlich, erst seit den 1970er Jahren '
          'werden sie geheim gehalten. Eine Absprache über Ämter kommt in '
          'den hier genannten Quellen nicht vor.',
      titelbild: AktenBild(
        datei: 'akten/geheimbuende_10.webp',
        breite: 953,
        hoehe: 715,
        text: 'Das Haus der Verbindung in New Haven, das „Tomb“ genannt wird.',
        herkunft: 'BoolaBoola2, Wikimedia Commons, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Yale_Skull_and_Bones_facade_from_angle.JPG',
      ),
      stationen: [
        AktenStation(
          'Dezember 1832',
          'Gründung in New Haven.',
        ),
        AktenStation(
          '1856',
          'Der Verein Russell Trust Association wird eingetragen. Im selben '
              'Jahr entsteht das Haus, das „Tomb“ heißt.',
        ),
        AktenStation(
          '1871',
          'Lyman Bagg beschreibt die Gruppe ausführlich in einem Buch über '
              'Yale.',
        ),
        AktenStation(
          '1985',
          'Die Tochter eines Mitglieds gibt Antony Sutton Listen und '
              'Unterlagen ihres Vaters.',
        ),
        AktenStation(
          '1991',
          'In einer Briefwahl stimmen 368 Mitglieder für und 320 gegen die '
              'Aufnahme von Frauen. Gegner ziehen vor Gericht.',
        ),
        AktenStation(
          '1992',
          'Der erste Jahrgang mit Frauen wird aufgenommen.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Der Streit um die Frauen',
          '1991 wählten die scheidenden Mitglieder sieben Frauen aus. Der '
              'Trägerverein tauschte daraufhin die Schlösser aus. Eine Gruppe um '
              'William F. Buckley erwirkte eine einstweilige Verfügung. Nach '
              'einer zweiten Abstimmung wurde die Klage zurückgezogen. Auch die '
              'New York Times schrieb darüber.',
          quellen: [
            _skWiki,
          ],
          bilder: [
            AktenBild(
              datei: 'akten/geheimbuende_11.webp',
              breite: 500,
              hoehe: 193,
              text: 'Wachssiegel von Skull and Bones, um 1865.',
              herkunft: 'Unbekannter Hersteller, Wikimedia Commons, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Skull_and_Bones_wax_seals_circa_1865.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Schädel als Trophäen',
          'Mitgliedern wird nachgesagt, Andenken aus anderen Gebäuden '
              'mitzunehmen. Der Gruppe wurde auch vorgeworfen, den Schädel des '
              'Apachen Geronimo zu besitzen. Im Januar 2010 zog das Auktionshaus '
              'Christie’s einen Schädel mit Bezug zur Verbindung vor der '
              'Versteigerung zurück.',
          quellen: [
            _skWiki,
          ],
        ),
      ],
      frage: 'Wo hört ein Freundeskreis auf und wo fängt ein Machtnetz an?',
      quellen: [
        _skWiki,
      ],
    ),
    AktenThema(
      id: 'geheimbuende_p2',
      titel: 'Die Loge P2',
      zeit: '1966 bis 1996',
      kurz: '962 Namen in einem Tresor bei Arezzo',
      erzaehlt: 'In italienischen Büchern und Filmen heißt die Loge „Staat im '
          'Staat“. Ihr Chef Licio Gelli sagte in einem Interview, als Kind '
          'habe er Puppenspieler werden wollen. Erzählt wird, die Loge habe '
          'hinter Anschlägen, Morden und dem Zusammenbruch der Bank Banco '
          'Ambrosiano gestanden. Manche halten die gefundene Liste für '
          'unvollständig und vermuten, die wichtigsten Namen seien nie '
          'aufgetaucht. Andere sehen Gelli nur als Mittelsmann für Kräfte '
          'über ihm. Für viele ist P2 das Beispiel, dass eine geheime Gruppe '
          'wirklich nach dem Staat griff.',
      unterlagen:
          'Am 17. März 1981 durchsuchte die Finanzpolizei eine Firma Gellis '
          'in Castiglion Fibocchi und fand eine Liste mit 962 Personen: '
          'Abgeordnete, hohe Offiziere, Chefs der Geheimdienste, Unternehmer '
          'und Journalisten. Die Regierung Forlani trat im Mai zurück. Eine '
          'Kommission unter Tina Anselmi prüfte die Liste und hielt sie für '
          'echt. Ihr Mehrheitsbericht vom Juli 1984 beschreibt eine Pyramide '
          'mit Gelli an der Spitze und darüber eine zweite, umgekehrte, aus '
          'der die Ziele kamen. Im „Plan der demokratischen Wiedergeburt“ '
          'ging es um Einfluss auf Medien, Gewerkschaften und Verfassung. '
          'Das Gericht in Rom sprach die Angeklagten zwischen 1994 und 1996 '
          'vom Vorwurf der Verschwörung gegen den Staat frei.',
      titelbild: AktenBild(
        datei: 'akten/geheimbuende_12.webp',
        breite: 864,
        hoehe: 1087,
        text: 'Titelseite des Berichts der Kommission, dem Parlament vorgelegt '
            'am 12. Juli 1984.',
        herkunft: 'Repubblica Italiana, Quirinale.it, freie Nutzung mit '
            'Namensnennung',
        url:
            'https://commons.wikimedia.org/wiki/File:Relazione_della_Commissione_parlamentare_di_inchiesta_sulla_Loggia_P2.pdf',
      ),
      stationen: [
        AktenStation(
          '1966',
          'Licio Gelli, ein Unternehmer, baut die alte Loge Propaganda um.',
        ),
        AktenStation(
          '1976',
          'Der Großorient von Italien entzieht ihr die Zulassung. Gelli '
              'macht weiter.',
        ),
        AktenStation(
          '17. März 1981',
          'Fund der Liste.',
        ),
        AktenStation(
          'Mai 1981',
          'Die Liste wird veröffentlicht, die Regierung stürzt.',
        ),
        AktenStation(
          '25. Januar 1982',
          'Das Gesetz Nr. 17 löst die Loge auf und verbietet geheime '
              'Vereinigungen.',
        ),
        AktenStation(
          'Juli 1982',
          'Am Flughafen Fiumicino findet die Polizei im doppelten Boden '
              'eines Koffers weitere Papiere.',
        ),
        AktenStation(
          '12. Juli 1984',
          'Der Mehrheitsbericht geht an die Präsidenten beider Kammern. '
              'Insgesamt entstehen sechs Berichte.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Was der Bericht über die Freimaurer sagt',
          'Die Kommission sah den Großorient von Italien in einer doppelten '
              'Rolle, als Mittäter und als Opfer. Die einfachen Mitglieder '
              'wussten demnach nichts, die Spitze duldete das Treiben. Für die '
              'geheime Loge gab es eine Sonderregel: Der Großmeister konnte '
              'Männer direkt aufnehmen, ohne Abstimmung und ohne Wissen der '
              'anderen. Von pauschalen Schuldzuweisungen grenzt sich der Bericht '
              'ausdrücklich ab.',
          quellen: [
            _p2Rel,
          ],
        ),
        AktenAbschnitt(
          'Geheimdienste und Presse',
          'Auf der Liste standen die Leiter der drei italienischen Dienste. '
              '1977 gewann die Loge Einfluss auf den Verlag des Corriere della '
              'Sera, der in Geldnot war. Die Kommission ließ die '
              'Besitzverhältnisse der Zeitung eigens prüfen.',
          quellen: [
            _p2Rel,
            _p2Wiki,
          ],
        ),
        AktenAbschnitt(
          'Bologna und die Gerichte',
          'Beim Anschlag auf den Bahnhof von Bologna starben am 2. August '
              '1980 85 Menschen. Gelli wurde wegen Irreführung der Ermittler '
              'verurteilt. In den 2020er Jahren kamen Ermittler und Gerichte in '
              'Bologna zu dem Ergebnis, dass er zu den Auftraggebern gehörte. Da '
              'war er schon tot.',
          quellen: [
            _p2Wiki,
          ],
        ),
        AktenAbschnitt(
          'Sechs Berichte, sechs Sichten',
          'Die Mehrheit sah in der Loge einen Auswuchs an einem sonst '
              'gesunden Staat. Der Abgeordnete Massimo Teodori widersprach in '
              'einem eigenen Bericht: P2 sei ein fester Teil des Systems '
              'gewesen. Der Originaltext der Mehrheit ist online frei lesbar.',
          quellen: [
            _p2Rel,
            _p2Wiki,
          ],
          bilder: [
            AktenBild(
              datei: 'akten/geheimbuende_16.webp',
              breite: 509,
              hoehe: 700,
              text: 'Tina Anselmi, die Vorsitzende der Kommission.',
              herkunft: 'Camera dei Deputati, dati.camera.it, CC BY-SA 4.0',
              url: 'https://commons.wikimedia.org/wiki/File:Tina_Anselmi_3.jpg',
            ),
          ],
        ),
      ],
      frage: 'Wie sollte ein Staat mit Menschen umgehen, deren Name auf einer '
          'geheimen Liste steht?',
      quellen: [
        _p2Rel,
        _p2Fil,
        _p2Wiki,
      ],
    ),
    AktenThema(
      id: 'geheimbuende_panik',
      titel: 'Die Satanic Panic',
      zeit: '1980 bis 1994',
      kurz: 'Zehntausende Vorwürfe und ein Bericht des FBI',
      erzaehlt:
          'In den 1980er Jahren berichteten Fernsehsendungen in den USA von '
          'satanischen Kulten, die Kinder quälten und töteten. Am Anfang '
          'stand 1980 das Buch einer Patientin und ihres Psychiaters, die '
          'Erinnerungen in der Therapie wiedergefunden haben wollten. '
          'Eltern, Therapeuten und manche Polizisten hielten die Berichte '
          'für wahr, weil viele Kinder Ähnliches erzählten. Sie fragten, '
          'warum sich so viele Menschen dasselbe ausdenken sollten. Andere '
          'sprechen heute von einer modernen Hexenjagd. Bis in die Gegenwart '
          'tauchen dieselben Bilder in neuen Erzählungen auf.',
      unterlagen: 'Der FBI-Beamte Kenneth Lanning befasste sich elf Jahre lang '
          'hauptberuflich mit sexueller Gewalt gegen Kinder. Im Januar 1992 '
          'schrieb er, für organisierte satanische Kulte, die Tausende '
          'Menschen töten, gebe es wenig oder keine bestätigenden Hinweise. '
          'Zugleich betonte er, dass sexuelle Gewalt gegen Kinder häufig ist '
          'und dass einzelne Täter Rituale als Drohung benutzen. Eine '
          'Untersuchung für das Nationale Zentrum gegen Kindesmissbrauch '
          'prüfte rund 12.000 Vorwürfe und fand Einzeltäter und Paare, aber '
          'keinen vernetzten Kult. Der größte Prozess, der Fall der '
          'McMartin-Vorschule in Kalifornien, dauerte sieben Jahre und '
          'kostete 15 Millionen Dollar. Er endete 1990 ohne eine einzige '
          'Verurteilung. Wer selbst Gewalt erlebt hat oder sich um ein Kind '
          'sorgt, erreicht in Deutschland kostenlos das Hilfe-Telefon '
          'Sexueller Missbrauch unter 0800 22 55 530.',
      titelbild: AktenBild(
        datei: 'akten/geheimbuende_20.webp',
        breite: 764,
        hoehe: 953,
        text: 'Deckblatt des Leitfadens von Kenneth Lanning, Januar 1992.',
        herkunft: 'FBI, 1992, gemeinfrei',
        url: 'https://www.ojp.gov/pdffiles1/Digitization/136592NCJRS.pdf',
      ),
      stationen: [
        AktenStation(
          '1980',
          'Ein Buch über wiedergefundene Erinnerungen löst die Debatte aus.',
        ),
        AktenStation(
          'September 1983',
          'Die Polizei in Manhattan Beach schreibt nach einer Anzeige an die '
              'Eltern der Vorschule und bittet sie, ihre Kinder zu befragen.',
        ),
        AktenStation(
          'Frühjahr 1984',
          'Eine Beratungsstelle meldet 360 betroffene Kinder. Sieben '
              'Beschäftigte werden angeklagt.',
        ),
        AktenStation(
          '1987 bis 1990',
          'Zwei Hauptverfahren. Alle Anklagepunkte enden mit Freispruch oder '
              'Einstellung.',
        ),
        AktenStation(
          'Januar 1992',
          'Lannings Leitfaden erscheint an der FBI-Akademie in Quantico.',
        ),
        AktenStation(
          '1994',
          'Die Untersuchung der 12.000 Vorwürfe wird bekannt.',
        ),
      ],
      abschnitte: [
        AktenAbschnitt(
          'Wie die Kinder befragt wurden',
          'Die Gespräche wurden gefilmt. Ein Psychologe sah sich die '
              'Aufnahmen für das Gericht an und nannte die Methode lenkend und '
              'drängend. Die Erwachsenen hätten vorgegeben, worum es geht. Viele '
              'Kinder nahmen ihre Aussagen später zurück. Der Fall hat '
              'verändert, wie Kinder in solchen Verfahren befragt werden.',
          quellen: [
            _saMc,
          ],
        ),
        AktenAbschnitt(
          'Was Lanning Ermittlern riet',
          'Er empfahl, zuzuhören und jede Aussage ernst zu nehmen, aber jede '
              'einzeln zu prüfen. Zwischen „alles ist wahr“ und „alles ist '
              'gelogen“ liege viel: Ängste, Missverständnisse, Täuschung durch '
              'Täter und Einfluss von Befragern. Er warnte, dass echte Täter '
              'davonkommen, wenn Ermittler nach einem Kult suchen statt nach der '
              'Tat.',
          quellen: [
            _saLan,
            _saAbs,
          ],
        ),
        AktenAbschnitt(
          'Die offene Beweisfrage',
          'Lanning schrieb auch, niemand könne mit letzter Sicherheit '
              'zeigen, dass so etwas nie geschehen ist. Die Beweislast liege '
              'aber bei dem, der es behauptet, wie in jedem Strafverfahren. Seit '
              'mindestens acht Jahren habe die Polizei damals gezielt danach '
              'gesucht.',
          quellen: [
            _saLan,
          ],
        ),
        AktenAbschnitt(
          'Was die Vorwürfe anrichteten',
          'Ein Angeklagter saß fünf Jahre in Haft, ohne je verurteilt zu '
              'werden. Die Vorschule schloss, das Haus wurde abgerissen. Auch '
              'das Rollenspiel Dungeons & Dragons geriet unter Verdacht. 1990 '
              'ließen Eltern unter dem Grundstück nach Tunneln graben. Ihr '
              'Archäologe meinte Spuren gefunden zu haben, andere Grabungen '
              'fanden nur Reste älterer Bebauung. Hier nennen wir bewusst keine '
              'Namen von damals Beschuldigten.',
          quellen: [
            _saWiki,
            _saMc,
          ],
        ),
      ],
      frage: 'Wie hört man einem Kind zu, ohne ihm die Antwort vorzugeben?',
      quellen: [
        _saLan,
        _saAbs,
        _saMc,
        _saWiki,
        _saHilfe,
      ],
    ),
  ],
);
