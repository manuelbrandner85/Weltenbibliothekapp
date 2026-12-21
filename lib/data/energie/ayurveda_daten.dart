// What Ayurveda recommends for each dosha: food, spices, the day and the
// seasons. The food lists follow the six tastes of the Charaka Samhita.

import '../akten/akten_modell.dart';
import 'ayurveda_fragen.dart';

const _charaka = 'https://www.carakasamhitaonline.com/index.php';

const ayurvedaMerkmale =
    AktenQuelle('Charaka Samhita, Vimana Sthana 8 (englisch)',
        '$_charaka/Rogabhishagjitiya_Vimana');
const _geschmack = AktenQuelle(
    'Charaka Samhita: Die sechs Geschmäcker (englisch)', '$_charaka/Rasa');
const _jahr = AktenQuelle('Charaka Samhita, Sutra Sthana 6 (englisch)',
    '$_charaka/Tasyashiteeya_Adhyaya');
const _tag = AktenQuelle(
    'Charaka Samhita: Der Tagesablauf (englisch)', '$_charaka/Dinacharya');
const _wiki = AktenQuelle(
    'Wikipedia: Ayurveda', 'https://de.wikipedia.org/wiki/Ayurveda');

const ayurvedaEssenQuellen = [_geschmack, _wiki];
const ayurvedaTagQuellen = [_tag];
const ayurvedaJahrQuellen = [_jahr];

class DoshaRat {
  const DoshaRat({
    required this.wesen,
    required this.zuviel,
    required this.fuerDich,
    required this.heute,
    required this.geschmack,
    required this.gut,
    required this.wenig,
    required this.gewuerze,
    required this.tag,
  });

  final String wesen;

  /// Signs that there is too much of it, in the words of the teaching.
  final String zuviel;
  final String fuerDich;
  final String heute;
  final String geschmack;
  final List<String> gut;
  final List<String> wenig;
  final List<String> gewuerze;
  final List<String> tag;
}

