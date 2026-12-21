// Documented cases of remembered earlier lives. Told first from the side of
// the people involved, then what critics and examiners say. All facts from
// the pages named in [quellen], opened in December 2026.

import '../akten/akten_modell.dart';

class LebensFall {
  const LebensFall({
    required this.id,
    required this.name,
    required this.wann,
    required this.kurz,
    required this.erzaehlt,
    required this.offiziell,
    required this.offen,
    required this.quellen,
  });

  final String id;
  final String name;
  final String wann;
  final String kurz;

  /// What the people involved tell.
  final String erzaehlt;

  /// What examiners and critics say.
  final String offiziell;
  final List<String> offen;
  final List<AktenQuelle> quellen;
}

const _psi = 'https://psi-encyclopedia.spr.ac.uk/articles/';
const _wiki = 'https://en.wikipedia.org/wiki/';

const lebensFaelle = [
  LebensFall(
    id: 'shanti_devi',
    name: 'Shanti Devi',
    wann: 'Delhi, 1926 bis 1987',
    kurz: 'Ein Mädchen in Delhi spricht von ihrem Mann in Mathura.',
    erzaehlt:
        'Shanti Devi kommt am 11. Dezember 1926 in Delhi zur Welt. Als kleines '
        'Kind erzählt sie von einem anderen Zuhause: Sie habe in Mathura '
        'gelebt, dort einen Mann gehabt und sei nach der Geburt eines Kindes '
        'gestorben.\n\n'
        'Sie nennt schließlich einen Namen: Kedar Nath Chaubey. Den Mann gibt '
        'es. Seine Frau Lugdi ist am 4. Oktober 1925 gestorben, mit 23 '
        'Jahren. Als er das Kind besucht und noch zweifelt, spricht sie mit '
        'ihm unter vier Augen über Dinge aus der Ehe. Danach ist er '
        'überzeugt.\n\n'
        'Am 24. November 1935 fährt eine Gruppe angesehener Leute mit dem '
        'Mädchen nach Mathura. Die Begleiter berichten, sie habe Verwandte und '
        'Orte erkannt. Shanti Devi heiratet in ihrem Leben nie.',
    offiziell:
        'Der Bericht der Begleitgruppe erschien 1936 und umfasst 26 Seiten. '
        'Sie kam zu dem Schluss, Lugdi sei in Shanti Devi wiedergeboren. Ian '
        'Stevenson zählte später mindestens 24 Aussagen, die zum Leben der '
        'Lugdi passen.\n\n'
        'Der Skeptiker Bal Chand Nahata befragte sie ebenfalls. Sein Urteil: '
        'Das vorliegende Material erlaube nicht den Schluss, dass sie '
        'Erinnerungen an ein früheres Leben habe. Der Philosoph Indra Sen '
        'widersprach ihm 1938. Vieles wurde erst aufgeschrieben, als die '
        'Familien sich schon kannten.',
    offen: [
      'Was genau sagte das Kind, bevor jemand aus Mathura kam?',
      'Konnte sie über Reisende etwas gehört haben? Die Städte liegen nicht '
          'weit auseinander.',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Shanti Devi',
          '${_psi}shanti-devi-reincarnation-case/'),
    ],
  ),
  LebensFall(
    id: 'james_leininger',
    name: 'James Leininger',
    wann: 'USA, geboren 1998',
    kurz: 'Ein Zweijähriger träumt vom Absturz eines Kampfflugzeugs.',
    erzaehlt:
        'James wird am 10. April 1998 geboren. Mit etwa zwei Jahren hat er '
        'Nacht für Nacht denselben Albtraum: Ein Flugzeug brennt, ein Mann '
        'kommt nicht heraus. Seine Eltern erzählen, er habe das Flugzeug eine '
        'Corsair genannt, das Schiff „Natoma“ und einen Freund Jack Larsen.\n\n'
        'Der Vater sucht jahrelang. Er findet den Flugzeugträger Natoma Bay '
        'und den Piloten James Huston Jr., der im März 1945 mit 21 Jahren bei '
        'Iwo Jima abgeschossen wurde. Hustons Schwester Anne lernt den Jungen '
        'kennen und glaubt schließlich, dass er ihr Bruder ist. James sagt '
        'später, die Albträume hätten nach einem Abschied an der Absturzstelle '
        'aufgehört.',
    offiziell:
        'Paul Kurtz, der Gründer einer Vereinigung von Skeptikern, nannte die '
        'Geschichte ein Märchen, das die Eltern sich selbst gebaut hätten. '
        'Andere weisen darauf hin, dass der Junge früh ein Flugzeugmuseum '
        'besuchte, in dem eine Corsair stand. Huston flog beim Absturz keine '
        'Corsair, sondern eine FM-2 Wildcat.\n\n'
        'Der Philosoph Michael Sudduth veröffentlichte 2021 eine lange Kritik. '
        'Er hält die Reihenfolge der Ereignisse für falsch dargestellt. Der '
        'Psychiater Jim Tucker antwortete 2022: Filmaufnahmen und datierte '
        'Suchergebnisse zeigten, dass wichtige Aussagen vor der Entdeckung '
        'Hustons gemacht wurden.',
    offen: [
      'Wie viel hat der Junge beim Museumsbesuch aufgenommen?',
      'Welche Aussagen sind sicher vor der Suche festgehalten worden?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: James Leininger',
          '${_psi}james-leininger-reincarnation-case/'),
    ],
  ),
  LebensFall(
    id: 'pollock',
    name: 'Die Pollock-Zwillinge',
    wann: 'England, 1957 und 1958',
    kurz: 'Zwei Schwestern sterben. Ein Jahr später kommen Zwillinge.',
    erzaehlt: 'Am 7. Mai 1957 überfährt ein Auto in Hexham die Schwestern '
        'Joanna, elf, und Jacqueline, sechs. Am 4. Oktober 1958 bringt ihre '
        'Mutter Zwillinge zur Welt: Gillian und Jennifer.\n\n'
        'Jennifer hat ein Mal an der Taille wie Jacqueline und eine Linie auf '
        'der Stirn, wo Jacqueline eine Narbe hatte. Die Eltern berichten, die '
        'Kleinen hätten Spielzeug der toten Schwestern erkannt und Orte, an '
        'denen sie nie waren. Einmal, als in einer Gasse ein Motor ansprang, '
        'klammerten sie sich aneinander und schrien, das Auto komme.\n\n'
        'Später erinnern sich die beiden an nichts mehr. Erst 1981 sieht '
        'Gillian vor dem inneren Auge ein Haus mit Garten. Es passt zu dem, in '
        'dem die Familie vor ihrer Geburt gewohnt hatte.',
    offiziell:
        'Der Autor Ian Wilson nennt den Fall schwach belegt: Die einzigen '
        'Zeugen sind die Eltern, und der Vater glaubte schon vor dem Unglück '
        'fest an Wiedergeburt. Weil es dieselbe Familie ist, konnten die '
        'Mädchen vieles über ihre Schwestern auf ganz normalem Weg erfahren.',
    offen: [
      'Kann ein Muttermal wirklich an eine Verletzung erinnern oder findet '
          'man bei genauer Suche immer eine Ähnlichkeit?',
      'Was erzählten Eltern und Brüder am Tisch, ohne es zu merken?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Pollock Twins',
          '${_psi}pollock-twins-reincarnation-case/'),
    ],
  ),
  LebensFall(
    id: 'imad_elawar',
    name: 'Imad Elawar',
    wann: 'Libanon, geboren 1958',
    kurz: 'Der Forscher schreibt alles auf, bevor er das Dorf kennt.',
    erzaehlt:
        'Imad gehört zu einer drusischen Familie. Für Drusen ist Wiedergeburt '
        'selbstverständlich. Seine ersten Worte sind nach Angaben der Familie '
        '„Jamileh“ und „Mahmoud“. Er spricht von einem Leben im Dorf Khriby, '
        'von einem gelben Auto, von Gewehren und davon, wie froh er sei, '
        'wieder laufen zu können.\n\n'
        'Ian Stevenson kommt zufällig dazu, bevor jemand nachgeforscht hat. Er '
        'notiert die Aussagen und fährt dann mit dem Jungen in das Dorf. Dort '
        'passt das meiste zu Ibrahim Bouhamzy, der 1949 gestorben war und '
        'am Ende nicht mehr laufen konnte. Jamileh war seine Geliebte.',
    offiziell: 'Von 47 Angaben, die vor der ersten Fahrt nach Khriby notiert '
        'wurden, stimmten laut Stevenson alle bis auf drei. Kritiker sehen ein '
        'Problem: Die Familie hatte etwas anderes erwartet, nämlich einen '
        'Mahmoud, den ein Lastwagen überfuhr. Diesen Unfall erlitt aber ein '
        'Verwandter namens Said. Erst nachträglich wurde ausgesucht, zu wem '
        'die Sätze am besten passen.',
    offen: [
      'Wie viele Menschen im Dorf hätten ebenso gut gepasst?',
      'Hat das Kind selbst etwas verwechselt oder haben die Eltern falsch '
          'gedeutet, was es sagte?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Imad Elawar',
          '${_psi}imad-elawar-reincarnation-case/'),
    ],
  ),
  LebensFall(
    id: 'bishen_chand',
    name: 'Bishen Chand Kapoor',
    wann: 'Indien, geboren 1921',
    kurz: 'Ein Anwalt hält 21 Aussagen fest, dann wird geprüft.',
    erzaehlt:
        'Bishen Chand wird am 7. Februar 1921 in Bareilly geboren. Er erzählt '
        'von einem reichen Leben in Pilibhit und beschwert sich über das '
        'einfache Essen zu Hause. Sein früheres Ich beschreibt er als '
        'verwöhnten jungen Mann.\n\n'
        'Der Anwalt K. K. N. Sahay hört davon. Er schreibt 1926 erst 21 '
        'Aussagen des Jungen auf und fährt dann mit ihm nach Pilibhit. Dort '
        'erkennt man Laxmi Narain wieder, der am 15. Dezember 1918 gestorben '
        'war. Der Junge soll sogar gezeigt haben, wo dessen Vater Goldmünzen '
        'versteckt hatte.',
    offiziell:
        'Der Fall gilt unter Forschern als einer der besseren, weil die Liste '
        'vor der Prüfung geschrieben wurde. Er stammt aber aus einer Familie '
        'und einer Zeit, in der Wiedergeburt fest zum Glauben gehörte. '
        'Allgemein sagen Kritiker zu solchen Fällen: Wo man daran glaubt, wird '
        'ein Kind eher gefragt, gelobt und verstanden, wie es passt.',
    offen: [
      'Bareilly und Pilibhit liegen nahe beieinander. Kannte in der Familie '
          'jemand die Geschichte des reichen Hauses?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Bishen Chand Kapoor',
          '${_psi}bishen-chand-kapoor-reincarnation-case/'),
      AktenQuelle('Psi Encyclopedia: Kritik an Wiedergeburtsfällen',
          '${_psi}criticisms-reincarnation-case-studies/'),
    ],
  ),
  LebensFall(
    id: 'dorothy_eady',
    name: 'Dorothy Eady, genannt Omm Sety',
    wann: 'London und Abydos, 1904 bis 1981',
    kurz: 'Eine Londonerin zieht zu dem Tempel, den sie Zuhause nennt.',
    erzaehlt:
        'Dorothy Eady wird am 16. Januar 1904 in London geboren. Mit drei '
        'Jahren stürzt sie eine Treppe hinunter. Danach, erzählt sie, wollte '
        'sie immer nur „nach Hause“. Als sie ein Foto vom Tempel des Sethos '
        'sieht, ist sie sicher: Das ist mein Zuhause. Nur der Garten fehle.\n\n'
        'Sie lernt Hieroglyphen, zieht nach Ägypten und arbeitet als '
        'Zeichnerin für die Altertümerverwaltung. Die letzten Jahrzehnte lebt '
        'sie in Abydos neben dem Tempel. Sie glaubt, dort sei sie einst die '
        'Priesterin Bentreshyt gewesen, geliebt von König Sethos dem Ersten. '
        'Sie zeigte, wo der Garten gelegen habe. Bei einer Grabung kamen dort '
        'alte Baumstümpfe zum Vorschein. Sie stirbt am 21. April 1981 in '
        'Abydos.',
    offiziell:
        'Ägyptologen schätzten ihre Arbeit und ihr Wissen über den Tempel. Ihr '
        'Fall wurde aber nie nach festen Regeln untersucht. Der Astronom Carl '
        'Sagan nannte sie eine lebhafte und tatkräftige Frau, die Echtes zur '
        'Ägyptologie beigetragen habe, sah für das frühere Leben aber nur ihre '
        'eigene Erzählung als Beleg. Sie las außerdem von Jugend an alles über '
        'Ägypten.',
    offen: [
      'Was wusste sie vor dem ersten Buch über Ägypten?',
      'Wie viel macht ein ganzes Leben voller Hingabe aus?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Dorothy Eady (Omm Sety)',
          '${_psi}dorothy-eadyomm-sety-reincarnation-case/'),
      AktenQuelle('Wikipedia: Dorothy Eady', '${_wiki}Dorothy_Eady'),
    ],
  ),
  LebensFall(
    id: 'bridey_murphy',
    name: 'Bridey Murphy',
    wann: 'USA, 1952 bis 1956',
    kurz: 'Eine Hausfrau spricht unter Hypnose als Irin.',
    erzaehlt:
        'Der Geschäftsmann Morey Bernstein versetzt ab November 1952 die junge '
        'Virginia Tighe in Hypnose. Er bittet sie, weiter zurückzugehen als '
        'bis zur Geburt. Sie beginnt mit irischem Klang zu sprechen: Sie heiße '
        'Bridey Murphy, geboren 1798 in Cork, gestorben 1864 in Belfast.\n\n'
        'Sie singt Lieder, nennt Läden, Münzen und Gebräuche. Das Buch dazu '
        'erscheint im Januar 1956 und löst eine Welle aus. Der Reporter '
        'William Barker findet in Irland einiges bestätigt, darunter zwei '
        'Lebensmittelhändler, die sie genannt hatte, und eine Münze, die nur '
        'von 1797 bis 1850 im Umlauf war.',
    offiziell:
        'Für Geburt, Hochzeit und Tod einer solchen Bridey fand niemand einen '
        'Eintrag. Eine Zeitung aus Chicago schrieb, in Virginias Kindheit habe '
        'gegenüber eine Frau mit irischer Familie gewohnt, Bridie Murphey '
        'Corkell. Die Erklärung der Kritiker heißt Kryptomnesie: Man hat etwas '
        'als Kind gehört, vergessen und hält es später für eine Erinnerung.\n\n'
        'Der Philosoph C. J. Ducasse hielt dagegen, auch diese Zeitung habe '
        'nicht sauber gearbeitet. Die Nachbarin war die Mutter ihres eigenen '
        'Redakteurs und wollte mit anderen Reportern nicht sprechen.',
    offen: [
      'Woher kannte Virginia Einzelheiten, die Fachleute erst nachschlagen '
          'mussten?',
      'Reicht ein erfundener Lebenslauf, wenn er aus echten Bruchstücken '
          'gebaut ist?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Bridey Murphy',
          '${_psi}bridey-murphy-reincarnation-case/'),
      AktenQuelle('The Skeptic’s Dictionary: Bridey Murphy',
          'https://www.skepdic.com/bridey.html'),
    ],
  ),
  LebensFall(
    id: 'swarnlata',
    name: 'Swarnlata Mishra',
    wann: 'Indien, geboren 1948',
    kurz: 'Der Bruder kommt unangemeldet und sagt nicht, wer er ist.',
    erzaehlt:
        'Swarnlata wird am 2. März 1948 geboren. Auf einer Fahrt bei Katni '
        'bittet sie, zu „ihrem“ Haus abzubiegen. Zu Hause beschreibt sie es, '
        'dazu Lieder und Tänze, die niemand ihr beigebracht hat.\n\n'
        'Alles passt zu Biya Pathak, die 1939 gestorben war. Ihr Bruder kommt '
        'zu Besuch, ohne sich vorzustellen. Sie sagt zuerst einen falschen '
        'Vornamen, erkennt ihn aber als jüngeren Bruder und nennt ihn „Babu“, '
        'wie Biya es tat. Dem Witwer sagt sie, er habe Geld aus ihrer '
        'Schatulle genommen. Er gibt es zu. Das wussten nur die beiden.',
    offiziell:
        'Untersucht wurde der Fall 1959 von H. N. Banerjee und 1961 von Ian '
        'Stevenson, also Jahre nach den ersten Äußerungen. Sie irrte sich '
        'mehrmals bei Namen. Den eigenen früheren Vornamen gab sie erst als '
        'Kamlesh an, dann als Biya, und erklärte das mit einem weiteren Leben '
        'dazwischen. Auch bei der Summe in der Schatulle nannten sie und der '
        'Witwer verschiedene Zahlen.',
    offen: [
      'Wiegen seltene Treffer schwerer als falsche Namen?',
      'Hatten die Familien vorher gemeinsame Bekannte?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Swarnlata Mishra',
          '${_psi}swarnlata-mishra-reincarnation-case/'),
    ],
  ),
  LebensFall(
    id: 'ryan_hammons',
    name: 'Ryan Hammons',
    wann: 'USA, geboren 2004',
    kurz: 'Ein Junge zeigt in einem alten Filmbuch auf einen Statisten.',
    erzaehlt:
        'Mit vier Jahren will Ryan aus Oklahoma nach Hause, nach Hollywood. '
        'Er erzählt vom Tanzen in New York, von einem großen Haus und von '
        'Schiffsreisen. Seine Mutter holt Bücher. Auf einem Bild aus dem Film '
        '„Night After Night“ von 1932 zeigt er auf einen Mann am Rand: Das '
        'bin ich.\n\n'
        'Der Mann ist Marty Martyn, Statist, später Agent, gestorben am 25. '
        'Dezember 1964. Ryan sagt, er sei mit 61 gestorben. Auf dem Totenschein '
        'passt das nicht. Erst weitere Papiere zeigen, dass der Totenschein '
        'falsch war und Ryan recht hatte.',
    offiziell:
        'Die Mutter schrieb 230 Aussagen auf. Bestätigt wurden 55, etwa ein '
        'Viertel. 15 sind falsch oder unwahrscheinlich, die meisten übrigen '
        'lassen sich nicht prüfen. Zuerst hatte ein Fernsehteam einen ganz '
        'anderen Mann gefunden, und auch zu ihm schien manches zu passen. '
        'Kritiker sehen darin ein Zeichen, wie leicht viele Aussagen auf '
        'irgendjemanden zutreffen.',
    offen: [
      'Wie viele Treffer hätte man durch Zufall, wenn man lange genug sucht?',
      'Wie kam ein Kind auf 61, wenn der Totenschein etwas anderes sagt?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Ryan Hammons',
          '${_psi}ryan-hammons-reincarnation-case/'),
      AktenQuelle(
          'Universität von Virginia: Kinder mit Erinnerungen',
          'https://med.virginia.edu/perceptual-studies/our-research/'
              'children-who-report-memories-of-previous-lives/'),
    ],
  ),
  LebensFall(
    id: 'uttara',
    name: 'Uttara Huddar und Sharada',
    wann: 'Indien, ab 1974',
    kurz: 'Eine Frau spricht plötzlich eine Sprache aus alter Zeit.',
    erzaehlt:
        'Uttara Huddar, geboren 1941 in Nagpur, arbeitet und lebt '
        'unverheiratet. Mit 32 Jahren verändert sie sich tageweise. Sie heißt '
        'dann Sharada, kleidet sich wie eine verheiratete Frau aus Bengalen '
        'und geht barfuß aus dem Haus. Sie spricht ein altes Bengalisch.\n\n'
        'Sie nennt ihren Vater, Brüder und Onkel. In Bengalen findet sich der '
        'Stammbaum einer Familie Chattopadhaya, in dem diese Männer stehen.',
    offiziell:
        'Uttara hatte früher etwas Bengalisch gelernt. Die Sprachforscherin '
        'Sarah Thomason bemängelt, dass Stevenson den Fachleuten glaubte, die '
        'das Bengalisch erstaunlich fanden, und nicht denen, die es stockend '
        'und unnatürlich fanden. Andere deuten den Fall als seelische '
        'Spaltung, bei der ein Mensch zeitweise eine zweite Person wird.',
    offen: [
      'Wie viel Bengalisch konnte Uttara vorher wirklich?',
      'Warum stehen im Stammbaum nur Männer und keine Sharada?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Uttara Huddar/Sharada',
          '${_psi}uttara-huddarsharada-reincarnation-case/'),
    ],
  ),
  LebensFall(
    id: 'titu_singh',
    name: 'Titu Singh',
    wann: 'Indien, geboren um 1983',
    kurz: 'Ein Junge sagt, er sei Händler in Agra und erschossen worden.',
    erzaehlt: 'In einem Dorf bei Agra erzählt der kleine Titu, er heiße Suresh '
        'Verma und habe ein Radiogeschäft. Seine Frau trage schöne Saris, und '
        'er sei früher mit dem Auto gefahren. Sein älterer Bruder fährt nach '
        'Agra und findet den Laden. Suresh Verma war am 28. August 1983 '
        'erschossen worden.\n\n'
        'Als die Familie ins Dorf kommt, erkennt der Junge die Witwe, die '
        'Eltern und zwei Brüder. In Agra führt man ihn zur Probe erst in einen '
        'falschen Laden. Er lässt sich nicht täuschen.',
    offiziell:
        'Die Psychologin Antonia Mills untersuchte den Fall 1989. Sie zählte '
        '15 zutreffende Aussagen, bevor sich die Familien trafen, und 31 '
        'danach. Titus Geburtstag ist unsicher. Es ist möglich, dass er schon '
        'geboren war, als Suresh starb. Gegner fragen außerdem, was in einem '
        'Dorf bei Agra über einen Mord in der Stadt geredet wurde.',
    offen: [
      'Wann genau wurde Titu geboren?',
      'Was hatte seine Familie über den Mord gehört?',
    ],
    quellen: [
      AktenQuelle('Psi Encyclopedia: Toran (Titu) Singh',
          '${_psi}toran-titu-singh-reincarnation-case/'),
    ],
  ),
  LebensFall(
    id: 'barbro_karlen',
    name: 'Barbro Karlén',
    wann: 'Schweden, 1954 bis 2022',
    kurz: 'Eine Dichterin sagt, sie sei Anne Frank gewesen.',
    erzaehlt:
        'Barbro Karlén wird am 24. Mai 1954 geboren. Mit zwölf Jahren '
        'erscheint ihr erstes Buch. Sie erzählt, sie habe schon mit zwei '
        'Jahren ihrer Mutter gesagt, sie heiße nicht Barbro, sondern Anne. Mit '
        'zehn Jahren sei sie mit den Eltern in Amsterdam gewesen und habe ohne Hilfe den Weg zum '
        'Anne-Frank-Haus gefunden.\n\n'
        'Jahrzehnte später schreibt sie darüber das Buch „Und die Wölfe '
        'heulten“. Sie berichtet, Buddy Elias, der Cousin von Anne Frank, habe '
        'sie nach einer Begegnung unterstützt.',
    offiziell:
        'Eine unabhängige Untersuchung ist nicht bekannt. Alles beruht auf '
        'ihrer eigenen Erzählung, aufgeschrieben lange nach der Kindheit. Anne '
        'Franks Tagebuch und ihr Haus waren damals schon weltberühmt. Kritik '
        'kam auch aus Achtung vor den Toten: Viele empfinden es als verletzend, '
        'wenn jemand das Schicksal eines ermordeten Kindes für sich '
        'beansprucht.',
    offen: [
      'Gibt es jemanden außerhalb der Familie, der die Sätze des Kindes '
          'bezeugt?',
      'Wo endet die eigene Überzeugung und wo beginnt die Verantwortung '
          'gegenüber anderen?',
    ],
    quellen: [
      AktenQuelle('Wikipedia: Barbro Karlén', '${_wiki}Barbro_Karl%C3%A9n'),
      AktenQuelle('Psi Encyclopedia: Berühmte frühere Leben',
          '${_psi}famous-past-life-claims/'),
    ],
  ),
  LebensFall(
    id: 'jane_evans',
    name: 'Jane Evans und die Bloxham-Bänder',
    wann: 'Wales, 1971 bis 1976',
    kurz: 'Hypnose, ein Tonband und eine Krypta, die man erst später fand.',
    erzaehlt:
        'Der Hypnotiseur Arnall Bloxham nimmt Sitzungen auf Tonband auf. Eine '
        'Frau, die man Jane Evans nennt, erzählt unter Hypnose mehrere Leben: '
        'als Livonia im römischen York, als Dienerin Alison bei dem Kaufmann '
        'Jacques Coeur und als Jüdin Rebecca, die 1189 in York in der Krypta '
        'einer Kirche Schutz sucht.\n\n'
        'Die BBC zeigt 1976 einen Film darüber. Kurz zuvor hatte man bei '
        'Bauarbeiten unter einer Kirche in York einen Raum entdeckt, der wie '
        'eine Krypta aussah. Viele hielten das für den Beweis.',
    offiziell:
        'Der Autor Melvin Harris ging den Quellen nach. Das Leben der Livonia '
        'steht bis in Einzelheiten in einem Roman von Louis de Wohl aus dem '
        'Jahr 1947, auch mit Personen, die der Dichter erfunden hatte. Bei '
        'Rebecca passen Einzelheiten nicht in die Zeit. Jane Evans muss das '
        'nicht vorgetäuscht haben: Unter Hypnose kann Gelesenes wie Erlebtes '
        'auftauchen.',
    offen: [
      'Warum fühlt sich etwas Gelesenes so echt an, dass man darin weint?',
    ],
    quellen: [
      AktenQuelle(
          'The Skeptic: Many Happy Returns (Melvin Harris)',
          'https://www.skeptic.org.uk/1990/11/from-the-archive-many-happy-'
              'returns-are-past-life-regressions-evidence-for-reincarnation/'),
      AktenQuelle('The Skeptic’s Dictionary: Bloxham-Bänder',
          'https://www.skepdic.com/bloxham.html'),
    ],
  ),
];

