// What the peoples tell themselves: stories, sayings with their true origin
// and knowledge of plants, each with its source. Sacred or secret matters are
// left out on purpose, and where nothing is published the app says so.

import '../../../data/erklaert/erklaert_modell.dart' show Verweis;

class VolkStimme {
  const VolkStimme(this.titel, this.text, this.quelle, this.url);
  final String titel;
  final String text;
  final String quelle;
  final String url;
}

class VolkMehr {
  const VolkMehr({this.erzaehlung, this.spruch, this.heilwissen});
  final VolkStimme? erzaehlung;
  final VolkStimme? spruch;
  final VolkStimme? heilwissen;

  String get worte => [
        for (final s in [erzaehlung, spruch, heilwissen])
          if (s != null) '${s.titel} ${s.text}',
      ].join(' ');
}

/// Pages of the app that go on with a people.
const volkWege = <String, List<Verweis>>{
  'yolngu': [
    Verweis('Felsbilder in Australien', 'urzeit', 'australien'),
  ],
  'warlpiri': [
    Verweis('Felsbilder in Australien', 'urzeit', 'australien'),
  ],
  'anishinaabe': [
    Verweis('Krafttiere und Clans', 'erklaert', 'voelkerwissen/krafttiere'),
  ],
  'mbya': [
    Verweis('Nordenskiöld: Indianerleben', 'buch', 'nordenskioeld_indianer'),
  ],
  'maya': [
    Verweis('Zeitleiste: Die Zeitalter der Maya', 'urzeit', 'maya-zeitalter'),
  ],
  'ewenken': [
    Verweis(
        'Tengri, der ewige blaue Himmel', 'erklaert', 'voelkerwissen/tengri'),
  ],
};

/// Why nothing stands here for these peoples.
const volkOhneStimme = <String, String>{
  'sentinelesen': 'Die Sentinelesen wollen keinen Kontakt. Niemand hat je ihre '
      'Geschichten gehört, und niemand versteht ihre Sprache. Deshalb steht '
      'hier nichts. Wer ihnen etwas zuschreibt, hat es erfunden.',
  'jarawa':
      'Die Jarawa haben erst seit den 1990er Jahren mehr Kontakt nach außen. '
          'Eigene Erzählungen haben sie bisher nicht veröffentlicht, und wir '
          'geben nichts weiter, was andere über sie vermuten.',
  'ashaninka':
      'Hier haben wir noch keine Erzählung gefunden, bei der klar ist, wer '
          'sie erzählt hat und dass sie weitergegeben werden darf. Deshalb '
          'bleibt die Stelle frei.',
};