const doshaRat = <Dosha, DoshaRat>{
  Dosha.vata: DoshaRat(
    wesen: 'Vata ist das Prinzip der Bewegung. Menschen mit viel Vata sind '
        'schnell, lebendig und voller Einfälle. Sie lernen rasch und '
        'vergessen rasch. Kälte mögen sie nicht.',
    zuviel: 'Unruhe, Sorgen, leichter Schlaf, trockene Haut, kalte Hände.',
    fuerDich: 'Du bist beweglich im Körper und im Kopf. Was dir guttut, ist '
        'Wärme, Regelmäßigkeit und etwas, das dich erdet.',
    heute: 'Iss heute eine warme Mahlzeit zu einer festen Zeit, im Sitzen und '
        'ohne Handy.',
    geschmack: 'Süß, sauer und salzig beruhigen Vata. Bitter, scharf und herb '
        'vermehren es.',
    gut: [
      'Suppen, Eintöpfe und Brei',
      'Reis, Hafer und Weizen',
      'Gekochte Möhren, Süßkartoffeln, Kürbis',
      'Reife, süße Früchte, Datteln und Feigen',
      'Nüsse, Mandeln, Butter und gutes Öl',
    ],
    wenig: [
      'Rohkost und kalte Salate am Abend',
      'Trockenes wie Zwieback und Knäckebrot',
      'Eiskalte Getränke',
      'Viel Kaffee',
    ],
    gewuerze: ['Ingwer', 'Zimt', 'Kreuzkümmel', 'Fenchel', 'Kardamom', 'Salz'],
    tag: [
      'Steh jeden Tag zur gleichen Zeit auf.',
      'Reib dich vor dem Duschen mit warmem Sesamöl ein.',
      'Bewege dich sanft: Spazieren, Yoga, Qigong.',
      'Geh vor 22 Uhr ins Bett und halt die Füße warm.',
    ],
  ),
  Dosha.pitta: DoshaRat(
    wesen: 'Pitta ist das Prinzip der Umwandlung. Menschen mit viel Pitta '
        'sind wach, zielstrebig und haben großen Hunger. Hitze macht ihnen '
        'zu schaffen.',
    zuviel: 'Ungeduld, Ärger, Hitze, gerötete Haut, Sodbrennen.',
    fuerDich: 'In dir brennt ein gutes Feuer. Es hilft dir, Dinge zu Ende zu '
        'bringen. Was dir guttut, ist Kühle, Maß und eine Pause, bevor du '
        'gereizt wirst.',
    heute: 'Lass heute eine Sache unperfekt und geh stattdessen zehn Minuten '
        'in den Schatten oder an die frische Luft.',
    geschmack: 'Süß, bitter und herb beruhigen Pitta. Sauer, salzig und '
        'scharf vermehren es.',
    gut: [
      'Reis, Weizen und Gerste',
      'Gurke, Zucchini, Brokkoli, Blattgemüse',
      'Süße Früchte wie Birnen, Trauben und Melone',
      'Linsen und Bohnen',
      'Milch und etwas Butterschmalz',
    ],
    wenig: [
      'Scharfes und stark Gebratenes',
      'Saures wie Essig und eingelegtes Gemüse',
      'Sehr Salziges',
      'Alkohol',
    ],
    gewuerze: ['Koriander', 'Fenchel', 'Kardamom', 'Kurkuma', 'Minze', 'Dill'],
    tag: [
      'Iss mittags in Ruhe und lass keine Mahlzeit ausfallen.',
      'Treib Sport am Morgen oder Abend, nicht in der Mittagshitze.',
      'Plan freie Zeit ein wie einen Termin.',
      'Dusch lauwarm und schlaf in einem kühlen Zimmer.',
    ],
  ),
  Dosha.kapha: DoshaRat(
    wesen: 'Kapha ist das Prinzip des Zusammenhalts. Menschen mit viel Kapha '
        'sind ruhig, treu und ausdauernd. Sie brauchen Zeit, um in Gang zu '
        'kommen.',
    zuviel: 'Schwere, Müdigkeit, Festhalten, verschleimte Nase, wenig '
        'Antrieb.',
    fuerDich: 'Du trägst Ruhe in dir, und andere lehnen sich gern an. Was dir '
        'guttut, ist Bewegung, Wärme und ab und zu etwas Neues.',
    heute: 'Geh heute zwanzig Minuten so flott, dass dir warm wird.',
    geschmack: 'Scharf, bitter und herb beruhigen Kapha. Süß, sauer und salzig '
        'vermehren es.',
    gut: [
      'Viel Gemüse, vor allem Blattgemüse und Kohl',
      'Linsen, Kichererbsen und Bohnen',
      'Gerste, Hirse und Buchweizen',
      'Äpfel, Birnen und Beeren',
      'Warmes Wasser und Kräutertee',
    ],
    wenig: [
      'Süßes und viel Brot',
      'Käse, Sahne und fettes Fleisch',
      'Sehr Salziges',
      'Essen zwischen den Mahlzeiten',
    ],
    gewuerze: ['Ingwer', 'Pfeffer', 'Senfkörner', 'Kurkuma', 'Nelke', 'Chili'],
    tag: [
      'Steh früh auf, am besten vor Sonnenaufgang.',
      'Beweg dich jeden Tag, bis du warm bist.',
      'Bürste die Haut trocken, bevor du duschst.',
      'Lass den Mittagsschlaf weg und iss abends leicht.',
    ],
  ),
};

/// Steps of the morning for everybody.
const ayurvedaMorgen = <String>[
  'Aufwachen vor Sonnenaufgang, wenn es dein Tag erlaubt.',
  'Auf die Toilette gehen und Gesicht waschen.',
  'Zähne putzen und den Belag von der Zunge schaben.',
  'Den Mund mit etwas Sesamöl spülen und ausspucken.',
  'Den Körper mit warmem Öl einreiben.',
  'Dich bewegen, etwa bis zur Hälfte deiner Kraft.',
  'Duschen oder baden.',
];

class AyurvedaJahreszeit {
  const AyurvedaJahreszeit(this.name, this.monate, this.rat, this.meiden);
  final String name;
  final List<int> monate;
  final String rat;
  final String meiden;
}

