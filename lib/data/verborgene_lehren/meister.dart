// Little known mystics with their own words from free editions. The
// German translations were made for this app.

import '../akten/akten_modell.dart';
import 'bilder.dart';
import 'modell.dart';

/// Words of a master, in the language of the edition and in German.
class MeisterWort {
  const MeisterWort(this.original, this.deutsch, this.fund);

  final String original;

  final String deutsch;
  final Fund fund;
}

class Meister {
  const Meister({
    required this.id,
    required this.name,
    required this.wann,
    required this.woher,
    required this.kurz,
    required this.leben,
    required this.warum,
    required this.worte,
    required this.bild,
    required this.quellen,
  });

  final String id;
  final String name;
  final String wann;

  /// Tradition, used to group the list.
  final String woher;
  final String kurz;
  final String leben;

  /// Why hardly anyone knows this person.
  final String warum;
  final List<MeisterWort> worte;
  final AktenBild bild;
  final List<AktenQuelle> quellen;
}

const meisterChristen = 'Christliche Mystik';
const meisterSufis = 'Islam und Sufis';
const meisterIndien = 'Indien';

const _bsb = 'Bayerische Staatsbibliothek, gemeinfrei';

const meister = <Meister>[
  Meister(
    id: 'porete',
    name: 'Marguerite Porete',
    wann: 'um 1250 bis 1310, Frankreich',
    woher: meisterChristen,
    kurz: 'Sie schrieb über die freie Seele und starb dafür.',
    leben: 'Marguerite lebte als Begine, also als fromme Frau ohne Kloster. '
        'Ihr Buch heißt „Spiegel der einfachen Seelen“. Der Bischof von '
        'Cambrai ließ es verbrennen, sie verbreitete es weiter. Vor den '
        'Richtern schwieg sie. Am 1. Juni 1310 wurde sie in Paris verbrannt.',
    warum: 'Das Buch überlebte ohne ihren Namen. Jahrhundertelang wusste kaum '
        'jemand, wer es geschrieben hatte.',
    worte: [
      MeisterWort(
        'Virtues, I take leave of you for evermore. Now shall mine heart be '
            'more free and more in peace than it hath been before.',
        'Ihr Tugenden, ich nehme für immer Abschied von euch. Jetzt wird mein '
            'Herz freier und ruhiger sein, als es vorher war.',
        Fund('mirrorofsimpleso00unse', 83,
            'The Mirror of Simple Souls, New York 1927',
            herkunft: 'Internet Archive', nurLink: true),
      ),
    ],
    bild: bildMeisterPorete,
    quellen: [
      AktenQuelle('Wikipedia: Marguerite Porete',
          'https://de.wikipedia.org/wiki/Marguerite_Porete'),
    ],
  ),
  Meister(
    id: 'hadewijch',
    name: 'Hadewijch',
    wann: 'Mitte des 13. Jahrhunderts, Brabant',
    woher: meisterChristen,
    kurz: 'Sie besang die Liebe zu Gott wie ein Minnesänger.',
    leben: 'Über ihr Leben weiß man fast nichts. Geblieben sind Lieder, '
        'Briefe und Berichte von Visionen in mittelniederländischer Sprache. '
        'Minne heißt bei ihr die Liebe zu Gott, süß und grausam zugleich.',
    warum: 'Von der Frau selbst ist kaum etwas überliefert. Ihre Sprache, '
        'das alte Niederländisch, verstehen heute nur wenige.',
    worte: [
      MeisterWort(
        'die doer minne wilt dogen pine, hi sal weten en kinnen al, suete en '
            'wreet, lief en leet, wat men ter minnen pleghen sal.',
        'Wer für die Liebe leiden will, wird alles kennenlernen, Süßes und '
            'Grausames, Liebes und Leid, was man im Dienst der Liebe erlebt.',
        Fund('bub_gb_r1MvAAAAYAAJ', 70,
            'Martin Jöris über Hadewijchs Lieder, Straßburg 1894'),
      ),
    ],
    bild: bildMeisterHadewijch,
    quellen: [
      AktenQuelle(
          'Wikipedia: Hadewijch', 'https://de.wikipedia.org/wiki/Hadewijch'),
    ],
  ),
  Meister(
    id: 'angela',
    name: 'Angela von Foligno',
    wann: '1248 bis 1309, Italien',
    woher: meisterChristen,
    kurz: 'Eine Mutter, die alles verlor und in der Dunkelheit Gott fand.',
    leben: 'Angela führte ein gewöhnliches Leben. Dann starben ihre Mutter, '
        'ihr Mann und ihre Kinder. Sie schloss sich den Franziskanern an und '
        'erzählte einem Bruder, was sie innerlich sah. Er schrieb mit.',
    warum: 'Sie schrieb nicht selbst. Wir lesen sie nur durch die Feder '
        'ihres Beichtvaters.',
    worte: [
      MeisterWort(
        'albeit I seem to see nothing, yet do I see all things',
        'Obwohl ich nichts zu sehen scheine, sehe ich doch alles.',
        Fund('divineconsolatio00angeuoft', 229,
            'The Book of Divine Consolation, London 1909'),
      ),
    ],
    bild: bildMeisterAngela,
    quellen: [
      AktenQuelle('Wikipedia: Angela von Foligno',
          'https://de.wikipedia.org/wiki/Angela_von_Foligno'),
    ],
  ),
  Meister(
    id: 'franck',
    name: 'Sebastian Franck',
    wann: '1499 bis 1542, Donauwörth und Basel',
    woher: meisterChristen,
    kurz: 'Er wollte keine Kirche gründen und bekam mit allen Streit.',
    leben: 'Franck war Priester, dann evangelischer Prediger, dann keins von '
        'beiden. Für ihn wirkte Gott in jedem Menschen, auch ohne Kirche. '
        'Straßburg und Ulm wiesen ihn aus. Er lebte als Drucker und '
        'Schriftsteller.',
    warum: 'Katholiken und Protestanten lehnten ihn ab. Er hinterließ keine '
        'Gemeinde, die ihn weitergetragen hätte.',
    worte: [
      MeisterWort(
        'Also urteile nur immer den Gegensatz von allen Dingen',
        'Er rät: Denk immer auch das Gegenteil von dem, was alle sagen.',
        Fund('paradoxa00franuoft', 75,
            'Sebastian Franck, Paradoxa, Ausgabe von 1909'),
      ),
      MeisterWort(
        'Ja, er überwindet uns nicht, sondern wir selbst laufen uns an ihm zu '
            'Tode',
        'Gott kämpft nicht gegen uns. Wir rennen gegen ihn an, bis wir müde '
            'sind.',
        Fund('paradoxa00franuoft', 76,
            'Sebastian Franck, Paradoxa, Ausgabe von 1909'),
      ),
    ],
    bild: bildMeisterFranck,
    quellen: [
      AktenQuelle('Wikipedia: Sebastian Franck',
          'https://de.wikipedia.org/wiki/Sebastian_Franck'),
    ],
  ),
  Meister(
    id: 'weigel',
    name: 'Valentin Weigel',
    wann: '1533 bis 1588, Zschopau in Sachsen',
    woher: meisterChristen,
    kurz: 'Ein Dorfpfarrer mit geheimen Schriften.',
    leben: 'Weigel war ein unauffälliger evangelischer Pfarrer. Heimlich '
        'schrieb er, dass alles Wissen von innen kommt. Nur ein kleiner '
        'Kreis bekam die Handschriften zu sehen. Zu seinen Lebzeiten erschien '
        'nur eine einzige Leichenpredigt.',
    warum: 'Er verschwieg seine Gedanken aus Vorsicht. Gedruckt wurden sie '
        'erst nach seinem Tod.',
    worte: [
      MeisterWort(
        'denn der Mensch ist vor allen Büchern / die Bücher sind auß dem '
            'Menschen',
        'Den Menschen gab es vor allen Büchern. Die Bücher kommen aus dem '
            'Menschen.',
        Fund('11236479bsb', 12,
            'Valentin Weigel, Der güldene Griff, Druck von 1697',
            herkunft: _bsb),
      ),
      MeisterWort(
        'alle Dinge kommen von innen herauß / und nicht von aussen hinein',
        'Alles kommt von innen heraus und nicht von außen hinein.',
        Fund('11236479bsb', 13,
            'Valentin Weigel, Der güldene Griff, Druck von 1697',
            herkunft: _bsb),
      ),
    ],
    bild: bildMeisterWeigel,
    quellen: [
      AktenQuelle('Wikipedia: Valentin Weigel',
          'https://de.wikipedia.org/wiki/Valentin_Weigel'),
    ],
  ),
  Meister(
    id: 'molinos',
    name: 'Miguel de Molinos',
    wann: '1628 bis 1696, Spanien und Rom',
    woher: meisterChristen,
    kurz: 'Er lehrte das Schweigen und starb im Kerker.',
    leben: 'Molinos war in Rom ein gefragter geistlicher Begleiter. Sein '
        '„Geistlicher Führer“ lehrt, still zu werden und Gott wirken zu '
        'lassen. 1685 wurde er verhaftet und zu lebenslanger Haft '
        'verurteilt. Nach elf Jahren starb er im Gefängnis der Inquisition.',
    warum: 'Zwölf Jahre nach dem Druck kam sein Buch auf die Liste der '
        'verbotenen Bücher.',
    worte: [
      MeisterWort(
        'Tre modi di silentio ritrovansi. Il primo è di parole; il secondo '
            'di desiderij; & il terzo di pensieri',
        'Es gibt drei Arten von Schweigen. Die erste ist das Schweigen der '
            'Worte, die zweite das der Wünsche, die dritte das der Gedanken.',
        Fund('bub_gb_kuusvleNV-MC', 122, 'Guida spirituale, Druck von 1683'),
      ),
      MeisterWort(
        'L’amor di Dio ha poche parole.',
        'Die Liebe Gottes hat wenige Worte.',
        Fund('bub_gb_kuusvleNV-MC', 123, 'Guida spirituale, Druck von 1683'),
      ),
    ],
    bild: bildMeisterMolinos,
    quellen: [
      AktenQuelle('Wikipedia: Miguel de Molinos',
          'https://de.wikipedia.org/wiki/Miguel_de_Molinos'),
    ],
  ),
  Meister(
    id: 'kuhlmann',
    name: 'Quirinus Kuhlmann',
    wann: '1651 bis 1689, Breslau und Moskau',
    woher: meisterChristen,
    kurz: 'Ein Dichter, der sich für einen Propheten hielt.',
    leben: 'Kuhlmann schrieb wilde, leuchtende Gedichte, den '
        '„Kühlpsalter“. Er reiste durch Europa und wollte dem Sultan '
        'ein Buch mit Visionen bringen. In Moskau klagte man ihn als '
        'Ketzer an. 1689 wurde er öffentlich verbrannt.',
    warum: 'Bekannt blieb vor allem sein Ende in Moskau. Seine Gedichte '
        'kennen fast nur Fachleute.',
    worte: [
      MeisterWort(
        'Recht dunkelt mich das dunkel, / Weil Wesenheit so heimlichst '
            'anbeginnt!',
        'Die Dunkelheit wird richtig dunkel, weil das Eigentliche so heimlich '
            'beginnt.',
        Fund('bub_gb_524IAQAAIAAJ', 125,
            'Quirin Kuhlmann, Der Kühlpsalter, Druck von 1684'),
      ),
    ],
    bild: bildMeisterKuhlmann,
    quellen: [
      AktenQuelle('Wikipedia: Quirinus Kuhlmann',
          'https://de.wikipedia.org/wiki/Quirinus_Kuhlmann'),
    ],
  ),
  Meister(
    id: 'leade',
    name: 'Jane Leade',
    wann: '1624 bis 1704, England',
    woher: meisterChristen,
    kurz: 'Sie sah die Weisheit Gottes als Frau.',
    leben: 'Im April 1670 erschien ihr nach eigenem Bericht eine Frau in '
        'einer hellen Wolke. Sie nannte sich die ewige Weisheit '
        'Gottes. Jane Leade schrieb ihre Visionen auf und gründete mit '
        'Freunden die Philadelphische Gesellschaft.',
    warum: 'Nach ihrem Tod kamen immer weniger Menschen in ihren Kreis. '
        'Ihre dicken Bücher gerieten in Vergessenheit.',
    worte: [
      MeisterWort(
        'Behold I am God’s Eternal Virgin-Wisdom, whom thou hast been '
            'enquiring after',
        'Siehe, ich bin Gottes ewige jungfräuliche Weisheit, nach der du '
            'gefragt hast.',
        Fund('per_fountain-of-gardens_fountain-of-gardens_f-lead_1697', 89,
            'Jane Lead, A Fountain of Gardens, London 1697'),
      ),
    ],
    bild: bildMeisterLeade,
    quellen: [
      AktenQuelle(
          'Wikipedia: Jane Leade', 'https://de.wikipedia.org/wiki/Jane_Leade'),
    ],
  ),
  Meister(
    id: 'guyon',
    name: 'Jeanne Guyon',
    wann: '1648 bis 1717, Frankreich',
    woher: meisterChristen,
    kurz: 'Sie lehrte ein einfaches Gebet für alle und kam in die Bastille.',
    leben: 'Madame Guyon schrieb, dass jeder Mensch innerlich beten kann, auch '
        'ohne Bildung. Das machte sie beliebt und verdächtig. 1695 wurde sie '
        'eingesperrt, von 1698 bis 1703 saß sie in der Bastille.',
    warum: 'Ihre Kirche misstraute ihr. Weitergetragen haben sie vor '
        'allem fromme Leser in Deutschland.',
    worte: [
      MeisterWort(
        'Prayer is the application of the heart to God, and the internal '
            'exercise of love.',
        'Beten heißt, das Herz Gott zuzuwenden und innerlich zu lieben.',
        Fund(
            'bim_eighteenth-century_a-short-and-easy-method-_guyon-jeanne-marie-bouv_1775',
            19,
            'A Short and Easy Method of Prayer, Druck von 1775'),
      ),
    ],
    bild: bildMeisterGuyon,
    quellen: [
      AktenQuelle('Wikipedia: Jeanne Marie Guyon du Chesnoy',
          'https://de.wikipedia.org/wiki/Jeanne_Marie_Guyon_du_Chesnoy'),
    ],
  ),
  Meister(
    id: 'rabia',
    name: 'Rabia von Basra',
    wann: 'etwa 717 bis 801, Irak',
    woher: meisterSufis,
    kurz: 'Sie liebte Gott ohne Angst und ohne Lohn.',
    leben: 'Nach alten Berichten war Rabia Waise und Sklavin, bis ihr '
        'Herr sie freiließ. Sie lebte arm und heiratete nie. Berühmt '
        'wurde sie, weil sie Gott nur um seiner selbst willen lieben '
        'wollte.',
    warum: 'Sie hat nichts selbst geschrieben. Ihre Worte sammelten andere, '
        'teils Jahrhunderte später. Was davon wörtlich ist, weiß niemand.',
    worte: [
      MeisterWort(
        'O God! if I worship Thee in fear of Hell, burn me in Hell; and if I '
            'worship Thee in hope of Paradise, exclude me from Paradise',
        'O Gott, wenn ich dich aus Angst vor der Hölle anbete, dann verbrenne '
            'mich in der Hölle. Und wenn ich dich anbete, weil ich auf das '
            'Paradies hoffe, dann schließ mich davon aus.',
        Fund('cu31924074296231', 126,
            'R. A. Nicholson, The Mystics of Islam, 1914'),
      ),
    ],
    bild: bildMeisterRabia,
    quellen: [
      AktenQuelle('Wikipedia: Rabia von Basra',
          'https://de.wikipedia.org/wiki/Rabia_von_Basra'),
    ],
  ),
  Meister(
    id: 'halladsch',
    name: 'Al-Halladsch',
    wann: '857 bis 922, Persien und Bagdad',
    woher: meisterSufis,
    kurz: 'Er rief „Ich bin die Wahrheit“ und wurde hingerichtet.',
    leben: 'Von Al-Halladsch stammt der Satz „Ich bin die Wahrheit“. Die '
        'Wahrheit ist im Islam ein Name Gottes. Er wollte sagen, dass '
        'der Liebende ganz in Gott aufgeht. Am 26. März 922 wurde er '
        'in Bagdad öffentlich hingerichtet.',
    warum: 'In Europa kennen ihn nur wenige. Die Forscherin Annemarie '
        'Schimmel nannte ihn einen Märtyrer der Gottesliebe.',
    worte: [
      MeisterWort(
        'I am He whom I love, and He whom I love is I: We are two spirits '
            'dwelling in one body.',
        'Ich bin der, den ich liebe, und der, den ich liebe, ist ich. Wir sind '
            'zwei Geister in einem Körper.',
        Fund('cu31924074296231', 162,
            'R. A. Nicholson, The Mystics of Islam, 1914'),
      ),
    ],
    bild: bildMeisterHalladsch,
    quellen: [
      AktenQuelle('Wikipedia: al-Halladsch',
          'https://de.wikipedia.org/wiki/Al-Hall%C4%81dsch'),
    ],
  ),
  Meister(
    id: 'sarmad',
    name: 'Sarmad',
    wann: 'etwa 1590 bis 1661, Armenien und Delhi',
    woher: meisterIndien,
    kurz: 'Ein Kaufmann, der nackt durch Delhi ging.',
    leben: 'Sarmad kam als Händler aus einer jüdischen Familie nach Indien. Er '
        'gab alles auf, sogar seine Kleider. Er sagte, er sei weder Jude noch '
        'Muslim noch Hindu. Der Großmogul Aurangzeb ließ ihn 1661 '
        'hinrichten. Der Reisende Bernier hat ihn selbst gesehen.',
    warum: 'Er passte in keine Religion und hinterließ nur kurze '
        'persische Verse. Europa erfuhr von ihm durch einen '
        'Reisebericht.',
    worte: [
      MeisterWort(
        'He despised equally the promises and the threats of Aureng-Zebe',
        'So schreibt der Augenzeuge Bernier: Versprechen und Drohungen des '
            'Herrschers waren ihm gleich egal.',
        Fund('in.ernet.dli.2015.503146', 375,
            'François Bernier, Travels in the Mogul Empire, 1891'),
      ),
    ],
    bild: bildMeisterSarmad,
    quellen: [
      AktenQuelle('Wikipedia: Sarmad Kashani, englisch',
          'https://en.wikipedia.org/wiki/Sarmad_Kashani'),
      AktenQuelle('Seine Vierzeiler, englische Ausgabe von 1950',
          'https://archive.org/details/in.ernet.dli.2015.43548'),
    ],
  ),
  Meister(
    id: 'lalla',
    name: 'Lalla',
    wann: 'etwa 1320 bis 1392, Kaschmir',
    woher: meisterIndien,
    kurz: 'Eine wandernde Dichterin, die Hindus und Muslime verehren.',
    leben: 'Lalla wurde nach der Überlieferung mit zwölf Jahren '
        'verheiratet. Sie verließ die unglückliche Ehe und ging bei '
        'einem Lehrer in die Schule. Ihre kurzen Sprüche heißen Vakh. '
        'In Kaschmir verehren sie Hindus und Muslime bis heute.',
    warum: 'Ihre Verse gingen von Mund zu Mund. Für die Ausgabe von 1920 '
        'sprach sie ein Erzähler aus dem Dorf Gush auswendig vor.',
    worte: [
      MeisterWort(
        'Seeking and searching did I pass the day and night. Then, lo, saw I '
            'in mine own house a learned man',
        'Suchend verbrachte ich Tag und Nacht. Da sah ich den Weisen in '
            'meinem eigenen Haus.',
        Fund('in.ernet.dli.2015.174725', 32,
            'Grierson und Barnett, Lalla-Vakyani, London 1920'),
      ),
      MeisterWort(
        'I, Lalla, passed in through the door of the jasmine-garden of my '
            'soul.',
        'Ich, Lalla, ging durch die Tür in den Jasmingarten meiner Seele.',
        Fund('in.ernet.dli.2015.174725', 92,
            'Grierson und Barnett, Lalla-Vakyani, London 1920'),
      ),
    ],
    bild: bildMeisterLalla,
    quellen: [
      AktenQuelle('Wikipedia: Lalleshwari, englisch',
          'https://en.wikipedia.org/wiki/Lalleshwari'),
    ],
  ),
];
