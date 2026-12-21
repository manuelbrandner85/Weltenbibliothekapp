// "Geheime Versuche mit dem Geist": the Soviet side, MKUltra and the
// laboratories. Quotes are taken word for word from the released pages.

import '../akten/akten_modell.dart';
import '../verborgene_lehren/modell.dart';
import 'geistversuche_bilder.dart';
import 'geistversuche_modell.dart';
import 'heilmethoden_modell.dart';

const _cia = 'CIA, freigegebene Akte, Kopie im Internet Archive';
const _dia = 'US-Militärgeheimdienst DIA, freigegebener Bericht, Kopie im '
    'Internet Archive';
const _sowjet = 'SovietCzechoslovakianParapsycho_201609';
const _sowjetTitel =
    'Soviet and Czechoslovakian Parapsychology Research, DIA, 1975';
const _kress = 'cia-readingroom-document-cia-rdp96-00791r000200030040-0';
const _mk136 = 'cia-readingroom-document-00017395';
const _jahn = 'CIA-RDP96-00787R000500380001-7';
const _utrecht = 'cia-readingroom-document-cia-rdp96-00792r000700960003-3';
const _palmer = 'cia-readingroom-document-cia-rdp96-00789r003800360001-1';
const _palmerTitel =
    'John Palmer, Bericht über den Stand der Parapsychologie, 1985';
const _armee = 'Gutachten für die US-Armee, Kopie im Internet Archive';
const _arch = 'https://archive.org/details/';

const gvWassiljew = GeistVersuch(
  id: 'wassiljew',
  titel: 'Leonid Wassiljew: Telepathie unter Stalin',
  wer: 'Leonid Wassiljew, Professor in Leningrad, 1891 bis 1966',
  wann: '1921 bis 1963',
  jahr: 1921,
  kurz: 'Ein angesehener Forscher ließ Menschen aus der Ferne einschlafen. '
      'Lange durfte er nicht darüber reden.',
  bild: gvBildWassiljew,
  erzaehlung: [
    'Wassiljew war Professor für Physiologie in Leningrad und Schüler des '
        'berühmten Hirnforschers Wladimir Bechterew. Im Jahr 1921 gab es in '
        'der jungen Sowjetunion sogar ein Komitee für solche Fragen.',
    'Er suchte nach einem Radio im Kopf: Können Gedanken wie Funkwellen von '
        'Mensch zu Mensch gehen? Am Ende hielt er die Übertragung für '
        'möglich, die Funkwellen aber für widerlegt.',
    'Nach 1937 waren weitere Versuche verboten, schreibt der amerikanische '
        'Militärgeheimdienst. Gedankenübertragung galt als Aberglaube. Erst '
        'um 1960 durfte Wassiljew veröffentlichen. 1963 erschien sein Buch '
        'auf Englisch, und im Westen wurden viele neugierig.',
  ],
  stationen: [
    GvStation(1921, '1921',
        'In der Sowjetunion entsteht ein Komitee für übersinnliche Fragen.'),
    GvStation(1937, 'Nach 1937', 'Die Versuche werden verboten.'),
    GvStation(1963, '1963', 'Wassiljews Buch erscheint auf Englisch.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Was der US-Geheimdienst darüber wusste',
      text: 'Der Bericht von 1975 erzählt die Geschichte dieser Forschung: '
          'das Komitee von 1921, das Verbot und die Rückkehr. Er beschreibt '
          'auch einen grausamen Versuch mit einer Kaninchenmutter und ihren '
          'Jungen auf einem U-Boot. Belegt ist er nur durch die Erzählung '
          'eines Forschers.',
      url: '$_arch$_sowjet',
      fund: Fund(_sowjet, 9, _sowjetTitel, herkunft: _dia),
      bild: AktenBild(
        datei: 'energie/geistversuche/sowjet_titel.webp',
        breite: 1080,
        hoehe: 1400,
        text: 'Titelseite des Berichts über die Forschung in der Sowjetunion '
            'und der Tschechoslowakei.',
        herkunft: 'Defense Intelligence Agency, 1975, freigegeben',
        url: '$_arch$_sowjet',
      ),
    ),
    HeilDokument(
      titel: 'Der ehrlichste Satz aus seinem Labor',
      text: 'So äußerten sich seine Mitarbeiter, als die Hauptversuche vorbei '
          'waren.',
      zitat: 'We have not established whether telepathy exists. We want to '
          'find out. Then we can say yes or no.',
      deutsch: 'Wir haben nicht festgestellt, ob es Telepathie gibt. Wir '
          'wollen es herausfinden. Dann können wir Ja oder Nein sagen.',
      url: 'https://en.wikipedia.org/wiki/Leonid_Vasiliev',
    ),
  ],
  andere: 'Wassiljew riskierte viel und wurde trotzdem Professor mit Orden. Er '
      'verwarf sogar seine eigene Idee vom Gehirnfunk, als die Zahlen nicht '
      'passten. So arbeitet jemand, der die Wahrheit sucht.',
  offiziell: 'Fachleute bemängelten, dass seine Berichte wichtige Einzelheiten '
      'auslassen. Selbst wohlwollende Leser nannten die Versuche nur '
      'anregend und wünschten sich eine Wiederholung. Eine überzeugende '
      'fanden wir nicht.',
  offen: [
    'Was steht in den sowjetischen Akten, die nie veröffentlicht wurden?',
    'Gab es den Versuch mit dem U-Boot wirklich?',
  ],
  uebungen: [GvUebung.gedanken],
  heisst: 'Vielleicht hast du auch schon an jemanden gedacht, und dann rief er '
      'an. Du bist mit dieser Frage in guter Gesellschaft.',
  tun: 'Denk heute eine Minute lang herzlich an einen Menschen. Ruf ihn danach '
      'einfach an, das wirkt auf jeden Fall.',
  quellen: [
    AktenQuelle('Der Bericht der DIA von 1975', '$_arch$_sowjet'),
    AktenQuelle('Wikipedia, Leonid Vasiliev (englisch)',
        'https://en.wikipedia.org/wiki/Leonid_Vasiliev'),
  ],
);

