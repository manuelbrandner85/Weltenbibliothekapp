// Cases one to five: Tesla, Schauberger, Lakhovsky, Gerson, Rife.
// All quotes are taken from the linked papers.

import '../akten/akten_modell.dart';
import '../verborgene_lehren/modell.dart';
import 'heilmethoden_modell.dart';

const _patent = 'Patentschrift, gemeinfrei, über Google Patents';
const _teslaUrl =
    'https://teslauniverse.com/nikola-tesla/articles/high-frequency-oscillators-electro-therapeutic-and-other-purposes';
const _crukUrl =
    'https://www.cancerresearchuk.org/about-cancer/treatment/complementary-alternative-therapies/individual-therapies/rife-machine-and-cancer';
const _gersonUrl =
    'https://www.cancer.gov/about-cancer/treatment/cam/hp/gerson-pdq';

const heilTesla = HeilFall(
  id: 'tesla',
  name: 'Nikola Tesla',
  titel: 'Strom, der heilen soll',
  wann: '1891 bis 1898',
  kurz: 'Er schickte schnelle Ströme durch seinen eigenen Körper und '
      'erzählte Ärzten davon. Dann nahm der Handel ihm die Sache aus der '
      'Hand.',
  bild: AktenBild(
    datei: 'energie/heilmethoden/patent_tesla.webp',
    breite: 720,
    hoehe: 1058,
    text: 'Blatt eins aus Teslas Patent für ein Gerät, das Ozon erzeugt, '
        'erteilt am 22. September 1896.',
    herkunft: _patent,
    url: 'https://patents.google.com/patent/US568177A/en',
  ),
  behauptung:
      'Tesla fand, dass sehr schnelle Wechselströme durch den Körper gehen, '
      'ohne ihn zu erschüttern. Er spürte Wärme und glaubte, dass Ärzte '
      'daraus etwas machen könnten. Eine Heilung bestimmter Krankheiten '
      'versprach er in seinem Vortrag von 1898 nicht.',
  heute: 'In Videos und Läden heißt es bis heute, Tesla habe eine Medizin aus '
      'Schwingungen gefunden, die man dem Volk vorenthält. Verkauft werden '
      'Violettstrahler, Spulen, Platten und Anhänger mit seinem Namen.',
  ablauf: [
    AktenStation('1891', 'Tesla schreibt über schnelle Ströme am Körper.'),
    AktenStation('22. September 1896',
        'Er bekommt ein Patent auf ein Gerät, das Ozon erzeugt.'),
    AktenStation(
        'September 1898',
        'Bei einem Treffen der Elektroärzte in Buffalo wird sein Vortrag '
            'über Geräte für die Heilkunde vorgestellt.'),
    AktenStation('17. November 1898',
        'Der Vortrag erscheint in der Zeitschrift Electrical Engineer.'),
    AktenStation(
        'Um 1920', 'Firmen verkaufen Violettstrahler gegen fast jedes Leiden.'),
    AktenStation(
        '1951',
        'In den USA werden Geräte beschlagnahmt, weil die Werbung falsch '
            'war.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Teslas Vortrag für Ärzte, 1898',
      text: 'Er beschreibt, was er an sich selbst sah, und überlässt den '
          'Ärzten die Frage, wozu es taugt.',
      zitat: 'The only plausible explanation I have so far found is that the '
          'tissues are condensers.',
      deutsch: 'Die einzige einleuchtende Erklärung, die ich bisher gefunden '
          'habe, ist, dass die Gewebe Kondensatoren sind.',
      url: _teslaUrl,
    ),
    HeilDokument(
      titel: 'Teslas eigene Warnung im selben Text',
      text: 'Nach diesem Satz suchst du in der Werbung mit seinem Namen '
          'meist vergeblich.',
      zitat: 'One should be cautious in performing such experiments for more '
          'than one reason.',
      deutsch: 'Man sollte bei solchen Versuchen vorsichtig sein, und das aus '
          'mehr als einem Grund.',
      url: _teslaUrl,
    ),
    HeilDokument(
      titel: 'Die Tesla-Akte des FBI',
      text: 'Nach seinem Tod 1943 fragten viele nach seinen Papieren. Hier '
          'liegen die freigegebenen Seiten.',
      url: 'https://archive.org/details/NikolaTeslaFBIfile',
    ),
  ],
  andere:
      'Tesla hatte einen Weg gefunden, den Körper mit Schwingung zu nähren. '
      'Weil man Strom nicht als Pille verkaufen kann, verschwand das Wissen. '
      'Die Beschlagnahmen der 1950er Jahre zeigen, wie unbequem Geräte für '
      'zu Hause waren.',
  offiziell:
      'Aus derselben Technik wurde etwas Echtes: die Diathermie, also Wärme '
      'im Gewebe, und das Schneiden mit Strom im Operationssaal. Für die '
      'großen Versprechen der Violettstrahler fehlten Belege. Beschlagnahmt '
      'wurde wegen falscher Werbung.',
  offen: [
    'Was notierte Tesla über seine Versuche an sich selbst, das nie '
        'gedruckt wurde?',
    'Hat jemand die alten Geräte je ordentlich an Kranken geprüft, statt sie '
        'nur zu verkaufen oder zu verbieten?',
  ],
  geld: 'Verdient haben vor allem die Hersteller der Koffer um 1920 und später '
      'alle, die Teslas Namen auf Geräte drucken.',
  befunde: [
    HeilBefund(
        HeilAntwort.ja,
        'Die Wärme im Gewebe schon, daraus wurde die Diathermie. Die Heilung '
        'von fast allem, mit der die Koffer warben, nicht.'),
    HeilBefund(
        HeilAntwort.nein,
        'Teslas Vortrag enthält Beobachtungen und Ideen, keine '
        'Krankenakten.'),
    HeilBefund(
        HeilAntwort.ja, 'Vor allem von den Herstellern der Violettstrahler.'),
    HeilBefund(HeilAntwort.ja,
        'In den 1950er Jahren wurden in den USA Geräte beschlagnahmt.'),
    HeilBefund(
        HeilAntwort.unklar,
        'Tesla berichtet selbst von Gefahren. Zu Schäden durch die '
        'Handgeräte haben wir keine Zahlen gefunden.'),
  ],
  heisst: 'Der Erfinder war vorsichtiger als seine Verkäufer. Schau immer '
      'nach, was jemand wirklich gesagt hat und was andere ihm in den Mund '
      'legen.',
  tun: 'Lies Teslas Warnung einmal laut. Denk dann an ein Produkt, das mit '
      'einem berühmten Namen wirbt.',
  frage: 'Wem glaubst du eher: dem Forscher oder dem, der mit ihm wirbt?',
  wege: [
    HeilWeg('Die Akte: Violettstrahler', 'akte:tesla_hochfrequenz'),
    HeilWeg('Die Akte: Teslas Nachlass', 'akte:tesla_nachlass'),
  ],
  quellen: [
    AktenQuelle('Tesla, Electrical Engineer, 17. November 1898', _teslaUrl),
    AktenQuelle('Patent US 568,177 von 1896',
        'https://patents.google.com/patent/US568177A/en'),
    AktenQuelle('Wikipedia, Violet ray (englisch)',
        'https://en.wikipedia.org/wiki/Violet_ray'),
  ],
);

