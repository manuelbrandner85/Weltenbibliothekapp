// "Geheime Versuche mit dem Geist": the American files.
// Quotes are taken word for word from the released pages.

import '../akten/akten_modell.dart';
import '../verborgene_lehren/modell.dart';
import 'geistversuche_bilder.dart';
import 'geistversuche_modell.dart';
import 'heilmethoden_modell.dart';

const _cia = 'CIA, freigegebene Akte, Kopie im Internet Archive';
const _kress = 'cia-readingroom-document-cia-rdp96-00791r000200030040-0';
const _kressTitel = 'Kenneth Kress, Parapsychology in Intelligence, CIA';
const _air = 'cia-readingroom-document-cia-rdp96-00791r000200180006-4';
const _jup = 'cia-readingroom-document-nsa-rdp96x00790r000100040010-3';
const _mars = 'cia-readingroom-document-cia-rdp96-00788r001900760001-9';
const _gatewayProgramm =
    'cia-readingroom-document-cia-rdp96-00788r001700210040-8';
const _arch = 'https://archive.org/details/';
const _wikiStar =
    'https://en.wikipedia.org/wiki/Stargate_Project_(U.S._Army_unit)';

const gvStargate = GeistVersuch(
  id: 'stargate',
  titel: 'Stargate: Spione, die im Kopf reisten',
  wer: 'CIA, US-Armee und Stanford Research Institute',
  wann: '1972 bis 1995',
  jahr: 1972,
  kurz: 'Über zwanzig Jahre lang ließ die US-Regierung Menschen Orte '
      'beschreiben, an denen sie nie waren.',
  bild: AktenBild(
    datei: 'energie/geistversuche/air_1995.webp',
    breite: 1080,
    hoehe: 1399,
    text: 'Zusammenfassung der Prüfung von 1995, nach der das Programm '
        'endete.',
    herkunft: 'American Institutes for Research, 1995, freigegebene '
        'CIA-Akte',
    url: '$_arch$_air',
  ),
  erzaehlung: [
    'Anfang der 1970er Jahre hörten US-Geheimdienste, dass die Sowjetunion '
        'viel Geld in die Erforschung übersinnlicher Kräfte stecke. Man '
        'wollte nicht überrascht werden. So begann 1972 am Stanford Research '
        'Institute in Kalifornien, kurz SRI, eine Reihe von Versuchen.',
    'Die Physiker Hal Puthoff und Russell Targ gaben Menschen nur '
        'Koordinaten oder einen verschlossenen Umschlag. Sie sollten sagen '
        'und zeichnen, was dort ist. Der Name dafür war neu: Remote Viewing, '
        'Fernwahrnehmung.',
    'Ab 1978 arbeitete eine kleine Einheit der Armee in alten Baracken in '
        'Fort Meade. Der Deckname wechselte immer wieder: Gondola Wish, '
        'Grill Flame, Center Lane, Sun Streak und am Ende Star Gate.',
    '1995 ließ die CIA alles prüfen. Zwei Fachleute lasen dieselben Zahlen '
        'und kamen zu verschiedenen Schlüssen. Danach wurde das Programm '
        'beendet.',
  ],
  stationen: [
    GvStation(1972, '1972', 'Am SRI beginnen die ersten Versuche.'),
    GvStation(1978, '1978', 'Die Armee gründet ihre Einheit in Fort Meade.'),
    GvStation(1984, '1984',
        'Der Journalist Jack Anderson berichtet darüber.'),
    GvStation(1995, '1995', 'Die CIA lässt prüfen und beendet Star Gate.'),
    GvStation(2017, 'Januar 2017',
        'Die Akten der CIA sind im Netz für alle lesbar.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Der Satz, den Anhänger zitieren',
      text: 'Im Labor gab es mehr Treffer, als der Zufall erwarten lässt. '
          'Gleich danach steht: Ob das an einer besonderen Gabe liegt, ist '
          'unklar.',
      zitat: 'A statistically significant laboratory effort has been '
          'demonstrated in the sense that hits occur more often than chance.',
      deutsch: 'Im Labor zeigte sich ein statistisch bedeutsames Ergebnis in '
          'dem Sinn, dass Treffer häufiger vorkommen als durch Zufall.',
      url: '$_arch$_air',
      fund: Fund(_air, 6, 'An Evaluation of Remote Viewing, 1995',
          herkunft: _cia),
    ),
    HeilDokument(
      titel: 'Der Satz, der das Ende brachte',
      text: 'Er steht eine Seite weiter.',
      zitat: 'In no case had the information provided ever been used to '
          'guide intelligence operations.',
      deutsch: 'In keinem einzigen Fall wurden die gelieferten Angaben je '
          'benutzt, um einen Einsatz zu lenken.',
      url: '$_arch$_air',
      fund: Fund(_air, 7, 'An Evaluation of Remote Viewing, 1995',
          herkunft: _cia),
    ),
    HeilDokument(
      titel: 'Ein CIA-Mann blickt zurück',
      text: 'Kenneth Kress betreute die Versuche bei der CIA. Sein Aufsatz '
          'war geheim.',
      zitat: 'circumstances, biases, and fear of ridicule prevented CIA from '
          'completing scientific investigation of parapsychology',
      deutsch: 'Umstände, Vorurteile und die Angst, sich lächerlich zu '
          'machen, hinderten die CIA daran, die Parapsychologie '
          'wissenschaftlich zu Ende zu untersuchen',
      url: '$_arch$_kress',
      fund: Fund(_kress, 1, _kressTitel, herkunft: _cia),
    ),
  ],
  andere:
      'Kein Geheimdienst bezahlt über zwanzig Jahre für nichts. Die Treffer '
      'im Labor stehen schwarz auf weiß in den Akten. Beteiligte sagen, '
      'beendet wurde das Programm vor allem, weil sich niemand mit Sehern '
      'blicken lassen wollte.',
  offiziell:
      'Für den Einsatz war es nutzlos: zu ungenau, zu widersprüchlich. Ob die '
      'Treffer im Labor von Fehlern im Aufbau kamen, blieb offen. Von einer '
      'Wirkung, die andere zuverlässig wiederholen können, kann man nicht '
      'sprechen.',
  offen: [
    'Woher kamen die Treffer über dem Zufall? Darüber stritten schon die '
        'beiden Prüfer von 1995.',
    'Warum lief das Programm so lange, wenn es nie etwas brachte?',
    'Viele Seiten sind bis heute geschwärzt. Was steht dort?',
  ],
  heisst:
      'Zwei kluge Menschen lasen dieselben Zahlen und kamen zu '
      'verschiedenen Schlüssen. Du darfst eine Frage offen lassen, '
      'ohne dich für eine Seite zu entscheiden.',
  tun:
      'Mach eine Runde Fernwahrnehmung und schreib auf, was du '
      'siehst, bevor du urteilst.',
  uebungen: [GvUebung.fernwahrnehmung],
  wege: [
    HeilWeg('Fernwahrnehmung im Ursprung', 'seite:fernwahrnehmung'),
  ],
  quellen: [
    AktenQuelle('Prüfung von 1995, ganzer Bericht', '$_arch$_air'),
    AktenQuelle('Kress, Parapsychology in Intelligence', '$_arch$_kress'),
    AktenQuelle('Wikipedia, Stargate Project (englisch)', _wikiStar),
  ],
);

