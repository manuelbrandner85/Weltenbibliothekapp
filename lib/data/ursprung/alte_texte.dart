// Old texts with a free German translation, shipped with the app. Author and
// translator of every translation died more than 70 years ago; the Popol Vuh
// was translated for the app from the Spanish of Francisco Ximenez.

import '../../services/welten_wissen_service.dart';
import '../akten/akten_modell.dart';

class AltesWerk {
  const AltesWerk({
    required this.text,
    required this.kurz,
    this.bild,
    this.auszug = false,
    this.hoeren = '',
  });

  final AltText text;
  final String kurz;

  /// Page of a real manuscript.
  final AktenBild? bild;

  /// The translation shows selected lines only.
  final bool auszug;

  /// Page where the original is read aloud.
  final String hoeren;
}

/// Languages the free dictionaries know, so a word can be looked up.
const sprachenMitWoerterbuch = {'he', 'grc', 'la', 'sa', 'goh', 'non'};

AltesWerk? altesWerk(String id) {
  for (final w in alteWerke) {
    if (w.text.info.id == id) return w;
  }
  return null;
}

const alteWerke = <AltesWerk>[
  AltesWerk(
    kurz: 'So beginnt die hebräische Bibel. Gott spricht, und es wird Licht.',
    text: AltText(
      info: AltTextInfo(
        id: 'bereschit',
        titel: 'Im Anfang',
        stelle: '1. Mose 1,1–5',
        sprache: 'he',
        sprachName: 'Hebräisch',
        kultur: 'Hebräische Bibel',
      ),
      original: [
        'בְּרֵאשִׁ֖ית בָּרָ֣א אֱלֹהִ֑ים אֵ֥ת הַשָּׁמַ֖יִם וְאֵ֥ת הָאָֽרֶץ׃',
        'וְהָאָ֗רֶץ הָיְתָ֥ה תֹ֙הוּ֙ וָבֹ֔הוּ וְחֹ֖שֶׁךְ עַל־פְּנֵ֣י תְה֑וֹם '
            'וְר֣וּחַ אֱלֹהִ֔ים מְרַחֶ֖פֶת עַל־פְּנֵ֥י הַמָּֽיִם׃',
        'וַיֹּ֥אמֶר אֱלֹהִ֖ים יְהִ֣י א֑וֹר וַֽיְהִי־אֽוֹר׃',
        'וַיַּ֧רְא אֱלֹהִ֛ים אֶת־הָא֖וֹר כִּי־ט֑וֹב וַיַּבְדֵּ֣ל אֱלֹהִ֔ים '
            'בֵּ֥ין הָא֖וֹר וּבֵ֥ין הַחֹֽשֶׁךְ׃',
        'וַיִּקְרָ֨א אֱלֹהִ֤ים ׀ לָאוֹר֙ י֔וֹם וְלַחֹ֖שֶׁךְ קָ֣רָא לָ֑יְלָה '
            'וַֽיְהִי־עֶ֥רֶב וַֽיְהִי־בֹ֖קֶר י֥וֹם אֶחָֽד׃',
      ],
      uebersetzung: [
        'Im Anfang schuf Gott den Himmel und die Erde.',
        'Und die Erde war öde und wüst, und Finsternis über dem Abgrund, und '
            'Gottes Odem schwebte über den Wassern.',
        'Da sprach Gott: Es werde Licht! Und es ward Licht.',
        'Und Gott sah, dass das Licht gut war. Und Gott schied zwischen dem '
            'Licht und der Finsternis.',
        'Und Gott nannte das Licht Tag, und die Finsternis nannte er Nacht. '
            'Und es ward Abend, und es ward Morgen, ein Tag.',
      ],
      quelleOriginal: QuelleInfo(
          'Hebräische Wikisource, Text nach der Masora',
          'https://he.wikisource.org/wiki/%D7%9E%D7%A7%D7%A8%D7%90_%D7%A2%D7%9C'
              '_%D7%A4%D7%99_%D7%94%D7%9E%D7%A1%D7%95%D7%A8%D7%94',
          lizenz: 'CC BY-SA'),
      quelleUebersetzung: QuelleInfo('Joseph Wohlgemuth, 1899, bei Sefaria',
          'https://www.sefaria.org/Genesis.1.1-5',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/leningrad.webp',
      breite: 1018,
      hoehe: 1216,
      text: 'Ein geschmücktes Blatt aus dem Codex Leningradensis von 1008, der '
          'ältesten vollständigen Handschrift der hebräischen Bibel.',
      herkunft: 'Shmuel ben Ya\'akov, gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Leningrad_Codex_Folio_474a'
          '.jpg',
    ),
  ),
  AltesWerk(
    kurz: 'Das Schma ist das wichtigste Gebet im Judentum. Viele sprechen es '
        'morgens und abends.',
    text: AltText(
      info: AltTextInfo(
        id: 'schma',
        titel: 'Höre, Israel',
        stelle: '5. Mose 6,4–9',
        sprache: 'he',
        sprachName: 'Hebräisch',
        kultur: 'Hebräische Bibel',
      ),
      original: [
        'שְׁמַ֖ע יִשְׂרָאֵ֑ל יְהֹוָ֥ה אֱלֹהֵ֖ינוּ יְהֹוָ֥ה ׀ אֶחָֽד׃',
        'וְאָ֣הַבְתָּ֔ אֵ֖ת יְהֹוָ֣ה אֱלֹהֶ֑יךָ בְּכׇל־לְבָבְךָ֥ '
            'וּבְכׇל־נַפְשְׁךָ֖ וּבְכׇל־מְאֹדֶֽךָ׃',
        'וְהָי֞וּ הַדְּבָרִ֣ים הָאֵ֗לֶּה אֲשֶׁ֨ר אָנֹכִ֧י מְצַוְּךָ֛ '
            'הַיּ֖וֹם עַל־לְבָבֶֽךָ׃',
        'וְשִׁנַּנְתָּ֣ם לְבָנֶ֔יךָ וְדִבַּרְתָּ֖ בָּ֑ם בְּשִׁבְתְּךָ֤ '
            'בְּבֵיתֶ֙ךָ֙ וּבְלֶכְתְּךָ֣ בַדֶּ֔רֶךְ וּֽבְשׇׁכְבְּךָ֖ '
            'וּבְקוּמֶֽךָ׃',
        'וּקְשַׁרְתָּ֥ם לְא֖וֹת עַל־יָדֶ֑ךָ וְהָי֥וּ לְטֹטָפֹ֖ת בֵּ֥ין '
            'עֵינֶֽיךָ׃',
        'וּכְתַבְתָּ֛ם עַל־מְזֻז֥וֹת בֵּיתֶ֖ךָ וּבִשְׁעָרֶֽיךָ׃',
      ],
      uebersetzung: [
        'Höre, Israel, der Herr, unser Gott, ist ein einiges ewiges Wesen.',
        'Du sollst lieben den Herrn, deinen Gott, mit deinem ganzen Herzen, '
            'mit deiner ganzen Seele und mit deiner ganzen Kraft.',
        'Diese Worte, die ich dir heute gebiete, sollen in deinem Herzen '
            'sein.',
        'Du sollst sie einschärfen deinen Kindern und davon reden, wenn du '
            'sitzest in deinem Hause und wenn du gehest auf dem Wege, wenn du '
            'dich hinlegst und wenn du aufstehst.',
        'Du sollst sie binden zum Wahrzeichen an deine Hand, und sie sollen '
            'sein zum Denkmal zwischen deinen Augen.',
        'Du sollst sie schreiben auf die Pfosten deines Hauses und an deine '
            'Tore.',
      ],
      quelleOriginal: QuelleInfo(
          'Hebräische Wikisource, Text nach der Masora',
          'https://he.wikisource.org/wiki/%D7%9E%D7%A7%D7%A8%D7%90_%D7%A2%D7%9C'
              '_%D7%A4%D7%99_%D7%94%D7%9E%D7%A1%D7%95%D7%A8%D7%94',
          lizenz: 'CC BY-SA'),
      quelleUebersetzung: QuelleInfo('Simon Bernfeld, 1902, bei Sefaria',
          'https://www.sefaria.org/Deuteronomy.6.4-9',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/nash.webp',
      breite: 751,
      hoehe: 1216,
      text: 'Der Papyrus Nash aus Ägypten, etwa 2. Jahrhundert v. Chr. Unter '
          'den Zehn Geboten beginnt das Schma.',
      herkunft: 'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:2nd_century_Hebrew_decalog'
          'ue.jpg',
    ),
  ),
  AltesWerk(
    kurz:
        'Ein Lied des Vertrauens, das Menschen seit über zweitausend Jahren in '
        'schweren Stunden sprechen.',
    text: AltText(
      info: AltTextInfo(
        id: 'psalm23',
        titel: 'Der Herr ist mein Hirte',
        stelle: 'Psalm 23',
        sprache: 'he',
        sprachName: 'Hebräisch',
        kultur: 'Hebräische Bibel',
      ),
      original: [
        'מִזְמ֥וֹר לְדָוִ֑ד יְהֹוָ֥ה רֹ֝עִ֗י לֹ֣א אֶחְסָֽר׃',
        'בִּנְא֣וֹת דֶּ֭שֶׁא יַרְבִּיצֵ֑נִי עַל־מֵ֖י מְנֻח֣וֹת יְנַהֲלֵֽנִי׃',
        'נַפְשִׁ֥י יְשׁוֹבֵ֑ב יַֽנְחֵ֥נִי בְמַעְגְּלֵי־צֶ֝֗דֶק לְמַ֣עַן '
            'שְׁמֽוֹ׃',
        'גַּ֤ם כִּֽי־אֵלֵ֨ךְ בְּגֵ֪יא צַלְמָ֡וֶת לֹא־אִ֘ירָ֤א רָ֗ע '
            'כִּי־אַתָּ֥ה עִמָּדִ֑י שִׁבְטְךָ֥ וּ֝מִשְׁעַנְתֶּ֗ךָ הֵ֣מָּה '
            'יְנַֽחֲמֻֽנִי׃',
        'תַּעֲרֹ֬ךְ לְפָנַ֨י ׀ שֻׁלְחָ֗ן נֶ֥גֶד צֹרְרָ֑י דִּשַּׁ֥נְתָּ '
            'בַשֶּׁ֥מֶן רֹ֝אשִׁ֗י כּוֹסִ֥י רְוָיָֽה׃',
        'אַ֤ךְ ׀ ט֤וֹב וָחֶ֣סֶד יִ֭רְדְּפוּנִי כׇּל־יְמֵ֣י חַיָּ֑י '
            'וְשַׁבְתִּ֥י בְּבֵית־יְ֝הֹוָ֗ה לְאֹ֣רֶךְ יָמִֽים׃',
      ],
      uebersetzung: [
        'Ein Psalm Davids. Der Herr ist mein Hirt, ich darbe nicht.',
        'Auf grasigen Auen lässt er mich lagern, an stillen Wassern gewährt '
            'er mir Ruhe.',
        'Meine Seele labt er, er führt mich auf den Weg des Heils um seines '
            'Namens willen.',
        'Auch wenn ich im Tale des Todesschattens gehe, fürchte ich kein '
            'Leid, denn du bist mit mir. Dein Stab und deine Krücke, sie flößen '
            'mir Vertrauen ein.',
        'Du richtest vor mir einen Tisch an trotz meiner Bedränger; du '
            'tränkst in Öl mein Haupt, mein Kelch fließt über.',
        'Ja, nur Glück und Gnade folgen mir nach all meine Lebenstage, und '
            'ich weile im Hause des Herrn für lange Zeit.',
      ],
      quelleOriginal: QuelleInfo(
          'Hebräische Wikisource, Text nach der Masora',
          'https://he.wikisource.org/wiki/%D7%9E%D7%A7%D7%A8%D7%90_%D7%A2%D7%9C'
              '_%D7%A4%D7%99_%D7%94%D7%9E%D7%A1%D7%95%D7%A8%D7%94',
          lizenz: 'CC BY-SA'),
      quelleUebersetzung: QuelleInfo('Simon Bernfeld, 1902, bei Sefaria',
          'https://www.sefaria.org/Psalms.23.1-6',
          lizenz: 'gemeinfrei'),
    ),
  ),
  AltesWerk(
    kurz: 'Der Prediger zählt auf, was zum Leben gehört, das Schöne und das '
        'Schwere.',
    text: AltText(
      info: AltTextInfo(
        id: 'kohelet3',
        titel: 'Alles hat seine Zeit',
        stelle: 'Kohelet 3,1–8',
        sprache: 'he',
        sprachName: 'Hebräisch',
        kultur: 'Hebräische Bibel',
      ),
      original: [
        'לַכֹּ֖ל זְמָ֑ן וְעֵ֥ת לְכׇל־חֵ֖פֶץ תַּ֥חַת הַשָּׁמָֽיִם׃',
        'עֵ֥ת לָלֶ֖דֶת וְעֵ֣ת לָמ֑וּת עֵ֣ת לָטַ֔עַת וְעֵ֖ת לַעֲק֥וֹר '
            'נָטֽוּעַ׃',
        'עֵ֤ת לַהֲרוֹג֙ וְעֵ֣ת לִרְפּ֔וֹא עֵ֥ת לִפְר֖וֹץ וְעֵ֥ת לִבְנֽוֹת׃',
        'עֵ֤ת לִבְכּוֹת֙ וְעֵ֣ת לִשְׂח֔וֹק עֵ֥ת סְפ֖וֹד וְעֵ֥ת רְקֽוֹד׃',
        'עֵ֚ת לְהַשְׁלִ֣יךְ אֲבָנִ֔ים וְעֵ֖ת כְּנ֣וֹס אֲבָנִ֑ים עֵ֣ת '
            'לַחֲב֔וֹק וְעֵ֖ת לִרְחֹ֥ק מֵחַבֵּֽק׃',
        'עֵ֤ת לְבַקֵּשׁ֙ וְעֵ֣ת לְאַבֵּ֔ד עֵ֥ת לִשְׁמ֖וֹר וְעֵ֥ת '
            'לְהַשְׁלִֽיךְ׃',
        'עֵ֤ת לִקְר֙וֹעַ֙ וְעֵ֣ת לִתְפּ֔וֹר עֵ֥ת לַחֲשׁ֖וֹת וְעֵ֥ת לְדַבֵּֽר׃',
        'עֵ֤ת לֶֽאֱהֹב֙ וְעֵ֣ת לִשְׂנֹ֔א עֵ֥ת מִלְחָמָ֖ה וְעֵ֥ת שָׁלֽוֹם׃',
      ],
      uebersetzung: [
        'Alles hat seine Zeit; seine Zeit hat jedes Ding unter dem Himmel.',
        'Es ist eine bestimmte Zeit für das Gebären und für das Sterben; '
            'eine Zeit für das Pflanzen und für das Ausreißen des Gepflanzten.',
        'Eine Zeit für das Erschlagen und für das Heilen, eine Zeit für das '
            'Einreißen und für das Aufbauen.',
        'Eine Zeit zum Weinen und eine Zeit zum Lachen, eine Zeit zum Klagen '
            'und eine Zeit zum Tanzen.',
        'Eine Zeit um Steine wegzuwerfen und eine um Steine aufzulesen; eine '
            'Zeit zum Umarmen und eine Zeit sich von Umarmungen fern zu halten.',
        'Eine Zeit zum Aufsuchen und eine Zeit zum Verlorengeben; eine Zeit '
            'zum Aufbewahren und eine Zeit zum Wegwerfen.',
        'Eine Zeit zum Zerreißen und eine zum Heften; eine Zeit zum '
            'Schweigen und eine Zeit zum Reden.',
        'Eine Zeit zum Lieben und eine Zeit zum Hassen, eine Zeit Krieg zu '
            'führen und eine Zeit des Friedens.',
      ],
      quelleOriginal: QuelleInfo(
          'Hebräische Wikisource, Text nach der Masora',
          'https://he.wikisource.org/wiki/%D7%9E%D7%A7%D7%A8%D7%90_%D7%A2%D7%9C'
              '_%D7%A4%D7%99_%D7%94%D7%9E%D7%A1%D7%95%D7%A8%D7%94',
          lizenz: 'CC BY-SA'),
      quelleUebersetzung: QuelleInfo('Simon Bernfeld, 1902, bei Sefaria',
          'https://www.sefaria.org/Ecclesiastes.3.1-8',
          lizenz: 'gemeinfrei'),
    ),
  ),
  AltesWerk(
    kurz: 'Babylon erzählte so von der Schöpfung. Süßwasser und Salzwasser '
        'mischten sich, und daraus wurden die ersten Götter.',
    text: AltText(
      info: AltTextInfo(
        id: 'enuma',
        titel: 'Als droben der Himmel',
        stelle: 'Enuma Elisch, Tafel 1, Zeilen 1–10',
        sprache: 'akk',
        sprachName: 'Akkadisch',
        kultur: 'Babylon',
      ),
      original: [
        'enūma eliš lā nabû šamāmū',
        'šapliš ammatu šuma lā zakrat',
        'apsûm-ma rēštû zārûšun',
        'mummu tiamat muallidat gimrišun',
        'mêšunu ištēniš ihiqqū-ma',
        'gipāra lā kiṣṣurū ṣuṣâ lā še\'û',
        'enūma ilū lā šūpû manāma',
        'šuma lā zukkurū šīmatu lā šīmū',
        'ibbanû-ma ilū qerebšun',
        'lahmu u lahamu uštapû šumī izzakrū',
      ],
      uebersetzung: [
        'Als droben der Himmel noch nicht benannt war,',
        'Die Feste unten einen Namen nicht hatte,',
        'Als Apsu, der Uranfängliche, aller Erzeuger,',
        'Mummu, Tiamat, die Mutter von allen,',
        'Mit ihren Wassern in eins sich mischten,',
        'Als Festland nicht war, noch Marsch sich fand,',
        'Als von allen Göttern kein einziger lebte,',
        'Noch keiner benannt, kein Schicksal bestimmt war,',
        'Da wurden gebildet die Götter in ihrer Mitte;',
        'Lachmu und Lachamu wurden ins Dasein gerufen.',
      ],
      quelleOriginal: QuelleInfo(
          'Umschrift der Keilschrift bei der SOAS in London',
          'https://www.soas.ac.uk/baplar/recordings/babylonian-epic-creation-en'
              'uma-elis-tablet-i-lines-1-20-read-ivan-hrusa'),
      quelleUebersetzung: QuelleInfo('Arthur Ungnad, 1921',
          'https://archive.org/details/diereligionderba00ungnuoft',
          lizenz: 'gemeinfrei'),
    ),
    hoeren:
        'https://www.soas.ac.uk/baplar/recordings/babylonian-epic-creation-enum'
        'a-elis-tablet-i-lines-1-20-read-ivan-hrusa',
  ),
  AltesWerk(
    kurz: 'Nach der Flut sitzt das Schiff auf einem Berg. Utnapischtim schickt '
        'Vögel aus, wie später Noah in der Bibel.',
    text: AltText(
      info: AltTextInfo(
        id: 'sintflut',
        titel: 'Die Taube und der Rabe',
        stelle: 'Gilgamesch-Epos, Tafel 11, Zeilen 147–156',
        sprache: 'akk',
        sprachName: 'Akkadisch',
        kultur: 'Babylon',
      ),
      original: [
        'sebû ūmu ina kašādi',
        'ušēṣīma summata umaššar',
        'illik summatu īpiramma',
        'manzāzu ul īpâššimma issahra',
        'ušēṣīma sinūnta umaššar',
        'illik sinūntu īpiramma',
        'manzāzu ul īpâššimma issahra',
        'ušēṣīma ariba umaššar',
        'illik aribumma qarūra ša mê īmurma',
        'ikkal išahhi itarri ul issahra',
      ],
      uebersetzung: [
        'Als der siebente Tag herbeikam,',
        'ließ ich eine Taube hinaus, ließ sie los:',
        'die Taube zog fort und kam zurück;',
        'da sie keine Ruhestätte hatte, kehrte sie um.',
        'Ich ließ eine Schwalbe hinaus, ließ sie los:',
        'die Schwalbe zog fort und kam zurück;',
        'da sie keine Ruhestätte hatte, kehrte sie um.',
        'Ich ließ einen Raben hinaus, ließ ihn los:',
        'der Rabe zog fort, sah das Versiegen des Wassers,',
        'frißt, wühlt, krächzt, kehrte nicht um!',
      ],
      quelleOriginal: QuelleInfo(
          'Umschrift der Keilschrift bei der SOAS in London',
          'https://www.soas.ac.uk/baplar/recordings/epic-gilgames-standard-vers'
              'ion-tablet-xi-lines-1-163-read-karl-hecker'),
      quelleUebersetzung: QuelleInfo('Arthur Ungnad, 1911',
          'https://archive.org/details/dasgilgameschepo00ungn',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/zeit/fluttafel.webp',
      breite: 928,
      hoehe: 1000,
      text: 'Die elfte Tafel des Gilgamesch-Epos aus Ninive mit der Erzählung '
          'von der Flut.',
      herkunft: 'Photograph by Mike Peel (www.mikepeel.net)., CC BY-SA 4.0, '
          'Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:British_Museum_Flood_Table'
          't_1.jpg',
    ),
    hoeren:
        'https://www.soas.ac.uk/baplar/recordings/epic-gilgames-standard-versio'
        'n-tablet-xi-lines-1-163-read-karl-hecker',
  ),
  AltesWerk(
    kurz: 'Vor dem Gericht des Osiris zählt der Tote auf, was er nicht getan '
        'hat. Dabei liegt sein Herz auf der Waage gegenüber der Wahrheit. Den '
        'Text in Hieroglyphen siehst du auf dem Papyrus.',
    text: AltText(
      info: AltTextInfo(
        id: 'totenbuch',
        titel: 'Ich habe nicht weinen gemacht',
        stelle: 'Ägyptisches Totenbuch, Spruch 125',
        sprache: 'egy',
        sprachName: 'Ägyptisch',
        kultur: 'Altes Ägypten',
      ),
      original: [],
      uebersetzung: [
        'Gelobt seist du, du großer Gott, du Herr der beiden Wahrheiten.',
        'Ich bin zu dir gekommen, o mein Herr, damit ich deine Schönheit '
            'schaue.',
        'Ich habe keine Sünde gegen Menschen getan.',
        'Ich habe niemand bei seinem Vorgesetzten schlecht gemacht.',
        'Ich habe nicht hungern lassen.',
        'Ich habe nicht weinen gemacht.',
        'Ich habe nicht gemordet.',
        'Ich habe niemandem Leiden verursacht.',
        'Ich habe das Kornmaß nicht verringert.',
        'Ich habe die Milch nicht vom Munde des Kindes geraubt.',
        'Ich habe dem Hungrigen Brot gegeben und Wasser dem Durstigen',
        'und Kleider dem Nackten und eine Fähre dem Schiffslosen.',
      ],
      quelleUebersetzung: QuelleInfo(
          'Adolf Erman, Die ägyptische Religion, 1909',
          'https://archive.org/details/agyptische-religion',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/totenbuch.webp',
      breite: 960,
      hoehe: 604,
      text: 'Das Herz des Schreibers Hunefer wird gegen die Feder der Wahrheit '
          'gewogen, um 1275 v. Chr.',
      herkunft: 'Hunefer, gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:El_pesado_del_coraz%C3%B3n'
          '_en_el_Papiro_de_Hunefer.jpg',
    ),
    auszug: true,
  ),
  AltesWerk(
    kurz:
        'Ein sehr altes Lied über den Anfang der Welt. Es endet mit der Frage, '
        'ob überhaupt jemand die Antwort kennt.',
    text: AltText(
      info: AltTextInfo(
        id: 'nasadiya',
        titel: 'Lied der Schöpfung',
        stelle: 'Rigveda 10,129',
        sprache: 'sa',
        sprachName: 'Sanskrit',
        kultur: 'Alte Veden',
      ),
      original: [
        'नासदासीन्नो सदासीत्तदानीं नासीद्रजो नो व्योमा परो यत्।',
        'किमावरीवः कुह कस्य शर्मन्नम्भः किमासीद्गहनं गभीरम्॥१॥',
        'न मृत्युरासीदमृतं न तर्हि न रात्र्या अह्न आसीत्प्रकेतः।',
        'आनीदवातं स्वधया तदेकं तस्माद्धान्यन्न परः किं चनास॥२॥',
        'तम आसीत्तमसा गूळ्हमग्रेऽप्रकेतं सलिलं सर्वमा इदम्।',
        'तुच्छ्येनाभ्वपिहितं यदासीत्तपसस्तन्महिनाजायतैकम्॥३॥',
        'कामस्तदग्रे समवर्तताधि मनसो रेतः प्रथमं यदासीत्।',
        'सतो बन्धुमसति निरविन्दन् हृदि प्रतीष्या कवयो मनीषा॥४॥',
        'तिरश्चीनो विततो रश्मिरेषामधः स्विदासी३दुपरि स्विदासी३त्।',
        'रेतोधा आसन्महिमान आसन्त्स्वधा अवस्तात्प्रयतिः परस्तात्॥५॥',
        'को अद्धा वेद क इह प्र वोचत्कुत आजाता कुत इयं विसृष्टिः।',
        'अर्वाग्देवा अस्य विसर्जनेनाथा को वेद यत आबभूव॥६॥',
        'इयं विसृष्टिर्यत आबभूव यदि वा दधे यदि वा न।',
        'यो अस्याध्यक्षः परमे व्योमन्त्सो अङ्ग वेद यदि वा न वेद॥७॥',
      ],
      uebersetzung: [
        'Zu jener Zeit war weder Sein, noch Nichtsein,',
        'nicht war der Luftraum, noch der Himmel drüber;',
        'Was regte sich? und wo? in wessen Obhut?',
        'war Wasser da? und gab’s den tiefen Abgrund?',
        '',
        'Nicht Tod und nicht Unsterblichkeit war damals,',
        'nicht gab’s des Tages noch der Nacht Erscheinung;',
        'Nur Eines hauchte windlos durch sich selber',
        'und außer ihm gab nirgend es ein andres.',
        '',
        'Wer weiß es recht? wer mag es hier verkünden?',
        'woher entstand, woher sie kam, die Schöpfung,',
        'Ob durch sein Schaffen erst die Götter wurden,',
        'wer weiß es doch, woher es sei gekommen?',
        '',
        'Von wannen diese Schöpfung sei gekommen,',
        'ob sie geschaffen oder unerschaffen,',
        'Der auf sie schaut im höchsten Himmelsraume,',
        'der weiß allein es, oder weiß ers auch nicht?',
      ],
      quelleOriginal: QuelleInfo(
          'Sanskrit-Wikisource',
          'https://sa.wikisource.org/wiki/%E0%A4%8B%E0%A4%97%E0%A5%8D%E0%A4%B5%'
              'E0%A5%87%E0%A4%A6%E0%A4%83_%E0%A4%B8%E0%A5%82%E0%A4%95%E0%A5%8D%E0%A'
              '4%A4%E0%A4%82_%E0%A5%A7%E0%A5%A6.%E0%A5%A7%E0%A5%A8%E0%A5%AF',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo('Hermann Graßmann, 1877',
          'https://archive.org/details/india.history.resource.77386',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/zeit/rigveda.webp',
      breite: 960,
      hoehe: 922,
      text: 'Eine Handschrift des Rigveda aus dem frühen 19. Jahrhundert.',
      herkunft: 'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Rigveda_MS2097.jpg',
    ),
    auszug: true,
  ),
  AltesWerk(
    kurz: 'Das erste Lied des Rigveda. Agni ist das Feuer, das die Gaben der '
        'Menschen zu den Göttern trägt.',
    text: AltText(
      info: AltTextInfo(
        id: 'agni',
        titel: 'An das Feuer',
        stelle: 'Rigveda 1,1',
        sprache: 'sa',
        sprachName: 'Sanskrit',
        kultur: 'Alte Veden',
      ),
      original: [
        'ॐ अग्निमीळे पुरोहितं यज्ञस्य देवमृत्विजम् ।',
        'होतारं रत्नधातमम् ॥१॥',
        'अग्निः पूर्वेभिरृषिभिरीड्यो नूतनैरुत ।',
        'स देवाँ एह वक्षति ॥२॥',
        'अग्निना रयिमश्नवत् पोषमेव दिवेदिवे ।',
        'यशसं वीरवत्तमम् ॥३॥',
        'अग्ने यं यज्ञमध्वरं विश्वतः परिभूरसि ।',
        'स इद्देवेषु गच्छति ॥४॥',
        'अग्निर्होता कविक्रतुः सत्यश्चित्रश्रवस्तमः ।',
        'देवो देवेभिरा गमत् ॥५॥',
        'यदङ्ग दाशुषे त्वमग्ने भद्रं करिष्यसि ।',
        'तवेत् तत् सत्यमङ्गिरः ॥६॥',
        'उप त्वाग्ने दिवेदिवे दोषावस्तर्धिया वयम् ।',
        'नमो भरन्त एमसि ॥७॥',
        'राजन्तमध्वराणां गोपामृतस्य दीदिविम् ।',
        'वर्धमानं स्वे दमे ॥८॥',
        'स नः पितेव सूनवेऽग्ने सूपायनो भव ।',
        'सचस्वा नः स्वस्तये ॥९॥',
      ],
      uebersetzung: [
        'Den Priester Agni preise ich,',
        'der nach der Ordnung Opfer bringt,',
        'Den Gott, den schatzverleihendsten,',
        '',
        'Der von der alten Sängerschar,',
        'von neuen auch zu preisen ist,',
        'Die Götter fahr uns Agni her.',
        '',
        'Durch Agni werd’ uns Tag für Tag',
        'Gedeihn und schönes Gut zu Theil,',
        'Das reich mit Helden sei versehn.',
        '',
        'Welch Opfer, Agni, welches Fest',
        'von allen Seiten du umfängst,',
        'Nur das geht zu den Göttern hin.',
        '',
        'Der weise, weitberühmteste,',
        'wahrhafte Priester Agni komm,',
        'Der Gott nun mit den Göttern her.',
        '',
        'Daß du dem Mann, der dich verehrt,',
        'o Agni, Heil verschaffen wirst,',
        'Ist deine Art, o Angiras.',
        '',
        'Dir, Agni, nahn wir Tag für Tag,',
        'o Nachterheller, mit Gebet',
        'Und bringen dir Verehrung dar,',
        '',
        'Dir, der die Opfer du beherrschst,',
        'der glänzend du das Werk beschirmst,',
        'Und in dem eignen Haus gedeihst.',
        '',
        'Gewähre, Agni, uns Gehör,',
        'sowie der Vater seinem Sohn,',
        'Geleite uns zum Wohlergehn.',
      ],
      quelleOriginal: QuelleInfo(
          'Sanskrit-Wikisource',
          'https://sa.wikisource.org/wiki/%E0%A4%8B%E0%A4%97%E0%A5%8D%E0%A4%B5%'
              'E0%A5%87%E0%A4%A6%E0%A4%83_%E0%A4%B8%E0%A5%82%E0%A4%95%E0%A5%8D%E0%A'
              '4%A4%E0%A4%82_%E0%A5%A7.%E0%A5%A7',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo('Hermann Graßmann, 1877',
          'https://archive.org/details/india.history.resource.77386',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/zeit/rigveda.webp',
      breite: 960,
      hoehe: 922,
      text: 'Eine Handschrift des Rigveda aus dem frühen 19. Jahrhundert.',
      herkunft: 'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Rigveda_MS2097.jpg',
    ),
  ),
  AltesWerk(
    kurz: 'Zarathustra stellt dem Weisen Herrn Fragen über die Welt. Das Lied '
        'gehört zu den ältesten Texten des Avesta.',
    text: AltText(
      info: AltTextInfo(
        id: 'avesta',
        titel: 'Wer machte den Sternen ihre Bahn?',
        stelle: 'Avesta, Yasna 44,3–5',
        sprache: 'ae',
        sprachName: 'Avestisch',
        kultur: 'Altes Persien',
      ),
      original: [
        'tat thwâ peresâ eresh-môi vaocâ ahurâ,',
        'kasnâ zãthâ patâ ashahyâ pouruyô',
        'kasnâ hvêñg starêmcâ dât advânem',
        'kê ýâ må uxshyeitî nerefsaitî thwat',
        '',
        'tat thwâ peresâ eresh-môi vaocâ ahurâ,',
        'kasnâ deretâ zãmcâ adê nabåscâ',
        'avapastôish kê apô urvaråscâ',
        'kê vâtâi dvãnmaibyascâ ýaoget âsû',
        '',
        'tat thwâ peresâ eresh-môi vaocâ ahurâ,',
        'kê hvâpå raocåscâ dât temåscâ',
        'kê hvâpå hvafnemcâ dât zaêmâcâ',
        'kê ýâ ushå arêm-pithwâ xshapâcâ',
      ],
      uebersetzung: [
        'Das frage ich dich, sage mir aufrichtig, o Herr: Wer war der erste '
            'Erzeuger und Vater des Asha (Gesetzes)? Wer machte der Sonne und '
            'den Sternen ihre Bahn? Wer, daß der Mond zunimmt und bald abnimmt?',
        '',
        'Das frage ich dich, sage mir aufrichtig, o Herr: Wer befestigte die '
            'Erde unten und das Gewölk, auf daß es nicht herabfalle, wer (schuf) '
            'Wasser und Pflanzen? Wer schirrte dem Wind und den Wolken die '
            'beiden Renner?',
        '',
        'Das frage ich dich, sage mir aufrichtig, o Herr: Welcher Künstler '
            'schuf das Licht und die Finsternis? Welcher Künstler schuf den '
            'Schlaf und das Wachen? Wer den Morgen, Mittag und die Nacht?',
      ],
      quelleOriginal: QuelleInfo('Umschrift bei avesta.org',
          'http://www.avesta.org/yasna/y43to46.htm'),
      quelleUebersetzung: QuelleInfo('Karl Friedrich Geldner, 1908',
          'https://archive.org/details/religionsgeschi00geldgoog',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/avesta.webp',
      breite: 1216,
      hoehe: 809,
      text: 'Eine Handschrift des Avesta aus Yazd im Iran, 1647.',
      herkunft: 'Daderot, CC0, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Videvdad_Sadah_(Zoroastria'
          'n_religious_code),_opened_to_first_chapter,_unknown_copyist,_Yazd,'
          '_Iran,_1647_AD_-_British_Library,_London_-_DSC00550.jpg',
    ),
    auszug: true,
  ),
  AltesWerk(
    kurz: 'Mit dem Wort Zorn beginnt die älteste lange Dichtung Europas. Sie '
        'erzählt vom Krieg um Troja.',
    text: AltText(
      info: AltTextInfo(
        id: 'ilias1',
        titel: 'Der Zorn des Achilleus',
        stelle: 'Homer, Ilias 1,1–7',
        sprache: 'grc',
        sprachName: 'Altgriechisch',
        kultur: 'Altes Griechenland',
      ),
      original: [
        'Μῆνιν ἄειδε, θεά, Πηληϊάδεω Ἀχιλῆος',
        'οὐλομένην, ἣ μυρί’ Ἀχαιοῖς ἄλγε’ ἔθηκε,',
        'πολλὰς δ’ ἰφθίμους ψυχὰς Ἄϊδι προΐαψεν',
        'ἡρώων, αὐτοὺς δὲ ἑλώρια τεῦχε κύνεσσιν',
        'οἰωνοῖσί τε πᾶσι· Διὸς δ’ ἐτελείετο βουλή,',
        'ἐξ οὗ δὴ τὰ πρῶτα διαστήτην ἐρίσαντε',
        'Ἀτρεΐδης τε ἄναξ ἀνδρῶν καὶ δῖος Ἀχιλλεύς.',
      ],
      uebersetzung: [
        'Singe den Zorn, o Göttin, des Peleiaden Achilleus,',
        'Ihn, der entbrannt den Achaiern unnennbaren Jammer erregte',
        'Und viel tapfere Seelen der Heldensöhne zum Ais',
        'Sendete, aber sie selbst zum Raub darstellte den Hunden',
        'Und dem Gevögel umher. So ward Zeus’ Wille vollendet:',
        'Seit dem Tag, als erst durch bitteren Zank sich entzweiten',
        'Atreus’ Sohn, der Herrscher des Volks, und der edle Achilleus.',
      ],
      quelleOriginal: QuelleInfo('Griechische Wikisource',
          'https://el.wikisource.org/wiki/%CE%99%CE%BB%CE%B9%CE%AC%CF%82/%CE%91',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo('Johann Heinrich Voß, 1793, bei Zeno',
          'http://www.zeno.org/Literatur/M/Homer/Epen/Ilias/1.+Gesang',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/venetus.webp',
      breite: 561,
      hoehe: 782,
      text: 'Ein Blatt der Handschrift Venetus A aus dem 10. Jahrhundert, der '
          'wichtigsten Abschrift der Ilias.',
      herkunft: 'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:VA024RN-0025.jpg',
    ),
  ),
  AltesWerk(
    kurz: 'Zehn Jahre irrt Odysseus übers Meer, bis er nach Hause findet. So '
        'ruft der Dichter die Muse an.',
    text: AltText(
      info: AltTextInfo(
        id: 'odyssee1',
        titel: 'Der Mann der vielen Wege',
        stelle: 'Homer, Odyssee 1,1–10',
        sprache: 'grc',
        sprachName: 'Altgriechisch',
        kultur: 'Altes Griechenland',
      ),
      original: [
        'Ἄνδρα μοι ἔννεπε, Μοῦσα, πολύτροπον, ὃς μάλα πολλὰ',
        'πλάγχθη, ἐπεὶ Τροίης ἱερὸν πτολίεθρον ἔπερσε·',
        'πολλῶν δ’ ἀνθρώπων ἴδεν ἄστεα καὶ νόον ἔγνω,',
        'πολλὰ δ’ ὅ γ’ ἐν πόντῳ πάθεν ἄλγεα ὃν κατὰ θυμόν,',
        'ἀρνύμενος ἥν τε ψυχὴν καὶ νόστον ἑταίρων.',
        'ἀλλ’ οὐδ’ ὣς ἑτάρους ἐρρύσατο, ἱέμενός περ·',
        'αὐτῶν γὰρ σφετέρῃσιν ἀτασθαλίῃσιν ὄλοντο,',
        'νήπιοι, οἳ κατὰ βοῦς Ὑπερίονος Ἠελίοιο',
        'ἤσθιον· αὐτὰρ ὁ τοῖσιν ἀφείλετο νόστιμον ἦμαρ.',
        'τῶν ἁμόθεν γε, θεά, θύγατερ Διός, εἰπὲ καὶ ἡμῖν.',
      ],
      uebersetzung: [
        'Sage mir, Muse, die Taten des vielgewanderten Mannes,',
        'Welcher so weit geirrt nach der heiligen Troja Zerstörung,',
        'Vieler Menschen Städte gesehn und Sitte gelernt hat',
        'Und auf dem Meere so viel unnennbare Leiden erduldet,',
        'Seine Seele zu retten und seiner Freunde Zurückkunft.',
        'Aber die Freunde rettet’ er nicht, wie eifrig er strebte;',
        'Denn sie bereiteten selbst durch Missetat ihr Verderben:',
        'Toren! welche die Rinder des hohen Sonnenbeherrschers',
        'Schlachteten; siehe, der Gott nahm ihnen den Tag der Zurückkunft.',
        'Sage hievon auch uns ein weniges, Tochter Kronions.',
      ],
      quelleOriginal: QuelleInfo(
          'Griechische Wikisource',
          'https://el.wikisource.org/wiki/%CE%9F%CE%B4%CF%8D%CF%83%CF%83%CE%B5%'
              'CE%B9%CE%B1/%CE%B1',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo('Johann Heinrich Voß, 1781, bei Zeno',
          'http://www.zeno.org/Literatur/M/Homer/Epen/Odyssee/1.+Gesang',
          lizenz: 'gemeinfrei'),
    ),
  ),
  AltesWerk(
    kurz:
        'Das Buch Henoch erzählt von Engeln, die zu den Menschen herabsteigen. '
        'Vollständig blieb es nur in Äthiopien erhalten. Der griechische Text '
        'hier stammt aus einem Fund in Achmim in Ägypten, die deutsche Fassung '
        'folgt dem äthiopischen. Darum weichen beide an einigen Stellen '
        'voneinander ab.',
    text: AltText(
      info: AltTextInfo(
        id: 'henoch',
        titel: 'Das Segenswort Henochs',
        stelle: '1. Henoch 1,1–2 und 1,9',
        sprache: 'grc',
        sprachName: 'Altgriechisch',
        kultur: 'Judentum vor unserer Zeitrechnung',
      ),
      original: [
        'Λόγος εὐλογίας Ἑνώχ, καθὼς εὐλόγησεν ἐκλεκτοὺς δικαίους οἵτινες '
            'ἔσονται εἰς ἡμέραν ἀνάγκης ἐξᾶραι πάντας τοὺς ἐχθρούς, καὶ '
            'σωθήσονται δίκαιοι.',
        'Καὶ ἀναλαβὼν τὴν παραβολὴν αὐτοῦ εἶπεν Ἑνώχ· ἄνθρωπος δίκαιός '
            'ἐστιν, ὅρασις ἐκ θεοῦ αὐτῷ ἀνεῳγμένη ἦν.',
        'ὅτι ἔρχεται σὺν ταῖς μυριάσιν αὐτοῦ καὶ τοῖς ἁγίοις αὐτοῦ, ποιῆσαι '
            'κρίσιν κατὰ πάντων.',
      ],
      uebersetzung: [
        'Segenswort Henochs, wie er die Auserwählten und Gerechten segnete, '
            'die am Tage der Trübsal vorhanden sein werden, der bestimmt ist, '
            'alle Bösen und Gottlosen zu entfernen.',
        'Und Henoch hob nun an und sprach, ein gerechter Mann, dem die Augen '
            'von Gott geöffnet waren.',
        'Und siehe! er ist gekommen mit zehntausend Heiligen, Gericht zu '
            'halten über sie.',
      ],
      quelleOriginal: QuelleInfo('Griechische Wikisource',
          'https://el.wikisource.org/wiki/%CE%95%CE%BD%CF%8E%CF%87_%CE%91%27',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo('Johannes Flemming, 1901',
          'https://archive.org/details/dasbuchhenochhrs00flemuoft',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/henoch.webp',
      breite: 686,
      hoehe: 888,
      text: 'Eine äthiopische Handschrift des Buches Henoch.',
      herkunft: 'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:BL_Or_485_f._102r.png',
    ),
    auszug: true,
  ),
  AltesWerk(
    kurz:
        'Vergil gab Rom seine Gründungssage. Aeneas flieht aus dem brennenden '
        'Troja und findet in Italien eine neue Heimat.',
    text: AltText(
      info: AltTextInfo(
        id: 'aeneis1',
        titel: 'Waffen und den Mann',
        stelle: 'Vergil, Aeneis 1,1–7',
        sprache: 'la',
        sprachName: 'Latein',
        kultur: 'Altes Rom',
      ),
      original: [
        'Arma virumque canō, Trōiae quī prīmus ab ōrīs',
        'Ītaliam, fātō profugus, Lāvīniaque vēnit',
        'lītora, multum ille et terrīs iactātus et altō',
        'vī superum saevae memorem Iūnōnis ob īram;',
        'multa quoque et bellō passus, dum conderet urbem,',
        'inferretque deōs Latiō, genus unde Latīnum,',
        'Albānīque patrēs, atque altae moenia Rōmae.',
      ],
      uebersetzung: [
        'Waffen ertönt mein Gesang und den Mann, der vom Troergefild’ einst',
        'Kam, durch Schicksal verbannt, nach Italia und der Laviner',
        'Wogendem Strand. Viel hieß ihn in Land’ umirren und Meerflut',
        'Göttergewalt, weil dau’rte der Groll der erbitterten Juno;',
        'Viel auch litt er im Kampf, bis die Stadt er gründet’ und Trojas',
        'Götter nach Latium führte: woher der Latiner Geschlecht ward,',
        'Und albanische Väter, und du, hochragende Roma.',
      ],
      quelleOriginal: QuelleInfo('Lateinische Wikisource',
          'https://la.wikisource.org/wiki/Aeneis/Liber_I',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo(
          'Johann Heinrich Voß, 1799, bei Projekt Gutenberg-DE',
          'https://projekt-gutenberg.org/authors/vergil/books/aeneis/chapter/2',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/vergil.webp',
      breite: 568,
      hoehe: 374,
      text: 'Ein Bild aus dem Vergilius Vaticanus, einer Handschrift um das '
          'Jahr 400.',
      herkunft: 'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:VaticanVergilFol073vTrojan'
          'Council.jpg',
    ),
  ),
  AltesWerk(
    kurz: 'Ovid sammelte rund 250 Sagen, in denen sich jemand verwandelt, in '
        'einen Baum, einen Stern oder eine Blume.',
    text: AltText(
      info: AltTextInfo(
        id: 'metamorphosen1',
        titel: 'Von Gestalten, die sich wandeln',
        stelle: 'Ovid, Metamorphosen 1,1–4',
        sprache: 'la',
        sprachName: 'Latein',
        kultur: 'Altes Rom',
      ),
      original: [
        'In nova fert animus mūtātās dīcere fōrmās',
        'corpora; dī, coeptīs (nam vōs mūtāstis et illās)',
        'adspīrāte meīs prīmāque ab orīgine mundī',
        'ad mea perpetuum dēdūcite tempora carmen!',
      ],
      uebersetzung: [
        'Lust wird rege zum Sang, wie sich Formen in andere Körper',
        'Wandelten. Götter, o seid (ihr habt ja auch sie gewandelt)',
        'Meinem Beginnen geneigt, und vom Uranfange der Schöpfung',
        'Führt bis auf unsere Zeit des Gedichts fortlaufenden Faden.',
      ],
      quelleOriginal: QuelleInfo('Lateinische Wikisource',
          'https://la.wikisource.org/wiki/Metamorphoses_(Ovidius)/Liber_I',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo('Reinhart Suchier, bei Zeno',
          'http://www.zeno.org/Literatur/M/Ovid/Epos/Metamorphosen/Erstes+Buch',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/ovid.webp',
      breite: 814,
      hoehe: 1216,
      text: 'Der Anfang der Metamorphosen in einem Druck aus Venedig von 1497.',
      herkunft: 'Ovidius Naso, Publius, gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Ovidius_Naso_-_Metamorphos'
          'es,_del_MCCCCLXXXXVII_Adi_X_del_mese_di_aprile_-_1583162_Carta_a1r'
          '.jpeg',
    ),
  ),
  AltesWerk(
    kurz:
        'Das einzige Heldenlied, das in althochdeutscher Sprache erhalten ist. '
        'Zwei Mönche schrieben es auf die leeren Seiten eines anderen Buches.',
    text: AltText(
      info: AltTextInfo(
        id: 'hildebrand',
        titel: 'Vater gegen Sohn',
        stelle: 'Hildebrandslied, Zeilen 1–10',
        sprache: 'goh',
        sprachName: 'Althochdeutsch',
        kultur: 'Frühes Mittelalter',
      ),
      original: [
        'Ik gihorta dat seggen',
        'dat sih urhettun ænon muotin,',
        'hiltibrant enti hadubrant untar heriun tuem,',
        'sunu fatarungo. iro saro rihtun,',
        'garutun se iro gudhamun, gurtun sih iro suert ana,',
        'helidos, ubar ringa, do sie to dero hiltu ritun.',
        'hiltibrant gimahalta, heribrantes sunu; her uuas heroro man,',
        'ferahes frotoro; her fragen gistuont',
        'fohem uuortum, wer sin fater wari',
        'fireo in folche …',
      ],
      uebersetzung: [
        'Das hört’ ich sagen …,',
        'Zum Zweikampf heischten sich',
        'Hildebrand und Hadubrand zwischen zwei Heeren.',
        'Sohn und Vater besorgten ihre Rüstung,',
        'Bereiteten ihr Schlachtkleid, gürteten die Schwerter an,',
        'Die Recken, über die Ringe; dann ritten sie zum Kampfe.',
        'Hildebrand erhob das Wort: er war der hehrere Mann,',
        'In der Welt erfahrener, zu fragen begann er',
        'Mit wenigen Worten, wer sein Vater wäre',
        'Der Helden im Volke.',
      ],
      quelleOriginal: QuelleInfo('Deutsche Wikisource',
          'https://de.wikisource.org/wiki/Hildebrandslied',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo('Gotthold Bötticher, 1891',
          'https://archive.org/details/hildebrandsliedundwaltharilied2ed',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/hildebrand.webp',
      breite: 800,
      hoehe: 1090,
      text: 'Die erste Seite des Hildebrandsliedes, geschrieben um 830 in '
          'Fulda.',
      herkunft: 'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Hildebrandslied1.jpg',
    ),
  ),
  AltesWerk(
    kurz: 'Eine Seherin erzählt Odin, wie die Welt entstand und wie sie '
        'untergehen wird. Das Lied eröffnet die Edda.',
    text: AltText(
      info: AltTextInfo(
        id: 'voluspa',
        titel: 'Der Seherin Ausspruch',
        stelle: 'Edda, Völuspá, Strophen 1 und 3',
        sprache: 'non',
        sprachName: 'Altnordisch',
        kultur: 'Nordische Welt',
      ),
      original: [
        'Hljóðs bið ek allar',
        'helgar kindir,',
        'meiri ok minni',
        'mögu Heimdallar;',
        'viltu, at ek, Valföðr!',
        'vel framtelja',
        'forn spjöll fíra,',
        'þau er fremst um man.',
        '',
        'Ár var alda',
        'þar er Ýmir bygði,',
        'vara sandr né sær',
        'né svalar unnir,',
        'jörð fannsk æva',
        'né upphiminn,',
        'gap var ginnunga,',
        'en gras hvergi.',
      ],
      uebersetzung: [
        'Allen Edeln gebiet ich Andacht,',
        'Hohen und Niedern von Heimdalls Geschlecht;',
        'Ich will Walvaters Wirken künden,',
        'Die ältesten Sagen, der ich mich entsinne.',
        '',
        'Einst war das Alter, da Ymir lebte:',
        'Da war nicht Sand nicht See, nicht salzge Wellen,',
        'Nicht Erde fand sich noch Überhimmel,',
        'Gähnender Abgrund und Gras nirgend.',
      ],
      quelleOriginal: QuelleInfo(
          'Isländische Wikisource, Text nach Sophus Bugge',
          'https://is.wikisource.org/wiki/V%C3%B6lusp%C3%A1',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo(
          'Karl Simrock, 1876',
          'https://de.wikisource.org/wiki/Die_Edda_(Simrock_1876)/%C3%84ltere_E'
              'dda/V%C3%B6lusp%C3%A2',
          lizenz: 'gemeinfrei'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/edda.webp',
      breite: 800,
      hoehe: 525,
      text: 'Der Codex Regius aus Island, geschrieben um 1270. In ihm stehen '
          'die Lieder der Edda.',
      herkunft: 'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Codex_Regius_of_Eddaic_Poe'
          'ms.jpg',
    ),
  ),
  AltesWerk(
    kurz: 'Das Buch der K’iche’ in Guatemala. Um 1701 schrieb ein spanischer '
        'Mönch den Text ab, seither steht er in zwei Spalten. Die K’iche’ '
        'leben heute noch dort und sprechen ihre Sprache.',
    text: AltText(
      info: AltTextInfo(
        id: 'popolvuh',
        titel: 'Alles war still',
        stelle: 'Popol Vuh, Anfang der Schöpfung',
        sprache: 'quc',
        sprachName: 'K’iche’',
        kultur: 'K’iche’-Maya, Guatemala',
      ),
      original: [
        'Are u tzihoxic vae ca ca tzinin-oc, ca ca chamam-oc,',
        'ca tzinonic; ca ca zilanic, ca ca lolinic, ca tolona puch u pa cah.',
        'Vae cute nabe tzih, nabe uchan.',
        'Ma-habi-oc hun vinak, hun chicop; tziquin, car, tap, che, abah,',
        'hul, civan, quim, qichelah: xa-utuquel cah qolic.',
        'Mavi calah u vach uleu;',
        'xa-utuquel remanic palo, u pa cah ronohel.',
      ],
      uebersetzung: [
        'Dies ist die Erzählung, wie alles in der Schwebe war, alles ruhig,',
        'in Stille, ohne Bewegung, und leer war der Himmel.',
        'Und dies ist das erste Wort, die erste Rede.',
        'Noch gab es keinen Menschen, kein Tier, keine Vögel, Fische, Krebse,',
        'keinen Baum, keinen Stein, keine Schlucht, kein Gras und keinen '
            'Wald.',
        'Nur der Himmel war da. Noch zeigte sich das Gesicht der Erde nicht.',
        'Nur das stille Meer war da und der ganze Raum des Himmels.',
      ],
      quelleOriginal: QuelleInfo(
          'Ausgabe von Charles Brasseur de Bourbourg, 1861',
          'https://archive.org/details/popolvuhlelivres00bras',
          lizenz: 'gemeinfrei'),
      quelleUebersetzung: QuelleInfo(
          'Für diese App übertragen nach der spanischen Fassung von Francisco '
              'Ximénez',
          'https://archive.org/details/lashistoriasdelo00xim'),
    ),
    bild: AktenBild(
      datei: 'ursprung/texte/popolvuh.webp',
      breite: 699,
      hoehe: 1000,
      text: 'Die Abschrift des Popol Vuh von Francisco Ximénez, um 1701. Links '
          'steht der Text auf K’iche’, rechts auf Spanisch.',
      herkunft: 'Francisco Ximénez, gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Popol_vuh.jpg',
    ),
  ),
];
