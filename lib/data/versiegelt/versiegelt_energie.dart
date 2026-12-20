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
    id: 'n_strahlen',
    welt: 'energie',
    zeichen: 'E 2',
    andeutung:
        'Über hundert Forscher messen eine neue Strahlung. Sie soll auch aus '
        'dem menschlichen Körper kommen. Dann kommt ein Besucher.',
    raetsel: 'Der Entdecker benannte seine Strahlen nach der Stadt, in der er '
        'lehrte. Ihr Name beginnt mit N. Wie heißt die Stadt?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/nstrahlen_titel.webp',
        breite: 1200,
        hoehe: 840,
        text: 'Die Titelseite seines Buches auf Englisch',
        herkunft: 'archive.org, Blondlot 1905, gemeinfrei',
        url: 'https://archive.org/details/nrayscollectiono00blon',
      ),
    ],
    loesungen: ['nancy'],
    tipps: [
      'Suche die kleine Zeile unter dem Namen R. Blondlot. Dort steht, wo er '
          'Professor war.',
      'Es ist eine Stadt in Lothringen: „Professor in the University of …“.',
    ],
    aufloesung: 'Das N steht für NANCY. Blondlot war dort Professor.',
    titel: 'N-Strahlen: das Leuchten, das es nicht gab',
    zeit: '1903 bis 1905',
    kurz: 'Ein angesehener Physiker entdeckte Strahlen, die viele Kollegen '
        'bestätigten. Es gab sie nie.',
    erzaehlt: 'Nach den Röntgenstrahlen gebe es noch eine Strahlung. Sonne, '
        'Glühlicht, Muskeln, Nerven und das Gehirn sendeten sie aus. Wer sie '
        'treffe, sehe schwaches Licht heller.',
    belegt: 'Außerhalb Frankreichs gelang der Nachweis nicht. 1904 nahm der '
        'Physiker Robert Wood im dunklen Labor heimlich das Prisma aus dem '
        'Gerät. Die Beobachter sahen trotzdem weiter ihre Linien.',
    abschnitte: [
      AktenAbschnitt(
        'Wie der Irrtum entstand',
        'René Blondlot suchte nicht nach Geld oder Ruhm. Er beobachtete einen sehr '
            'schwachen Schimmer und meinte, er werde heller. Genau an dieser '
            'Grenze sieht das Auge, was es erwartet. Rund 120 Forscher schrieben '
            'etwa 300 Arbeiten darüber.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/nstrahlen_fotos.webp',
            breite: 900,
            hoehe: 1593,
            text:
                'Blondlots Fotos: links ohne, rechts angeblich mit N-Strahlen',
            herkunft: 'archive.org, Blondlot 1905, gemeinfrei',
            url: 'https://archive.org/details/nrayscollectiono00blon',
          ),
        ],
      ),
      AktenAbschnitt(
        'Der Versuch mit dem Holzstück',
        'Eine Feile aus Stahl sollte N-Strahlen aussenden und das Sehen im Dunkeln '
            'verbessern. Wood tauschte sie unbemerkt gegen ein Stück Holz. Die '
            'Wirkung blieb, obwohl Holz keine solchen Strahlen abgeben sollte. '
            'Wood sprach nicht von Betrug, sondern von Selbsttäuschung.',
      ),
      AktenAbschnitt(
        'Warum das bis heute zählt',
        'Auch für die Aura und für manche Messgeräte wird mit schwachem Leuchten '
            'geworben. Die Frage von Wood hilft weiter: Was sieht man, wenn man '
            'nicht weiß, ob das Gerät gerade an ist?',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Blondlot: „N“ Rays, englische Ausgabe von 1905',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/nrayscollectiono00blon',
        manifest:
            'https://iiif.archive.org/iiif/3/nrayscollectiono00blon/manifest.json',
        start: 41,
        satz:
            'Hier gibt Blondlot den Strahlen ihren Namen. Die Erklärung steht '
            'unten in der Fußnote.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über N-Strahlen',
          'https://de.wikipedia.org/wiki/N-Strahlen'),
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