const gvSwann = GeistVersuch(
  id: 'swann',
  titel: 'Ingo Swann: der Maler, der zum Jupiter flog',
  wer: 'Ingo Swann, Künstler, 1933 bis 2013',
  wann: '1972 und 1973',
  jahr: 1973,
  kurz: 'Er gab der Fernwahrnehmung ihren Namen und beschrieb einen '
      'Planeten, ehe eine Sonde ihn erreichte.',
  bild: gvBildSwann,
  erzaehlung: [
    'Swann erzählte, er habe schon mit drei Jahren bei einer Operation '
        'seinen Körper verlassen. Als Erwachsener malte er in New York und '
        'meldete sich dort für Versuche. In einem davon sollte er Dinge auf '
        'einem Brett hoch über seinem Kopf zeichnen. Eine Prüferin ordnete '
        'alle acht Sitzungen richtig zu.',
    'Am 6. Juni 1972 stand er in Stanford vor einem Magnetmesser, der tief '
        'im Boden steckte. Als er sich darauf richtete, änderte sich nach '
        'dem Bericht die Kurve. Die CIA erfuhr davon und bezahlte im August '
        'den ersten kleinen Versuch: 874 Dollar.',
    'Am 27. April 1973 machte er mit Harold Sherman ein Experiment, das '
        'niemand bestellt hatte: Beide beschrieben den Planeten Jupiter, '
        'noch bevor die Sonde Pioneer 10 dort ankam. Swann saß an der '
        'Westküste, Sherman in Arkansas. Nach einer halben Stunde riefen '
        'sie einander an und verglichen.',
  ],
  stationen: [
    GvStation(1972, '6. Juni 1972', 'Der Versuch mit dem Magnetmesser.'),
    GvStation(1973, '27. April 1973',
        'Swann und Sherman beschreiben den Jupiter.'),
    GvStation(1979, '1979',
        'Die Sonde Voyager 1 entdeckt schwache Ringe um den Jupiter.'),
    GvStation(2013, '31. Januar 2013', 'Ingo Swann stirbt.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Der Satz mit den Kristallen',
      text: 'Swann sah hoch in der Atmosphäre glitzernde Streifen und '
          'verglich sie mit den Ringen des Saturn. Sechs Jahre später fand '
          'man Ringe um den Jupiter. Er fügte hinzu, sie lägen nicht so weit '
          'draußen, sondern dicht in der Lufthülle. Dort gibt es keine.',
      zitat: 'there are crystals, they glitter',
      deutsch: 'da sind Kristalle, sie glitzern',
      url: '$_arch$_jup',
    ),
    HeilDokument(
      titel: 'Der Satz, der nicht passt',
      text: 'Jupiter ist ein Gasplanet. Einen festen Boden mit Bergen hat er '
          'nach heutigem Wissen nicht.',
      zitat: 'If I look to the right there is an enormous mountain range.',
      deutsch: 'Wenn ich nach rechts schaue, ist da eine riesige Bergkette.',
      url: '$_arch$_jup',
    ),
  ],
  andere:
      'Acht von acht in New York, ein Messgerät, das reagiert, und Ringe um '
      'den Jupiter, bevor eine Sonde sie sah. Wer so oft richtig liegt, hat '
      'mehr als Glück.',
  offiziell:
      'Man zählt gern die Treffer und vergisst den Rest. Neben den Ringen '
      'stehen Berge und Sanddünen. Bei den frühen Versuchen gab es Lücken in '
      'der Kontrolle, und Zauberkünstler hielten Swann für einen der '
      'Geschicktesten.',
  offen: [
    'Warum reagierte der Magnetmesser? Der Versuch wurde nie so sauber '
        'wiederholt, dass beide Seiten zufrieden waren.',
    'Wie viele Aussagen über Jupiter müssten stimmen, damit du von einem '
        'Treffer sprichst?',
  ],
  heisst:
      'Erste Eindrücke können erstaunlich treffen und im nächsten '
      'Satz danebenliegen. Beides gehört zu dir.',
  tun:
      'Notiere heute einen ersten Eindruck, zum Beispiel wer gleich '
      'anruft. Zähle auch, was nicht stimmt.',
  uebungen: [GvUebung.fernwahrnehmung],
  quellen: [
    AktenQuelle('Die Jupiter-Abschrift von 1973', '$_arch$_jup'),
    AktenQuelle('Wikipedia, Ingo Swann (englisch)',
        'https://en.wikipedia.org/wiki/Ingo_Swann'),
    AktenQuelle('Wikipedia, Rings of Jupiter (englisch)',
        'https://en.wikipedia.org/wiki/Rings_of_Jupiter'),
  ],
);

