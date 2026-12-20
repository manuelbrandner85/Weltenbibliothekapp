// Reports from the edge of death, from antiquity to hospital studies, with
// the features they share and the explanations of both sides.

import '../akten/akten_modell.dart';
import 'bilder.dart';
import 'modell.dart';

/// Features that return in many reports. Key to the words on screen.
const nahtodMerkmale = <String, String>{
  'ruhe': 'Ruhe und Frieden',
  'koerper': 'Außerhalb des Körpers',
  'dunkel': 'Dunkler Ort',
  'licht': 'Licht',
  'begegnung': 'Begegnungen',
  'rueckblick': 'Rückblick auf das Leben',
  'grenze': 'Eine Grenze',
  'ungern': 'Ungern zurück',
  'angst': 'Angst oder Schmerz',
  'danach': 'Leben danach verändert',
};

class NahtodBericht {
  const NahtodBericht({
    required this.id,
    required this.wann,
    required this.titel,
    required this.art,
    required this.text,
    required this.merkmale,
    required this.zurVorsicht,
    required this.quellen,
    this.zitat = '',
    this.fund,
    this.bild,
    this.weiter = '',
  });

  final String id;
  final String wann;
  final String titel;

  /// 'Erzählung', 'Bericht', 'Bild' or 'Studie'.
  final String art;
  final String text;

  /// Feature key to what this source says about it.
  final Map<String, String> merkmale;

  /// How far this source can be trusted.
  final String zurVorsicht;
  final String zitat;
  final Fund? fund;
  final AktenBild? bild;
  final List<AktenQuelle> quellen;

  /// Target in the app, see oeffneLehrZiel().
  final String weiter;
}

const _bsb = 'Bayerische Staatsbibliothek, gemeinfrei';