const heilSchauberger = HeilFall(
  id: 'schauberger',
  name: 'Viktor Schauberger',
  titel: 'Das lebendige Wasser',
  wann: '1922 bis 1958',
  kurz: 'Ein Förster las im Bach, wie Wasser gern fließt. Seine Rinnen '
      'funktionierten. Aus seiner Idee vom lebendigen Wasser wurde ein '
      'Markt.',
  bild: AktenBild(
    datei: 'akten/tesla_6.webp',
    breite: 500,
    hoehe: 686,
    text: 'Viktor Schauberger, Förster und Erfinder aus Oberösterreich.',
    herkunft: 'Urheber unbekannt, gemeinfrei, Wikimedia Commons',
    url: 'https://commons.wikimedia.org/wiki/File:Viktor_Schauberger2.jpg',
  ),
  behauptung: 'Wasser brauche den Wirbel, so wie es im Bergbach fließt. Seine '
      'Anhänger sagen: In geraden Rohren werde es müde, und mit ihm Boden, '
      'Pflanze und Mensch. Geräte nach dem Vorbild der Quelle sollen es '
      'wieder frisch machen.',
  heute: 'Das Institut seiner Familie bewahrt seine Schriften. Viele Anbieter '
      'von Wasserwirblern berufen sich auf ihn.',
  ablauf: [
    AktenStation(
        '1922',
        'Seine Schwemmanlage in Steyrling bringt Holz viel billiger ins '
            'Tal.'),
    AktenStation('1930',
        'In Österreich wird sein Patent auf eine Strahlturbine erteilt.'),
    AktenStation(
        '1944',
        'Er arbeitet mit Häftlingen aus dem Konzentrationslager '
            'Mauthausen.'),
    AktenStation('1952', 'In Stuttgart werden gewendelte Rohre untersucht.'),
    AktenStation('25. September 1958', 'Er stirbt in Linz.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Das Patent auf die Strahlturbine',
      text: 'Eine technische Schrift von 1930. Um Gesundheit geht es darin '
          'nicht.',
      url: 'https://patents.google.com/patent/AT117749B/de',
    ),
    HeilDokument(
      titel: 'Sein Lebenslauf beim Institut der Familie',
      text: 'Hier liest du die Sicht seiner Erben, auch auf die Messungen '
          'von 1952 und die Reise in die USA.',
      url: 'https://pks.or.at/?p=189',
    ),
  ],
  andere:
      'Schauberger verstand die Natur besser als die Ingenieure. Seine Rinnen '
      'beweisen, dass er richtig hinsah. Die Amerikaner holten ihn 1958 in '
      'die USA und behielten seine Pläne. Wenige Tage nach der Rückkehr war '
      'er tot.',
  offiziell:
      'Die Rinnen sind belegt und werden bewundert. Für eine Heilwirkung von '
      'verwirbeltem Wasser haben wir keine Prüfung an Kranken gefunden. Den '
      'Streit um die Pläne schildert vor allem das Institut der Familie.',
  offen: [
    'Was stand in den Verträgen, die er in den USA unterschrieb?',
    'Schmeckt verwirbeltes Wasser wirklich besser? Hier lohnt ein Versuch '
        'mit verbundenen Augen.',
  ],
  geld: 'Zu Lebzeiten brachten ihm die Rinnen Aufträge, viele Maschinen gingen '
      'zu Bruch. Heute verdient der Handel an Geräten, die Wasser '
      'verwirbeln.',
  befunde: [
    HeilBefund(
        HeilAntwort.nein,
        'Bewährt haben sich die Rinnen. Eine Heilung durch Wasser hat '
        'niemand wiederholt, soweit wir es finden konnten.'),
    HeilBefund(HeilAntwort.nein, 'Krankenakten gibt es hier nicht.'),
    HeilBefund(HeilAntwort.ja, 'Vor allem heute mit Geräten für Wasser.'),
    HeilBefund(
        HeilAntwort.ja,
        '1945 nahmen US-Truppen Geräte und Unterlagen für eine Zeit unter '
        'Verschluss.'),
    HeilBefund(
        HeilAntwort.unklar,
        'Zu Schäden durch das Wasser haben wir nichts gefunden. Dunkel ist '
        'etwas anderes: Im Krieg arbeiteten Häftlinge aus Mauthausen für '
        'ihn.'),
  ],
  heisst: 'Jemand kann an einer Stelle recht haben und an einer anderen '
      'irren. Du darfst das eine lieben und das andere prüfen.',
  tun: 'Setz dich heute fünf Minuten an fließendes Wasser, ein Bach oder ein '
      'Brunnen genügt. Schau nur, wie es sich bewegt.',
  frage: 'Was hast du beim Hinschauen in der Natur selbst gelernt?',
  wege: [
    HeilWeg('Die Akte: Schauberger', 'akte:tesla_schauberger'),
  ],
  quellen: [
    AktenQuelle('Wikipedia, Viktor Schauberger',
        'https://de.wikipedia.org/wiki/Viktor_Schauberger'),
    AktenQuelle('Institut der Familie Schauberger, Lebenslauf',
        'https://pks.or.at/?p=189'),
    AktenQuelle(
        'Patent AT 117749', 'https://patents.google.com/patent/AT117749B/de'),
  ],
);

