// Protocols of the supernatural: what researchers wrote down in seances and
// haunted houses, as original pages. The big volumes of the Society for
// Psychical Research and of Schrenck-Notzing are in the archive of the ghost
// area already.

import '../../services/original_werk.dart';
import 'original_eintrag.dart';

const _wikiEn = 'https://en.wikipedia.org/wiki/';
const _kalt = '1922PriceColdLightOnSpiritualisticPhenomena';
const _lithobolia = 'per_witchcraft-in-europe-and-america_lithobolia-or-the-'
    'stone_chamberlayne-richard-f_1698_210';
const _borley = 'TheMostHauntedHouseInEnglandByHarryPrice';

final protokolle = <OriginalEintrag>[
  OriginalEintrag(
    id: 'crookes',
    titel: 'William Crookes prüft die Geister',
    kurz: 'Ein großer Chemiker misst mit Waage und Käfig',
    bild: 'wissen_vorhang/crookes.webp',
    bildText: 'Das Akkordeon im Käfig, Versuch mit dem Medium D. D. Home',
    erzaehlt: 'Ein Akkordeon spielt in einem Käfig, ohne dass jemand die '
        'Tasten drückt. Ein Geist namens Katie King geht durch das Zimmer und '
        'lässt sich fotografieren.',
    belegt: 'William Crookes war ein angesehener Chemiker. Von 1870 bis 1874 '
        'untersuchte er bekannte Medien und hielt die Erscheinungen für echt. '
        'Andere Forscher widersprachen: Florence Cook, das Medium hinter Katie '
        'King, wurde mehrmals beim Betrug ertappt. Auch Anna Eva Fay gab '
        'später zu, mit Tricks gearbeitet zu haben. Seine Protokolle zeigen, '
        'wie auch ein guter Beobachter getäuscht werden kann.',
    werke: [
      OriginalWerk(
        titel: 'Researches in the Phenomena of Spiritualism',
        herkunft: 'Internet Archive, London 1874, gemeinfrei',
        url: archivSeite('researchesinphen00croo'),
        manifest: archivManifest('researchesinphen00croo'),
        start: 15,
        satz: 'Die Versuchsberichte von William Crookes.',
        erklaerungen: const {
          12: 'Hier beginnt der Bericht vom 1. Juli 1871 über eine „neue '
              'Kraft“.',
          15: 'Das Medium D. D. Home hält ein Akkordeon mit einer Hand in '
              'einen Käfig unter dem Tisch. Beobachter halten seine Füße '
              'fest.',
          37: 'Ein Brett hängt an einer Federwaage. Sie soll anzeigen, ob eine '
              'unsichtbare Kraft darauf drückt.',
          84: 'Die Notizen aus den Jahren 1870 bis 1873.',
          108: 'Crookes beschreibt Katie King beim Licht einer Phosphorlampe.',
          111: 'Das letzte Erscheinen der Katie King. Crookes fotografiert sie '
              'mit elektrischem Licht.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, William Crookes (englisch)', '${_wikiEn}William_Crookes'),
    ],
  ),
  OriginalEintrag(
    id: 'price_hope',
    titel: 'Die Falle für den Geisterfotografen',
    kurz: 'Harry Price markiert heimlich die Fotoplatten',
    bild: 'wissen_vorhang/price_hope.webp',
    bildText: 'Protokollseite zu den markierten Platten',
    erzaehlt: 'Auf den Fotos von William Hope erschienen neben Trauernden die '
        'Gesichter ihrer Toten.',
    belegt: 'Am 24. Februar 1922 besuchte Harry Price Hope in London. Die '
        'Fotoplatten waren vorher heimlich mit Röntgenstrahlen '
        'gekennzeichnet worden. Auf dem Bild mit dem Geist fehlte das Zeichen. '
        'Price schloss daraus, dass Hope die Platte vertauscht hatte. Hopes '
        'Anhänger verteidigten ihn trotzdem weiter.',
    werke: [
      OriginalWerk(
        titel: 'Cold Light on Spiritualistic Phenomena',
        herkunft: 'Internet Archive, London 1922',
        url: archivSeite(_kalt),
        manifest: archivManifest(_kalt),
        start: 3,
        satz: 'Das ganze Protokoll auf wenigen Seiten.',
        erklaerungen: const {
          3: 'Price bemüht sich lange um eine Sitzung und wird mehrmals '
              'abgewiesen.',
          14: 'Nach der Sitzung bringt Price die Platten sofort zu einem '
              'Fotografen, der als Zeuge dient.',
          16: 'Das Fazit. Die Autoren fordern Prüfer, die etwas von '
              'Fotografie und Zauberkunst verstehen.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Harry Price (englisch)', '${_wikiEn}Harry_Price'),
    ],
  ),
  OriginalEintrag(
    id: 'borley',
    titel: 'Borley: die Akte des Spukhauses',
    kurz: 'Anweisungen für Beobachter und das berühmte Buch',
    bild: 'wissen_vorhang/borley_haus.webp',
    bildText: 'Seite aus dem Buch über das Pfarrhaus von Borley',
    erzaehlt: 'Eine Nonne geht im Garten um, Glocken läuten, Steine fliegen, '
        'an den Wänden stehen Bitten um Hilfe. Harry Price nannte es das '
        'Haus, in dem es in England am meisten spukt.',
    belegt: 'Am 10. Juni 1929 kam der erste Zeitungsreporter. 1937 mietete '
        'Price das Haus und ließ freiwillige Beobachter wachen. Für sie '
        'schrieb er ein kleines blaues Heft mit Regeln. 1939 brannte das Haus '
        'ab, 1944 wurde es abgerissen. 1956 prüfte die Society for Psychical '
        'Research alles noch einmal. Sie fand für vieles natürliche Ursachen '
        'wie Ratten und Hall und hielt manches für gemacht.',
    werke: [
      OriginalWerk(
        titel: 'Das blaue Heft für Beobachter, 1937',
        herkunft: 'Internet Archive, Harry Price 1937',
        url: archivSeite('borley-blue-book'),
        manifest: archivManifest('borley-blue-book'),
        start: 2,
        satz: 'Regeln für die Nachtwache im Spukhaus.',
      ),
      OriginalWerk(
        titel: 'Das Buch über das Spukhaus, 1940',
        herkunft: 'Internet Archive, Harry Price 1940',
        url: archivSeite(_borley),
        manifest: archivManifest(_borley),
        start: 9,
        satz: 'Das Buch, das Borley berühmt machte.',
      ),
    ],
    quellen: const [
      ('Wikipedia, Borley Rectory (englisch)', '${_wikiEn}Borley_Rectory'),
    ],
  ),
  OriginalEintrag(
    id: 'schrenck',
    titel: 'Das Gesicht aus der Zeitschrift',
    kurz: 'Schrenck-Notzing verteidigt seine Fotos, Bild neben Bild',
    bild: 'wissen_vorhang/schrenck.webp',
    bildText: 'Titelbild der Zeitschrift neben der Aufnahme aus der Sitzung',
    erzaehlt: 'Aus dem Medium Eva C. sollen Gesichter aus einem unbekannten '
        'Stoff gewachsen sein.',
    belegt: 'Der Münchner Arzt Albert von Schrenck-Notzing veröffentlichte '
        '1914 viele Fotos. Kritiker erkannten darin Titelbilder der '
        'Zeitschrift Le Miroir. In diesem Buch antwortet er und druckt beide '
        'Bilder nebeneinander. So kannst du selbst vergleichen.',
    werke: [
      OriginalWerk(
        titel: 'Der Kampf um die Materialisations-Phänomene',
        herkunft: 'Internet Archive, München 1914, gemeinfrei',
        url: archivSeite('derkampfumdiemat00schr'),
        manifest: archivManifest('derkampfumdiemat00schr'),
        start: 104,
        satz: 'Vergleiche die Gesichter selbst.',
        erklaerungen: const {
          28: 'Ein Nachbau aus dünner Haut. So prüfte man, ob ein Medium den '
              'Stoff verschluckt haben könnte.',
          100: 'Hier geht es um die Schriftzüge der Zeitschrift, die auf einem '
              'Foto zu sehen sind.',
          104: 'Links das Titelbild vom 4. August 1912, rechts die Aufnahme '
              'aus der Sitzung. Vergleiche Nase, Augen und Haare.',
          123: 'Eine Aufnahme vom 19. Januar 1913.',
          138: 'Bildtafel mit einer Aufnahme vom Januar 1914.',
        },
      ),
    ],
    quellen: const [
      (
        'Wikipedia, Albert von Schrenck-Notzing (englisch)',
        '${_wikiEn}Albert_von_Schrenck-Notzing'
      ),
    ],
  ),
  OriginalEintrag(
    id: 'geley',
    titel: 'Geisterhände aus Wachs',
    kurz: 'Die Gipsabgüsse aus den Sitzungen mit Franek Kluski',
    bild: 'wissen_vorhang/geley.webp',
    bildText: 'Gipsabguss einer Hand aus dem Buch von Geley',
    erzaehlt: 'Geister tauchten ihre Hände in warmes Wachs. Dann lösten sie '
        'sich auf, und die dünne Hülle blieb leer zurück. Kein Mensch könnte '
        'seine Hand so herausziehen.',
    belegt: 'Der französische Arzt Gustave Geley beschrieb vierzehn Sitzungen '
        'vom 8. November bis 31. Dezember 1920 in Paris. Kritiker bemängeln, '
        'dass Betrug nicht ausgeschlossen war. Später zeigten Versuche, dass '
        'ein lebender Mensch seine Hand durchaus aus einer solchen Form '
        'ziehen kann.',
    werke: [
      OriginalWerk(
        titel: 'Materialisations-Experimente mit M. Franek-Kluski',
        herkunft: 'Internet Archive, deutsche Ausgabe 1922, gemeinfrei',
        url: archivSeite('materialisations00gele'),
        manifest: archivManifest('materialisations00gele'),
        start: 77,
        satz: 'Protokolle und Bildtafeln in deutscher Sprache.',
        erklaerungen: const {
          33: 'So stellte Geley die Gliedmaßen fest: durch Sehen, Berühren und '
              'Abgießen. Das Licht war dabei nur schwach.',
          77: 'Abguss einer Hand, Innenseite.',
          81: 'Ein weiterer Abguss von der Innenseite.',
          84: 'Der Rücken der Hand. Man erkennt Falten in der Haut.',
        },
      ),
    ],
    quellen: const [
      ('Wikipedia, Franek Kluski (englisch)', '${_wikiEn}Franek_Kluski'),
    ],
  ),
  OriginalEintrag(
    id: 'lithobolia',
    titel: 'Der Steine werfende Teufel',
    kurz: 'Ein Augenzeuge berichtet 1698 von einem Spuk in Neuengland',
    bild: 'wissen_vorhang/lithobolia.webp',
    bildText: 'Titelblatt der Schrift Lithobolia',
    erzaehlt:
        'Ein Vierteljahr lang flogen Steine auf ein Haus, von einer unsichtbaren '
        'Hand geworfen.',
    belegt: 'Richard Chamberlain wohnte selbst in dem Haus in New Hampshire '
        'und schrieb auf, was er sah. Die Schrift erschien 1698 in London. '
        'Was die Steine warf, klärt sie nicht. Es ist einer der ältesten '
        'gedruckten Berichte dieser Art aus Amerika.',
    werke: [
      OriginalWerk(
        titel: 'Lithobolia, 1698',
        herkunft: 'Internet Archive, London 1698, gemeinfrei',
        url: archivSeite(_lithobolia),
        manifest: archivManifest(_lithobolia),
        satz: 'Ein dünnes Heft in englischer Sprache.',
        erklaerungen: const {
          0: 'Das Titelblatt: Steine, Ziegel, Hämmer und Eisenstangen, '
              'geworfen von einer unsichtbaren Hand. Der Verfasser nennt sich '
              'nur R. C. und Augenzeuge.',
          6: 'Der Bericht beginnt. Verdächtigt wird eine alte Nachbarin. Sie '
              'stritt mit dem Hausherrn um ein Stück Land.',
          13: 'Die Namen der Zeugen. Darunter sind der Gouverneur von West '
              'Jersey und der Vize-Gouverneur von Rhode Island.',
        },
      ),
    ],
    quellen: [
      ('Internet Archive, Scan', archivSeite(_lithobolia)),
    ],
  ),
];
