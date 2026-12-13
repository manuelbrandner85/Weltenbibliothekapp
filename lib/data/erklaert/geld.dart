// Wie Geld entsteht, wächst und seinen Wert verliert.

import '../akten/akten_modell.dart';
import 'erklaert_modell.dart';

const geldBereich = ErklaertBereich(
  id: 'geld',
  titel: 'Geld einfach verstehen',
  kurz: 'Wie Geld entsteht, wächst und seinen Wert verliert',
  einleitung:
      'Jeder benutzt Geld, aber kaum jemand hat gelernt, woher es kommt. '
      'Hier steht es in kleinen Schritten, mit Originalscheinen und mit '
      'Zahlen zum Selbstrechnen.',
  foto: 'assets/images/tools/materie_wirtschaft.webp',
  hinweis:
      'Diese Seiten erklären nur. Sie empfehlen keine Geldanlage.',
  verweise: [
    Verweis('Das Federal Reserve System', 'artikel', 'mat_037'),
    Verweis('Der Great Reset', 'artikel', 'mat_049'),
  ],
  themen: [
    ErklaertThema(
      id: 'entstehung',
      titel: 'Wie entsteht Geld?',
      kurz:
          'Das meiste Geld ist nie gedruckt worden',
      titelbild: AktenBild(
        datei: 'erklaert/geld_bundesbank.webp',
        breite: 1216,
        hoehe: 684,
        text:
            'Frankfurt am Main mit dem Europaturm. Rechts das breite Gebäude '
            'der Deutschen Bundesbank.',
        herkunft: 'Thomas Liptak, CC BY-SA 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Frankfurt_am_Main%2C_Eur'
            'opaturm_%28%22Tower_of_Europe%22%29_and_German_Federal_Bank_%282'
            '024%29.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der kurze Weg',
          'Wenn dir eine Bank einen Kredit gibt, trägt sie den Betrag auf '
          'deinem Konto ein. In diesem Moment ist neues Geld da. Die Bank '
          'nimmt es nicht vom Sparbuch eines anderen Kunden. Die Bundesbank '
          'erklärt das in ihren Schulfilmen genauso und nennt es Buchgeld.',
          quellen: [
            AktenQuelle(
                'Deutsche Bundesbank: Wie entsteht Geld? Buchgeld',
                'https://www.bundesbank.de/de/service/schule-und-bildung/erkl'
                'aerfilme/wie-entsteht-geld-teil-ii-buchgeld-613628'),
          ],
        ),
        AktenAbschnitt(
          'Und wie verschwindet es wieder?',
          'Wenn du den Kredit zurückzahlst, wird der Eintrag gelöscht. Das '
          'Geld ist dann wieder weg. Solange viele Menschen und Firmen neue '
          'Kredite aufnehmen, wächst die Menge. Zahlen alle gleichzeitig '
          'zurück, schrumpft sie.',
        ),
        AktenAbschnitt(
          'Können Banken beliebig viel Geld machen?',
          'Nein. Eine Bank muss eigenes Kapital vorhalten und verliert Geld, '
          'wenn ein Kredit platzt. Sie braucht Zentralbankgeld, sobald ihre '
          'Kunden Bargeld abheben oder an andere Banken überweisen. Außerdem '
          'muss jemand den Kredit überhaupt haben wollen. Die Zentralbank '
          'macht ihn mit ihrem Leitzins teurer oder billiger.',
        ),
        AktenAbschnitt(
          'Bargeld ist anderes Geld',
          'Scheine kommen von der Zentralbank. Was auf deinem Konto steht, '
          'ist ein Versprechen deiner Bank, dir Bargeld auszuzahlen. Deshalb '
          'gibt es in der Europäischen Union die gesetzliche '
          'Einlagensicherung bis 100.000 Euro je Person und Bank.',
          quellen: [
            AktenQuelle(
                'Entschädigungseinrichtung deutscher Banken: '
                'Einlagensicherung',
                'https://edb-banken.de'),
          ],
          bilder: [
            AktenBild(
              datei: 'erklaert/geld_schein.webp',
              breite: 720,
              hoehe: 554,
              text:
                  'Die Euroscheine der zweiten Serie. Der Aufdruck '
                  '„Specimen“ heißt Muster.',
              herkunft: 'Europäische Zentralbank, Musterbild',
              url:
                  'https://commons.wikimedia.org/wiki/File:Euro_Series_Bankno'
                  'tes_%282019%29.jpg',
            ),
          ],
        ),
      ],
      frage:
          'Wenn fast alles Geld durch Kredite entsteht: Was würde passieren, '
          'wenn niemand mehr Schulden hätte?',
    ),
    ErklaertThema(
      id: 'zinsen',
      titel: 'Zins und Zinseszins',
      kurz:
          'Warum kleine Zahlen nach langer Zeit riesig werden',
      titelbild: AktenBild(
        datei: 'erklaert/geld_price.webp',
        breite: 690,
        hoehe: 900,
        text:
            'Richard Price in seinem Arbeitszimmer. Er hält einen Brief von '
            'Benjamin Franklin in der Hand.',
        herkunft: 'Benjamin West, 1784, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Dr_Richard_Price%2C_DD%2'
            'C_FRS_-_Benjamin_West.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Cent aus dem Jahr null',
          'Der englische Pfarrer Richard Price rechnete 1772 vor, was aus '
          'einem einzigen Penny geworden wäre, den jemand zur Geburt Jesu zu '
          'fünf Prozent angelegt hätte. Sein Ergebnis war eine Kugel aus '
          'Gold, größer als viele Erden. Das Beispiel heißt heute '
          'Josephspfennig.',
          quellen: [
            AktenQuelle(
                'Wikipedia: Josephspfennig',
                'https://de.wikipedia.org/wiki/Josephspfennig'),
          ],
        ),
        AktenAbschnitt(
          'Warum das niemand erlebt hat',
          'Die Rechnung stimmt, aber keine Bank und kein Staat hat '
          'zweitausend Jahre überdauert. Kriege, Pleiten, Währungsreformen '
          'und gestrichene Schulden unterbrechen die Reihe immer wieder. '
          'Genau daran sieht man, dass Schulden nicht endlos schneller '
          'wachsen können als das, was Menschen erarbeiten.',
        ),
        AktenAbschnitt(
          'Was das für dich heißt',
          'Beim Sparen arbeitet die Zeit für dich, bei Schulden gegen dich. '
          'Ein überzogenes Konto ist meist viel teurer als ein gewöhnlicher '
          'Kredit. Wenn dir Schulden über den Kopf wachsen, helfen '
          'anerkannte Beratungsstellen kostenlos.',
          quellen: [
            AktenQuelle(
                'Schuldnerberatung finden',
                'https://www.meine-schulden.de/'),
          ],
        ),
      ],
      mitmachen: Mitmachen.zinsen,
      frage:
          'Bei welchem deiner Verträge zahlst du Zinsen, ohne es zu merken?',
    ),
    ErklaertThema(
      id: 'zentralbank',
      titel: 'Was macht eine Zentralbank?',
      kurz:
          'Die Bank der Banken',
      titelbild: AktenBild(
        datei: 'erklaert/geld_ezb.webp',
        breite: 1216,
        hoehe: 795,
        text:
            'Der Neubau der Europäischen Zentralbank in Frankfurt im '
            'September 2013, kurz vor der Fertigstellung.',
        herkunft: 'Epizentrum, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Frankfurt_EZB-Neubau.201'
            '30909.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ihre Aufgabe',
          'Im Euroraum ist das die Europäische Zentralbank in Frankfurt '
          'zusammen mit den nationalen Zentralbanken wie der Bundesbank. '
          'Nach den europäischen Verträgen soll sie vor allem die Preise '
          'stabil halten. Als Ziel nennt sie zwei Prozent Teuerung auf '
          'mittlere Sicht.',
          quellen: [
            AktenQuelle(
                'Europäische Zentralbank: Preisstabilität',
                'https://www.ecb.europa.eu/mopo/intro/html/index.de.html'),
          ],
        ),
        AktenAbschnitt(
          'Ihr Werkzeug',
          'Die Zentralbank legt fest, was Banken zahlen, wenn sie sich bei '
          'ihr Geld leihen, und was sie bekommen, wenn sie es dort lagern. '
          'Steigt dieser Zins, werden Kredite teurer, und viele verschieben '
          'Hausbau oder Kauf. So soll die Teuerung sinken. In Krisen hat die '
          'EZB auch Staatsanleihen gekauft.',
        ),
        AktenAbschnitt(
          'Wer kontrolliert sie?',
          'Die EZB ist unabhängig. Keine Regierung darf ihr Weisungen geben. '
          'Dahinter steht die Erfahrung von 1923, als der Staat die '
          'Reichsbank zum Drucken benutzte. Kritiker halten dagegen, dass so '
          'viel Macht bei Menschen liegt, die niemand gewählt hat. Das '
          'Bundesverfassungsgericht hat 2020 in einem Urteil zu den '
          'Anleihekäufen verlangt, dass die EZB ihre Abwägung besser '
          'begründet.',
          quellen: [
            AktenQuelle(
                'Bundesverfassungsgericht, Urteil vom 5. Mai 2020',
                'https://www.bundesverfassungsgericht.de/SharedDocs/Entscheid'
                'ungen/DE/2020/05/rs20200505_2bvr085915.html'),
          ],
        ),
      ],
      verweise: [
        Verweis('Das Federal Reserve System in den USA', 'artikel', 'mat_037'),
      ],
    ),
    ErklaertThema(
      id: 'biz',
      titel: 'Die Bank der Zentralbanken',
      kurz:
          'Der runde Turm in Basel',
      titelbild: AktenBild(
        datei: 'erklaert/geld_biz.webp',
        breite: 1144,
        hoehe: 1216,
        text:
            'Der Turm der Bank für Internationalen Zahlungsausgleich am '
            'Bahnhof in Basel.',
        herkunft: 'Wladyslaw Sojka, Freie Kunst Lizenz',
        url:
            'https://commons.wikimedia.org/wiki/File:Basel_-_Bank_f%C3%BCr_in'
            'ternationalen_Zahlungsausgleich2.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Gegründet für die Kriegsschulden',
          'Die Bank für Internationalen Zahlungsausgleich, kurz BIZ, '
          'entstand 1930. Sie sollte die deutschen Zahlungen nach dem Ersten '
          'Weltkrieg abwickeln. Als diese bald endeten, wurde sie zum '
          'Treffpunkt der Zentralbanken. Dort legen Zentralbanken einen Teil '
          'ihrer Reserven an, und ihre Chefs sprechen sich regelmäßig ab.',
          quellen: [
            AktenQuelle(
                'BIZ: Eigene Geschichte',
                'https://www.bis.org/about/history.htm'),
          ],
        ),
        AktenAbschnitt(
          'Das Gold der Tschechoslowakei',
          'Im März 1939, kurz nach dem deutschen Einmarsch in Prag, buchte '
          'die BIZ rund 23 Tonnen tschechoslowakisches Gold auf die '
          'Reichsbank um. Das gilt als dunkelstes Kapitel des Hauses. Auf '
          'der Konferenz von Bretton Woods wurde 1944 sogar ihre Auflösung '
          'empfohlen. Dazu kam es nicht.',
          quellen: [
            AktenQuelle(
                'Wikipedia, englisch: Bank for International Settlements',
                'https://en.wikipedia.org/wiki/Bank_for_International_Settlem'
                'ents'),
          ],
        ),
        AktenAbschnitt(
          'Und heute?',
          'Am bekanntesten sind die Basler Regeln. Sie sagen, wie viel '
          'eigenes Geld Banken als Puffer halten sollen. Die Regeln sind '
          'Empfehlungen und werden erst Gesetz, wenn Parlamente sie '
          'übernehmen. Für das Gebäude und die Mitarbeiter gelten '
          'Sonderrechte, wie sie auch andere internationale Einrichtungen '
          'haben. Aus diesem Abstand wächst viel Misstrauen, deshalb lohnt '
          'sich der Blick in die Berichte, die die Bank jedes Jahr selbst '
          'veröffentlicht.',
          quellen: [
            AktenQuelle(
                'BIZ: Jahresberichte',
                'https://www.bis.org/annualeconomicreports/index.htm'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'goldverbot',
      titel: 'Als Gold verboten war',
      kurz:
          'Deutschland 1923 und 1936, USA 1933',
      titelbild: AktenBild(
        datei: 'erklaert/geld_eo6102.webp',
        breite: 668,
        hoehe: 1000,
        text:
            'Aushang in amerikanischen Postämtern von 1933: Gold ist bis zum '
            '1. Mai abzuliefern. Unten steht die Strafe.',
        herkunft: 'U.S. Government Printing Office, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Executive_Order_6102.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'USA 1933',
          'Am 5. April 1933 unterschrieb Präsident Roosevelt die Verfügung '
          '6102. Wer Goldmünzen, Barren oder Goldscheine besaß, musste sie '
          'bis zum 1. Mai bei einer Bank abgeben und bekam Papiergeld dafür. '
          'Frei blieben 100 Dollar je Person, Sammlermünzen und Gold für '
          'Handwerk und Zahnärzte. Die Strafe reichte bis 10.000 Dollar oder '
          'zehn Jahre Haft. Ein Jahr später setzte der Kongress den '
          'Goldpreis von 20,67 auf 35 Dollar je Unze herauf. Wer abgeliefert '
          'hatte, ging dabei leer aus. Erst Ende 1974 durften Amerikaner '
          'wieder frei Goldbarren besitzen.',
          quellen: [
            AktenQuelle(
                'Verfügung 6102 im Wortlaut, The American Presidency Project',
                'https://www.presidency.ucsb.edu/documents/executive-order-61'
                '02-requiring-gold-coin-gold-bullion-and-gold-certificates-be'
                '-delivered'),
          ],
        ),
        AktenAbschnitt(
          'Deutschland',
          'Auch die Weimarer Republik ließ 1923 in der höchsten '
          'Geldentwertung Gold und Devisen einziehen. 1931 folgten neue '
          'Grenzen, 1936 drohte der nationalsozialistische Staat mit '
          'schweren Strafen. Nach dem Krieg blieben Beschränkungen der '
          'Besatzungsmächte zum Teil bis 1955 bestehen.',
          quellen: [
            AktenQuelle(
                'Wikipedia: Goldverbot, mit den einzelnen Verordnungen',
                'https://de.wikipedia.org/wiki/Goldverbot'),
          ],
        ),
        AktenAbschnitt(
          'Als der Dollar sein Gold verlor',
          'Nach 1944 konnten Staaten Dollar gegen Gold eintauschen. Am 15. '
          'August 1971 beendete Präsident Nixon das. Seitdem ist keine große '
          'Währung mehr durch Gold gedeckt. Ihr Wert hängt daran, wie viel '
          'Geld es gibt, was dafür hergestellt wird und ob die Menschen ihm '
          'vertrauen.',
          bilder: [
            AktenBild(
              datei: 'erklaert/geld_gold3.webp',
              breite: 1216,
              hoehe: 811,
              text:
                  'Ein Goldbarren im Geldmuseum in Zürich.',
              herkunft: 'Ank Kumar, CC BY-SA 4.0',
              url:
                  'https://commons.wikimedia.org/wiki/File:Bullion_Gold_bar_a'
                  't_Swiss_Money_Museum_%28Ank_Kumar%2C_Infosys%29.jpg',
            ),
          ],
        ),
      ],
      frage:
          'Was gibt einem Schein seinen Wert, wenn kein Gold mehr dahinter '
          'liegt?',
    ),
    ErklaertThema(
      id: 'inflation',
      titel: 'Inflation 1923 und heute',
      kurz:
          'Als ein Brot Milliarden kostete',
      titelbild: AktenBild(
        datei: 'erklaert/geld_notgeld.webp',
        breite: 1216,
        hoehe: 660,
        text:
            'Gutschein der Reichsbahn in Dresden über hundert Milliarden '
            'Mark vom Oktober 1923.',
        herkunft: 'Reichsbahndirektion Dresden, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Dresden_Hundert_Milliard'
            'en_vs.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wie es dazu kam',
          'Das Kaiserreich bezahlte den Krieg vor allem mit Schulden. Danach '
          'kamen Reparationen dazu. Als Frankreich und Belgien im Januar '
          '1923 das Ruhrgebiet besetzten, bezahlte die Reichsregierung die '
          'streikenden Arbeiter mit frisch gedrucktem Geld. Im November 1923 '
          'kostete ein Dollar 4,2 Billionen Mark. Städte, Firmen und die '
          'Reichsbahn druckten eigene Scheine, weil die Reichsbank nicht '
          'nachkam.',
          quellen: [
            AktenQuelle(
                'Wikipedia: Deutsche Inflation 1914 bis 1923',
                'https://de.wikipedia.org/wiki/Deutsche_Inflation_1914_bis_19'
                '23'),
          ],
          bilder: [
            AktenBild(
              datei: 'erklaert/geld_notgeld2.webp',
              breite: 1216,
              hoehe: 966,
              text:
                  'Notgeld der Stadt Konstanz über hundert Milliarden Mark.',
              herkunft: 'Stadt Konstanz 1923, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:D-BW-KN-Konstanz_-'
                  '_Notgeld_-_1923_-_100_Milliarden_Mark_-_V.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Wer verlor und wer gewann',
          'Wer gespart hatte, verlor alles. Wer Schulden hatte, war sie los, '
          'auch der Staat. Wer Häuser, Maschinen oder Land besaß, behielt '
          'sie. Am 15. November 1923 kam die Rentenmark, und der Spuk endete '
          'fast über Nacht.',
        ),
        AktenAbschnitt(
          'Und heute?',
          'Das Statistische Bundesamt misst jeden Monat die Preise eines '
          'festen Warenkorbs. 2022 stiegen sie im Durchschnitt um 6,9 '
          'Prozent, mehr als in jedem anderen Jahr seit der '
          'Wiedervereinigung. Deine eigene Teuerung kann anders aussehen, je '
          'nachdem, ob du viel heizt, viel fährst oder zur Miete wohnst. Das '
          'Amt bietet dafür einen Rechner an.',
          quellen: [
            AktenQuelle(
                'Statistisches Bundesamt: Persönlicher Inflationsrechner',
                'https://www.destatis.de/DE/Themen/Wirtschaft/Preise/Verbrauc'
                'herpreisindex/Methoden/Internetprogramm.html'),
          ],
        ),
      ],
      mitmachen: Mitmachen.kaufkraft,
      frage:
          'Welche Sache kaufst du regelmäßig, deren Preis du vor zehn Jahren '
          'noch weißt?',
    ),
    ErklaertThema(
      id: 'blackrock',
      titel: 'BlackRock, Vanguard und die Stimmrechte',
      kurz:
          'Wem gehören die großen Firmen?',
      titelbild: AktenBild(
        datei: 'erklaert/geld_boerse.webp',
        breite: 1216,
        hoehe: 805,
        text:
            'Der Handelssaal der Börse von New York an der Wall Street.',
        herkunft: 'Thomas J. O\'Halloran, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:NY_stock_exchange_trader'
            's_floor_LC-U9-10548-6.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Was diese Firmen tun',
          'BlackRock, gegründet 1988, und Vanguard, gegründet 1975, '
          'verwalten Geld anderer Leute. BlackRock nennt für Mitte 2026 über '
          '15 Billionen Dollar. Das Geld gehört Rentenkassen, Versicherungen '
          'und Sparern, die zum Beispiel einen Indexfonds besitzen. Weil '
          'solche Fonds einfach alle großen Aktien kaufen, stehen die beiden '
          'Namen bei fast jeder großen Firma in der Liste der Eigentümer.',
          quellen: [
            AktenQuelle(
                'BlackRock: Zahlen des Unternehmens',
                'https://www.blackrock.com/corporate/about-us'),
          ],
        ),
        AktenAbschnitt(
          'Der wunde Punkt',
          'Zu jeder Aktie gehört eine Stimme auf der Hauptversammlung. Diese '
          'Stimmen gibt oft der Verwalter ab und nicht der Sparer. Forscher '
          'der Universität Amsterdam haben 2017 gezeigt, dass BlackRock, '
          'Vanguard und State Street zusammen in fast neun von zehn der 500 '
          'größten amerikanischen Aktiengesellschaften der größte '
          'Anteilseigner sind. Sie stimmen meist mit der Firmenleitung. '
          'Wettbewerbshüter fragen außerdem, ob Konkurrenten noch hart '
          'gegeneinander kämpfen, wenn ihnen dieselben Verwalter gehören.',
          quellen: [
            AktenQuelle(
                'Fichtner, Heemskerk, Garcia-Bernardo: Hidden power of the '
                'Big Three?',
                'https://www.cambridge.org/core/journals/business-and-politic'
                's/article/hidden-power-of-the-big-three-passive-index-funds-'
                'reconcentration-of-corporate-ownership-and-new-financial-ris'
                'k/30AD689509AAD62F5B677E916C28C4B6'),
          ],
        ),
        AktenAbschnitt(
          'Was oft verwechselt wird',
          'Die Firmen besitzen das verwaltete Geld nicht und können es nicht '
          'ausgeben. Vanguard gehört nach eigener Auskunft seinen Fonds und '
          'damit deren Anlegern. Seit 2022 lässt BlackRock einen Teil der '
          'Kunden selbst bestimmen, wie ihre Stimmen abgegeben werden.',
          quellen: [
            AktenQuelle(
                'BlackRock: Voting Choice',
                'https://www.blackrock.com/corporate/about-us/investment-stew'
                'ardship/blackrock-voting-choice'),
          ],
        ),
      ],
      verweise: [
        Verweis(
            'Selbst nachsehen: Wer gehört zu wem?',
            'werkzeug',
            'materie/Wer gehört zu wem?'),
      ],
      frage:
          'Wenn du Anteile an einem Fonds hast: Weißt du, wie in deinem '
          'Namen abgestimmt wird?',
    ),
    ErklaertThema(
      id: 'knappheit',
      titel: 'Künstlich knapp gemacht',
      kurz:
          'Glühlampen, Diamanten und das Ablaufdatum',
      titelbild: AktenBild(
        datei: 'erklaert/geld_lampe.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Die Lampe von 1901 hängt in der Feuerwache von Livermore und '
            'brennt noch.',
        herkunft: 'Rjaerial, CC BY-SA 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Centennial_Bulb_in_Fire_'
            'Station_6%2C_Livermore%2C_California_in_April_2001.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Die Lampe, die nicht lange brennen durfte',
          'Am 15. Januar 1925 trat in Genf eine Absprache der großen '
          'Lampenhersteller in Kraft, darunter Osram, Philips und General '
          'Electric über Tochterfirmen. Sie teilten die Märkte auf und '
          'legten die Lebensdauer auf 1.000 Stunden fest. Wer länger '
          'haltende Lampen lieferte, zahlte eine Strafe nach einer festen '
          'Tabelle. Die Firmen erklärten, kürzere Lampen leuchteten heller '
          'und sparsamer. Das stimmt technisch zum Teil. Die Strafen zeigen '
          'aber, dass es auch ums Verkaufen ging.',
          quellen: [
            AktenQuelle(
                'Wikipedia: Phoebuskartell, mit den Unterlagen',
                'https://de.wikipedia.org/wiki/Phoebuskartell'),
          ],
        ),
        AktenAbschnitt(
          'Die Lampe in der Feuerwache',
          'In Livermore in Kalifornien brennt eine Lampe seit 1901 fast ohne '
          'Pause. Sie ist das Lieblingsbeispiel für gute alte Technik. Dazu '
          'gehört auch, dass sie nur noch schwach glimmt wie ein Nachtlicht '
          'und fast nie ausgeschaltet wird. Beides schont den Faden.',
          quellen: [
            AktenQuelle(
                'Wikipedia, englisch: Centennial Light',
                'https://en.wikipedia.org/wiki/Centennial_Light'),
          ],
        ),
        AktenAbschnitt(
          'Diamanten',
          'Die Firma De Beers beherrschte im 20. Jahrhundert 80 bis 85 '
          'Prozent des Handels mit Rohdiamanten. Sie hielt Steine zurück, '
          'damit der Preis hoch blieb, und warb mit dem Satz, ein Diamant '
          'sei unvergänglich. 2004 bekannte sie sich in den USA schuldig, '
          'Preise für Industriediamanten abgesprochen zu haben, und zahlte '
          'zehn Millionen Dollar.',
          quellen: [
            AktenQuelle(
                'Wikipedia, englisch: De Beers',
                'https://en.wikipedia.org/wiki/De_Beers'),
          ],
        ),
        AktenAbschnitt(
          'Was sich geändert hat',
          'Die Europäische Union hat 2024 ein Recht auf Reparatur '
          'beschlossen. Hersteller von Waschmaschinen, Kühlschränken oder '
          'Handys müssen Ersatzteile anbieten und dürfen Reparaturen nicht '
          'durch Tricks verhindern.',
          quellen: [
            AktenQuelle(
                'Richtlinie (EU) 2024/1799 im Wortlaut',
                'https://eur-lex.europa.eu/eli/dir/2024/1799/oj?locale=de'),
          ],
        ),
      ],
      frage:
          'Welches Gerät bei dir wäre mit einem Ersatzteil noch zu retten?',
    ),
    ErklaertThema(
      id: 'bargeld',
      titel: 'Bargeld und digitaler Euro',
      kurz:
          'Was geplant ist und was nicht',
      titelbild: AktenBild(
        datei: 'erklaert/geld_schein.webp',
        breite: 720,
        hoehe: 554,
        text:
            'Die Euroscheine der zweiten Serie. Der Aufdruck „Specimen“ '
            'heißt Muster.',
        herkunft: 'Europäische Zentralbank, Musterbild',
        url:
            'https://commons.wikimedia.org/wiki/File:Euro_Series_Banknotes_%2'
            '82019%29.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Was die EZB plant',
          'Der digitale Euro soll ein Konto oder eine Karte mit echtem '
          'Zentralbankgeld sein. Nach Angaben der EZB ergänzt er das '
          'Bargeld, kostet nichts, bringt keine Zinsen und funktioniert auch '
          'ohne Netz. Es soll eine Obergrenze geben, damit nicht alle '
          'gleichzeitig ihr Geld von den Banken abziehen. Ein Probelauf ist '
          'für die zweite Hälfte 2027 vorgesehen. Davor müssen das '
          'Europäische Parlament und die Staaten ein Gesetz beschließen.',
          quellen: [
            AktenQuelle(
                'Europäische Zentralbank: Fragen zum digitalen Euro',
                'https://www.ecb.europa.eu/euro/digital_euro/faqs/html/ecb.fa'
                'q_digital_euro.de.html'),
          ],
        ),
        AktenAbschnitt(
          'Wovor Kritiker warnen',
          'Datenschützer und Bürgerrechtler fürchten, dass jede Zahlung '
          'nachvollziehbar wird. Sie fragen auch, ob man Geld später mit '
          'Bedingungen versehen könnte, etwa einem Verfallsdatum. Die EZB '
          'schreibt, sie werde einzelne Personen nicht sehen können und '
          'programmierbares Geld sei ausgeschlossen. Ob das so bleibt, '
          'entscheidet der Gesetzestext. Deshalb lohnt es sich, genau dort '
          'nachzulesen.',
        ),
        AktenAbschnitt(
          'Die Grenze für Barzahlungen',
          'Ab dem 10. Juli 2027 gilt in der ganzen Europäischen Union eine '
          'Obergrenze von 10.000 Euro für Barzahlungen an Geschäftsleute. '
          'Unter Privatleuten gilt sie nicht. Einzelne Länder dürfen '
          'strenger sein. Begründet wird sie mit dem Kampf gegen Geldwäsche.',
          quellen: [
            AktenQuelle(
                'Verordnung (EU) 2024/1624 im Wortlaut',
                'https://eur-lex.europa.eu/legal-content/DE/TXT/HTML/?uri=OJ:'
                'L_202401624'),
          ],
        ),
      ],
      frage:
          'Wofür benutzt du Bargeld, und was würde dir ohne es fehlen?',
    ),
    ErklaertThema(
      id: 'woergl',
      titel: 'Eigenes Geld: Wörgl, Chiemgauer, Bitcoin',
      kurz:
          'Drei Versuche, es anders zu machen',
      titelbild: AktenBild(
        datei: 'erklaert/geld_woergl2.webp',
        breite: 1216,
        hoehe: 729,
        text:
            'Zehn Schilling der Nothilfe Wörgl. Rechts sitzen die Felder für '
            'die monatlichen Marken.',
        herkunft: 'Thom16, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Freigeld_10.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wörgl 1932',
          'Mitten in der großen Krise war die Kasse der Tiroler Gemeinde '
          'leer, und rund 1.500 Menschen hatten keine Arbeit. Bürgermeister '
          'Michael Unterguggenberger ließ eigene Scheine ausgeben, gedeckt '
          'durch Schillinge auf der Bank. Jeden Monat verlor ein Schein ein '
          'Prozent, wenn man keine Marke aufklebte. Also gab ihn jeder '
          'schnell weiter. Die Gemeinde baute damit Straßen und eine Brücke, '
          'und die Arbeitslosigkeit sank von 21 auf 15 Prozent, während sie '
          'im übrigen Land stieg. Über hundert Gemeinden wollten mitmachen. '
          'Die Nationalbank sah ihr Recht auf Geldausgabe verletzt, und im '
          'September 1933 war Schluss. Forscher streiten bis heute, wie viel '
          'die Scheine selbst bewirkten und wie viel die zusätzlichen '
          'Arbeiten.',
          quellen: [
            AktenQuelle(
                'Wikipedia: Wörgler Geldexperiment',
                'https://de.wikipedia.org/wiki/W%C3%B6rgler_Geldexperiment'),
          ],
          bilder: [
            AktenBild(
              datei: 'erklaert/geld_woergl.webp',
              breite: 1216,
              hoehe: 912,
              text:
                  'Tafel am Freigeld-Wanderweg in Wörgl. Das alte Foto zeigt '
                  'den Bau der Brücke.',
              herkunft: 'Ironbernietyrol, CC BY-SA 4.0',
              url:
                  'https://commons.wikimedia.org/wiki/File:Schild_Freigeld-Wa'
                  'nderweg_W%C3%B6rgl_-_M%C3%BCllnertalbr%C3%BCcke.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die Idee dahinter',
          'Sie stammt vom Kaufmann Silvio Gesell, der 1916 sein Buch über '
          'Freiland und Freigeld veröffentlichte. Geld soll wie Brot altern, '
          'damit es niemand hortet. Der Philosoph Georg Simmel fragte schon '
          '1900 in der „Philosophie des Geldes“, was Geld mit unseren '
          'Beziehungen macht.',
          quellen: [
            AktenQuelle(
                'Georg Simmel: Philosophie des Geldes, Volltext',
                'https://projekt-gutenberg.org/authors/georg-simmel/books/phi'
                'losophie-des-geldes/chapter/7'),
          ],
        ),
        AktenAbschnitt(
          'Der Chiemgauer',
          'Seit 2003 gibt es in Oberbayern ein Regionalgeld, das aus einem '
          'Schulprojekt entstand. Es läuft neben dem Euro, gilt nur bei '
          'Geschäften der Gegend und unterstützt Vereine.',
          quellen: [
            AktenQuelle(
                'Wikipedia: Chiemgauer',
                'https://de.wikipedia.org/wiki/Chiemgauer'),
          ],
        ),
        AktenAbschnitt(
          'Bitcoin',
          'Am 3. Januar 2009 startete unter dem Namen Satoshi Nakamoto ein '
          'Geld ganz ohne Bank. Ein gemeinsames Kassenbuch auf vielen '
          'Rechnern ersetzt sie. Mehr als 21 Millionen Einheiten soll es nie '
          'geben. Der Wert schwankt stark, verlorene Schlüssel lassen sich '
          'nicht ersetzen, und das Betreiben des Netzes braucht viel Strom.',
          quellen: [
            AktenQuelle(
                'Satoshi Nakamoto: Das Originalpapier von 2008',
                'https://bitcoin.org/bitcoin.pdf'),
          ],
        ),
      ],
      verweise: [
        Verweis('Krypto-Werkzeug der App', 'werkzeug', 'materie/krypto'),
      ],
      frage:
          'Würdest du Geld benutzen, das langsam verfällt, wenn es dafür in '
          'deiner Stadt bleibt?',
    ),
  ],
);
