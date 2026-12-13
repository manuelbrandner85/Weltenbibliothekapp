// The twelve Raunächte: customs bound to calendar nights, thoughts and
// exercises bound to the month each night stands for.

import 'akten/akten_modell.dart';

/// Three ways to count that are in use today.
enum RaunachtZaehlung {
  heiligabend(
    24,
    'Ab Heiligabend',
    'Die erste Nacht ist die vom 24. auf den 25. Dezember, die letzte die vom '
        '4. auf den 5. Januar. So zählt zum Beispiel das Salzburgwiki.',
  ),
  weihnacht(
    25,
    'Ab der Weihnachtsnacht',
    'Die erste Nacht ist die vom 25. auf den 26. Dezember, die letzte die vom '
        '5. auf den 6. Januar, vor Dreikönig. Der Bayerische Rundfunk nennt '
        'diese Zählung die häufigste.',
  ),
  thomas(
    20,
    'Ab der Thomasnacht',
    'Die erste Nacht ist die vom 20. auf den 21. Dezember, vor dem alten '
        'Thomastag. In Tirol und an anderen Orten fängt die Zeit schon hier '
        'an. Zwölf Nächte reichen dann bis Neujahr.',
  );

  const RaunachtZaehlung(this.ersterAbend, this.titel, this.text);

  /// Day in December on whose evening the first night begins.
  final int ersterAbend;
  final String titel;
  final String text;
}

/// What people did, or still do, on one night of the calendar.
class Kalendernacht {
  const Kalendernacht({
    required this.monat,
    required this.tag,
    required this.name,
    required this.brauch,
    required this.quellen,
    this.gross = false,
    this.bild,
  });

  /// Date of the evening.
  final int monat;
  final int tag;
  final String name;
  final String brauch;
  final List<AktenQuelle> quellen;

  /// One of the four old smoke nights.
  final bool gross;
  final AktenBild? bild;

  String get id => '$monat-$tag';
}

/// What a night stands for when every night is counted as one month.
class Losmonat {
  const Losmonat(this.monat, this.gedanke, this.frage, this.uebung);
  final String monat;
  final String gedanke;
  final String frage;
  final String uebung;
}

const _uibk = AktenQuelle('Universität Innsbruck: Rauhnacht',
    'https://www.uibk.ac.at/de/geschichte-ekw/datenbanken/feste-und-braeuche/rauhnacht/');
const _aeiou = AktenQuelle('Austria-Forum: Rauhnächte',
    'https://austria-forum.org/af/AEIOU/Rauhn%C3%A4chte');
const _sn = AktenQuelle(
    'Salzburgwiki: Raunächte', 'https://www.sn.at/wiki/Raun%C3%A4chte');
const _br = AktenQuelle('Bayerischer Rundfunk: Perchten und Rauhnächte',
    'https://www.br.de/nachricht/perchten-rauhnaechte-brauchtum-104.html');
const _sz = AktenQuelle('Süddeutsche Zeitung: Raunächte im Erdinger Land',
    'https://www.sueddeutsche.de/muenchen/erding/raunaechte-legenden-erding-brauchtum-nachtgload-wilde-jagd-lux.7JnvhLX5N4Fi713FfKrZS2');
const _stz = AktenQuelle(
    'Stuttgarter Zeitung: Von Rauhnächten und Zwölfnächten',
    'https://www.stuttgarter-zeitung.de/panorama/von-rauhnaechten-und-zwoelfnaechten-79141659.html');
const _ibk = AktenQuelle('Innsbruck: Rauch und Rosenkranz',
    'https://www.innsbruck.info/blog/de/kunst-kultur/rauhnaechte-rauch-und-rosenkranz/');
const _sbg = AktenQuelle('SalzburgerLand: Rauhnächte',
    'https://www.salzburgerland.com/de/magazin/rauhnaechte-magische-zeit-voller-maerchen-und-mythen');
const _evang = AktenQuelle(
    'evangelisch.de: Kirchlich begleitet durch die Rauhnächte',
    'https://www.evangelisch.de/inhalte/250902/25-12-2025/von-geistern-und-wuenschen-kirchlich-begleitet-durch-die-rauhnaechte');