const gvKirlian = GeistVersuch(
  id: 'kirlian',
  titel: 'Kirlian: leuchtende Hände auf Film',
  wer: 'Semjon und Valentina Kirlian, Krasnodar',
  wann: 'Ab 1939',
  jahr: 1939,
  kurz: 'Ein Ehepaar fotografierte ein Leuchten um Finger und Blätter. War es '
      'die Aura?',
  bild: gvBildKirlian,
  erzaehlung: [
    '1939 sah der Elektrotechniker Semjon Kirlian in einem Krankenhaus, wie es '
        'zwischen der Haut eines Patienten und einem Gerät leuchtete. Mit '
        'seiner Frau Valentina baute er daraus eine Kamera ohne Linse.',
    'Der Gegenstand liegt auf einem Film, darunter fließt Hochspannung. Um '
        'Finger, Blätter und Münzen entsteht ein Strahlenkranz. Die beiden '
        'waren überzeugt, darin die Lebenskraft zu sehen.',
    'Im Westen wurde das 1970 durch ein Buch über die Forschung hinter dem '
        'Eisernen Vorhang bekannt. Besonders berührte viele das Bild eines '
        'abgerissenen Blattes, dessen fehlendes Stück noch schwach leuchtet.',
  ],
  stationen: [
    GvStation(1939, '1939', 'Semjon Kirlian entdeckt das Leuchten.'),
    GvStation(1958, '1958', 'Die Kirlians berichten zum ersten Mal davon.'),
    GvStation(1970, '1970', 'Ein Buch macht die Bilder im Westen bekannt.'),
    GvStation(1976, '1976',
        'Messungen führen die Unterschiede vor allem auf Feuchtigkeit zurück.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Kirlian in den Akten der CIA',
      text: 'Auch die CIA legte sich Unterlagen dazu ab. Die Kopie ist schwer '
          'zu lesen, aber frei zugänglich.',
      url: '${_arch}cia-readingroom-document-cia-rdp79-00999a000200010086-1',
    ),
  ],
  andere:
      'Das Leuchten ändert sich, wenn ein Mensch müde, krank oder aufgewühlt '
      'ist, sagen Heiler, die damit arbeiten. Das Blatt mit dem fehlenden '
      'Stück zeigt für sie, dass der Energiekörper zuerst da ist.',
  offiziell:
      'Das Leuchten ist echt, es kommt aber vom Strom in der Luft. Auch eine '
      'Münze leuchtet. Wie stark, hängt vor allem von Schweiß, Druck und '
      'Spannung ab. Wischt man die Unterlage sauber, verschwindet auch das '
      'fehlende Blattstück.',
  offen: [
    'Zeigt die wechselnde Feuchtigkeit der Haut nicht doch etwas über den '
        'Menschen? Auch das wäre spannend.',
    'Warum sehen manche Menschen Farben um andere, ganz ohne Kamera?',
  ],
  uebungen: [GvUebung.gateway],
  heisst: 'Das Bild ist keine Fotografie deiner Seele. Aber es erinnert daran, '
      'dass dein Körper lebt, warm ist und auf alles antwortet.',
  tun: 'Reib deine Hände zwanzig Sekunden lang, halte sie eine Handbreit '
      'auseinander und spüre nach, was du dazwischen fühlst.',
  wege: [HeilWeg('Welche Farbe hat deine Aura?', 'seite:aura')],
  quellen: [
    AktenQuelle('Wikipedia, Kirlian photography (englisch)',
        'https://en.wikipedia.org/wiki/Kirlian_photography'),
    AktenQuelle('Akte der CIA',
        '${_arch}cia-readingroom-document-cia-rdp79-00999a000200010086-1'),
  ],
);