const volkMehr = <String, VolkMehr>{
  'samen': VolkMehr(
    erzaehlung: VolkStimme(
      'Johan Turi schreibt für sein Volk',
      'Johan Turi war Wolfsjäger und Rentierhirte. 1910 erschien sein Buch '
          '„Erzählung von den Samen“. Es war das erste weltliche Buch, das ein '
          'Same in einer samischen Sprache geschrieben hat. Er wollte, dass die '
          'Fremden endlich verstehen, wie sein Volk lebt, und erzählt von '
          'Wanderungen, Kindern, Liedern und unsichtbaren Wesen.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Johan_Turi',
    ),
    heilwissen: VolkStimme(
      'Engelwurz',
      'In der samischen Küche und Heilkunde hat die Engelwurz einen festen '
          'Platz. Man aß die jungen Stängel wie Gemüse. Wer sie sammelt, muss '
          'sie sicher vom tödlichen Wasserschierling unterscheiden können.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Angelica_archangelica',
    ),
  ),
  'nenzen': VolkMehr(
    erzaehlung: VolkStimme(
      'Num und Nga',
      'In den Erzählungen der Nenzen gehört Num der Himmel. Sein Gegenüber '
          'ist Nga, der Herr der Unterwelt. In einer Fassung erschaffen beide '
          'gemeinsam die Welt und streiten dabei. Darum gibt es auf ihr Gutes '
          'und Schweres.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Nga_(god)',
    ),
  ),
  'ewenken': VolkMehr(
    erzaehlung: VolkStimme(
      'Der Vogel, der Erde holte',
      'Am Anfang war nur Wasser. Zwei Brüder lebten dort. Der jüngere '
          'schickte den Seetaucher in die Tiefe, und der brachte im Schnabel ein '
          'wenig Erde herauf. Daraus wurde das Land. Der ältere Bruder Chargi '
          'wurde zum Herrn der unteren Welt.',
      'Atlas der Völker des russischen Nordens',
      'https://atlaskmns.ru/page/en/people_evenki_spirit.html',
    ),
  ),
  'tschuktschen': VolkMehr(
    erzaehlung: VolkStimme(
      'Der Rabe und seine Frau',
      'Rabe und seine Frau waren die ersten. Niemand hatte sie gemacht. Der '
          'Frau war langweilig, und sie brachte im Schlaf Zwillinge zur Welt. Da '
          'wollte auch Rabe etwas erschaffen. Er flog los, und was er fallen '
          'ließ, wurde zu Land. Es war flach und ohne Süßwasser, also flog er '
          'noch einmal, für die Berge und die Flüsse. Waldemar Bogoras hat das '
          'um 1900 bei den Tschuktschen aufgeschrieben.',
      'Bogoras: Chukchee Mythology, 1910',
      'https://sacred-texts.com/asia/cm/index.htm',
    ),
  ),
  'niwchen': VolkMehr(
    erzaehlung: VolkStimme(
      'Erzählen in vielen Formen',
      'Die Niwchen unterscheiden genau, wie jemand erzählt. Ein Tylgund '
          'berichtet, was die Vorfahren erlebt haben. Ein Nastund wird beim '
          'Erzählen erfunden und kann eine ganze Nacht dauern. Der '
          'Schriftsteller Wladimir Sangi, selbst Niwche, hat viele Geschichten '
          'gesammelt und für seine Sprache ein Alphabet mitgeschaffen.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Nivkh_mythology',
    ),
  ),
  'ainu': VolkMehr(
    erzaehlung: VolkStimme(
      'Das Lied der Eule',
      'Die junge Ainu-Frau Chiri Yukie schrieb Anfang der 1920er Jahre '
          'dreizehn Götterlieder auf, die sie von ihrer Großmutter kannte. Sie '
          'starb mit 19 Jahren, kurz nachdem sie fertig war. Im ersten Lied '
          'singt der Eulengott selbst. Er schenkt sich einem armen Jungen mit '
          'einem schlichten Holzbogen, während die reichen Kinder leer ausgehen, '
          'und füllt in der Nacht das Haus der Familie mit Schätzen.',
      'Chiri Yukie und Kyoko Selden: The Song the Owl God Himself Sang',
      'https://www.cambridge.org/core/journals/asia-pacific-journal/article/s'
          'ong-the-owl-god-himself-sang-an-ainu-tale/F91C1945DA7FE9469A323B99F8CA'
          '72E9',
    ),
    spruch: VolkStimme(
      'Ein altes Sprichwort',
      'Alles auf dieser Welt hat eine Aufgabe. So wird am Akan-See ein '
          'bekannter Spruch der Ainu übersetzt. Er gilt auch für Mücken und '
          'Unkraut.',
      'Akan-See: What to know about Ainu culture',
      'https://en.kushiro-lakeakan.com/overview/8585',
    ),
    heilwissen: VolkStimme(
      'Pfeilgift aus Eisenhut',
      'Die Jäger bestrichen ihre Pfeile mit einem Gift aus der Wurzel des '
          'Eisenhuts, das sie Surku nannten. Jede Familie hütete ihr eigenes '
          'Rezept. Auch der Eisenhut in unseren Gärten ist eine der giftigsten '
          'Pflanzen Europas.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Ainu_people',
    ),
  ),
  'santal': VolkMehr(
    erzaehlung: VolkStimme(
      'Eine Gans bringt die Erde',
      'Thakur Jiu setzte das erste Paar auf eine Bergspitze, als es nur '
          'Wasser und Himmel gab. Es waren Pilchu Haram und Pilchu Budhi. Eine '
          'Gans holte Schlamm aus der Tiefe, und daraus wurde Land. In anderen '
          'Fassungen helfen Fisch, Schildkröte und Regenwurm, und das erste Paar '
          'schlüpft aus den Eiern zweier Vögel.',
      'Bildrolle und Erzählung bei Google Arts and Culture',
      'https://artsandculture.google.com/asset/the-origin-of-the-shantal-luft'
          'a-chitrakar/mAGa-0ts4aySew',
    ),
    heilwissen: VolkStimme(
      'Tausende Blätter aus eigener Hand',
      'Der Norweger Paul Olaf Bodding ließ ab 1890 Santal ihre eigenen '
          'Geschichten und Heilmittel aufschreiben. Daraus entstanden drei Bände '
          'über die Medizin der Santal. Die Blätter liegen heute in Oslo.',
      'Nationalbibliothek Norwegen: Santali-Handschriften',
      'https://www.nb.no/en/research/santali-manuscripts-and-cultural-heritag'
          'e/relevant-literature/',
    ),
  ),
  'ngaju': VolkMehr(
    erzaehlung: VolkStimme(
      'Nashornvogel und Wasserschlange',
      'Mahatala wohnt oben, sein Zeichen ist der Nashornvogel. Jata wohnt '
          'unten im Wasser, ihr Zeichen ist die Schlange. Zusammen schufen sie '
          'die Welt. In ihrer Mitte wuchs der Lebensbaum mit goldenen Blättern '
          'und Früchten aus Elfenbein. Bis heute hängt der Baum als Bild an '
          'vielen Häusern und steht für das Gleichgewicht zwischen Menschen, '
          'Geistern und Natur.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Kaharingan',
    ),
  ),
  'san': VolkMehr(
    erzaehlung: VolkStimme(
      'Das Mädchen, das die Sterne machte',
      'Ein Mädchen der ersten Menschen war allein in der Hütte und wünschte '
          'sich Licht für die Heimkehrenden. Da griff es in die Asche und warf '
          'sie in den Himmel. Sie wurde zur Milchstraße. Der Erzähler ǁKabbo '
          'gehörte zu den ǀXam, deren Sprache heute verstummt ist. Wilhelm Bleek '
          'und Lucy Lloyd haben seine Worte in den 1870er Jahren in Kapstadt '
          'Satz für Satz aufgeschrieben.',
      'Das Archiv von Bleek und Lloyd, Universität Kapstadt',
      'https://digitalbleeklloyd.uct.ac.za/',
    ),
    heilwissen: VolkStimme(
      'Hoodia',
      'San-Jäger kauten auf langen Wegen den Stamm einer Wüstenpflanze, um '
          'den Hunger zu vergessen. Ein Forschungsinstitut meldete darauf ein '
          'Patent an, ohne sie zu fragen. 2002 wurden ihre Rechte anerkannt, und '
          'man sagte ihnen einen Anteil zu. Vor Schlankheitsmitteln mit Hoodia '
          'warnen Fachleute, denn eine Wirkung ist nicht gezeigt.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Hoodia_gordonii',
    ),
  ),
  'hadza': VolkMehr(
    erzaehlung: VolkStimme(
      'Vier Zeitalter',
      'Zuerst lebten behaarte Riesen, die Akakaanebe. Sie hatten kein Feuer '
          'und liefen dem Wild nach, bis es umfiel. Dann kamen Menschen ohne '
          'Haare, die Feuer machten. Die dritten trafen auf Fremde und tauschten '
          'Honig gegen Eisen. Die vierten sind die von heute.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Hadza_people',
    ),
  ),
  'massai': VolkMehr(
    erzaehlung: VolkStimme(
      'Wie die Rinder vom Himmel kamen',
      'Am Anfang waren Himmel und Erde durch einen Strick verbunden. Gott '
          'ließ daran die Rinder herab und gab sie den Massai. Ein Jäger vom '
          'Nachbarvolk wurde neidisch und schoss den Strick durch. Seitdem ist '
          'der Himmel fern. Alfred Hollis hat solche Erzählungen 1905 in der '
          'Sprache der Massai veröffentlicht.',
      'Hollis: The Masai, their Language and Folklore, 1905',
      'https://library.si.edu/digital-library/book/masaitheirlangua00holl',
    ),
    spruch: VolkStimme(
      'Ein Sprichwort',
      'Das Zebra nimmt seine Streifen überallhin mit. Wer du bist, legst du '
          'nicht ab, nur weil du umziehst.',
      'Maasai-Sprichwörter, gesammelt in Kenia',
      'https://afriprov.tangaza.ac.ke/wp-content/uploads/2008/11/A-collection'
          '-of-100-Maasai-Proverbs.pdf',
    ),
  ),
  'himba': VolkMehr(
    erzaehlung: VolkStimme(
      'Der Baum der Ahnen',
      'Himba und Herero erzählen, dass Mukuru und seine Frau aus einem '
          'Omumborombonga-Baum gestiegen sind, zusammen mit den ersten Rindern. '
          'Botaniker nennen ihn Leadwood. Manche Bäume werden über tausend Jahre '
          'alt. Ältere grüßten ihn, wenn sie vorbeikamen.',
      'Travel News Namibia über die Herero',
      'https://travelnewsnamibia.com/?p=917651',
    ),
    heilwissen: VolkStimme(
      'Otjize',
      'Die rote Creme aus Butterfett und Ocker hält die Haut sauber, wo '
          'Wasser zu kostbar zum Waschen ist. Sie schützt vor Sonne und Insekten '
          'und gilt als schön.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Himba_people',
    ),
  ),
  'tuareg': VolkMehr(
    erzaehlung: VolkStimme(
      'Tin Hinan, Mutter der Zelte',
      'Eine Frau ritt mit ihrer Dienerin Takamat durch die Wüste nach Süden. '
          'Fast wären sie verhungert. Da fand Takamat Körner in den Bauten der '
          'Ameisen. Viele Familien der Tuareg führen sich auf Tin Hinan zurück. '
          '1925 öffnete man bei Abalessa in Algerien ein altes Grab. Darin lag '
          'eine Frau mit reichem Schmuck.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Tin_Hinan',
    ),
    spruch: VolkStimme(
      'Ein Sprichwort',
      'Das Wort eines Freundes lässt dich weinen, das Wort eines Feindes '
          'lässt dich lachen. Gemeint ist: Der Freund sagt dir die Wahrheit.',
      'African Proverbs, Nairobi',
      'https://afriprov.tangaza.ac.ke/january-2006-proverb-qthe-word-of-a-fri'
          'end-makes-you-cry-the-word-of-an-enemy-makes-you-laughq-tuareg-algeria'
          '-burkina-faso-mali-mauritania-niger/',
    ),
  ),
  'baka': VolkMehr(
    erzaehlung: VolkStimme(
      'Komba und Jengi',
      'Komba hat alles gemacht, und der Wald gehört ihm. Zwischen Komba und '
          'den Menschen steht Jengi, der Geist des Waldes. Er beschützt wie ein '
          'Vater und straft, wer dem Wald schadet. Was bei der Einweihung in '
          'Jengi geschieht, behalten die Baka für sich.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Baka_people_(Cameroon_and_Gabon)',
    ),
    heilwissen: VolkStimme(
      'Pflanzen für die Kinder',
      'Die Baka bereiten Blätter und Rinden als Trank oder Brei zu, vor '
          'allem für kranke Kinder. Weil viele Familien ihren Wald nicht mehr '
          'betreten dürfen, geht dieses Wissen verloren.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Baka_people_(Cameroon_and_Gabon)',
    ),
  ),
  'yolngu': VolkMehr(
    erzaehlung: VolkStimme(
      'Die Reise der Djang’kawu',
      'Zwei Schwestern und ihr Bruder kamen im Kanu von der Insel Baralku. '
          'Der Morgenstern zeigte ihnen den Weg. Bei Yalangbara stießen sie ihre '
          'Grabstöcke in den Sand, und süßes Wasser sprudelte hervor. Aus den '
          'Stöcken wurden Bäume. Auf ihrer Wanderung gaben sie dem Land und den '
          'Familien ihre Namen. Das ist der Teil der Geschichte, den die '
          'Familien öffentlich erzählen.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Djanggawul',
    ),
  ),
  'warlpiri': VolkMehr(
    erzaehlung: VolkStimme(
      'Die Sieben Schwestern',
      'Sieben Schwestern der Napaljarri laufen über den Himmel. Ein Mann '
          'verfolgt sie, denn er ist in sie verliebt. Am Ende verwandeln sie '
          'sich in Feuer und steigen auf. Du siehst sie als Siebengestirn. Die '
          'Familien aus Yuendumu malen diese Geschichte. Manche Teile gehören '
          'nur den Eingeweihten und werden nicht erzählt.',
      'Alma Nungarrayi Granites bei Google Arts and Culture',
      'https://artsandculture.google.com/story/wwWRxr-PXZKlmg',
    ),
  ),
  'maori': VolkMehr(
    erzaehlung: VolkStimme(
      'Himmel und Erde werden getrennt',
      'Rangi, der Himmel, und Papa, die Erde, hielten sich so fest umarmt, '
          'dass ihre Kinder im Dunkeln lebten. Viele versuchten, sie zu trennen. '
          'Erst Tāne, der Gott des Waldes, schaffte es. Er stemmte die Schultern '
          'gegen die Erde und die Füße gegen den Himmel. Seitdem weint Rangi '
          'Regen, und Papas Seufzer steigen als Nebel auf.',
      'Te Ara, Enzyklopädie Neuseelands',
      'https://teara.govt.nz/en/ranginui-the-sky',
    ),
    spruch: VolkStimme(
      'Was ist das Wichtigste?',
      '„He aha te mea nui o te ao? He tangata, he tangata, he tangata.“ Was '
          'ist das Wichtigste auf der Welt? Es sind die Menschen, die Menschen, '
          'die Menschen. Der Spruch wird Meri Ngāroto zugeschrieben. Er beginnt '
          'mit dem Bild des Flachsbuschs: Wer das Herz herausreißt, dem singt '
          'kein Glockenvogel mehr.',
      'Zeitschrift für Neuseelandstudien, Victoria University',
      'https://ojs.victoria.ac.nz/jnzs/article/download/471/381/428',
    ),
    heilwissen: VolkStimme(
      'Rongoā',
      'So heißt die Heilkunde der Māori. Dazu gehören Pflanzen, Massage und '
          'Gebet. Kawakawa wurde bei Zahnweh gekaut, Harakeke-Saft kam auf '
          'Wunden. Heilkundige arbeiten heute oft neben Ärztinnen und Ärzten.',
      'Te Ara: Rongoā, medicinal use of plants',
      'https://teara.govt.nz/en/rongoa-medicinal-use-of-plants',
    ),
  ),
  'hawaiier': VolkMehr(
    erzaehlung: VolkStimme(
      'Hāloa, der ältere Bruder',
      'Das erste Kind von Wākea und Hoʻohōkūkalani kam tot zur Welt. Sie '
          'begruben es neben dem Haus, und aus dem Grab wuchs die Taropflanze. '
          'Das zweite Kind bekam denselben Namen, Hāloa, und wurde der Vorfahr '
          'der Menschen. Darum ist der Taro der ältere Bruder. Wer ihn pflegt, '
          'den ernährt er.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/H%C4%81loa',
    ),
    spruch: VolkStimme(
      'Nummer 531',
      '„He aliʻi ka ʻāina, he kauā ke kanaka.“ Das Land ist der Häuptling, '
          'der Mensch sein Diener. Mary Kawena Pukui, selbst Hawaiierin, hat '
          'fast dreitausend solcher Sprüche gesammelt. Dieser trägt die Nummer '
          '531.',
      'Hawaiian Words, nach Pukui',
      'https://hawaiian-words.com/word/he-alii-ka-aina-he-kaua-ke-kanaka',
    ),
  ),
  'rapanui': VolkMehr(
    erzaehlung: VolkStimme(
      'Der Traum des Haumaka',
      'Im Land Hiva träumte Haumaka, sein Geist sei übers Meer geflogen und '
          'habe eine Insel gefunden. König Hotu Matuʻa schickte sieben junge '
          'Männer aus. Sie fanden die Insel. Dann kam der König selbst mit '
          'seiner Frau und zwei großen Booten.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Hotu_Matu%CA%BBa',
    ),
  ),
  'korowai': VolkMehr(
    erzaehlung: VolkStimme(
      'Die Welt aus einem Schwein',
      'Der Schöpfer Ginol machte die Welt aus dem Körper des Schweins Faül. '
          'Vorher hatte es schon vier andere Welten gegeben, die er zerstörte. '
          'Im Alltag spielt Ginol kaum eine Rolle. Wichtiger sind die Geister '
          'der Verstorbenen.',
      'Steckbrief der Korowai, Universität Missouri',
      'https://dice.missouri.edu/assets/docs/papuan/Korowai.pdf',
    ),
  ),
  'dani': VolkMehr(
    erzaehlung: VolkStimme(
      'Vogel und Schlange',
      'Einst liefen Vogel und Schlange um die Wette. Es ging darum, wie die '
          'Menschen leben sollten. Hätte die Schlange gewonnen, könnten wir uns '
          'häuten und immer wieder jung werden. Doch der Vogel gewann. Darum '
          'müssen Menschen sterben wie die Vögel.',
      'Über den Film Dead Birds, 1963',
      'https://www.d.umn.edu/cla/faculty/troufs/anth1604/video/Dead_Birds.htm'
          'l',
    ),
  ),
  'inuit': VolkMehr(
    erzaehlung: VolkStimme(
      'Die Frau am Meeresgrund',
      'Ein Vater warf seine Tochter aus dem Kajak. Als sie sich am Rand '
          'festhielt, schlug er ihr die Finger ab. Aus den Fingern wurden '
          'Robben, Walrosse und Wale. Sie selbst sank auf den Grund und herrscht '
          'seitdem über die Tiere. Sind die Menschen rücksichtslos, verfangen '
          'sich die Tiere in ihrem Haar, und niemand fängt mehr etwas. Dann muss '
          'ein Schamane hinab und es kämmen.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Sedna_(mythology)',
    ),
    spruch: VolkStimme(
      'Aua antwortet',
      'Der Forscher Knud Rasmussen fragte den Schamanen Aua um 1922 nach '
          'seinem Glauben. Aua führte ihn hinaus in den Schneesturm und fragte '
          'zurück, warum das Wetter so sei. Dann sagte er sinngemäß: Wir glauben '
          'nicht an einen einzigen Geist, so wie ihr. Wir fürchten. Wir fürchten '
          'das Wetter, dem wir die Nahrung abringen müssen.',
      'Rasmussen: Intellectual Culture of the Iglulik Eskimos, 1929',
      'https://archive.org/details/intellectualcult00rasm',
    ),
  ),
  'yupik': VolkMehr(
    erzaehlung: VolkStimme(
      'Der Mann in der Erbsenschote',
      'Vier Tage lag der erste Mensch zusammengerollt in der Schote einer '
          'Strandplatterbse. Am fünften Tag platzte sie auf, und er stand '
          'erwachsen da. Da kam der Rabe geflogen, schob seinen Schnabel wie '
          'eine Maske hoch und wunderte sich, denn so etwas hatte er nicht '
          'gemacht. Er gab ihm zu essen und formte aus Lehm Tiere und eine Frau. '
          'Edward Nelson schrieb die Geschichte vor 1900 an der Beringstraße auf.',
      'Myths and Legends of Alaska, Project Gutenberg',
      'https://www.gutenberg.org/ebooks/47146',
    ),
  ),
  'navajo': VolkMehr(
    erzaehlung: VolkStimme(
      'Der lange Weg und die Rückkehr',
      '1864 trieb die Armee Tausende Diné zu Fuß in ein Lager bei Fort '
          'Sumner. Viele starben. 1868 verhandelten sie mit General Sherman. Ihr '
          'Sprecher Barboncito erreichte, dass sie in ihr Land zwischen den vier '
          'heiligen Bergen zurückkehren durften. Das gelang kaum einem anderen '
          'Volk.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Barboncito',
    ),
    spruch: VolkStimme(
      'Barboncito, 1868',
      '„Unsere Großväter haben nie daran gedacht, in einem anderen Land als '
          'unserem eigenen zu leben.“ So steht es im Protokoll der Verhandlung. '
          'Hier weiß man also genau, wer es wann gesagt hat.',
      'Navajo Times: Sherman und Barboncito',
      'https://navajotimes.com/reznews/sherman-vs-barboncito/',
    ),
    heilwissen: VolkStimme(
      'Asche im Maisbrei',
      'Viele Familien mischen Asche von Wacholderzweigen in den blauen '
          'Maisbrei. Messungen zeigen, dass sie sehr viel Kalzium enthält. Das '
          'hilft, denn viele vertragen keine Milch.',
      'NPR: Juniper ash',
      'https://www.npr.org/sections/thesalt/2017/08/21/544191316/to-get-calci'
          'um-navajos-burn-juniper-branches-to-eat-the-ash',
    ),
  ),
  'lakota': VolkMehr(
    erzaehlung: VolkStimme(
      'Die Weiße Büffelkalbfrau',
      'In einer Zeit des Hungers trafen zwei junge Männer auf eine Frau in '
          'weißem Leder. Der eine wollte sie anfassen und zerfiel zu Staub. Den '
          'anderen schickte sie voraus. Sie brachte dem Volk die heilige Pfeife '
          'und zeigte, wie man mit ihr betet. Beim Weggehen wälzte sie sich auf '
          'der Erde und wurde zu einem weißen Büffelkalb.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/White_Buffalo_Calf_Woman',
    ),
    spruch: VolkStimme(
      'Luther Standing Bear, 1933',
      'Der alte Lakota war klug, schrieb er. Er wusste, dass das Herz eines '
          'Menschen fern von der Natur hart wird. Luther Standing Bear wuchs '
          'noch in der Prärie auf und schrieb später Bücher. Die „Weissagung der '
          'Cree“ und viele andere Indianersprüche haben keinen so klaren '
          'Ursprung.',
      'Über das Kapitel „Nature“ aus Land of the Spotted Eagle',
      'https://scalar.usc.edu/works/micro-landscapes-of-the-anthropocene/clos'
          'e-reading-nature-by-luther-standing-bear',
    ),
  ),
  'cherokee': VolkMehr(
    erzaehlung: VolkStimme(
      'Warum es Heilpflanzen gibt',
      'Früher verstanden sich Menschen und Tiere. Dann begannen die Menschen '
          'zu jagen, ohne um Verzeihung zu bitten. Da hielten die Tiere Rat und '
          'schickten ihnen zur Strafe die Krankheiten. Die Pflanzen aber hatten '
          'Mitleid. Jeder Baum und jedes Kraut versprach, gegen eine Krankheit '
          'zu helfen. James Mooney hat das um 1890 bei den Cherokee '
          'aufgeschrieben.',
      'Mooney: The Origin of Disease and Medicine',
      'https://pressbooks.pub/openamlit/chapter/the-origin-of-disease-and-med'
          'icine',
    ),
    spruch: VolkStimme(
      'Die zwei Wölfe sind nicht von hier',
      'Überall liest man, ein alter Cherokee habe von zwei Wölfen im Herzen '
          'erzählt, und es gewinne der, den du fütterst. Die Geschichte stammt '
          'nach allem, was man findet, von christlichen Predigern aus den 1960er '
          'und 1970er Jahren. Billy Graham erzählte sie 1978 noch von einem '
          'Fischer mit zwei Hunden.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Two_Wolves',
    ),
  ),
  'hopi': VolkMehr(
    erzaehlung: VolkStimme(
      'Die Wahl der Maiskolben',
      'Als die Menschen in diese Welt heraufstiegen, bot Màasaw ihnen '
          'Maiskolben an. Die anderen griffen nach den großen. Für die Hopi '
          'blieb der kleine blaue. Er steht für ein hartes Leben, das lange '
          'hält. Jeder Clan der Hopi kennt dazu seine eigene Geschichte.',
      'Amt der Hopi für ihr Kulturerbe',
      'https://www8.nau.edu/hcpo-p/knowledge.html',
    ),
    spruch: VolkStimme(
      'Wer auf wen wartet',
      '„Wir sind die, auf die wir gewartet haben.“ Das wird oft als '
          'Botschaft der Hopi-Ältesten verbreitet. Der Satz steht schon 1978 in '
          'einem Gedicht der Schriftstellerin June Jordan über Frauen in '
          'Südafrika.',
      'June Jordan: Poem for South African Women',
      'https://poets.org/poem/poem-south-african-women',
    ),
  ),
  'cree': VolkMehr(
    erzaehlung: VolkStimme(
      'Wîsahkêcâhk und die Flut',
      'Wîsahkêcâhk ist klug, hungrig und oft sein eigenes Opfer. In seiner '
          'bekanntesten Geschichte löst er eine große Flut aus, die die alte '
          'Welt zerstört.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Wisakedjak',
    ),
    spruch: VolkStimme(
      'Der Spruch vom letzten Baum',
      '„Erst wenn der letzte Baum gerodet ist“ heißt überall Weissagung der '
          'Cree. Eine alte Weissagung ist es nicht. Gedruckt findet man den '
          'Gedanken zuerst 1972 in einem Gespräch mit der Filmemacherin Alanis '
          'Obomsawin. Sie gehört zu den Abenaki. Der Gedanke bleibt trotzdem '
          'wahr.',
      'Quote Investigator',
      'https://quoteinvestigator.com/2011/10/20/last-tree-cut/',
    ),
  ),
  'anishinaabe': VolkMehr(
    erzaehlung: VolkStimme(
      'Nanabozho',
      'Nanabozho ist der große Hase, halb Geist, halb Mensch. Er hilft, die '
          'Welt nach der Flut neu zu machen, gibt Pflanzen und Tieren Namen und '
          'fällt selbst auf jeden Streich herein. In vielen Familien werden '
          'seine Geschichten nur erzählt, solange Schnee liegt.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Nanabozho',
    ),
    heilwissen: VolkStimme(
      'Frances Densmore hört zu',
      'Um 1910 bis 1925 fragte die Forscherin Frances Densmore Frauen und '
          'Männer der Chippewa nach ihren Pflanzen. Sie schrieb zu jeder den '
          'Namen, den Zweck und die Person auf, die es ihr gesagt hatte. Ihr '
          'Buch von 1928 ist frei zu lesen.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Frances_Densmore',
    ),
  ),
  'haida': VolkMehr(
    erzaehlung: VolkStimme(
      'Der Rabe stiehlt das Licht',
      'Grauer Adler hielt Sonne, Mond, Sterne, Süßwasser und Feuer in seinem '
          'Haus versteckt. Der Rabe war damals noch weiß. Er schmeichelte sich '
          'ein, schnappte sich alles und floh durch das Rauchloch. Er hängte die '
          'Lichter an den Himmel und ließ das Wasser fallen, daraus wurden die '
          'Seen. Vom Rauch des Feuers wurde er schwarz.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Raven_Tales',
    ),
    spruch: VolkStimme(
      'Alles hängt zusammen',
      '„Gina ʼwaadluxan gud ad kwaagid.“ Alles hängt von allem anderen ab. '
          'Nach diesem Grundsatz verwalten die Haida und Kanada gemeinsam das '
          'Schutzgebiet Gwaii Haanas.',
      'Parks Canada und Haida: Leitgedanken von Gwaii Haanas',
      'https://parks.canada.ca/pn-np/bc/gwaiihaanas/info/principes-principles',
    ),
    heilwissen: VolkStimme(
      'Igelkraftwurz',
      'Ein Strauch voller Stacheln gilt bei Haida und Tlingit als wichtigste '
          'Heilpflanze. Die innere Rinde wird als Tee und Salbe genutzt, ein '
          'Stück über der Tür soll schützen. Für Menschen nachgewiesen ist eine '
          'Wirkung bisher nicht, und die Pflanze wächst sehr langsam. Wer sie '
          'kauft, schadet oft dem Bestand.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Oplopanax_horridus',
    ),
  ),
  'nahua': VolkMehr(
    erzaehlung: VolkStimme(
      'Fünf Sonnen',
      'Vier Welten gab es vor unserer. Die erste endete durch Jaguare, die '
          'zweite durch Wind, die dritte durch Feuerregen, die vierte durch '
          'Wasser. Damit die fünfte Sonne aufging, sprang in Teotihuacan ein '
          'armer, kranker Gott ins Feuer, während der reiche zögerte. Sie wird '
          'einmal durch Erdbeben enden.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Five_Suns',
    ),
    spruch: VolkStimme(
      'Aus den Cantares Mexicanos',
      '„Cuix oc nelli nemohua in tlalticpac?“ Lebt man wirklich auf der '
          'Erde? Nicht für immer, nur eine kurze Weile. So heißt es in den '
          'Liedern, die im 16. Jahrhundert auf Nahuatl aufgeschrieben wurden. '
          'Viele schreiben diese Verse dem Dichterkönig Nezahualcóyotl zu.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Cantares_Mexicanos',
    ),
    heilwissen: VolkStimme(
      'Das Buch von 1552',
      'Der Heilkundige Martín de la Cruz schrieb auf Nahuatl ein Buch über '
          'rund 250 Pflanzen, Juan Badiano übersetzte es ins Lateinische. Es ist '
          'das älteste Heilpflanzenbuch Amerikas. Farbige Bilder zeigen jede '
          'Pflanze mit Wurzel und Boden.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Libellus_de_Medicinalibus_Indorum_Herbis',
    ),
  ),
  'maya': VolkMehr(
    erzaehlung: VolkStimme(
      'Menschen aus Mais',
      'Die Götter formten Menschen aus Lehm, aber sie zerflossen. Dann '
          'schnitzten sie welche aus Holz, doch die hatten kein Herz und dankten '
          'nicht. Beim dritten Mal nahmen sie gelben und weißen Mais. Das waren '
          'die ersten vier Männer, und sie sahen alles. So erzählt es das Popol '
          'Vuh der Kʼicheʼ.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Popol_Vuh',
    ),
    spruch: VolkStimme(
      'In Lakʼech',
      '„Du bist mein anderes Ich“ gilt als alter Gruß der Maya. Bekannt '
          'gemacht hat ihn der Dichter Luis Valdez 1973 in einem langen Gedicht. '
          'Er hatte den Gedanken von dem Gelehrten Domingo Martínez Paredez, der '
          'selbst Maya sprach. Ob man sich früher so grüßte, ist nicht bekannt.',
      'Journal of Latinos and Education, Zusammenfassung',
      'https://drcintli.blogspot.com/2017/11',
    ),
    heilwissen: VolkStimme(
      'Die Biene ohne Stachel',
      'In Yucatán halten Familien die kleine Biene Xunan kab in hohlen '
          'Baumstämmen. Der Name bedeutet etwa Edle Frau Biene. Früher ernteten '
          'Priester den Honig zweimal im Jahr in einer eigenen Zeremonie. Weil '
          'der Wald mit seinen hohlen Bäumen verschwindet, ist sie selten '
          'geworden.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Melipona_beecheii',
    ),
  ),
  'quechua': VolkMehr(
    erzaehlung: VolkStimme(
      'Aus dem Titicacasee',
      'Die Sonne sah, wie roh die Menschen lebten. Da schickte sie ihre '
          'Kinder Manco Cápac und Mama Ocllo, die aus dem Titicacasee stiegen. '
          'Sie trugen einen goldenen Stab. Wo er in der Erde versank, sollten '
          'sie bleiben. Das war Cusco. So erzählte es Garcilaso de la Vega, '
          'dessen Mutter eine Inka war.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Manco_C%C3%A1pac',
    ),
    spruch: VolkStimme(
      'Drei Regeln',
      '„Ama sua, ama llulla, ama quella.“ Sei kein Dieb, sei kein Lügner, '
          'sei nicht faul. In Peru lernen das viele Kinder als Gesetz der Inka. '
          'Aus der Zeit der Inka selbst gibt es dazu keine Schrift, denn sie '
          'schrieben nicht mit Buchstaben.',
      'Aufsatz über die drei Grundsätze, Dialnet',
      'https://dialnet.unirioja.es/descarga/articulo/5157805.pdf',
    ),
    heilwissen: VolkStimme(
      'Chinarinde',
      'In den Anden wächst der Baum, dessen bittere Rinde gegen Malaria '
          'half. Im 17. Jahrhundert brachten Jesuiten sie nach Europa. 1820 fand '
          'man darin das Chinin. Es ist heute ein Arzneimittel und kann falsch '
          'dosiert sehr gefährlich sein.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Cinchona',
    ),
  ),
  'aymara': VolkMehr(
    erzaehlung: VolkStimme(
      'Die Zukunft liegt im Rücken',
      'Frag einen älteren Aymara nach gestern, und er zeigt nach vorn. Das '
          'Vergangene hat man gesehen, also liegt es vor den Augen. Die Zukunft '
          'kennt niemand, sie kommt von hinten. Forscher haben 2006 die Gesten '
          'gefilmt und bestätigt, dass es wirklich so gemeint ist.',
      'Núñez und Sweetser 2006, Bericht',
      'https://www.eurekalert.org/news-releases/813653',
    ),
    heilwissen: VolkStimme(
      'Die Kallawaya',
      'Nördlich des Titicacasees leben wandernde Heiler, die zu Fuß durch '
          'die Anden ziehen. Viele kennen rund 300 Pflanzen, einige das '
          'Doppelte. Für ihre Arbeit haben sie eine eigene Sprache. Die UNESCO '
          'hat ihr Wissen 2003 zum Erbe der Menschheit erklärt.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Kallawaya',
    ),
  ),
  'mbya': VolkMehr(
    erzaehlung: VolkStimme(
      'Zuerst war das Wort',
      'Ñamandu entstand in der Dunkelheit aus sich selbst. Ein Kolibri '
          'erfrischte ihn. Bevor es die Erde gab, schuf er die Sprache, und sie '
          'ist zugleich die Seele des Menschen. Der Häuptling Pablo Vera und '
          'andere erzählten das in den 1940er Jahren León Cadogan, der es 1959 '
          'auf Mbyá und Spanisch drucken ließ.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Ayvu_Rapyta',
    ),
  ),
  'yanomami': VolkMehr(
    erzaehlung: VolkStimme(
      'Davi Kopenawa erzählt',
      'Der Schamane Davi Kopenawa hat dem Forscher Bruce Albert auf Yanomami '
          'sein Leben erzählt. Auf Englisch heißt das Buch „The Falling Sky“, '
          'der fallende Himmel. Er sagt darin, dass der Himmel schon einmal '
          'herabgefallen ist. Schamanen halten ihn oben. Wenn der Wald zerstört '
          'wird und der letzte von ihnen stirbt, fällt er wieder.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Davi_Kopenawa_Yanomami',
    ),
    heilwissen: VolkStimme(
      'Ein Buch für die eigenen Kinder',
      'In den 1970er Jahren starben an Masern und Malaria viele Frauen, die '
          'die Heilpflanzen kannten. 2015 brachten junge Yanomami ein Handbuch '
          'in ihrer Sprache heraus. Sie hatten die Alten befragt, die es noch '
          'wussten.',
      'Handbuch der Yanomami-Heilmittel, Instituto Socioambiental',
      'https://artsandculture.google.com/story/JAXRKSOfv6hOJA',
    ),
  ),
  'kayapo': VolkMehr(
    erzaehlung: VolkStimme(
      'Am Seil vom Himmel',
      'Die ersten Kayapó lebten über den Wolken. Ein Jäger grub nach einem '
          'Gürteltier und stieß durch den Boden des Himmels. Unten sah er Wald '
          'und Flüsse. Sie knüpften ein langes Seil und kletterten hinab. Manche '
          'trauten sich nicht und blieben oben. Männer tragen bei Festen bis '
          'heute ein Seil im Haar, das daran erinnert.',
      'Museum in Parma: Mythos der Jäger und des Gürteltiers',
      'https://museocineseparma.org/en/scuole/kayapo-schede-didattiche/152-my'
          'th-of-the-hunters-and-the-armadillo',
    ),
    heilwissen: VolkStimme(
      '650 Heilpflanzen',
      'Die Kayapó nutzen rund um ihre Dörfer etwa 650 Pflanzen als Medizin '
          'und 250 als Nahrung. Viele wachsen auf alten Feldern, die nur '
          'scheinbar verlassen sind.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Kayapo_people',
    ),
  ),
  'piraha': VolkMehr(
    erzaehlung: VolkStimme(
      'Nur was jemand gesehen hat',
      'Der Sprachforscher Daniel Everett lebte viele Jahre bei den Pirahã '
          'und fand keine Geschichte über den Anfang der Welt. Er erklärt das '
          'so: Sie sprechen über das, was jemand selbst erlebt hat oder von '
          'einem Augenzeugen weiß. Andere Forscher widersprechen ihm in manchem.',
      'Everett 2005 in Current Anthropology',
      'https://doi.org/10.1086/431525',
    ),
  ),
  'mapuche': VolkMehr(
    erzaehlung: VolkStimme(
      'Zwei Schlangen',
      'Kai Kai, die Schlange des Meeres, ließ das Wasser steigen. Treng '
          'Treng, die Schlange der Erde, rief die Menschen auf die Berge und hob '
          'sie immer höher. Wer es nicht schaffte, wurde zum Fisch oder Vogel. '
          'Am Ende waren beide müde. Forscher vermuten, dass darin die '
          'Erinnerung an Erdbeben und Flutwellen steckt, die Chile oft treffen.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Legend_of_Trentren_Vilu_and_Caicai_Vilu',
    ),
    heilwissen: VolkStimme(
      'Canelo, der Winterbaum',
      'Der Canelo ist der heilige Baum der Mapuche und steht bei Zeremonien '
          'in der Mitte. 1578 sah der Kapitän John Wynter, dass die Menschen an '
          'der Magellanstraße die scharfe Rinde kauen. Er nahm sie mit, und '
          'Seeleute nutzten sie lange gegen Skorbut.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Drimys_winteri',
    ),
  ),
  'kogi': VolkMehr(
    erzaehlung: VolkStimme(
      'Die Mutter dachte die Welt',
      'Am Anfang war nur Meer, überall, und kein Licht. Die Große Mutter war '
          'in diesem Meer. Sie dachte alles, bevor es da war. Diese Welt der '
          'Gedanken heißt Aluna. Alles, was es gibt, hat dort seine Wurzel, '
          'sagen die Mamos, und wer etwas ändern will, muss dort beginnen.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Kogi_people',
    ),
    spruch: VolkStimme(
      'Nachricht an den jüngeren Bruder',
      '1990 ließen die Kogi ein Fernsehteam der BBC in ihr Land, um uns zu '
          'warnen: Wir sägen an dem, was alles am Leben hält. Als sich nichts '
          'änderte, riefen sie denselben Filmemacher noch einmal. Der zweite '
          'Film heißt „Aluna“ und kam 2012 heraus.',
      'Wikipedia',
      'https://en.wikipedia.org/wiki/Kogi_people',
    ),
  ),
};
