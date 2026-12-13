// Water and small paths of discovery outside.

import '../akten/akten_modell.dart';
import '../erklaert/erklaert_modell.dart';

const wasserBereich = ErklaertBereich(
  id: 'wasser',
  titel: 'Das Geheimnis des Wassers',
  kurz: 'Kreislauf, Wirbel, Auen und was über Wasser erzählt wird',
  einleitung: 'Jeder Tropfen, den du heute trinkst, war schon Wolke, Meer und Eis. '
      'Hier erfährst du, welchen Weg Wasser nimmt, warum Flüsse Platz '
      'brauchen und was an den Geschichten über das Gedächtnis des Wassers '
      'dran ist.',
  foto: 'assets/images/tools/ursprung_natur.webp',
  hinweis: 'Wasser heilt keine Krankheiten. Bei Beschwerden frag bitte eine '
      'Ärztin oder einen Arzt.',
  verweise: [
    Verweis(
        'Wasserfall, Regen und Meer anhören',
        'werkzeug',
        'ursprung/Naturorte'),
    Verweis(
        'Draußen, jetzt',
        'werkzeug',
        'ursprung/Draußen, jetzt'),
  ],
  themen: [
    ErklaertThema(
      id: 'kreislauf',
      titel: 'Der Weg eines Tropfens',
      kurz: 'Vom Meer in die Wolke und zurück',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/wasserfall.webp',
        breite: 750,
        hoehe: 1000,
        text:
            'Der Wasserfall von Triberg im Schwarzwald.',
        herkunft: 'MargaritaGagina, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Triberg_waterfall.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Immer dasselbe Wasser',
          'Auf der Erde kommt fast kein Wasser dazu und fast keines geht '
          'verloren. Es zieht im Kreis. Die Sonne lässt es aus Meer, Seen '
          'und Blättern verdunsten. Oben wird es kalt, und der Dampf wird zu '
          'Wolken. Irgendwann fällt es als Regen oder Schnee, fließt ab oder '
          'versickert.',
          quellen: [
            AktenQuelle(
                'US-Geologiebehörde USGS: Der Wasserkreislauf',
                'https://www.usgs.gov/special-topics/water-science-school/sci'
                'ence/water-cycle'),
          ],
        ),
        AktenAbschnitt(
          'Wie wenig davon trinkbar ist',
          'Rund 97 von 100 Litern sind Salzwasser. Vom kleinen Rest steckt '
          'das meiste in Gletschern und tief im Boden. Alle Flüsse und Seen '
          'zusammen sind nur ein winziger Teil. Ein Wassermolekül bleibt '
          'ungefähr neun Tage in der Luft. Im tiefen Grundwasser können es '
          'Jahrtausende sein.',
          quellen: [
            AktenQuelle(
                'USGS: Wo ist das Wasser der Erde?',
                'https://www.usgs.gov/special-topics/water-science-school/sci'
                'ence/where-earths-water'),
          ],
        ),
        AktenAbschnitt(
          'Bäume machen Regen',
          'Eine große Buche verdunstet an einem heißen Sommertag mehrere '
          'hundert Liter. Wälder kühlen so die Luft und geben den Wolken '
          'Nachschub. Über dem Amazonas wandert das Wasser auf diese Weise '
          'als unsichtbarer Strom über einen ganzen Kontinent.',
          quellen: [
            AktenQuelle(
                'Umweltbundesamt über Wasser',
                'https://www.umweltbundesamt.de/themen/wasser'),
          ],
        ),
      ],
      frage: 'Wo in deiner Nähe kommt dein Trinkwasser her?',
    ),
    ErklaertThema(
      id: 'wirbel',
      titel: 'Wirbel',
      kurz: 'Warum sich Wasser dreht',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/klause.webp',
        breite: 1000,
        hoehe: 750,
        text:
            'Eine alte Klause bei Ruhpolding. Man staute den Bach auf und '
            'ließ das Holz mit einem Schwall ins Tal treiben.',
        herkunft: 'Nasenbär, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Klause_am_Kraxenbach.JPG',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Drehen ist leichter als rutschen',
          'Wasser fließt fast nie gerade. Am Boden und am Rand wird es '
          'gebremst, in der Mitte ist es schnell. An dieser Grenze rollt es '
          'sich ein. So entstehen Wirbel hinter jedem Stein. Sie holen Luft '
          'ins Wasser, und davon leben Fische und Larven.',
        ),
        AktenAbschnitt(
          'Der Abfluss und die Erde',
          'Oft heißt es, der Strudel in der Badewanne drehe sich auf der '
          'Nordhalbkugel anders herum als im Süden. In deiner Wanne '
          'entscheidet das die Form des Beckens und wie du den Stöpsel '
          'ziehst. Den Einfluss der Erddrehung gibt es aber wirklich. Ascher '
          'Shapiro hat ihn 1962 gemessen. Dafür brauchte er ein sehr großes '
          'rundes Becken, in dem das Wasser einen Tag lang völlig ruhig '
          'stand. Bei Wirbelstürmen ist die Wirkung riesig.',
          quellen: [
            AktenQuelle(
                'Shapiro 1962 in Nature: Bath-Tub Vortex',
                'https://doi.org/10.1038/1961080b0'),
          ],
        ),
        AktenAbschnitt(
          'Probier es aus',
          'Füll eine Flasche mit Wasser und dreh sie um. Das Wasser gluckert '
          'langsam heraus. Dann füll sie noch einmal und schwenk sie beim '
          'Umdrehen im Kreis. Jetzt entsteht in der Mitte ein Luftkanal, und '
          'die Flasche ist viel schneller leer.',
        ),
      ],
    ),
    ErklaertThema(
      id: 'auen',
      titel: 'Auen: Der Fluss braucht Platz',
      kurz: 'Wald, der nasse Füße mag, schützt vor Hochwasser',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/aue.webp',
        breite: 733,
        hoehe: 550,
        text:
            'Auwald im Nationalpark Donau-Auen.',
        herkunft: 'Wolfgang Glock, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:NPDonauAuen.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Wald, der trinkt',
          'Eine Aue ist das Land neben dem Fluss, das bei Hochwasser '
          'überschwemmt wird. Dort wachsen Weiden, Pappeln und Erlen. Steigt '
          'der Fluss, saugt sich die Aue voll wie ein Schwamm und gibt das '
          'Wasser später langsam zurück.',
        ),
        AktenAbschnitt(
          'Was verloren ging',
          'In Deutschland sind ungefähr zwei Drittel der alten '
          'Überschwemmungsflächen verschwunden, weil Deiche gebaut und '
          'Flüsse gerade gezogen wurden. Dadurch kommt das Wasser schneller '
          'und höher in den Städten an. Das steht im Auenbericht des Bundes.',
          quellen: [
            AktenQuelle(
                'Bundesamt für Naturschutz: Auenzustandsbericht',
                'https://bfn.bsz-bw.de/frontdoor/deliver/index/docId/1727/fil'
                'e/AZB_2021_bf.pdf'),
          ],
        ),
        AktenAbschnitt(
          'Wie es anders geht',
          'In München durfte die Isar zwischen 2000 und 2011 auf acht '
          'Kilometern wieder breiter werden. Die Ufer wurden flach, es gibt '
          'Kiesbänke, und im Sommer baden dort viele Menschen. Gleichzeitig '
          'ist die Stadt besser gegen Hochwasser geschützt. Auch alte '
          'Flächen aus Beton können zurück zur Natur. In Frankfurt wurde so '
          'aus einem Flugplatz an der Nidda eine Wildnis.',
          quellen: [
            AktenQuelle(
                'Stadt München: Isar-Plan',
                'https://stadt.muenchen.de/infos/isar-plan.html'),
            AktenQuelle(
                'Wikipedia über den Isar-Plan',
                'https://de.wikipedia.org/wiki/Isar-Plan'),
          ],
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/isar.webp',
              breite: 1216,
              hoehe: 912,
              text:
                  'Die Isar in München nach dem Umbau. Der Fluss darf wieder '
                  'Kies ablagern.',
              herkunft: 'Burkhard Mücke, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Renaturierung_der_'
                  'Isar_bei_M%C3%BCnchen.jpg',
            ),
            AktenBild(
              datei: 'ursprung/draussen/renaturierung.webp',
              breite: 1000,
              hoehe: 750,
              text:
                  'Früher Flugplatz, heute Wildnis: Bonames in Frankfurt am '
                  'Main.',
              herkunft: 'S. Kasten, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Alter_Flugplatz_Bo'
                  'names,_Renaturierung.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Moore gehören dazu',
          'Moore speichern Wasser und sehr viel Kohlenstoff. Werden sie '
          'entwässert, entweicht er als Treibhausgas. Macht man sie wieder '
          'nass, hört das weitgehend auf.',
          quellen: [
            AktenQuelle(
                'Greifswald Moor Centrum',
                'https://www.greifswaldmoor.de/'),
          ],
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/moor.webp',
              breite: 1216,
              hoehe: 810,
              text:
                  'Das Oppenweher Moor in Nordrhein-Westfalen.',
              herkunft: 'Fährtenleser, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Oppenweher_Moor_NR'
                  'W,_01.jpg',
            ),
          ],
        ),
      ],
      verweise: [
        Verweis(
            'Das Moor anhören',
            'werkzeug',
            'ursprung/Naturorte'),
      ],
    ),
    ErklaertThema(
      id: 'schauberger',
      titel: 'Viktor Schauberger',
      kurz: 'Ein Förster beobachtet Forellen und Flüsse',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/klause.webp',
        breite: 1000,
        hoehe: 750,
        text:
            'Eine alte Klause bei Ruhpolding. Man staute den Bach auf und '
            'ließ das Holz mit einem Schwall ins Tal treiben.',
        herkunft: 'Nasenbär, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Klause_am_Kraxenbach.JPG',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wer er war',
          'Viktor Schauberger lebte von 1885 bis 1958 in Österreich und war '
          'Förster. Er sah Forellen reglos in der starken Strömung stehen '
          'und wollte wissen, wie sie das machen. In den 1920er Jahren baute '
          'er Rinnen, in denen schwere Baumstämme mit wenig Wasser ins Tal '
          'schwammen. Die Rinnen schlängelten sich, und er ließ kühleres '
          'Wasser nachlaufen.',
          quellen: [
            AktenQuelle(
                'Wikipedia über Viktor Schauberger',
                'https://de.wikipedia.org/wiki/Viktor_Schauberger'),
          ],
        ),
        AktenAbschnitt(
          'Was er über Flüsse sagte',
          'Schauberger war gegen das Geradeziehen der Flüsse. Ein Fluss soll '
          'sich winden dürfen und im Schatten von Bäumen fließen, damit er '
          'kühl bleibt. Wer ihn in eine Rinne zwingt, mache ihn krank, '
          'meinte er, und das nächste Hochwasser schlimmer.',
        ),
        AktenAbschnitt(
          'Was die Fachwelt heute dazu sagt',
          'In diesem Punkt gibt ihm die heutige Gewässerkunde recht. Flüsse '
          'werden wieder in Bögen gelegt, und am Ufer pflanzt man Bäume, '
          'weil kühles Wasser mehr Sauerstoff hält. Anders ist es bei seinen '
          'Maschinen. Er sprach von einem Motor, der aus Wirbeln mehr Kraft '
          'holt, als man hineinsteckt. So ein Gerät hat nie jemand '
          'unabhängig laufen sehen, und es würde dem Energiesatz '
          'widersprechen.',
          quellen: [
            AktenQuelle(
                'Umweltbundesamt: Renaturierung von Fließgewässern',
                'https://www.umweltbundesamt.de/themen/wasser/fluesse/gewaess'
                'errenaturierung-start'),
          ],
        ),
        AktenAbschnitt(
          'Zum Ansehen',
          'Im Archiv liegt ein langer Film über sein Leben. Er ist sehr von '
          'ihm begeistert. Achte beim Schauen darauf, was gezeigt und was '
          'nur erzählt wird.',
          quellen: [
            AktenQuelle(
                'Video: Viktor Schauberger, Natur kapieren und kopieren',
                'https://t.me/ArchivWeltenBibliothek/126'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'emoto',
      titel: 'Hat Wasser ein Gedächtnis?',
      kurz: 'Masaru Emoto, seine Kristalle und was beim Nachprüfen herauskam',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/reisversuch.webp',
        breite: 960,
        hoehe: 431,
        text:
            'Ein Reisversuch nach Emoto, gemacht von einer Privatperson.',
        herkunft: 'Gohnarch, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:ReisWasserVersuch.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Die Idee',
          'Der Japaner Masaru Emoto beschriftete Wassergläser mit Worten wie '
          'Liebe oder Hass, fror Tropfen ein und fotografierte die '
          'Kristalle. Zu freundlichen Worten zeigte er schöne Sterne, zu '
          'bösen Worten unförmige Klumpen. Sein Buch machte ihn in der '
          'ganzen Welt bekannt.',
          quellen: [
            AktenQuelle(
                'Wikipedia über Masaru Emoto',
                'https://de.wikipedia.org/wiki/Masaru_Emoto'),
          ],
        ),
        AktenAbschnitt(
          'Was Schneeforscher wissen',
          'Wie ein Eiskristall aussieht, hängt vor allem von der Temperatur '
          'und der Feuchte ab. Das hat Ukichiro Nakaya schon in den 1930er '
          'Jahren im Labor gezeigt. Aus demselben Wasser wachsen deshalb am '
          'selben Tag schöne und unschöne Kristalle. Emotos Mitarbeiter '
          'kannten die Worte und suchten die Bilder selbst aus.',
          quellen: [
            AktenQuelle(
                'Kenneth Libbrecht, Caltech: Schneekristalle',
                'https://www.snowcrystals.com/'),
          ],
        ),
        AktenAbschnitt(
          'Die Nachprüfung',
          'Emoto hat an zwei strengeren Versuchen mitgemacht. Die Leute, die '
          'fotografierten und bewerteten, wussten dabei nicht, welches '
          'Wasser welches war. Der erste Versuch von 2006 fand einen '
          'Unterschied. Beim zweiten von 2008 schnitt das Wasser mit guten '
          'Gedanken besser ab als eine Vergleichsgruppe, aber nicht besser '
          'als die andere. Unabhängige Labore haben die Wirkung bisher nicht '
          'bestätigt.',
          quellen: [
            AktenQuelle(
                'Radin und andere 2006',
                'https://doi.org/10.1016/j.explore.2006.06.004'),
            AktenQuelle(
                'Dean Radin zum zweiten Versuch von 2008',
                'https://www.researchgate.net/publication/255669110_Effects_o'
                'f_Distant_Intention_on_Water_Crystal_Formation_A_Triple-Blin'
                'd_Replication'),
          ],
        ),
        AktenAbschnitt(
          'Der Reisversuch',
          'Viele haben zu Hause zwei Gläser mit Reis aufgestellt, eines '
          'gelobt und eines beschimpft. Mal schimmelt das eine zuerst, mal '
          'das andere. Schimmelsporen verteilen sich zufällig. Willst du es '
          'genau wissen, nimm zehn Gläser je Seite und lass jemanden '
          'bewerten, der nicht weiß, welche gelobt wurden.',
        ),
        AktenAbschnitt(
          'Was bleibt',
          'Im flüssigen Wasser halten sich die Moleküle nur für den '
          'billionsten Teil einer Sekunde aneinander fest. Eine Erinnerung '
          'im Wasser hat bisher niemand nachweisen können. Dankbar mit dem '
          'Wasser umzugehen, ist trotzdem eine gute Gewohnheit.',
          quellen: [
            AktenQuelle(
                'Cowan und andere 2005 in Nature: Wasser vergisst schnell',
                'https://doi.org/10.1038/nature03383'),
          ],
        ),
      ],
      frage: 'Wie würdest du prüfen, ob Worte auf Wasser wirken?',
    ),
  ],
);