const _wiki =
    AktenQuelle('Wikipedia: Rauhnacht', 'https://de.wikipedia.org/wiki/Rauhnacht');
const _thomas = AktenQuelle(
    'Wikipedia: Thomastag', 'https://de.wikipedia.org/wiki/Thomastag');
const _perchta =
    AktenQuelle('Wikipedia: Perchta', 'https://de.wikipedia.org/wiki/Perchta');

const raunachtQuellen = [
  _uibk, _aeiou, _sn, _br, _stz, _sz, _ibk, _sbg, _evang, _wiki, //
];

const raunachtEinleitung =
    'Zwischen Weihnachten und Dreikönig liegen zwölf Nächte, in denen das alte '
    'Jahr schon vorbei und das neue noch nicht richtig da ist. Früher ruhte '
    'in dieser Zeit die schwere Arbeit. Man räucherte Haus und Stall, horchte '
    'auf Zeichen und erzählte sich von Frau Percht und der Wilden Jagd.';

class RaunachtAbschnitt {
  const RaunachtAbschnitt(this.titel, this.text, this.quellen);
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;
}

const raunachtGeschichte = [
  RaunachtAbschnitt(
    'Woher der Name kommt',
    'Darüber sind sich die Fachleute nicht einig. Die einen denken an Rauch, '
        'weil in diesen Nächten geräuchert wurde. Die anderen denken an das alte '
        'Wort „ruh“ für haarig und pelzig, nach den Fellen der Maskenläufer. '
        'Deshalb schreibt man mal Raunacht, mal Rauhnacht und mal Rauchnacht.',
    [_uibk, _aeiou, _wiki],
  ),
  RaunachtAbschnitt(
    'Wie alt das Räuchern ist',
    'Johannes Boemus beschrieb es 1520, Sebastian Franck 1534. Franck schrieb, '
        'zwischen Weihnachten und Dreikönig räuchere jedes Haus täglich mit '
        'Weihrauch gegen Teufel, Gespenster und Zauberei. Viele Bücher nennen die '
        'Bräuche keltisch oder germanisch. Dafür gibt es keine schriftlichen '
        'Zeugnisse aus so früher Zeit.',
    [_wiki, _uibk],
  ),
  RaunachtAbschnitt(
    'Warum es zwölf Nächte sind',
    'Die Kirche legte die zwölf Tage zwischen Weihnachten und Dreikönig im '
        'Jahr 567 auf der Synode von Tours als festliche Zeit fest. Eine andere '
        'Erklärung rechnet mit dem Mond: Zwölf Mondmonate haben 354 Tage, dem '
        'Sonnenjahr fehlen also elf Tage und zwölf Nächte.',
    [_stz, _br],
  ),
  RaunachtAbschnitt(
    'Warum der Anfang verschieden ist',
    'Es gab nie eine Regel für alle. In vielen Gegenden zählten nur vier '
        'Nächte: die Thomasnacht, die Christnacht, die Silvesternacht und die '
        'Nacht vor Dreikönig. Ein Salzburger Spruch sagt: „Raunächt sand vier, '
        'zwoa foast und zwoa dürr.“ Zwei waren also fett, zwei mager. '
        'Anderswo waren es drei oder zwölf. Mancherorts fing die Zeit mit dem '
        'Thomastag am 21. Dezember an, anderswo erst an Weihnachten. Such dir '
        'die Zählung aus, die zu dir oder deiner Gegend passt.',
    [_aeiou, _sn, _br, _stz],
  ),
  RaunachtAbschnitt(
    'Was alt und was neu ist',
    'Das Räuchern, das Horchen auf Zeichen und die Umzüge sind seit '
        'Jahrhunderten beschrieben. Auch dass jede Nacht für einen Monat steht, '
        'ist aus dem Wetterbeobachten bekannt. Feste Themen für jede Nacht, '
        'Tagebücher und das Ritual der dreizehn Wünsche stammen aus heutigen '
        'Büchern und Kursen. Die Gedanken und Übungen hier sind ebenfalls neu '
        'und von uns geschrieben.',
    [_stz, _evang, _sn],
  ),
];

