// Sealed files of the world Vorhang: deceivers and the people who wanted to
// believe them.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';
import 'versiegelte_akte.dart';

const versiegeltVorhang = <VersiegelteAkte>[
  VersiegelteAkte(
    id: 'poyais',
    welt: 'vorhang',
    zeichen: 'V 1',
    andeutung:
        'Ein Geldschein aus einem Land mit Hauptstadt, Oper und Bank. Wer '
        'dort ankam, fand nur Wald.',
    raetsel: 'Unten auf dem Geldschein steht „Gregor“ und darunter sein Titel. '
        'Wie nannte er sich? Gesucht ist das Wort vor „of Poyais“.',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/poyais_schein.webp',
        breite: 1180,
        hoehe: 594,
        text: 'Ein Dollar der Bank von Poyais, gedruckt in den 1820er-Jahren',
        herkunft: 'Wikimedia Commons, Foto Godot13, Smithsonian, CC BY-SA 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Bank_of_Poyais-1_Hard_Dollar_(1820s)_SCAM.jpg',
      ),
    ],
    loesungen: [
      'cazique',
      'kazike',
      'cazique of poyais',
      'kazike von poyais',
      'cacique'
    ],
    tipps: [
      'Vergrößere den Schein links unten, unter „By order of his Highness“.',
      'So nannte man in Mittelamerika einen Häuptling. Das Wort beginnt mit C '
          'und endet auf QUE.',
    ],
    aufloesung: 'Auf dem Schein steht „Gregor, Cazique of Poyais“.',
    titel: 'Poyais: das Land, das einer erfand',
    zeit: '1821 bis 1837',
    kurz: 'Ein Schotte verkaufte Grundstücke, Anleihen und Uniformen für einen '
        'Staat, den es nicht gab.',
    erzaehlt:
        'Poyais liege in Mittelamerika, habe fruchtbaren Boden, freundliche '
        'Einwohner und eine Hauptstadt mit Theater, Dom und königlichem Palast.',
    belegt:
        'Gregor MacGregor hatte alles erfunden. Rund 250 Menschen wanderten '
        '1822 und 1823 aus. Mehr als die Hälfte von ihnen starb.',
    abschnitte: [
      AktenAbschnitt(
        'Ein Reiseführer als Köder',
        '1822 erschien ein dickes Buch über die Küste mit Angaben zu Boden, '
            'Ernten und Häfen. Als Verfasser steht dort Thomas Strangeways, '
            '„Adjutant Seiner Hoheit Gregor“. Wer das Buch las, hielt das Land '
            'für echt. MacGregor gab dazu eigenes Geld aus. Siedler tauschten '
            'ihre Ersparnisse dagegen ein.',
      ),
      AktenAbschnitt(
        'Die Ankunft',
        'Am 22. März 1823 landete das Schiff Kennersley Castle. James Hastie, ein '
            'Säger aus Schottland, war mit seiner Familie an Bord. Er schrieb: '
            'Sie fanden weder Stadt noch Häuser, nur einige frühere Siedler in '
            'Zelten und Hütten. In der Regenzeit kamen Fieber und Hunger. Der '
            'König der Küste erklärte, er habe MacGregor das Land nie so '
            'überlassen.',
      ),
      AktenAbschnitt(
        'Ohne Strafe',
        'MacGregor versuchte dasselbe in Frankreich. 1826 stand er in Paris vor '
            'Gericht und wurde freigesprochen. Manche Überlebende verteidigten '
            'ihn sogar: Schuld seien seine Helfer. Er starb 1845 in Caracas und '
            'bekam ein Begräbnis mit militärischen Ehren.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'James Hastie: Reise nach Poyais, 1823',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/narrativeofvoyag00hast',
        manifest:
            'https://iiif.archive.org/iiif/3/narrativeofvoyag00hast/manifest.json',
        start: 13,
        satz:
            'Ein Überlebender erzählt, wie sie ankamen und vergeblich nach der '
            'Stadt suchten.',
      ),
      OriginalWerk(
        titel: 'Der Reiseführer für Siedler, 1822',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/sketchofmosquito00stra',
        manifest:
            'https://iiif.archive.org/iiif/3/sketchofmosquito00stra/manifest.json',
        start: 6,
        satz: 'Die Titelseite des Werbebuches. Auch hier steht der Titel, den '
            'MacGregor sich gab.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über Gregor MacGregor (englisch)',
          'https://en.wikipedia.org/wiki/Gregor_MacGregor'),
    ],
  ),
  VersiegelteAkte(
    id: 'mary_toft',
    welt: 'vorhang',
    zeichen: 'V 2',
    andeutung:
        'Der Leibarzt des Königs beschwört, was er gesehen hat. Ganz London '
        'spricht darüber, und ein Maler lacht.',
    raetsel:
        'Auf diesem Ausschnitt eines Spottbildes von 1726 laufen Tiere über '
        'den Boden. Welche sind es?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/toft_boden.webp',
        breite: 985,
        hoehe: 289,
        text:
            'Ausschnitt aus einem Kupferstich von 1726: viele kleine Tiere auf '
            'dem Boden',
        herkunft: 'Wikimedia Commons, William Hogarth, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Cunicularii_or_The_Wise_Men_of_Godliman_in_Consultation.jpg',
      ),
    ],
    loesungen: [
      'kaninchen',
      'hase',
      'hasen',
      'haeschen',
      'karnickel',
      'rabbits',
      'rabbit'
    ],
    tipps: [
      'Vergrößere das Bild und achte auf die Ohren.',
      'Sie leben in Bauten unter der Erde und werden oft mit Hasen verwechselt.',
    ],
    aufloesung: 'Es sind KANINCHEN. Das Bild verspottet die Ärzte, die daran '
        'glaubten.',
    titel: 'Mary Toft und die Geburt der Kaninchen',
    zeit: 'Herbst 1726',
    kurz: 'Eine Frau vom Land täuschte die Ärzte des englischen Königs.',
    erzaehlt: 'Mary Toft aus Godalming sei beim Arbeiten über ein Kaninchen '
        'erschrocken. Seitdem bringe sie Kaninchen zur Welt.',
    belegt:
        'Die Teile toter Tiere hatte man ihr vorher eingeführt. Am 7. Dezember '
        '1726 gestand sie es vor mehreren Zeugen.',
    abschnitte: [
      AktenAbschnitt(
        'Warum Fachleute darauf hereinfielen',
        'Damals glaubten viele, dass Schrecken einer Schwangeren das Kind formen '
            'können. Der Arzt John Howard holte selbst Tierteile hervor und '
            'schrieb an Kollegen. Nathaniel St. André, Wundarzt am Hof, hielt '
            'alles für echt und veröffentlichte einen Bericht. Cyriacus Ahlers, '
            'den der König ebenfalls schickte, blieb skeptisch.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/toft.webp',
            breite: 1100,
            hoehe: 816,
            text: 'Hogarths ganzes Spottbild: Die Gelehrten beraten sich',
            herkunft: 'Wikimedia Commons, William Hogarth, gemeinfrei',
            url:
                'https://commons.wikimedia.org/wiki/File:Cunicularii_or_The_Wise_Men_of_Godliman_in_Consultation.jpg',
          ),
        ],
      ),
      AktenAbschnitt(
        'Wie es aufflog',
        'In London stand sie unter Beobachtung, und nun geschah nichts mehr. Ein '
            'Pförtner gab zu, dass er ein Kaninchen ins Zimmer bringen sollte. '
            'Als der Arzt Richard Manningham mit einer schmerzhaften Operation '
            'drohte, gestand sie.',
      ),
      AktenAbschnitt(
        'Wer den Schaden trug',
        'Mary Toft kam ins Gefängnis und später ohne Anklage frei. In ihren '
            'ersten Aussagen nannte sie Menschen, die sie dazu gebracht hätten. '
            'St. André verlor seinen Ruf. Wer hier wen benutzte, ist bis heute '
            'nicht ganz klar.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'St. Andrés Bericht: Er glaubte daran, 1727',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/b30549620',
        manifest: 'https://iiif.archive.org/iiif/3/b30549620/manifest.json',
        start: 0,
        satz: 'Die Schrift des königlichen Wundarztes über die „ungewöhnliche '
            'Geburt von Kaninchen“.',
      ),
      OriginalWerk(
        titel: 'Manninghams Tagebuch: Er deckte es auf, 1726',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/b30375708',
        manifest: 'https://iiif.archive.org/iiif/3/b30375708/manifest.json',
        start: 2,
        satz: 'Was der Arzt Tag für Tag sah, mit dem Geständnis am Schluss.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über Mary Toft (englisch)',
          'https://en.wikipedia.org/wiki/Mary_Toft'),
    ],
  ),
  VersiegelteAkte(
    id: 'psalmanazar',
    welt: 'vorhang',
    zeichen: 'V 3',
    andeutung:
        'Ein Fremder erzählt Europa von seiner fernen Heimat. Er hat sogar '
        'ihr Alphabet dabei.',
    raetsel:
        'Dieses Wort ist in der Schrift des Fremden geschrieben, von rechts '
        'nach links. Nimm die großen Zeichen der Spalte „Figure“. Welche Stadt '
        'steht da?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/formosa_wort.webp',
        breite: 1148,
        hoehe: 230,
        text: 'Sechs Zeichen, zusammengesetzt aus der Tafel',
        herkunft: 'archive.org, Psalmanazar 1705, gemeinfrei',
        url: 'https://archive.org/details/historicalgeogra00psal',
      ),
      AktenBild(
        datei: 'versiegelt/formosa_tafel.webp',
        breite: 1150,
        hoehe: 1684,
        text:
            'Das Alphabet aus dem Buch: links der Buchstabe, rechts das Zeichen',
        herkunft: 'archive.org, Psalmanazar 1705, gemeinfrei',
        url: 'https://archive.org/details/historicalgeogra00psal',
      ),
    ],
    loesungen: ['london'],
    tipps: [
      'Fang ganz rechts an. Das erste Zeichen gehört zu „Lamdo“, also L. '
          'Zwei Zeichen kommen doppelt vor.',
      'Es ist die Hauptstadt, in der das Buch gedruckt wurde.',
    ],
    aufloesung: 'Von rechts nach links steht da LONDON.',
    titel: 'George Psalmanazar, der falsche Formosaner',
    zeit: '1703 bis 1763',
    kurz: 'Ein Franzose gab sich als Mann aus Taiwan aus und erfand Sprache, '
        'Schrift und Bräuche eines ganzen Volkes.',
    erzaehlt: 'Er sei der erste Mensch aus Formosa in Europa. Dort lebten die '
        'Vornehmen unter der Erde, deshalb sei seine Haut so hell.',
    belegt: 'Er stammte wohl aus Südfrankreich. Seinen echten Namen hat er nie '
        'verraten. 1706 gab er den Schwindel zu, ausführlich erst in einem Buch, '
        'das nach seinem Tod erschien.',
    abschnitte: [
      AktenAbschnitt(
        'Eine Heimat aus Papier',
        '1704 erschien sein Buch über Formosa, das heutige Taiwan. Er beschrieb '
            'Opfer, Kleider, Münzen und Häuser und zeigte ein Alphabet mit '
            'zwanzig Buchstaben. Er aß rohes Fleisch und schlief im Sitzen, '
            'damit man ihm glaubte.',
      ),
      AktenAbschnitt(
        'Vor den Gelehrten',
        'Die Royal Society, der Kreis der besten Forscher Englands, lud ihn ein. '
            'Der Astronom Edmond Halley stellte ihm Fragen. Jesuiten, die in der '
            'Gegend gewesen waren, widersprachen ihm. Doch viele Leser '
            'vertrauten ihm gerade deshalb, weil sie den Jesuiten misstrauten.',
      ),
      AktenAbschnitt(
        'Das zweite Leben',
        'Später schrieb er ernsthafte Texte über Religion. Der berühmte Gelehrte '
            'Samuel Johnson war sein Freund. Sein Fall zeigt, wie viel Arbeit in '
            'einer guten Lüge steckt, und dass eine Schrift noch keine Sprache '
            'beweist.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Psalmanazar: Beschreibung der Insel Formosa, 1705',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/historicalgeogra00psal',
        manifest:
            'https://iiif.archive.org/iiif/3/historicalgeogra00psal/manifest.json',
        start: 211,
        satz: 'Die Tafel mit dem erfundenen Alphabet. Blättere auch zu den '
            'Bildern von Kleidern und Schiffen.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über George Psalmanazar (englisch)',
          'https://en.wikipedia.org/wiki/George_Psalmanazar'),
    ],
  ),
  VersiegelteAkte(
    id: 'halsband',
    welt: 'vorhang',
    zeichen: 'V 4',
    andeutung: 'Ein Kardinal kauft das teuerste Schmuckstück seiner Zeit. Die '
        'Unterschrift auf dem Vertrag hat einen Fehler.',
    raetsel: 'So war der Kaufvertrag unterschrieben. Eine Königin unterschrieb '
        'aber nur mit ihrem Vornamen. Welche zwei Wörter sind zu viel?',
    raetselBilder: [
      AktenBild(
        datei: 'versiegelt/halsband_name.webp',
        breite: 1025,
        hoehe: 122,
        text: 'Die Unterschrift, nachgedruckt in einem Buch von 1881',
        herkunft: 'archive.org, Vizetelly 1881, gemeinfrei',
        url: 'https://archive.org/details/storyofdiamondne00vizerich',
      ),
    ],
    loesungen: ['de france', 'france', 'von frankreich', 'frankreich'],
    tipps: [
      'Marie-Antoinette war ihr Vorname. Was dahinter steht, gehört nicht dazu.',
      'Es sind die zwei Wörter für „von Frankreich“.',
    ],
    aufloesung: 'Zu viel ist DE FRANCE. Königinnen unterschrieben nur mit dem '
        'Taufnamen.',
    titel: 'Die Halsbandaffäre',
    zeit: '1785 und 1786',
    kurz:
        'Eine Betrügerin, ein eitler Kardinal und ein Halsband für 1,6 Millionen '
        'Livres.',
    erzaehlt:
        'Königin Marie-Antoinette habe den Schmuck heimlich bestellt und dann '
        'nicht bezahlt. So glaubten es viele in Paris.',
    belegt: 'Die Königin hatte den Kauf abgelehnt und wusste nichts davon. Die '
        'Gräfin de La Motte hatte ihre Briefe fälschen lassen. Die Steine wurden '
        'aus der Fassung gebrochen und verkauft.',
    abschnitte: [
      AktenAbschnitt(
        'Der Kardinal und seine Hoffnung',
        'Louis de Rohan war am Hof in Ungnade gefallen. Die Gräfin versprach ihm, '
            'die Gunst der Königin zurückzugewinnen. Dafür sollte er beim Kauf '
            'des Halsbandes helfen. Er bürgte, bekam den Schmuck und gab ihn der '
            'Gräfin.',
        bilder: [
          AktenBild(
            datei: 'versiegelt/halsband.webp',
            breite: 900,
            hoehe: 1299,
            text: 'Nachbildung des Halsbandes im Schloss Breteuil',
            herkunft: 'Wikimedia Commons, Foto Jebulon, gemeinfrei',
            url:
                'https://commons.wikimedia.org/wiki/File:Collier_reine_Breteuil.jpg',
          ),
        ],
      ),
      AktenAbschnitt(
        'Ein Blick des Königs',
        'Als die Juweliere ihr Geld wollten, flog alles auf. Ludwig XVI. hielt dem '
            'Kardinal den Brief hin. Jeder wisse doch, sagte er, dass Königinnen '
            'nur mit dem Taufnamen unterschreiben. Wie konnte ein Mann aus '
            'diesem Haus das übersehen?',
      ),
      AktenAbschnitt(
        'Warum die Wahrheit nicht half',
        'Das Gericht sprach den Kardinal frei. Die Gräfin wurde gebrandmarkt und '
            'eingesperrt. Trotzdem blieb der Verdacht an der Königin hängen, '
            'weil man ihr ein verschwenderisches Leben ohnehin zutraute. Wenige '
            'Jahre später begann die Revolution.',
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Henry Vizetelly: Die Geschichte des Halsbandes, 1881',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/storyofdiamondne00vizerich',
        manifest:
            'https://iiif.archive.org/iiif/3/storyofdiamondne00vizerich/manifest.json',
        start: 195,
        satz:
            'Der König stellt den Kardinal zur Rede und erklärt ihm den Fehler '
            'in der Unterschrift.',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia über die Halsbandaffäre',
          'https://de.wikipedia.org/wiki/Halsbandaff%C3%A4re'),
    ],
  ),
];