const gvPrice = GeistVersuch(
  id: 'price',
  titel: 'Pat Price: der verdammt große Kran',
  wer: 'Pat Price, früherer Polizist, gestorben 1975',
  wann: '1973 bis 1975',
  jahr: 1974,
  kurz: 'Man gab ihm Koordinaten in der Sowjetunion. Er zeichnete einen '
      'Kran, den es dort wirklich gab.',
  bild: AktenBild(
    datei: 'energie/geistversuche/kress_kran.webp',
    breite: 1080,
    hoehe: 1399,
    text: 'Aus dem CIA-Aufsatz: oben der wirkliche Kran nach Luftbildern, '
        'daneben die Zeichnungen von Price.',
    herkunft: 'CIA, freigegebene Akte',
    url: '$_arch$_kress',
  ),
  erzaehlung: [
    'Price war Polizist im kalifornischen Burbank gewesen. Im Sommer 1973 '
        'bekam er am SRI die Koordinaten eines Ferienhauses. Er beschrieb '
        'eine militärische Anlage. Das war falsch, und doch auch nicht: Ein '
        'paar Meilen weiter lag wirklich eine geheime Anlage. Price nannte '
        'nach dem CIA-Aufsatz sogar ihren Decknamen. Die Namen der Menschen '
        'dort stimmten nicht.',
    'Im Juli 1974 kam die Probe der CIA. Das Ziel war eine geheime Anlage '
        'bei Semipalatinsk. Price zeichnete einen Kran auf Schienen, so groß, '
        'dass ein Mensch nur bis zu den Achsen reichte. Der Kran stimmte '
        'erstaunlich gut. Fast alles andere stimmte nicht.',
    'Später sollte er Räume in zwei Botschaften beschreiben. Der zuständige '
        'Mann sah echte Möglichkeiten für den Einsatz. Ein neuer Auftrag '
        'ging hinaus. Wenige Tage danach starb Price an einem Herzinfarkt.',
  ],
  stationen: [
    GvStation(1973, 'Sommer 1973',
        'Price beschreibt eine geheime Anlage neben dem eigentlichen Ziel.'),
    GvStation(1974, 'Juli 1974', 'Price zeichnet den Kran.'),
    GvStation(1975, '1975', 'Price stirbt. Die CIA beendet ihre Aufträge.'),
    GvStation(1975, 'Dezember 1975',
        'Ein Gutachter nennt den Versuch insgesamt nicht erfolgreich.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Der Kran, in Prices Worten',
      text: 'So gibt Kress ihn wieder.',
      zitat: 'damned big crane',
      deutsch: 'verdammt großer Kran',
      url: '$_arch$_kress',
      fund: Fund(_kress, 6, _kressTitel, herkunft: _cia),
    ),
    HeilDokument(
      titel: 'Das Urteil nach dem Botschaftsversuch',
      text: 'So schrieb der Mann, der den Versuch ausgewertet hat.',
      zitat: 'It is my considered opinion that this technique—whatever it '
          'is—offers definite operational possibilities.',
      deutsch: 'Ich bin nach reiflicher Überlegung der Meinung, dass dieses '
          'Verfahren, was immer es ist, klare Möglichkeiten für den Einsatz '
          'bietet.',
      url: '$_arch$_kress',
      fund: Fund(_kress, 8, _kressTitel, herkunft: _cia),
    ),
    HeilDokument(
      titel: 'Und das Ende',
      text: 'Ein trockener Satz, über den bis heute gerätselt wird.',
      zitat: 'Price died of a heart attack a few days later, and the program '
          'stopped.',
      deutsch: 'Price starb wenige Tage später an einem Herzinfarkt, und das '
          'Programm endete.',
      url: '$_arch$_kress',
      fund: Fund(_kress, 9, _kressTitel, herkunft: _cia),
    ),
  ],
  andere:
      'Den Kran konnte Price nicht erraten. Selbst der strenge Gutachter sah '
      'nur zwei Wege: Er sah ihn wirklich, oder jemand gab ihm einen Hinweis. '
      'Dass er kurz nach dem neuen Auftrag starb, lässt viele bis heute '
      'nicht los.',
  offiziell:
      'Die Akte sagt es klar: Der Versuch war insgesamt nicht erfolgreich. '
      'Der Kran war der eine große Treffer unter vielen falschen Angaben. '
      'Als Todesursache nennt die Akte einen Herzinfarkt. Einen Beleg für ein '
      'Verbrechen haben wir nicht gefunden.',
  offen: [
    'Wusste jemand im Raum von dem Kran und hat ihn unbewusst verraten?',
    'Gab es je eine Untersuchung zu seinem Tod? Wir haben keine gefunden.',
    'Was stand in dem letzten Auftrag?',
  ],
  heisst:
      'Ein großer Treffer strahlt so hell, dass man die Fehler '
      'daneben kaum sieht. Das gilt auch für Ahnungen in deinem '
      'Alltag.',
  tun:
      'Denk an eine Ahnung, die stimmte. Und dann ehrlich an eine, '
      'die nicht stimmte.',
  uebungen: [GvUebung.fernwahrnehmung],
  quellen: [
    AktenQuelle('Kress, Parapsychology in Intelligence', '$_arch$_kress'),
    AktenQuelle('Die Auswertung von 1975',
        '${_arch}cia-readingroom-document-cia-rdp96-00791r000200040002-1'),
    AktenQuelle('Wikipedia, Stargate Project (englisch)', _wikiStar),
  ],
);

