// Was wirklich gesagt wurde.

import '../akten/akten_modell.dart';
import 'erklaert_modell.dart';

const redenBereich = ErklaertBereich(
  id: 'reden',
  titel: 'Große Reden im Wortlaut',
  kurz: 'Was wirklich gesagt wurde',
  einleitung:
      'Von berühmten Reden kennt man oft nur einen Satz. Hier stehen die '
      'wichtigsten Stellen im Original, dazu der Anlass und ein Weg zum '
      'ganzen Text. Wo eine Rede auf Englisch gehalten wurde, stammt die '
      'deutsche Fassung von uns.',
  foto: 'assets/images/tools/materie_schreibtisch.webp',
  verweise: [
    Verweis('Weltpolitik verstehen', 'erklaert', 'weltpolitik'),
  ],
  themen: [
    ErklaertThema(
      id: 'lincoln',
      titel: 'Abraham Lincoln in Gettysburg',
      kurz: '19. November 1863',
      gruppe: 'Amerika',
      titelbild: AktenBild(
        datei: 'erklaert/r_lincoln.webp',
        breite: 1216,
        hoehe: 992,
        text: 'Die Menge in Gettysburg am 19. November 1863. Lincoln steht '
            'ohne Hut in der Bildmitte.',
        herkunft: 'Library of Congress, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Lincolnatgettysburg.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anlass',
          'Vier Monate nach der blutigsten Schlacht des amerikanischen '
              'Bürgerkriegs wurde ein Friedhof eingeweiht. Der Hauptredner '
              'sprach zwei Stunden. Lincoln brauchte danach ungefähr zwei '
              'Minuten.',
        ),
        AktenAbschnitt(
          'Im Original',
          '„… that we here highly resolve that these dead shall not have '
              'died in vain, that this nation, under God, shall have a new birth '
              'of freedom, and that government of the people, by the people, for '
              'the people, shall not perish from the earth.“',
        ),
        AktenAbschnitt(
          'Auf Deutsch',
          '„… dass wir hier feierlich beschließen, dass diese Toten nicht '
              'umsonst gestorben sein sollen, dass diese Nation unter Gott eine '
              'neue Geburt der Freiheit erleben soll, und dass die Regierung des '
              'Volkes, durch das Volk und für das Volk nicht von der Erde '
              'verschwinden soll.“',
          quellen: [
            AktenQuelle('Die Handschriften der Rede, Library of Congress',
                'https://www.loc.gov/exhibits/gettysburg-address/'),
          ],
        ),
        AktenAbschnitt(
          'Was oft fehlt',
          'Von der Sklaverei sprach Lincoln an diesem Tag nicht '
              'ausdrücklich. Er sprach von dem Satz, dass alle Menschen gleich '
              'geschaffen sind. Die Zuhörer wussten, was er meinte.',
        ),
      ],
    ),
    ErklaertThema(
      id: 'suttner',
      titel: 'Bertha von Suttner in Kristiania',
      kurz: '18. April 1906',
      gruppe: 'Frieden',
      titelbild: AktenBild(
        datei: 'erklaert/r_suttner.webp',
        breite: 330,
        hoehe: 463,
        text: 'Bertha von Suttner im Jahr 1906.',
        herkunft: 'Carl Pietzner, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Bertha-von-Suttner-1906.'
            'jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anlass',
          'Als erste Frau hielt die österreichische Schriftstellerin die '
              'Rede zum Friedensnobelpreis. Ihr Roman „Die Waffen nieder!“ war '
              'in viele Sprachen übersetzt worden.',
        ),
        AktenAbschnitt(
          'Worum es ihr ging',
          'Sie sagte, Glück entstehe nur im Frieden, und das erste Recht '
              'jedes Menschen sei das Recht zu leben. Zwei Weltanschauungen '
              'kämpften miteinander: eine, die Krieg für ewig hält, und eine, '
              'die ihn für überwindbar hält. Sie verlangte Schiedsgerichte, ein '
              'Bündnis der Staaten und ein internationales Gericht.',
          quellen: [
            AktenQuelle(
                'Die ganze Rede beim Nobelkomitee, Englisch',
                'https://www.nobelprize.org/prizes/peace/1905/suttner/lecture'
                    '/'),
          ],
        ),
        AktenAbschnitt(
          'Was daraus wurde',
          'Bertha von Suttner starb am 21. Juni 1914. Eine Woche später '
              'fielen die Schüsse von Sarajevo. Ihre drei Forderungen gibt es '
              'heute als Schiedshof, Vereinte Nationen und Internationalen '
              'Gerichtshof.',
        ),
      ],
      verweise: [
        Verweis('Wie der Erste Weltkrieg begann', 'erklaert',
            'weltpolitik/ersterkrieg'),
      ],
    ),
    ErklaertThema(
      id: 'wilson',
      titel: 'Woodrow Wilsons Vierzehn Punkte',
      kurz: '8. Januar 1918',
      gruppe: 'Frieden',
      titelbild: AktenBild(
        datei: 'erklaert/r_wilson.webp',
        breite: 977,
        hoehe: 1216,
        text: 'Präsident Woodrow Wilson, amtliches Gemälde von 1913.',
        herkunft: 'Frank Graham Cootes, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:President_Woodrow_Wilson'
            '_%281913%29.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anlass',
          'Der amerikanische Präsident erklärte dem Kongress, wofür sein '
              'Land im Ersten Weltkrieg kämpfte. Viele Deutsche hofften später '
              'auf einen Frieden nach diesen Punkten.',
        ),
        AktenAbschnitt(
          'Punkt eins im Original',
          '„Open covenants of peace, openly arrived at, after which there '
              'shall be no private international understandings of any kind but '
              'diplomacy shall proceed always frankly and in the public view.“',
        ),
        AktenAbschnitt(
          'Auf Deutsch',
          '„Offene Friedensverträge, offen zustande gekommen. Danach soll es '
              'keinerlei geheime internationale Absprachen mehr geben, sondern '
              'die Diplomatie soll immer ehrlich und vor aller Augen vorgehen.“',
          quellen: [
            AktenQuelle(
                'Die ganze Rede, US-Nationalarchiv',
                'https://www.archives.gov/milestone-documents/president-woodr'
                    'ow-wilsons-14-points'),
          ],
        ),
        AktenAbschnitt(
          'Was daraus wurde',
          'Der letzte Punkt führte zum Völkerbund. Beim Vertrag von '
              'Versailles setzten sich aber viele andere Interessen durch. Die '
              'USA traten dem Völkerbund nie bei, weil der Senat ablehnte.',
        ),
      ],
      verweise: [
        Verweis('Akte: Der Vertrag von Versailles', 'akte',
            'deutschland/deutschland_versailles'),
      ],
    ),
    ErklaertThema(
      id: 'scheidemann',
      titel: 'Philipp Scheidemann ruft die Republik aus',
      kurz: '9. November 1918',
      gruppe: 'Deutschland',
      titelbild: AktenBild(
        datei: 'erklaert/r_scheidemann.webp',
        breite: 960,
        hoehe: 1207,
        text: 'Der Reichstag am 9. November 1918. Vom Fenster aus ruft Philipp '
            'Scheidemann die Republik aus.',
        herkunft: 'Erich Greiser, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Ausrufung_Republik_Schei'
            'demann.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anlass',
          'In Berlin streikten Hunderttausende, der Kaiser war am Ende. Am '
              'frühen Nachmittag trat der Sozialdemokrat Scheidemann an ein '
              'Fenster des Reichstags und sprach zur Menge.',
        ),
        AktenAbschnitt(
          'Was ein Zuhörer mitschrieb',
          '„Das deutsche Volk hat auf der ganzen Linie gesiegt. Das alte '
              'Morsche ist zusammengebrochen; der Militarismus ist erledigt! Die '
              'Hohenzollern haben abgedankt! Es lebe die deutsche Republik!“',
        ),
        AktenAbschnitt(
          'Warum es zwei Fassungen gibt',
          'In Büchern steht oft ein anderer Wortlaut: „Das Alte und Morsche, '
              'die Monarchie ist zusammengebrochen. Es lebe das Neue!“ Den '
              'schrieb Scheidemann zehn Jahre später in seine Erinnerungen. Der '
              'Journalist Ernst Friedegg stenografierte dagegen an Ort und '
              'Stelle. Auch die bekannte Tonaufnahme hat Scheidemann erst Jahre '
              'danach gesprochen.',
          quellen: [
            AktenQuelle(
                'Beide Fassungen im Vergleich, Wissenschaftliche Dienste des '
                    'Bundestags',
                'https://www.bundestag.de/blob/575240/c32108ddfaa77a08b0cbea8'
                    'a6b14a788/wd-1-034-18-pdf-data.pdf'),
          ],
        ),
      ],
      verweise: [
        Verweis('Akte: November 1918', 'akte',
            'deutschland/deutschland_november1918'),
      ],
      frage: 'Welche Fassung klingt für dich echter, und warum?',
    ),
    ErklaertThema(
      id: 'wels',
      titel: 'Otto Wels gegen das Ermächtigungsgesetz',
      kurz: '23. März 1933',
      gruppe: 'Deutschland',
      titelbild: AktenBild(
        datei: 'erklaert/r_wels.webp',
        breite: 500,
        hoehe: 629,
        text: 'Otto Wels, Aufnahme aus dem Reichstagshandbuch von 1932.',
        herkunft: 'Deutscher Reichstag, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Otto_Wels_1932.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anlass',
          'Hitler verlangte das Recht, Gesetze ohne das Parlament zu '
              'erlassen. Im Saal standen bewaffnete SA- und SS-Männer. Die '
              'Abgeordneten der KPD waren verhaftet oder auf der Flucht, auch 26 '
              'Sozialdemokraten fehlten. Trotzdem sprach der Parteivorsitzende '
              'Otto Wels.',
        ),
        AktenAbschnitt(
          'Im Wortlaut',
          '„Freiheit und Leben kann man uns nehmen, die Ehre nicht.“ „Noch '
              'niemals, seit es einen Deutschen Reichstag gibt, ist die '
              'Kontrolle der öffentlichen Angelegenheiten durch die gewählten '
              'Vertreter des Volkes in solchem Maße ausgeschaltet worden, wie es '
              'jetzt geschieht, und wie es durch das neue Ermächtigungsgesetz '
              'noch mehr geschehen soll. Eine solche Allmacht der Regierung muß '
              'sich um so schwerer auswirken, als auch die Presse jeder '
              'Bewegungsfreiheit entbehrt.“ „Kein Ermächtigungsgesetz gibt Ihnen '
              'die Macht, Ideen, die ewig und unzerstörbar sind, zu vernichten.“ '
              '„Wir grüßen die Verfolgten und Bedrängten. Wir grüßen unsere '
              'Freunde im Reich. Ihre Standhaftigkeit und Treue verdienen '
              'Bewunderung.“',
          quellen: [
            AktenQuelle(
                'Die ganze Rede, Deutsche Geschichte in Dokumenten',
                'https://germanhistorydocs.org/de/deutschland-nationalsoziali'
                    'smus-1933-1945/rede-des-sozialdemokratischen-reichstagsabgeo'
                    'rdneten-otto-wels-gegen-den-erlass-des-ermaechtigungsgesetze'
                    's-23-maerz-1933'),
          ],
        ),
        AktenAbschnitt(
          'Was daraus wurde',
          'Alle 94 anwesenden Sozialdemokraten stimmten mit Nein, alle '
              'anderen Parteien mit Ja. Drei Monate später war die SPD verboten. '
              'Wels starb 1939 im Exil in Paris.',
        ),
      ],
    ),
    ErklaertThema(
      id: 'schmid',
      titel: 'Carlo Schmid: Was heißt eigentlich Grundgesetz?',
      kurz: '8. September 1948',
      gruppe: 'Deutschland',
      titelbild: AktenBild(
        datei: 'erklaert/r_schmid.webp',
        breite: 500,
        hoehe: 667,
        text: 'Carlo Schmid im November 1963 in Den Haag.',
        herkunft: 'Harry Pot, Nationaal Archief, CC0',
        url: 'https://commons.wikimedia.org/wiki/File:Carlo_Schmid_%281963%29.'
            'jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anlass',
          'In Bonn begann der Parlamentarische Rat mit der Arbeit. '
              'Westdeutschland war noch besetzt, der Osten durfte nicht '
              'mitreden. Carlo Schmid erklärte, warum man vorerst nur ein '
              'Grundgesetz für ein „Staatsfragment“ schreiben könne.',
        ),
        AktenAbschnitt(
          'Zwei Sätze im Wortlaut',
          '„Die Grundrechte müssen das Grundgesetz regieren; sie dürfen '
              'nicht nur ein Anhängsel des Grundgesetzes sein.“ Und über Feinde '
              'der Demokratie: Man müsse „auch den Mut zur Intoleranz denen '
              'gegenüber aufbringen, die die Demokratie gebrauchen wollen, um '
              'sie umzubringen“.',
          quellen: [
            AktenQuelle(
                'Demokratiegeschichte: Auszüge der Rede im Wortlaut, PDF',
                'https://www.demokratie-geschichte.de/wp-content/uploads/'
                    '2020/08/100K_Schmid.pdf'),
          ],
        ),
        AktenAbschnitt(
          'Was oft falsch verstanden wird',
          'Manche zitieren die Rede als Beleg dafür, dass Deutschland bis '
              'heute kein Staat sei. Schmid sprach über die Lage von 1948. Er '
              'selbst stimmte dem Grundgesetz 1949 zu und gestaltete es mit. Das '
              'Besatzungsstatut endete 1955, die letzten Rechte der vier Mächte '
              '1990.',
        ),
      ],
      verweise: [
        Verweis('Akte: Das Grundgesetz', 'akte',
            'deutschland/deutschland_grundgesetz'),
        Verweis('Akte: Zwei plus Vier', 'akte',
            'deutschland/deutschland_zwei_plus_vier'),
      ],
    ),
    ErklaertThema(
      id: 'eisenhower',
      titel: 'Eisenhower warnt vor der Rüstungsindustrie',
      kurz: '17. Januar 1961',
      gruppe: 'Amerika',
      titelbild: AktenBild(
        datei: 'erklaert/r_eisenhower.webp',
        breite: 330,
        hoehe: 414,
        text: 'Das Redeblatt des Präsidenten mit seinen eigenen Änderungen von '
            'Hand.',
        herkunft: 'US-Nationalarchiv, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Farewell_address_by_Pres'
            'ident_Dwight_D._Eisenhower%2C_01-17-1961_%285285428635%29.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anlass',
          'Drei Tage vor dem Ende seiner Amtszeit verabschiedete sich '
              'Präsident Dwight D. Eisenhower im Fernsehen. Er war im Zweiten '
              'Weltkrieg Oberbefehlshaber in Europa gewesen. Niemand konnte ihm '
              'vorwerfen, gegen das Militär zu sein.',
        ),
        AktenAbschnitt(
          'Im Original',
          '„In the councils of government, we must guard against the '
              'acquisition of unwarranted influence, whether sought or unsought, '
              'by the military-industrial complex. The potential for the '
              'disastrous rise of misplaced power exists and will persist.“',
        ),
        AktenAbschnitt(
          'Auf Deutsch',
          '„In den Gremien der Regierung müssen wir uns davor hüten, dass '
              'der militärisch-industrielle Komplex unbefugten Einfluss gewinnt, '
              'ob gewollt oder ungewollt. Die Möglichkeit, dass Macht auf '
              'verhängnisvolle Weise in falsche Hände gerät, besteht und wird '
              'weiter bestehen.“',
        ),
        AktenAbschnitt(
          'Was oft fehlt',
          'Im selben Abschnitt nannte er die Rüstung unverzichtbar. Als '
              'Schutz empfahl er „an alert and knowledgeable citizenry“, also '
              'wache und gut unterrichtete Bürger. Danach warnte er noch vor '
              'etwas Zweitem: dass die Politik zur Gefangenen einer Elite aus '
              'Wissenschaft und Technik werden könnte.',
          quellen: [
            AktenQuelle(
                'Rede und Abschrift, US-Nationalarchiv',
                'https://www.archives.gov/milestone-documents/president-dwigh'
                    't-d-eisenhowers-farewell-address'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'kennedy',
      titel: 'Kennedy vor den Zeitungsverlegern',
      kurz: '27. April 1961',
      gruppe: 'Amerika',
      titelbild: AktenBild(
        datei: 'erklaert/r_kennedy.webp',
        breite: 500,
        hoehe: 815,
        text:
            'Die zweite Seite der Rede, wie sie an die Presse verteilt wurde.',
        herkunft: 'US-Nationalarchiv, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:Press_copy_of_The_Presid'
            'ent_and_the_Press%2C_27_April_1961_-_DPLA_-_bb920279d8cd7129f5f7'
            'daab72233b92_%28page_2%29.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anlass',
          'Zehn Tage zuvor war die Landung in der Schweinebucht auf Kuba '
              'gescheitert. Zeitungen hatten vorher darüber geschrieben. '
              'Präsident Kennedy sprach vor Verlegern über Geheimhaltung und '
              'Pressefreiheit.',
        ),
        AktenAbschnitt(
          'Der berühmte Teil',
          '„The very word ‚secrecy‘ is repugnant in a free and open society; '
              'and we are as a people inherently and historically opposed to '
              'secret societies, to secret oaths and to secret proceedings.“',
        ),
        AktenAbschnitt(
          'Auf Deutsch',
          '„Schon das Wort Geheimhaltung ist einer freien und offenen '
              'Gesellschaft zuwider. Als Volk sind wir von Natur aus und aus '
              'unserer Geschichte heraus gegen geheime Gesellschaften, geheime '
              'Eide und geheime Verfahren.“',
        ),
        AktenAbschnitt(
          'Der Teil, der meist weggelassen wird',
          'Kurz darauf sagt er: „For we are opposed around the world by a '
              'monolithic and ruthless conspiracy that relies primarily on '
              'covert means for expanding its sphere of influence.“ Im Netz '
              'heißt es oft, damit habe er einen Geheimbund gemeint. Im nächsten '
              'Absatz steht, wen er meinte: „It conducts the Cold War.“ Es geht '
              'um die Sowjetunion und ihre Verbündeten. Seine eigentliche Bitte '
              'war heikel. Er forderte die Verleger auf, sich selbst zu '
              'beschränken, wenn eine Nachricht der Sicherheit schaden könnte. '
              'Zugleich versprach er, niemand in seiner Regierung dürfe seine '
              'Worte als Ausrede benutzen, um Nachrichten zu zensieren oder '
              'Fehler zu vertuschen. Die Verleger lehnten neue Regeln ab.',
          quellen: [
            AktenQuelle(
                'Die ganze Rede mit Ton, Miller Center',
                'https://millercenter.org/the-presidency/presidential-speeche'
                    's/april-27-1961-president-and-press-speech'),
          ],
        ),
      ],
      verweise: [
        Verweis('Artikel: Der Mord an John F. Kennedy', 'artikel', 'mat_016'),
      ],
      frage: 'Verändert der zweite Teil, wie du den ersten verstehst?',
    ),
    ErklaertThema(
      id: 'reagan',
      titel: 'Ronald Reagan am Brandenburger Tor',
      kurz: '12. Juni 1987',
      gruppe: 'Amerika',
      titelbild: AktenBild(
        datei: 'erklaert/r_reagan.webp',
        breite: 1216,
        hoehe: 798,
        text: 'Ronald Reagan am 12. Juni 1987 vor dem Brandenburger Tor.',
        herkunft: 'US-Nationalarchiv, gemeinfrei',
        url: 'https://commons.wikimedia.org/wiki/File:President_Ronald_Reagan_'
            'Making_His_Berlin_Wall_Speech_at_Brandenburg_Gate_West_Berlin_-_'
            'DPLA_-_e5f32e4ef48546eeda83f863a08fef32.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anlass',
          'Berlin feierte seinen 750. Geburtstag. Hinter dem Präsidenten '
              'stand die Mauer, davor schützte ihn Panzerglas. Einige seiner '
              'Berater wollten den wichtigsten Satz vorher streichen lassen.',
        ),
        AktenAbschnitt(
          'Im Original',
          '„General Secretary Gorbachev, if you seek peace, if you seek '
              'prosperity for the Soviet Union and Eastern Europe, if you seek '
              'liberalization: Come here to this gate! Mr. Gorbachev, open this '
              'gate! Mr. Gorbachev, tear down this wall!“',
        ),
        AktenAbschnitt(
          'Auf Deutsch',
          '„Generalsekretär Gorbatschow, wenn Sie Frieden suchen, wenn Sie '
              'Wohlstand für die Sowjetunion und Osteuropa suchen, wenn Sie '
              'Liberalisierung suchen: Kommen Sie hierher zu diesem Tor. Herr '
              'Gorbatschow, öffnen Sie dieses Tor. Herr Gorbatschow, reißen Sie '
              'diese Mauer nieder.“',
          quellen: [
            AktenQuelle(
                'Die ganze Rede, Reagan-Bibliothek',
                'https://www.reaganlibrary.gov/archives/speech/remarks-east-w'
                    'est-relations-brandenburg-gate-west-berlin'),
          ],
        ),
        AktenAbschnitt(
          'Was daraus wurde',
          'Damals berichteten die Zeitungen eher knapp darüber, in Berlin '
              'gab es große Proteste. Berühmt wurde der Satz erst nach dem 9. '
              'November 1989. Geöffnet haben die Grenze am Ende die Menschen in '
              'der DDR selbst.',
        ),
      ],
    ),
  ],
);
