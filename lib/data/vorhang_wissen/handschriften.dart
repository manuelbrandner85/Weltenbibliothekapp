// Chamber of manuscripts: complete scans of old books on magic, alchemy and
// the sky. The explained pages were looked at one by one.

import '../../services/original_werk.dart';
import 'original_eintrag.dart';

const _wiki = 'https://de.wikipedia.org/wiki/';
const _wikiEn = 'https://en.wikipedia.org/wiki/';
const _bodleian = 'https://iiif.bodleian.ox.ac.uk/iiif/';
const _bodObjekt = 'https://digital.bodleian.ox.ac.uk/objects/';
const _compendium = 'compendium-rarissimum-totius-artis-magicae-'
    'sistematisatae-per-celeberrimos-artis-hujus_202402';

final handschriften = <OriginalEintrag>[
  OriginalEintrag(
    id: 'splendor_solis',
    titel: 'Splendor Solis',
    kurz: 'Der Glanz der Sonne: Alchemie in 22 goldgerahmten Bildern',
    bild: 'wissen_vorhang/splendor.webp',
    bildText: 'König und Königin mit Sonne und Mond',
    erzaehlt: 'Wer die 22 Bilder richtig liest, soll den Weg zum Stein der '
        'Weisen kennen. Geschrieben haben soll sie Salomon Trismosin, ein '
        'angeblicher Lehrer des Paracelsus.',
    belegt: 'Die älteste bekannte Fassung entstand um 1532 bis 1535 und liegt '
        'in Berlin. Hier siehst du die Londoner Abschrift von etwa 1582. Der '
        'Text ist deutsch. „Salomon Trismosin“ gilt als erfundener Name. Die '
        'Bilder erzählen, wie ein König stirbt und verwandelt wiederkehrt. '
        'Alchemisten beschrieben so ihre Arbeit im Labor.',
    werke: [
      OriginalWerk(
        titel: 'Splendor Solis',
        herkunft: 'Internet Archive, Harley MS 3469 der British Library',
        url: archivSeite('splendor-solis_202306'),
        manifest: archivManifest('splendor-solis_202306'),
        start: 10,
        satz: 'Alchemistische Bilderhandschrift in deutscher Sprache, um 1582.',
        erklaerungen: const {
          10: 'Das erste große Bild zeigt ein Wappen mit Sonnen. Es steht am '
              'Anfang wie ein Schild vor dem ganzen Werk.',
          14: 'Ein Gelehrter hält eine Glasflasche. Im Spruchband fordert er '
              'auf, die Natur der vier Elemente zu suchen.',
          20: 'Ein Ritter steht auf zwei Brunnen. Sein Schild sagt: Macht aus '
              'zwei Wassern eins.',
          26: 'König und Königin begegnen sich. Er gehört zur Sonne, sie zum '
              'Mond. In der Alchemie stehen beide für Gegensätze, die sich '
              'verbinden sollen.',
          33: 'Bergleute graben im Berg. Das Werk beginnt beim rohen Erz.',
          36: 'Ein Mann steigt auf einer Leiter in den Baum, oben fliegen '
              'Vögel auf. Unten im Bad sitzen nackte Frauen.',
          39: 'Vorn steht ein junger König, hinten ist einer im Wasser. Das '
              'Alte vergeht, damit Neues entsteht.',
          42: 'Eine dunkle Gestalt mit roten Gliedern steigt aus dem Schlamm. '
              'Eine gekrönte Frau mit Flügeln hält ihr ein rotes Gewand hin.',
          45: 'Ein Wesen mit zwei Köpfen und zwei verschiedenen Flügeln. Es '
              'vereint Mann und Frau in einem Körper.',
          47: 'Ein zerteilter Körper. Gemeint ist kein Verbrechen, sondern das '
              'Zerlegen eines Stoffes in seine Teile.',
          49: 'Ein Mann sitzt im heißen Bad, auf seinem Kopf ein weißer Vogel. '
              'Ein Helfer schürt das Feuer.',
          52: 'Hier beginnt die Reihe der sieben Glasflaschen. Zu jeder gehört '
              'ein Planet, unten geht das Leben der Menschen weiter.',
          67: 'Eine dunkle Sonne steht über einem kahlen Land. Sie steht für '
              'die schwarze Phase des Werks.',
          69: 'Spielende Kinder. Die schwere Arbeit ist getan, der Rest gilt '
              'als Kinderspiel.',
          71: 'Frauen waschen Wäsche. Auch der Stoff wird so lange gewaschen, '
              'bis er rein ist.',
          73: 'Die rote Sonne über der Stadt ist das letzte Bild. Rot ist in '
              'der Alchemie die Farbe der Vollendung.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Splendor solis', '${_wiki}Splendor_solis'),
      ('Wikipedia, Splendor Solis (englisch)', '${_wikiEn}Splendor_Solis'),
    ],
  ),
  OriginalEintrag(
    id: 'codex_gigas',
    titel: 'Codex Gigas, die Teufelsbibel',
    kurz: '75 Kilo schwer, mit einem ganzseitigen Teufel',
    bild: 'wissen_vorhang/gigas.webp',
    bildText: 'Das berühmte Teufelsbild des Codex Gigas',
    erzaehlt: 'Ein Mönch sollte zur Strafe sterben. Er versprach, in einer '
        'einzigen Nacht ein Buch mit allem Wissen zu schreiben. Als er es '
        'nicht schaffte, half ihm der Teufel. Zum Dank malte er ihn ins Buch.',
    belegt: 'Das Buch entstand zwischen 1204 und 1230 in Böhmen, der '
        'Überlieferung nach im Kloster Podlažice. Es ist 92 Zentimeter hoch, '
        '50 breit und 22 dick. Von 320 Blättern fehlen zwölf, niemand weiß '
        'warum. Fachleute schätzen mehr als 20 Jahre Arbeit. Die Schrift ist '
        'so gleichmäßig, dass wohl ein einziger Mensch alles schrieb. Seit '
        '1649 liegt das Buch in Stockholm. Beim Schlossbrand 1697 warf man es '
        'zur Rettung aus dem Fenster.',
    werke: [
      OriginalWerk(
        titel: 'Codex Gigas',
        herkunft: 'Internet Archive, Original in der Königlichen Bibliothek '
            'Stockholm',
        url: archivSeite('CodexGigasDevils.Bible'),
        manifest: archivManifest('CodexGigasDevils.Bible'),
        start: 563,
        satz: 'Lateinische Handschrift aus Böhmen, 13. Jahrhundert.',
        erklaerungen: const {
          562: 'Die himmlische Stadt: viele Türme, kein Mensch. Sie steht dem '
              'Teufel genau gegenüber. Wer das Buch hier aufschlägt, sieht '
              'Himmel und Hölle nebeneinander.',
          563: 'Der Teufel füllt allein die ganze Seite, mit Hörnern und '
              'Krallen. Für eine Bibel dieser Zeit ist das höchst '
              'ungewöhnlich.',
          594: 'Kalenderblatt für den Januar mit Festtagen und Namen.',
          595: 'Kalenderblatt für den Februar.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Codex Gigas', '${_wiki}Codex_Gigas'),
      ('Wikipedia, Codex Gigas (englisch)', '${_wikiEn}Codex_Gigas'),
    ],
  ),
  const OriginalEintrag(
    id: 'kitab_al_bulhan',
    titel: 'Das Buch der Wunder',
    kurz: 'Könige der Dschinn, Tierkreis und ein Alptraum aus Bagdad',
    bild: '${_bodleian}image/a6b94e9e-5b5b-4fe9-820d-205969ef7008'
        '/full/640,/0/default.jpg',
    bildText: 'Ein König der Dschinn mit seinen Helfern',
    erzaehlt: 'Geisterkönige herrschen über die Dschinn. Mit dem richtigen '
        'Siegel sollen sie gehorchen.',
    belegt: 'Der Hauptteil des Kitab al-Bulhan entstand um 1399, '
        'wahrscheinlich in Bagdad. Er sammelt, was damals als wissenswert '
        'galt: Tierkreis, Planeten, Mondhäuser, berühmte Bauten, Propheten, '
        'Dschinn und Dämonen. Neben vielen Gestalten stehen Siegel, '
        'Buchstaben und Zahlen. Das Buch gehört zur islamischen Literatur '
        'über die Wunder der Welt.',
    werke: [
      OriginalWerk(
        titel: 'Kitab al-Bulhan',
        herkunft: '© Bodleian Libraries, University of Oxford, MS. Bodl. Or. '
            '133, CC BY-NC 4.0',
        url: '${_bodObjekt}5c9da286-6a02-406c-b990-0896b8ddbbb0/',
        manifest: '${_bodleian}manifest/'
            '5c9da286-6a02-406c-b990-0896b8ddbbb0.json',
        start: 66,
        satz: 'Arabische Bilderhandschrift, um 1399.',
        erklaerungen: {
          9: 'Der Widder mit seinem Planeten Mars.',
          19: 'Der Krebs, eines der zwölf Tierkreisbilder.',
          23: 'Der Löwe.',
          35: 'Der Skorpion.',
          60: 'Der Alptraum: Ein dunkles Wesen stürzt sich kopfüber auf einen '
              'Schlafenden. Heute kennen wir das Gefühl als Schlaflähmung. '
              'Viele Völker erklärten es mit einem Dämon auf der Brust.',
          66: 'Ein König der Dschinn auf einem Löwen. Die Zeichen gehören zu '
              'seinem Siegel.',
          67: 'Der rote König der Dschinn sitzt mit gekreuzten Beinen zwischen '
              'seinen Helfern.',
          75: 'Die Bäder von Tiberias. Das Buch zeigt nicht nur Geister, '
              'sondern auch berühmte Bauwerke.',
          76: 'Ein Leuchtturm als Wunder der Baukunst.',
          87: 'Der sagenhafte Baum, an dem Menschen als Früchte wachsen.',
        },
      ),
    ],
    quellen: [
      ('Wikipedia, Book of Wonders (englisch)', '${_wikiEn}Book_of_Wonders'),
      ('Wikipedia, Schlafparalyse', '${_wiki}Schlafparalyse'),
    ],
  ),
  OriginalEintrag(
    id: 'clavicula_salomonis',
    titel: 'Schlüssel Salomos',
    kurz: 'Das bekannteste Zauberbuch Europas mit seinen Siegeln',
    bild: 'wissen_vorhang/clavicula.webp',
    bildText: 'Siegel aus dem Schlüssel Salomos',
    erzaehlt: 'König Salomo selbst soll das Buch geschrieben haben. Seine '
        'Siegel sollen Geister rufen und bannen.',
    belegt: 'Mit dem biblischen Salomo hat das Buch nichts zu tun. Es entstand '
        'wohl im 14. oder 15. Jahrhundert in Italien. Die Abschriften '
        'weichen voneinander ab. Die bekannteste Druckfassung gab Samuel '
        'Liddell MacGregor Mathers 1889 in London heraus. Er war einer der '
        'Gründer des Golden Dawn.',
    werke: [
      OriginalWerk(
        titel: 'The Key of Solomon the King, 1889',
        herkunft: 'Internet Archive, Wellcome Library, gemeinfrei',
        url: archivSeite('b24884431'),
        manifest: archivManifest('b24884431'),
        start: 8,
        satz: 'Englische Ausgabe von S. L. MacGregor Mathers.',
        erklaerungen: const {
          8: 'Das Titelblatt der Ausgabe von 1889.',
          21: 'Eine Tafel ordnet jeder Stunde des Tages einen Planeten zu. '
              'Danach richtete man den Zeitpunkt eines Rituals.',
          76: 'Pentakel sind runde Siegel mit Buchstaben und Bibelversen. '
              'Jedes gehört zu einem Planeten.',
          85: 'Weitere Pentakel. Achte darauf, wie oft sich Kreis und Stern '
              'wiederholen.',
        },
      ),
      OriginalWerk(
        titel: 'Hebräische Fassung, 1914',
        herkunft: 'Internet Archive, University of Toronto, gemeinfrei',
        url: archivSeite('sefermafteashelo00golluoft'),
        manifest: archivManifest('sefermafteashelo00golluoft'),
        start: 60,
        satz: 'Abbildung einer hebräischen Handschrift, 1914 in London in '
            '300 Stück gedruckt.',
      ),
    ],
    quellen: const [
      ('Wikipedia, Clavicula Salomonis', '${_wiki}Clavicula_Salomonis'),
      ('Wikipedia, Key of Solomon (englisch)', '${_wikiEn}Key_of_Solomon'),
    ],
    hinweis: 'Du liest hier ein Zeugnis der Geschichte. Dass die Rituale '
        'wirken, ist nicht belegt.',
  ),
  OriginalEintrag(
    id: 'aurora_consurgens',
    titel: 'Aurora consurgens',
    kurz: 'Die aufsteigende Morgenröte, voller rätselhafter Bilder',
    bild: 'https://iiif.archive.org/image/iiif/3/AuroraConsurgens%2F'
        'AuroraConsurgenszrichZentralbibliothekMs.Rh.172_jp2.zip%2F'
        'AuroraConsurgenszrichZentralbibliothekMs.Rh.172_jp2%2F'
        'AuroraConsurgenszrichZentralbibliothekMs.Rh.172_0021.jp2'
        '/full/640,/0/default.jpg',
    bildText: 'Sonne und Mond im Turnier',
    erzaehlt: 'Der Kirchenlehrer Thomas von Aquin soll diesen Text verfasst '
        'haben, geprägt von einer großen Vision vor seinem Tod.',
    belegt: 'Der Text stammt aus dem 15. Jahrhundert, um 1420. Dass ihn Thomas '
        'von Aquin schrieb, ist umstritten. Marie-Louise von Franz, eine '
        'Mitarbeiterin des Psychologen Carl Gustav Jung, gab das Buch heraus '
        'und hielt es für möglich. Eine der Handschriften liegt in Zürich. '
        'Sie ist voller farbiger Bilder.',
    werke: [
      OriginalWerk(
        titel: 'Aurora consurgens',
        herkunft: 'Internet Archive, Zentralbibliothek Zürich, Ms. Rh. 172, '
            'CC BY-NC-ND 3.0',
        url: archivSeite('AuroraConsurgens'),
        manifest: archivManifest('AuroraConsurgens'),
        start: 21,
        satz: 'Alchemistische Handschrift aus dem 15. Jahrhundert.',
        erklaerungen: const {
          6: 'Ein Haus, auf dem Dach viele blaue Vögel. Drinnen sitzt ein '
              'alter Weiser mit einer Tafel voller Zeichen. Besucher zeigen '
              'auf ihn.',
          21: 'Sonne und Mond reiten im Turnier gegeneinander. Ihr Kampf meint '
              'zwei Stoffe, die erst streiten und sich dann verbinden.',
          33: 'Ein Pfau am Glasgefäß. Sein buntes Gefieder steht für die '
              'Farben, die der Stoff beim Erhitzen zeigt.',
          41: 'Ein Drache.',
          59: 'Eine dunkle Gestalt mit Flügeln.',
          68: 'Eine geflügelte Gestalt mit einer Flasche, darin ein Vogel.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Aurora consurgens', '${_wiki}Aurora_consurgens'),
    ],
  ),
  const OriginalEintrag(
    id: 'ripley_rolle',
    titel: 'Die Ripley-Rolle',
    kurz: 'Eine Schriftrolle mit Drache, Kröte und zwei Löwen',
    bild: '${_bodleian}image/b03b3da3-21ed-4a23-8122-78c928b4f618'
        '/full/640,/0/default.jpg',
    bildText: 'Der Drache der Ripley-Rolle',
    erzaehlt: 'Der Alchemist George Ripley soll sein Geheimnis darin '
        'verschlüsselt haben. Man erzählte, er habe den Rittern auf Malta und '
        'Rhodos jedes Jahr 100.000 Pfund geschenkt.',
    belegt: 'George Ripley lebte von etwa 1415 bis 1490 und war Chorherr in '
        'England. Rund 23 solcher Rollen sind bekannt, alle gehen auf ein '
        'verlorenes Vorbild aus dem 15. Jahrhundert zurück. Dass Ripley die '
        'Bilder selbst entwarf, ist nicht belegt. Den Namen haben sie, weil '
        'auf einigen seine Verse stehen.',
    werke: [
      OriginalWerk(
        titel: 'Ripley-Rolle',
        herkunft: '© Bodleian Libraries, University of Oxford, MS. Bodl. Rolls '
            '1, CC BY-NC 4.0',
        url: '${_bodObjekt}7fb51741-f1f9-42cb-b72c-bf7c402c6be5/',
        manifest: '${_bodleian}manifest/'
            '7fb51741-f1f9-42cb-b72c-bf7c402c6be5.json',
        satz: 'Alchemistische Bildrolle aus England.',
        erklaerungen: {
          0: 'Oben hält eine Gestalt die große Flasche, in der alles '
              'geschieht.',
          1: 'Eine Kröte hängt über einem Rad aus vielen Kreisen. Sie gehört '
              'zu den Decknamen der Alchemisten.',
          3: 'Sonne und Mond über einem Baum.',
          4: 'Ein Becken mit Säulen.',
          5: 'Ein roter und ein grüner Löwe, zwei bekannte Decknamen für '
              'Stoffe im Labor.',
          6: 'Ein gekrönter Vogel auf der Kugel.',
          7: 'Sonne, Mondsichel und drei Kugeln.',
          8: 'Der Drache blutet.',
          9: 'Das Blut tropft auf drei dunkle Kugeln. Ganz unten steht ein '
              'Mann mit Stab.',
        },
      ),
    ],
    quellen: [
      ('Wikipedia, George Ripley (englisch)', '${_wikiEn}Ripley_Scroll'),
    ],
  ),
  OriginalEintrag(
    id: 'atalanta_fugiens',
    titel: 'Atalanta fugiens',
    kurz: 'Alchemie zum Anschauen, Lesen und Singen',
    bild: 'wissen_vorhang/atalanta.webp',
    bildText: 'Der grüne Löwe aus Atalanta fugiens',
    belegt: 'Das Buch von Michael Maier erschien 1617 in Oppenheim, hier '
        'siehst du den Druck von 1618. Es hat 50 Kapitel. Zu jedem gehören ein '
        'Kupferstich von Matthäus Merian, ein Gedicht und eine Fuge für drei '
        'Stimmen. Es gilt deshalb als frühes Werk, das Bild, Text und Musik '
        'verbindet.',
    werke: [
      OriginalWerk(
        titel: 'Atalanta fugiens',
        herkunft: 'Internet Archive, Getty Research Institute, gemeinfrei',
        url: archivSeite('atalantafugiensh00maie'),
        manifest: archivManifest('atalantafugiensh00maie'),
        start: 100,
        satz: 'Emblembuch von Michael Maier, Oppenheim 1618.',
        erklaerungen: const {
          23: 'Noten einer Fuge. Eine Stimme flieht wie Atalanta, eine folgt '
              'ihr wie Hippomenes, die dritte ist der Apfel, der sie aufhält.',
          100: 'Sinnbild 21: Ein Gelehrter zeichnet mit einem großen Zirkel '
              'Kreis, Quadrat und Dreieck um Mann und Frau. Wer das schafft, '
              'soll den Stein der Weisen haben.',
          164: 'Sinnbild 37: Der Löwe steht für den grünen Löwen, einen '
              'Decknamen der Alchemisten.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Atalanta fugiens (englisch)', '${_wikiEn}Atalanta_Fugiens'),
    ],
  ),
  OriginalEintrag(
    id: 'mutus_liber',
    titel: 'Mutus Liber, das stumme Buch',
    kurz: 'Eine Anleitung zur Alchemie fast ohne ein Wort',
    bild: 'wissen_vorhang/mutus.webp',
    bildText: 'Engel wecken mit Trompeten einen Schlafenden an der Leiter',
    erzaehlt: 'Das Buch soll das ganze große Werk zeigen. Wer es versteht, '
        'braucht keine Worte mehr.',
    belegt: 'Es erschien 1677 in La Rochelle. Nur wenige Dutzend wurden '
        'gedruckt, zwölf Originale sind in großen Bibliotheken bekannt. Als '
        'Verfasser gilt nach Forschungen von Jean Flouret Isaac Baulot. Ein '
        'Mann und eine Frau arbeiten darin gemeinsam am Ofen.',
    werke: [
      OriginalWerk(
        titel: 'Mutus Liber',
        herkunft: 'Internet Archive, La Rochelle 1677, gemeinfrei',
        url: archivSeite('b14557551_0002'),
        manifest: archivManifest('b14557551_0002'),
        start: 6,
        satz: 'Das stumme Buch der Alchemie, 1677.',
        erklaerungen: const {
          6: 'Ein Mensch schläft am Boden. Engel auf der Leiter wecken ihn mit '
              'Trompeten. Die Leiter erinnert an Jakobs Traum in der Bibel.',
          8: 'Oben halten Engel eine Flasche, unten sind Mann und Frau am '
              'Ofen.',
          10: 'Ein Bild in Kreisen mit dem Meeresgott Neptun. Außen stehen '
              'Sonne und Mond einander gegenüber.',
          12: 'Mann und Frau sammeln Tau von der Wiese, einen Grundstoff für '
              'ihr Werk.',
          14: 'Arbeit im Labor: gießen, erhitzen, auffangen.',
          34: 'Das letzte Bild. Eine Gestalt wird von Engeln emporgehoben, '
              'unten knien Mann und Frau. Die Leiter liegt am Boden.',
          36: 'Das Druckprivileg des Königs. Auch ein geheimnisvolles Buch '
              'brauchte eine Erlaubnis.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Mutus Liber (englisch)', '${_wikiEn}Mutus_Liber'),
    ],
  ),
  OriginalEintrag(
    id: 'abramelin',
    titel: 'Das Buch Abramelin',
    kurz: 'Buchstabenquadrate eines ägyptischen Magiers',
    bild: 'wissen_vorhang/abramelin.webp',
    bildText: 'Buchstabenquadrate aus der Handschrift',
    erzaehlt: 'Abraham von Worms trifft in der ägyptischen Wüste den Magier '
        'Abramelin. Der übergibt ihm sein geheimes Wissen. Abraham schreibt es '
        'für seinen Sohn Lamech auf.',
    belegt: 'Der Text nennt selbst das Jahr 1458 und ist wie ein langer Brief '
        'geschrieben. Erhalten sind jüngere Abschriften und ein deutscher '
        'Druck von 1725. Diese Handschrift entstand um 1750. Ob es Abraham und '
        'Abramelin gab, ist nicht belegt.',
    werke: [
      OriginalWerk(
        titel: 'Cabala Mystica',
        herkunft: 'Internet Archive, Handschrift um 1750, gemeinfrei',
        url: archivSeite('CabalaMysticaAegyptiorumEtPatriarcharum-1750'),
        manifest:
            archivManifest('CabalaMysticaAegyptiorumEtPatriarcharum-1750'),
        start: 385,
        satz: 'Handschrift des Buches Abramelin, um 1750.',
        erklaerungen: const {
          385: 'Hier stehen die Buchstabenquadrate. Versuche, ein Wort '
              'waagerecht und senkrecht zu lesen.',
        },
      ),
    ],
    quellen: const [
      (
        'Wikipedia, The Book of Abramelin (englisch)',
        '${_wikiEn}The_Book_of_Abramelin'
      ),
    ],
  ),
  OriginalEintrag(
    id: 'compendium_daemonen',
    titel: 'Compendium der Dämonen',
    kurz: 'Teufelsbilder mit der Aufschrift „Rühr mich nicht an“',
    bild: 'wissen_vorhang/compendium.webp',
    bildText: 'Magischer Kreis aus dem Compendium rarissimum',
    erzaehlt: 'Auf dem Titel steht das Jahr 1057. Das Buch soll uraltes '
        'Geheimwissen enthalten.',
    belegt: 'Die Handschrift entstand um 1775. Die Jahreszahl 1057 auf dem '
        'Titel stimmt also nicht. Dort steht auch „Noli me tangere“, auf '
        'Deutsch: Rühr mich nicht an. So wirkte das Buch älter und '
        'gefährlicher.',
    werke: [
      OriginalWerk(
        titel: 'Compendium rarissimum totius Artis Magicae',
        herkunft: 'Internet Archive, um 1775, gemeinfrei',
        url: archivSeite(_compendium),
        manifest: archivManifest(_compendium),
        start: 5,
        satz: 'Bilderhandschrift über Dämonen und Beschwörung, um 1775.',
        erklaerungen: const {
          5: 'Das Titelblatt mit zwei Skeletten, der Jahreszahl 1057 und der '
              'Warnung „Noli me tangere“.',
          9: 'Eine Tafel mit geheimen Schriftzeichen.',
          13: 'Hände mit eingezeichneten Symbolen.',
          17: 'Ein magischer Kreis. Er sollte den Beschwörer schützen.',
          29: 'Ein gehörnter Teufel, wie man ihn sich im 18. Jahrhundert '
              'ausmalte.',
          57: 'Ein Beschwörer steht in seinem Kreis.',
          85: 'Der Höllenhund Cerberus mit drei Köpfen.',
        },
      ),
    ],
    quellen: [
      (
        'Internet Archive, Beschreibung der Handschrift',
        archivSeite(_compendium)
      ),
    ],
    hinweis: 'Einige Bilder sind drastisch und nichts für Kinder.',
  ),
  OriginalEintrag(
    id: 'hoellenzwang',
    titel: 'Doktor Fausts Höllenzwang',
    kurz: 'Das Zauberbuch, mit dem Faust den Teufel gezwungen haben soll',
    bild: 'wissen_vorhang/faust.webp',
    bildText: 'Magischer Kreis aus Fausts Höllenzwang',
    erzaehlt: 'Johann Faust soll mit diesen Formeln Dämonen gezwungen haben, '
        'seine Wünsche zu erfüllen.',
    belegt: 'Solche Bücher behaupten oft, uralt zu sein. Die meisten '
        'entstanden aber im 17., 18. oder 19. Jahrhundert. Sie mischen '
        'ältere Texte, Siegel und absichtlich unverständliche Sprüche. Diese '
        'Ausgabe wurde 1849 gedruckt.',
    werke: [
      OriginalWerk(
        titel: 'Doktor Fausts Höllenzwang',
        herkunft: 'Internet Archive, Bayerische Staatsbibliothek, 1849, '
            'gemeinfrei',
        url: archivSeite('10132958bsb'),
        manifest: archivManifest('10132958bsb'),
        start: 2,
        satz: 'Druck von 1849 mit älteren Zaubertexten.',
        erklaerungen: const {
          2: 'Das Titelblatt.',
          16: 'Ein magischer Kreis. Von innen sollte der Beschwörer sprechen.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Höllenzwang', '${_wiki}H%C3%B6llenzwang'),
    ],
  ),
  OriginalEintrag(
    id: 'fludd_kosmos',
    titel: 'Fludd: Geschichte beider Welten',
    kurz: 'Der ganze Kosmos in Kupferstichen von 1617',
    bild: 'wissen_vorhang/fludd.webp',
    bildText: 'Gott als Dreieck um die Kreise der Welt',
    belegt: 'Der englische Arzt Robert Fludd wollte alles in einem Bild '
        'zeigen: die große Welt, also den Kosmos, und die kleine Welt, also '
        'den Menschen. Was die Sonne für die Erde ist, war für ihn das Herz '
        'für den Menschen.',
    werke: [
      OriginalWerk(
        titel: 'Utriusque cosmi historia',
        herkunft: 'Internet Archive, Getty Research Institute, gemeinfrei',
        url: archivSeite('utriusquecosmima01flud'),
        manifest: archivManifest('utriusquecosmima01flud'),
        start: 27,
        satz: 'Robert Fludds Weltbild in Bildern, Oppenheim 1617.',
        erklaerungen: const {
          27: 'Im Dreieck steht dreimal „Deus“, also Gott. Er umschließt die '
              'Himmel, die sich wie Schalen um die Mitte legen.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Robert Fludd (englisch)', '${_wikiEn}Robert_Fludd'),
    ],
  ),
  OriginalEintrag(
    id: 'uranometria',
    titel: 'Uranometria',
    kurz: 'Der Himmelsatlas von 1603, dessen Sternnamen noch gelten',
    bild: 'wissen_vorhang/uranometria.webp',
    bildText: 'Das Sternbild Hase in der Uranometria',
    belegt: 'Der Jurist und Sternforscher Johann Bayer brachte 1603 in '
        'Augsburg diesen Himmelsatlas heraus. Er gab den Sternen griechische '
        'und lateinische Buchstaben, die bis heute benutzt werden. Der '
        'Augsburger Rat schenkte ihm dafür 150 Gulden. Das Werk enthält 51 '
        'Sternkarten.',
    werke: [
      OriginalWerk(
        titel: 'Uranometria',
        herkunft: 'Internet Archive, Augsburg 1603, gemeinfrei',
        url: archivSeite('uranometria-omnium-asterismorum-continens-schemata'),
        manifest: archivManifest(
            'uranometria-omnium-asterismorum-continens-schemata'),
        start: 4,
        satz: 'Himmelsatlas von Johann Bayer.',
        erklaerungen: const {
          4: 'Das Titelblatt.',
          60: 'Der Delfin.',
          120: 'Der Hase. Neben den Sternen stehen die Buchstaben, die Bayer '
              'einführte.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Uranometria', '${_wiki}Uranometria'),
    ],
  ),
  const OriginalEintrag(
    id: 'pal_lat_1370',
    titel: 'Das Sternbuch aus Heidelberg',
    kurz: 'Tierkreis, Sternbilder und Kometen, heute im Vatikan',
    bild: 'https://digi.vatlib.it/iiifimage/MSS_Pal.lat.1370/'
        'Pal.lat.1370_0208_fa_0091v.jp2/full/640,/0/default.jpg',
    bildText: 'Zwei Bilder aus der Reihe der Sternbilder',
    belegt: 'Die Handschrift gehörte zur Bibliotheca Palatina in Heidelberg. '
        '1622 eroberten Truppen der katholischen Liga die Stadt. 3.600 '
        'Handschriften und 13.000 Drucke kamen als Beute nach Rom, auf dem '
        'Rücken von 200 Maultieren über die Alpen. Dieses Buch zeigt '
        'Tierkreis, Sternbilder und Kometen.',
    werke: [
      OriginalWerk(
        titel: 'Pal. lat. 1370',
        herkunft: '© Biblioteca Apostolica Vaticana',
        url: 'https://digi.vatlib.it/view/MSS_Pal.lat.1370',
        manifest: 'https://digi.vatlib.it/iiif/MSS_Pal.lat.1370/manifest.json',
        start: 184,
        satz: 'Sternkunde aus der Bibliotheca Palatina.',
        erklaerungen: {
          184: 'Hier beginnen die Bilder des Tierkreises in runden Feldern.',
          206: 'Hier beginnen die Bilder der Sternbilder.',
          226: 'Ein Gelehrter sitzt am Pult, darüber die Sonne.',
          275: 'Kometen: Zu jeder Art gehört eine eigene Figur mit Zeichen.',
        },
      ),
    ],
    quellen: [
      ('Wikipedia, Bibliotheca Palatina', '${_wiki}Bibliotheca_Palatina'),
    ],
  ),
];
