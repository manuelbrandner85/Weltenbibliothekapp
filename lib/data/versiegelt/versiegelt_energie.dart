// Sealed files of the world Energie: what people saw, felt and wrote down
// without knowing that it came from themselves.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';
import 'versiegelte_akte.dart';

const versiegeltEnergie = <VersiegelteAkte>[
  VersiegelteAkte(
    id: 'marsschrift',
    welt: 'energie',
    zeichen: 'E 1',
    andeutung:
        'Eine Frau aus Genf schreibt in einer Schrift, die es auf der Erde '
        'nicht gibt. Ein Professor sieht ihr fünf Jahre lang zu.',
    raetsel:
        'Übersetze das Wort mit dem Alphabet. Es ist Französisch. Was steht '
        'da?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/mars_wort.webp',
        breite: 522,
        hoehe: 197,
        text: 'Das geheimnisvolle Wort',
        herkunft: 'archive.org, Flournoy 1900, gemeinfrei',
        url: 'https://archive.org/details/fromindiatoplane00flou',
      ),
      AktenBild(
        datei: 'versiegelt/mars_schluessel.webp',
        breite: 1300,
        hoehe: 581,
        text: 'Das Alphabet dazu: oben das Zeichen, darunter der Buchstabe',
        herkunft: 'archive.org, Flournoy 1900, gemeinfrei',
        url: 'https://archive.org/details/fromindiatoplane00flou',
      ),
    ],
    loesungen: ['lumiere', 'licht', 'das licht', 'la lumiere'],
    tipps: [
      'Das Wort hat sieben Zeichen. Das erste ist ein l, das dritte ein m, das '
          'letzte ein e.',
      'Gesucht ist das französische Wort für „Licht“. Auf Deutsch darfst du es '
          'auch eingeben.',
    ],
    aufloesung: 'Die Zeichen ergeben LUMIÈRE, also „Licht“.',
    titel: 'Die Marsschrift der Hélène Smith',
    zeit: '1894 bis 1900',
    kurz:
        'Ein Medium aus Genf sprach und schrieb „Marsianisch“. Ein Psychologe '
        'fand heraus, welche Sprache darin steckte.',
    erzaehlt:
        'Hélène Smith reise in Trance zum Mars. Sie sehe dort Menschen und '
        'Häuser und lerne ihre Sprache und Schrift.',
    belegt:
        'Théodore Flournoy, Professor in Genf, schrieb alles mit. Er zeigte: '
        'Laute, Satzbau und Eigenheiten waren die des Französischen. Einen Betrug '
        'sah er darin nicht. Er hielt es für ein Werk ihres eigenen Inneren.',
    abschnitte: [
      AktenAbschnitt(
        'Die Frau hinter dem Namen',
        'Sie hieß Catherine-Elise Müller und arbeitete in einem Geschäft. Für die '
            'Sitzungen nahm sie kein Geld. In Trance war sie nacheinander eine '
            'indische Prinzessin, Marie-Antoinette und Besucherin auf dem Mars.',
      ),
      AktenAbschnitt(
        'Was das Alphabet verrät',
        'Die Schrift hat Zeichen für a, e, i, o und u, genau wie das '
            'Französische. Der Buchstabe s ist mal hart und mal weich, auch das '
            'wie im Französischen. Flournoys Urteil: verkleidetes Französisch. '
            'Das Wort aus dem Rätsel schrieb sie sogar ohne Absicht im Alltag, '
            'auf Etiketten.',
      ),
      AktenAbschnitt(
        'Was bleibt',
        'Flournoy nannte so etwas Kryptomnesie: Man erinnert sich, ohne zu '
            'merken, dass es eine Erinnerung ist. Vieles stammte wohl aus '
            'Kinderbüchern. Die Künstler um André Breton sahen in ihr später '
            'eine große Erfinderin.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Flournoy: Von Indien zum Planeten Mars, 1900',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/fromindiatoplane00flou',
        manifest:
            'https://iiif.archive.org/iiif/3/fromindiatoplane00flou/manifest.json',
        start: 239,
        satz:
            'Auf dieser Seite steht das Wort aus dem Rätsel. Zwei Seiten weiter '
            'folgt das ganze Alphabet.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über Hélène Smith (englisch)',
          'https://en.wikipedia.org/wiki/H%C3%A9l%C3%A8ne_Smith'),
    ],
  ),
  VersiegelteAkte(
    id: 'perkins',
    welt: 'energie',
    zeichen: 'E 2',
    andeutung:
        'Zwei kleine Stäbe ziehen Schmerzen aus dem Körper. Ein Präsident '
        'kauft ein Paar. Dann baut ein Arzt sie heimlich nach.',
    raetsel:
        'Ein Arzt ließ 1799 falsche Stäbe machen und so bemalen, dass sie wie '
        'die echten aussahen. Lies die erste Zeile seines Berichts. Woraus waren '
        'sie?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/perkins_text.webp',
        breite: 1310,
        hoehe: 950,
        text:
            'Aus dem englischen Bericht von 1800. Das lange s sieht hier aus wie '
            'ein f',
        herkunft: 'archive.org, Haygarth 1800, gemeinfrei',
        url: 'https://archive.org/details/b21949037',
      ),
    ],
    loesungen: ['holz', 'wooden', 'wood', 'aus holz', 'hoelzern'],
    tipps: [
      'Die Stäbe heißen hier „Tractors“. Das Wort davor sagt, woraus sie sind.',
      'Auf Deutsch ist es der Stoff, aus dem Baumstämme sind.',
    ],
    aufloesung: 'Dort steht „two wooden Tractors“: zwei Stäbe aus HOLZ.',
    titel: 'Die Zauberstäbe des Doktor Perkins',
    zeit: '1796 bis um 1810',
    kurz:
        'Zwei Metallstäbe sollten eine schädliche Elektrizität aus dem Körper '
        'ziehen. Zwei bemalte Holzstücke konnten es genauso gut.',
    erzaehlt:
        'Man streicht etwa zwanzig Minuten über die schmerzende Stelle, dann '
        'ist das Leiden fort. Perkins sprach von 5000 Geheilten. Auch George '
        'Washington kaufte ein Paar.',
    belegt:
        'Im Januar 1799 wurden fünf Kranke in Bath erst mit Holz, dann mit den '
        'echten Stäben behandelt. Beide Male sagten vier von ihnen, es gehe '
        'ihnen besser.',
    abschnitte: [
      AktenAbschnitt(
        'Drei Zoll Stahl und Messing',
        'Elisha Perkins war Arzt in Connecticut. 1796 bekam er ein Patent auf seine '
            '„Tractors“. Er sagte, sie bestünden aus besonderen Legierungen. '
            'Es waren Stahl und Messing. Die Ärzte seiner Heimat schlossen ihn '
            'aus. Sein Sohn verkaufte die Stäbe in London für fünf Guineen.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/perkins_staebe.webp',
            breite: 980,
            hoehe: 900,
            text: 'Moderne Nachbildungen der Stäbe im Science Museum',
            herkunft: 'Wikimedia Commons, Foto Geni, CC BY-SA 3.0',
            url:
                'https://commons.wikimedia.org/wiki/File:Perkins_tractors_science_museum_2011.JPG',
          ),
        ],
      ),
      AktenAbschnitt(
        'Das Experiment von Bath',
        'Der Arzt John Haygarth hatte eine einfache Idee: Niemand sollte wissen, '
            'welche Stäbe echt sind. In Bristol machte ein Kollege weiter, mit '
            'Nägeln in Siegellack, Knochen und bemalten Tabakpfeifen. Er '
            'schrieb, sie hätten sich kaum ansehen können, ohne zu lächeln. Das '
            'gilt als eine der ersten Untersuchungen zum Placebo.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/perkins_spott.webp',
            breite: 1150,
            hoehe: 940,
            text:
                'Spottbild von James Gillray: Aus der Nase des Kranken schlagen '
                'Flammen',
            herkunft: 'Wikimedia Commons, James Gillray, gemeinfrei',
            url:
                'https://commons.wikimedia.org/wiki/File:Hand-coloured_etching_by_James_Gillray,_depicting_the_use_of_Perkins%27_Tractors.jpg',
          ),
        ],
      ),
      AktenAbschnitt(
        'Was daran stimmt',
        'Die Kranken spürten wirklich etwas. Einer konnte nach Tagen den Arm '
            'wieder heben. Haygarth schloss daraus, wie stark die Vorstellung auf den Körper '
            'wirkt. Bei Schmerzen kann Erwartung wirklich lindern. Eine '
            'Krankheit verschwindet dadurch nicht. Perkins selbst starb 1799 an '
            'Gelbfieber. Er hatte ein eigenes Mittel dagegen erprobt.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Haygarth: Von der Einbildungskraft, 1800',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/b21949037',
        manifest: 'https://iiif.archive.org/iiif/3/b21949037/manifest.json',
        start: 6,
        satz:
            'Das Experiment mit den falschen Stäben, vom Arzt selbst erzählt. '
            'Danach folgen die Versuche aus Bristol.',
      ),
      OriginalWerk(
        titel: 'Benjamin Perkins: Die Wirkung der Stäbe, 1798',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/b21458121',
        manifest: 'https://iiif.archive.org/iiif/3/b21458121/manifest.json',
        start: 0,
        satz: 'Die Werbeschrift des Sohnes mit vielen Berichten von Geheilten.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über Elisha Perkins (englisch)',
          'https://en.wikipedia.org/wiki/Elisha_Perkins'),
    ],
  ),
  VersiegelteAkte(
    id: 'mesmer_kommission',
    welt: 'energie',
    zeichen: 'E 3',
    andeutung:
        'Ein Garten bei Paris, ein Junge mit verbundenen Augen und ein Baum '
        'mit einer unsichtbaren Kraft.',
    raetsel:
        'Der Junge wird nacheinander zu Bäumen geführt. Am wievielten Baum '
        'fällt er in Ohnmacht? Die Seite ist Englisch, das lange ſ ist ein s.',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/mesmer_seite.webp',
        breite: 1250,
        hoehe: 1020,
        text: 'Seite 68 aus dem gedruckten Bericht',
        herkunft: 'archive.org, Druck von 1785, gemeinfrei',
        url: 'https://archive.org/details/b22393857',
      ),
    ],
    loesungen: [
      '4',
      'vier',
      'vierten',
      'am vierten',
      'vierter',
      'fourth',
      'four',
      '4 baum',
      'am vierten baum',
      'beim vierten'
    ],
    tipps: [
      'Der erste Absatz erzählt vom dritten Baum. Lies beim zweiten Absatz '
          'weiter.',
      '„He fainted away“ heißt: Er wurde ohnmächtig. Das geschah „at the fourth '
          'tree“.',
    ],
    aufloesung:
        'Er fiel am vierten Baum um. Magnetisiert war ein ganz anderer.',
    titel: 'Der magnetisierte Aprikosenbaum',
    zeit: '1784',
    kurz:
        'Frankreichs König ließ eine Heilkraft prüfen. Dabei entstand einer der '
        'ersten Blindversuche der Geschichte.',
    erzaehlt:
        'Franz Anton Mesmer lehrte, ein unsichtbarer Stoff durchströme alles. '
        'Man könne ihn lenken und damit heilen. Viele Kranke in Paris fühlten '
        'starke Wirkungen.',
    belegt:
        'Die Wirkungen gab es wirklich, aber nur, wenn die Menschen glaubten, '
        'behandelt zu werden. Wussten sie nichts davon, geschah nichts. Die '
        'Kommission nannte als Ursache die Vorstellungskraft.',
    abschnitte: [
      AktenAbschnitt(
        'Der Versuch im Garten',
        'Im Garten von Benjamin Franklin in Passy behandelte der Arzt Deslon, ein '
            'Schüler Mesmers, einen Aprikosenbaum. Ein Junge von etwa zwölf '
            'Jahren, den Deslon selbst ausgesucht hatte, kam mit verbundenen '
            'Augen dazu. Er umarmte vier andere Bäume, jeden zwei Minuten lang. '
            'Von Baum zu Baum ging es ihm schlechter. Beim Umfallen war er rund '
            'sieben Meter vom richtigen Baum entfernt.',
      ),
      AktenAbschnitt(
        'Wer mitprüfte',
        'In der Kommission saßen Franklin, der Chemiker Lavoisier und der Arzt '
            'Guillotin. Lavoisier plante die Versuche: Nicht Heilungen zählen, '
            'sondern prüfen, ob die Kraft wirkt, wenn niemand von ihr weiß. So '
            'testet man noch heute neue Medikamente.',
      ),
      AktenAbschnitt(
        'Die andere Seite',
        'Einer der Prüfer der zweiten Kommission, der Botaniker Jussieu, schrieb '
            'ein eigenes, abweichendes Gutachten. Und die Entdeckung, dass '
            'Erwartung den Körper stark verändern kann, ist selbst ein '
            'Ergebnis. Später wuchs daraus die Hypnose.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Bericht der Kommission, englische Ausgabe von 1785',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/b22393857',
        manifest: 'https://iiif.archive.org/iiif/3/b22393857/manifest.json',
        start: 85,
        satz: 'Hier beginnt der Versuch mit dem Baum. Blättere weiter bis zum '
            'Urteil auf Seite 69.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über die königliche Kommission (englisch)',
          'https://en.wikipedia.org/wiki/Royal_Commission_on_Animal_Magnetism'),
      AktenQuelle('Wikipedia über Franz Anton Mesmer (englisch)',
          'https://en.wikipedia.org/wiki/Franz_Mesmer'),
    ],
  ),
  VersiegelteAkte(
    id: 'clelia',
    welt: 'energie',
    zeichen: 'E 4',
    andeutung:
        'Ein Mann nimmt an Ostern einen Stift in die Hand und stellt Fragen. '
        'Der Stift antwortet in Rätseln.',
    raetsel: 'Auf die Frage „Was ist der Mensch?“ schrieb der Stift: TEFI HASL '
        'ESBLE LIES. Die Buchstaben sind verdreht und ergeben fünf englische '
        'Wörter: „… IS THE LESS ABLE“. Wie heißt das erste Wort?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/clelia_zeilen.webp',
        breite: 1400,
        hoehe: 248,
        text: 'Frage und Antwort, wie sie 1903 gedruckt wurden',
        herkunft: 'archive.org, Myers 1903, gemeinfrei',
        url: 'https://archive.org/details/humanpersonality02myeruoft',
      ),
    ],
    loesungen: ['life', 'leben', 'das leben'],
    tipps: [
      'Streiche in TEFI HASL ESBLE LIES alle Buchstaben von IS THE LESS ABLE. '
          'Vier bleiben übrig.',
      'Übrig bleiben E, F, I und L. Auf Deutsch heißt das Wort „Leben“.',
    ],
    aufloesung:
        'Es bleiben vier Buchstaben für LIFE: „Das Leben ist das weniger '
        'Fähige“.',
    titel: 'Clelia, der Geist, der sich selbst verneinte',
    zeit: 'Ostern 1883',
    kurz:
        'Ein Mann schrieb vier Tage lang automatisch. Am Ende fragte er, wer da '
        'antwortet.',
    erzaehlt:
        'Beim automatischen Schreiben führe ein Geist die Hand. Dieser nannte '
        'sich Clelia und gab Antworten, die der Schreiber erst selbst enträtseln '
        'musste.',
    belegt:
        'Am vierten Tag fragte der Mann: „Wer ist es?“ Die Antwort: „Niemand.“ '
        'Frederic Myers nahm den Fall in seine Sammlung auf. Er trägt dort den '
        'Titel „Unbewusste Hirntätigkeit“.',
    abschnitte: [
      AktenAbschnitt(
        'Vier Tage mit dem Stift',
        'Der Schreiber wird nur Mr. A. genannt. Er hielt einfach einen Stift und '
            'stellte Fragen. Mal bewegte sich der Stift wild, mal schrieb er '
            'sofort. Fragte er, ob es ein Buchstabenrätsel sei, kam ein Ja, und '
            'dazu die Zahl der Wörter.',
      ),
      AktenAbschnitt(
        'Das Gespräch am letzten Tag',
        '„Ist Clelia hier?“ Nein. „Wer ist es dann?“ Niemand. „Gibt es Clelia?“ '
            'Nein. „Mit wem habe ich gestern gesprochen?“ Mit niemandem. Auf die '
            'Frage, ob Seelen in einer anderen Welt leben, stand da: m b. Das '
            'sollte „may be“ heißen, also „vielleicht“.',
      ),
      AktenAbschnitt(
        'Was daran besonders ist',
        'Ein Teil des Mannes dachte sich Rätsel aus, die ein anderer Teil nicht '
            'sofort lösen konnte. Für Myers war das ein Hinweis, dass in uns '
            'mehr geschieht, als wir bemerken. Ob dahinter noch etwas anderes '
            'steht, ließ er bei vielen Fällen offen.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Frederic Myers: Human Personality, Band 2, 1903',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/humanpersonality02myeruoft',
        manifest:
            'https://iiif.archive.org/iiif/3/humanpersonality02myeruoft/manifest.json',
        start: 438,
        satz:
            'Der zweite und dritte Tag mit allen Fragen und Antworten. Auf der '
            'nächsten Seite verneint Clelia sich selbst.',
      ),
    ],
    quellen: [
      AktenQuelle('Der Band auf archive.org',
          'https://archive.org/details/humanpersonality02myeruoft'),
    ],
  ),
];
