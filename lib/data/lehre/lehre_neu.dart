// Teachings on checking claims, chaos, learning and Plato's Republic.

import 'lehre.dart';

const List<Lehre> lehrenNeu = [
  Lehre(
    id: "behauptungen_pruefen",
    world: "materie",
    title: "Behauptungen prüfen",
    author: "Weltenbibliothek",
    intro:
        "Jeden Tag kommen Nachrichten, Bilder und Sprachnachrichten bei dir an. Manche stimmen, manche sind halb wahr, manche erfunden. Du musst dafür kein Journalist sein. Mit ein paar Handgriffen findest du in wenigen Minuten heraus, worauf eine Behauptung steht. Es geht nicht darum, niemandem mehr zu glauben. Es geht darum, selbst nachzusehen.",
    lessons: [
      Lektion(
        title: "Was genau wird behauptet?",
        kern:
            "Du kannst nur prüfen, was als klarer Satz dasteht.",
        erklaerung:
            "Viele Nachrichten bestehen aus Stimmung und Andeutung. „Sie wollen uns alles nehmen“ lässt sich nicht nachsehen. „Das Gesetz verbietet ab Januar Bargeld über 1.000 Euro“ dagegen schon. Wenn du die Aussage in einen einfachen Satz mit Wer, Was und Wann übersetzt, merkst du oft sofort, ob überhaupt etwas Prüfbares übrig bleibt.",
        schritte: [
          "Schreib die Behauptung in einem Satz auf.",
          "Setz ein: Wer, was, wann, wo.",
          "Trenne die Tatsache von der Meinung darüber.",
          "Prüfe immer nur einen Satz auf einmal.",
        ],
        beispiel:
            "In der Familiengruppe steht: „Die Banken machen dicht, holt euer Geld.“ Auf Nachfrage bleibt übrig: Eine Filiale im Nachbarort schließt zum Jahresende. Das stimmt. Alles andere war Angst.",
        uebung:
            "Nimm eine Nachricht von heute und mach daraus einen einzigen prüfbaren Satz.",
      ),
      Lektion(
        title: "Wer hat es zuerst gesagt?",
        kern:
            "Geh zurück, bis du beim Ursprung stehst.",
        erklaerung:
            "Hundert Seiten mit derselben Meldung sind oft nur eine Quelle, hundertmal abgeschrieben. Wichtig ist das Original: die Studie, das Gesetz, die Rede, das Aktenblatt. Dort steht häufig etwas anderes oder Vorsichtigeres als in der Überschrift. Fehlt jeder Hinweis auf den Ursprung, ist das selbst schon eine Auskunft.",
        schritte: [
          "Folge den Links im Text bis zur ersten Quelle.",
          "Suche einen auffälligen Satz in Anführungszeichen.",
          "Lies im Original den Abschnitt vor und nach dem Zitat.",
          "Notiere, wer dort spricht und in welcher Rolle.",
        ],
        beispiel:
            "Eine Überschrift sagt: „Forscher beweisen, Kaffee macht klug.“ In der Studie steht, dass 40 Personen in einem Test etwas schneller waren und man das an mehr Menschen wiederholen müsste.",
        uebung:
            "Such zu einer Überschrift von heute das Original. Schreib auf, was dort anders klingt.",
      ),
      Lektion(
        title: "Wer verdient daran?",
        kern:
            "Ein Interesse macht eine Aussage nicht falsch, aber du solltest es kennen.",
        erklaerung:
            "Firmen bezahlen Studien, Parteien bezahlen Werbung, und auch Kanäle mit geheimem Wissen verkaufen oft Bücher, Kurse oder Pulver. Das gilt für große Medien genauso wie für kleine. Wer sein Interesse offen nennt, verdient mehr Vertrauen als jemand, der es versteckt.",
        schritte: [
          "Lies das Impressum oder die Beschreibung des Kanals.",
          "Frag: Was soll ich danach tun, kaufen oder wählen?",
          "Such bei Studien nach dem Absatz über Geldgeber.",
          "Vergleiche mit jemandem, der das Gegenteil will.",
        ],
        beispiel:
            "Ein Video warnt vor Leitungswasser. Unter dem Video steht ein Link zu einem Filter für 900 Euro, und der Sprecher bekommt einen Anteil.",
        uebung:
            "Schau bei drei Seiten, die du oft liest, nach, wem sie gehören.",
      ),
      Lektion(
        title: "Sieh zur Seite",
        kern:
            "Bleib nicht auf der Seite, sondern schau, was andere über sie schreiben.",
        erklaerung:
            "Menschen, die beruflich Fakten prüfen, verlassen eine unbekannte Seite oft schon nach wenigen Sekunden. Sie öffnen neue Fenster und suchen dort nach dem Namen der Seite und nach der Behauptung. Eine schöne Gestaltung oder viele Fußnoten sagen wenig. Was unabhängige Stellen darüber schreiben, sagt viel.",
        schritte: [
          "Öffne zwei neue Fenster.",
          "Such im ersten nach dem Namen der Quelle.",
          "Such im zweiten nach der Behauptung und dem Wort Faktencheck oder Studie.",
          "Vergleiche mindestens zwei Stellen, die nichts miteinander zu tun haben.",
        ],
        beispiel:
            "Ein „Institut für Gesundheitsfreiheit“ klingt amtlich. Die Suche zeigt: Es besteht aus einer Person und einem Laden.",
        uebung:
            "Probier das heute mit einer Seite aus, die du noch nicht kennst.",
      ),
      Lektion(
        title: "Bilder erzählen nicht immer ihre Geschichte",
        kern:
            "Oft ist ein Bild echt, aber es gehört zu einem anderen Tag oder Ort.",
        erklaerung:
            "Die einfachste Täuschung braucht keine Technik. Man nimmt ein altes Foto und schreibt etwas Neues darunter. Mit der umgekehrten Bildersuche findest du, wo es schon einmal stand. Bei Bildern aus künstlicher Intelligenz lohnt ein Blick auf Hände, Schrift und Spiegelungen. Sicher ist das aber nicht, denn die Programme werden besser.",
        schritte: [
          "Lade das Bild in eine Bildersuche.",
          "Such die älteste Fundstelle.",
          "Achte auf Schilder, Wetter, Schatten und Nummernschilder.",
          "Frag nach einem zweiten Bild vom selben Ereignis.",
        ],
        beispiel:
            "Ein Foto voller Regale ohne Ware soll aus Deutschland sein. Die Bildersuche findet es zehn Jahre früher in einem anderen Land, nach einem Sturm.",
        uebung:
            "Nimm ein Bild, das dich geärgert hat, und finde heraus, wann es zum ersten Mal auftauchte.",
      ),
      Lektion(
        title: "Wann würdest du deine Meinung ändern?",
        kern:
            "Wer schon vorher weiß, was ihn überzeugen würde, lässt sich weniger leicht etwas vormachen, auch nicht von sich selbst.",
        erklaerung:
            "Wir alle suchen lieber nach dem, was uns recht gibt. Darum hilft eine Frage vor dem Suchen: Was müsste ich finden, damit ich mich geirrt habe? Wenn dir darauf nichts einfällt, geht es nicht mehr um Wissen, sondern um Zugehörigkeit. Das ist menschlich, aber gut zu wissen.",
        schritte: [
          "Schreib auf, was du vermutest.",
          "Schreib daneben, was dagegen sprechen würde.",
          "Such zuerst nach dem Zweiten.",
          "Sag am Ende offen, wie sicher du bist.",
        ],
        beispiel:
            "Jemand ist überzeugt, sein Nachbar habe die Zeitung gestohlen. Er fragt zuerst beim Verlag nach. Der Bote war krank.",
        uebung:
            "Nimm eine Überzeugung, die dir wichtig ist, und such das beste Argument dagegen.",
      ),
      Lektion(
        title: "Wenn etwas offen bleibt",
        kern:
            "„Das weiß ich nicht“ ist eine gute Antwort.",
        erklaerung:
            "Nicht alles lässt sich klären. Akten sind gesperrt, Zeugen widersprechen sich, Messungen fehlen. Dann ist es ehrlicher, die Frage offenzulassen, als eine Lücke mit einer Geschichte zu füllen. Aus „Es wurde nie erklärt“ folgt nicht, dass eine bestimmte Erklärung stimmt. Es folgt nur, dass man weiter fragen darf.",
        schritte: [
          "Trenne, was bekannt ist, von dem, was vermutet wird.",
          "Nenn bei einer Vermutung, von wem sie kommt.",
          "Schreib dazu, welches Papier oder welche Messung fehlt.",
          "Komm später wieder, denn Akten werden auch freigegeben.",
        ],
        beispiel:
            "Lange bestritt die US-Regierung, dass es einen Ort namens Area 51 gibt. 2013 gab die CIA Unterlagen frei, die den Namen nennen. Von Außerirdischen steht dort nichts, wohl aber von geheimen Flugzeugen.",
        uebung:
            "Erzähl jemandem etwas, das du spannend findest, und sag dabei genau, was davon du weißt und was du nur vermutest.",
      ),
    ],
  ),
  Lehre(
    id: "chaos_ordnung",
    world: "materie",
    title: "Chaos und Ordnung",
    author: "Weltenbibliothek",
    intro:
        "Ein Pendel mit zwei Gelenken kann niemand lange vorhersagen. Ein Vogelschwarm hat keinen Anführer und fliegt trotzdem wie ein einziges Wesen. Wie Ordnung zerfällt und wie sie von selbst entsteht, gehört zu den schönsten Fragen der Wissenschaft. Diese Lehre erklärt die wichtigsten Gedanken und was du im Alltag damit anfangen kannst.",
    lessons: [
      Lektion(
        title: "Kleine Ursache, große Wirkung",
        kern:
            "In manchen Systemen wächst ein winziger Unterschied so schnell, dass er nach kurzer Zeit alles verändert.",
        erklaerung:
            "Der Wetterforscher Edward Lorenz tippte 1961 eine Zahl mit drei statt sechs Stellen hinter dem Komma ein. Sein gerechnetes Wetter lief erst gleich und dann völlig anders. Die Regeln waren dieselben, nur der Anfang unterschied sich kaum. Genau das meint die Wissenschaft mit Chaos: feste Regeln, aber keine Vorhersage auf lange Sicht.",
        schritte: [
          "Frag dich, ob kleine Fehler hier wachsen oder sich ausgleichen.",
          "Plane bei wachsenden Fehlern nur kurz voraus.",
          "Schau öfter nach und steuere früh nach.",
        ],
        beispiel:
            "Beim Einparken gleicht ein kleiner Lenkfehler sich leicht aus. Beim Domino entscheidet ein Millimeter am ersten Stein, ob die ganze Reihe fällt.",
        uebung:
            "Beobachte heute etwas, bei dem eine Kleinigkeit den ganzen Tag verändert hat.",
      ),
      Lektion(
        title: "Unordnung entsteht von allein",
        kern:
            "Es gibt viel mehr unordentliche als ordentliche Zustände, darum landet alles irgendwann dort.",
        erklaerung:
            "Milch verteilt sich im Kaffee, aber nie sammelt sie sich wieder. Verboten wäre es nicht, nur unvorstellbar unwahrscheinlich. Physiker nennen das Maß dafür Entropie. Ordnung an einer Stelle kostet immer Energie und schafft anderswo Wärme. Dein Kühlschrank ist innen kalt, weil er hinten die Küche heizt.",
        schritte: [
          "Rechne bei jeder Ordnung die Pflege gleich mit ein.",
          "Räum lieber täglich kurz auf als einmal im Jahr.",
          "Verringere die Zahl der Dinge, dann gibt es weniger Wege ins Durcheinander.",
        ],
        beispiel:
            "Ein Schreibtisch mit fünf Dingen ist in einer Minute ordentlich. Mit fünfhundert Dingen ist er es nie länger als einen Tag.",
        uebung:
            "Räum eine einzige Schublade auf und schau in einer Woche noch einmal hinein.",
      ),
      Lektion(
        title: "Ordnung ohne Chef",
        kern:
            "Aus einfachen Regeln für jeden Einzelnen kann ein großes Muster entstehen, das niemand geplant hat.",
        erklaerung:
            "Ein Star im Schwarm achtet nur auf die paar Vögel neben sich: Abstand halten, gleiche Richtung, nicht zu weit weg. Daraus entsteht der ganze Tanz am Himmel. Ähnlich finden Ameisen den kürzesten Weg, und ähnlich bildet sich Eis am Fenster. Man nennt das Selbstorganisation.",
        schritte: [
          "Such die zwei oder drei Regeln, nach denen sich jeder richtet.",
          "Ändere eine Regel statt viele Menschen.",
          "Gib dem Ganzen Zeit, bis sich ein Muster zeigt.",
        ],
        beispiel:
            "Eine Firma verbietet lange Besprechungen, und niemand hält sich daran. Dann stellt sie die Stühle aus dem Raum. Die Besprechungen werden von selbst kurz.",
        uebung:
            "Beobachte an einer Treppe oder Kasse, welche unausgesprochenen Regeln alle befolgen.",
      ),
      Lektion(
        title: "Kreise, die sich verstärken oder bremsen",
        kern:
            "Wirkt ein Ergebnis auf seine Ursache zurück, entsteht ein Kreislauf.",
        erklaerung:
            "Ein Thermostat bremst: Wird es warm, geht die Heizung aus. Ein Mikrofon vor dem Lautsprecher verstärkt: Aus einem Flüstern wird ein Pfeifen. Fast alles Lebendige besteht aus solchen Kreisen. Gefährlich wird es, wenn nur noch verstärkende übrig sind, zum Beispiel bei einer Panik an der Börse.",
        schritte: [
          "Zeichne auf, was worauf wirkt, bis der Kreis sich schließt.",
          "Frag bei jedem Kreis: Bremst er oder verstärkt er?",
          "Baue eine Bremse ein, bevor du sie brauchst.",
        ],
        beispiel:
            "Schlecht geschlafen, viel Kaffee, abends wach, wieder schlecht geschlafen. Wer den Kaffee am Nachmittag weglässt, unterbricht den Kreis an der einfachsten Stelle.",
        uebung:
            "Finde in deiner Woche einen Kreis, der sich selbst verstärkt, und die Stelle, an der du ihn unterbrechen kannst.",
      ),
      Lektion(
        title: "Der Punkt, an dem es kippt",
        kern:
            "Manches ändert sich lange kaum und dann auf einmal.",
        erklaerung:
            "Wasser wird bei 99 Grad immer heißer und bei 100 Grad zu Dampf. Ein Waldsee bleibt jahrelang klar, obwohl Dünger hineinläuft, und wird dann in einem Sommer trüb. Zurück geht es oft nicht auf demselben Weg. Man muss viel mehr Dünger weglassen, als vorher nötig war, damit er klar geblieben wäre.",
        schritte: [
          "Achte auf Anzeichen: größere Schwankungen und längere Erholung.",
          "Halte Abstand von der Grenze, auch wenn gerade alles gut geht.",
          "Hab einen Plan für danach.",
        ],
        beispiel:
            "Eine Freundschaft verträgt viele kleine Enttäuschungen. Dann kommt eine, die kleiner ist als alle vorher, und der andere meldet sich nicht mehr.",
        uebung:
            "Überleg, wo in deinem Leben gerade viel auf einmal auf der Kippe steht, und nimm eine Sache weg.",
      ),
      Lektion(
        title: "Mit dem Ungewissen leben",
        kern:
            "Wo man nicht vorhersagen kann, hilft Vorbereitung mehr als Planung.",
        erklaerung:
            "Ein fester Plan ist gut, solange die Welt mitspielt. Danach zählen Vorrat, Übung und mehrere Wege zum Ziel. Die Natur macht es vor: Ein gemischter Wald übersteht Sturm und Käfer besser als einer mit nur einer Baumart. Das sieht unordentlicher aus, hält aber länger.",
        schritte: [
          "Halte von Wichtigem immer eine Reserve.",
          "Hab für dein Ziel zwei verschiedene Wege.",
          "Probier Neues klein aus, bevor du alles darauf setzt.",
          "Schau nach jedem Versuch, was du gelernt hast.",
        ],
        beispiel:
            "Ein Café verkauft im Sommer Eis. Als der Sommer verregnet, rettet es die Suppe, die eigentlich nur ein Versuch war.",
        uebung:
            "Such dir eine Sache, von der du ganz abhängst, und finde dafür einen zweiten Weg.",
      ),
    ],
  ),
  Lehre(
    id: "gehirn_lernen",
    world: "materie",
    title: "So lernt dein Gehirn",
    author: "Weltenbibliothek",
    intro:
        "In deinem Kopf arbeiten rund 86 Milliarden Nervenzellen. Wenn du etwas lernst, verändern sich die Verbindungen zwischen ihnen. Das geht ein Leben lang. Diese Lehre zeigt, was Forscher über gutes Lernen herausgefunden haben. Merktricks wie den Gedächtnispalast findest du in der Lehre „Gedächtnis der Gelehrten“.",
    lessons: [
      Lektion(
        title: "Abrufen statt noch einmal lesen",
        kern:
            "Jedes Mal, wenn du etwas aus dem Kopf holst, sitzt es danach fester.",
        erklaerung:
            "Wer einen Text dreimal liest, hat das Gefühl, ihn zu können. Wer ihn einmal liest und sich dann selbst abfragt, weiß nach einer Woche deutlich mehr. Das hat sich in vielen Versuchen gezeigt. Es fühlt sich nur schwerer an. Genau diese Anstrengung macht den Unterschied.",
        schritte: [
          "Lies einen Abschnitt.",
          "Klapp das Buch zu.",
          "Schreib auf, was du noch weißt.",
          "Vergleiche und hol nur das Fehlende nach.",
        ],
        beispiel:
            "Eine Schülerin markiert nicht mehr bunt, sondern schreibt sich Fragen an den Rand. Vor der Prüfung deckt sie den Text ab und beantwortet sie.",
        uebung:
            "Lies heute einen kurzen Artikel und erzähl ihn danach aus dem Kopf, bevor du noch einmal hineinschaust.",
      ),
      Lektion(
        title: "Mischen statt am Stück",
        kern:
            "Wer Aufgaben mischt, lernt, das Richtige auszuwählen.",
        erklaerung:
            "Zwanzig gleiche Aufgaben hintereinander gehen schnell leicht von der Hand. In der Prüfung oder im Leben steht aber niemand daneben und sagt, welcher Weg jetzt gefragt ist. Wechselst du beim Üben zwischen verschiedenen Arten, machst du zuerst mehr Fehler und kannst es am Ende besser.",
        schritte: [
          "Nimm drei verschiedene Themen statt eines.",
          "Wechsle nach wenigen Aufgaben.",
          "Frag vor jeder Aufgabe: Welche Art ist das?",
          "Lass dich von Fehlern am Anfang nicht verunsichern.",
        ],
        beispiel:
            "Ein Gitarrist übt nicht eine Stunde denselben Griff, sondern wechselt zwischen drei Liedern. Nach zwei Wochen greift er sicherer um.",
        uebung:
            "Misch heute zwei Dinge, die du sonst getrennt übst.",
      ),
      Lektion(
        title: "Fehler sind das Signal",
        kern:
            "Dein Gehirn lernt am meisten, wenn etwas anders kommt als erwartet.",
        erklaerung:
            "Nervenzellen melden, wenn eine Vorhersage nicht stimmt. Diese Überraschung stößt das Lernen an. Darum hilft es, erst zu raten und dann nachzusehen, selbst wenn du falsch liegst. Wichtig ist nur, dass du die richtige Antwort bald danach erfährst.",
        schritte: [
          "Rate, bevor du nachschlägst.",
          "Sieh gleich nach, ob es stimmt.",
          "Schreib auf, warum du falsch lagst.",
          "Probier dieselbe Frage am nächsten Tag noch einmal.",
        ],
        beispiel:
            "Vor dem Museumsbesuch raten Kinder, wie schwer ein Mammutzahn ist. Die Zahl an der Tafel vergessen sie danach nie wieder.",
        uebung:
            "Rate heute bei drei Dingen zuerst, bevor du sie nachsiehst.",
      ),
      Lektion(
        title: "Eins nach dem anderen",
        kern:
            "Zwei Dinge, die beide Denken brauchen, macht dein Kopf nicht gleichzeitig, er springt hin und her.",
        erklaerung:
            "Jeder Sprung kostet Zeit und Kraft. Schon ein Telefon, das stumm neben dir liegt, lenkt manche ab. Aufmerksamkeit ist wie ein Lichtkegel: Was außerhalb liegt, siehst du kaum, auch wenn es groß ist. In einem bekannten Versuch übersah etwa die Hälfte der Zuschauer einen Menschen im Gorillakostüm, weil sie Ballwürfe zählten.",
        schritte: [
          "Leg das Telefon in einen anderen Raum.",
          "Nimm dir eine einzige Sache für 25 Minuten vor.",
          "Mach danach fünf Minuten wirklich Pause.",
          "Schreib störende Gedanken auf einen Zettel und kümmere dich später darum.",
        ],
        beispiel:
            "Jemand braucht abends zwei Stunden für eine Steuererklärung. Am Wochenende, ohne Telefon, ist er nach vierzig Minuten fertig.",
        uebung:
            "Arbeite heute 25 Minuten an nur einer Sache und vergleiche, wie weit du gekommen bist.",
      ),
      Lektion(
        title: "Bewegung und Pausen",
        kern:
            "Lernen geht nach dem Lernen weiter.",
        erklaerung:
            "Beim Sitzen und Starren ermüdet die Aufmerksamkeit. Ein kurzer Gang an der frischen Luft bringt sie oft zurück. In einer ruhigen Pause spielt das Gehirn gerade Gelerntes noch einmal ab, so zeigen es Messungen. Wer die Pause mit neuen Bildern am Telefon füllt, nimmt ihm diese Zeit.",
        schritte: [
          "Steh nach einer halben Stunde auf.",
          "Geh ein paar Schritte, am besten draußen.",
          "Lass das Telefon dabei in der Tasche.",
          "Setz schwere Sachen auf die Zeit, in der du wach bist.",
        ],
        beispiel:
            "Eine Studentin kommt bei einem Beweis nicht weiter und geht mit dem Hund. Auf dem Rückweg fällt ihr der fehlende Schritt ein.",
        uebung:
            "Mach nach dem nächsten Lernen zehn Minuten nichts Neues, sondern geh ein Stück.",
      ),
      Lektion(
        title: "Aus Üben wird Gewohnheit",
        kern:
            "Was du am selben Ort zur selben Zeit tust, braucht bald keinen Willen mehr.",
        erklaerung:
            "Das Gehirn spart gern Kraft. Wiederholt sich etwas in derselben Umgebung, läuft es immer mehr von allein ab. In einer Studie dauerte das im Schnitt rund 66 Tage, bei manchen nur wenige Wochen, bei anderen viel länger. Ein ausgelassener Tag machte dabei nichts kaputt.",
        schritte: [
          "Häng die neue Sache an etwas, das du ohnehin täglich tust.",
          "Fang so klein an, dass du nicht Nein sagen kannst.",
          "Leg dir am Abend alles bereit.",
          "Mach nach einem ausgelassenen Tag einfach weiter.",
        ],
        beispiel:
            "Nach dem Zähneputzen lernt jemand drei Vokabeln. Es dauert eine Minute. Nach einem Jahr sind es über tausend.",
        uebung:
            "Such dir eine Sache von einer Minute und verbinde sie ab heute mit dem Morgenkaffee.",
      ),
    ],
  ),
  Lehre(
    id: "platon_staat",
    world: "ursprung",
    title: "Platon: Der Staat",
    author: "Platon",
    year: "um 375 v. Chr.",
    textAsset: "assets/bibliothek/platon_staat.json",
    source:
        "Übersetzung von W. S. Teuffel und W. Wiegand (1855/56), gemeinfrei",
    intro:
        "Sokrates und seine Freunde reden eine Nacht lang über die Frage, was Gerechtigkeit ist. Dabei erfinden sie eine ganze Stadt, streiten über Macht, Lüge, Geld und Erziehung und erzählen das berühmteste Bild der Philosophie: die Höhle. Manches darin ist großartig, manches erschreckend. Du kannst das ganze Buch hier auf Deutsch lesen.",
    lessons: [
      Lektion(
        title: "Der unsichtbare Ring",
        kern:
            "Wärst du auch dann gerecht, wenn es niemand sehen könnte?",
        erklaerung:
            "Im zweiten Buch erzählt Glaukon von dem Hirten Gyges. Er findet einen Ring, der unsichtbar macht, verführt die Königin, tötet den König und nimmt sich das Reich. Glaukon behauptet: Jeder würde so handeln. Menschen seien nur gerecht, weil sie Strafe fürchten. Platon braucht das ganze Buch, um darauf zu antworten. Für ihn ist Unrecht wie eine Krankheit der Seele, auch wenn es keiner merkt.",
        schritte: [
          "Stell dir die Sache ohne Zuschauer vor.",
          "Frag dich, was du dann tun würdest.",
          "Frag weiter, wer du danach wärst.",
          "Handle so, dass du es dir selbst erzählen magst.",
        ],
        beispiel:
            "Im leeren Bus liegt eine Geldbörse. Niemand sieht zu. Was du jetzt tust, sagt dir mehr über dich als jedes Lob.",
        uebung:
            "Tu heute etwas Gutes und erzähl niemandem davon.",
      ),
      Lektion(
        title: "Die Höhle",
        kern:
            "Wir halten leicht die Schatten für die Welt.",
        erklaerung:
            "Menschen sitzen gefesselt in einer Höhle und sehen nur Schatten an der Wand. Einer wird befreit, dreht sich um und steigt hinauf ins Licht. Es blendet ihn, und er braucht lange, bis er etwas erkennt. Als er zurückkehrt und davon erzählt, lachen ihn die anderen aus. Das steht am Anfang des siebenten Buches. Es erklärt, warum Lernen wehtun kann und warum man dabei Geduld mit anderen braucht.",
        schritte: [
          "Frag bei einem Bild: Wer hält hier etwas vor das Licht?",
          "Such die Sache selbst, nicht nur den Bericht darüber.",
          "Gib dir Zeit, wenn etwas Neues dich blendet.",
          "Sprich mit denen, die es noch nicht sehen, ohne dich über sie zu stellen.",
        ],
        beispiel:
            "Wer zum ersten Mal in einem Land lebt, das er nur aus dem Fernsehen kannte, merkt, wie wenig das Bild mit den Menschen dort zu tun hatte.",
        uebung:
            "Such heute zu einem Bild aus den Nachrichten eine zweite Ansicht desselben Ortes.",
      ),
      Lektion(
        title: "Drei Teile der Seele",
        kern:
            "In dir reden Vernunft, Mut und Begehren, und gut geht es dir, wenn sie sich einig sind.",
        erklaerung:
            "Platon vergleicht den Menschen mit einer Stadt. Ein Teil denkt, ein Teil kämpft und ein Teil will essen, schlafen und besitzen. Keiner davon ist schlecht. Gerecht ist ein Mensch, wenn jeder Teil tut, was seine Aufgabe ist, und das Denken die Richtung zeigt. Das steht im vierten Buch.",
        schritte: [
          "Halte bei einem inneren Streit kurz an.",
          "Gib jeder Stimme einen Satz.",
          "Frag, was jede von ihnen schützen will.",
          "Lass die Vernunft entscheiden, ohne die anderen zu beschimpfen.",
        ],
        beispiel:
            "Abends sagt das Begehren: noch eine Folge. Der Ärger sagt: Du hast nie genug Willen. Die Vernunft sagt: Morgen um sechs klingelt der Wecker, schlaf jetzt.",
        uebung:
            "Schreib zu einer Entscheidung von heute auf, was die drei Stimmen sagen.",
      ),
      Lektion(
        title: "Wie ein Staat kippt",
        kern:
            "Aus zu viel Freiheit ohne Maß kann ein Tyrann werden, warnt Platon.",
        erklaerung:
            "Im achten Buch beschreibt er, wie eine Ordnung in die nächste übergeht. Erst zählt Ehre, dann Geld, dann will jeder alles dürfen, und schließlich ruft das Volk nach einem starken Beschützer. Der verspricht viel, braucht ständig Feinde und beginnt Kriege, damit man einen Anführer nötig hat. Platon mochte die Demokratie nicht, sie hatte seinen Lehrer Sokrates zum Tod verurteilt. Seine Beschreibung des Tyrannen liest sich trotzdem wie heute geschrieben.",
        schritte: [
          "Achte darauf, wer für alles einen Schuldigen nennt.",
          "Frag, ob ein Führer den Streit braucht.",
          "Schütze Gerichte und freie Zeitungen, auch wenn sie dich ärgern.",
          "Lies die Stelle selbst und urteile, wo Platon recht hat und wo nicht.",
        ],
        beispiel:
            "Ein Vereinsvorstand redet ständig von Verrätern. Solange alle nach ihnen suchen, fragt keiner nach der Kasse.",
        uebung:
            "Lies heute ein Stück aus dem achten Buch und streich dir einen Satz an, der zu heute passt.",
      ),
      Lektion(
        title: "Die edle Lüge und die Zensur",
        kern:
            "Auch ein großer Denker kann Gefährliches vorschlagen.",
        erklaerung:
            "Platons beste Stadt ist kein Ort, an dem du leben möchtest. Dichter werden zensiert, Kinder den Eltern genommen, und den Bürgern erzählt man im dritten Buch eine Lüge, damit sie ihren Platz annehmen. Manche lesen das als ernsten Plan, andere als Gedankenspiel. Karl Popper sah darin 1945 einen Vorläufer der Diktatur.",
        schritte: [
          "Trenne einen klugen Gedanken von dem, was daraus gemacht wird.",
          "Frag bei jeder schönen Ordnung: Wer darf nicht mitreden?",
          "Misstraue jeder Lüge, die angeblich zu deinem Besten ist.",
          "Lies auch die Gegner eines Buches.",
        ],
        beispiel:
            "Ein Chef verschweigt seinen Leuten schlechte Zahlen, um sie nicht zu beunruhigen. Als es herauskommt, glaubt ihm niemand mehr, auch nicht die guten.",
        uebung:
            "Such in einem Text, den du bewunderst, eine Stelle, der du widersprichst.",
      ),
    ],
  ),
];