const raunachtRaeuchern =
    'So wurde geräuchert: Man nahm Glut aus dem Ofen in eine Pfanne, streute '
    'Weihrauch oder eigene Kräuter darauf und ging betend durch Haus und Stall. '
    'Im Erdinger Land mischten die Leute geweihte Palmkätzchen, Kräuter von '
    'Mariä Himmelfahrt und Fichtenharz, weil Weihrauch teuer war.\n\n'
    'Wenn du es selbst machen willst: Nimm eine feuerfeste Schale mit Sand, '
    'lass die Glut nie allein, halte Kinder und Tiere fern und öffne danach die '
    'Fenster. Rauch reizt die Atemwege. Wenn jemand im Haus Asthma oder eine '
    'andere Lungenkrankheit hat, lass es bitte sein oder frag vorher ärztlich '
    'nach. Ein Zweig in warmem Wasser duftet auch.';

const raunachtRaeuchernQuellen = [_uibk, _sz, _ibk];

const kalendernaechte = [
  Kalendernacht(
    monat: 12,
    tag: 20,
    name: 'Die Thomasnacht',
    bild: _bThomas,
    gross: true,
    brauch:
        'Der 21. Dezember war lange der Tag des Apostels Thomas. In der Nacht '
        'davor wollten die Menschen in die Zukunft schauen. In Kärnten nannten '
        'junge Bauern eine Zahl und zählten am Zaun die Stecken ab. Wie der '
        'Stecken aussah, so sollte die künftige Liebste sein. In Thüringen und '
        'Böhmen hieß sie Durchspinn-Nacht. In der Lüneburger Heide zogen Kinder '
        'singend von Haus zu Haus, das nannte man Thomsen.',
    quellen: [_thomas, _aeiou],
  ),
  Kalendernacht(
    monat: 12,
    tag: 21,
    name: 'Die Nacht des Horchens',
    bild: _bOfen,
    brauch:
        'Der Thomastag galt in Tirol als Lostag. „Losen“ heißt horchen. Man '
        'lauschte auf das Feuer im Ofen: Singendes Feuer sollte Glück bringen, '
        'zischendes Krankheit. Um diese Nacht herum liegt auch die '
        'Wintersonnenwende, die längste Nacht des Jahres.',
    quellen: [_ibk],
  ),
  Kalendernacht(
    monat: 12,
    tag: 22,
    name: 'Die Nacht des geworfenen Schuhs',
    bild: _bSchuh,
    brauch:
        'Ein Brauch, der zu mehreren Nächten erzählt wird: Knechte und Mägde '
        'warfen einen Schuh hinter sich zur Tür. Zeigte die Spitze hinaus, '
        'wechselten sie im neuen Jahr den Hof. Unverheiratete Mädchen lasen '
        'daraus, ob eine Hochzeit kommt.',
    quellen: [_ibk, _uibk],
  ),
  Kalendernacht(
    monat: 12,
    tag: 23,
    name: 'Die Nacht vor dem Heiligen Abend',
    bild: _bSpinnrad,
    brauch:
        'Bis Weihnachten sollte alles Drehen und Rühren getan sein. Das Spinnrad '
        'wurde weggeräumt und die Plätzchen waren gebacken. Im Erdinger Land '
        'hieß es, kreisende Bewegungen lockten die Geister an. Dass man '
        'zwischen den Jahren möglichst nicht arbeitet, hat sich bis heute '
        'gehalten.',
    quellen: [_sz, _uibk],
  ),
  Kalendernacht(
    monat: 12,
    tag: 24,
    name: 'Die Christnacht',
    bild: _bGeburt,
    gross: true,
    brauch:
        'Am Heiligen Abend gingen viele Familien mit der Räucherpfanne und '
        'Weihwasser durch Haus und Stall, und alle mussten dabei sein. In dieser '
        'Nacht, so wurde erzählt, können die Tiere sprechen. Wer sie belauscht, '
        'hört aber nichts Gutes. Im Erdinger Land erzählte man von einem Knecht, '
        'dem die Pferde den eigenen Tod voraussagten.',
    quellen: [_uibk, _br, _sz],
  ),
  Kalendernacht(
    monat: 12,
    tag: 25,
    name: 'Die Nacht zum Stephanstag',
    bild: _bLeine,
    brauch:
        'In vielen Gegenden gilt sie als die erste der zwölf Nächte. Nun durfte '
        'keine Wäsche mehr auf der Leine hängen. Die Wilde Jagd könnte sich darin '
        'verfangen, und ein Hemd auf der Leine werde zum Totenhemd, sagten die '
        'Leute. Noch heute waschen manche zwischen Weihnachten und Neujahr nicht, '
        'oft ohne zu wissen, warum.',
    quellen: [_br, _sz, _wiki],
  ),
  Kalendernacht(
    monat: 12,
    tag: 26,
    name: 'Die Nacht zum Johannistag',
    bild: _bWein,
    brauch:
        'Am 26. Dezember wurde früher Hafer gesegnet, und in Oberhaching bei '
        'München führt seit 1978 ein Ritt mit Pferden um die Stephanskirche. Am '
        '27. Dezember folgt der Tag des Apostels Johannes. In der Messe segnet '
        'der Priester Wein, den die Leute mit nach Hause nehmen. Die Legende '
        'sagt, Johannes habe einen Becher mit Gift gesegnet und unbeschadet '
        'ausgetrunken.',
    quellen: [
      AktenQuelle('Wikipedia: Zweiter Weihnachtsfeiertag und Stephanstag',
          'https://de.wikipedia.org/wiki/Stephanstag'),
      AktenQuelle('Ökumenisches Heiligenlexikon: Johannes',
          'https://www.heiligenlexikon.de/BiographienJ/Johannes.htm'),
    ],
  ),
  Kalendernacht(
    monat: 12,
    tag: 27,
    name: 'Die Nacht der Kinder',
    bild: _bRuten,
    brauch:
        'Am 28. Dezember denkt die Kirche an die Kinder von Bethlehem. In der '
        'Steiermark heißt es, Frau Percht ziehe in der Nacht davor mit den '
        'Seelen verstorbener Kinder durch die Häuser. Am Morgen kommen dann '
        'lebendige Kinder: Sie ziehen mit Ruten von Haus zu Haus und wünschen '
        'mit einem Spruch Gesundheit. In Kärnten heißt das Schappen.',
    quellen: [
      _wiki,
      AktenQuelle(
          'Wikipedia: Schappen', 'https://de.wikipedia.org/wiki/Schappen'),
    ],
  ),
  Kalendernacht(
    monat: 12,
    tag: 28,
    name: 'Die Nacht der Wilden Jagd',
    bild: _bJagd,
    brauch:
        'In allen zwölf Nächten soll ein Geisterheer durch die Luft ziehen. Im '
        'Erdinger Land heißt es Nachtgload. Wer ihm begegnet, soll sich auf den '
        'Boden legen und es vorüberziehen lassen. Die ganze Sage findest du in '
        'der Welt Vorhang.',
    quellen: [_sz, _wiki],
  ),
  Kalendernacht(
    monat: 12,
    tag: 29,
    name: 'Die Nacht der Frau Percht',
    bild: _bMilch,
    brauch:
        'Frau Percht schaut nach, ob Haus und Arbeit in Ordnung sind. Den '
        'Fleißigen schenkt sie volle Spulen und goldene Fäden, die Faulen '
        'bestraft sie hart. In Tirol stellte man ihr Milch und Brot vor die Tür.',
    quellen: [_perchta, _uibk],
  ),
  Kalendernacht(
    monat: 12,
    tag: 30,
    name: 'Die Nacht der Zeichen',
    bild: _bZwiebel,
    brauch:
        'Wer das Wetter des neuen Jahres wissen wollte, merkte sich das Wetter '
        'jeder Raunacht: eine Nacht für jeden Monat. In Schwaben gibt es dazu den '
        'Zwiebelkalender. Man legt zwölf Zwiebelschalen aus und streut Salz '
        'hinein. Wo am Morgen viel Wasser steht, soll der Monat nass werden. Das '
        'ist ein schönes Spiel, aber keine Wettervorhersage.',
    quellen: [_stz, _sn],
  ),
  Kalendernacht(
    monat: 12,
    tag: 31,
    name: 'Die Silvesternacht',
    bild: _bBlei,
    gross: true,
    brauch:
        'Auch an Silvester wurde geräuchert. Lärm sollte die Geister fernhalten, '
        'in den Alpen wird bis heute geböllert. In Schleswig-Holstein ziehen '
        'Kinder verkleidet mit dem Rummelpott von Tür zu Tür. Beim Bleigießen '
        'las man aus dem erstarrten Metall die Zukunft. Blei ist giftig, nimm '
        'lieber Wachs.',
    quellen: [
      _sbg,
      _wiki,
      AktenQuelle('Wikipedia: Bleigießen',
          'https://de.wikipedia.org/wiki/Bleigie%C3%9Fen'),
    ],
  ),
  Kalendernacht(
    monat: 1,
    tag: 1,
    name: 'Die erste Nacht im neuen Jahr',
    bild: _bInnozenz,
    brauch:
        'Dass das Jahr am 1. Januar beginnt, war nicht immer so. Vielerorts '
        'fing es an Weihnachten an. Papst Innozenz XII. legte den 1. Januar im '
        'Jahr 1691 endgültig fest. Die zwölf Nächte liegen deshalb heute halb '
        'im alten und halb im neuen Jahr.',
    quellen: [_stz, _sn],
  ),
  Kalendernacht(
    monat: 1,
    tag: 2,
    name: 'Die Nacht der Perchten',
    bild: _bSchoen,
    brauch:
        'Um diese Zeit laufen im Alpenraum die Perchten. Die Schiachperchten '
        'tragen Felle, Hörner und schwere Glocken. Die Schönperchten tragen '
        'hohen, glänzenden Kopfschmuck. Solche Läufe sind zum ersten Mal im Jahr '
        '1582 schriftlich erwähnt. Die Sagen von Frau Percht sind älter.',
    quellen: [_br, _perchta],
  ),
  Kalendernacht(
    monat: 1,
    tag: 3,
    name: 'Die Nacht der Bäume',
    bild: _bBaeume,
    brauch:
        'In Wängle in Tirol trug man die Räucherglut auch hinaus und stellte sie '
        'unter einen Obstbaum. In Hafling in Südtirol rieben sich die Leute dabei '
        'die Hände mit Schnee ein. Auch die Tiere im Stall bekamen in dieser Zeit '
        'etwas Gutes, die Maulgaben.',
    quellen: [_uibk, _aeiou],
  ),
  Kalendernacht(
    monat: 1,
    tag: 4,
    name: 'Die Nacht der Sternsinger',
    bild: _bStern,
    brauch:
        'In diesen Tagen ziehen Kinder als Könige verkleidet von Haus zu Haus, '
        'singen, sammeln für Kinder in Not und schreiben mit geweihter Kreide '
        'C+M+B und die Jahreszahl an die Tür. Heute liest man das als '
        '„Christus mansionem benedicat“, Christus segne dieses Haus. Ältere '
        'Bücher deuten die Buchstaben als Caspar, Melchior und Balthasar.',
    quellen: [
      AktenQuelle('Wikipedia: Sternsinger',
          'https://de.wikipedia.org/wiki/Sternsinger'),
    ],
  ),
  Kalendernacht(
    monat: 1,
    tag: 5,
    name: 'Die Nacht vor Dreikönig',
    bild: _bGloeckler,
    gross: true,
    brauch:
        'Die letzte Nacht wurde noch einmal groß begangen: mit Räuchern, gutem '
        'Essen und Umzügen. In Bayern gehen Kinder Raunudeln betteln und bekommen '
        'Krapfen. In Südtirol heißt sie Kinignåcht, Königsnacht. Im '
        'Salzkammergut laufen die Glöckler in Weiß mit großen leuchtenden '
        'Kappen. Sie sollen die Wilde Jagd endgültig vertreiben.',
    quellen: [
      _wiki,
      _uibk,
      AktenQuelle('Wikipedia: Glöcklerlauf',
          'https://de.wikipedia.org/wiki/Gl%C3%B6cklerlauf'),
    ],
  ),
];