const gvMkultra = GeistVersuch(
  id: 'mkultra',
  titel: 'MKUltra und der sechste Sinn',
  wer: 'Technische Abteilung der CIA',
  wann: '1953 bis 1964',
  jahr: 1953,
  kurz: 'Das berüchtigte Programm zur Kontrolle des Geistes bezahlte auch '
      'Forschung zur außersinnlichen Wahrnehmung.',
  bild: AktenBild(
    datei: 'energie/geistversuche/mkultra_136.webp',
    breite: 1109,
    hoehe: 1400,
    text: 'Vermerk vom 23. August 1961: Teilprojekt 136 soll außersinnliche '
        'Wahrnehmung untersuchen.',
    herkunft: 'CIA, 1961, freigegebene Akte mit Schwärzungen',
    url: '$_arch$_mk136',
  ),
  erzaehlung: [
    'Bei MKUltra gab die CIA Menschen Drogen, oft ohne dass sie es wussten. '
        'Diese dunkle Geschichte steht ausführlich in der Welt Vorhang bei der Gedankenkontrolle.',
    'Weniger bekannt ist Teilprojekt 136. Im August 1961 bewilligte die '
        'technische Abteilung Geld für einen Forscher, der den Zusammenhang '
        'zwischen Persönlichkeit und außersinnlicher Wahrnehmung untersuchen '
        'wollte. Die CIA dachte an ein Mittel zur Verständigung.',
    'Sein Name ist geschwärzt. Kenneth Kress nennt in seinem Aufsatz aber '
        'einen Stephen Abrams aus Oxford, der für die CIA eine Übersicht '
        'schrieb. Sein Ergebnis: Die Wahrnehmung sei gezeigt, aber weder '
        'verstanden noch steuerbar. Elf Jahre später bezahlte dieselbe '
        'Abteilung die ersten Versuche am SRI.',
  ],
  stationen: [
    GvStation(1953, 'April 1953', 'MKUltra wird genehmigt.'),
    GvStation(1961, '23. August 1961',
        'Teilprojekt 136 zur außersinnlichen Wahrnehmung.'),
    GvStation(1972, 'August 1972',
        'Die technische Abteilung bezahlt den ersten Versuch am SRI.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Der Vermerk zu Teilprojekt 136',
      text: 'Warum sich die CIA dafür interessierte, steht in einem einzigen '
          'Satz.',
      zitat: 'Any positive results along these lines would have obvious '
          'utility for the Agency.',
      deutsch: 'Jedes positive Ergebnis in dieser Richtung hätte für die '
          'Behörde einen offensichtlichen Nutzen.',
      url: '$_arch$_mk136',
      fund: Fund(_mk136, 9, 'MKULTRA, Teilprojekt 136, 1961 bis 1964',
          herkunft: _cia),
    ),
    HeilDokument(
      titel: 'Der Plan des Forschers',
      text: 'Drei Zeilen im Antrag zeigen, warum die Sache zu MKUltra passte. '
          'Gemeint sind Zustände, in denen sich jemand wie abgetrennt von '
          'sich selbst fühlt.',
      zitat: 'Such states can be induced and controlled to some extent with '
          'hypnosis and drugs.',
      deutsch: 'Solche Zustände lassen sich mit Hypnose und Drogen in gewissem '
          'Maß herbeiführen und steuern.',
      url: '$_arch$_mk136',
      fund: Fund(_mk136, 14, 'MKULTRA, Teilprojekt 136, 1961 bis 1964',
          herkunft: _cia),
    ),
    HeilDokument(
      titel: 'Die Verbindung zum späteren Programm',
      text: 'Auf dieser Seite beschreibt Kress beides nacheinander: den '
          'Bericht aus Oxford und den Neubeginn mit Targ und Puthoff.',
      url: '$_arch$_kress',
      fund: Fund(
          _kress,
          2,
          'Kenneth Kress, Parapsychology in Intelligence, '
          'CIA',
          herkunft: _cia),
    ),
  ],
  andere: 'Hier liegt der Faden offen: Wer den Geist mit Drogen kontrollieren '
      'wollte, wollte ihn auch als Werkzeug nutzen. Weil die CIA viele Akten '
      '1973 vernichtete, kennen wir vielleicht nur einen kleinen Teil.',
  offiziell:
      'Teilprojekt 136 war eine kleine Förderung, vor allem für Tests und '
      'Statistik. Hypnose und Drogen stehen im Plan nur als Möglichkeit. '
      'Nach dem Bericht geschah laut Kress zehn Jahre lang nichts mehr.',
  offen: [
    'Was stand in den Akten, die 1973 verschwanden?',
    'Wussten die Versuchspersonen, wer das Geld gab?',
    'Kamen Hypnose und Drogen in diesem Teilprojekt wirklich zum Einsatz?',
  ],
  uebungen: [GvUebung.gedanken],
  heisst: 'Dein Geist gehört dir. Niemand darf ihn ohne dein Wissen und dein '
      'Einverständnis zum Versuchsfeld machen.',
  tun: 'Achte heute einmal darauf, wer um deine Aufmerksamkeit wirbt. Und '
      'entscheide selbst, wem du sie gibst.',
  wege: [
    HeilWeg('MKUltra in den Akten', 'akte:massenlenkung_mkultra'),
  ],
  quellen: [
    AktenQuelle('Akte zu Teilprojekt 136', '$_arch$_mk136'),
    AktenQuelle('Kress, Parapsychology in Intelligence', '$_arch$_kress'),
    AktenQuelle('Wikipedia, MKUltra (englisch)',
        'https://en.wikipedia.org/wiki/MKUltra'),
  ],
);

