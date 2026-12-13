// Short articles of the world Ursprung.
// Pictures, sources and links: lib/data/wissen/artikel_beilagen_ursprung.dart.

import '../models/knowledge_extended_models.dart';

final List<KnowledgeEntry> ursprungKnowledgeDatabase = [
  KnowledgeEntry(
    id: 'urs_001',
    world: 'ursprung',
    title: 'Wie alt ist dieser Fund?',
    description:
        'Ein Knochen trägt kein Datum. Trotzdem lässt sich oft sagen, aus '
        'welchem Jahrhundert er stammt. Drei Uhren, die dabei helfen, und '
        'ihre Fehler.',
    fullContent: '''
In der Zeitleiste dieser App stehen Jahreszahlen neben Funden, die keine Schrift tragen. Woher weiß man das? Fachleute lesen Uhren ab, die in den Dingen selbst stecken.

## Die Uhr im Knochen
Alles, was lebt, nimmt Kohlenstoff auf. Ein winziger Teil davon ist radioaktiv und heißt Kohlenstoff 14. Stirbt ein Baum oder ein Mensch, kommt keiner mehr dazu, und der Rest zerfällt. Nach etwa 5730 Jahren ist die Hälfte weg, nach noch einmal 5730 Jahren die Hälfte vom Rest. Wer misst, wie viel noch da ist, kann die Zeit seit dem Tod ausrechnen. James Arnold und Willard Libby zeigten 1949 an Proben mit bekanntem Alter, dass das funktioniert.

Die Uhr hat Grenzen. Sie geht nur bei Dingen, die einmal gelebt haben: Holz, Knochen, Leder, Holzkohle. Und nach ungefähr 50.000 Jahren ist so wenig übrig, dass kaum noch etwas zu messen ist.

## Die Uhr im Baum
Ein Baum legt jedes Jahr einen Ring an, in guten Jahren einen breiten, in schlechten einen schmalen. Das Muster gleicht einem Strichcode. Findet man einen alten Balken, dessen äußere Ringe zu den inneren eines jüngeren passen, reicht die Reihe weiter zurück. An der Universität Hohenheim entstand so ein Kalender aus Baumringen, der ohne Lücke mehr als 12.000 Jahre umfasst.

Mit ihm wird auch die erste Uhr gestellt. Früher gab es nämlich mal mehr, mal weniger Kohlenstoff 14 in der Luft. Man misst deshalb Baumringe, deren Jahr man kennt, und rechnet die anderen Funde danach um.

## Die Uhr im Ton
Gebrannter Ton und Quarzkörner speichern über die Jahrhunderte Energie aus der natürlichen Strahlung. Erhitzt man sie im Labor, geben sie diese Energie als schwaches Licht ab. Je mehr Licht, desto länger ist der letzte Brand her. So lassen sich Scherben datieren, die keinen Kohlenstoff enthalten.

## Was heißt „ungefähr 3200 vor Christus“?
Bei Ötzi, dem Mann aus dem Eis, maßen Labore in Zürich und Oxford den Kohlenstoff. Heraus kam kein einzelnes Jahr, sondern eine Spanne: Er starb zwischen etwa 3350 und 3100 vor Christus. Jede gute Datierung nennt so eine Spanne. Steht irgendwo ein genaues Jahr ohne „etwa“, lohnt die Frage, wie es zustande kam.

Es gibt auch Fallen. Altes Holz kann in einem jungen Haus stecken. Fremder Kohlenstoff, zum Beispiel aus Kleber, macht einen Fund scheinbar jünger oder älter. Darum verlässt man sich ungern auf eine einzige Messung und vergleicht mehrere Uhren.

## Probier es selbst
Such dir beim nächsten Waldspaziergang einen frischen Baumstumpf. Zähle von außen nach innen bis zu dem Jahr, in dem du geboren bist. Schau, ob die trockenen Sommer der letzten Jahre schmaler sind.
''',
    category: 'Ausgraben und Datieren',
    type: 'research',
    tags: [
      'Archäologie',
      'Datierung',
      'Ötzi',
      'Jahresringe',
      'Radiokohlenstoff'
    ],
    createdAt: DateTime(2026, 12, 13),
  ),
  KnowledgeEntry(
    id: 'urs_002',
    world: 'ursprung',
    title: 'Vier Männer, ein Text: Wie die Keilschrift wieder lesbar wurde',
    description:
        'Fast zweitausend Jahre lang konnte niemand die Zeichen im Ton '
        'lesen. Dann kamen eine Wette, ein Felsen und ein versiegelter '
        'Umschlag.',
    fullContent: '''
Um 3300 vor Christus drückten Menschen im Süden des heutigen Irak Zeichen in feuchten Ton, zuerst für Listen und Lieferungen. Daraus wurde die Keilschrift. Viele Sprachen wurden mit ihr geschrieben, drei Jahrtausende lang. Danach verstand sie niemand mehr. Reisende hielten die Keile an alten Mauern sogar für Schmuck.

## Eine Wette in Göttingen
1802 wettete der Lehrer Georg Friedrich Grotefend, dass man eine völlig unbekannte Schrift allein aus sich heraus lesen kann. Er nahm sich Abschriften aus dem alten Persien vor und überlegte: Wenn das Inschriften von Königen sind, steht dort wohl „der König, Sohn des Königs“. Er suchte nach Gruppen von Zeichen, die sich so wiederholen, und setzte Namen ein, die er aus griechischen Berichten kannte. So fand er in wenigen Wochen die ersten zehn Zeichen.

## Der Felsen
Im Westen des Iran ließ König Dareios eine lange Inschrift in eine Felswand schlagen, rund hundert Meter über der Ebene. Derselbe Text steht dort in drei Sprachen. Der britische Offizier Henry Rawlinson schrieb ihn zwischen 1837 und 1844 unter Lebensgefahr ab, soweit er herankam. Mit dem persischen Teil ließen sich nun auch die anderen beiden angehen.

## Der versiegelte Umschlag
Viele blieben misstrauisch. Vielleicht dachten sich die Gelehrten ihre Übersetzungen nur aus? 1857 schickte Edwin Norris von der Royal Asiatic Society in London einen eben erst gefundenen assyrischen Text an vier Forscher: Rawlinson, Edward Hincks, Julius Oppert und William Henry Fox Talbot. Jeder arbeitete für sich und gab seine Übersetzung versiegelt ab. Eine Kommission öffnete die Umschläge und verglich. In allen Hauptpunkten stimmten sie überein. Das ist bis heute eine schöne Art, eine Behauptung zu prüfen: Mehrere lösen dieselbe Aufgabe, ohne voneinander abzuschreiben.

## Der Mann, der die Flut fand
George Smith hatte mit vierzehn Jahren die Schule hinter sich und gravierte Banknoten. In der freien Zeit brachte er sich die Keilschrift bei, bis ihn das Britische Museum einstellte. 1872 las er auf einer Tafel aus Ninive von einem Schiff, einem Berg und einer Taube. Es war die Erzählung von der Flut im Gilgamesch-Epos, viel älter als die Abschriften der Bibel, die man kannte. Eine Zeitung bezahlte ihm die Reise nach Ninive, und er fand dort weitere Stücke.

## Und heute?
In den Museen liegen noch sehr viele Tafeln, die niemand übersetzt hat. Die meisten erzählen nichts von Göttern. Es sind Rechnungen, Briefe, Verträge und Übungen von Schülern. Gerade deshalb kommt man den Menschen von damals durch sie so nah.
''',
    category: 'Schrift und Sprache',
    type: 'article',
    tags: [
      'Keilschrift',
      'Entzifferung',
      'Gilgamesch',
      'Mesopotamien',
      'Schrift'
    ],
    createdAt: DateTime(2026, 12, 13),
  ),
  KnowledgeEntry(
    id: 'urs_003',
    world: 'ursprung',
    title: 'Das Sternchen vor dem Wort',
    description: 'Vater, pater, pitar: Wer Wörter nebeneinanderlegt, hört eine '
        'Sprache, die nie jemand aufgeschrieben hat. Wie das geht und wo die '
        'Grenzen liegen.',
    fullContent: '''
Auf Deutsch heißt es Vater, auf Latein pater, auf Altgriechisch patér, im alten Indien pitár. Ähnlich ist es mit drei, tres, treis und tráyas. Zufall kann das kaum sein, dafür sind es zu viele Wörter.

## Ein Richter hört genau hin
William Jones war Richter in Kalkutta und lernte dort Sanskrit, die alte Gelehrtensprache Indiens. 1786 sagte er in einem Vortrag, Sanskrit, Griechisch und Latein seien sich so ähnlich, dass sie aus einer gemeinsamen Quelle stammen müssten. Vielleicht gebe es diese Quelle nicht mehr. Heute spricht etwa die Hälfte der Menschheit eine Sprache aus dieser Familie. Deutsch gehört dazu, Russisch, Persisch und Hindi auch. Ungarisch, Finnisch, Türkisch und Baskisch gehören nicht dazu.

## Laute wandern nach Regeln
Sprachen ändern sich nicht wild durcheinander. Wo Latein ein P am Anfang hat, steht im Deutschen oft ein F oder V: pater und Vater, piscis und Fisch, pes und Fuß. Solche Regeln fielen dem Dänen Rasmus Rask 1818 auf. Jacob Grimm, den du von den Märchen kennst, schrieb sie 1822 genau auf.

Mit den Regeln kann man rückwärts rechnen. Das Ergebnis ist ein Wort, das niemand je gelesen hat. Davor setzt man ein Sternchen. Es bedeutet: erschlossen, nicht gefunden. Der Sprachforscher August Schleicher führte es so ein und schrieb in der erschlossenen Sprache sogar eine kleine Fabel über ein Schaf und Pferde.

## Eine Vorhersage, die eintraf
1879 behauptete der junge Ferdinand de Saussure, in der alten Sprache müsse es Laute gegeben haben, die in keiner bekannten Sprache mehr vorkommen. Er kam darauf nur durch Vergleichen. Zwei Jahre nach seinem Tod wurde das Hethitische entziffert, eine Sprache aus der heutigen Türkei. Später zeigte sich: Dort steht genau an solchen Stellen ein eigener Laut. Das gilt als eines der schönsten Beispiele dafür, dass die Methode trägt.

## Was man daraus nicht lesen darf
Eine Sprachfamilie ist keine Familie von Körpern. Menschen übernehmen Sprachen durch Nachbarn, Handel, Heirat und Zwang. Im 19. und 20. Jahrhundert machten Ideologen aus den Sprechern ein erfundenes „Urvolk“ mit besonderem Blut und rechtfertigten damit Verbrechen. Dafür gibt es in der Sprache keinen Grund.

Wo und wann die alte Sprache gesprochen wurde, wird weiter erforscht. Viele Fachleute denken an die Steppe nördlich des Schwarzen Meeres vor etwa fünf- bis sechstausend Jahren, andere an Anatolien und eine frühere Zeit.

## Probier es selbst
Nimm das Wort Mutter und suche es in fünf Sprachen. Danach das Wort Computer. Das erste ist geerbt, das zweite geliehen. Wörter für Familie, Zahlen und Körperteile werden selten ausgeliehen. Darum schaut man dort zuerst nach.
''',
    category: 'Schrift und Sprache',
    type: 'article',
    tags: ['Sprache', 'Indogermanisch', 'Sanskrit', 'Wörter', 'Herkunft'],
    createdAt: DateTime(2026, 12, 13),
  ),
  KnowledgeEntry(
    id: 'urs_004',
    world: 'ursprung',
    title: 'Warum so viele Völker von einer Flut erzählen',
    description:
        'Noah, Utnapischtim, Deukalion und Manu bauen alle ein Boot. Was die '
        'Erzählungen verbindet, was sie trennt und was im Boden zu finden '
        'ist.',
    fullContent: '''
Ein Gott warnt einen Menschen. Der baut ein Boot, das Wasser kommt, und am Ende beginnt die Welt von vorn. Diese Geschichte kennen viele. Schau dir vier Fassungen nebeneinander an.

## Vier Boote
Im Zweistromland, in der Erzählung von Atrahasis, sind die Menschen so viele und so laut geworden, dass der Gott Enlil nicht mehr schlafen kann. Erst schickt er Krankheit, dann Hunger, dann die Flut. Der Gott Enki verrät den Plan. Im Gilgamesch-Epos heißt der Gerettete Utnapischtim.

In der Bibel ist der Grund ein anderer: Die Menschen handeln böse. Gott wählt Noah, weil er gerecht ist. Am Ende schließt er einen Bund und setzt den Regenbogen als Zeichen. Auch der Koran erzählt von Noah, dort Nuh genannt, und legt das Gewicht auf seine lange vergebliche Warnung.

In Griechenland überstehen Deukalion und Pyrrha neun Tage in einem Kasten. Danach sind sie allein. Ein Orakel rät ihnen, die Knochen der Mutter hinter sich zu werfen. Gemeint ist die Erde, ihre Knochen sind die Steine. Aus den Steinen werden neue Menschen.

In Indien nimmt der Weise Manu einen kleinen Fisch in die Hand, der ihn um Schutz bittet. Der Fisch wächst und wächst. Als die Flut kommt, zieht er Manus Boot durch das Wasser. Später erkennt man in dem Fisch den Gott Vishnu.

## Wer hat von wem gehört?
Die Fassung der Bibel und die aus dem Zweistromland ähneln sich bis in Einzelheiten, zum Beispiel bei den Vögeln, die nach Land suchen. Die Tafeln sind älter. Die meisten Forscher nehmen an, dass die Verfasser der Bibel den Stoff kannten und ihm einen eigenen Sinn gaben. Für Griechenland und Indien ist ein Weg über Händler möglich. Andere Erzählungen, etwa in Amerika, schrieben erst spanische Geistliche auf. Dort lässt sich schwer trennen, was alt ist und was aus der Bibel dazukam.

## Gab es eine Flut über die ganze Erde?
Geologen finden dafür keine Spuren. Eine Schicht, die überall zur gleichen Zeit entstand, gibt es nicht. Auch die Jahresringe der Bäume laufen über zwölftausend Jahre ohne Unterbrechung durch.

Große örtliche Fluten gab es aber oft. Bei Ausgrabungen in Schuruppak, der Stadt des Geretteten in der sumerischen Fassung, lag eine Schicht Flussschlamm aus der Zeit um 2900 vor Christus. Wer in einem flachen Land zwischen zwei Strömen lebt, für den geht bei so einem Hochwasser die ganze Welt unter. Nach der letzten Eiszeit stieg außerdem das Meer und nahm Küsten mit, an denen Menschen wohnten.

## Was bleibt
Vielleicht hält sich die Geschichte, weil sie eine Frage stellt, die jeder kennt: Was rettest du, wenn alles untergeht, und wie fängst du danach wieder an?
''',
    category: 'Erzählungen der Völker',
    type: 'article',
    tags: ['Sintflut', 'Gilgamesch', 'Bibel', 'Indien', 'Griechenland'],
    createdAt: DateTime(2026, 12, 13),
  ),
  KnowledgeEntry(
    id: 'urs_005',
    world: 'ursprung',
    title: 'Wenn eine Sprache verstummt und wiederkommt',
    description:
        'Viele Sprachen haben nur noch wenige Sprecher. Zwei Geschichten '
        'zeigen, was Eltern, Schulen und ein Wörterbuch ausrichten können.',
    fullContent: '''
Auf der Erde werden etwa 6000 bis 7000 Sprachen gesprochen. Rund 300 davon teilen sich mehr als 90 Prozent der Menschheit. Viele andere haben nur ein paar hundert Sprecher, oft alte Leute. Je nach Schätzung ist die Hälfte aller Sprachen oder noch mehr in diesem Jahrhundert gefährdet.

## Wie eine Sprache still wird
Selten stirbt eine Sprache, weil alle Sprecher sterben. Meist hören Eltern auf, sie mit ihren Kindern zu sprechen. Dahinter steckt fast immer Druck: Verbote in der Schule, Spott, schlechtere Arbeit. Auf Hawaii bestimmte 1896 ein Gesetz Englisch zur Sprache aller Schulen. Das war drei Jahre, nachdem Geschäftsleute die Königin Liliʻuokalani gestürzt hatten. Kinder, die Hawaiisch sprachen, wurden bestraft. Am Ende war Hawaiisch fast nur noch die Sprache der Großeltern.

## Das Nest
Auf Hawaii wuchs in den 1970er Jahren ein neuer Stolz auf Tanz, Seefahrt und Sprache. 1978 wurde Hawaiisch neben Englisch Amtssprache. 1984 gründeten Eltern die ersten Kindergärten, in denen nur Hawaiisch gesprochen wird. Sie heißen Pūnana Leo, übersetzt Nest der Stimmen. Das Vorbild kam von den Māori in Neuseeland. Seit 1987 darf auch an öffentlichen Schulen wieder auf Hawaiisch unterrichtet werden. Die ersten Kinder aus den Nestern sind heute selbst erwachsen. Gesichert ist die Sprache noch nicht, aber es gibt wieder junge Menschen, die in ihr träumen.

## Ein Haus, eine Sprache
Hebräisch war nie verschwunden. Juden beteten, schrieben und lasen es durch alle Jahrhunderte. Als Sprache für Küche und Straße benutzte es aber kaum jemand. Eliezer Ben-Jehuda zog 1881 nach Jerusalem und beschloss, zu Hause nur noch Hebräisch zu sprechen. Sein Sohn, 1882 geboren, war wahrscheinlich seit vielen Generationen das erste Kind mit dieser Muttersprache. Für Dinge, die es in der Bibel nicht gab, musste man Wörter finden. Ben-Jehuda sammelte sie in einem großen Wörterbuch. Allein hätte er nichts bewirkt. Lehrer, Dichter und viele Einwanderer, die eine gemeinsame Sprache brauchten, trugen sie weiter. Heute sprechen Millionen Menschen Hebräisch. Andere jüdische Sprachen wie Ladino verloren in derselben Zeit viele Sprecher.

## Was mit einer Sprache verloren geht
Nicht nur Wörter. Namen von Orten, Pflanzen und Winden, Lieder, Witze und Arten, höflich zu sein, hängen an ihr. Darum nehmen Forscher und Familien gefährdete Sprachen auf. Wem die Aufnahmen gehören und wer sie hören darf, sollten die Sprecher entscheiden.

## Und bei dir?
Auch in Deutschland gibt es kleine Sprachen: Sorbisch, Nordfriesisch, Saterfriesisch, Romanes und Niederdeutsch. Frag in deiner Familie nach einem Wort, das nur die Großeltern benutzen. Schreib es auf und benutze es morgen einmal.
''',
    category: 'Schrift und Sprache',
    type: 'article',
    tags: ['Sprache', 'Hebräisch', 'Hawaii', 'Bedrohte Sprachen'],
    createdAt: DateTime(2026, 12, 13),
  ),
  KnowledgeEntry(
    id: 'urs_006',
    world: 'ursprung',
    title: 'Ein Buch aus Island: Woher wir Odin und Thor kennen',
    description:
        'Fast alles, was wir über die Götter des Nordens lesen, hängt an '
        'wenigen Handschriften. Christen schrieben sie auf, lange nach der '
        'Taufe.',
    fullContent: '''
Wer von Odin, Thor und dem Ende der Welt erzählt, stützt sich meist auf zwei Bücher aus Island. Beide heißen heute Edda, und beide wären fast verloren gegangen.

## Fünfundvierzig Blätter
1643 bekam der isländische Bischof Brynjólfur Sveinsson eine alte Handschrift in die Hände. Sie besteht aus 45 Blättern Pergament, klein und dicht beschrieben, um 1270 entstanden. Acht Blätter fehlen, niemand weiß, was darauf stand. Für die meisten Lieder darin gibt es keine zweite Quelle. Der Bischof schenkte die Handschrift 1662 dem dänischen König. Daher kommt ihr Name Codex Regius, königliches Buch. 1971 gab Dänemark sie an Island zurück. Einem Flugzeug vertraute man sie nicht an, sie reiste mit einem Schiff und militärischer Begleitung.

## Ein Lehrbuch für Dichter
Das zweite Buch schrieb Snorri Sturluson, ein mächtiger und streitbarer Isländer, um 1220 bis 1225. Er wollte kein heiliges Buch schreiben. Es war ein Handbuch für Dichter. Deren Kunst lebte von Anspielungen: Wer Gold „Haar der Sif“ nannte, musste wissen, wie Loki Sif das Haar abschnitt. Snorri fürchtete, dass diese Geschichten in Vergessenheit geraten, und erzählte sie nach. 1241 wurde er im Streit um die Macht ermordet.

## Was das für uns bedeutet
Island war seit dem Jahr 1000 christlich. Snorri schrieb also über Götter, an die um ihn herum seit mehr als zweihundert Jahren niemand mehr glauben sollte. Er macht sie am Anfang seines Buches sogar zu Menschen aus Troja. Manche Forscher fragen sich bei einzelnen Stellen, ob christliche Bilder eingeflossen sind, etwa beim Weltende. Andere halten viele Lieder für deutlich älter als ihre Niederschrift. Sicher ist: Wir hören die alten Geschichten durch das Ohr des 13. Jahrhunderts.

Wie die Menschen wirklich opferten und beteten, sagen die Bücher kaum. Dafür braucht man Gräber, Ortsnamen, Runensteine und kleine Anhänger in Form von Thors Hammer.

## Falsche Freunde
Im 19. Jahrhundert wollte man in Deutschland aus der Edda eine „germanische Bibel“ machen. Auch der Übersetzer Karl Simrock nahm die nordischen Götter für die Deutschen in Anspruch. Später benutzten die Nationalsozialisten die Bilder für ihre Rassenlehre. In den Liedern selbst steht davon nichts. Dort geht es um Gastfreundschaft, Neugier, Streit und darum, dass auch Götter sterben.

## Lies selbst
Fang mit dem Lied der Seherin an, es heißt Völuspá. Oder nimm die Geschichte, wie Thor sich als Braut verkleidet, um seinen Hammer zurückzuholen. Sie heißt Thrymskvidha und ist bis heute komisch.
''',
    category: 'Erzählungen der Völker',
    type: 'article',
    tags: ['Edda', 'Odin', 'Thor', 'Island', 'Handschriften'],
    createdAt: DateTime(2026, 12, 13),
  ),
];