const losmonate = [
  Losmonat(
    'Januar',
    'Du musst heute noch nichts beginnen. Es reicht, wenn du ankommst.',
    'Worauf möchtest du im neuen Jahr bauen?',
    'Stell eine Kerze auf den Tisch und schalte das andere Licht aus. Schau '
        'fünf Minuten in die Flamme und nenne dir drei Dinge, die in deinem '
        'Leben sicher stehen. Lösch die Kerze, bevor du gehst.',
  ),
  Losmonat(
    'Februar',
    'Was leise ist, ist oft wichtiger als das, was laut ist.',
    'Was sagt dein Gefühl schon länger, und du hörst nicht hin?',
    'Setz dich ans offene Fenster und horche zwei Minuten. Zähl die Geräusche, '
        'die du hörst, erst die nahen und dann die fernen. Schreib auf, was dir '
        'dabei eingefallen ist.',
  ),
  Losmonat(
    'März',
    'Ein Herz geht nicht mit Druck auf, sondern mit Zeit.',
    'Wem würdest du gern wieder näherkommen?',
    'Denk an einen Menschen, dem du etwas Gutes wünschst. Schreib ihm eine '
        'kurze Nachricht. Ein einziger ehrlicher Satz genügt.',
  ),
  Losmonat(
    'April',
    'Du darfst ablegen, was dir nicht mehr passt.',
    'Welche Gewohnheit hat dir dieses Jahr mehr genommen als gegeben?',
    'Räum eine Schublade leer. Behalte nur, was du brauchst oder liebst. Gib '
        'eine Sache weiter, die jemand anderem noch nützt.',
  ),
  Losmonat(
    'Mai',
    'Freundschaft wächst in den kleinen Dingen.',
    'Auf wen konntest du dich in diesem Jahr verlassen?',
    'Schreib die Namen von drei Menschen auf, denen du dankbar bist, und neben '
        'jeden Namen, wofür. Sag es morgen einem von ihnen.',
  ),
  Losmonat(
    'Juni',
    'Verzeihen heißt nicht, dass alles richtig war. Es heißt, dass du es nicht '
        'länger trägst.',
    'Welchen alten Ärger könntest du in diesem Jahr lassen?',
    'Schreib den Ärger auf einen Zettel und zerreiß ihn in kleine Stücke. '
        'Atme dabei langsam aus. Wenn es noch zu früh ist, heb den Zettel auf. '
        'Auch das ist in Ordnung.',
  ),
  Losmonat(
    'Juli',
    'Zwischen zwei Schritten liegt immer ein Augenblick Ruhe.',
    'Wann hast du dich zuletzt richtig leicht gefühlt?',
    'Geh zehn Minuten hinaus, ohne Ziel und ohne Handy. Schau dreimal bewusst '
        'nach oben in den Himmel.',
  ),
  Losmonat(
    'August',
    'Du darfst dir etwas wünschen, auch wenn du noch nicht weißt, wie es geht.',
    'Was soll in diesem Jahr neu in dein Leben kommen?',
    'Schreib einen Wunsch in einem Satz auf, so als wäre er schon wahr. '
        'Schreib darunter den kleinsten ersten Schritt, den du morgen gehen '
        'kannst.',
  ),
  Losmonat(
    'September',
    'Was du mit Geduld pflegst, trägt irgendwann.',
    'Was hast du in diesem Jahr geschafft, das niemand gesehen hat?',
    'Schreib fünf Dinge auf, die dir gelungen sind. Kleine zählen genauso. Lies '
        'sie dir einmal laut vor.',
  ),
  Losmonat(
    'Oktober',
    'Ein anderer Blick ändert oft mehr als eine neue Antwort.',
    'Welche Frage trägst du schon lange mit dir herum?',
    'Schreib die Frage auf und leg sie neben dein Bett. Notiere morgen früh das '
        'Erste, was dir einfällt, ohne es zu bewerten.',
  ),
  Losmonat(
    'November',
    'Wer geht, hinterlässt etwas, das bleibt.',
    'An wen möchtest du heute denken?',
    'Zünde eine Kerze für einen Menschen an, der nicht mehr da ist. Erzähl '
        'jemandem eine Geschichte über ihn, oder schreib sie auf. Wenn die '
        'Trauer zu schwer wird, ruf die Telefonseelsorge an, kostenlos und rund um '
        'die Uhr: in Deutschland 0800 1110111, in Österreich 142, in der '
        'Schweiz 143.',
  ),
  Losmonat(
    'Dezember',
    'Auch ein Ende darf schön sein.',
    'Was nimmst du aus diesen Nächten mit?',
    'Lies deine Einträge noch einmal durch. Such dir ein Wort aus, das dich '
        'durch das Jahr begleiten soll, und schreib es dorthin, wo du es oft '
        'siehst.',
  ),
];