const ayurvedaJahreszeiten = <AyurvedaJahreszeit>[
  AyurvedaJahreszeit(
    'Winter',
    [12, 1, 2],
    'Das Verdauungsfeuer ist jetzt stark. Iss kräftig und warm, auch sauer, '
        'salzig und mit gutem Fett. Zieh dich warm an.',
    'Zu wenig und zu leicht essen, kalte Getränke und Zugluft.',
  ),
  AyurvedaJahreszeit(
    'Frühling',
    [3, 4, 5],
    'Jetzt löst sich, was sich im Winter angesammelt hat. Iss leicht, zum '
        'Beispiel Gerste und Weizen, beweg dich und reib die Haut trocken '
        'ab.',
    'Schweres, Fettes und Süßes und den Schlaf am Tag.',
  ),
  AyurvedaJahreszeit(
    'Sommer',
    [6, 7, 8],
    'Die Hitze zehrt. Süßes, Kühles und Flüssiges tut gut, dazu Reis und '
        'schattige Plätze.',
    'Salziges, Saures, Scharfes, viel Sport und viel Alkohol.',
  ),
  AyurvedaJahreszeit(
    'Herbst',
    [9, 10, 11],
    'Nach der Lehre meldet sich jetzt Pitta. Reis, Gerste, Weizen und etwas '
        'Bitteres passen. Schön ist ein Abend im Mondlicht.',
    'Pralle Sonne, viel Fett, Joghurt und den Schlaf am Tag.',
  ),
];

AyurvedaJahreszeit jahreszeitIm(int monat) =>
    ayurvedaJahreszeiten.firstWhere((j) => j.monate.contains(monat));

class AyurvedaKapitel {
  const AyurvedaKapitel(this.titel, this.text, this.quellen, {this.bild});
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;

  /// Key in ayurvedaBilder.
  final String? bild;
}

const ayurvedaWissen = <AyurvedaKapitel>[
  AyurvedaKapitel(
    'Die Charaka Samhita',
    'Sie ist eines der ältesten Bücher des Ayurveda und entstand etwa '
        'zwischen 100 vor und 200 nach Christus. Später hat Dridhabala sie '
        'überarbeitet. Hier stehen die Merkmale der drei Doshas, auf denen '
        'deine Fragen beruhen. Der Text sagt auch, dass es Mischungen gibt '
        'und Menschen, bei denen alles im Gleichgewicht ist.',
    [
      ayurvedaMerkmale,
      AktenQuelle('Wikipedia: Charaka Samhita (englisch)',
          'https://en.wikipedia.org/wiki/Charaka_Samhita'),
    ],
    bild: 'charaka',
  ),
  AyurvedaKapitel(
    'Die Sushruta Samhita',
    'Das zweite große Buch ist berühmt für seine Kapitel über Operationen. '
        'Die älteste erhaltene Handschrift liegt in Nepal und stammt aus dem '
        'Jahr 878.',
    [
      AktenQuelle('Wikipedia: Sushruta Samhita (englisch)',
          'https://en.wikipedia.org/wiki/Sushruta_Samhita'),
    ],
    bild: 'sushruta',
  ),
  AyurvedaKapitel(
    'Was heißt Dosha?',
    'Die drei Doshas halten nach der Lehre den Körper in Gang, solange sie im '
        'Gleichgewicht sind. Übersetzt werden sie oft als Wind, Galle und '
        'Schleim. In der Naturwissenschaft findet sich dafür keine '
        'Grundlage.',
    [
      AktenQuelle('Wikipedia: Dosha (englisch)',
          'https://en.wikipedia.org/wiki/Dosha'),
      _wiki,
    ],
  ),
  AyurvedaKapitel(
    'Vorsicht bei Mitteln',
    'Das US-Gesundheitsinstitut NCCIH schreibt, dass es nur wenige gute '
        'Studien gibt. Manche ayurvedischen Präparate enthielten Blei, '
        'Quecksilber oder Arsen in gefährlicher Menge. Kauf solche Mittel '
        'nicht im Internet und nimm sie nicht ohne ärztlichen Rat, vor allem '
        'nicht in der Schwangerschaft. Der Fragebogen hier empfiehlt dir nur '
        'Essen, Gewürze und Gewohnheiten.',
    [
      AktenQuelle(
          'NCCIH: Ayurveda (englisch)',
          'https://www.nccih.nih.gov/health/'
              'ayurvedic-medicine-in-depth'),
    ],
  ),
];
