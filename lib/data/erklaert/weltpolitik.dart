// Wie große Konflikte entstanden sind.

import '../akten/akten_modell.dart';
import 'erklaert_modell.dart';

const weltpolitikBereich = ErklaertBereich(
  id: 'weltpolitik',
  titel: 'Weltpolitik verstehen',
  kurz: 'Wie große Konflikte entstanden sind',
  einleitung:
      'Nachrichten erzählen, was heute geschieht. Hier steht, was davor war. '
      'Bei Streitfragen findest du die Sicht beider Seiten.',
  foto: 'assets/images/tools/materie_laender.webp',
  hinweis:
      'Bei laufenden Kriegen ändern sich die Nachrichten täglich. Hier steht '
      'deshalb nur, was vor dem Krieg geschah und was beide Seiten dazu '
      'sagen.',
  verweise: [
    Verweis('Große Reden im Wortlaut', 'erklaert', 'reden'),
    Verweis('Texte vergleichen', 'werkzeug', 'materie/propaganda'),
    Verweis('Die Welt heute', 'werkzeug', 'materie/Die Welt heute'),
  ],
  themen: [
    ErklaertThema(
      id: 'ersterkrieg',
      titel: 'Wie der Erste Weltkrieg begann',
      kurz:
          'Fünf Wochen vom Attentat bis zum Krieg',
      gruppe: 'Geschichte',
      titelbild: AktenBild(
        datei: 'erklaert/w_krieg.webp',
        breite: 1216,
        hoehe: 995,
        text:
            'Verschlüsseltes Telegramm vom 31. Juli 1914. Der badische '
            'Gesandte in Berlin meldet, dass der Krieg unmittelbar '
            'bevorsteht.',
        herkunft: 'Siegmund von Berckheim, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:WW1_Berckheim-Telegramm.'
            'jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Schuss und ein Netz aus Versprechen',
          'Am 28. Juni 1914 erschoss Gavrilo Princip in Sarajevo den '
          'österreichischen Thronfolger Franz Ferdinand und dessen Frau '
          'Sophie. Daraus hätte ein Streit zwischen zwei Ländern werden '
          'können. Aber die großen Mächte hatten sich gegenseitig Hilfe '
          'versprochen. So zog einer den anderen hinein.',
          quellen: [
            AktenQuelle(
                'Julikrise mit allen Quellen',
                'https://de.wikipedia.org/wiki/Julikrise'),
          ],
        ),
        AktenAbschnitt(
          'Wer trägt die Schuld?',
          'Im Vertrag von Versailles gaben die Sieger Deutschland und seinen '
          'Verbündeten die Verantwortung. Der Historiker Fritz Fischer '
          'schrieb 1961, die deutsche Führung habe den Krieg bewusst in Kauf '
          'genommen. Christopher Clark beschrieb 2012 dagegen Regierungen in '
          'allen Hauptstädten, die wie Schlafwandler handelten. Heute sehen '
          'die meisten Forscher eine große Verantwortung in Wien und Berlin, '
          'aber nicht allein dort.',
          quellen: [
            AktenQuelle(
                'Die Debatte um die Kriegsschuld',
                'https://de.wikipedia.org/wiki/Kriegsschuldfrage'),
          ],
        ),
        AktenAbschnitt(
          'Was man daraus lernen kann',
          'Viele Entscheidungen fielen unter Zeitdruck. Generäle drängten, '
          'weil ihre Fahrpläne für die Eisenbahn feststanden. Als der '
          'deutsche Kaiser in letzter Stunde zögerte, sagte man ihm, der '
          'Aufmarsch lasse sich nicht mehr ändern.',
        ),
      ],
      stationen: [
        AktenStation(
            '28. Juni',
            'Attentat von Sarajevo'),
        AktenStation(
            '5. und 6. Juli',
            'Berlin sagt Wien volle Unterstützung zu. Man nennt das den '
            'Blankoscheck.'),
        AktenStation(
            '23. Juli',
            'Österreich stellt Serbien ein Ultimatum mit 48 Stunden Frist.'),
        AktenStation(
            '28. Juli',
            'Österreich erklärt Serbien den Krieg.'),
        AktenStation(
            '30. Juli',
            'Russland ordnet die allgemeine Mobilmachung an.'),
        AktenStation(
            '1. August',
            'Deutschland erklärt Russland den Krieg, zwei Tage später '
            'Frankreich.'),
        AktenStation(
            '4. August',
            'Deutsche Truppen stehen in Belgien. Großbritannien tritt in den '
            'Krieg ein.'),
      ],
      verweise: [
        Verweis(
            'Akte: Der Vertrag von Versailles',
            'akte',
            'deutschland/deutschland_versailles'),
        Verweis(
            'Das Zimmermann-Telegramm',
            'erklaert',
            'zeitleiste/zimmermann'),
      ],
      frage:
          'Wo hätte jemand noch Nein sagen können?',
    ),
    ErklaertThema(
      id: 'chile',
      titel: 'Chile 1973 und die Akten aus Washington',
      kurz:
          'Was die freigegebenen Papiere zeigen',
      gruppe: 'Kalter Krieg',
      abschnitte: [
        AktenAbschnitt(
          'Ein gewählter Präsident',
          '1970 gewann der Sozialist Salvador Allende die Wahl in Chile. '
          'Präsident Nixon wollte das nicht hinnehmen. Der Chef der CIA '
          'notierte dessen Auftrag, man solle die Wirtschaft zum Schreien '
          'bringen. Die handschriftlichen Notizen sind heute freigegeben.',
          quellen: [
            AktenQuelle(
                'Freigegebene Akten zu Chile, National Security Archive',
                'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB8/nsaebb8i.htm'),
          ],
        ),
        AktenAbschnitt(
          'Der Putsch',
          'Am 11. September 1973 stürzte das Militär unter Augusto Pinochet '
          'die Regierung. Allende nahm sich im Präsidentenpalast das Leben. '
          'Ein Ausschuss des US-Senats stellte 1975 fest, dass die CIA in '
          'Chile jahrelang Geld verteilt und 1970 einen Putsch gefördert '
          'hatte. Für eine unmittelbare Beteiligung am Putsch von 1973 fand '
          'er keine Beweise.',
          quellen: [
            AktenQuelle(
                'Amtliche Aktensammlung zu Chile, US-Außenministerium',
                'https://history.state.gov/historicaldocuments/frus1969-76v21'),
          ],
        ),
        AktenAbschnitt(
          'Die Folgen',
          'Mehr als 3.000 Menschen wurden in den Jahren danach getötet oder '
          'verschwanden. Zehntausende wurden gefoltert. 1990 übergab '
          'Pinochet die Regierung an einen gewählten Präsidenten.',
        ),
      ],
      verweise: [
        Verweis(
            'Akte: Henry Kissinger',
            'akte',
            'akten_schrank/akten_schrank_kissinger'),
        Verweis('Der Putsch im Iran', 'erklaert', 'zeitleiste/iran'),
      ],
    ),
    ErklaertThema(
      id: 'feindbild',
      titel: 'Russland und der Westen',
      kurz:
          'Wie ein altes Feindbild entstand',
      gruppe: 'Kalter Krieg',
      titelbild: AktenBild(
        datei: 'erklaert/w_krake.webp',
        breite: 1216,
        hoehe: 947,
        text:
            'Spottkarte von 1877: Russland greift als Krake nach seinen '
            'Nachbarn.',
        herkunft: 'Frederick Rose, Library of Congress, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:..Serio-comic_war_map_fo'
            'r_the_year_1877_LCCN2003677957.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Bild, das älter ist als der Kalte Krieg',
          'Schon im 19. Jahrhundert zeichneten britische Karikaturisten '
          'Russland als Krake, die nach Europa greift. Später malten beide '
          'Seiten den anderen als Ungeheuer: hier der gierige Kapitalist, '
          'dort der Bolschewik mit dem Messer. Solche Bilder lebten weiter, '
          'auch wenn sich die Regierungen änderten.',
          quellen: [
            AktenQuelle(
                'Die Karte mit der Krake von 1877, Library of Congress',
                'https://www.loc.gov/item/2003677957/'),
          ],
        ),
        AktenAbschnitt(
          'Was nach 1990 geschah',
          'Moskau beruft sich darauf, westliche Politiker hätten 1990 '
          'mündlich zugesagt, die NATO nicht nach Osten auszudehnen. '
          'Freigegebene Gesprächsnotizen zeigen, dass solche Sätze gefallen '
          'sind. Ein Vertrag wurde daraus nie. Der Westen verweist darauf, '
          'dass jedes Land sein Bündnis frei wählen darf und Russland das '
          'selbst mehrfach unterschrieben hat, zuletzt 1997.',
          quellen: [
            AktenQuelle(
                'Die Notizen von 1990, National Security Archive',
                'https://nsarchive.gwu.edu/briefing-book/russia-programs/2017'
                '-12-12/nato-expansion-what-gorbachev-heard-western-leaders-e'
                'arly'),
            AktenQuelle(
                'NATO-Russland-Grundakte von 1997',
                'https://www.nato.int/cps/en/natohq/official_texts_25468.htm'),
          ],
        ),
        AktenAbschnitt(
          'Der Krieg in der Ukraine',
          'Russland besetzte 2014 die Krim und griff am 24. Februar 2022 das '
          'ganze Land an. Die russische Führung begründet das mit der NATO '
          'und dem Schutz russischsprachiger Menschen. Die Ukraine und die '
          'meisten Staaten sehen einen Angriffskrieg. Die Vollversammlung '
          'der Vereinten Nationen verurteilte ihn am 2. März 2022 mit 141 '
          'gegen 5 Stimmen, 35 Staaten enthielten sich.',
          quellen: [
            AktenQuelle(
                'Resolution ES-11/1 der Vereinten Nationen',
                'https://digitallibrary.un.org/record/3965290'),
          ],
        ),
        AktenAbschnitt(
          'Regierung und Menschen trennen',
          'Ein Feindbild macht aus einem Volk eine einzige Person mit einer '
          'einzigen Absicht. Wer genauer hinsieht, findet auf jeder Seite '
          'Menschen, die den Krieg wollten, und viele, die ihn nie wollten.',
        ),
      ],
      frage:
          'Welches Bild von Russland kennst du aus Filmen, und welches aus '
          'eigenen Begegnungen?',
    ),
    ErklaertThema(
      id: 'seidenstrasse',
      titel: 'Die Seidenstraße früher und heute',
      kurz:
          'Von Kamelen zu Containern',
      gruppe: 'Handel',
      titelbild: AktenBild(
        datei: 'erklaert/w_karawane.webp',
        breite: 1216,
        hoehe: 1026,
        text:
            'Eine Karawane auf der Seidenstraße, gemalt 1375 im '
            'Katalanischen Weltatlas.',
        herkunft: 'Abraham Cresques, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Caravane_sur_la_Route_de'
            '_la_soie_-_Atlas_catalan.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Netz statt einer Straße',
          'Über rund 1.500 Jahre zogen Karawanen zwischen China und dem '
          'Mittelmeer. Kaum jemand ging den ganzen Weg. Die Waren wechselten '
          'viele Male den Besitzer. Mit ihnen reisten Papier, Religionen, '
          'Musik und Krankheiten. Den Namen gab ihr erst 1877 der deutsche '
          'Geograf Ferdinand von Richthofen.',
          quellen: [
            AktenQuelle(
                'UNESCO: Seidenstraßen',
                'https://en.unesco.org/silkroad/about-silk-roads'),
          ],
        ),
        AktenAbschnitt(
          'Die neue Seidenstraße',
          '2013 kündigte Chinas Staatschef Xi Jinping ein weltweites '
          'Bauprogramm an: Häfen, Bahnlinien, Straßen und Kraftwerke. Rund '
          '150 Staaten haben unterschrieben. Auch in Duisburg kommen seitdem '
          'viele Güterzüge aus China an.',
          quellen: [
            AktenQuelle(
                'Belt and Road, Überblick der Weltbank',
                'https://www.worldbank.org/en/topic/regional-integration/brie'
                'f/belt-and-road-initiative'),
          ],
        ),
        AktenAbschnitt(
          'Zwei Blickwinkel',
          'Befürworter sehen Brücken und Strom, wo vorher nichts war. '
          'Kritiker verweisen auf hohe Schulden und geheime Verträge. Das '
          'bekannteste Beispiel ist der Hafen Hambantota in Sri Lanka, den '
          'ein chinesisches Unternehmen 2017 für 99 Jahre gepachtet hat. '
          'Forscher streiten, ob das eine Falle war oder die Folge eigener '
          'Fehler des Landes.',
          quellen: [
            AktenQuelle(
                'Chatham House: Die Schuldenfalle auf dem Prüfstand',
                'https://www.chathamhouse.org/2020/08/debunking-myth-debt-tra'
                'p-diplomacy'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'nachkrieg',
      titel: 'Amerika und das Nachkriegsdeutschland',
      kurz:
          'Aufbau, Einfluss und Eigeninteresse',
      gruppe: 'Deutschland',
      titelbild: AktenBild(
        datei: 'erklaert/w_marshall.webp',
        breite: 500,
        hoehe: 683,
        text:
            'Werbeplakat für den Marshallplan von 1950: Jeder Flügel ist ein '
            'Land.',
        herkunft: 'I. Spreekmeester, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Marshall_Plan_poster.JPG',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Vom Gegner zum Verbündeten',
          'Nach 1945 halfen die USA mit Care-Paketen, der Luftbrücke nach '
          'Berlin und dem Marshallplan. Westdeutschland bekam rund 1,4 '
          'Milliarden Dollar, einen Teil davon als Kredit. Amerika wollte '
          'damit auch einen Absatzmarkt sichern und den Einfluss der '
          'Sowjetunion begrenzen. Beides stand offen in den Reden von damals.',
          quellen: [
            AktenQuelle(
                'Das Gesetz zum Marshallplan, US-Nationalarchiv',
                'https://www.archives.gov/milestone-documents/marshall-plan'),
          ],
        ),
        AktenAbschnitt(
          'Umerziehung und Amerikahäuser',
          'Die Amerikaner gründeten Zeitungen, Rundfunksender und '
          'Büchereien. Deutsche sollten Demokratie kennenlernen. Manche '
          'empfanden das als Bevormundung, andere als Befreiung nach zwölf '
          'Jahren Gleichschaltung.',
          quellen: [
            AktenQuelle(
                'Amerikahäuser',
                'https://de.wikipedia.org/wiki/Amerikahaus'),
          ],
        ),
        AktenAbschnitt(
          'Was im Verborgenen lief',
          'Die CIA bezahlte heimlich einen Kongress für kulturelle Freiheit '
          'mit eigenen Zeitschriften, in Deutschland „Der Monat“. Das wurde '
          '1967 bekannt. Viele Autoren hatten nichts davon gewusst.',
          quellen: [
            AktenQuelle(
                'Kongress für kulturelle Freiheit, mit Quellen',
                'https://de.wikipedia.org/wiki/Kongress_f%C3%BCr_kulturelle_F'
                'reiheit'),
          ],
        ),
      ],
      verweise: [
        Verweis(
            'Akte: Besatzungsrecht',
            'akte',
            'deutschland/deutschland_besatzungsrecht'),
        Verweis(
            'Akte: Zwei plus Vier',
            'akte',
            'deutschland/deutschland_zwei_plus_vier'),
        Verweis(
            'Carlo Schmid über das Grundgesetz',
            'erklaert',
            'reden/schmid'),
      ],
    ),
    ErklaertThema(
      id: 'agenda2030',
      titel: 'Die Agenda 2030 im Wortlaut',
      kurz:
          'Was 193 Staaten unterschrieben haben',
      gruppe: 'Vereinte Nationen',
      titelbild: AktenBild(
        datei: 'erklaert/w_ziele.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Eine Karte mit den 17 Zielen der Vereinten Nationen.',
        herkunft: 'Ranjithsiji, CC BY-SA 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Wikimania_2019_sustainab'
            'le_development_goals_card.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Siebzehn Ziele',
          'Am 25. September 2015 beschlossen alle 193 Staaten der Vereinten '
          'Nationen einen Plan bis zum Jahr 2030. Er nennt 17 Ziele, '
          'darunter keine Armut, kein Hunger, sauberes Wasser, gute Schulen, '
          'gleiche Rechte, Klimaschutz und Frieden.',
          quellen: [
            AktenQuelle(
                'Die Resolution A/RES/70/1 auf Deutsch',
                'https://www.un.org/depts/german/gv-70/band1/ar70001.pdf'),
          ],
        ),
        AktenAbschnitt(
          'Was der Text nicht sagt',
          'Oft heißt es, die Agenda schaffe Eigentum ab oder führe eine '
          'Weltregierung ein. Beides steht nicht darin. Im Gegenteil '
          'verlangt Ziel 1.4 gleichen Zugang zu Eigentum und Land. Absatz 55 '
          'hält fest, dass jede Regierung ihre eigenen Ziele setzt. '
          'Einklagbar ist die Agenda nicht.',
          quellen: [
            AktenQuelle(
                'Fragen und Antworten der Bundesregierung',
                'https://www.bundesregierung.de/breg-de/schwerpunkte/nachhalt'
                'igkeitspolitik'),
          ],
        ),
        AktenAbschnitt(
          'Berechtigte Fragen',
          'Kritiker bemängeln, dass 169 Unterziele zu viel auf einmal wollen '
          'und dass große Firmen mit am Tisch sitzen. Der Zwischenbericht '
          'der Vereinten Nationen von 2024 sagt selbst, dass nur ungefähr '
          'jedes sechste Ziel gut unterwegs ist.',
          quellen: [
            AktenQuelle(
                'Fortschrittsbericht der Vereinten Nationen 2024',
                'https://unstats.un.org/sdgs/report/2024/'),
          ],
        ),
      ],
      verweise: [
        Verweis('Artikel: Der Great Reset', 'artikel', 'mat_049'),
      ],
      frage:
          'Lies ein einzelnes Ziel im Original. Klingt es so, wie du es '
          'gehört hast?',
    ),
    ErklaertThema(
      id: 'kriegsgruende',
      titel: 'Umstrittene Kriegsgründe',
      kurz:
          'Von Tonkin bis Irak',
      gruppe: 'Krieg und Medien',
      titelbild: AktenBild(
        datei: 'erklaert/w_powell.webp',
        breite: 973,
        hoehe: 1216,
        text:
            'Colin Powell im Januar 2001, Außenminister der USA.',
        herkunft: 'US-Außenministerium, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Colin_Powell_official_Se'
            'cretary_of_State_photo.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Warum der erste Satz so wichtig ist',
          'Vor einem Krieg brauchen Regierungen Zustimmung. Deshalb lohnt es '
          'sich, die erste Begründung aufzuheben und später zu prüfen. In '
          'diesen Fällen hielt sie nicht stand.',
        ),
        AktenAbschnitt(
          'Wie du selbst prüfen kannst',
          'Frag, wer die Nachricht zuerst hatte und wer sie unabhängig '
          'bestätigt. Achte auf Wörter wie angeblich und laut Geheimdienst. '
          'Vergleiche, was Zeitungen aus drei Ländern am selben Tag '
          'schreiben.',
          quellen: [
            AktenQuelle(
                'Der britische Untersuchungsbericht zum Irakkrieg, 2016',
                'https://webarchive.nationalarchives.gov.uk/ukgwa/20171123123'
                '237/http://www.iraqinquiry.org.uk/'),
            AktenQuelle(
                'Abschlussbericht zu den irakischen Waffen, 2004',
                'https://www.govinfo.gov/app/details/GPO-DUELFERREPORT'),
          ],
        ),
      ],
      stationen: [
        AktenStation(
            '1931, Mandschurei',
            'Japanische Offiziere sprengten selbst ein Stück Bahngleis und '
            'beschuldigten China. Danach besetzte Japan die Region.'),
        AktenStation(
            '1939, Gleiwitz',
            'SS-Männer überfielen in polnischer Verkleidung einen deutschen '
            'Sender. Am nächsten Morgen griff Hitler Polen an.'),
        AktenStation(
            '1964, Tonkin',
            'Die USA meldeten einen zweiten Angriff auf ihre Schiffe. Er hat '
            'nach heutigem Wissen nicht stattgefunden.'),
        AktenStation(
            '1990, Kuwait',
            'Eine junge Frau erzählte vor Abgeordneten in Washington, '
            'irakische Soldaten hätten Säuglinge aus Brutkästen gerissen. '
            'Später kam heraus, dass sie die Tochter des Botschafters war '
            'und eine Werbefirma den Auftritt vorbereitet hatte.'),
        AktenStation(
            '2003, Irak',
            'Außenminister Powell zeigte im Sicherheitsrat Bilder '
            'angeblicher Waffenlabore. Nach dem Krieg wurden keine gefunden. '
            'Powell nannte die Rede einen Schandfleck in seiner Laufbahn.'),
      ],
      stationenTitel: 'Fünf Fälle',
      verweise: [
        Verweis('Texte vergleichen', 'werkzeug', 'materie/propaganda'),
        Verweis('Artikel: Golf von Tonkin', 'artikel', 'mat_029'),
        Verweis('Operation Northwoods', 'erklaert', 'zeitleiste/northwoods'),
      ],
    ),
  ],
);