const gvPuthoff = GeistVersuch(
  id: 'puthoff',
  titel: 'Hal Puthoff und der Streit um die Abschriften',
  wer: 'Hal Puthoff und Russell Targ, Physiker am SRI',
  wann: '1972 bis 1985',
  jahr: 1976,
  kurz: 'Zwei Laserforscher bauten die Fernwahrnehmung auf. Zwei '
      'Psychologen fanden Hinweise, die niemand bemerkt hatte.',
  bild: gvBildPuthoff,
  erzaehlung: [
    'Puthoff hatte über Laser promoviert, ehe er sich dem Übersinnlichen '
        'zuwandte. In diesen Jahren war er auch Mitglied von Scientology, '
        'ebenso Swann und Price. Ende der 1970er Jahre trennte er sich '
        'davon.',
    'Mit Russell Targ entwarf er den klassischen Ablauf: Ein Team fährt zu '
        'einem zufälligen Ort, im Labor beschreibt jemand, was er sieht, und '
        'ein Prüfer ordnet später zu.',
    'Die Psychologen David Marks und Richard Kammann machten 35 solche '
        'Versuche und fanden nichts. Dann lasen sie Abschriften vom SRI. '
        'Darin standen kleine Hinweise, etwa „die beiden Ziele von '
        'gestern“. Damit konnte ein Prüfer die Reihenfolge erraten.',
  ],
  stationen: [
    GvStation(1972, 'Juni 1972',
        'Puthoff lädt Ingo Swann zum ersten Versuch ein.'),
    GvStation(1977, '1977', 'Ihr Buch „Mind-Reach“ erscheint.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Wie die CIA auf das SRI blickte',
      text: 'Kress nennt Prices Angaben beides: meist falsch und manchmal '
          'verblüffend. Hier liest du die Seite im Zusammenhang.',
      url: '$_arch$_kress',
      fund: Fund(_kress, 6, _kressTitel, herkunft: _cia),
    ),
    HeilDokument(
      titel: 'Die Anleitung des SRI von 1978',
      text: 'Nach der Kritik wurden die Regeln strenger: Tresor, nummerierte '
          'Umschläge und ein Prüfer, der nichts weiß.',
      url: '${_arch}CIA-RDP96-00787R000500400001-4',
      fund: Fund('CIA-RDP96-00787R000500400001-4', 1,
          'Standard Remote-Viewing Protocol, SRI International, 1978',
          herkunft: _cia),
    ),
  ],
  andere:
      'Puthoff und Targ waren gestandene Physiker und riskierten ihren Ruf. '
      'Als man Fehler fand, besserten sie nach. Auch spätere Versuche mit '
      'strengeren Regeln zeigten noch Treffer über dem Zufall.',
  offiziell:
      'Ohne die Hinweise in den Abschriften blieb bei Marks und Kammann vom '
      'Ergebnis nur der Zufall übrig. Dass die Forscher ihre Daten lange '
      'nicht herausgaben, kostete viel Vertrauen.',
  offen: [
    'Wie viele der frühen Abschriften enthielten solche Hinweise?',
    'Warum gaben Targ und Puthoff die übrigen nicht gleich heraus?',
  ],
  heisst:
      'Wer etwas beweisen will, übersieht leicht die kleinen '
      'Hinweise am Rand. Das geht jedem so.',
  tun:
      'Übt zu zweit das Übertragen von Gedanken und gebt euch dabei '
      'keinerlei Zeichen.',
  uebungen: [GvUebung.fernwahrnehmung, GvUebung.gedanken],
  quellen: [
    AktenQuelle('Wikipedia, Harold E. Puthoff (englisch)',
        'https://en.wikipedia.org/wiki/Harold_E._Puthoff'),
    AktenQuelle('Wikipedia, Remote viewing (englisch)',
        'https://en.wikipedia.org/wiki/Remote_viewing'),
  ],
);

