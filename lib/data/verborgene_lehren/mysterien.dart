// Walks through three ancient mysteries, station by station. Every station
// keeps apart what the sources say and what nobody ever told.

import '../akten/akten_modell.dart';
import 'bilder.dart';
import 'modell.dart';

class MysterienStation {
  const MysterienStation({
    required this.titel,
    required this.gang,
    required this.belegt,
    required this.offen,
    required this.fund,
    required this.bild,
  });

  final String titel;

  /// What you would have seen and done, told in the present.
  final String gang;

  /// What a source says, with the name of the source.
  final String belegt;

  /// What was kept silent or is only assumed.
  final String offen;
  final Fund fund;
  final AktenBild bild;
}

class MysterienWeg {
  const MysterienWeg({
    required this.id,
    required this.name,
    required this.ort,
    required this.kurz,
    required this.vorab,
    required this.stationen,
    required this.danach,
    required this.quellen,
    this.weiter = const {},
  });

  final String id;
  final String name;
  final String ort;
  final String kurz;

  /// What to know before the walk: how good are the sources?
  final String vorab;
  final List<MysterienStation> stationen;
  final String danach;
  final List<AktenQuelle> quellen;

  /// Places in the app to read on: title and target for the link opener.
  final Map<String, String> weiter;
}

const _antonTitel = 'Die Mysterien von Eleusis, von H. Anton, 1899';
const _cumontTitel =
    'Die Mysterien des Mithra, von Franz Cumont, deutsche Ausgabe 1903';
const _eselTitel =
    'Apulejus, Der goldene Esel, übersetzt von August Rode, 1783';
const _bsb = 'Bayerische Staatsbibliothek, gemeinfrei';