const gvKulagina = GeistVersuch(
  id: 'kulagina',
  titel: 'Nina Kulagina: die Frau, die Dinge bewegte',
  wer: 'Ninel Kulagina, Leningrad, 1926 bis 1990',
  wann: '1960er bis 1980er Jahre',
  jahr: 1970,
  kurz: 'Auf alten Filmen wandern Streichhölzer über den Tisch. Sie rührt sie '
      'nicht an.',
  bild: gvBildKulagina,
  erzaehlung: [
    'Mit vierzehn ging sie zur Roten Armee und diente im Krieg bei einem '
        'Panzerregiment. Später war sie Hausfrau. Ihr fiel auf, dass sich '
        'Dinge um sie herum bewegten, wenn sie wütend war.',
    'Vierzig Forscher sollen sie untersucht haben, darunter zwei '
        'Nobelpreisträger. Danach war sie erschöpft, hatte Schmerzen im '
        'Rücken und sah verschwommen. Bei Gewitter ging gar nichts.',
    'Am 10. März 1970 soll sie das Herz eines Frosches, das in einem Glas '
        'weiterschlug, zum Stehen gebracht haben. Als eine Zeitschrift sie '
        '1986 eine Betrügerin nannte, zog sie vor Gericht und bekam '
        'teilweise recht.',
  ],
  stationen: [
    GvStation(1970, '10. März 1970', 'Der Versuch mit dem Froschherzen.'),
    GvStation(1975, 'September 1975',
        'Der US-Militärgeheimdienst beschreibt sie in einem Bericht.'),
    GvStation(1987, '1987',
        'Ein Gericht gibt ihr gegen eine Zeitschrift teilweise recht.'),
    GvStation(1990, '11. April 1990', 'Nina Kulagina stirbt.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Kulagina im Bericht des US-Militärs',
      text: 'Die DIA gab wieder, was der Forscher Gennadi Sergejew berichtete. '
          'Selbst geprüft hat sie es nicht.',
      zitat: 'According to Sergeyev, Mrs. Kulagina can control the beat of '
          'frog heart preparations, imprint images on shielded photographic '
          'emulsions, and move objects weighing one pound or more.',
      deutsch: 'Nach Sergejew kann Frau Kulagina den Schlag von Froschherzen '
          'steuern, Bilder auf abgeschirmtem Film erzeugen und Gegenstände '
          'von einem Pfund oder mehr bewegen.',
      url: '$_arch$_sowjet',
      fund: Fund(_sowjet, 43, _sowjetTitel, herkunft: _dia),
      bild: AktenBild(
        datei: 'energie/geistversuche/sowjet_kulagina.webp',
        breite: 1080,
        hoehe: 1400,
        text: 'Die Seite über Nina Kulagina im Bericht von 1975.',
        herkunft: 'Defense Intelligence Agency, 1975, freigegeben',
        url: '$_arch$_sowjet',
      ),
    ),
  ],
  andere:
      'Es gibt Filme, viele Zeugen und Messungen an ihrem Körper. Vor Gericht '
      'konnten ihre Gegner den Betrug nicht belegen. Warum sollte sich eine '
      'einfache Frau das alles antun?',
  offiziell:
      'Mit dünnen Fäden und kleinen Magneten lässt sich das nachmachen. Die '
      'Vorführungen fanden oft in Wohnungen und Hotelzimmern statt. Ein '
      'Journalist schrieb, sie habe einen Magneten am Körper versteckt. Das '
      'Gericht urteilte nur, dass der Zeitschrift Beweise fehlten, nicht dass '
      'ihre Kräfte echt sind.',
  offen: [
    'Warum gab es nie einen Versuch, bei dem Zauberkünstler zuschauten?',
    'Was geschah mit den Messdaten der sowjetischen Labore?',
  ],
  uebungen: [GvUebung.zufall],
  heisst: 'Starke Gefühle verändern den Raum, das spürt jeder, der dabei ist. '
      'Ob sie auch Streichhölzer bewegen, bleibt umstritten.',
  tun: 'Wenn du heute wütend wirst, leg eine Hand auf die Brust und atme '
      'dreimal lang aus, bevor du etwas sagst.',
  quellen: [
    AktenQuelle('Der Bericht der DIA von 1975', '$_arch$_sowjet'),
    AktenQuelle('Wikipedia, Nina Kulagina (englisch)',
        'https://en.wikipedia.org/wiki/Nina_Kulagina'),
  ],
);

