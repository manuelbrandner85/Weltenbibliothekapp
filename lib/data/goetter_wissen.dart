// What is told about each deity of the oracle: origin, a story, signs and
// feasts, and the family ties for the family tree. Names as in the chat.

class GottWissen {
  const GottWissen({
    required this.kultur,
    required this.herkunft,
    required this.sage,
    required this.zeichen,
    required this.feste,
    required this.url,
  });

  final String kultur;
  final String herkunft;
  final String sage;
  final String zeichen;
  final String feste;
  final String url;
}

/// One person in a family tree. Children follow from the parents of others.
class GottKnoten {
  const GottKnoten(this.familie, this.eltern, this.partner, [this.wer = '']);

  final String familie;
  final List<String> eltern;
  final List<String> partner;

  /// Who this is, for those without an entry in [goetterWissen].
  final String wer;
}

const goetterFamilien = ['Griechisch', 'Nordisch', 'Ägyptisch'];

List<String> kinderVon(String name) => [
      for (final e in goetterBaum.entries)
        if (e.value.eltern.contains(name)) e.key,
    ];

List<String> geschwisterVon(String name) {
  final eltern = goetterBaum[name]?.eltern ?? const [];
  return [
    for (final e in goetterBaum.entries)
      if (e.key != name && e.value.eltern.any(eltern.contains)) e.key,
  ];
}