const mysterienWege = <MysterienWeg>[
  MysterienWeg(
    id: 'eleusis',
    name: 'Eleusis',
    ort: 'Bei Athen, Feier der Demeter und der Persephone',
    kurz: 'Neun Tage im Herbst, eine Nacht im Dunkeln und ein Geheimnis, das '
        'nie verraten wurde.',
    vorab:
        'Auf Verrat stand die Todesstrafe. Deshalb wissen wir viel über die '
        'Tage davor und fast nichts über den Kern. Das Buch, auf das sich '
        'diese Stationen stützen, trägt die antiken Stellen zusammen. Es ist '
        'von 1899. Wo der Verfasser nur vermutet, steht es dabei.',
    stationen: [
      MysterienStation(
        titel: 'Der Ruf',
        gang:
            'Es ist Herbst in Athen. Boten haben einen Frieden ausgerufen, '
            'damit alle sicher reisen können. Auf dem Platz ruft ein Priester '
            'aus, wer kommen darf und wer gehen muss.',
        belegt:
            'Zugelassen war, wer Griechisch verstand, später auch Römer, dazu '
            'Frauen und Sklaven. Mörder waren ausgeschlossen. Der Friede '
            'dauerte rund 55 Tage.',
        offen:
            'Den genauen Wortlaut des Rufs kennen wir nur aus kurzen '
            'Andeutungen späterer Autoren.',
        fund: Fund('diemysterienvon00antogoog', 43, _antonTitel),
        bild: bildEleusisFackeln,
      ),
      MysterienStation(
        titel: 'Das Bad im Meer und das Ferkel',
        gang:
            'Jemand ruft: An das Meer, ihr Mysten! Du läufst mit allen zum '
            'Strand und wäschst dich. Auf dem Arm trägst du ein Ferkel, das '
            'du geopfert hast, wenn der Tag zu Ende geht.',
        belegt:
            'Der Ruf ist überliefert. Beim Komödiendichter Aristophanes '
            'bittet einer: „So leihe mir 3 Drachmen für ein Ferkelchen: die '
            'Mysterienweihe brauch’ ich, wenn ich sterben soll.“',
        offen:
            'Warum gerade ein Ferkel, hat kein Eingeweihter erklärt. Die '
            'Deutungen dazu stammen von Außenstehenden.',
        fund: Fund('diemysterienvon00antogoog', 45, _antonTitel),
        bild: bildEleusisFerkel,
      ),
      MysterienStation(
        titel: 'Das Haupt verhüllt',
        gang:
            'Du sitzt auf einem Hocker. Ein Tuch liegt über deinem Kopf, '
            'unter deinen Füßen ein Widderfell. Du siehst nichts mehr und '
            'hörst nur, was um dich geschieht.',
        belegt:
            'Die Reinigung mit Verhüllung und Widderfell gehört zu den '
            'Vorbereitungen. Eine Marmorurne in Rom zeigt die Bilder in einer '
            'Reihe.',
        offen:
            'Ob die Urne genau Eleusis zeigt oder eine ähnliche Weihe, ist '
            'nicht sicher.',
        fund: Fund('diemysterienvon00antogoog', 46, _antonTitel),
        bild: bildEleusisUrneZeichnung,
      ),
      MysterienStation(
        titel: 'Der heilige Weg',
        gang:
            'Am Morgen bricht ein langer Zug auf. Du trägst einen Kranz aus '
            'Myrte, vor dir singen Menschen den Namen Iakchos. An der Brücke '
            'über den Kephisos stehen Leute und rufen dir Spott zu. Am Abend '
            'brennen die Fackeln.',
        belegt:
            'Myrte, Fackeln, der Ruf Iakchos und die Spottreden an der Brücke '
            'sind in antiken Texten genannt.',
        offen:
            'Wie lange man unterwegs hielt und was an jedem Heiligtum am '
            'Wegrand geschah, ist nur in Teilen bekannt.',
        fund: Fund('diemysterienvon00antogoog', 57, _antonTitel),
        bild: bildEleusisHeiligtum,
      ),
      MysterienStation(
        titel: 'Fasten und der Trank',
        gang:
            'Du hast gefastet, wie Demeter fastete, als sie ihre Tochter '
            'suchte. Nun reicht man dir einen Becher mit Kykeon, einem Trank '
            'aus Gerste und Polei-Minze.',
        belegt:
            'Der Kirchenvater Clemens nennt den Spruch der Eingeweihten: „ich '
            'fastete, ich trank den Kykeon, ich nahm aus der Kiste, ich '
            'kostete, ich legte in den Korb und aus dem Korbe in die Kiste“.',
        offen:
            'Was in Kiste und Korb lag, steht nirgends sicher. Manche '
            'vermuten heute, der Trank habe berauscht. Einen Beweis dafür '
            'gibt es nicht.',
        fund: Fund('diemysterienvon00antogoog', 48, _antonTitel),
        bild: bildEleusisKorb,
      ),
      MysterienStation(
        titel: 'Die Nacht im Telesterion',
        gang:
            'Du stehst in einer großen dunklen Halle, dicht an dicht mit '
            'Hunderten. Du hörst Schritte, vielleicht Rufe. Angst geht durch '
            'die Reihen. Dann ist da plötzlich ein großes Licht.',
        belegt:
            'Plutarch beschreibt den Wechsel von Finsternis und Schrecken zu '
            'einem wunderbaren Licht. Die Sitzstufen der Halle sind in den '
            'Fels gehauen und bis heute zu sehen.',
        offen:
            'Was gezeigt, gesagt und getan wurde, hat kein Eingeweihter '
            'aufgeschrieben. Der Dichter des alten Hymnus sagt, „göttliche '
            'Scheu ja bindet die Sprache“.',
        fund: Fund('diemysterienvon00antogoog', 66, _antonTitel),
        bild: bildEleusisStufen,
      ),
      MysterienStation(
        titel: 'Die Ähre',
        gang:
            'Der oberste Priester tritt vor. In der Stille hält er etwas '
            'Kleines hoch: eine einzelne geschnittene Ähre.',
        belegt:
            'So berichtet es der christliche Schriftsteller Hippolyt. Er war '
            'ein Gegner der Mysterien und schrieb spät.',
        offen:
            'Ob das der Höhepunkt war oder nur ein Teil davon, bleibt offen. '
            'Auch Hippolyt sagt nicht, woher er es wusste.',
        fund: Fund('diemysterienvon00antogoog', 77, _antonTitel),
        bild: bildEleusisAhren,
      ),
      MysterienStation(
        titel: 'Der Morgen danach',
        gang:
            'Du gehst zurück ans Licht. Niemand fragt, was du gesehen hast, '
            'denn alle wissen, dass du es nicht sagen darfst. Aber viele '
            'merken dir an, dass du ruhiger bist.',
        belegt:
            'Der alte Hymnus sagt: „Selig, wer dieses geschaut von den '
            'erdgebornen Menschen.“ Pindar sagt: „er kennt des Lebens Ende '
            'Und kennt auch den von Zeus verliehenen Anfang des Lebens“. '
            'Cicero spricht von besserer Hoffnung im Sterben.',
        offen:
            'Warum diese Nacht die Angst vor dem Tod nahm, hat keiner von '
            'ihnen erklärt.',
        fund: Fund('diemysterienvon00antogoog', 81, _antonTitel),
        bild: bildEleusisWeg,
      ),
    ],
    danach:
        'Du kennst jetzt den ganzen äußeren Weg. Das Innerste fehlt, und das '
        'ist kein Fehler: Es fehlt seit der Antike. Zwei junge Männer, die '
        'ohne Weihe in das Heiligtum gerieten, wurden nach dem Bericht des '
        'Livius hingerichtet.',
    quellen: [
      AktenQuelle('H. Anton, Die Mysterien von Eleusis, 1899, Scan',
          'https://archive.org/details/diemysterienvon00antogoog'),
      AktenQuelle('Wikipedia: Mysterien von Eleusis',
          'https://de.wikipedia.org/wiki/Mysterien_von_Eleusis'),
    ],
    weiter: {'Große Frage: Was geschah in den Mysterien?': 'frage:mysterien'},
  ),
  MysterienWeg(
    id: 'mithras',
    name: 'Mithras',
    ort: 'Kleine Kulträume im ganzen Römischen Reich',
    kurz: 'Eine Bruderschaft unter der Erde mit sieben Stufen, von Rabe bis '
        'Vater.',
    vorab:
        'Von den Mithras-Anhängern gibt es kein eigenes heiliges Buch. Wir '
        'haben Räume, Bilder, Inschriften und Berichte von Gegnern. Franz '
        'Cumont schrieb 1903: „so bleiben wir vom Heiligtum ausgeschlossen“. '
        'Seine Ansicht, der Kult sei aus Persien gekommen, ist heute '
        'umstritten. Viele Funde kamen erst nach ihm ans Licht.',
    stationen: [
      MysterienStation(
        titel: 'Hinunter in die Höhle',
        gang:
            'Du steigst ein paar Stufen hinab. Der Raum ist lang und schmal. '
            'Links und rechts stehen gemauerte Bänke, am Ende flackert ein '
            'Licht vor einem Bild. Hier passen nur wenige Dutzend Menschen '
            'hinein.',
        belegt:
            'Solche Räume sind an vielen Orten ausgegraben, vom Hadrianswall '
            'bis Rom. Cumont schätzt eine Gemeinde auf höchstens etwa hundert '
            'Mitglieder.',
        offen:
            'Warum die Räume so klein blieben und man lieber neue baute, hat '
            'niemand aufgeschrieben.',
        fund: Fund('bub_gb_cD1O1FUnjssC', 147, _cumontTitel),
        bild: bildMithrasEingang,
      ),
      MysterienStation(
        titel: 'Schwur und Prüfung',
        gang:
            'Deine Augen sind verbunden, die Hände gefesselt. Man führt dich, '
            'du springst über eine Grube mit Wasser. Dann schneidet jemand '
            'die Fesseln durch. Du schwörst, zu schweigen.',
        belegt:
            'Ein christlicher Autor des 4. Jahrhunderts beschreibt '
            'Augenbinde, Fesseln aus Hühnerdärmen, den Sprung über das Wasser '
            'und einen Befreier mit dem Messer.',
        offen:
            'Der Bericht stammt von einem Gegner. Geschichten von Folter und '
            'Menschenopfern nennt Cumont ein „Reich der Fabel“.',
        fund: Fund('bub_gb_cD1O1FUnjssC', 146, _cumontTitel),
        bild: bildMithrasAltar,
      ),
      MysterienStation(
        titel: 'Die ersten Stufen: Rabe und Verborgener',
        gang:
            'Du bist jetzt Rabe und trägst beim Mahl die Speisen auf. Danach '
            'kommt die Stufe des Verborgenen. Ein Schleier bedeckt dich.',
        belegt:
            'Sieben Stufen nennt der Kirchenvater Hieronymus, und Inschriften '
            'bestätigen sie: Rabe, Verborgener, Soldat, Löwe, Perser, '
            'Sonnenläufer, Vater. Über die Feiern heißt es: „Die einen '
            'schlagen mit den Flügeln wie die Vögel und ahmen die Stimme des '
            'Raben nach, die andern brüllen wie Löwen“.',
        offen:
            'Den Namen der zweiten Stufe liest man verschieden. Cumont nennt '
            'sie Verborgener, viele Forscher lesen heute Bräutigam.',
        fund: Fund('bub_gb_cD1O1FUnjssC', 139, _cumontTitel),
        bild: bildMithrasKonjic,
      ),
      MysterienStation(
        titel: 'Der Soldat und der Kranz',
        gang:
            'Man hält dir einen Kranz auf der Spitze eines Schwertes hin. Du '
            'schiebst ihn von deinem Kopf weg und sagst, dass Mithras dein '
            'Kranz ist. Von nun an trägst du nie wieder einen.',
        belegt:
            'So erzählt es der Kirchenvater Tertullian. Die Antwort lautet '
            'bei Cumont: „Er gebührt meinem Gotte“. Dazu kommt ein Zeichen '
            'auf der Stirn.',
        offen:
            'Cumont hielt das Zeichen für ein eingebranntes Mal. Sicher ist '
            'das nicht.',
        fund: Fund('bub_gb_cD1O1FUnjssC', 142, _cumontTitel),
        bild: bildMithrasMosaik,
      ),
      MysterienStation(
        titel: 'Der Löwe und der Honig',
        gang:
            'Wasser passt nicht zu dir, denn du bist nun Feuer. Deshalb '
            'reinigt man deine Hände mit Honig. Ab jetzt gehörst du ganz zur '
            'Gemeinschaft.',
        belegt:
            'Man goss dem Löwen Honig auf die Hände und strich ihn auf die '
            'Zunge. Der Philosoph Porphyrius berichtet, dass die unteren '
            'Stufen nur dienten und erst die Löwen ganz teilnahmen.',
        offen:
            'Was die Löwen beim Feuer genau taten, zeigen nur Bilder ohne '
            'Erklärung.',
        fund: Fund('bub_gb_cD1O1FUnjssC', 143, _cumontTitel),
        bild: bildMithrasMosaik2,
      ),
      MysterienStation(
        titel: 'Das Bild wird enthüllt',
        gang:
            'Ein Vorhang gleitet zur Seite. Vielleicht klingen Glöckchen. Du '
            'siehst Mithras, der den Stier tötet. Er schaut dabei nicht hin. '
            'Ein Hund und eine Schlange lecken am Blut.',
        belegt:
            'Dieses Bild stand fast in jedem Kultraum. Cumont beschreibt '
            'den Augenblick, in dem das verdeckte Bild enthüllt wurde, und '
            'vermutet dazu ein Geläut von Glöckchen.',
        offen:
            'Was der Stier bedeutet, ist die größte offene Frage. Manche '
            'sehen darin eine Schöpfung, andere eine Sternkarte. Kein '
            'antiker Anhänger hat es erklärt.',
        fund: Fund('bub_gb_cD1O1FUnjssC', 150, _cumontTitel),
        bild: bildMithrasStier,
      ),
      MysterienStation(
        titel: 'Das Mahl mit der Sonne',
        gang:
            'Ihr liegt auf den Bänken und esst zusammen. Brot geht herum und '
            'ein Becher. Ihr nennt euch Brüder, egal ob Sklave oder Offizier.',
        belegt:
            'Ein Brot und einen Becher mit Wasser nennen christliche Autoren, '
            'die sich über die Ähnlichkeit zum Abendmahl ärgerten. Reliefs '
            'zeigen Mithras und den Sonnengott beim Essen.',
        offen:
            'Die Worte, die dabei gesprochen wurden, sind verloren. Cumont '
            'schreibt: „aber wir wissen fast nichts davon“.',
        fund: Fund('bub_gb_cD1O1FUnjssC', 144, _cumontTitel),
        bild: bildMithrasMahl,
      ),
    ],
    danach:
        'Aus der Höhle kommt man mit mehr Fragen heraus als hinein. Sicher '
        'sind die Räume, die sieben Namen und das gemeinsame Essen. Frauen '
        'nahmen nach heutiger Kenntnis nicht teil.',
    quellen: [
      AktenQuelle('Franz Cumont, Die Mysterien des Mithra, 1903, Scan',
          'https://archive.org/details/bub_gb_cD1O1FUnjssC'),
      AktenQuelle('Wikipedia: Mithraismus',
          'https://de.wikipedia.org/wiki/Mithraismus'),
    ],
    weiter: {'Akte: Der Kult des Mithras': 'akte:verborgene_religion_mithras'},
  ),
  MysterienWeg(
    id: 'isis',
    name: 'Isis',
    ort: 'Kenchreai, der Hafen von Korinth',
    kurz: 'Ein Mann erzählt von seiner Weihe und bricht genau an der '
        'spannendsten Stelle ab.',
    vorab:
        'Hier spricht einer, der dabei war, oder jedenfalls so tut. Apulejus '
        'schrieb im 2. Jahrhundert einen Roman. Im letzten Teil wird der Held '
        'Lucius in die Mysterien der Isis eingeweiht. Viele Forscher '
        'glauben, dass Apulejus den Kult aus eigener Erfahrung kannte. Es '
        'bleibt trotzdem ein Roman.',
    stationen: [
      MysterienStation(
        titel: 'Die Göttin im Mondlicht',
        gang:
            'Du wachst am Strand auf. Der Mond steht groß über dem Meer. Du '
            'bittest um Hilfe, und aus den Wellen steigt ein Gesicht.',
        belegt:
            'Im Roman spricht die Göttin: „Schau! Dein Gebet hat mich '
            'gerührt. Ich, Allmutter Natur, Beherrscherin der Elemente, '
            'erstgeborenes Kind der Zeit“.',
        offen:
            'Das ist Dichtung. Ob Eingeweihte wirklich solche Träume hatten, '
            'wissen wir nicht. Im Roman ruft die Göttin auch später im Traum.',
        fund: Fund('10243710bsb', 200, _eselTitel, herkunft: _bsb),
        bild: bildIsisStatue,
      ),
      MysterienStation(
        titel: 'Der Zug zum Meer',
        gang:
            'Am Morgen zieht ein bunter Zug zum Hafen. Priester tragen '
            'Lampen, einer trägt die Maske des Anubis. Überall klappern die '
            'Sistren. Ein bemaltes Schiff wird ohne Menschen aufs Meer '
            'geschickt.',
        belegt:
            'Apulejus beschreibt die Feier Schritt für Schritt. Mit ihr '
            'begann im Frühling die neue Schifffahrt.',
        offen: 'Dieser Teil war öffentlich. Geheim war er nie.',
        fund: Fund('10243710bsb', 209, _eselTitel, herkunft: _bsb),
        bild: bildIsisKenchreai,
      ),
      MysterienStation(
        titel: 'Warten auf den Ruf',
        gang:
            'Du bittest den Hohepriester um die Weihe. Er bremst dich. Nur '
            'die Göttin bestimmt den Tag. Bis dahin wohnst du beim Tempel und '
            'wartest.',
        belegt:
            'Der Priester sagt, in den Händen der Isis „lägen die Schlüssel '
            'zum Reiche der Schatten“. Die Weihe sei wie ein freiwilliger '
            'Tod.',
        offen:
            'Wie viel ein Anwärter zahlen musste, deutet Lucius nur an. '
            'Billig war es nicht.',
        fund: Fund('10243710bsb', 222, _eselTitel, herkunft: _bsb),
        bild: bildIsisTempel,
      ),
      MysterienStation(
        titel: 'Bad, Bücher und zehn Tage Fasten',
        gang:
            'Der Priester holt Bücher mit fremden Zeichen. Dann führt er dich '
            'zum Bad und besprengt dich mit Wasser. Zehn Tage lang isst du '
            'kein Fleisch und trinkst keinen Wein.',
        belegt:
            'So steht es im Roman. Im Tempel von Pompeji steht noch heute ein '
            'kleiner Bau für das heilige Wasser.',
        offen:
            'Dabei bekommt Lucius geheime Anweisungen, „die ich zu '
            'verschweigen habe“.',
        fund: Fund('10243710bsb', 225, _eselTitel, herkunft: _bsb),
        bild: bildIsisBad,
      ),
      MysterienStation(
        titel: 'An der Schwelle',
        gang:
            'Es ist Nacht. Alle anderen müssen gehen. Der Priester nimmt dich '
            'an der Hand und führt dich in den innersten Raum.',
        belegt:
            'Lucius sagt nur dies: „Ich ging bis zur Grenzscheide zwischen '
            'Leben und Tod. Ich betrat Proserpinens Schwelle, und nachdem '
            'ich durch alle Elemente gefahren, kehrte ich wiederum zurück. '
            'Zur Zeit der tiefsten Mitternacht sah ich die Sonne in ihrem '
            'hellsten Lichte leuchten“.',
        offen:
            'Gleich danach neckt er die Leser: „Siehe! Nun hast Du alles '
            'gehört: aber auch verstanden? Unmöglich!“ Was im Raum geschah, '
            'bleibt sein Geheimnis.',
        fund: Fund('10243710bsb', 227, _eselTitel, herkunft: _bsb),
        bild: bildIsisFresko,
      ),
      MysterienStation(
        titel: 'Der Vorhang geht auf',
        gang:
            'Es wird hell. Du trägst ein besticktes Gewand, eine Fackel in '
            'der Hand und einen Kranz aus Palmblättern wie Sonnenstrahlen. '
            'Ein Vorhang öffnet sich, und alle sehen dich an.',
        belegt:
            'Zwölfmal wechselte Lucius in der Nacht das Gewand. Am Morgen '
            'steht er auf einer hölzernen Bank vor der Menge, geschmückt '
            'wie das Bild der Sonne.',
        offen:
            'Die zwölf Gewänder deuten manche als zwölf Stunden der Nacht '
            'oder als Tierkreis. Apulejus erklärt es nicht.',
        fund: Fund('10243710bsb', 228, _eselTitel, herkunft: _bsb),
        bild: bildIsisWeihe,
      ),
    ],
    danach:
        'Dies ist der einzige lange Bericht aus der Sicht eines Eingeweihten, '
        'den wir aus der Antike haben. Und auch er schweigt an der '
        'entscheidenden Stelle. Danach feierte Lucius mit fröhlichen '
        'Gastmählern, und am dritten Tag war alles vorbei.',
    quellen: [
      AktenQuelle('Apulejus, Der goldene Esel, 1783, Scan',
          'https://archive.org/details/10243710bsb'),
      AktenQuelle(
          'Wikipedia: Apuleius', 'https://de.wikipedia.org/wiki/Apuleius'),
      AktenQuelle('Wikipedia: Isis- und Osiriskult',
          'https://de.wikipedia.org/wiki/Isis-_und_Osiriskult'),
    ],
  ),
];