const _bSpinnrad = AktenBild(
  datei: 'raunaechte/spinnrad.webp',
  breite: 1216,
  hoehe: 876,
  text: 'Spinnrad in einer Stube der Marksburg in Braubach.',
  herkunft: 'Dguendel, CC BY 3.0, Wikimedia Commons',
  url: 
      'https://commons.wikimedia.org/wiki/File:Braubach,_Marksburg,_Zimmer_mit_Spinnrad.jpg',
);

const _bSchuh = AktenBild(
  datei: 'raunaechte/ki_schuh.webp',
  breite: 1216,
  hoehe: 832,
  text: 'Ein alter Schuh vor der Stubentür. Seine Spitze sollte zeigen, ob '
      'jemand den Hof verlässt.',
  herkunft: 'Nachgestellt mit KI, kein freies Original',
  url: '',
);

const _bLeine = AktenBild(
  datei: 'raunaechte/ki_waescheleine.webp',
  breite: 1216,
  hoehe: 832,
  text: 'Eine leere Wäscheleine im Winter. In den Raunächten sollte nichts '
      'darauf hängen.',
  herkunft: 'Nachgestellt mit KI, kein freies Original',
  url: '',
);

const _bWein = AktenBild(
  datei: 'raunaechte/ki_johanniswein.webp',
  breite: 1216,
  hoehe: 832,
  text: 'Ein Becher Wein, wie er am Johannistag gesegnet wird.',
  herkunft: 'Nachgestellt mit KI, kein freies Original',
  url: '',
);