const entdeckerBereich = ErklaertBereich(
  id: 'entdecker',
  titel: 'Entdecker-Wege',
  kurz: 'Bienen, Wildpflanzen, Bäche, Tiersprache und Aufgaben für draußen',
  einleitung: 'Such dir einen Weg aus und geh damit nach draußen. Bei jedem Thema '
      'steht, was du selbst beobachten kannst.',
  foto: 'assets/images/tools/ursprung_arten.webp',
  verweise: [
    Verweis(
        'Artenvielfalt',
        'werkzeug',
        'ursprung/Artenvielfalt'),
    Verweis(
        'Draußen, jetzt',
        'werkzeug',
        'ursprung/Draußen, jetzt'),
  ],
  themen: [
    ErklaertThema(
      id: 'bienen',
      titel: 'Bienen',
      kurz: 'Sie tanzen den Weg und wohnen oft allein im Sand',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/mauerbiene.webp',
        breite: 960,
        hoehe: 677,
        text:
            'Zwei Rostrote Mauerbienen bei der Paarung.',
        herkunft: 'André Karwath, CC BY-SA 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Osmia_rufa_couple_(aka).'
            'jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Nicht nur Honig',
          'In Deutschland leben gut 550 Arten von Wildbienen. Die meisten '
          'haben kein Volk und keine Königin. Eine Mutter baut allein ihre '
          'Brutzellen. Etwa drei Viertel aller Arten nisten im Boden, oft im '
          'Sand. Viele fliegen nur zu wenigen Pflanzen. Fehlt die Pflanze, '
          'fehlt die Biene.',
          quellen: [
            AktenQuelle(
                'Bundesamt für Naturschutz: Insekten',
                'https://www.bfn.de/insekten'),
          ],
        ),
        AktenAbschnitt(
          'Der Tanz der Honigbiene',
          'Karl von Frisch fand heraus, wie eine Honigbiene den anderen '
          'zeigt, wo es Futter gibt. Im dunklen Stock läuft sie eine Strecke '
          'und wackelt dabei mit dem Hinterleib. Die Richtung auf der Wabe '
          'gibt den Winkel zur Sonne an, die Dauer die Entfernung. 1973 '
          'bekam er dafür den Nobelpreis. Sein Buch „Aus dem Leben der '
          'Bienen“ gibt es in vielen Büchereien.',
          quellen: [
            AktenQuelle(
                'Nobelpreis 1973 für Karl von Frisch',
                'https://www.nobelprize.org/prizes/medicine/1973/summary/'),
          ],
        ),
        AktenAbschnitt(
          'So hilfst du',
          'Lass eine sonnige Ecke Erde oder Sand offen liegen. Stell keine '
          'Bretter mit ausgefransten Löchern auf, daran verletzen sie sich '
          'die Flügel. Saubere Bohrungen in hartem Laubholz sind gut. Pflanz '
          'heimische Blumen wie Glockenblume, Natternkopf und Weide. '
          'Mauerbienen sind friedlich, du kannst ihnen aus der Nähe zusehen.',
          quellen: [
            AktenQuelle(
                'Wildbienen.info: Nisthilfen',
                'https://www.wildbienen.info/artenschutz/nisthilfen_01.php'),
          ],
        ),
      ],
      frage: 'Findest du auf einem Weg drei verschiedene Arten von Bienen?',
    ),
    ErklaertThema(
      id: 'wildpflanzen',
      titel: 'Essbare Wildpflanzen und ihre giftigen Doppelgänger',
      kurz: 'Zu fast jeder guten Pflanze gibt es eine, die ihr ähnlich sieht',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/baerlauch.webp',
        breite: 700,
        hoehe: 736,
        text:
            'Blühender Bärlauch.',
        herkunft: 'Lisa Carter, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ramsons_700.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Zuerst das Wichtigste',
          'Nimm nur, was du sicher kennst. Beim kleinsten Zweifel bleibt es '
          'stehen. Bei Verdacht auf eine Vergiftung ruf den Giftnotruf oder '
          'die 112 an und nimm die Pflanze mit. Sammle nie am Straßenrand, '
          'auf frisch gedüngten Wiesen und in Schutzgebieten. Nimm nur so '
          'viel, wie du mit einer Hand halten kannst.',
          quellen: [
            AktenQuelle(
                'Bundesinstitut für Risikobewertung: Vergiftungen mit '
                'Pflanzen',
                'https://www.bfr.bund.de/'),
          ],
        ),
        AktenAbschnitt(
          'Bärlauch',
          'Er riecht nach Knoblauch, und jedes Blatt sitzt an einem eigenen '
          'dünnen Stiel. Maiglöckchen haben meist zwei Blätter an einem '
          'Stängel und riechen nicht. Noch gefährlicher ist die '
          'Herbstzeitlose. Ihre Blätter kommen im Frühling ohne Stiel direkt '
          'aus dem Boden. An ihrem Gift sterben immer wieder Menschen. Der '
          'Geruch hilft nur beim ersten Blatt, danach riechen auch deine '
          'Finger nach Knoblauch. Prüf deshalb jedes Blatt einzeln.',
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/maigloeckchen.webp',
              breite: 1216,
              hoehe: 878,
              text:
                  'Maiglöckchen. Alles an der Pflanze ist giftig.',
              herkunft: 'w:fr:Utilisateur:FoeNyx, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Convallaria_majali'
                  's_zoom.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Wilde Möhre',
          'Ihr Stängel ist rau behaart, und die Wurzel riecht nach Möhre. '
          'Der Gefleckte Schierling hat einen kahlen Stängel mit roten '
          'Flecken und riecht nach Mäusen. Sein Gift lähmt die Atmung. Wer '
          'unsicher ist, lässt alle weißen Doldenblüten stehen.',
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/wildemoehre.webp',
              breite: 960,
              hoehe: 645,
              text:
                  'Wilde Möhre. Oft sitzt in der Mitte der Blüte ein dunkler '
                  'Punkt.',
              herkunft: 'Christian Fischer, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Daucus_carotaA.jpg',
            ),
            AktenBild(
              datei: 'ursprung/draussen/schierling.webp',
              breite: 908,
              hoehe: 1216,
              text:
                  'Gefleckter Schierling, Tafel aus dem Jahr 1887. Der '
                  'Stängel hat rote Flecken.',
              herkunft: 'gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:K%C3%B6hler_Conium'
                  '_maculatum.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Giersch',
          'Der Stängel ist dreikantig, das Blatt besteht aus dreimal drei '
          'Teilen und schmeckt nach Petersilie und Möhre. Die '
          'Hundspetersilie ist sehr giftig. Ihr Stängel ist rund, und unter '
          'jeder kleinen Dolde hängen lange schmale Blättchen.',
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/giersch.webp',
              breite: 750,
              hoehe: 1000,
              text:
                  'Giersch. Der Stängel ist dreikantig.',
              herkunft: 'Avjoska, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Naat.IMG_4264.JPG',
            ),
            AktenBild(
              datei: 'ursprung/draussen/hundspetersilie.webp',
              breite: 750,
              hoehe: 1000,
              text:
                  'Hundspetersilie, sehr giftig. Unter den kleinen Dolden '
                  'hängen lange schmale Blättchen.',
              herkunft: 'H. Zell, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aethusa_cynapium_0'
                  '01.JPG',
            ),
          ],
        ),
        AktenAbschnitt(
          'Holunder',
          'Der Schwarze Holunder ist ein Strauch mit verholzten Zweigen, '
          'seine reifen Beeren hängen nach unten. Der Attich stirbt jeden '
          'Winter ab, steht aufrecht wie eine Staude, und seine Beeren '
          'zeigen nach oben. Er ist giftig. Auch die Beeren des Schwarzen '
          'Holunders darfst du nur gekocht essen.',
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/holunder.webp',
              breite: 1000,
              hoehe: 750,
              text:
                  'Schwarzer Holunder in Blüte. Seine reifen Beeren hängen '
                  'später nach unten.',
              herkunft: 'Willow, CC BY 2.5, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Sambucus_nigra_004'
                  '.jpg',
            ),
            AktenBild(
              datei: 'ursprung/draussen/attich.webp',
              breite: 750,
              hoehe: 1000,
              text:
                  'Zwergholunder, auch Attich genannt. Er ist giftig.',
              herkunft: 'Willow, CC BY 2.5, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Sambucus_ebulus_00'
                  '2.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Heidelbeere',
          'Sie wächst an kniehohen Sträuchern mit kleinen Blättern, die '
          'Beere hat oben einen flachen runden Rand. Die Tollkirsche wird '
          'mannshoch. Ihre Beere glänzt wie schwarzer Lack und sitzt einzeln '
          'in einem grünen Stern. Für Kinder können schon wenige Beeren '
          'tödlich sein.',
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/heidelbeere.webp',
              breite: 599,
              hoehe: 450,
              text:
                  'Heidelbeeren.',
              herkunft: 'Marek Silarski, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Bieszczady_Flora.j'
                  'pg',
            ),
            AktenBild(
              datei: 'ursprung/draussen/tollkirsche.webp',
              breite: 776,
              hoehe: 1216,
              text:
                  'Schwarze Tollkirsche, Tafel von 1885. Schon wenige Beeren '
                  'können tödlich sein.',
              herkunft: 'Otto Wilhelm Thomé, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Illustration_Atrop'
                  'a_bella-donna0_clean.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Brennnessel',
          'Hier gibt es keinen gefährlichen Doppelgänger. Nimm die jungen '
          'Spitzen mit Handschuhen. Nach dem Kochen brennen sie nicht mehr '
          'und schmecken wie Spinat.',
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/brennnessel.webp',
              breite: 942,
              hoehe: 1216,
              text:
                  'Große Brennnessel.',
              herkunft: 'CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Brennnessel.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Eicheln',
          'In Notzeiten haben Menschen aus Eicheln Mehl und Kaffee gemacht. '
          'Roh sind sie ungesund, denn sie enthalten viele Gerbstoffe, die '
          'Magen und Nieren schaden. Man schält sie, zerkleinert sie und '
          'legt sie tagelang in Wasser, das man so oft wechselt, bis es klar '
          'bleibt und nichts mehr bitter schmeckt. Für Pferde und Hunde sind '
          'Eicheln gefährlich.',
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/eiche.webp',
              breite: 758,
              hoehe: 1216,
              text:
                  'Stieleiche mit Eicheln, Tafel von 1885.',
              herkunft: 'Otto Wilhelm Thomé, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Illustration_Querc'
                  'us_robur0.jpg',
            ),
          ],
        ),
      ],
      frage: 'Welche Pflanze aus dieser Liste wächst bei dir um die Ecke?',
    ),
    ErklaertThema(
      id: 'suesswasser',
      titel: 'Leben im Bach und im Teich',
      kurz: 'Muscheln, die älter werden als wir, und Larven mit Fangarm',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/libelle.webp',
        breite: 1216,
        hoehe: 915,
        text:
            'Eine Prachtlibelle am Bach.',
        herkunft: 'Luc Viatour, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Calopteryx_Luc_Viatour.J'
            'PG',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Die Flussperlmuschel',
          'Sie lebt in sehr sauberen Bächen und kann über hundert Jahre alt '
          'werden. Ihre winzigen Larven heften sich fast ein Jahr lang an '
          'die Kiemen einer Bachforelle, ohne ihr zu schaden. Dann fallen '
          'sie ab und graben sich in den Kies. Ist der Bach verschlammt oder '
          'fehlt die Forelle, gibt es keine jungen Muscheln mehr. Heute ist '
          'sie fast überall vom Aussterben bedroht.',
          quellen: [
            AktenQuelle(
                'Bundesamt für Naturschutz: Flussperlmuschel',
                'https://www.bfn.de/artenportraits/margaritifera-margaritifer'
                'a'),
          ],
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/perlmuschel.webp',
              breite: 1000,
              hoehe: 628,
              text:
                  'Flussperlmuscheln auf einem alten Stich. Sie können über '
                  'hundert Jahre alt werden.',
              herkunft: 'gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Margaritifera_marg'
                  'aritifera.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Libellen',
          'Als Larve lebt eine Libelle oft mehrere Jahre im Wasser. Sie hat '
          'einen Fangarm unter dem Kopf, der blitzschnell nach vorn '
          'schnellt. Eines Morgens klettert sie an einem Halm hoch, die Haut '
          'platzt auf, und heraus kommt ein Tier mit Flügeln. Die leeren '
          'Hüllen kannst du im Sommer am Ufer finden.',
        ),
        AktenAbschnitt(
          'Der Biber',
          'Er baut Dämme, damit der Eingang zu seiner Burg immer unter '
          'Wasser liegt. Nebenbei schafft er Teiche für Frösche, Fische und '
          'Vögel. Im 19. Jahrhundert war er in Deutschland fast ausgerottet. '
          'Heute gibt es wieder Zehntausende.',
          quellen: [
            AktenQuelle(
                'Bundesamt für Naturschutz: Biber',
                'https://www.bfn.de/artenportraits/castor-fiber'),
          ],
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/biber.webp',
              breite: 711,
              hoehe: 554,
              text:
                  'Ein Biber.',
              herkunft: 'Per Harald Olsen, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Beaver_pho34.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Eisvogel und Frosch',
          'Der Eisvogel stürzt sich kopfüber ins Wasser und fängt kleine '
          'Fische. Er brütet in Röhren, die er in steile Ufer gräbt. '
          'Grasfrösche wandern im ersten warmen Regen des Jahres zu ihrem '
          'Teich zurück. Dabei werden viele überfahren. In manchen Orten '
          'tragen Helfer sie mit Eimern über die Straße.',
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/eisvogel.webp',
              breite: 1216,
              hoehe: 810,
              text:
                  'Ein Eisvogel steht in der Luft und sucht nach Fischen.',
              herkunft: 'Joefrei, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Ein_Eisvogel_im_Sc'
                  'hwebflug.jpg',
            ),
            AktenBild(
              datei: 'ursprung/draussen/frosch.webp',
              breite: 1216,
              hoehe: 900,
              text:
                  'Ein Grasfrosch.',
              herkunft: 'Richard Bartz, CC BY-SA 2.5, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:European_Common_Fr'
                  'og_Rana_temporaria_(cropped).jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Selbst forschen',
          'Heb an einem flachen Bach einen Stein hoch und schau auf die '
          'Unterseite. Siehst du kleine Köcher aus Steinchen oder flache '
          'Larven mit drei Schwanzfäden, ist das Wasser meist sauber. Leg '
          'den Stein genau so zurück.',
        ),
      ],
    ),
    ErklaertThema(
      id: 'tiersprache',
      titel: 'Die Sprache der Tiere',
      kurz: 'Was Meisen, Wale und Elefanten einander sagen',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/kohlmeise.webp',
        breite: 1216,
        hoehe: 810,
        text:
            'Eine Kohlmeise.',
        herkunft: 'Luc Viatour, CC BY-SA 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Parus_major_Luc_Viatour.'
            'jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Meisen setzen Rufe zusammen',
          'Japanische Meisen haben einen Ruf für „Achtung“ und einen für '
          '„Kommt her“. Rufen sie erst Achtung und dann Kommt her, schauen '
          'sich die anderen um und kommen näher. Spielt man beides in der '
          'falschen Reihenfolge ab, passiert fast nichts. Die Reihenfolge '
          'trägt also Bedeutung.',
          quellen: [
            AktenQuelle(
                'Suzuki und andere 2016 in Nature Communications',
                'https://doi.org/10.1038/ncomms10986'),
          ],
        ),
        AktenAbschnitt(
          'Die Lieder der Buckelwale',
          'Die Männchen singen lange Lieder mit Strophen, und alle in einer '
          'Gegend singen dasselbe. Jahr für Jahr ändert es sich ein wenig. '
          'Manchmal übernehmen sie ein ganz neues Lied von Nachbarn. Roger '
          'Payne und Scott McVay haben das 1971 beschrieben. Die Aufnahmen '
          'halfen, den Walfang zu beenden.',
          quellen: [
            AktenQuelle(
                'Payne und McVay 1971 in Science',
                'https://doi.org/10.1126/science.173.3997.585'),
          ],
          bilder: [
            AktenBild(
              datei: 'ursprung/draussen/buckelwal.webp',
              breite: 1216,
              hoehe: 722,
              text:
                  'Ein Buckelwal mit seinem Jungen.',
              herkunft: 'Charles J. Sharp, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Humpback_whale_(Me'
                  'gaptera_novaeangliae)_with_calf_Moorea_2.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Haben Elefanten Namen?',
          'Forscher in Kenia haben Rufe von Elefanten mit einem Rechner '
          'verglichen. Er konnte oft erkennen, wer gemeint war. Spielte man '
          'einem Elefanten den Ruf vor, der ihm galt, kam er schneller näher '
          'als bei einem fremden. Das spricht dafür, dass sie einander mit '
          'einer Art Namen rufen.',
          quellen: [
            AktenQuelle(
                'Pardo und andere 2024 in Nature Ecology and Evolution',
                'https://doi.org/10.1038/s41559-024-02420-w'),
          ],
        ),
        AktenAbschnitt(
          'Der kluge Hans',
          'Um 1904 bestaunte Berlin ein Pferd, das rechnen konnte. Es '
          'klopfte die Antwort mit dem Huf. Der Psychologe Oskar Pfungst '
          'fand die Lösung: Hans sah den Menschen an, dass sie sich bei der '
          'richtigen Zahl ein wenig entspannten. Rechnen konnte er nicht, '
          'aber er las Menschen besser, als sie selbst es merkten. Seitdem '
          'achten Forscher darauf, Tieren nicht ungewollt zu helfen.',
          quellen: [
            AktenQuelle(
                'Wikipedia über den Klugen Hans',
                'https://de.wikipedia.org/wiki/Kluger_Hans'),
          ],
        ),
        AktenAbschnitt(
          'Und die Telepathie?',
          'Manche Menschen berichten, dass sie ihr Tier verstehen, ohne dass '
          'es einen Laut gibt. Oft steckt dahinter, dass sie auf feine '
          'Zeichen achten: Ohren, Atem, Haltung. Ob es darüber hinaus etwas '
          'gibt, hat bisher kein Versuch zeigen können. Genau hinzusehen '
          'lohnt sich in jedem Fall.',
        ),
      ],
      frage: 'Welchen Ruf eines Tieres erkennst du mit geschlossenen Augen?',
    ),
    ErklaertThema(
      id: 'essbare_stadt',
      titel: 'Andernach, die essbare Stadt',
      kurz: 'Ein Ort am Rhein pflanzt Gemüse für alle',
      abschnitte: [
        AktenAbschnitt(
          'Pflücken erlaubt',
          '2010 säte die Stadt Andernach an der Mauer im Schlossgarten '
          'Tomaten statt Blumen, und zwar 101 verschiedene Sorten. Jeder '
          'durfte ernten. Im Jahr darauf kamen Bohnen dazu, später Zwiebeln, '
          'Kohl, Erdbeeren und Kräuter. Die Beete pflegen Gärtner zusammen '
          'mit Menschen, die lange ohne Arbeit waren.',
          quellen: [
            AktenQuelle(
                'Bundesamt für Naturschutz: Die essbare Stadt Andernach',
                'https://www.bfn.de/praxisbeispiele/die-essbare-stadt-anderna'
                'ch-biodiversitaet-und-landwirtschaft-im-urbanen-raum'),
          ],
        ),
        AktenAbschnitt(
          'Was daraus wurde',
          'Viele hatten befürchtet, dass alles zertrampelt wird. Das ist '
          'kaum passiert. Wer mit den anderen teilt, passt auch darauf auf. '
          'Inzwischen haben viele Orte die Idee übernommen.',
        ),
        AktenAbschnitt(
          'Nachmachen',
          'Frag in deiner Gemeinde nach einer Patenschaft für ein Beet oder '
          'eine Baumscheibe. Fang klein an, mit Kräutern und Erdbeeren. '
          'Schreib ein Schild dazu, dass jeder pflücken darf.',
        ),
      ],
    ),
    ErklaertThema(
      id: 'aufgaben',
      titel: 'Aufgaben für draußen',
      kurz: 'Acht kleine Aufträge, für die du nichts brauchst',
      titelbild: AktenBild(
        datei: 'ursprung/draussen/renaturierung.webp',
        breite: 1000,
        hoehe: 750,
        text:
            'Früher Flugplatz, heute Wildnis: Bonames in Frankfurt am Main.',
        herkunft: 'S. Kasten, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Alter_Flugplatz_Bonames,'
            '_Renaturierung.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'So geht es',
          'Nimm dir eine Aufgabe vor und lass das Handy danach in der '
          'Tasche. Du musst nichts aufschreiben. Wenn du magst, erzähl im '
          'Chat der Welt Ursprung davon.',
        ),
      ],
      stationenTitel: 'Deine Aufgaben',
      stationen: [
        AktenStation(
            'Der Sitzplatz',
            'Such dir einen Platz und setz dich zwanzig Minuten still hin. '
            'Nach etwa zehn Minuten haben die Vögel dich vergessen.'),
        AktenStation(
            'Fünf Geräusche',
            'Schließ die Augen und zähl, was du hörst. Was davon macht kein '
            'Mensch?'),
        AktenStation(
            'Ein Baum im Jahr',
            'Wähl einen Baum aus und besuch ihn jeden Monat. Merk dir, wann '
            'die erste Knospe aufgeht und wann das letzte Blatt fällt.'),
        AktenStation(
            'Spuren lesen',
            'Such nach Regen im Schlamm nach Abdrücken. Wie viele Zehen '
            'siehst du? Gibt es Krallen? Wohin ging das Tier?'),
        AktenStation(
            'Barfuß',
            'Geh zehn Schritte über Gras, Erde und Stein. Nimm eine Stelle '
            'ohne Scherben und schau danach nach Zecken.'),
        AktenStation(
            'Der Morgen',
            'Steh im Mai einmal vor der Sonne auf. Das Rotkehlchen singt '
            'zuerst, später kommen Amsel, Meise und Buchfink dazu.'),
        AktenStation(
            'Das Wasser finden',
            'Folg einem Bach flussaufwärts, so weit du kannst und darfst. Wo '
            'kommt er aus der Erde?'),
        AktenStation(
            'Die Nacht',
            'Geh bei klarem Himmel dorthin, wo keine Lampe steht. Deine '
            'Augen brauchen zwanzig Minuten, bis sie alles sehen.'),
      ],
      verweise: [
        Verweis(
            'Was heute Nacht am Himmel steht',
            'werkzeug',
            'ursprung/Sternenhimmel heute'),
        Verweis(
            'Draußen zur Ruhe kommen',
            'werkzeug',
            'ursprung/Naturorte'),
      ],
    ),
  ],
);