const nahtodBerichte = <NahtodBericht>[
  NahtodBericht(
    id: 'platon_er',
    wann: '4. Jahrhundert v. Chr.',
    titel: 'Er, der Soldat vom Scheiterhaufen',
    art: 'Erzählung',
    text:
        'Platon erzählt am Ende seines Buches über den Staat von Er. Er fiel '
        'in einer Schlacht. Am zwölften Tag lag er schon auf dem '
        'Scheiterhaufen, da wurde er wieder lebendig. Er erzählte von einem '
        'Ort mit zwei Öffnungen in der Erde und zwei im Himmel, von Richtern '
        'und von einer Wiese, auf der sich die Seelen trafen.',
    zitat:
        'er müsse den Menschen ein Verkündiger des Jenseits werden',
    merkmale: {
      'koerper': 'Die Seele geht fort, der Leib liegt zwölf Tage da.',
      'licht': 'Er sieht eine Lichtsäule, die Himmel und Erde verbindet.',
      'begegnung': 'Auf der Wiese treffen sich Seelen und erzählen.',
      'grenze': 'Richter schicken ihn zurück. Er darf nur zuschauen.',
      'angst': 'Manche Seelen weinen über das, was sie unter der Erde sahen.',
    },
    zurVorsicht:
        'Das ist ein Lehrstück eines Philosophen. Ob es Er gab, weiß niemand.',
    bild: null,
    quellen: [
      AktenQuelle('Wikipedia: Politeia, mit dem Mythos des Er',
          'https://de.wikipedia.org/wiki/Politeia'),
    ],
    weiter: 'buch:platon_staat',
  ),
  NahtodBericht(
    id: 'gregor_soldat',
    wann: 'Um 590',
    titel: 'Der Soldat an der Brücke',
    art: 'Erzählung',
    text:
        'Papst Gregor der Große sammelte Geschichten. Während einer Seuche in '
        'Rom lag ein Soldat wie tot da und kam wieder zu sich. Er sah eine '
        'Brücke über einen schwarzen, rauchenden Fluss. Dahinter lagen grüne '
        'Wiesen voller Blumen und Menschen in weißen Kleidern. Gregor '
        'erzählt auch von einem Stephan, der aus Versehen geholt wurde. '
        'Gemeint war der Schmied Stephan nebenan.',
    merkmale: {
      'koerper': 'Die Seele verlässt den Leib, er liegt ohne Gefühl da.',
      'dunkel': 'Unter der Brücke fließt ein schwarzer Fluss.',
      'licht': 'Die Häuser drüben leuchten.',
      'begegnung': 'Er sieht Verstorbene, die er kannte.',
      'grenze': 'Die Brücke ist eine Prüfung.',
    },
    zurVorsicht:
        'Gregor wollte damit lehren, dass es Himmel und Hölle gibt. Er hörte '
        'die Geschichte von anderen.',
    fund: Fund('dialoguesofsaint00greg', 297,
        'Die Dialoge Gregors des Großen, englische Ausgabe von 1911'),
    bild: bildNahtodGregor,
    quellen: [
      AktenQuelle('Gregor, Dialoge, Buch 4, Scan',
          'https://archive.org/details/dialoguesofsaint00greg'),
    ],
  ),
  NahtodBericht(
    id: 'beda_drythelm',
    wann: 'Um 700',
    titel: 'Drythelm steht wieder auf',
    art: 'Erzählung',
    text:
        'Der Mönch Beda berichtet von einem Familienvater in Northumberland. '
        'Er starb am Abend und setzte sich am frühen Morgen wieder auf. Alle '
        'liefen weg, nur seine Frau blieb. Ein Führer in leuchtendem Gewand '
        'hatte ihm ein Tal aus Feuer und Eis gezeigt, dann Dunkelheit, dann '
        'ein Feld voller Blumen in hellem Licht. Er teilte danach seinen '
        'Besitz und ging ins Kloster.',
    zitat:
        'Lichtvoll anzuschauen und leuchtenden Gewandes war der, welcher '
        'mich führte',
    merkmale: {
      'koerper': 'Er gilt die ganze Nacht als tot.',
      'dunkel': 'Er geht durch tiefe Dunkelheit.',
      'licht': 'Das Licht ist heller als die Sonne am Mittag.',
      'begegnung': 'Ein leuchtender Führer begleitet ihn.',
      'grenze': 'Vor dem schönsten Ort muss er umkehren.',
      'ungern':
          'Er sagt: „war es mir sehr unlieb, wieder zum Körper zurückkehren '
              'zu müssen“.',
      'angst': 'Das Tal aus Feuer und Eis erschreckt ihn.',
      'danach': 'Er gibt seinen Besitz weg und lebt als Mönch.',
    },
    zurVorsicht:
        'Beda schrieb etwa eine Generation später auf, was man ihm erzählte. '
        'Ob der Mann wirklich tot war, konnte damals niemand prüfen.',
    fund: Fund('10742782bsb', 276,
        'Beda, Kirchengeschichte der Angelsachsen, deutsche Ausgabe von 1866',
        herkunft: _bsb),
    bild: bildNahtodBeda,
    quellen: [
      AktenQuelle('Beda, Kirchengeschichte, Buch 5, Kapitel 12, Scan',
          'https://archive.org/details/10742782bsb'),
    ],
  ),
  NahtodBericht(
    id: 'bosch_aufstieg',
    wann: 'Um 1500',
    titel: 'Der Tunnel des Hieronymus Bosch',
    art: 'Bild',
    text:
        'Engel tragen Menschen nach oben. Dort öffnet sich eine Röhre aus '
        'Ringen, am Ende steht helles Licht, und kleine Gestalten gehen '
        'hinein. Viele, die von einem Tunnel erzählen, erkennen sich in '
        'diesem Bild wieder.',
    merkmale: {
      'dunkel': 'Der Weg beginnt in völliger Dunkelheit.',
      'licht': 'Am Ende der Röhre leuchtet es weiß.',
      'begegnung': 'Engel begleiten jeden Menschen.',
    },
    zurVorsicht:
        'Bosch hat nicht erklärt, woher das Bild stammt. Dass er ein eigenes '
        'Erlebnis malte, ist eine moderne Vermutung.',
    bild: bildNahtodBosch,
    quellen: [
      AktenQuelle('Das Bild bei Wikimedia Commons',
          'https://commons.wikimedia.org/wiki/Category:Visions_of_the_Hereafter:_Ascent_of_the_Blessed'),
    ],
  ),
  NahtodBericht(
    id: 'beaufort',
    wann: 'Brief, gedruckt 1847',
    titel: 'Francis Beaufort ertrinkt beinahe',
    art: 'Bericht',
    text:
        'Beaufort wurde später Admiral, nach ihm heißt die Skala der '
        'Windstärken. Als junger Mann fiel er im Hafen von Portsmouth ins '
        'Wasser und konnte nicht schwimmen. Ein Arzt bat ihn, das Erlebte '
        'aufzuschreiben. Die Angst wich völliger Ruhe. Dann lief sein Leben '
        'rückwärts an ihm vorbei, und bei jeder Tat spürte er, ob sie '
        'richtig war. Es dauerte keine zwei Minuten.',
    zitat:
        'every past incident of my life seemed to glance across my '
        'recollection in retrograde succession',
    merkmale: {
      'ruhe': 'Nach dem Kampf kommt vollkommene Ruhe.',
      'rueckblick':
          'Das ganze Leben erscheint wie ein großes Rundbild, mit einem '
              'Gefühl für Recht und Unrecht.',
      'angst':
          'Schlimm war erst das Wiederbeleben. Es tat weh und fühlte sich an '
              'wie ein Albtraum.',
    },
    zurVorsicht:
        'Beaufort schreibt selbst, viele Jahre später. Es ist einer der '
        'frühesten nüchternen Berichte ohne Himmel und Hölle.',
    fund: Fund('anautobiographi00barrgoog', 417,
        'John Barrow, An Auto-biographical Memoir, London 1847, mit Beauforts Brief'),
    bild: bildNahtodBeaufort,
    quellen: [
      AktenQuelle('Beauforts Brief im Scan',
          'https://archive.org/details/anautobiographi00barrgoog'),
    ],
  ),
  NahtodBericht(
    id: 'heim_1892',
    wann: '1892',
    titel: 'Albert Heim fragt Abgestürzte',
    art: 'Studie',
    text:
        'Der Schweizer Geologe Albert Heim stürzte selbst ab und überlebte. '
        'Danach sammelte er 25 Jahre lang Berichte von Bergsteigern, denen es '
        'ebenso ging. Sie erzählten von Glück und einem Lebenspanorama. Am '
        '28. Februar 1892 trug er das vor. Damit beginnt die Forschung zu '
        'Nahtoderlebnissen.',
    zitat: 'subjektiv ein schöner Tod',
    merkmale: {
      'ruhe': 'Viele berichten ein Gefühl von Glück.',
      'rueckblick': 'Das Leben zieht in Bildern vorbei.',
    },
    zurVorsicht:
        'Heim konnte nur Überlebende fragen. Es ging um Todesgefahr und nicht '
        'um Herzstillstand. Sein Vortrag steht im Jahrbuch des Schweizer '
        'Alpen-Clubs. Einen freien Scan davon haben wir nicht gefunden.',
    bild: bildNahtodHeim,
    quellen: [
      AktenQuelle('Wikipedia: Albert Heim',
          'https://de.wikipedia.org/wiki/Albert_Heim'),
    ],
  ),
  NahtodBericht(
    id: 'lommel_2001',
    wann: '2001',
    titel: 'Studie in zehn holländischen Kliniken',
    art: 'Studie',
    text:
        'Der Kardiologe Pim van Lommel und sein Team sprachen mit 344 '
        'Menschen nach einem Herzstillstand. 62 von ihnen, also 18 Prozent, '
        'erinnerten sich an ein Nahtoderlebnis. Wie lange das Herz '
        'stillstand, welche Mittel sie bekamen und ob sie vorher Angst '
        'hatten, machte keinen Unterschied. Nach zwei und acht Jahren fragte '
        'man noch einmal nach.',
    merkmale: {
      'danach':
          'Die Veränderung dauerte Jahre und verlief anders als bei '
              'Patienten ohne Erlebnis.',
    },
    zurVorsicht:
        'Die Studie erschien im Fachblatt Lancet. Sie zeigt, wie oft so etwas '
        'vorkommt. Sie beweist nicht, woher es kommt.',
    quellen: [
      AktenQuelle('van Lommel und andere, The Lancet, 2001',
          'https://pubmed.ncbi.nlm.nih.gov/11755611/'),
    ],
  ),
  NahtodBericht(
    id: 'aware_2014',
    wann: '2014',
    titel: 'AWARE: Bilder auf hohen Regalen',
    art: 'Studie',
    text:
        'Sam Parnias Team untersuchte 2060 Herzstillstände. In manchen Räumen '
        'lagen Bilder so hoch, dass man sie nur von oben sehen konnte. 140 '
        'Überlebende konnten befragt werden. 9 Prozent der ausführlich '
        'Befragten berichteten ein Nahtoderlebnis, 2 Prozent erinnerten sich '
        'bewusst an Sehen und Hören. Ein Fall ließ sich zeitlich prüfen.',
    merkmale: {
      'koerper':
          'Ein Patient beschrieb Vorgänge im Raum aus der Zeit des '
              'Stillstands.',
      'angst': 'Auch Angst gehörte zu den sieben häufigen Themen.',
    },
    zurVorsicht:
        'Gerade dieser Fall geschah in einem Raum ohne solche Bilder. Der '
        'entscheidende Beweis kam also nicht zustande.',
    quellen: [
      AktenQuelle('Parnia und andere, Resuscitation, 2014',
          'https://pubmed.ncbi.nlm.nih.gov/25301715/'),
    ],
  ),
  NahtodBericht(
    id: 'aware_2023',
    wann: '2023',
    titel: 'AWARE II: Hirnströme während der Wiederbelebung',
    art: 'Studie',
    text:
        'Bei 567 Herzstillständen liefen Messgeräte mit. 53 Menschen '
        'überlebten, 28 konnten befragt werden, 11 von ihnen hatten '
        'Erinnerungen. Bei einigen Patienten tauchten noch nach 35 bis 60 '
        'Minuten Wiederbelebung Hirnströme auf, wie man sie vom wachen '
        'Denken kennt.',
    merkmale: {
      'koerper':
          'Niemand erkannte das versteckte Bild. Einer erkannte den '
              'versteckten Ton.',
    },
    zurVorsicht:
        'Ein Treffer bei einem Ton kann Zufall sein. Die Messungen zeigen '
        'aber, dass das Gehirn länger arbeiten kann als gedacht.',
    quellen: [
      AktenQuelle('Parnia und andere, Resuscitation, 2023',
          'https://pubmed.ncbi.nlm.nih.gov/37423492/'),
    ],
  ),
];