const gvPear = GeistVersuch(
  id: 'pear',
  titel: 'PEAR: der Wille und die Zufallsmaschine',
  wer: 'Robert Jahn, Universität Princeton',
  wann: '1979 bis 2007',
  jahr: 1979,
  kurz: 'Fast dreißig Jahre lang saßen Menschen vor Zufallsmaschinen und '
      'wünschten sich hohe oder niedrige Zahlen.',
  bild: gvBildPear,
  erzaehlung: [
    'Robert Jahn leitete die Fakultät für Ingenieurwesen in Princeton. 1979 '
        'gründete er dort ein kleines Labor. Seine Frage klang schlicht: '
        'Verändert sich eine Maschine, wenn ein Mensch es sich wünscht?',
    'Die Geräte erzeugten Zufall, elektronisch oder mit Kugeln, die durch '
        'ein großes Nagelbrett fielen. Vor jedem Lauf legten die Menschen '
        'fest: hoch, niedrig oder normal.',
    'Nach Millionen Versuchen blieb eine winzige Abweichung, etwa ein '
        'Tausendstel. 2007 schloss das Labor. Die Universität war nie stolz '
        'darauf gewesen.',
  ],
  stationen: [
    GvStation(1979, '1979', 'Robert Jahn gründet das Labor.'),
    GvStation(
        1986, '1986', 'Die Gruppe veröffentlicht Daten aus sieben Jahren.'),
    GvStation(2007, 'Februar 2007', 'Das Labor schließt.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Was Jahn selbst am Anfang sagte',
      text: 'Im November 1979 sprach er vor Wissenschaftsjournalisten. Sein '
          'Vortrag liegt in den Akten der CIA. Darin sagt er offen: Manche '
          'Ergebnisse geben zu denken, einige fordern heraus, aber keines '
          'überzeugt im strengen Sinn. Das gelte auch für seine eigenen.',
      url: '$_arch$_jahn',
    ),
    HeilDokument(
      titel: 'Ein Gutachten für die US-Armee',
      text: '1985 ließ die Armee prüfen, was an solchen Versuchen dran ist. '
          'Princeton bekam ein eigenes Kapitel.',
      zitat: 'The other major research program in parapsychology using REGs '
          'is being undertaken by Robert Jahn, Dean of the School of '
          'Engineering at Princeton University',
      deutsch: 'Das andere große Forschungsprogramm der Parapsychologie mit '
          'Zufallsgeneratoren betreibt Robert Jahn, Dekan der Fakultät für '
          'Ingenieurwesen an der Universität Princeton',
      url: '$_arch$_palmer',
      fund: Fund(_palmer, 120, _palmerTitel, herkunft: _armee),
      bild: gvBildPearBericht,
    ),
  ],
  andere: 'Die Abweichung war winzig, aber sie ging über Jahre in dieselbe '
      'Richtung. Wenn der Wille eine Maschine auch nur um ein Tausendstel '
      'verschiebt, müssen wir neu über den Geist nachdenken.',
  offiziell:
      'Eine einzige Person lieferte etwa die Hälfte der ganzen Wirkung. Zwei '
      'deutsche Gruppen und ein Forscher aus Toronto fanden nichts, und auch '
      'PEAR selbst konnte sein Ergebnis nicht wiederholen.',
  offen: [
    'Wer war die eine Person, und wie genau lief es bei ihr ab?',
    'Warum verschwand die Wirkung, als andere nachmaßen?',
  ],
  uebungen: [GvUebung.zufall],
  heisst: 'Dein Wille wirkt am stärksten dort, wo du ihm eine Handlung folgen '
      'lässt. Bei der Maschine ist die Wirkung höchstens ein Hauch.',
  tun: 'Mach zehn Läufe mit der Zufallsmaschine, über mehrere Tage verteilt. '
      'Schau, ob deine Linie bleibt oder zur Mitte zurückkehrt.',
  quellen: [
    AktenQuelle('Vortrag von Robert Jahn, 1979', '$_arch$_jahn'),
    AktenQuelle(
        'Wikipedia, Princeton Engineering Anomalies Research (englisch)',
        'https://en.wikipedia.org/wiki/'
            'Princeton_Engineering_Anomalies_Research_Lab'),
  ],
);