const goetterWissen = <String, GottWissen>{
  'Zeus': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Zeus ist der Himmels- und Wettergott der Griechen. Sein Name geht '
        'auf ein sehr altes Wort für den hellen Himmel zurück, das auch im '
        'römischen Jupiter steckt. Auf Tontafeln der mykenischen Zeit steht '
        'er schon rund 1200 Jahre vor Christus.',
    sage:
        'Hesiod erzählt, dass Kronos seine Kinder verschlang, weil eines ihn '
        'stürzen sollte. Rhea versteckte Zeus auf Kreta und gab Kronos einen '
        'Stein in Windeln. Als Zeus erwachsen war, musste Kronos die '
        'Geschwister wieder hergeben. Nach zehn Jahren Krieg gegen die '
        'Titanen wurde Zeus der Herrscher des Himmels.',
    zeichen:
        'Blitz, Adler, Zepter und Eiche. Im Rauschen der Eichen von Dodona '
        'hörten Priester seine Antworten.',
    feste: 'Ihm zu Ehren fanden alle vier Jahre die Olympischen Spiele statt.',
    url: 'https://de.wikipedia.org/wiki/Zeus',
  ),
  'Hera': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Hera ist die Königin des Olymp und die Göttin der Ehe. Ihre großen '
        'Heiligtümer standen in Argos und auf Samos. Einer der ältesten '
        'Tempel in Olympia gehörte ihr.',
    sage:
        'Zeus hatte viele Geliebte, und Hera verfolgte sie und ihre Kinder. '
        'Dem kleinen Herakles schickte sie zwei Schlangen in die Wiege, doch '
        'das Kind erwürgte sie. Am Ende versöhnte sie sich mit ihm und gab '
        'ihm ihre Tochter Hebe zur Frau.',
    zeichen:
        'Pfau, Krone, Granatapfel und Kuh. Homer nennt sie kuhäugig, was '
        'damals ein Lob für große Augen war.',
    feste: 'Bei den Heraia in Olympia liefen junge Frauen um die Wette.',
    url: 'https://de.wikipedia.org/wiki/Hera',
  ),
  'Poseidon': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Poseidon herrscht über das Meer, über Erdbeben und Pferde. In '
        'mykenischer Zeit war er in Pylos einer der wichtigsten Götter. Hoch '
        'über dem Meer steht am Kap Sunion noch heute die Ruine seines '
        'Tempels.',
    sage:
        'Mit Athene stritt er um die Stadt Athen. Er stieß den Dreizack in '
        'den Fels, und Salzwasser sprudelte hervor. Athene pflanzte einen '
        'Ölbaum, und ihre Gabe gewann. In der Odyssee verfolgt er Odysseus, '
        'weil der seinen Sohn Polyphem geblendet hat.',
    zeichen: 'Dreizack, Pferd, Delfin und Stier.',
    feste:
        'Die Isthmischen Spiele bei Korinth fanden alle zwei Jahre ihm zu '
        'Ehren statt.',
    url: 'https://de.wikipedia.org/wiki/Poseidon',
  ),
  'Demeter': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Demeter schenkt das Korn und lässt die Felder wachsen. Ihr '
        'wichtigster Ort war Eleusis bei Athen. Was dort in den Mysterien '
        'geschah, durfte niemand verraten, und so wissen wir es bis heute '
        'nicht genau.',
    sage:
        'Hades entführte ihre Tochter Persephone in die Unterwelt. Demeter '
        'suchte sie mit Fackeln, und aus Kummer ließ sie nichts mehr '
        'wachsen. Zeus musste nachgeben. Seitdem lebt Persephone einen Teil '
        'des Jahres unten und den anderen bei ihrer Mutter.',
    zeichen: 'Ähren, Fackel, Mohn und Schwein.',
    feste:
        'Die Mysterien von Eleusis im Herbst und die Thesmophorien, ein Fest '
        'nur für Frauen.',
    url: 'https://de.wikipedia.org/wiki/Demeter',
  ),
  'Apollon': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Apollon ist der Gott der Musik, der Weissagung und der Heilung. '
        'Zugleich schickt er mit seinen Pfeilen die Pest. Erst in späterer '
        'Zeit setzte man ihn mit der Sonne gleich.',
    sage:
        'Auf der Insel Delos kam er zusammen mit Artemis zur Welt. In Delphi '
        'tötete er den Drachen Python und übernahm dort das Orakel. Als die '
        'Nymphe Daphne vor ihm floh, verwandelte sie sich in einen '
        'Lorbeerbaum. Seitdem trägt er einen Lorbeerkranz.',
    zeichen: 'Lyra, Lorbeer, Bogen und Rabe.',
    feste:
        'Die Pythischen Spiele in Delphi mit Musik und Wettkämpfen fanden '
        'alle vier Jahre statt.',
    url: 'https://de.wikipedia.org/wiki/Apollon',
  ),
  'Artemis': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Artemis streift durch die Wildnis, beschützt junge Tiere und hilft '
        'Frauen bei der Geburt. In Ephesos stand ihr Tempel, der zu den '
        'sieben Weltwundern zählte.',
    sage:
        'Der Jäger Aktaion überraschte sie beim Bad. Sie verwandelte ihn in '
        'einen Hirsch, und seine eigenen Hunde erkannten ihn nicht mehr und '
        'töteten ihn. Ovid erzählt die Geschichte in den Metamorphosen.',
    zeichen: 'Bogen, Hirschkuh, Bär und Mondsichel.',
    feste: 'In Brauron bei Athen dienten ihr Mädchen, die man Bärinnen nannte.',
    url: 'https://de.wikipedia.org/wiki/Artemis',
  ),
  'Ares': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Ares steht für den Krieg als Rausch und Blutvergießen. Die Griechen '
        'schätzten ihn wenig und bauten ihm nur selten Tempel. Als Mars war '
        'er bei den Römern viel angesehener und galt als Vater von Romulus '
        'und Remus.',
    sage:
        'In der Ilias verwundet ihn der Mensch Diomedes mit Athenes Hilfe. '
        'Ares brüllt wie zehntausend Männer und flieht zum Olymp. Zeus sagt '
        'ihm dort, dass er ihm unter allen Göttern der verhassteste sei.',
    zeichen: 'Helm, Speer, Schild, Hund und Geier.',
    feste:
        'Ein großes gemeinsames Fest ist nicht überliefert. Der '
        'Gerichtshügel Areopag in Athen trägt seinen Namen.',
    url: 'https://de.wikipedia.org/wiki/Ares',
  ),
  'Aphrodite': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Aphrodite ist die Göttin der Liebe und Schönheit. Ihr Kult kam '
        'wahrscheinlich über Zypern aus dem Nahen Osten, wo man Ischtar und '
        'Astarte verehrte. In Paphos auf Zypern lag ihr berühmtestes '
        'Heiligtum.',
    sage:
        'Hesiod erzählt, dass sie aus dem Schaum des Meeres stieg. Homer '
        'nennt sie dagegen Tochter von Zeus und Dione. Dem Prinzen Paris '
        'versprach sie die schönste Frau der Welt, wenn er ihr den goldenen '
        'Apfel gibt. Das war Helena, und so begann der Krieg um Troja.',
    zeichen: 'Taube, Muschel, Rose, Myrte und Apfel.',
    feste: 'Die Aphrodisia feierte man an vielen Orten, besonders auf Zypern.',
    url: 'https://de.wikipedia.org/wiki/Aphrodite',
  ),
  'Hephaistos': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Hephaistos ist der Schmied der Götter. Seine Heimat war die Insel '
        'Lemnos. In Athen steht sein Tempel noch fast vollständig über der '
        'alten Agora.',
    sage:
        'Er kam lahm zur Welt, und Hera warf ihn vom Olymp. Zur Rache '
        'schenkte er ihr einen goldenen Thron, der sie festhielt. Erst als '
        'Dionysos ihn betrunken machte, kehrte er heim und löste die '
        'Fesseln. Auch die Waffen des Achilleus kamen aus seiner Werkstatt.',
    zeichen: 'Hammer, Zange, Amboss und Esel.',
    feste:
        'Bei den Hephaistien in Athen liefen Gruppen mit Fackeln um die '
        'Wette.',
    url: 'https://de.wikipedia.org/wiki/Hephaistos',
  ),
  'Athene': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Athene ist die Göttin der Klugheit, des Handwerks und der '
        'überlegten Kriegsführung. Auf der Akropolis war ihr der Parthenon '
        'geweiht. Darin stand ein etwa zwölf Meter hohes Bild aus Gold und '
        'Elfenbein.',
    sage:
        'Zeus verschluckte ihre Mutter Metis, weil ein Kind von ihr ihn '
        'übertreffen sollte. Später bekam er furchtbare Kopfschmerzen. Als '
        'Hephaistos ihm den Schädel spaltete, sprang Athene in voller '
        'Rüstung heraus.',
    zeichen: 'Eule, Ölbaum, Helm und Schild mit dem Haupt der Medusa.',
    feste:
        'Bei den Panathenäen brachte ihr die Stadt Athen ein neu gewebtes '
        'Gewand.',
    url: 'https://de.wikipedia.org/wiki/Athene',
  ),
  'Hermes': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Hermes überbringt die Botschaften der Götter und begleitet die '
        'Toten in die Unterwelt. Er beschützt Reisende, Händler, Hirten und '
        'auch Diebe. An Straßen und Haustüren standen Steinpfeiler mit '
        'seinem Kopf.',
    sage:
        'Am Tag seiner Geburt baute er aus einem Schildkrötenpanzer die '
        'erste Lyra. Am Abend stahl er Apollons Rinder und trieb sie '
        'rückwärts, damit die Spuren täuschen. Als Apollon ihn fand, '
        'schenkte er ihm die Lyra, und die beiden wurden Freunde.',
    zeichen:
        'Flügelschuhe, Reisehut, Heroldsstab mit zwei Schlangen und '
        'Schildkröte.',
    feste: 'Bei den Hermaia maßen sich Jungen in den Sportschulen.',
    url: 'https://de.wikipedia.org/wiki/Hermes',
  ),
  'Dionysos': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Dionysos bringt den Wein, den Rausch und das Theater. Lange hielt '
        'man ihn für einen späten Gott aus der Fremde. Dann fand man seinen '
        'Namen auf mykenischen Tontafeln, er war also schon früh dabei.',
    sage:
        'Seine Mutter Semele wollte Zeus in seiner wahren Gestalt sehen und '
        'verbrannte. Zeus nähte das ungeborene Kind in seinen Schenkel und '
        'trug es aus. Als Seeräuber Dionysos entführten, ließ er Weinranken '
        'am Mast wachsen und verwandelte sie in Delfine.',
    zeichen: 'Weinrebe, Efeu, Panther und der Thyrsos, ein Stab mit Pinienzapfen.',
    feste:
        'Bei den Großen Dionysien in Athen wurden die ersten Tragödien '
        'aufgeführt.',
    url: 'https://de.wikipedia.org/wiki/Dionysos',
  ),
  'Hekate': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Hekate steht an Wegkreuzungen, an der Schwelle und bei den Toten. '
        'Ihr Kult stammt vermutlich aus Karien in der heutigen Türkei. '
        'Hesiod lobt sie noch als freundliche Göttin, erst später wurde sie '
        'die Herrin der Zauberei.',
    sage:
        'Sie hörte den Schrei der Persephone, als Hades sie raubte. Mit '
        'Fackeln in den Händen ging sie zu Demeter und half ihr bei der '
        'Suche. Seitdem begleitet sie Persephone.',
    zeichen:
        'Fackeln, Schlüssel, Hunde und drei Gestalten, die in drei '
        'Richtungen blicken.',
    feste:
        'Am Ende des Monats stellten die Leute ihr Speisen an die '
        'Wegkreuzung.',
    url: 'https://de.wikipedia.org/wiki/Hekate',
  ),
  'Persephone': GottWissen(
    kultur: 'Griechisch',
    herkunft:
        'Persephone ist die Königin der Unterwelt und zugleich das Mädchen '
        'des Frühlings. Viele nannten sie nur Kore, das heißt Mädchen. In '
        'Lokroi in Süditalien fand man hunderte Tontäfelchen mit Bildern '
        'ihrer Geschichte.',
    sage:
        'Beim Blumenpflücken öffnete sich die Erde, und Hades nahm sie mit. '
        'Als sie heimkehren durfte, hatte sie unten schon Granatapfelkerne '
        'gegessen. Deshalb muss sie jedes Jahr für einige Monate zu Hades '
        'zurück.',
    zeichen: 'Granatapfel, Ähren, Fackel und Narzisse.',
    feste:
        'Sie gehörte zu den Mysterien von Eleusis, die man jeden Herbst '
        'feierte.',
    url: 'https://de.wikipedia.org/wiki/Persephone',
  ),
  'Isis': GottWissen(
    kultur: 'Ägyptisch',
    herkunft:
        'Isis ist die große Zauberin, Mutter und Schwester unter den Göttern '
        'Ägyptens. Ihr Name bedeutet vermutlich Thron. Von der Insel Philae '
        'aus verbreitete sich ihre Verehrung bis nach Rom und an den Rhein.',
    sage:
        'Seth tötete ihren Mann Osiris und zerstückelte ihn. Isis suchte die '
        'Teile und fügte sie wieder zusammen. Als Vogel empfing sie von ihm '
        'den Sohn Horus, den sie im Schilf des Deltas vor Seth versteckte. '
        'Ausführlich erzählt hat das erst der Grieche Plutarch.',
    zeichen:
        'Thronzeichen auf dem Kopf, Flügel, Kuhhörner mit Sonne und der '
        'Isisknoten.',
    feste:
        'Im Römischen Reich ließ man am 5. März ein Schiff für sie ins Meer, '
        'um die Seefahrt zu eröffnen.',
    url: 'https://de.wikipedia.org/wiki/Isis',
  ),
  'Osiris': GottWissen(
    kultur: 'Ägyptisch',
    herkunft:
        'Osiris herrscht über das Totenreich und lässt zugleich die Saat '
        'keimen. Sein wichtigster Ort war Abydos. Jeder Verstorbene hoffte, '
        'so wie er weiterzuleben.',
    sage:
        'Plutarch erzählt, dass Seth eine prächtige Truhe bauen ließ, in die '
        'nur Osiris passte. Als er sich hineinlegte, schlug Seth den Deckel '
        'zu und warf sie in den Nil. Isis fand ihn, und seitdem richtet '
        'Osiris über die Toten.',
    zeichen:
        'Krummstab, Geißel, hohe Federkrone und grüne Haut für das neue '
        'Leben.',
    feste:
        'Im Monat Choiak formten Priester kleine Figuren aus Erde und Korn '
        'und ließen sie keimen.',
    url: 'https://de.wikipedia.org/wiki/Osiris',
  ),
  'Bastet': GottWissen(
    kultur: 'Ägyptisch',
    herkunft:
        'Bastet war zuerst eine Löwin und wurde später zur Göttin mit dem '
        'Katzenkopf. Sie beschützt das Haus, Frauen und Kinder. Ihre Stadt '
        'war Bubastis im Nildelta.',
    sage:
        'In einer alten Erzählung zieht die zornige Tochter des Sonnengottes '
        'als Löwin in die Wüste. Thoth holt sie mit klugen Geschichten '
        'zurück. Als sie sich beruhigt, wird sie zur sanften Katze.',
    zeichen: 'Katze, Rasselinstrument Sistrum und Salbgefäß.',
    feste:
        'Herodot schreibt, dass Hunderttausende singend auf Booten zu ihrem '
        'Fest nach Bubastis fuhren.',
    url: 'https://de.wikipedia.org/wiki/Bastet',
  ),
  'Thoth': GottWissen(
    kultur: 'Ägyptisch',
    herkunft:
        'Thoth ist der Gott der Schreiber, der Zeitrechnung und des Mondes. '
        'Verehrt wurde er vor allem in Hermopolis. Die Griechen setzten ihn '
        'mit Hermes gleich, daraus entstand die Gestalt des Hermes '
        'Trismegistos.',
    sage:
        'Die Himmelsgöttin Nut durfte an keinem Tag des Jahres gebären. '
        'Thoth gewann beim Brettspiel mit dem Mond genug Licht für fünf neue '
        'Tage. An ihnen kamen Osiris, Horus der Ältere, Seth, Isis und '
        'Nephthys zur Welt. So berichtet es Plutarch.',
    zeichen: 'Ibis, Pavian, Schreibpalette und Mondscheibe.',
    feste:
        'Sein Fest lag im ersten Monat des Jahres, der später seinen Namen '
        'trug.',
    url: 'https://de.wikipedia.org/wiki/Thot',
  ),
  'Maat': GottWissen(
    kultur: 'Ägyptisch',
    herkunft:
        'Maat ist zugleich Göttin und Gedanke. Sie steht für Wahrheit, Recht '
        'und die Ordnung der Welt. Jeder Pharao musste versprechen, nach der '
        'Maat zu regieren.',
    sage:
        'Im Totengericht liegt auf der einen Waagschale das Herz des '
        'Verstorbenen und auf der anderen die Feder der Maat. Ist das Herz '
        'nicht schwerer, darf er weiterleben. Sonst verschlingt ihn ein '
        'Wesen aus Krokodil, Löwe und Nilpferd.',
    zeichen: 'Die Straußenfeder auf dem Kopf.',
    feste:
        'Im Tempel reichte der König den Göttern eine kleine Figur der Maat '
        'als Gabe.',
    url: 'https://de.wikipedia.org/wiki/Maat_(%C3%84gyptische_Mythologie)',
  ),
  'Anubis': GottWissen(
    kultur: 'Ägyptisch',
    herkunft:
        'Anubis ist einer der ältesten Totengötter Ägyptens. Schakale und '
        'wilde Hunde liefen zwischen den Gräbern umher, vielleicht trägt er '
        'deshalb ihren Kopf. Bevor Osiris wichtiger wurde, herrschte er '
        'selbst über die Toten.',
    sage:
        'Als Osiris tot war, wickelte Anubis ihn in Binden und machte so die '
        'erste Mumie. Im Totengericht prüft er, ob die Waage richtig steht. '
        'Plutarch nennt ihn einen Sohn von Osiris und Nephthys, den Isis '
        'aufzog.',
    zeichen: 'Schwarzer Schakal oder Hund, Waage und das Fell am Stab.',
    feste: 'Die Opfergebete in den ältesten Gräbern richten sich oft an ihn.',
    url: 'https://de.wikipedia.org/wiki/Anubis',
  ),
  'Horus': GottWissen(
    kultur: 'Ägyptisch',
    herkunft:
        'Horus ist der Falke, dessen Augen Sonne und Mond sind. Jeder Pharao '
        'galt als lebender Horus. Sein Tempel in Edfu gehört zu den am '
        'besten erhaltenen in Ägypten.',
    sage:
        'Als er erwachsen war, forderte er von Seth den Thron seines Vaters '
        'zurück. Im langen Streit verlor er ein Auge, das Thoth wieder '
        'heilte. Daraus wurde das Udjat-Auge, das viele als Schutzzeichen '
        'trugen. Am Ende gaben die Götter ihm recht.',
    zeichen: 'Falke, Doppelkrone, Sonnenscheibe und Udjat-Auge.',
    feste:
        'Einmal im Jahr fuhr die Göttin Hathor von Dendera zu ihm nach Edfu, '
        'und beide Städte feierten.',
    url: 'https://de.wikipedia.org/wiki/Horus',
  ),
  'Odin': GottWissen(
    kultur: 'Nordisch',
    herkunft:
        'Odin ist der Gott der Dichter, der Toten und der Magie. Im Süden '
        'hieß er Wodan, und im englischen Wednesday steckt sein Name. '
        'Erzählt wird von ihm vor allem in den beiden Eddas aus dem Island '
        'des 13. Jahrhunderts.',
    sage:
        'Für einen Schluck aus Mimirs Brunnen gab er ein Auge. Neun Nächte '
        'hing er verwundet am Baum, bis er die Runen fand. Am Weltende '
        'verschlingt ihn der Wolf Fenrir.',
    zeichen:
        'Speer Gungnir, die Raben Hugin und Munin, das achtbeinige Pferd '
        'Sleipnir und zwei Wölfe.',
    feste:
        'Adam von Bremen berichtet von einem großen Opferfest in Uppsala '
        'alle neun Jahre, für Thor, Wodan und Fricco.',
    url: 'https://de.wikipedia.org/wiki/Odin',
  ),
  'Thor': GottWissen(
    kultur: 'Nordisch',
    herkunft:
        'Thor schützt Götter und Menschen vor den Riesen. Im Süden hieß er '
        'Donar, und der Donnerstag trägt seinen Namen. Kleine Hämmer aus '
        'Silber trugen viele Menschen der Wikingerzeit als Anhänger.',
    sage:
        'Ein Riese stahl seinen Hammer und wollte dafür Freya zur Frau. Da '
        'zog Thor selbst ein Brautkleid an und fuhr mit Loki hin. Beim '
        'Festmahl wunderte sich der Riese über den Hunger der Braut. Als man '
        'ihr den Hammer in den Schoß legte, schlug Thor zu.',
    zeichen: 'Hammer Mjölnir, Kraftgürtel und ein Wagen mit zwei Ziegenböcken.',
    feste:
        'In Uppsala stand sein Bild nach Adam von Bremen in der Mitte des '
        'Tempels.',
    url: 'https://de.wikipedia.org/wiki/Thor',
  ),
  'Frigg': GottWissen(
    kultur: 'Nordisch',
    herkunft:
        'Frigg ist Odins Frau und kennt das Schicksal, spricht aber nicht '
        'darüber. Der Freitag trägt ihren Namen. Im zweiten Merseburger '
        'Zauberspruch aus dem 10. Jahrhundert heißt sie Frija.',
    sage:
        'Ihr Sohn Balder träumte von seinem Tod. Frigg ließ alle Dinge der '
        'Welt schwören, ihm nichts zu tun, nur die Mistel übersah sie. Loki '
        'gab dem blinden Hödr einen Zweig davon, und der Wurf tötete Balder.',
    zeichen: 'Spinnrocken, Schlüssel und der Saal Fensalir.',
    feste:
        'Ein eigenes Fest ist nicht überliefert. Ihr Name lebt im Freitag '
        'weiter.',
    url: 'https://de.wikipedia.org/wiki/Frigg',
  ),
  'Freya': GottWissen(
    kultur: 'Nordisch',
    herkunft:
        'Freya ist die Göttin der Liebe, der Schönheit und des Zaubers. Sie '
        'gehört zu den Wanen, einer zweiten Götterfamilie. Ihr Name bedeutet '
        'Herrin und steckt in vielen schwedischen und norwegischen Ortsnamen.',
    sage:
        'Ihr Mann Odr zog fort, und sie weinte um ihn Tränen aus rotem Gold. '
        'Von den Gefallenen einer Schlacht wählt sie die Hälfte für ihren '
        'Saal aus, die andere bekommt Odin. Er lernte von ihr den Zauber '
        'Seidr.',
    zeichen:
        'Halsband Brisingamen, Falkenkleid, ein Wagen mit zwei Katzen und '
        'der Eber Hildisvini.',
    feste:
        'Ein eigenes Fest ist nicht sicher überliefert. Die Saga von Egil '
        'nennt sie als Gastgeberin nach dem Tod.',
    url: 'https://de.wikipedia.org/wiki/Freyja',
  ),
  'Loki': GottWissen(
    kultur: 'Nordisch',
    herkunft:
        'Loki ist klug, witzig und gefährlich. Er stammt von Riesen ab und '
        'lebt doch als Odins Blutsbruder bei den Göttern. Orte oder Tempel, '
        'an denen man ihn verehrte, kennen wir nicht.',
    sage:
        'Als Stute lockte er das Pferd eines Baumeisters fort und brachte '
        'danach Sleipnir zur Welt. Nach Balders Tod fesselten ihn die Götter '
        'an einen Felsen. Über ihm tropft Schlangengift, das seine Frau '
        'Sigyn in einer Schale auffängt. Wenn sie die Schale leert, bebt die '
        'Erde.',
    zeichen:
        'Fischernetz, Schuhe, mit denen er durch die Luft läuft, und der '
        'Wechsel der Gestalt.',
    feste: 'Feste zu seinen Ehren sind nicht überliefert.',
    url: 'https://de.wikipedia.org/wiki/Loki',
  ),
  'Lakshmi': GottWissen(
    kultur: 'Hinduistisch',
    herkunft:
        'Lakshmi schenkt Glück, Wohlstand und Schönheit. Schon im Veda steht '
        'ihr Name für ein gutes Zeichen. Sie ist die Frau von Vishnu und '
        'kommt mit ihm als Sita und als Rukmini auf die Erde.',
    sage:
        'Götter und Dämonen quirlten gemeinsam das Milchmeer, um den Trank '
        'der Unsterblichkeit zu gewinnen. Dabei stieg Lakshmi auf einer '
        'Lotusblüte aus den Wellen und wählte Vishnu.',
    zeichen: 'Lotus, Goldmünzen, Elefanten und in Bengalen die Eule.',
    feste:
        'Am Lichterfest Diwali stellen viele Familien Lampen auf, damit sie '
        'den Weg ins Haus findet.',
    url: 'https://de.wikipedia.org/wiki/Lakshmi',
  ),
  'Sarasvati': GottWissen(
    kultur: 'Hinduistisch',
    herkunft:
        'Sarasvati ist die Göttin der Sprache, des Wissens und der Musik. Im '
        'Rigveda ist sie zuerst ein mächtiger Fluss. Auch im Buddhismus wird '
        'sie verehrt, in Japan heißt sie Benzaiten.',
    sage:
        'Einmal bat der Dämon Kumbhakarna den Gott Brahma um ewiges Leben. '
        'Sarasvati setzte sich auf seine Zunge, und er bat stattdessen um '
        'ewigen Schlaf. So rettete ein verdrehtes Wort die Götter.',
    zeichen:
        'Das Saiteninstrument Vina, ein Buch, eine Gebetskette und der '
        'Schwan.',
    feste:
        'Am Vasant Panchami im Frühling legen Schüler ihr Bücher und Stifte '
        'hin.',
    url: 'https://de.wikipedia.org/wiki/Sarasvati',
  ),
  'Ganesha': GottWissen(
    kultur: 'Hinduistisch',
    herkunft:
        'Ganesha räumt Hindernisse aus dem Weg, deshalb ruft man ihn am '
        'Anfang jeder Sache an. Bilder von ihm gibt es etwa seit dem 5. '
        'Jahrhundert. Auch Jainas und Buddhisten verehren ihn.',
    sage:
        'Parvati formte ihn aus der Paste auf ihrer Haut und stellte ihn als '
        'Wache vor die Tür. Shiva kannte ihn nicht und schlug ihm den Kopf '
        'ab. Um Parvati zu trösten, gab er ihm den Kopf eines Elefanten.',
    zeichen:
        'Elefantenkopf, abgebrochener Stoßzahn, Süßigkeiten und eine Maus '
        'als Reittier.',
    feste:
        'Bei Ganesh Chaturthi tragen Menschen seine Figuren aus Ton zum '
        'Wasser.',
    url: 'https://de.wikipedia.org/wiki/Ganesha',
  ),
  'Shiva': GottWissen(
    kultur: 'Hinduistisch',
    herkunft:
        'Shiva löst auf, damit Neues entstehen kann. Er ist Asket und '
        'Familienvater zugleich. Im Veda gibt es den stürmischen Gott Rudra, '
        'aus dem er hervorging.',
    sage:
        'Als die Ganga vom Himmel fiel, hätte ihre Wucht die Erde '
        'zerschlagen. Shiva fing den Fluss in seinem Haar auf und ließ ihn '
        'sanft herabfließen. Beim Quirlen des Milchmeers trank er das Gift, '
        'das alle bedrohte. Seitdem ist seine Kehle blau.',
    zeichen:
        'Dreizack, Mondsichel, Trommel, drittes Auge, Schlange und der Stier '
        'Nandi.',
    feste: 'In der Nacht Maha Shivaratri wachen und fasten seine Anhänger.',
    url: 'https://de.wikipedia.org/wiki/Shiva',
  ),
  'Kali': GottWissen(
    kultur: 'Hinduistisch',
    herkunft:
        'Kali ist die dunkle, wilde Gestalt der großen Göttin. Ihr Name '
        'hängt mit den Wörtern für schwarz und für Zeit zusammen. Besonders '
        'in Bengalen nennen Menschen sie liebevoll Mutter.',
    sage:
        'Im Kampf gegen den Dämon Raktabija entstand aus jedem Blutstropfen '
        'ein neuer Feind. Kali fing das Blut mit der Zunge auf, bevor es den '
        'Boden berührte. Danach tanzte sie so wild, dass Shiva sich vor ihre '
        'Füße legte, um sie zu beruhigen.',
    zeichen: 'Schwert, Kette aus Köpfen und herausgestreckte Zunge.',
    feste: 'Die Kali Puja feiert man in Bengalen in der Neumondnacht von Diwali.',
    url: 'https://de.wikipedia.org/wiki/Kali_(G%C3%B6ttin)',
  ),
  'Vishnu': GottWissen(
    kultur: 'Hinduistisch',
    herkunft:
        'Vishnu bewahrt die Welt. Immer wenn die Ordnung in Gefahr ist, '
        'kommt er in einer neuen Gestalt auf die Erde. Meist zählt man zehn '
        'solche Avatare, darunter Rama und Krishna.',
    sage:
        'Der König Bali hatte die ganze Welt erobert. Vishnu kam als Zwerg '
        'zu ihm und bat nur um so viel Land, wie er mit drei Schritten '
        'abmisst. Dann wuchs er, und mit zwei Schritten umfasste er Erde und '
        'Himmel. Für den dritten bot Bali seinen Kopf an.',
    zeichen:
        'Muschel, Wurfscheibe, Keule, Lotus, der Adler Garuda und die '
        'Weltenschlange.',
    feste:
        'An Vaikuntha Ekadashi im Winter fasten viele seiner Anhänger und '
        'gehen in den Tempel.',
    url: 'https://de.wikipedia.org/wiki/Vishnu',
  ),
  'Krishna': GottWissen(
    kultur: 'Hinduistisch',
    herkunft:
        'Krishna gilt als Gestalt Vishnus auf der Erde, für viele ist er '
        'selbst der höchste Gott. In der Bhagavadgita spricht er als '
        'Wagenlenker mit dem Krieger Arjuna. Das ganze Buch steht in der '
        'Bibliothek dieser App.',
    sage:
        'Als Kind stahl er Butter und spielte den Hirtinnen auf der Flöte '
        'vor. Als der Gott Indra ein schweres Unwetter schickte, hob Krishna '
        'den Berg Govardhana mit einem Finger hoch. Sieben Tage lang fand '
        'das ganze Dorf darunter Schutz.',
    zeichen: 'Flöte, Pfauenfeder, blaue Haut und Kühe.',
    feste:
        'Sein Geburtstag heißt Krishna Janmashtami und liegt im August oder '
        'September.',
    url: 'https://de.wikipedia.org/wiki/Krishna',
  ),
  'Brigid': GottWissen(
    kultur: 'Keltisch',
    herkunft:
        'Brigid ist in Irland die Göttin der Dichtkunst, der Heilung und des '
        'Schmiedens. Ein irisches Wörterbuch aus dem Mittelalter nennt drei '
        'Schwestern dieses Namens. Vieles von ihr ging wohl auf die heilige '
        'Brigida von Kildare über.',
    sage:
        'Als ihr Sohn Ruadan in der Schlacht von Mag Tuired starb, schrie '
        'und weinte sie. So hörte man in Irland zum ersten Mal die '
        'Totenklage. In Kildare hüteten Nonnen später ein Feuer, das nie '
        'ausging.',
    zeichen:
        'Feuer, Schmiedehammer und das Kreuz aus Binsen, das zur heiligen '
        'Brigida gehört.',
    feste: 'Imbolc am 1. Februar, heute auch der Tag der heiligen Brigida.',
    url: 'https://de.wikipedia.org/wiki/Brigid',
  ),
  'Quan Yin': GottWissen(
    kultur: 'Chinesisch',
    herkunft:
        'Guanyin hört die Rufe der Welt und hilft. In Indien war sie ein '
        'Mann, der Bodhisattva Avalokiteshvara. In China stellte man ihn ab '
        'etwa dem 10. Jahrhundert immer öfter als Frau dar.',
    sage:
        'Die Prinzessin Miaoshan wollte nicht heiraten und wurde vom Vater '
        'verstoßen. Als er schwer krank war, gab sie ihm ihre Augen und Arme '
        'als Heilmittel. Erst danach erkannte er sie, und sie wurde zur '
        'Guanyin mit den tausend Armen.',
    zeichen: 'Weidenzweig, Vase mit Wasser, Lotus und weißes Gewand.',
    feste:
        'Gefeiert wird sie am 19. Tag des zweiten, sechsten und neunten '
        'Mondmonats.',
    url: 'https://de.wikipedia.org/wiki/Guanyin',
  ),
  'Inanna': GottWissen(
    kultur: 'Mesopotamisch',
    herkunft:
        'Inanna ist die Göttin der Liebe und des Krieges bei den Sumerern. '
        'In Babylon und Assyrien hieß sie Ischtar. Ihr großer Tempel stand '
        'in Uruk, einer der ersten Städte der Welt.',
    sage:
        'Sie stieg in die Unterwelt hinab und musste an jedem der sieben '
        'Tore ein Stück ihrer Kleidung und Macht ablegen. Ihre Schwester '
        'Ereschkigal ließ sie töten. Der Gott Enki half ihr zurück, doch '
        'dafür musste ihr Mann Dumuzi hinunter.',
    zeichen:
        'Achtstrahliger Stern, Löwe und Schilfbündel. Sie ist auch der '
        'Planet Venus.',
    feste:
        'Ein Lied aus der Zeit um 1900 vor Christus schildert ihre heilige '
        'Hochzeit mit dem König.',
    url: 'https://de.wikipedia.org/wiki/Inanna',
  ),
  'Schamasch': GottWissen(
    kultur: 'Mesopotamisch',
    herkunft:
        'Schamasch ist der Sonnengott und Richter Babyloniens. Die Sumerer '
        'nannten ihn Utu. Weil die Sonne alles sieht, bleibt ihm kein '
        'Unrecht verborgen. Seine Tempel in Sippar und Larsa hießen beide '
        'strahlendes Haus.',
    sage:
        'Im Gilgamesch-Epos steht er dem Helden gegen den Wächter des '
        'Zedernwaldes bei und schickt starke Winde. Auf der Stele mit den '
        'Gesetzen Hammurabis reicht er dem König Ring und Stab.',
    zeichen: 'Sonnenscheibe, Säge und Strahlen aus den Schultern.',
    feste: 'Der 20. Tag des Monats galt als sein Tag.',
    url: 'https://de.wikipedia.org/wiki/%C5%A0ama%C5%A1',
  ),
  'Marduk': GottWissen(
    kultur: 'Mesopotamisch',
    herkunft:
        'Marduk war zuerst der Gott einer einzelnen Stadt. Als Babylon '
        'mächtig wurde, stieg er zum König der Götter auf. Sein Tempelturm '
        'Etemenanki gilt als Vorbild für den Turm zu Babel.',
    sage:
        'Im Epos Enuma elisch fürchten sich alle Götter vor Tiamat. Marduk '
        'will kämpfen, wenn er dafür König wird. Er fängt sie im Netz, tötet '
        'sie und baut aus ihrem Körper Himmel und Erde.',
    zeichen: 'Spaten und der Schlangendrache Muschchuschschu.',
    feste: 'Am Neujahrsfest Akitu im Frühling wurde sein Epos vorgetragen.',
    url: 'https://de.wikipedia.org/wiki/Marduk',
  ),
  'Tiamat': GottWissen(
    kultur: 'Mesopotamisch',
    herkunft:
        'Tiamat ist das Salzmeer, aus dem alles entstand. Wir kennen sie vor '
        'allem aus dem babylonischen Epos Enuma elisch. Dass sie ein Drache '
        'mit mehreren Köpfen war, steht dort nicht, das stammt aus heutigen '
        'Spielen.',
    sage:
        'Am Anfang mischten sich ihr salziges und Apsus süßes Wasser, und so '
        'entstanden die Götter. Als die jungen Götter Apsu töteten, erschuf '
        'sie elf Ungeheuer und zog in den Kampf. Marduk besiegte sie und '
        'machte aus ihren Augen Euphrat und Tigris.',
    zeichen:
        'Das Meer und ihre elf Wesen, darunter Skorpionmensch und '
        'Schlangendrache.',
    feste:
        'Ein eigenes Fest ist nicht überliefert. Von ihr hörte man beim '
        'Neujahrsfest des Marduk.',
    url: 'https://de.wikipedia.org/wiki/Tiamat',
  ),
  'Mithras': GottWissen(
    kultur: 'Römisch',
    herkunft:
        'Mithras wurde im Römischen Reich vom 1. bis 4. Jahrhundert in '
        'kleinen unterirdischen Räumen verehrt. Dabei waren vor allem '
        'Soldaten und Händler, und nur Männer. Der Name kommt vom persischen '
        'Gott Mithra, vieles andere ist römisch.',
    sage:
        'Geschriebene Erzählungen sind nicht erhalten, wir kennen nur '
        'Bilder. Mithras kommt aus einem Felsen zur Welt, fängt einen Stier '
        'und tötet ihn. Aus dem Schwanz des Tieres wachsen Ähren. Danach '
        'isst er mit dem Sonnengott.',
    zeichen: 'Phrygische Mütze, Dolch, Stier, Schlange, Hund und Rabe.',
    feste:
        'Man aß gemeinsam in der Höhle. Dass sein Fest am 25. Dezember lag, '
        'ist nicht überliefert, das Datum gehört zum Sonnengott Sol Invictus.',
    url: 'https://de.wikipedia.org/wiki/Mithraismus',
  ),
  'Quetzalcóatl': GottWissen(
    kultur: 'Aztekisch',
    herkunft:
        'Quetzalcóatl heißt gefiederte Schlange. Schon am Tempel von '
        'Teotihuacan ragen solche Köpfe aus der Mauer, lange vor den '
        'Azteken. Bei den Maya hieß eine verwandte Gestalt Kukulkan.',
    sage:
        'Um neue Menschen zu schaffen, holte er die Knochen der alten aus '
        'der Unterwelt. Auf der Flucht fielen sie hin und zerbrachen, '
        'deshalb sind Menschen verschieden groß. Dass die Azteken Hernán '
        'Cortés für ihn hielten, steht erst in Berichten nach der Eroberung, '
        'und viele Historiker bezweifeln es.',
    zeichen: 'Gefiederte Schlange, Windmaske, Schneckenhaus und Morgenstern.',
    feste:
        'In Cholula stand seine große Pyramide, zu der Menschen von weit her '
        'pilgerten.',
    url: 'https://de.wikipedia.org/wiki/Quetzalcoatl',
  ),
  'Tezcatlipoca': GottWissen(
    kultur: 'Aztekisch',
    herkunft:
        'Tezcatlipoca heißt rauchender Spiegel. Er sieht alles in einem '
        'Spiegel aus schwarzem Obsidian. Könige der Azteken beteten zu ihm, '
        'bevor sie ihr Amt antraten.',
    sage:
        'Er und Quetzalcóatl sind Gegner und doch Partner. Um die Erde zu '
        'erschaffen, lockte Tezcatlipoca ein Meerungeheuer mit seinem Fuß '
        'an. Es biss ihn ab, und seitdem trägt er dort einen Spiegel. Aus '
        'dem Ungeheuer machten beide Himmel und Erde.',
    zeichen: 'Obsidianspiegel, Jaguar und schwarze Streifen im Gesicht.',
    feste:
        'Zum Fest Toxcatl lebte ein junger Mann ein Jahr lang als sein '
        'Abbild und wurde dann geopfert.',
    url: 'https://de.wikipedia.org/wiki/Tezcatlipoca',
  ),
};