const _bRuten = AktenBild(
  datei: 'raunaechte/ki_ruten.webp',
  breite: 1216,
  hoehe: 832,
  text: 'Zweige mit einem Band. Damit ziehen Kinder am 28. Dezember durch '
      'die Häuser.',
  herkunft: 'Nachgestellt mit KI, kein freies Original',
  url: '',
);

const _bMilch = AktenBild(
  datei: 'raunaechte/ki_perchtmilch.webp',
  breite: 1216,
  hoehe: 832,
  text: 'Milch und Brot vor der Tür, wie man es in Tirol für Frau Percht '
      'hinstellte.',
  herkunft: 'Nachgestellt mit KI, kein freies Original',
  url: '',
);

const _bZwiebel = AktenBild(
  datei: 'raunaechte/ki_zwiebelkalender.webp',
  breite: 1216,
  hoehe: 832,
  text: 'Zwiebelschalen mit Salz. Für jeden Monat legt man eine aus.',
  herkunft: 'Nachgestellt mit KI, kein freies Original',
  url: '',
);

const raunachtRaeuchernBild = AktenBild(
  datei: 'raunaechte/ki_raeuchern.webp',
  breite: 1216,
  hoehe: 832,
  text: 'Glut mit Weihrauch in einer alten Pfanne.',
  herkunft: 'Nachgestellt mit KI, kein freies Original',
  url: '',
);