const gvMcMoneagle = GeistVersuch(
  id: 'mcmoneagle',
  titel: 'Joseph McMoneagle: Seher Nummer eins',
  wer: 'Joseph McMoneagle, Soldat, geboren 1946',
  wann: '1978 bis heute',
  jahr: 1978,
  kurz: 'Ein Soldat bekam einen Orden, auch für seine Zeit als Seher der '
      'Armee.',
  bild: gvBildOrden,
  erzaehlung: [
    'Er wuchs arm auf und ging mit 18 zur Armee. In Vietnam wurde er bei '
        'einem Hubschrauberunfall schwer verletzt. 1978 suchte die Armee '
        'Leute für die Fernwahrnehmung. Er wurde „Remote Viewer Nummer '
        'eins“.',
    'Er selbst erzählt, er habe 1979 ein riesiges sowjetisches U-Boot in '
        'einer Halle beschrieben, ehe die Fachleute davon wussten. Diese '
        'Geschichte steht in seinen Büchern. Eine Akte, die sie von außen '
        'bestätigt, haben wir nicht gefunden.',
    '1984 ging er in den Ruhestand und bekam den Orden Legion of Merit für '
        'seine letzten zehn Dienstjahre. Fünf davon hatte er als Seher '
        'gearbeitet. Bis 1993 beriet er das Programm weiter.',
  ],
  stationen: [
    GvStation(1978, '1978', 'McMoneagle wird Seher der Armee.'),
    GvStation(1984, '1984',
        'Er geht in den Ruhestand und bekommt einen Orden.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'McMoneagle über seine Kollegen',
      text: 'Er glaubt an seine Gabe, aber nicht an jeden, der sich Medium '
          'nennt.',
      zitat: 'Ninety-eight percent of the people are kooks.',
      deutsch: 'Achtundneunzig Prozent der Leute sind Spinner.',
      url: 'https://en.wikipedia.org/wiki/Joseph_McMoneagle',
    ),
  ],
  andere:
      'Einen Orden bekommt man nicht für Unsinn. Nach eigenen Angaben '
      'bearbeitete McMoneagle bis 1984 mehr als 1.500 Anfragen der '
      'Geheimdienste. Die U-Boot-Sitzung gilt seinen Anhängern als der '
      'stärkste Treffer.',
  offiziell:
      'Der Orden galt zehn Jahren Dienst, nur die Hälfte davon als Seher. '
      'Seine eigenen Angaben zur Trefferquote gehen von 5 bis 95 Prozent. '
      'Mehrere Vorhersagen für die Jahre 2002 bis 2006 trafen nicht ein.',
  offen: [
    'Gibt es irgendwo die Sitzung zum U-Boot mit Datum und Stempel?',
    'Welche seiner Hinweise wurden tatsächlich weitergegeben?',
  ],
  heisst:
      'Man kann Außergewöhnliches erlebt haben und trotzdem oft '
      'irren. McMoneagle sagt selbst, dass er nicht immer trifft.',
  tun:
      'Nimm dir eine Woche lang jeden Tag eine Runde vor und schau '
      'erst am Ende auf die Zahl.',
  uebungen: [GvUebung.fernwahrnehmung],
  quellen: [
    AktenQuelle('Wikipedia, Joseph McMoneagle (englisch)',
        'https://en.wikipedia.org/wiki/Joseph_McMoneagle'),
    AktenQuelle('Psi Encyclopedia, Joe McMoneagle (englisch)',
        'https://psi-encyclopedia.spr.ac.uk/articles/joe-mcmoneagle'),
  ],
);