/// One way to explain the reports.
class NahtodErklaerung {
  const NahtodErklaerung(
      this.seite, this.titel, this.text, this.gegen, this.quelle);

  /// 'Das Gehirn macht es' or 'Da ist noch mehr'.
  final String seite;
  final String titel;
  final String text;

  /// What speaks against it.
  final String gegen;
  final AktenQuelle quelle;
}

const nahtodSeiteGehirn = 'Das Gehirn macht es';
const nahtodSeiteMehr = 'Da ist noch mehr';

const nahtodErklaerungen = <NahtodErklaerung>[
  NahtodErklaerung(
    nahtodSeiteGehirn,
    'Ein letztes Aufflackern',
    'Bei Ratten stieg die geordnete Hirnaktivität in den ersten 30 Sekunden '
        'nach dem Herzstillstand stark an. 2023 fand dasselbe Team bei zwei '
        'von vier sterbenden Patienten einen ähnlichen Anstieg.',
    'Vier Patienten sind sehr wenige, und niemand konnte sie fragen, ob sie '
        'etwas erlebt haben.',
    AktenQuelle('Borjigin und andere, PNAS, 2013',
        'https://pubmed.ncbi.nlm.nih.gov/23940340/'),
  ),
  NahtodErklaerung(
    nahtodSeiteGehirn,
    'Ein Schalter für das Schweben',
    'Schweizer Ärzte reizten bei einer Patientin eine Stelle am rechten '
        'Scheitellappen mit Strom. Sie hatte dabei das Gefühl, über ihrem '
        'Körper zu schweben.',
    'Es war eine einzelne Patientin mit Epilepsie. Ein ausgelöstes Gefühl '
        'sagt nicht, dass jedes Schweben so entsteht.',
    AktenQuelle('Blanke und andere, Nature, 2002',
        'https://pubmed.ncbi.nlm.nih.gov/12239558/'),
  ),
  NahtodErklaerung(
    nahtodSeiteMehr,
    'Sauerstoffmangel erklärt es nicht allein',
    'Van Lommel sagt: Wäre Sauerstoffmangel der Grund, müssten fast alle '
        'nach einem Herzstillstand so etwas berichten. Es sind aber nur 18 '
        'von 100.',
    'Vielleicht erleben es mehr, als sich erinnern. Gedächtnis leidet nach '
        'einem Stillstand oft.',
    AktenQuelle('van Lommel und andere, The Lancet, 2001',
        'https://pubmed.ncbi.nlm.nih.gov/11755611/'),
  ),
  NahtodErklaerung(
    nahtodSeiteMehr,
    'Dieselben Dinge in vielen Zeiten',
    'Licht, Grenze und Rückkehr stehen schon in Berichten, die Jahrhunderte '
        'alt sind. Wer an ein Weiterleben glaubt, sieht darin Spuren eines '
        'wirklichen Ortes.',
    'Alle Menschen haben ein ähnlich gebautes Gehirn. Das könnte die '
        'Ähnlichkeit ebenfalls erklären. Auch Erzählungen färben aufeinander '
        'ab.',
    AktenQuelle('Wikipedia: Nahtoderfahrung',
        'https://de.wikipedia.org/wiki/Nahtoderfahrung'),
  ),
];

/// Reports that mention every feature in [keys].
List<NahtodBericht> nahtodMit(Set<String> keys) => [
      for (final b in nahtodBerichte)
        if (keys.every(b.merkmale.containsKey)) b,
    ];
