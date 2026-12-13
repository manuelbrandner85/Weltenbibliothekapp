// Große Ideen, kleine Versuche.

import '../akten/akten_modell.dart';
import 'erklaert_modell.dart';

const wissenschaftBereich = ErklaertBereich(
  id: 'wissenschaft',
  titel: 'Wissenschaft zum Staunen',
  kurz: 'Große Ideen, kleine Versuche',
  einleitung:
      'Manches klingt wie ein Märchen und lässt sich trotzdem messen. Hier '
      'findest du große Ideen in einfachen Worten. Bei einigen kannst du '
      'gleich auf dem Handy etwas ausprobieren.',
  foto: 'assets/images/tools/ursprung_quanten.webp',
  verweise: [
    Verweis('Teslas Erfindungen und Pläne', 'akte', 'tesla'),
  ],
  themen: [
    ErklaertThema(
      id: 'relativitaet',
      titel: 'Warum bewegte Uhren langsamer gehen',
      kurz:
          'Einsteins Zeit zum Nachrechnen',
      gruppe: 'Zeit und Zufall',
      titelbild: AktenBild(
        datei: 'erklaert/s_finsternis.webp',
        breite: 1216,
        hoehe: 725,
        text:
            'Die Sonnenfinsternis vom 29. Mai 1919. Die Fotoplatte half, '
            'Einsteins Theorie zu prüfen.',
        herkunft: 'ESO, Landessternwarte Heidelberg, CC BY 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Highest_resolution_image'
            '_of_the_1919_solar_eclipse.tif',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Zwei Uhren, zwei Zeiten',
          'Licht ist für jeden gleich schnell, egal wie schnell du selbst '
          'bist. Albert Einstein nahm das 1905 ernst und folgerte: Dann muss '
          'sich die Zeit ändern. Eine Uhr, die an dir vorbeifliegt, geht aus '
          'deiner Sicht langsamer.',
          quellen: [
            AktenQuelle(
                'Einsteins Arbeit von 1905, Annalen der Physik',
                'https://de.wikibooks.org/wiki/A._Einstein:_Kommentare_und_Er'
                'l%C3%A4uterungen:_Zur_Elektrodynamik_bewegter_K%C3%B6rper'),
          ],
        ),
        AktenAbschnitt(
          'Das ist gemessen',
          '1971 flogen zwei Forscher mit Atomuhren um die Welt. Zurück am '
          'Boden zeigten die Uhren winzige Unterschiede, so groß wie '
          'berechnet. Auch dein Handy rechnet damit. Ohne diese Korrektur '
          'läge die Ortung über Satelliten nach einem Tag um Kilometer '
          'daneben.',
          quellen: [
            AktenQuelle(
                'Das Experiment mit den fliegenden Uhren',
                'https://de.wikipedia.org/wiki/Hafele-Keating-Experiment'),
          ],
        ),
        AktenAbschnitt(
          'Auch Schwerkraft bremst die Zeit',
          'Näher an der Erde vergeht die Zeit etwas langsamer als oben. '
          'Masse krümmt außerdem den Weg des Lichts. Das sah man 1919 bei '
          'einer Sonnenfinsternis: Sterne neben der Sonne schienen '
          'verrutscht. Einstein wurde über Nacht weltberühmt.',
          quellen: [
            AktenQuelle(
                'Das Foto der Sonnenfinsternis von 1919, ESO',
                'https://www.eso.org/public/images/potw1926a/'),
          ],
        ),
      ],
      mitmachen: Mitmachen.zeit,
      verweise: [
        Verweis(
            'Einstein und Planck in eigenen Worten',
            'lehre',
            'einstein_planck'),
      ],
      frage:
          'Wohin würdest du reisen, wenn unterwegs nur ein Jahr verginge und '
          'zu Hause hundert?',
    ),
    ErklaertThema(
      id: 'zeit',
      titel: 'Was ist Zeit?',
      kurz:
          'Von der Sonnenuhr zur Atomuhr',
      gruppe: 'Zeit und Zufall',
      titelbild: AktenBild(
        datei: 'erklaert/s_praguhr.webp',
        breite: 330,
        hoehe: 248,
        text:
            'Die astronomische Uhr in Prag geht seit 1410.',
        herkunft: 'Andrew Shiva, CC BY-SA 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Czech-2013-Prague-Astron'
            'omical_clock_face.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wie wir sie messen',
          'Früher teilte die Sonne den Tag. Ab dem 14. Jahrhundert schlugen '
          'Räderuhren in den Städten. Seit 1967 ist die Sekunde über Atome '
          'festgelegt: Sie dauert 9.192.631.770 Schwingungen einer '
          'Strahlung, die Cäsium aussendet.',
          quellen: [
            AktenQuelle(
                'Internationales Büro für Maß und Gewicht: Die Sekunde',
                'https://www.bipm.org/en/si-base-units/second'),
          ],
        ),
        AktenAbschnitt(
          'Warum sie nur vorwärts geht',
          'Die meisten Gesetze der Physik kennen kein Vorher und Nachher. '
          'Trotzdem springt eine zerbrochene Tasse nie zurück auf den Tisch. '
          'Physiker erklären das mit Unordnung: Es gibt viel mehr '
          'Möglichkeiten für Scherben als für eine ganze Tasse. Deshalb '
          'wächst die Unordnung von allein. Warum das Weltall so geordnet '
          'angefangen hat, weiß niemand.',
          quellen: [
            AktenQuelle(
                'Stanford-Lexikon der Philosophie: Der Zeitpfeil',
                'https://plato.stanford.edu/entries/time-thermo/'),
          ],
        ),
        AktenAbschnitt(
          'Wie wir sie erleben',
          'Eine Stunde beim Zahnarzt ist lang, eine mit Freunden kurz. In '
          'der Erinnerung kehrt sich das oft um: Volle Tage wirken im '
          'Rückblick länger als leere.',
        ),
      ],
      frage:
          'Wann ist für dich zuletzt eine Stunde stehen geblieben?',
    ),
    ErklaertThema(
      id: 'chaos',
      titel: 'Chaos: Wenn ein Hauch alles ändert',
      kurz:
          'Das Doppelpendel zum Anstoßen',
      gruppe: 'Zeit und Zufall',
      titelbild: AktenBild(
        datei: 'erklaert/s_pendel.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Ein Licht am Ende eines Doppelpendels. Die Bahn wiederholt sich '
            'nie.',
        herkunft: 'Cristian V., CC BY-SA 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Chaos_Theory_%26_Double_'
            'Pendulum_-_4.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Rundungsfehler mit Folgen',
          'Der Wetterforscher Edward Lorenz ließ 1961 einen Computer '
          'rechnen. Beim zweiten Mal tippte er eine Zahl mit drei statt '
          'sechs Stellen hinter dem Komma ein. Erst sahen beide Kurven '
          'gleich aus, dann hatten sie nichts mehr gemeinsam.',
          quellen: [
            AktenQuelle(
                'Die Arbeit von Lorenz aus dem Jahr 1963',
                'https://journals.ametsoc.org/view/journals/atsc/20/2/1520-04'
                '69_1963_020_0130_dnf_2_0_co_2.xml'),
          ],
        ),
        AktenAbschnitt(
          'Chaos ist kein Zufall',
          'In einem chaotischen System folgt alles festen Regeln. Nur kennt '
          'niemand den Anfang genau genug. Deshalb wird das Wetter auch mit '
          'den größten Rechnern nach ungefähr zwei Wochen unberechenbar. '
          'Planeten, Herzschlag und Straßenverkehr zeigen ähnliche Züge.',
        ),
        AktenAbschnitt(
          'Der Flügelschlag',
          'Lorenz fragte 1972 in einem Vortrag, ob der Flügelschlag eines '
          'Schmetterlings in Brasilien einen Wirbelsturm in Texas auslösen '
          'kann. Seine Antwort war vorsichtig: Man könne es nie wissen, und '
          'genau das sei der Punkt.',
        ),
      ],
      mitmachen: Mitmachen.pendel,
    ),
    ErklaertThema(
      id: 'quanten',
      titel: 'Was ein Quantencomputer kann',
      kurz:
          'Und was nicht',
      gruppe: 'Technik',
      titelbild: AktenBild(
        datei: 'erklaert/s_quanten.webp',
        breite: 916,
        hoehe: 1216,
        text:
            'Das Innere eines Quantencomputers von IBM. Unten sitzt der '
            'Chip, kälter als das Weltall.',
        herkunft: 'OJB Quantum, CC BY 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:IBM_Quantum_System_One.j'
            'pg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Weder Null noch Eins',
          'Ein gewöhnlicher Rechner arbeitet mit Nullen und Einsen. Ein '
          'Quantenbit kann eine Mischung aus beidem sein, bis man es '
          'abfragt. Mehrere davon lassen sich so verbinden, dass viele Wege '
          'gleichzeitig eine Rolle spielen. Die Kunst ist, dass sich falsche '
          'Wege gegenseitig auslöschen.',
          quellen: [
            AktenQuelle(
                'Welt der Physik: Quantentechnik',
                'https://www.weltderphysik.de/gebiet/technik/quantenmechanik-'
                'quantentechnik'),
          ],
        ),
        AktenAbschnitt(
          'Wofür man ihn braucht',
          'Für E-Mails und Filme ist er nutzlos. Er könnte aber Moleküle '
          'nachbilden, die für Medikamente und Batterien wichtig sind. Ein '
          'großes Gerät könnte auch heute übliche Verschlüsselung knacken. '
          'Deshalb hat das US-Normeninstitut 2024 neue Verfahren '
          'veröffentlicht, die dagegen schützen.',
          quellen: [
            AktenQuelle(
                'NIST: Verschlüsselung für die Zeit nach dem Quantencomputer',
                'https://www.nist.gov/news-events/news/2024/08/nist-releases-'
                'first-3-finalized-post-quantum-encryption-standards'),
          ],
        ),
        AktenAbschnitt(
          'Das Problem mit der Ruhe',
          'Schon Wärme oder ein Funkfeld bringen die Quantenbits '
          'durcheinander. Viele Geräte werden deshalb auf fast minus 273 '
          'Grad gekühlt. Das meiste am Gerät auf dem Bild ist Kühltechnik.',
        ),
      ],
    ),
    ErklaertThema(
      id: 'sehen',
      titel: 'Wie Maschinen sehen lernen',
      kurz:
          'Aus Pixeln werden Gesichter',
      gruppe: 'Technik',
      titelbild: AktenBild(
        datei: 'erklaert/s_perceptron.webp',
        breite: 1216,
        hoehe: 952,
        text:
            'Das Perceptron lernte, Buchstaben zu erkennen. Hier schaut es '
            'auf ein C.',
        herkunft: 'US-Marine, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:330-PSA-80-60_%28USN_710'
            '739%29_%2820897323365%29.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Anfang',
          '1958 stellte Frank Rosenblatt einen Apparat vor, der einfache '
          'Formen unterscheiden lernte. Er hatte 400 Lichtzellen und Regler, '
          'die von Motoren verstellt wurden. Zeitungen schrieben, bald werde '
          'er laufen, sprechen und sich selbst vermehren. Daraus wurde erst '
          'einmal nichts.',
          quellen: [
            AktenQuelle(
                'Das Perceptron im Smithsonian',
                'https://americanhistory.si.edu/collections/nmah_334414'),
          ],
        ),
        AktenAbschnitt(
          'Lernen durch Fehler',
          'Heute zeigt man einem Netz Millionen Bilder. Es rät, vergleicht '
          'mit der Lösung und verstellt winzige Gewichte, bis es öfter '
          'richtig liegt. Die ersten Schichten achten auf Kanten, spätere '
          'auf Augen oder Räder. Niemand hat ihm gesagt, woran man eine '
          'Katze erkennt.',
        ),
        AktenAbschnitt(
          'Wo es schiefgeht',
          'Solche Netze lernen auch die Fehler ihrer Bilder mit. Eine '
          'Untersuchung von 2018 zeigte, dass Programme zur '
          'Gesichtserkennung dunkelhäutige Frauen viel öfter falsch '
          'einordneten als hellhäutige Männer. Ein paar geschickte Aufkleber '
          'können aus einem Stoppschild für die Maschine ein anderes Schild '
          'machen.',
          quellen: [
            AktenQuelle(
                'Gender Shades, die Untersuchung von 2018',
                'https://proceedings.mlr.press/v81/buolamwini18a.html'),
          ],
        ),
      ],
      verweise: [
        Verweis('KI-Text erkennen', 'werkzeug', 'materie/ki_detektor'),
      ],
    ),
    ErklaertThema(
      id: 'wasserstoff',
      titel: 'Wasserstoff aus Strom',
      kurz:
          'Ein alter Versuch mit neuer Hoffnung',
      gruppe: 'Technik',
      titelbild: AktenBild(
        datei: 'erklaert/s_hofmann.webp',
        breite: 912,
        hoehe: 1216,
        text:
            'In diesem Gerät trennt Strom Wasser in Wasserstoff und '
            'Sauerstoff.',
        herkunft: 'Deutsches Museum, Foto: Wikimedia Commons, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Hofmann%27scher_Wasserze'
            'rsetzungsapparat_-_Deutsches_Museum_Verkehrszentrum.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wasser zerlegen',
          'Schickt man Gleichstrom durch Wasser, steigen an den beiden Polen '
          'Blasen auf: Wasserstoff und Sauerstoff, im Verhältnis zwei zu '
          'eins. Das gelang schon im Jahr 1800. Verbrennt man den '
          'Wasserstoff später, entsteht wieder Wasser.',
          quellen: [
            AktenQuelle(
                'Umweltbundesamt: Wasserstoff',
                'https://www.umweltbundesamt.de/themen/klima-energie/klimasch'
                'utz-energiepolitik-in-deutschland/wasserstoff-schluessel-im-'
                'kuenftigen-energiesystem'),
          ],
        ),
        AktenAbschnitt(
          'Warum das kein Auto ohne Energie ergibt',
          'Beim Zerlegen steckt man mehr Energie hinein, als man beim '
          'Verbrennen zurückbekommt. Von drei Kilowattstunden Strom kommt am '
          'Ende ungefähr eine beim Antrieb an. Geschichten über Autos, die '
          'nur mit Wasser fahren, scheitern genau daran. Im bekanntesten '
          'Fall, dem von Stanley Meyer, sprach ein Gericht in Ohio 1996 von '
          'grobem Betrug.',
          quellen: [
            AktenQuelle(
                'Stanley Meyer und das Urteil von 1996',
                'https://en.wikipedia.org/wiki/Stanley_Meyer%27s_water_fuel_c'
                'ell'),
          ],
        ),
        AktenAbschnitt(
          'Wofür es sich lohnt',
          'Für Stahl, Dünger und Schiffe gibt es wenig andere Wege ohne '
          'Kohle und Öl. Dort lohnt sich der Umweg. Auch als Speicher für '
          'windige Tage taugt das Gas.',
        ),
      ],
    ),
    ErklaertThema(
      id: 'spielzeug',
      titel: 'Wissenschaftliche Spielzeuge',
      kurz:
          'Kleine Dinge, große Fragen',
      gruppe: 'Zum Anfassen',
      titelbild: AktenBild(
        datei: 'erklaert/s_lichtmuehle.webp',
        breite: 900,
        hoehe: 1216,
        text:
            'Eine Lichtmühle. Scheint die Sonne darauf, drehen sich die '
            'Flügel.',
        herkunft: 'Jamain, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Crookes_radiometer_J1.jp'
            'g',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Die Lichtmühle',
          'William Crookes baute 1873 ein Glas mit einem kleinen Flügelrad. '
          'Scheint Licht darauf, dreht es sich. Crookes dachte zuerst, das '
          'Licht selbst schiebe die Flügel. In Wahrheit ist es das dünne '
          'Restgas, das sich an den schwarzen Seiten stärker erwärmt. In '
          'völliger Leere bleibt die Mühle stehen.',
          quellen: [
            AktenQuelle(
                'Die Lichtmühle',
                'https://de.wikipedia.org/wiki/Lichtm%C3%BChle'),
          ],
        ),
        AktenAbschnitt(
          'Der Kreisel',
          'Ein Kreisel kippt nicht um, solange er sich dreht. Das half '
          'Schiffen, Flugzeugen und Raumstationen, ihre Richtung zu halten. '
          'In deinem Handy erledigt das heute ein Chip, der kleiner ist als '
          'ein Reiskorn.',
          bilder: [
            AktenBild(
              datei: 'erklaert/s_kreisel.webp',
              breite: 1216,
              hoehe: 810,
              text:
                  'Ein Kreisel zum Spielen. Solange er sich dreht, kippt er '
                  'nicht um.',
              herkunft: 'Eeleyeg, CC0',
              url:
                  'https://commons.wikimedia.org/wiki/File:Gyroscope_toy.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Der Vogel, der trinkt',
          'Der nickende Glasvogel taucht den Schnabel ins Wasser, richtet '
          'sich auf und beginnt von vorn. Er wirkt wie eine ewige Maschine. '
          'Er lebt aber davon, dass Wasser am Kopf verdunstet und ihn kühlt. '
          'Deckt man Glas und Vogel ab, hört er auf.',
          quellen: [
            AktenQuelle(
                'Trinkvogel',
                'https://de.wikipedia.org/wiki/Trinkente'),
          ],
          bilder: [
            AktenBild(
              datei: 'erklaert/s_vogel.webp',
              breite: 1216,
              hoehe: 825,
              text:
                  'Der trinkende Vogel taucht den Schnabel ins Glas, richtet '
                  'sich auf und beginnt von vorn.',
              herkunft: 'David Monniaux, CC BY-SA 3.0',
              url:
                  'https://commons.wikimedia.org/wiki/File:Water_toy_dsc04492'
                  '.jpg',
            ),
          ],
        ),
      ],
      verweise: [
        Verweis('Teslas Erfindungen und Pläne', 'akte', 'tesla'),
      ],
    ),
    ErklaertThema(
      id: 'versuche',
      titel: 'Versuche mit Folgen',
      kurz:
          'Wenn Neugier gefährlich wird',
      gruppe: 'Zum Anfassen',
      titelbild: AktenBild(
        datei: 'erklaert/s_daemon.webp',
        breite: 960,
        hoehe: 766,
        text:
            'Nachgestellt in Los Alamos: So hantierte Louis Slotin 1946 an '
            'dem Plutoniumkern.',
        herkunft: 'Los Alamos National Laboratory, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Tickling_the_Dragons_Tai'
            'l.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Den Drachen am Schwanz kitzeln',
          'In Los Alamos erprobten Physiker, wie nah man zwei Hälften eines '
          'Bombenkerns bringen kann. Am 21. Mai 1946 rutschte Louis Slotin '
          'der Schraubenzieher ab, der sie trennte. Er riss die obere Hälfte '
          'mit der Hand weg und rettete damit wohl die anderen im Raum. Er '
          'starb neun Tage später. Danach durfte niemand mehr von Hand daran '
          'arbeiten.',
          quellen: [
            AktenQuelle(
                'Der Unfall von 1946, Los Alamos',
                'https://en.wikipedia.org/wiki/Demon_core'),
          ],
        ),
        AktenAbschnitt(
          'Die Frauen mit den leuchtenden Zifferblättern',
          'In den zwanziger Jahren malten Arbeiterinnen in den USA Zahlen '
          'mit Radiumfarbe und spitzten die Pinsel mit den Lippen. Die Firma '
          'wusste, dass Radium gefährlich ist, und sagte nichts. Fünf kranke '
          'Frauen klagten und erreichten 1928 einen Vergleich. Ihr Fall '
          'veränderte den Arbeitsschutz.',
          quellen: [
            AktenQuelle(
                'Radium Girls',
                'https://en.wikipedia.org/wiki/Radium_Girls'),
          ],
          bilder: [
            AktenBild(
              datei: 'erklaert/s_radium.webp',
              breite: 960,
              hoehe: 521,
              text:
                  'Arbeiterinnen bemalen 1932 Zifferblätter mit Leuchtfarbe.',
              herkunft: 'Leslie Cardew, Daily Herald, CC BY-SA 4.0',
              url:
                  'https://commons.wikimedia.org/wiki/File:Las_chicas_del_rad'
                  'io_pintando.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Selbstversuch mit gutem Ende',
          'Der Arzt Barry Marshall trank 1984 eine Brühe voller Bakterien, '
          'weil ihm niemand glaubte, dass sie Magengeschwüre auslösen '
          'können. Er wurde krank und hatte recht. 2005 bekam er dafür mit '
          'Robin Warren den Nobelpreis.',
          quellen: [
            AktenQuelle(
                'Nobelpreis 2005',
                'https://www.nobelprize.org/prizes/medicine/2005/marshall/fac'
                'ts/'),
          ],
        ),
      ],
      verweise: [
        Verweis('Artikel: Projekt Sunshine', 'artikel', 'mat_040'),
      ],
    ),
    ErklaertThema(
      id: 'magnetfeld',
      titel: 'Das Magnetfeld und die wandernden Pole',
      kurz:
          'Warum der Kompass nachgestellt werden muss',
      gruppe: 'Erde',
      titelbild: AktenBild(
        datei: 'erklaert/s_polarlicht.webp',
        breite: 1216,
        hoehe: 809,
        text:
            'Ein Polarlicht, gesehen von der Raumstation ISS.',
        herkunft: 'NASA, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Aurora_Seen_From_Space_b'
            'y_NASA.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Schild aus flüssigem Eisen',
          'Tief in der Erde kreist flüssiges Eisen. Dabei entsteht ein '
          'Magnetfeld, das bis weit ins All reicht. Es lenkt den größten '
          'Teil des Sonnenwinds ab. Wo Teilchen an den Polen eindringen, '
          'leuchtet das Polarlicht.',
          quellen: [
            AktenQuelle(
                'GFZ Potsdam: Das Magnetfeld der Erde',
                'https://www.gfz.de/'),
          ],
        ),
        AktenAbschnitt(
          'Der Pol ist unterwegs',
          'Der magnetische Nordpol lag lange in Kanada. Seit den neunziger '
          'Jahren wandert er viel schneller in Richtung Sibirien als früher. '
          'Seit ungefähr 2020 wird er wieder langsamer. Deshalb werden die '
          'Karten für Flugzeuge und Handys alle fünf Jahre erneuert.',
          quellen: [
            AktenQuelle(
                'NOAA: Wandernde Magnetpole, mit allen Werten',
                'https://www.ncei.noaa.gov/products/wandering-geomagnetic-pol'
                'es'),
          ],
        ),
        AktenAbschnitt(
          'Was bei einer Umpolung geschieht',
          'In der Erdgeschichte haben Nord und Süd viele Male getauscht, '
          'zuletzt vor rund 780.000 Jahren. So etwas dauert meist Tausende '
          'Jahre. Die Lebewesen haben es überstanden. Dafür, dass Pole '
          'plötzlich kippen und Fluten auslösen, gibt es keine Spuren. '
          'Gefährdet wären vor allem Satelliten und Stromnetze.',
          quellen: [
            AktenQuelle(
                'US-Geologiebehörde: Kippt das Magnetfeld bald?',
                'https://www.usgs.gov/faqs/are-we-about-have-a-magnetic-rever'
                'sal'),
          ],
        ),
      ],
      mitmachen: Mitmachen.magnetpol,
      verweise: [
        Verweis('Die Welt heute', 'werkzeug', 'materie/Die Welt heute'),
      ],
    ),
    ErklaertThema(
      id: 'antarktis',
      titel: 'Was unter dem Eis der Antarktis liegt',
      kurz:
          'Berge, Seen und eine alte Küste',
      gruppe: 'Erde',
      titelbild: AktenBild(
        datei: 'erklaert/s_bedmap.webp',
        breite: 1216,
        hoehe: 684,
        text:
            'So sähe das Land unter dem Eis der Antarktis aus. Die Karte '
            'stammt aus Messungen mit Radar.',
        herkunft: 'NASA, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:AA_bedrock_bedmap2.4960.'
            'tif',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Land, das niemand gesehen hat',
          'Im Schnitt liegt das Eis rund zwei Kilometer dick. Flugzeuge mit '
          'Radar haben darunter Gebirge, Täler und Ebenen gefunden. Im Osten '
          'liegt ein ganzer Gebirgszug verborgen, so hoch wie die Alpen.',
          quellen: [
            AktenQuelle(
                'Die Karte Bedmap, Britischer Polarforschungsdienst',
                'https://www.bas.ac.uk/project/bedmap/'),
          ],
        ),
        AktenAbschnitt(
          'Seen im Dunkeln',
          'Unter fast vier Kilometern Eis liegt der Wostoksee. Er ist fast '
          'so groß wie Schleswig-Holstein und bleibt durch Druck und '
          'Erdwärme flüssig. 2012 erreichte eine russische Bohrung sein '
          'Wasser. Forscher suchen dort nach Bakterien, die seit Urzeiten '
          'allein leben.',
          bilder: [
            AktenBild(
              datei: 'erklaert/s_wostok.webp',
              breite: 1216,
              hoehe: 1216,
              text:
                  'Über dem Wostoksee ist das Eis glatt. Die Aufnahme machte '
                  'ein Radarsatellit 1997.',
              herkunft: 'NASA, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Lake_Vostok_NASA.j'
                  'pg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die Expeditionen von 1939 und 1947',
          'Um eine deutsche Expedition von 1939 und die amerikanische Flotte '
          'von 1947 ranken sich Geschichten über geheime Stützpunkte. Die '
          'Berichte und Luftbilder beider Reisen sind veröffentlicht. Einen '
          'Stützpunkt zeigen sie nicht.',
          quellen: [
            AktenQuelle(
                'Operation Highjump',
                'https://en.wikipedia.org/wiki/Operation_Highjump'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'handy',
      titel: 'Handystrahlung: Was man weiß',
      kurz:
          'Grenzwerte, Streit und einfache Ratschläge',
      gruppe: 'Streitfrage',
      abschnitte: [
        AktenAbschnitt(
          'Was diese Strahlung kann',
          'Funkwellen von Handys haben zu wenig Energie, um Moleküle zu '
          'zerbrechen. Sicher ist, dass sie Gewebe etwas erwärmen. Darauf '
          'beruhen die Grenzwerte. Für Handys gelten am Kopf zwei Watt pro '
          'Kilogramm Körpergewicht.',
          quellen: [
            AktenQuelle(
                'Bundesamt für Strahlenschutz: Grenzwert für Handys, Englisch',
                'https://www.bfs.de/EN/topics/emf/mobile-communication/protec'
                'tion/sar-mobil/sar-mobile-phone.html'),
          ],
        ),
        AktenAbschnitt(
          'Der Streit um die Reflex-Studie',
          'Der Mediziner Franz Adlkofer leitete bis 2004 ein Projekt, das '
          'die EU bezahlte. Einige Labore meldeten Brüche im Erbgut von '
          'Zellen im Reagenzglas. Kritiker sprachen 2008 von gefälschten '
          'Daten einer Mitarbeiterin in Wien. Adlkofer bestritt das und '
          'führte jahrelang Prozesse darüber. Andere Labore fanden die '
          'Wirkung nicht wieder.',
          quellen: [
            AktenQuelle(
                'Reflex-Projekt und der Streit darum',
                'https://de.wikipedia.org/wiki/Franz_Adlkofer'),
          ],
        ),
        AktenAbschnitt(
          'Die großen Tierversuche',
          '2018 legte das US-Programm NTP Ergebnisse vor: Männliche Ratten, '
          'die zwei Jahre lang neun Stunden am Tag stark bestrahlt wurden, '
          'hatten öfter seltene Tumoren am Herzen. Das Ramazzini-Institut in '
          'Italien fand bei schwächerer Strahlung etwas Ähnliches. Das '
          'Bundesamt für Strahlenschutz hält die Ergebnisse für nicht auf '
          'Menschen übertragbar, unter anderem weil die bestrahlten Ratten '
          'länger lebten als die unbestrahlten.',
          quellen: [
            AktenQuelle(
                'NTP: Studien zu Funkstrahlung',
                'https://ntp.niehs.nih.gov/whatwestudy/topics/cellphones'),
          ],
        ),
        AktenAbschnitt(
          'Was bei Menschen beobachtet wurde',
          'Die Krebsforscher der WHO stuften Funkfelder 2011 als '
          '„möglicherweise krebserregend“ ein. In dieser Gruppe 2B stehen '
          'Stoffe, für die es schwache Hinweise gibt. Eine große Auswertung '
          'im Auftrag der WHO fand 2024 keinen Zusammenhang zwischen Handys '
          'und Hirntumoren. Das Bundesamt für Strahlenschutz war daran '
          'beteiligt. Wie sicher das Ergebnis ist, bewerteten die Autoren je '
          'nach Tumorart als mäßig oder gering. Die Zahl der Hirntumoren ist '
          'trotz Milliarden Handys nicht auffällig gestiegen.',
          quellen: [
            AktenQuelle(
                'WHO-Krebsforschung, Mitteilung von 2011',
                'https://www.iarc.who.int/wp-content/uploads/2018/07/pr208_E.'
                'pdf'),
            AktenQuelle(
                'Bundesamt für Strahlenschutz: Auswertung von 2024, Englisch',
                'https://www.bfs.de/SharedDocs/Kurzmeldungen/BfS/EN/2024/1015'
                '-who-study-mobile-phone-use.html'),
          ],
        ),
        AktenAbschnitt(
          'Was du tun kannst',
          'Das Bundesamt rät, die Belastung vorsorglich klein zu halten, '
          'weil Langzeitfolgen bei sehr starker Nutzung noch nicht restlos '
          'geklärt sind. Dafür brauchst du kein Schutzprodukt. Aufkleber und '
          'Chips helfen nicht. Es reicht, mit Kopfhörern zu telefonieren, '
          'bei schlechtem Empfang kurz zu bleiben und das Handy nachts nicht '
          'unters Kissen zu legen.',
          quellen: [
            AktenQuelle(
                'Bundesamt für Strahlenschutz: Vorsorge, Englisch',
                'https://www.bfs.de/EN/topics/emf/mobile-communication/protec'
                'tion/measure/measures.html'),
          ],
        ),
      ],
      verweise: [
        Verweis('Studien suchen', 'werkzeug', 'materie/studien'),
      ],
      frage:
          'Was würde dich überzeugen, deine Meinung dazu zu ändern?',
    ),
    ErklaertThema(
      id: 'karten',
      titel: 'So sah man die Welt',
      kurz:
          'Alte Karten im Original',
      gruppe: 'Alte Karten',
      titelbild: AktenBild(
        datei: 'erklaert/s_ptolemaeus.webp',
        breite: 1033,
        hoehe: 738,
        text:
            'Die Welt nach Ptolemäus, gedruckt 1482 in Ulm.',
        herkunft: 'Lienhart Holl, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:1482_Ulm_Ptolemy_World_M'
            'ap.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ptolemäus, um 150',
          'Der Gelehrte in Alexandria schrieb auf, wie man die runde Erde '
          'auf ein flaches Blatt bringt. Seine Karte kennt man nur aus '
          'späteren Abschriften. Der Indische Ozean ist darauf ein See, '
          'Amerika fehlt.',
        ),
        AktenAbschnitt(
          'Ebstorf, um 1300',
          'Hier ist die Welt ein Körper. Oben schaut der Kopf Christi '
          'heraus, in der Mitte liegt Jerusalem. Die Karte sollte den '
          'Glauben erklären und keinen Weg zeigen. Das Original verbrannte '
          '1943, erhalten sind Nachbildungen.',
          bilder: [
            AktenBild(
              datei: 'erklaert/s_ebstorf.webp',
              breite: 878,
              hoehe: 876,
              text:
                  'Nachzeichnung der Ebstorfer Weltkarte. Oben liegt der '
                  'Osten, in der Mitte Jerusalem.',
              herkunft: 'Unbekannt, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Ebstorfer-stich2.j'
                  'pg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Fra Mauro, um 1450',
          'Der Mönch in Venedig befragte Seeleute und Händler. Er zeichnete '
          'Afrika so, dass man es umsegeln kann, Jahrzehnte bevor Vasco da '
          'Gama es tat. Süden ist oben.',
          bilder: [
            AktenBild(
              datei: 'erklaert/s_framauro.webp',
              breite: 500,
              hoehe: 494,
              text:
                  'Die Weltkarte des Mönchs Fra Mauro, um 1450. Süden ist '
                  'oben.',
              herkunft: 'Biblioteca Marciana, CC0',
              url:
                  'https://commons.wikimedia.org/wiki/File:Fra_mauro_marciana'
                  '_di_venezia.PNG',
            ),
          ],
        ),
        AktenAbschnitt(
          'Waldseemüller, 1507',
          'Auf diesem Holzschnitt steht zum ersten Mal das Wort America. Es '
          'gibt nur noch ein Exemplar. Die Library of Congress kaufte es für '
          'zehn Millionen Dollar.',
          bilder: [
            AktenBild(
              datei: 'erklaert/s_waldseemueller.webp',
              breite: 330,
              hoehe: 183,
              text:
                  'Die Karte von 1507, auf der zum ersten Mal „America“ '
                  'steht.',
              herkunft: 'Martin Waldseemüller, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Waldseemuller_map_'
                  '2.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Piri Reis, 1513',
          'Der osmanische Admiral benutzte nach eigener Angabe rund zwanzig '
          'ältere Karten, eine davon von Kolumbus. Oft heißt es, die Karte '
          'zeige die Antarktis ohne Eis. Der untere Teil passt aber besser '
          'zur gekrümmten Küste Südamerikas. Ein Randtext nennt das Land '
          'dort heiß und voller Schlangen.',
          bilder: [
            AktenBild(
              datei: 'erklaert/s_piri.webp',
              breite: 912,
              hoehe: 1216,
              text:
                  'Das erhaltene Stück der Karte von Piri Reis aus dem Jahr '
                  '1513.',
              herkunft: 'Piri Reis, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Piri_reis_world_ma'
                  'p_01.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Frisland, 1558',
          'Ein Venezianer zeichnete südlich von Island eine große Insel mit '
          'Städten und Häfen. Hundert Jahre lang stand sie auf vielen '
          'Karten. Es gab sie nie.',
          bilder: [
            AktenBild(
              datei: 'erklaert/s_frisland.webp',
              breite: 960,
              hoehe: 804,
              text:
                  'Die Karte der Brüder Zeno mit der Insel Frisland, die es '
                  'nie gab.',
              herkunft: 'Nicolò Zeno, Nachdruck von 1793, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Map_by_nicolo_zeno'
                  '_1558.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Mercator und der Nordpol, 1595',
          'In der Mitte steht ein schwarzer Berg aus Magnetstein, um ihn '
          'herum vier Inseln. Mercator hatte davon in einem Reisebericht '
          'gelesen. Niemand war je dort gewesen.',
          quellen: [
            AktenQuelle(
                'Waldseemüllers Karte, Library of Congress',
                'https://www.loc.gov/item/2003626426/'),
            AktenQuelle(
                'Die Karte des Piri Reis',
                'https://de.wikipedia.org/wiki/Karte_des_Piri_Reis'),
          ],
          bilder: [
            AktenBild(
              datei: 'erklaert/s_mercator.webp',
              breite: 1216,
              hoehe: 945,
              text:
                  'Der Nordpol nach Mercator, 1595: ein schwarzer Berg in '
                  'einem Strudel.',
              herkunft: 'Gerhard Mercator, gemeinfrei',
              url:
                  'https://commons.wikimedia.org/wiki/File:Septentrionalium_t'
                  'errarum_descriptio_11-c.170-1595-r.png',
            ),
          ],
        ),
      ],
      verweise: [
        Verweis('Versunkene Welten', 'akte', 'versunkene_welten'),
      ],
      frage:
          'Was könnte auf unseren Karten heute fehlen?',
    ),
  ],
);