const gvMars = GeistVersuch(
  id: 'mars',
  titel: 'Der Mars vor einer Million Jahren',
  wer: 'Ein unbenannter Seher der US-Armee',
  wann: '22. Mai 1984',
  jahr: 1984,
  kurz: 'Im Umschlag lag eine Karte: Der Planet Mars. Der Seher sah '
      'Pyramiden und Schatten von großen Menschen.',
  bild: AktenBild(
    datei: 'energie/geistversuche/mars_karte.webp',
    breite: 1080,
    hoehe: 1399,
    text: 'Was auf der Karte im Umschlag stand: Mars, etwa eine Million '
        'Jahre vor Christus.',
    herkunft: 'US-Armee, 1984, freigegebene CIA-Akte',
    url: '$_arch$_mars',
  ),
  erzaehlung: [
    'Der Seher bekam einen verschlossenen Umschlag und hörte nur '
        'Koordinaten. Geöffnet wurde der Umschlag nach der Akte erst nach '
        'der Sitzung.',
    'Er sprach von etwas Gelblichem, von einer Pyramide in einer großen '
        'Senke, von Staubstürmen und einem gewaltigen Umbruch der Erde. Dann '
        'sah er sehr große, dünne Menschen, wie Schatten. Sie suchten einen '
        'Ort, an dem sie überleben könnten.',
    'Die Abschrift umfasst nur wenige Seiten. Sie gehört zu den am meisten '
        'geteilten Papieren der CIA-Sammlung.',
  ],
  stationen: [
    GvStation(1976, '25. Juli 1976',
        'Viking 1 fotografiert auf dem Mars eine Erhebung, die wie ein '
            'Gesicht aussieht.'),
    GvStation(1984, '22. Mai 1984', 'Die Sitzung zum Mars.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Der erste Eindruck',
      text: 'Das sagt der Seher gleich zu Beginn. Frage und Antwort stehen '
          'untereinander auf der Seite.',
      zitat: 'I kind of got an oblique view of a ah..pyramid or pyramid form.',
      deutsch: 'Ich habe so eine Art schrägen Blick auf eine, äh, Pyramide '
          'oder etwas in Form einer Pyramide.',
      url: '$_arch$_mars',
      fund: Fund(_mars, 2, 'Mars Exploration, 22. Mai 1984', herkunft: _cia),
      bild: AktenBild(
        datei: 'energie/geistversuche/mars_abschrift.webp',
        breite: 1080,
        hoehe: 1399,
        text: 'Erste Seite der Abschrift. MON ist der Leiter der Sitzung, '
            'SUB der Seher.',
        herkunft: 'US-Armee, 1984, freigegebene CIA-Akte',
        url: '$_arch$_mars',
      ),
    ),
    HeilDokument(
      titel: 'Die großen Menschen',
      text: 'Eine Seite weiter wird es unheimlich.',
      zitat: 'It’s like a perception of a shadow of people, very tall...thin, '
          'it’s only a shadow.',
      deutsch: 'Es ist wie die Wahrnehmung eines Schattens von Menschen, sehr '
          'groß, dünn, es ist nur ein Schatten.',
      url: '$_arch$_mars',
      fund: Fund(_mars, 3, 'Mars Exploration, 22. Mai 1984', herkunft: _cia),
    ),
    HeilDokument(
      titel: 'Das Gesicht auf dem Mars',
      text: 'Acht Jahre vor der Sitzung ging dieses Bild um die Welt. Wer es '
          'kannte, dachte beim Mars vielleicht schon an Bauwerke.',
      url: 'https://de.wikipedia.org/wiki/Cydonia_Mensae',
      bild: gvBildMarsgesicht,
    ),
  ],
  andere:
      'Der Seher wusste nicht, worum es ging, und beschrieb doch eine '
      'fremde, untergehende Welt. Wer an ein altes Volk auf dem Mars glaubt, '
      'sieht darin eine Bestätigung.',
  offiziell:
      'Prüfen kann man nichts davon. Niemand weiß, wie es dort damals aussah, '
      'und Spuren von Bauten hat keine Sonde gefunden. Das Gesicht vom Mars '
      'ist auf schärferen Bildern ein Berg. Und der Leiter der Sitzung hatte '
      'den Umschlag selbst übergeben: Vielleicht kannte er das Ziel.',
  offen: [
    'Wer gab diese Sitzung in Auftrag, und warum? Die Akte nennt nur '
        '„parties requesting the information“, also die Anfragenden.',
    'Wusste der Leiter, was im Umschlag war? Dann könnten seine Fragen '
        'gelenkt haben.',
  ],
  heisst:
      'Bilder aus der Stille können berühren, auch wenn niemand sie '
      'prüfen kann. Du musst sie nicht beweisen, um etwas daraus '
      'mitzunehmen.',
  tun:
      'Schließ für drei Minuten die Augen und lass eine fremde '
      'Landschaft kommen. Schreib auf, was sie in dir weckt.',
  uebungen: [GvUebung.fernwahrnehmung],
  quellen: [
    AktenQuelle('Die ganze Abschrift von 1984', '$_arch$_mars'),
    AktenQuelle('Wikipedia, Cydonia Mensae und das Marsgesicht',
        'https://de.wikipedia.org/wiki/Cydonia_Mensae'),
  ],
);