const heilLakhovsky = HeilFall(
  id: 'lakhovsky',
  name: 'Georges Lakhovsky',
  titel: 'Die Geranie, die weiterlebte',
  wann: '1924 bis 1942',
  kurz: 'Ein Ingenieur legte einen Metallring um eine kranke Pflanze. Sie '
      'blühte wieder. Daraus wurde eine Lehre von schwingenden Zellen.',
  bild: AktenBild(
    datei: 'energie/heilmethoden/geranie_1.webp',
    breite: 1100,
    hoehe: 827,
    text: 'Die Geranie mit dem offenen Ring, daneben unbehandelte Pflanzen. '
        'Aufgenommen Ende Januar 1925.',
    herkunft: 'Aus Lakhovsky, La santé par les ondes, 1929. Bibliothèque '
        'interuniversitaire de santé, Paris, über archive.org',
    url: 'https://archive.org/details/BIUSante_84832x04',
  ),
  behauptung:
      'Jede Zelle sei ein kleiner Schwingkreis. Krank werde sie, wenn ihre '
      'Schwingung gestört sei. Offene Metallringe und später ein Gerät mit '
      'vielen Wellenlängen sollten die Schwingung wieder ins Lot bringen.',
  heute: 'Nachbauten seines Geräts werden bis heute angeboten. Auch viele '
      'Kupferringe und Spiralen berufen sich auf ihn.',
  ablauf: [
    AktenStation('1869 oder 1870',
        'Er wird bei Minsk geboren und lebt später in Paris.'),
    AktenStation(
        '4. Dezember 1924',
        'An der Pariser Klinik Salpêtrière bekommt eine mit Krebs geimpfte '
            'Geranie einen Metallring von 30 Zentimetern.'),
    AktenStation(
        'Juni 1925',
        'Die Pflanze blüht. Alle unbehandelten sind nach seinem Bericht '
            'tot.'),
    AktenStation('1929',
        'Das Heft „La santé par les ondes“ sammelt Berichte von Ärzten.'),
    AktenStation(
        '12. Juni 1934',
        'Er bekommt in den USA das Patent auf sein Gerät mit vielen '
            'Wellenlängen.'),
    AktenStation('4. Dezember 1940',
        'Mit dem Schiff aus Lissabon erreicht er New York.'),
    AktenStation('31. August 1942', 'Er stirbt in New York.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Das zweite Foto, Juni 1925',
      text: 'Dieselbe Geranie, einige Monate später. Man sieht eine blühende '
          'Pflanze und daneben drei Töpfe mit dürren Stängeln. Es ist ein '
          'starkes Bild und zugleich ein sehr kleiner Versuch.',
      zitat: 'La plante est désormais complètement guérie. Elle a continué '
          'de croître et a fleuri. Quant aux témoins, dont elle est toujours '
          'restée entourée, ils sont tous morts.',
      deutsch: 'Die Pflanze ist nun vollständig geheilt. Sie ist weiter '
          'gewachsen und hat geblüht. Die Vergleichspflanzen, von denen sie '
          'immer umgeben blieb, sind alle tot.',
      url: 'https://archive.org/details/BIUSante_84832x04',
      fund: Fund('BIUSante_84832x04', 13,
          'Georges Lakhovsky, La santé par les ondes, 1929',
          herkunft: 'Bibliothèque interuniversitaire de santé, Paris, über '
              'archive.org'),
      bild: AktenBild(
        datei: 'energie/heilmethoden/geranie_2.webp',
        breite: 896,
        hoehe: 1200,
        text: 'Seite aus dem Heft von 1929 mit der blühenden Geranie.',
        herkunft: 'Lakhovsky, La santé par les ondes, 1929. Bibliothèque '
            'interuniversitaire de santé, Paris, über archive.org',
        url: 'https://archive.org/details/BIUSante_84832x04',
      ),
    ),
    HeilDokument(
      titel: 'Das Patent von 1934',
      text: 'Ein Patent schützt eine Bauweise. Es prüft nicht, ob jemand '
          'davon gesund wird.',
      url: 'https://patents.google.com/patent/US1962565A/en',
      bild: AktenBild(
        datei: 'energie/heilmethoden/patent_lakhovsky.webp',
        breite: 720,
        hoehe: 1058,
        text: 'Erstes Blatt des Patents mit Lakhovskys Unterschrift.',
        herkunft: _patent,
        url: 'https://patents.google.com/patent/US1962565A/en',
      ),
    ),
  ],
  andere:
      'Lakhovsky war seiner Zeit voraus. Er sah, dass Leben Schwingung ist. '
      'Ärzte arbeiteten mit seinen Ringen und berichteten von Besserungen. '
      'Nach seinem Tod in New York wurde es still um das Gerät, und niemand '
      'fragte mehr danach.',
  offiziell:
      'Die Berichte sind Einzelfälle ohne Vergleichsgruppe. Der Krebs der '
      'Geranien entsteht durch Bakterien und ist etwas anderes als Krebs beim '
      'Menschen. Eine Studie, die den Nutzen seines Geräts bei Kranken zeigt, '
      'haben wir nicht gefunden.',
  offen: [
    'Hat jemand den Geranienversuch mit vielen Pflanzen wiederholt und das '
        'Ergebnis veröffentlicht?',
    'Wie starb er genau? Erzählt wird von einem Autounfall, die Berichte '
        'gehen auseinander.',
    'Wo sind die Unterlagen der Ärzte, die mit ihm arbeiteten?',
  ],
  geld: 'Lakhovsky meldete Patente an und veröffentlichte viele Bücher. Heute '
      'verdienen Hersteller von Nachbauten. Was er selbst einnahm, wissen wir '
      'nicht.',
  befunde: [
    HeilBefund(HeilAntwort.nein,
        'Wir haben keine unabhängige Wiederholung bei Kranken gefunden.'),
    HeilBefund(
        HeilAntwort.nein,
        'Das Heft von 1929 druckt Beobachtungen einzelner Ärzte, keine '
        'vollständigen Akten.'),
    HeilBefund(HeilAntwort.ja, 'Mit Büchern und heute mit Nachbauten.'),
    HeilBefund(HeilAntwort.unklar,
        'Zu einem Verbot zu seinen Lebzeiten haben wir nichts gefunden.'),
    HeilBefund(HeilAntwort.unklar,
        'In unseren Quellen stehen keine Zahlen, weder gute noch schlechte.'),
  ],
  heisst: 'Ein Foto kann dich mehr überzeugen als hundert Tabellen. Es '
      'bleibt trotzdem eine einzige Pflanze.',
  tun: 'Schau dir beide Fotos noch einmal an und zähle die Töpfe. Überleg, '
      'wie viele Pflanzen du sehen wolltest, um sicher zu sein.',
  frage: 'Was müsste passieren, damit du deine Meinung änderst?',
  wege: [
    HeilWeg('Die Aura und das feine Feld', 'seite:aura'),
  ],
  quellen: [
    AktenQuelle('La santé par les ondes, 1929, vollständig',
        'https://archive.org/details/BIUSante_84832x04'),
    AktenQuelle('Patent US 1,962,565 von 1934',
        'https://patents.google.com/patent/US1962565A/en'),
    AktenQuelle('Wikipedia, Georges Lakhovsky (englisch)',
        'https://en.wikipedia.org/wiki/Georges_Lakhovsky'),
    AktenQuelle('Wikipedia, Agrobacterium: Krebs bei Pflanzen (englisch)',
        'https://en.wikipedia.org/wiki/Agrobacterium'),
  ],
);