const _bSchoen = AktenBild(
  datei: 'raunaechte/schoenperchten.webp',
  breite: 1216,
  hoehe: 919,
  text: 'Schönperchten mit hohen Tafeln beim Pongauer Perchtenlauf 2017.',
  herkunft: 'Holger Uwe Schmitt, CC BY-SA 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Sch%C3%B6nperchten_beim_Pongauer_Perchtenlauf_2017._05.jpg',
);

const _bStern = AktenBild(
  datei: 'raunaechte/sternsinger.webp',
  breite: 960,
  hoehe: 360,
  text: 'Der Segen der Sternsinger für das Jahr 2023 an einer Tür in '
      'Tauberbischofsheim.',
  herkunft: 'Triplec85, CC BY-SA 4.0, Ausschnitt, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Sternsinger_Aufkleber_in_Tauberbischofsheim_Heilige_drei_K%C3%B6nige_2023.jpg',
);

const _bJagd = AktenBild(
  datei: 'raunaechte/wildejagd.webp',
  breite: 1216,
  hoehe: 759,
  text: 'Die Wilde Jagd, gemalt von Franz von Stuck, 1889.',
  herkunft: 'Franz von Stuck, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Franz_von_Stuck_-_Die_Wilde_Jagd_-_G_1405_-_Lenbachhaus.jpg',
);