const goetterBaum = <String, GottKnoten>{
  'Uranos': GottKnoten('Griechisch', [], ['Gaia'], 'Der Himmel'),
  'Gaia': GottKnoten('Griechisch', [], ['Uranos'], 'Die Erde'),
  'Kronos': GottKnoten(
    'Griechisch',
    ['Uranos', 'Gaia'],
    ['Rhea'],
    'Titan, Herrscher vor Zeus',
  ),
  'Rhea': GottKnoten(
    'Griechisch',
    ['Uranos', 'Gaia'],
    ['Kronos'],
    'Titanin, Mutter der ersten Olympier',
  ),
  'Hestia': GottKnoten(
    'Griechisch',
    ['Kronos', 'Rhea'],
    [],
    'Göttin des Herdfeuers',
  ),
  'Hades': GottKnoten(
    'Griechisch',
    ['Kronos', 'Rhea'],
    ['Persephone'],
    'Herr der Unterwelt',
  ),
  'Demeter': GottKnoten('Griechisch', ['Kronos', 'Rhea'], ['Zeus']),
  'Hera': GottKnoten('Griechisch', ['Kronos', 'Rhea'], ['Zeus']),
  'Poseidon': GottKnoten('Griechisch', ['Kronos', 'Rhea'], ['Amphitrite']),
  'Amphitrite': GottKnoten(
    'Griechisch',
    [],
    ['Poseidon'],
    'Königin des Meeres',
  ),
  'Triton': GottKnoten(
    'Griechisch',
    ['Poseidon', 'Amphitrite'],
    [],
    'Meergott mit Fischschwanz',
  ),
  'Zeus': GottKnoten(
    'Griechisch',
    ['Kronos', 'Rhea'],
    ['Hera', 'Demeter', 'Leto', 'Maia', 'Semele', 'Metis'],
  ),
  'Metis': GottKnoten('Griechisch', [], ['Zeus'], 'Titanin der Klugheit'),
  'Leto': GottKnoten(
    'Griechisch',
    [],
    ['Zeus'],
    'Titanin, Mutter der Zwillinge',
  ),
  'Maia': GottKnoten('Griechisch', [], ['Zeus'], 'Nymphe, Tochter des Atlas'),
  'Semele': GottKnoten('Griechisch', [], ['Zeus'], 'Prinzessin von Theben'),
  'Athene': GottKnoten('Griechisch', ['Zeus', 'Metis'], []),
  'Apollon': GottKnoten('Griechisch', ['Zeus', 'Leto'], []),
  'Artemis': GottKnoten('Griechisch', ['Zeus', 'Leto'], []),
  'Hermes': GottKnoten('Griechisch', ['Zeus', 'Maia'], []),
  'Dionysos': GottKnoten('Griechisch', ['Zeus', 'Semele'], ['Ariadne']),
  'Ariadne': GottKnoten(
    'Griechisch',
    [],
    ['Dionysos'],
    'Tochter des Königs Minos',
  ),
  'Persephone': GottKnoten('Griechisch', ['Zeus', 'Demeter'], ['Hades']),
  'Ares': GottKnoten('Griechisch', ['Zeus', 'Hera'], ['Aphrodite']),
  'Hephaistos': GottKnoten('Griechisch', ['Zeus', 'Hera'], ['Aphrodite']),
  'Hebe': GottKnoten('Griechisch', ['Zeus', 'Hera'], [], 'Göttin der Jugend'),
  'Aphrodite': GottKnoten('Griechisch', ['Uranos'], ['Hephaistos', 'Ares']),
  'Eros': GottKnoten('Griechisch', ['Ares', 'Aphrodite'], [], 'Gott der Liebe'),
  'Harmonia': GottKnoten(
    'Griechisch',
    ['Ares', 'Aphrodite'],
    [],
    'Göttin der Eintracht',
  ),
  'Perses': GottKnoten('Griechisch', [], ['Asteria'], 'Titan'),
  'Asteria': GottKnoten(
    'Griechisch',
    [],
    ['Perses'],
    'Titanin, Schwester der Leto',
  ),
  'Hekate': GottKnoten('Griechisch', ['Perses', 'Asteria'], []),
  'Borr': GottKnoten('Nordisch', [], ['Bestla'], 'Sohn des ersten Gottes Buri'),
  'Bestla': GottKnoten('Nordisch', [], ['Borr'], 'Riesin'),
  'Odin': GottKnoten('Nordisch', ['Borr', 'Bestla'], ['Frigg', 'Jörd']),
  'Frigg': GottKnoten('Nordisch', [], ['Odin']),
  'Jörd': GottKnoten('Nordisch', [], ['Odin'], 'Die Erde'),
  'Thor': GottKnoten('Nordisch', ['Odin', 'Jörd'], ['Sif']),
  'Sif': GottKnoten('Nordisch', [], ['Thor'], 'Göttin mit goldenem Haar'),
  'Thrud': GottKnoten(
    'Nordisch',
    ['Thor', 'Sif'],
    [],
    'Ihr Name bedeutet Kraft',
  ),
  'Balder': GottKnoten(
    'Nordisch',
    ['Odin', 'Frigg'],
    ['Nanna'],
    'Der Schöne, den alle lieben',
  ),
  'Nanna': GottKnoten('Nordisch', [], ['Balder'], 'Balders Frau'),
  'Hödr': GottKnoten('Nordisch', ['Odin'], [], 'Der blinde Gott'),
  'Farbauti': GottKnoten('Nordisch', [], ['Laufey'], 'Riese'),
  'Laufey': GottKnoten('Nordisch', [], ['Farbauti'], 'Lokis Mutter'),
  'Loki': GottKnoten('Nordisch', ['Farbauti', 'Laufey'], ['Sigyn', 'Angrboda']),
  'Sigyn': GottKnoten('Nordisch', [], ['Loki'], 'Lokis treue Frau'),
  'Angrboda': GottKnoten('Nordisch', [], ['Loki'], 'Riesin'),
  'Fenrir': GottKnoten(
    'Nordisch',
    ['Loki', 'Angrboda'],
    [],
    'Der Wolf, der Odin verschlingt',
  ),
  'Midgardschlange': GottKnoten(
    'Nordisch',
    ['Loki', 'Angrboda'],
    [],
    'Sie liegt rund um die Welt',
  ),
  'Hel': GottKnoten(
    'Nordisch',
    ['Loki', 'Angrboda'],
    [],
    'Herrin des Totenreichs',
  ),
  'Njörd': GottKnoten(
    'Nordisch',
    [],
    ['Skadi'],
    'Gott des Meeres, aus der Familie der Wanen',
  ),
  'Skadi': GottKnoten('Nordisch', [], ['Njörd'], 'Riesin, die auf Skiern jagt'),
  'Freya': GottKnoten('Nordisch', ['Njörd'], ['Odr']),
  'Freyr': GottKnoten(
    'Nordisch',
    ['Njörd'],
    ['Gerd'],
    'Gott der Ernte, Freyas Bruder',
  ),
  'Gerd': GottKnoten('Nordisch', [], ['Freyr'], 'Riesin'),
  'Odr': GottKnoten('Nordisch', [], ['Freya'], 'Freyas verschwundener Mann'),
  'Hnoss': GottKnoten(
    'Nordisch',
    ['Odr', 'Freya'],
    [],
    'Ihr Name bedeutet Kostbarkeit',
  ),
  'Re': GottKnoten(
    'Ägyptisch',
    [],
    [],
    'Der Sonnengott, oft mit Atum gleichgesetzt',
  ),
  'Schu': GottKnoten('Ägyptisch', ['Re'], ['Tefnut'], 'Die Luft'),
  'Tefnut': GottKnoten('Ägyptisch', ['Re'], ['Schu'], 'Die Feuchtigkeit'),
  'Maat': GottKnoten('Ägyptisch', ['Re'], ['Thoth']),
  'Bastet': GottKnoten('Ägyptisch', ['Re'], []),
  'Thoth': GottKnoten('Ägyptisch', [], ['Maat']),
  'Geb': GottKnoten('Ägyptisch', ['Schu', 'Tefnut'], ['Nut'], 'Die Erde'),
  'Nut': GottKnoten('Ägyptisch', ['Schu', 'Tefnut'], ['Geb'], 'Der Himmel'),
  'Osiris': GottKnoten('Ägyptisch', ['Geb', 'Nut'], ['Isis', 'Nephthys']),
  'Isis': GottKnoten('Ägyptisch', ['Geb', 'Nut'], ['Osiris']),
  'Seth': GottKnoten(
    'Ägyptisch',
    ['Geb', 'Nut'],
    ['Nephthys'],
    'Gott der Wüste und des Sturms',
  ),
  'Nephthys': GottKnoten(
    'Ägyptisch',
    ['Geb', 'Nut'],
    ['Seth', 'Osiris'],
    'Schwester der Isis',
  ),
  'Horus': GottKnoten('Ägyptisch', ['Osiris', 'Isis'], ['Hathor']),
  'Hathor': GottKnoten(
    'Ägyptisch',
    ['Re'],
    ['Horus'],
    'Göttin der Liebe und der Musik',
  ),
  'Anubis': GottKnoten('Ägyptisch', ['Osiris', 'Nephthys'], []),
};