const heilGerson = HeilFall(
  id: 'gerson',
  name: 'Max Gerson',
  titel: 'Der Arzt mit den Säften',
  wann: '1928 bis heute',
  kurz: 'Ein deutscher Arzt setzte auf strenge Kost gegen Krebs. Vor dem '
      'US-Senat zeigte er fünf Kranke. Heute wird die Methode in Mexiko '
      'angeboten.',
  warnung: 'Nach den Quellen starben Menschen, die eine Krebsbehandlung durch '
      'diese Methode ersetzten, und einige durch die Anwendung selbst. '
      'Probier sie nicht aus.',
  behauptung:
      'Krebs entstehe durch einen vergifteten und aus dem Gleichgewicht '
      'geratenen Stoffwechsel. Eine strenge Kost und Reinigungen sollten den '
      'Körper so stärken, dass er sich selbst heilt.',
  heute: 'Seine Tochter Charlotte gründete 1977 das Gerson Institute in '
      'Kalifornien. Es wirbt bis heute für die Methode, vor allem mit '
      'Berichten von Patienten.',
  ablauf: [
    AktenStation('18. Oktober 1881', 'Geboren in Wongrowitz, heute Polen.'),
    AktenStation(
        '1928',
        'Bisher behandelte er Migräne und Tuberkulose mit Kost. Nun beginnt '
            'er auch bei Krebs.'),
    AktenStation('1933', 'Er verlässt Deutschland.'),
    AktenStation('1936', 'Er kommt in die USA.'),
    AktenStation(
        '1946', 'Vor einem Ausschuss des US-Senats stellt er fünf Kranke vor.'),
    AktenStation(
        '1947 und 1959',
        'Das Nationale Krebsinstitut der USA prüft erst zehn, dann fünfzig '
            'seiner Fälle.'),
    AktenStation(
        '1958',
        'Sein Buch erscheint. New York setzt seine Zulassung für zwei Jahre '
            'aus.'),
    AktenStation('8. März 1959', 'Gerson stirbt an einer Lungenentzündung.'),
    AktenStation(
        '1979 bis 1981',
        'In San Diego kommen zehn Patienten der Methode mit einer schweren '
            'Infektion ins Krankenhaus, fünf im Koma.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Übersicht des US-Krebsinstituts',
      text: 'Die Seite für Fachleute erzählt die Geschichte und listet die '
          'Prüfungen auf, auch die der eigenen Behörde. Dort stehen auch die '
          'dokumentierten Schäden.',
      url: _gersonUrl,
    ),
    HeilDokument(
      titel: 'Das Urteil der Amerikanischen Krebsgesellschaft',
      text: 'So wird sie in der Wikipedia mit Quelle zitiert.',
      zitat: '[t]here is no reliable scientific evidence that Gerson therapy '
          'is effective in treating cancer',
      deutsch: 'Es gibt keinen verlässlichen wissenschaftlichen Beleg, dass '
          'die Gerson-Therapie bei der Behandlung von Krebs wirkt.',
      url: 'https://en.wikipedia.org/wiki/Max_Gerson',
    ),
  ],
  andere:
      'Gerson war ein Arzt mit frühen Erfolgen. Als er vor dem Senat Menschen '
      'zeigte, denen es besser ging, ging es um viel Geld für die Forschung. '
      'Danach verlor er Versicherung und Zulassung. Anhänger sagen, man habe '
      'ihn zum Schweigen gebracht.',
  offiziell: 'Bei den zehn Fällen von 1947 hatten die Kranken zugleich übliche '
      'Behandlungen bekommen. Man konnte also nicht sagen, was half. Auch die '
      'fünfzig Fälle von 1959 belegten keinen Nutzen. In einer Befragung aus '
      'Tijuana ließen sich nur 18 von 38 Krebskranken bis zu fünf Jahre '
      'verfolgen. 17 von ihnen starben.',
  offen: [
    'Warum wurde die Methode nie in einer Studie geprüft, die beide Seiten '
        'anerkennen?',
    'Was wurde aus den fünf Menschen, die 1946 vor dem Senat standen?',
    'Wie viel hält von seinen frühen Erfolgen bei Tuberkulose der Haut '
        'einer heutigen Prüfung stand?',
  ],
  geld: 'Die Behandlung in Mexiko, Bücher und Kurse bringen Geld ein. Anhänger '
      'verweisen auf die Einnahmen der Pharmafirmen. Beides darf man wissen, '
      'und beides beantwortet nicht, was wirkt.',
  befunde: [
    HeilBefund(HeilAntwort.nein,
        'Keine unabhängige Stelle konnte die Ergebnisse bestätigen.'),
    HeilBefund(
        HeilAntwort.nein,
        'Zweimal wurden Fälle eingereicht. Die Unterlagen reichten beide '
        'Male nicht als Beleg.'),
    HeilBefund(HeilAntwort.ja, 'Durch Behandlungen, Bücher und Kurse.'),
    HeilBefund(
        HeilAntwort.ja,
        '1958 wurde Gersons Zulassung für zwei Jahre ausgesetzt. In den USA '
        'darf die Methode nicht vermarktet werden.'),
    HeilBefund(
        HeilAntwort.ja,
        'Dokumentiert sind Infektionen, gestörte Salzwerte und Todesfälle. '
        '2015 starb die Bloggerin Jessica Ainscough mit 29 Jahren.'),
  ],
  heisst: 'Der Wunsch, selbst etwas tun zu können, ist zutiefst menschlich. '
      'Gerade deshalb verdient er ehrliche Antworten.',
  tun: 'Wenn du jemanden kennst, der krank ist: Frag heute, was ihm guttut, '
      'statt ihm etwas zu empfehlen.',
  frage: 'Was brauchst du, wenn du dich ohnmächtig fühlst?',
  quellen: [
    AktenQuelle(
        'Nationales Krebsinstitut der USA, Gerson-Therapie', _gersonUrl),
    AktenQuelle('Wikipedia, Max Gerson (englisch)',
        'https://en.wikipedia.org/wiki/Max_Gerson'),
  ],
);