const gvGateway = GeistVersuch(
  id: 'gateway',
  titel: 'Gateway: Töne, die aus dem Körper führen',
  wer: 'Robert Monroe und Oberstleutnant Wayne McDonnell',
  wann: '1958 bis 1983',
  jahr: 1983,
  kurz: 'Ein Radiomann verließ nachts seinen Körper. Die Armee ließ '
      'untersuchen, ob man das lernen kann.',
  bild: gvBildGatewayBrief,
  erzaehlung: [
    'Robert Monroe produzierte Radiosendungen. 1958 lag er im Bett, spürte '
        'ein Zittern und konnte sich nicht bewegen. Beim zehnten Mal, so '
        'erzählt er, schwebte er unter der Decke. Er hatte Angst, krank zu '
        'sein.',
    'Er begann zu forschen. Mit zwei leicht verschiedenen Tönen, einer in '
        'jedem Ohr, wollte er beide Hälften des Gehirns in Gleichklang '
        'bringen. Er nannte das Hemi-Sync und gründete ein Institut in '
        'Virginia.',
    '1983 schrieb Wayne McDonnell für die Armee einen Bericht darüber. Er '
        'versuchte, das Erlebte mit Quantenphysik, Hologrammen und '
        'Schwingungen zu erklären. Zehn seiner Seiten kannst du in dieser '
        'App lesen.',
  ],
  stationen: [
    GvStation(1958, '1958', 'Monroe erlebt das erste Mal, dass er den Körper '
        'verlässt.'),
    GvStation(1971, '1971',
        'Sein Buch „Journeys Out of the Body“ erscheint.'),
    GvStation(1983, '9. Juni 1983',
        'McDonnell gibt seinen Bericht für die Armee ab.'),
    GvStation(1995, '17. März 1995', 'Robert Monroe stirbt.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Der ganze Gateway-Bericht',
      text: 'Er ist frei lesbar. So beginnt McDonnell seinen Brief an den '
          'Kommandeur.',
      zitat: 'You tasked me to provide an assessment of the Gateway '
          'Experience in terms of its mechanics and ultimate practicality.',
      deutsch: 'Sie haben mich beauftragt, die Gateway-Erfahrung darauf zu '
          'prüfen, wie sie funktioniert und wozu sie am Ende taugt.',
      url: '${_arch}6-full-report',
      fund: Fund('6-full-report', 0,
          'Analysis and Assessment of Gateway Process, 9. Juni 1983',
          herkunft: _cia),
    ),
    HeilDokument(
      titel: 'Das Arbeitsheft von 1977',
      text: 'So sollten die Teilnehmer üben, Schritt für Schritt.',
      url: '${_arch}cia-readingroom-document-cia-rdp96-00788r001700210023-7',
    ),
  ],
  andere:
      'Ein Offizier prüfte die Methode im Auftrag der Armee und nahm sie '
      'ernst. Er kam zu dem Schluss, dass der Mensch Raum und Zeit im Geist '
      'verlassen kann. Wäre das Unsinn, hätte man es nicht jahrelang geheim '
      'gehalten.',
  offiziell:
      'McDonnell war kein Physiker und stützte sich auf wenige Bücher. Sein '
      'Bericht ist eine Deutung, keine Messung. Dass Töne im Ohr beruhigen '
      'können, ist gut möglich. Dass dabei jemand den Körper verlässt, wurde '
      'nie gemessen.',
  offen: [
    'Was machte die Armee mit dem Bericht?',
    'Warum erleben so viele Menschen das Verlassen des Körpers ähnlich, ganz '
        'ohne Töne?',
  ],
  heisst:
      'Tiefe Ruhe kannst du lernen. Was du darin erlebst, gehört '
      'dir, gleich wie andere es erklären.',
  tun:
      'Such dir abends einen ungestörten Platz, setz Kopfhörer auf '
      'und geh in den Gateway-Raum. Nie beim Autofahren.',
  uebungen: [GvUebung.gateway],
  seiten: true,
  wege: [
    HeilWeg('Gateway im Ursprung', 'seite:gateway'),
    HeilWeg('Dein Astral-Tagebuch', 'seite:astraltagebuch'),
  ],
  quellen: [
    AktenQuelle('Der Gateway-Bericht', '${_arch}6-full-report'),
    AktenQuelle('Heft des Monroe-Instituts', '$_arch$_gatewayProgramm'),
    AktenQuelle('Wikipedia, Robert Monroe (englisch)',
        'https://en.wikipedia.org/wiki/Robert_Monroe'),
  ],
);