/// About the two researchers and about regression itself.
const lebensForschung = '''
Ian Stevenson war Psychiater an der Universität von Virginia. Über Jahrzehnte sammelte er mit Helfern rund 3000 Berichte von Kindern, die von einem früheren Leben sprachen. Sein bekanntestes Buch erschien 1966. Er selbst schrieb, seine Belege seien nicht fehlerfrei und zwängen niemanden zu glauben.

Jim Tucker führt die Arbeit dort weiter. Kritiker sagen, die Forscher hätten zu sehr nach Bestätigung gesucht und in Gegenden, in denen man ohnehin an Wiedergeburt glaubt.

Rückführungen unter Hypnose sind etwas anderes als solche Kinder. Viele Fachleute halten die Bilder für Fantasie, gemischt mit vergessenem Wissen. Als Weg zu dir selbst können sie trotzdem etwas zeigen: was dich beschäftigt, was du fürchtest und wonach du dich sehnst.''';

const lebensForschungQuellen = [
  AktenQuelle('Wikipedia: Ian Stevenson', '${_wiki}Ian_Stevenson'),
  AktenQuelle('Wikipedia: Jim B. Tucker', '${_wiki}Jim_B._Tucker'),
  AktenQuelle('Psi Encyclopedia: Rückführung', '${_psi}past-life-regression/'),
  AktenQuelle('The Skeptic’s Dictionary: Past-life regression',
      'https://www.skepdic.com/pastlife.html'),
];