const heilRife = HeilFall(
  id: 'rife',
  name: 'Royal Rife',
  titel: 'Das Mikroskop und der Strahl',
  wann: '1929 bis 1971',
  kurz: 'Er baute Mikroskope, über die Zeitungen staunten, und einen Strahl, '
      'der Erreger schwächen sollte. Heute wird mit seinem Namen gehandelt.',
  warnung:
      'Nach den Quellen starben Krebskranke, die ihre Behandlung abbrachen '
      'und auf solche Geräte vertrauten.',
  bild: AktenBild(
    datei: 'akten/tesla_10.webp',
    breite: 960,
    hoehe: 1047,
    text: 'Royal Raymond Rife in seinem Labor, November 1929.',
    herkunft: 'Urheber unbekannt, CC BY-SA 4.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Royal_Raymond_Rife_in_his_Lab_-_November_1929.jpg',
  ),
  behauptung: 'Jeder Krankheitserreger habe eine eigene Schwingung, an der er '
      'zerbreche. Rife nannte sie „Mortal Oscillatory Rate“, die tödliche '
      'Schwingungsrate. Sehen wollte er das unter Mikroskopen mit '
      '17.000facher Vergrößerung.',
  heute: 'Seit dem Buch von Barry Lynes aus dem Jahr 1987 gibt es viele Geräte '
      'mit seinem Namen. Zu einem Treffen in Seattle kamen 2006 über 300 '
      'Menschen.',
  ablauf: [
    AktenStation('16. Mai 1888', 'Geboren in Elkhorn, Nebraska.'),
    AktenStation('10. September 1929',
        'Er bekommt ein Patent auf eine Lampe für Mikroskope.'),
    AktenStation(
        '1931',
        'Zeitungen berichten über seine Arbeit. Er selbst warnt vor '
            'Betrügern, die mit elektrischen Schwingungen Heilung '
            'versprechen.'),
    AktenStation('6. Mai 1938',
        'Die Evening Tribune in San Diego schreibt über seinen Strahl.'),
    AktenStation(
        '1944',
        'Der Jahresbericht der Smithsonian Institution beschreibt sein '
            'Mikroskop.'),
    AktenStation(
        '5. August 1971', 'Er stirbt mit 83 Jahren, arm und verbittert.'),
    AktenStation('1996 bis 2009',
        'US-Gerichte verurteilen mehrere Händler von Rife-Geräten.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Rifes Patent von 1929',
      text: 'Ein Patent auf den Strahl gegen Krankheiten haben wir nicht '
          'gefunden. Dieses hier betrifft eine Lampe für Mikroskope.',
      url: 'https://patents.google.com/patent/US1727618A/en',
      bild: AktenBild(
        datei: 'energie/heilmethoden/patent_rife.webp',
        breite: 720,
        hoehe: 1058,
        text: 'Zeichnung zu Rifes Lampe für Mikroskope, erteilt am 10. '
            'September 1929.',
        herkunft: _patent,
        url: 'https://patents.google.com/patent/US1727618A/en',
      ),
    ),
    HeilDokument(
      titel: 'Cancer Research UK über heutige Geräte',
      text: 'Die britische Krebsorganisation hat die Versprechen geprüft.',
      zitat: 'There is no reliable evidence that the Rife machine works as a '
          'cure for cancer.',
      deutsch: 'Es gibt keinen verlässlichen Beleg, dass die Rife-Maschine '
          'als Heilmittel gegen Krebs wirkt.',
      url: _crukUrl,
    ),
  ],
  andere: 'Rife konnte Erreger lebend sehen und mit Schwingung töten. Der '
      'Ärzteverband und die Gesundheitsbehörden haben ihn deshalb vernichtet '
      'und seine Kollegen eingeschüchtert. So sah es Rife selbst, und so '
      'erzählt es Barry Lynes.',
  offiziell:
      'Die Mikroskope gab es, doch einige seiner Beobachtungen widersprechen '
      'dem, was man heute über Bakterien weiß. Rife selbst sagte 1938 nicht, '
      'er könne Krebs heilen. Eine ordentliche Studie seines Strahls ist '
      'nicht überliefert.',
  offen: [
    'Was zeigen seine alten Filme wirklich? Eine Auswertung mit heutigem '
        'Wissen wäre spannend.',
    'Warum veröffentlichten die Ärzte, die ihn lobten, nie ihre '
        'Krankenakten?',
  ],
  geld: 'Rife starb arm. Verdient haben andere. Eine Fachzeitschrift öffnete '
      'ein Gerät für 105 australische Dollar und fand eine Batterie, einen '
      'einfachen Baustein und zwei Kupferrohre. Ein Händler wurde 2009 in 26 '
      'Punkten schuldig gesprochen.',
  befunde: [
    HeilBefund(HeilAntwort.nein,
        'Für den Strahl gibt es keine anerkannte Wiederholung.'),
    HeilBefund(HeilAntwort.nein,
        'Von behandelten Kranken wird erzählt, geprüfte Akten fehlen.'),
    HeilBefund(HeilAntwort.ja, 'Vor allem nach 1987 durch Händler.'),
    HeilBefund(
        HeilAntwort.ja,
        'Gegen Händler gab es Verfahren und Urteile. Dass der Staat Rifes '
        'Labor zerstörte, haben wir nicht belegt gefunden.'),
    HeilBefund(
        HeilAntwort.ja,
        'In den USA und Australien starben Krebskranke, die auf solche '
        'Geräte setzten.'),
  ],
  heisst: 'Rife warnte selbst vor Leuten, die Heilung durch elektrische '
      'Schwingung versprechen. Heute tun das viele in seinem Namen.',
  tun: 'Such in einer Werbung, die dir begegnet, den Satz, der die Heilung '
      'verspricht. Frag dich: Wer hat das gezählt?',
  frage: 'Woran merkst du, dass dir jemand etwas verkaufen will?',
  wege: [
    HeilWeg('Die Akte: Rife', 'akte:tesla_rife'),
  ],
  quellen: [
    AktenQuelle('Wikipedia, Royal Rife (englisch)',
        'https://en.wikipedia.org/wiki/Royal_Rife'),
    AktenQuelle('Cancer Research UK, Rife machine', _crukUrl),
    AktenQuelle('Patent US 1,727,618 von 1929',
        'https://patents.google.com/patent/US1727618A/en'),
  ],
);