const _bGloeckler = AktenBild(
  datei: 'raunaechte/gloeckler.webp',
  breite: 1216,
  hoehe: 810,
  text: 'Leuchtende Kappe eines Glöcklers in Ebensee am 5. Januar 2015.',
  herkunft: 'Oe5sbp, CC BY-SA 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:2015_01_Ebensee.jpeg',
);

const _bThomas = AktenBild(
  datei: 'raunaechte/thomas.webp',
  breite: 1216,
  hoehe: 900,
  text: 'Der Apostel Thomas legt den Finger in die Wunde. Gemälde von '
      'Caravaggio, um 1601.',
  herkunft: 'Caravaggio, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:The_Incredulity_of_Saint_Thomas-Caravaggio_(1601-2).jpg',
);

const _bOfen = AktenBild(
  datei: 'raunaechte/ofenfeuer.webp',
  breite: 1216,
  hoehe: 912,
  text: 'Feuer in einem Kachelofen. Aus seinem Geräusch las man, was kommt.',
  herkunft: 'Magnus Gertkemper, CC BY-SA 3.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Feuer_im_Kachelofen.jpg',
);

const _bGeburt = AktenBild(
  datei: 'raunaechte/geburt.webp',
  breite: 898,
  hoehe: 1216,
  text: 'Die Geburt Christi bei Nacht, gemalt um 1490.',
  herkunft: 'Kopie nach Hugo van der Goes, gemeinfrei, Wikimedia '
      'Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Geertgen_tot_Sint_Jans,_The_Nativity_at_Night,_c_1490.jpg',
);

const _bBlei = AktenBild(
  datei: 'raunaechte/bleigiessen.webp',
  breite: 1055,
  hoehe: 1216,
  text: 'Metall schmilzt auf einem Löffel über der Kerze, danach kommt es ins '
      'kalte Wasser.',
  herkunft: 'Micha L. Rieser, frei mit Namensnennung, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Bleigiessen-Vorgang.jpg',
);

const _bInnozenz = AktenBild(
  datei: 'raunaechte/innozenz.webp',
  breite: 694,
  hoehe: 800,
  text: 'Papst Innozenz XII., gemalt von Antonio Zanchi.',
  herkunft: 'Antonio Zanchi, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Antonio_Zanchi_%E2%80%93_Papa_Innocenzo_XII.jpg',
);

const _bBaeume = AktenBild(
  datei: 'raunaechte/obstbaeume.webp',
  breite: 1216,
  hoehe: 912,
  text: 'Apfelbäume im Schnee.',
  herkunft: 'Steve Groom, CC BY-SA 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Apple_trees_in_winter.jpg',
);