const gvGanzfeld = GeistVersuch(
  id: 'ganzfeld',
  titel: 'Ganzfeld: Bilder empfangen in rotem Licht',
  wer: 'Charles Honorton und viele andere',
  wann: 'Seit 1974',
  jahr: 1974,
  kurz: 'Halbe Tischtennisbälle auf den Augen, Rauschen im Ohr, und nebenan '
      'schaut jemand ein Bild an.',
  bild: gvBildGanzfeld,
  erzaehlung: [
    'Ein Mensch liegt bequem im roten Licht. Auf den Augen hat er halbe '
        'Tischtennisbälle, im Ohr leises Rauschen. Nach kurzer Zeit kommen '
        'von selbst Bilder. In einem anderen Raum schaut der Sender ein '
        'zufällig gewähltes Bild an.',
    'Nach einer halben Stunde wählt der Empfänger aus vier Bildern. Wer nur '
        'rät, liegt in einem von vier Fällen richtig, also bei 25 Prozent.',
    'Der Gegner Ray Hyman und der Forscher Charles Honorton stritten '
        'jahrelang. 1986 schrieben sie gemeinsam auf, wie ein sauberer '
        'Versuch aussehen muss. Danach kamen in 329 Sitzungen am Computer 32 '
        'Prozent Treffer heraus.',
  ],
  stationen: [
    GvStation(1974, '1974',
        'Honorton veröffentlicht den ersten vollständigen Versuch.'),
    GvStation(1986, '1986',
        'Befürworter und Kritiker einigen sich auf gemeinsame Regeln.'),
    GvStation(1990, '1990',
        'Die Ergebnisse der Computerversuche erscheinen: 32 Prozent.'),
    GvStation(1999, '1999',
        'Eine Auswertung von 30 neueren Studien findet keine Wirkung.'),
    GvStation(
        2010, '2010', 'Eine weitere Auswertung findet wieder 32 Prozent.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Ein Versuch, der nichts fand',
      text: 'In Utrecht verglich man Sitzungen mit und ohne Ganzfeld. Auch '
          'solche Berichte lagen in den Akten der CIA.',
      zitat: 'no difference between the Ganzfeld and the non-Ganzfeld '
          'conditions was found',
      deutsch: 'zwischen den Sitzungen mit und ohne Ganzfeld wurde kein '
          'Unterschied gefunden',
      url: '$_arch$_utrecht',
    ),
    HeilDokument(
      titel: 'So lief eine Sitzung ab',
      text: 'Ein Gutachten für die US-Armee beschreibt 1985 die halben '
          'Tischtennisbälle, das Licht und das Rauschen im Kopfhörer.',
      zitat: 'the ganzfeld is a sensory deprivation procedure that encourages '
          'inward focusing of attention',
      deutsch: 'das Ganzfeld ist ein Verfahren, bei dem die Sinne wenig zu '
          'tun haben und die Aufmerksamkeit nach innen geht',
      url: '$_arch$_palmer',
      fund: Fund(_palmer, 74, _palmerTitel, herkunft: _armee),
    ),
  ],
  andere: 'Von 25 auf 32 Prozent, über Hunderte Sitzungen und in verschiedenen '
      'Laboren: Für Befürworter ist das der beste Beleg, den die Forschung '
      'zur Telepathie hat.',
  offiziell: 'Hyman fand in jedem der 42 frühen Versuche Mängel. Auch bei den '
      'Computerversuchen fiel etwas auf: Filme, die oft gezeigt wurden, '
      'trafen öfter. Vielleicht sah man ihnen die Abnutzung an. Je nachdem, '
      'welche Studien man zählt, kommt mal etwas heraus und mal nichts.',
  offen: [
    'Warum treffen ausgewählte Menschen, etwa solche mit eigener Erfahrung, '
        'in manchen Studien besser als andere?',
    'Würde eine sehr große Studie, der beide Seiten vorher zustimmen, den '
        'Streit beenden?',
  ],
  uebungen: [GvUebung.gedanken],
  heisst: 'Wenn es still wird, steigen Bilder in dir auf. Das ist kein Fehler, '
      'das ist dein Geist bei der Arbeit.',
  tun: 'Such dir einen vertrauten Menschen und macht zusammen eine Runde '
      '„Gedanken übertragen“.',
  quellen: [
    AktenQuelle('Bericht aus Utrecht', '$_arch$_utrecht'),
    AktenQuelle('Wikipedia, Ganzfeld experiment (englisch)',
        'https://en.wikipedia.org/wiki/Ganzfeld_experiment'),
  ],
);
