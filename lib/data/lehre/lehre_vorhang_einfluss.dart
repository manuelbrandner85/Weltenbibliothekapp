import 'lehre.dart';

/// Teachings of the world Vorhang: influence, negotiation, rhetoric and
/// strategy. Written in our own words, each lesson shows how to protect
/// yourself when someone uses the idea on you.
const List<Lehre> lehrenVorhangEinfluss = [
  Lehre(
    id: "hebel_ueberzeugung",
    world: "vorhang",
    title: "Die sechs Hebel der Überzeugung",
    author: "Weltenbibliothek nach der Forschung von Robert Cialdini",
    intro:
        "Menschen entscheiden selten nur mit dem Verstand. Oft folgen wir "
        "kurzen inneren Regeln, die uns im Alltag Zeit sparen. Der "
        "Sozialpsychologe Robert Cialdini hat diese Regeln untersucht und "
        "zuerst sechs, später sieben Hebel beschrieben. Wer sie kennt, kann "
        "fair überzeugen und merkt schneller, wenn jemand sie gegen ihn "
        "einsetzt.",
    lessons: [
      Lektion(
        title: "Gegenseitigkeit",
        kern:
            "Wer etwas bekommt, fühlt sich verpflichtet, etwas zurückzugeben.",
        erklaerung:
            "Geben und Nehmen hält Gemeinschaften zusammen. Deshalb spüren "
            "wir eine Schuld, sobald uns jemand etwas schenkt. Das gilt auch "
            "für kleine Dinge wie eine Probe, einen Gefallen oder ein "
            "Zugeständnis. Die Schuld fühlt sich oft größer an als das "
            "Geschenk selbst. Fair genutzt heißt: zuerst echten Wert geben, "
            "ohne Bedingung. Unfair wird es, wenn das Geschenk nur ein Köder "
            "ist.",
        schritte: [
          "Gib zuerst etwas, das dem anderen wirklich nützt.",
          "Mach es persönlich und passend, nicht beliebig.",
          "Verlange nichts im selben Atemzug zurück.",
          "Nimm Dank an, ohne die Gabe kleinzureden.",
        ],
        beispiel:
            "Eine Kollegin hilft dir ungefragt beim Bericht. Eine Woche "
            "später bittet sie dich, ihre Schicht zu übernehmen. Du sagst "
            "fast automatisch ja, obwohl es dir schlecht passt.",
        uebung:
            "Tu heute einer Person einen kleinen Gefallen, ohne etwas zu "
            "erwarten, und achte darauf, wie sie reagiert.",
        schutz:
            "Frag dich bei einem Geschenk: Ist das eine echte Gabe oder ein "
            "Werkzeug? Wenn es ein Werkzeug war, schuldest du nichts. Du "
            "kannst danken und trotzdem nein sagen.",
      ),
      Lektion(
        title: "Verpflichtung und Beständigkeit",
        kern: "Wer einmal ja gesagt hat, möchte bei diesem Ja bleiben.",
        erklaerung:
            "Wir wollen vor uns und anderen stimmig wirken. Deshalb halten "
            "wir an Entscheidungen fest, auch wenn sich die Lage ändert. "
            "Besonders stark wirkt ein Ja, das freiwillig, öffentlich oder "
            "schriftlich gegeben wurde. Ein kleines erstes Ja öffnet oft den "
            "Weg für ein größeres. Fair genutzt hilft das, gute Vorsätze "
            "durchzuhalten. Unfair wird es, wenn man jemanden Schritt für "
            "Schritt in etwas hineinzieht, das er nie gewollt hätte.",
        schritte: [
          "Bitte um eine kleine, ehrliche Zusage statt einer großen.",
          "Lass die Person das Ziel selbst aussprechen oder aufschreiben.",
          "Erinnere freundlich an das, was sie selbst gesagt hat.",
          "Lass jederzeit einen Ausstieg ohne Gesichtsverlust zu.",
        ],
        beispiel:
            "Ein Verkäufer fragt erst: „Ist Ihnen Sicherheit wichtig?“ Du "
            "sagst ja. Später heißt es: „Dann wollen Sie sicher das teure "
            "Paket.“ Ein Nein fühlt sich plötzlich wie Widerspruch zu dir "
            "selbst an.",
        uebung:
            "Schreib heute ein kleines Ziel auf und zeig es einer Person, "
            "der du vertraust.",
        schutz:
            "Achte auf ein ungutes Gefühl im Bauch, wenn du nur noch "
            "zustimmst, um konsequent zu wirken. Frag dich: Würde ich mich "
            "heute mit meinem jetzigen Wissen wieder so entscheiden? Wenn "
            "nicht, darfst du deine Meinung ändern.",
      ),
      Lektion(
        title: "Soziale Bestätigung",
        kern: "Wenn wir unsicher sind, schauen wir, was andere tun.",
        erklaerung:
            "Die Menge gibt uns einen schnellen Hinweis, was richtig sein "
            "könnte. Das ist oft sinnvoll, etwa bei einem vollen Lokal in "
            "einer fremden Stadt. Am stärksten wirkt es, wenn wir unsicher "
            "sind und die anderen uns ähnlich scheinen. Online lässt sich "
            "dieser Eindruck leicht herstellen, mit gekauften Bewertungen "
            "oder falschen Zählern. Fair genutzt zeigt man echte Erfahrungen "
            "echter Menschen.",
        schritte: [
          "Zeig echte Stimmen von Menschen, die deinem Gegenüber ähneln.",
          "Nenne nur Zahlen und Bewertungen, die du belegen kannst.",
          "Erkläre zusätzlich, warum etwas gut ist, nicht nur, dass es viele "
              "tun.",
        ],
        beispiel:
            "Ein Video hat Tausende Likes, also teilst du es. Später stellt "
            "sich heraus, dass die Aussage falsch war. Die vielen Likes haben "
            "dein eigenes Prüfen ersetzt.",
        uebung:
            "Prüf heute bei einer Bewertung oder einem Trend, wer genau "
            "dahintersteht und ob das echt sein kann.",
        schutz:
            "Viele Menschen können sich gemeinsam irren. Achte auf "
            "Bewertungen, die alle gleich klingen oder plötzlich auftauchen. "
            "Frag dich: Würde ich das auch tun, wenn niemand sonst es täte?",
      ),
      Lektion(
        title: "Sympathie",
        kern: "Wir sagen leichter ja zu Menschen, die wir mögen.",
        erklaerung:
            "Sympathie entsteht durch Ähnlichkeit, ehrliche Komplimente, "
            "gemeinsame Ziele und Vertrautheit. Wer uns ähnlich ist, dem "
            "trauen wir schneller. Das ist menschlich und oft gut. Es wird "
            "heikel, wenn Nähe nur gespielt wird, um etwas zu verkaufen. "
            "Fair heißt: echtes Interesse zeigen und echte Gemeinsamkeiten "
            "finden.",
        schritte: [
          "Hör zu und such echte Gemeinsamkeiten.",
          "Sag ehrlich, was du am anderen schätzt.",
          "Arbeite an einem gemeinsamen Ziel statt gegeneinander.",
          "Bleib du selbst, statt dich zu verstellen.",
        ],
        beispiel:
            "Ein Anrufer stammt angeblich aus deiner Heimatstadt und lacht "
            "über dieselben Dinge wie du. Nach zehn Minuten fühlt sich ein "
            "Vertragsabschluss wie ein Gefallen unter Freunden an.",
        uebung: "Sag heute einer Person ein ehrliches, konkretes Lob.",
        schutz:
            "Wenn du jemanden ungewöhnlich schnell magst, trenn die Person "
            "vom Angebot. Frag dich: Würde ich das auch von einem Fremden "
            "kaufen, den ich nicht mag? Nur das Angebot zählt.",
      ),
      Lektion(
        title: "Autorität",
        kern: "Wir folgen gern Menschen, die wie Fachleute wirken.",
        erklaerung:
            "Echtes Fachwissen zu nutzen ist klug, wir können nicht alles "
            "selbst prüfen. Doch oft reichen schon Zeichen von Autorität: ein "
            "Titel, ein Kittel, eine Uniform, ein selbstsicherer Ton. Diese "
            "Zeichen lassen sich leicht fälschen. Fair genutzt zeigt man "
            "echte Kenntnis offen und nennt auch eigene Grenzen. Wer eine "
            "kleine Schwäche zugibt, wirkt oft sogar glaubwürdiger.",
        schritte: [
          "Zeig deine echte Erfahrung, bevor du Rat gibst.",
          "Nenne Quellen, die andere selbst prüfen können.",
          "Gib offen zu, wo dein Wissen endet.",
        ],
        beispiel:
            "Eine Nachricht kommt angeblich von der Bank, mit Logo und "
            "strengem Ton. Sie fordert dich auf, sofort Daten zu bestätigen. "
            "Der amtliche Eindruck ersetzt die Frage, ob sie echt ist.",
        uebung:
            "Prüf heute bei einem „Experten“ in deinem Feed, welche echte "
            "Ausbildung oder Erfahrung er hat.",
        schutz:
            "Stell zwei Fragen: Ist diese Person wirklich Fachmann auf genau "
            "diesem Gebiet? Und hat sie einen Vorteil, wenn ich ihr folge? "
            "Bei Banken und Ämtern rufst du selbst über die bekannte Nummer "
            "zurück.",
      ),
      Lektion(
        title: "Knappheit",
        kern: "Was selten oder bald weg ist, wirkt wertvoller.",
        erklaerung:
            "Wir fürchten Verluste stärker, als wir uns über Gewinne freuen. "
            "Deshalb macht uns „nur noch heute“ oder „nur noch drei Stück“ "
            "nervös. Unter Druck denken wir weniger genau nach. Fair ist es, "
            "auf echte Knappheit hinzuweisen, etwa auf eine echte Frist. "
            "Unfair sind erfundene Countdowns und künstliche Engpässe.",
        schritte: [
          "Nenne nur Fristen und Mengen, die wirklich stimmen.",
          "Erkläre, was jemand verliert, wenn er wartet, ehrlich und "
              "nüchtern.",
          "Lass trotzdem Zeit zum Nachdenken.",
        ],
        beispiel:
            "Im Onlineshop tickt eine Uhr: noch zehn Minuten zum Sonderpreis. "
            "Du lädst die Seite neu, und die Uhr beginnt wieder von vorn.",
        uebung:
            "Wenn dir heute ein „nur noch kurz“ begegnet, warte bewusst "
            "eine Stunde, bevor du entscheidest.",
        schutz:
            "Spürst du Eile, ist das ein Warnsignal, kein Grund zum Kaufen. "
            "Frag dich: Will ich die Sache, oder will ich nur nichts "
            "verpassen? Gute Angebote kommen wieder.",
      ),
      Lektion(
        title: "Einheit",
        kern: "Wer zu „uns“ gehört, dem vertrauen wir besonders.",
        erklaerung:
            "Diesen siebten Hebel hat Cialdini später ergänzt. Er geht tiefer "
            "als Sympathie: Es geht um ein gemeinsames Wir, etwa Familie, "
            "Heimat, Glaube oder eine geteilte Erfahrung. Wer zu uns gehört, "
            "dessen Ziele fühlen sich wie unsere eigenen an. Das stärkt "
            "Zusammenhalt. Missbraucht wird es, wenn jemand ein Wir "
            "vorspielt, um Kritik zum Verrat zu machen.",
        schritte: [
          "Benenne ehrlich, was euch wirklich verbindet.",
          "Lade andere ein, gemeinsam etwas zu schaffen.",
          "Lass Kritik innerhalb der Gruppe ausdrücklich zu.",
        ],
        beispiel:
            "Eine Gruppe im Netz nennt sich „die Aufgewachten“. Wer eine "
            "Frage stellt, gilt sofort als Gegner. Das Wir-Gefühl ersetzt "
            "jede Prüfung.",
        uebung:
            "Überleg heute, zu welchem Wir du gehörst, und ob dort Zweifel "
            "erlaubt sind.",
        schutz:
            "Ein echtes Wir hält Fragen aus. Wenn Zweifel als Verrat gelten, "
            "wird das Wir als Hebel benutzt. Prüf die Sache so, als käme sie "
            "von Fremden.",
      ),
      Lektion(
        title: "Alle Hebel erkennen",
        kern: "Wer die Hebel benennen kann, verliert seine Angst vor ihnen.",
        erklaerung:
            "In der Praxis treten die Hebel selten allein auf. Ein gutes "
            "Verkaufsgespräch verbindet oft Sympathie, Autorität und "
            "Knappheit. Je mehr Hebel gleichzeitig ziehen, desto mehr Druck "
            "entsteht. Der wichtigste Schutz ist ein kurzer Halt: benennen, "
            "was gerade passiert. Danach kannst du ruhig auf die Sache selbst "
            "schauen.",
        schritte: [
          "Halte kurz inne, wenn du dich gedrängt fühlst.",
          "Benenne leise den Hebel: Geschenk, Zusage, Menge, Sympathie, "
              "Titel, Eile oder Wir.",
          "Trenn den Hebel von der eigentlichen Sache.",
          "Entscheide nur nach der Sache, mit Zeit und mit Abstand.",
        ],
        beispiel:
            "Ein freundlicher Berater schenkt dir eine Beratung, zeigt "
            "Kundenstimmen und sagt, das Angebot gelte nur bis Freitag. Du "
            "zählst still drei Hebel und bittest um die Unterlagen zum "
            "Nachlesen.",
        uebung:
            "Nimm heute eine Werbung und finde darin mindestens zwei Hebel.",
        schutz:
            "Ein guter Satz für jede Lage lautet: „Ich schlafe eine Nacht "
            "darüber.“ Wer das nicht akzeptiert, hat dir etwas verraten. "
            "Ehrliche Angebote halten Bedenkzeit aus.",
      ),
    ],
  ),
  Lehre(
    id: "verhandeln",
    world: "vorhang",
    title: "Verhandeln wie Profis",
    author: "Weltenbibliothek nach dem Harvard-Konzept",
    intro:
        "Verhandeln heißt nicht, den anderen zu besiegen. Das Harvard-Konzept "
        "wurde an der Harvard-Universität entwickelt und durch Roger Fisher "
        "und William Ury bekannt. Es zeigt, wie man in der Sache klar und zu "
        "Menschen freundlich bleibt. Dazu kommen hier einige bewährte "
        "Werkzeuge und die häufigsten harten Taktiken, die du erkennen "
        "solltest.",
    lessons: [
      Lektion(
        title: "Menschen und Probleme trennen",
        kern: "Sei weich zu den Menschen und klar in der Sache.",
        erklaerung:
            "In jeder Verhandlung sitzen Menschen mit Gefühlen, Ängsten und "
            "Stolz. Wird die Sache persönlich, verteidigen alle nur noch ihr "
            "Gesicht. Deshalb trennt man die Beziehung vom Streitpunkt. Man "
            "darf hart über Zahlen reden und trotzdem respektvoll bleiben. "
            "Gefühle werden benannt statt verdrängt.",
        schritte: [
          "Sprich über das Problem, nicht über den Charakter des anderen.",
          "Sag, wie es dir geht, in Ich-Sätzen.",
          "Wiederhole, was der andere gesagt hat, bevor du antwortest.",
          "Setzt euch gedanklich auf dieselbe Seite des Tisches.",
        ],
        beispiel:
            "Statt „Du bist immer unzuverlässig“ sagst du: „Die Lieferung "
            "kam zweimal zu spät, und das bringt mich bei meinem Kunden in "
            "Not. Wie lösen wir das?“",
        uebung:
            "Formuliere heute einen Vorwurf in einen Satz über das Problem "
            "um.",
        schutz:
            "Wird es persönlich, nimm es als Taktik oder als Stress des "
            "anderen, nicht als Wahrheit über dich. Hol das Gespräch ruhig "
            "zur Sache zurück. Du musst auf Angriffe nicht eingehen.",
      ),
      Lektion(
        title: "Interessen statt Positionen",
        kern:
            "Hinter jeder Forderung steckt ein Grund, und dort liegt die "
            "Lösung.",
        erklaerung:
            "Eine Position ist das, was jemand fordert. Ein Interesse ist "
            "der Grund, warum er es fordert. Positionen schließen sich oft "
            "aus, Interessen selten. Wer nach dem Warum fragt, findet mehr "
            "Wege. Typische Interessen sind Sicherheit, Anerkennung, Geld, "
            "Zeit und Ruhe.",
        schritte: [
          "Frag offen: „Was ist dir daran wichtig?“",
          "Schreib deine eigenen Interessen auf, nicht nur deine Forderung.",
          "Such Interessen, die ihr beide habt.",
          "Sprich über die Interessen, bevor ihr über Zahlen redet.",
        ],
        beispiel:
            "Zwei Geschwister streiten um das Auto am Samstag. Eine braucht "
            "es morgens zum Einkaufen, der andere abends für ein Konzert. Am "
            "Ende bekommen beide, was sie brauchen.",
        uebung:
            "Frag heute bei einer Meinungsverschiedenheit einmal ruhig nach "
            "dem Warum.",
        schutz:
            "Manche verstecken ihre Interessen und beharren nur auf "
            "Positionen. Dann frag weiter nach oder nenne deine Vermutung "
            "offen. Gib selbst nicht alle Interessen preis, bevor du dem "
            "anderen vertraust.",
      ),
      Lektion(
        title: "Optionen erfinden",
        kern: "Erst Ideen sammeln, dann entscheiden.",
        erklaerung:
            "Viele Verhandlungen scheitern, weil nur eine Lösung auf dem "
            "Tisch liegt. Dann gibt es nur Gewinner und Verlierer. Besser ist "
            "es, zuerst viele Möglichkeiten zu sammeln, ohne sie sofort zu "
            "bewerten. Oft lässt sich der Kuchen vergrößern, bevor man ihn "
            "teilt. Dinge, die einer Seite wenig kosten und der anderen viel "
            "bringen, sind besonders wertvoll.",
        schritte: [
          "Sammle gemeinsam Ideen, ohne gleich zu urteilen.",
          "Such Dinge, die dir wenig kosten und dem anderen viel nützen.",
          "Kombiniere Ideen zu Paketen.",
          "Bewerte erst danach, was für beide passt.",
        ],
        beispiel:
            "Eine Firma kann kein höheres Gehalt zahlen. Im Gespräch kommen "
            "ein Tag Homeoffice, eine Weiterbildung und ein späterer "
            "Gehaltstermin auf den Tisch. Am Ende sind beide zufrieden.",
        uebung:
            "Schreib für ein offenes Problem heute fünf mögliche Lösungen "
            "auf, auch verrückte.",
        schutz:
            "Wer dir nur „Nimm es oder lass es“ anbietet, verengt künstlich. "
            "Bring selbst neue Möglichkeiten ins Spiel. Prüf jedes Paket "
            "einzeln, damit nichts Wichtiges darin versteckt wird.",
      ),
      Lektion(
        title: "Neutrale Kriterien",
        kern: "Entscheidet nach einem fairen Maßstab, nicht nach Willenskraft.",
        erklaerung:
            "Wenn zwei nur ihren Willen gegeneinander stellen, gewinnt der "
            "Sturere. Das schadet der Beziehung. Besser ist ein Maßstab, den "
            "beide anerkennen. Das können Marktpreise, Gutachten, Gesetze, "
            "übliche Regeln oder frühere Fälle sein. Dann geht es um Fakten, "
            "nicht um Gesichtsverlust.",
        schritte: [
          "Frag: „Woran können wir uns beide orientieren?“",
          "Bring belegbare Vergleiche mit, etwa Preise oder Regeln.",
          "Bleib offen für den Maßstab des anderen, wenn er fair ist.",
          "Gib nur Gründen nach, nicht Druck.",
        ],
        beispiel:
            "Beim Gebrauchtwagenkauf streitet ihr über den Preis. Ihr schaut "
            "gemeinsam auf mehrere vergleichbare Angebote im Netz. Der Preis "
            "ergibt sich fast von selbst.",
        uebung:
            "Such heute für eine anstehende Entscheidung einen neutralen "
            "Vergleichswert.",
        schutz:
            "Manche bringen scheinbar neutrale Zahlen, die sie selbst "
            "ausgesucht haben. Frag nach der Quelle und such eigene "
            "Vergleiche. Ein Maßstab ist nur fair, wenn beide ihn prüfen "
            "können.",
      ),
      Lektion(
        title: "Die beste Alternative",
        kern: "Kenne deinen Plan B, bevor du verhandelst.",
        erklaerung:
            "Im Harvard-Konzept heißt das BATNA, die beste Alternative zu "
            "einer Einigung. Sie zeigt dir, ab wann ein Nein besser ist als "
            "ein schlechtes Ja. Wer eine gute Alternative hat, verhandelt "
            "ruhiger. Wer keine hat, sollte sich vorher eine schaffen. "
            "Denk auch an die Alternative der anderen Seite.",
        schritte: [
          "Schreib auf, was du tust, wenn es keine Einigung gibt.",
          "Verbessere diesen Plan B vor dem Gespräch.",
          "Leg eine Grenze fest, unter der du nicht zustimmst.",
          "Überleg, welchen Plan B dein Gegenüber hat.",
        ],
        beispiel:
            "Vor dem Gehaltsgespräch holst du dir ein zweites Angebot einer "
            "anderen Firma. Im Gespräch bleibst du ruhig, weil du nicht auf "
            "dieses eine Ja angewiesen bist.",
        uebung:
            "Notiere heute für eine anstehende Verhandlung deinen Plan B in "
            "einem Satz.",
        schutz:
            "Lass dir nicht einreden, du hättest keine Wahl. Die andere Seite "
            "übertreibt ihre Alternativen oft. Prüf, was sie wirklich ohne "
            "dich tun könnte.",
      ),
      Lektion(
        title: "Anker und erstes Angebot",
        kern: "Die erste Zahl im Raum zieht alle weiteren Zahlen an.",
        erklaerung:
            "Dieser Effekt heißt Anker und ist in der Forschung gut belegt. "
            "Die erste genannte Zahl prägt, was danach als normal gilt. Wer "
            "gut vorbereitet ist, kann deshalb mit einem gut begründeten "
            "ersten Angebot beginnen. Es sollte ehrgeizig, aber vertretbar "
            "sein. Ein absurder Anker zerstört Vertrauen.",
        schritte: [
          "Kenne vorher die üblichen Werte am Markt.",
          "Nenne dein erstes Angebot mit einer kurzen Begründung.",
          "Lass Raum für Zugeständnisse.",
          "Wenn der andere zuerst ankert, setz einen eigenen Anker mit "
              "Gründen dagegen.",
        ],
        beispiel:
            "Ein Händler nennt zuerst einen sehr hohen Preis. Jeder Rabatt "
            "danach fühlt sich wie ein Gewinn an, obwohl der Endpreis immer "
            "noch hoch ist.",
        uebung:
            "Überleg heute, welche erste Zahl du bei einer Preisfrage nennen "
            "würdest und warum.",
        schutz:
            "Nimm einen extremen Anker nicht als Ausgangspunkt. Sag ruhig, "
            "dass die Zahl weit weg von jedem Vergleich liegt, und kehr zu "
            "deinen eigenen Werten zurück. Notiere dir deine Zahlen vorher.",
      ),
      Lektion(
        title: "Schweigen und Zuhören",
        kern: "Wer gut zuhört, erfährt mehr als der, der viel redet.",
        erklaerung:
            "Viele Menschen ertragen Stille schlecht und füllen sie mit "
            "Zugeständnissen. Eine kurze Pause nach einem Angebot gibt dem "
            "anderen Raum zu antworten. Aktives Zuhören zeigt Respekt und "
            "bringt Informationen. Wer wiederholt, was er gehört hat, "
            "vermeidet Missverständnisse. Fragen bringen oft mehr als "
            "Argumente.",
        schritte: [
          "Stell offene Fragen, die mit Wie oder Was beginnen.",
          "Fass zusammen, was du gehört hast.",
          "Zähl nach einem Angebot innerlich bis fünf, bevor du sprichst.",
          "Notiere wichtige Sätze des anderen.",
        ],
        beispiel:
            "Du nennst deinen Preis und schweigst. Nach einer Pause sagt der "
            "Kunde, er habe vor allem Sorge wegen der Lieferzeit. Jetzt weißt "
            "du, worum es wirklich geht.",
        uebung:
            "Lass heute in einem Gespräch eine Pause bewusst stehen, statt "
            "sie zu füllen.",
        schutz:
            "Wenn dein Gegenüber schweigt, musst du nicht nachgeben. Warte "
            "ebenfalls oder frag ruhig: „Was denkst du?“ Stille ist kein "
            "Nein.",
      ),
      Lektion(
        title: "Harte Taktiken erkennen",
        kern: "Wer eine Taktik beim Namen nennt, nimmt ihr die Kraft.",
        erklaerung:
            "Manche Verhandler setzen bewusst auf Druck. Beim guten und "
            "bösen Polizisten droht einer, und der andere wirkt wie ein "
            "Retter. Beim Zeitdruck soll eine künstliche Frist dein Nachdenken "
            "verkürzen. Bei der Salamitaktik werden nach der Einigung immer "
            "neue kleine Forderungen nachgeschoben. Auch gespielte Wut oder "
            "ein plötzliches „Mein Chef muss noch zustimmen“ gehören dazu.",
        schritte: [
          "Erkenne die Taktik und benenne sie für dich.",
          "Sprich sie ruhig an: „Ich habe den Eindruck, wir stehen unter "
              "Zeitdruck. Warum?“",
          "Verhandle über die Spielregeln, bevor ihr weitermacht.",
          "Halte Ergebnisse schriftlich fest, damit nichts nachgeschoben "
              "wird.",
        ],
        beispiel:
            "Beim Autokauf ist alles besprochen. Dann kommen noch "
            "Überführung, Zulassung und eine Pauschale dazu, Stück für "
            "Stück. Du fragst nach dem Endpreis für alles und schreibst ihn "
            "auf.",
        uebung:
            "Überleg heute, welche dieser Taktiken dir schon einmal begegnet "
            "ist und wie du sie benennen würdest.",
        schutz:
            "Du darfst jederzeit eine Pause machen oder gehen. Frag bei jeder "
            "neuen Forderung: „Ist das jetzt alles?“ Und prüf, ob der nette "
            "Partner nur die zweite Hälfte desselben Spiels ist.",
      ),
    ],
  ),
  Lehre(
    id: "rhetorik_aristoteles",
    world: "vorhang",
    title: "Rhetorik nach Aristoteles",
    author: "Weltenbibliothek nach Aristoteles",
    year: "um 340 v. Chr.",
    intro:
        "Aristoteles beschrieb in seiner Schrift über die Rhetorik, wie "
        "Menschen durch Rede überzeugt werden. Er sah sie als Handwerk, das "
        "man lernen kann. Seine drei Mittel Ethos, Pathos und Logos werden "
        "bis heute gelehrt. Hier lernst du sie mit kurzen Sprechübungen und "
        "erfährst, wie du rhetorische Tricks bei anderen erkennst.",
    lessons: [
      Lektion(
        title: "Ethos: Glaubwürdigkeit",
        kern:
            "Wir glauben eher dem, der uns kundig, gut und wohlwollend "
            "erscheint.",
        erklaerung:
            "Aristoteles nennt drei Dinge, die einen Redner glaubwürdig "
            "machen: Einsicht, Tugend und Wohlwollen. Man muss also wissen, "
            "wovon man spricht, anständig sein und es gut mit den Zuhörern "
            "meinen. Glaubwürdigkeit entsteht nach seiner Sicht vor allem in "
            "der Rede selbst. Wer ehrlich Grenzen nennt, gewinnt Vertrauen. "
            "Wer prahlt, verliert es.",
        schritte: [
          "Sag kurz, warum du zu diesem Thema etwas sagen kannst.",
          "Nenne offen, was du nicht weißt.",
          "Zeig, dass dir das Wohl der Zuhörer wichtig ist.",
        ],
        beispiel:
            "Bei der Elternversammlung sagt ein Vater: „Ich bin kein Lehrer, "
            "aber ich fahre die Strecke jeden Morgen.“ Dann schildert er "
            "ruhig, was er sieht. Man hört ihm zu.",
        uebung:
            "Sprich heute laut einen Satz, der in zehn Sekunden sagt, "
            "warum du bei einem Thema mitreden kannst.",
        schutz:
            "Glaubwürdigkeit lässt sich vorspielen. Prüf, ob die Person auf "
            "genau diesem Gebiet Erfahrung hat und ob sie offen über eigene "
            "Vorteile spricht. Ein sympathischer Auftritt ist noch kein "
            "Beweis.",
      ),
      Lektion(
        title: "Pathos: Gefühl",
        kern:
            "Ein Urteil fällt anders aus, je nachdem, in welcher Stimmung "
            "wir sind.",
        erklaerung:
            "Aristoteles wusste, dass Zorn, Angst, Mitleid oder Freude unser "
            "Urteil verändern. Deshalb untersuchte er genau, wie Gefühle "
            "entstehen. Gefühle sind nicht falsch, sie zeigen, was uns "
            "wichtig ist. Fair ist es, Gefühle zu wecken, die zur Sache "
            "passen. Unfair ist es, mit Angst oder Wut das Denken "
            "abzuschalten.",
        schritte: [
          "Überleg, was deine Zuhörer an dem Thema wirklich berührt.",
          "Erzähl ein konkretes Bild oder eine kurze Geschichte.",
          "Lass das Gefühl der Sache entsprechen, nicht größer.",
        ],
        beispiel:
            "Statt Zahlen über Einsamkeit im Alter vorzulesen, erzählt eine "
            "Pflegerin von einer Frau, die sich jede Woche auf den Anruf "
            "ihres Enkels freut. Der Saal wird still.",
        uebung:
            "Erzähl heute einer Person in drei Sätzen ein kleines Erlebnis, "
            "das dir wichtig war.",
        schutz:
            "Wenn du plötzlich sehr wütend oder ängstlich wirst, frag: Wer "
            "hat dieses Gefühl gerade ausgelöst, und warum? Starke Gefühle "
            "sind ein guter Moment für eine Pause, nicht für eine "
            "Entscheidung.",
      ),
      Lektion(
        title: "Logos: Begründung",
        kern:
            "Überzeugen heißt auch, zu zeigen, dass etwas wahr ist oder "
            "wahr scheint.",
        erklaerung:
            "Logos ist der Beweis in der Rede selbst. Dazu gehören Gründe, "
            "Fakten und nachvollziehbare Schlüsse. Aristoteles unterscheidet "
            "zwischen Wissen und dem, was nur wahrscheinlich ist. In "
            "Alltagsfragen arbeiten wir oft mit Wahrscheinlichem. Gute "
            "Gründe sind klar, prüfbar und passen zum Publikum.",
        schritte: [
          "Sag deine Hauptaussage in einem Satz.",
          "Nenne zwei oder drei Gründe, nicht zehn.",
          "Belege jeden Grund mit einem Beispiel oder einer Quelle.",
          "Nenne einen Einwand und antworte darauf.",
        ],
        beispiel:
            "Im Team schlägst du vor, das Meeting zu kürzen. Du nennst die "
            "Zeit, die alle verlieren, und zeigst, dass die letzten drei "
            "Treffen ohne Beschluss endeten. Das überzeugt mehr als ein "
            "Gefühl.",
        uebung:
            "Sprich heute laut eine Meinung aus und nenne genau zwei Gründe "
            "dafür.",
        schutz:
            "Achte darauf, ob Gründe wirklich zur Aussage führen. Frag nach "
            "der Quelle von Zahlen. Viele Argumente sind noch kein gutes "
            "Argument.",
      ),
      Lektion(
        title: "Kairos: der richtige Moment",
        kern:
            "Dieselben Worte wirken zur rechten Zeit stark und zur falschen "
            "schwach.",
        erklaerung:
            "Kairos ist ein altgriechisches Wort für den passenden "
            "Augenblick. Es war in der griechischen Rhetorik weit verbreitet "
            "und passt gut zu Aristoteles, der stets das Angemessene "
            "betonte. Wer die Stimmung, den Ort und die Lage beachtet, "
            "findet das richtige Wort zur richtigen Zeit. Manchmal ist "
            "Warten die beste Rede.",
        schritte: [
          "Prüf, ob dein Gegenüber gerade offen ist oder gestresst.",
          "Wähl einen ruhigen Ort für schwierige Themen.",
          "Pass Länge und Ton an die Lage an.",
          "Verschieb ein Gespräch, wenn der Moment nicht passt.",
        ],
        beispiel:
            "Du willst den Partner um etwas Wichtiges bitten. Statt zwischen "
            "Tür und Angel fragst du am Sonntagmorgen beim Frühstück. Das "
            "Gespräch verläuft viel besser.",
        uebung:
            "Such heute bewusst den passenden Moment für eine Bitte, die du "
            "schon länger aufschiebst.",
        schutz:
            "Andere wählen den Moment auch bewusst, etwa wenn du müde, "
            "abgelenkt oder in Eile bist. Merkst du das, sag: „Lass uns das "
            "später besprechen.“ Du bestimmst deinen Zeitpunkt mit.",
      ),
      Lektion(
        title: "Aufbau einer Rede",
        kern:
            "Eine gute Rede hat einen Anfang, eine klare Sache, Beweise und "
            "einen Schluss.",
        erklaerung:
            "Aristoteles hielt nur wenige Teile für nötig: die Sache "
            "darlegen und sie beweisen. Einleitung und Schluss kommen hinzu, "
            "um Aufmerksamkeit zu gewinnen und das Gesagte zu festigen. Die "
            "Einleitung macht neugierig und zeigt das Ziel. Im Schluss fasst "
            "man zusammen und stimmt die Zuhörer günstig. Weniger Teile "
            "bedeuten mehr Klarheit.",
        schritte: [
          "Einleitung: Weck Interesse und nenne dein Thema.",
          "Darlegung: Sag klar, worum es geht.",
          "Beweis: Bring deine besten Gründe und Beispiele.",
          "Schluss: Fass zusammen und sag, was jetzt zu tun ist.",
        ],
        beispiel:
            "Ein Vereinsvorstand beginnt mit einer Frage, sagt dann, dass das "
            "Dach undicht ist, zeigt Fotos und Kosten und endet mit der Bitte "
            "um einen Beschluss heute Abend.",
        uebung:
            "Halte heute eine Ein-Minuten-Rede zu einem Thema deiner Wahl, "
            "mit allen vier Teilen.",
        schutz:
            "Achte darauf, ob eine Rede die Darlegung überspringt und gleich "
            "zum Gefühl springt. Wenn die Sache unklar bleibt, frag nach: "
            "„Worum genau geht es?“ Ein starker Schluss ersetzt keinen "
            "Beweis.",
      ),
      Lektion(
        title: "Beispiel und Enthymem",
        kern:
            "Man überzeugt durch Beispiele und durch kurze Schlüsse, die "
            "das Publikum selbst ergänzt.",
        erklaerung:
            "Aristoteles nennt zwei Hauptwege des Beweises in der Rede. Das "
            "Beispiel schließt von einem Fall auf einen ähnlichen. Das "
            "Enthymem ist ein verkürzter Schluss, bei dem ein Schritt "
            "unausgesprochen bleibt. Die Zuhörer ergänzen ihn selbst, und "
            "das macht ihn wirkungsvoll. Gerade deshalb lohnt es sich, den "
            "verschwiegenen Teil zu prüfen.",
        schritte: [
          "Wähl ein Beispiel, das dem aktuellen Fall wirklich ähnelt.",
          "Formuliere einen kurzen Schluss mit einem Grund.",
          "Prüf, welche stille Annahme in deinem Schluss steckt.",
          "Sprich die Annahme aus, wenn sie umstritten ist.",
        ],
        beispiel:
            "„Er hat schon zweimal gelogen, also wird er auch jetzt lügen.“ "
            "Die stille Annahme lautet: Wer früher gelogen hat, lügt immer. "
            "Das kann stimmen, muss es aber nicht.",
        uebung:
            "Finde heute in einer Schlagzeile oder Werbung die "
            "unausgesprochene Annahme.",
        schutz:
            "Frag bei knappen Schlüssen: Was muss ich glauben, damit das "
            "stimmt? Oft liegt dort der Trick. Prüf auch, ob ein Beispiel "
            "wirklich passt oder nur ein Einzelfall ist.",
      ),
      Lektion(
        title: "Stimme und Pausen",
        kern: "Wie etwas gesagt wird, entscheidet mit darüber, ob es ankommt.",
        erklaerung:
            "Aristoteles behandelt auch den Vortrag, also Lautstärke, "
            "Tonhöhe und Rhythmus. Eine ruhige, klare Stimme wirkt sicher. "
            "Pausen geben den Worten Gewicht und den Zuhörern Zeit. Zu "
            "schnelles Sprechen wirkt nervös, monotones Sprechen ermüdet. "
            "Sprechen ist Übungssache.",
        schritte: [
          "Atme vor dem ersten Satz ruhig aus.",
          "Sprich etwas langsamer, als du denkst.",
          "Mach nach wichtigen Sätzen eine kurze Pause.",
          "Wechsle Lautstärke und Tempo bewusst, statt gleichförmig zu "
              "reden.",
        ],
        beispiel:
            "Eine Kollegin sagt im Meeting nur einen Satz, macht danach eine "
            "Pause und schaut in die Runde. Alle merken sich gerade diesen "
            "Satz.",
        uebung:
            "Lies heute einen kurzen Absatz laut vor und mach nach jedem "
            "Satz eine bewusste Pause.",
        schutz:
            "Eine schöne, ruhige Stimme macht eine Aussage nicht wahrer. "
            "Schreib dir bei überzeugenden Rednern den Kern auf und lies ihn "
            "später ohne Stimme. Dann siehst du, was übrig bleibt.",
      ),
      Lektion(
        title: "Rhetorische Tricks erkennen",
        kern: "Wer die Kunstgriffe kennt, lässt sich weniger leicht täuschen.",
        erklaerung:
            "Aristoteles beschrieb auch Scheinbeweise, die nur wie echte "
            "Gründe aussehen. Bis heute verbreitet sind etwa der Angriff auf "
            "die Person statt auf die Sache und das Strohmann-Argument, das "
            "eine verzerrte Meinung widerlegt. Dazu kommen die falsche Wahl "
            "zwischen nur zwei Möglichkeiten und Fragen, die schon eine "
            "Unterstellung enthalten. Diese Muster wirken, weil sie schnell "
            "und gefühlsstark sind.",
        schritte: [
          "Achte darauf, ob jemand die Person statt die Sache angreift.",
          "Prüf, ob deine Meinung richtig wiedergegeben wurde.",
          "Frag bei „entweder oder“ nach weiteren Möglichkeiten.",
          "Weise Unterstellungen in Fragen ruhig zurück.",
        ],
        beispiel:
            "In einer Talkshow sagt jemand: „Wer gegen dieses Gesetz ist, "
            "will offenbar, dass Kinder leiden.“ Das ist eine falsche Wahl "
            "und eine Unterstellung zugleich.",
        uebung:
            "Schau heute einen kurzen Ausschnitt einer Debatte und notiere "
            "einen Trick, den du erkennst.",
        schutz:
            "Ein ruhiger Satz hilft: „Das habe ich so nicht gesagt. Ich "
            "meine …“ Bleib bei der Sache und lass dich nicht auf "
            "Nebenschauplätze ziehen. Wer Tricks braucht, hat oft wenig "
            "Gründe.",
      ),
    ],
  ),
  Lehre(
    id: "sunzi",
    world: "vorhang",
    title: "Sunzi: Die Kunst des Krieges",
    author: "Sunzi",
    year: "um 500 v. Chr.",
    intro:
        "Die Kunst des Krieges ist ein altes chinesisches Werk über "
        "Strategie in dreizehn Kapiteln. Sie wird dem General Sunzi "
        "zugeschrieben, wobei Forscher die genaue Entstehung diskutieren. "
        "Ihr Kern ist überraschend friedlich: Der beste Sieg ist der, für den "
        "man nicht kämpfen muss. Hier übertragen wir jedes Kapitel auf "
        "Arbeit, Projekte und Konflikte im Alltag.",
    lessons: [
      Lektion(
        title: "Planung",
        kern:
            "Wer vorher gründlich rechnet, gewinnt öfter als der, der wenig "
            "rechnet.",
        erklaerung:
            "Sunzi beginnt mit der Abwägung vor jedem Handeln. Er prüft "
            "grundlegende Faktoren wie die Einigkeit der eigenen Leute, die "
            "äußeren Umstände, das Gelände, die Führung und die Ordnung. "
            "Wer diese Punkte ehrlich vergleicht, weiß vorher, wo er steht. "
            "Für uns heißt das: erst prüfen, dann starten. Viele Konflikte "
            "entscheiden sich schon in der Vorbereitung.",
        schritte: [
          "Schreib auf, was du erreichen willst und warum.",
          "Prüf, wer hinter dir steht und wer nicht.",
          "Schätz Zeit, Geld und Kraft ehrlich ab.",
          "Vergleiche deine Lage mit der Lage der anderen Seite.",
          "Starte erst, wenn die Rechnung aufgeht.",
        ],
        beispiel:
            "Bevor du ein neues Projekt im Team vorschlägst, sprichst du mit "
            "den wichtigsten Kollegen einzeln. In der Besprechung ist die "
            "Zustimmung dann fast sicher.",
        uebung:
            "Mach heute für ein Vorhaben eine kurze Liste mit Stärken und "
            "Schwächen auf beiden Seiten.",
        schutz:
            "Sunzi sagt auch, dass Kriegsführung auf Täuschung beruht. Wer "
            "sehr schwach oder sehr stark wirkt, ist es vielleicht nicht. "
            "Prüf, was du wirklich weißt, und nicht nur, was man dir zeigt.",
      ),
      Lektion(
        title: "Kosten des Krieges",
        kern: "Ein langer Kampf erschöpft selbst den Sieger.",
        erklaerung:
            "Sunzi warnt vor langen Feldzügen, weil sie Vorräte, Kraft und "
            "Geld verzehren. Er lobt das schnelle Ende, nicht die lange "
            "Schlacht. Im Alltag kosten Streit und Rechtsstreit Nerven, Zeit "
            "und Beziehungen. Oft ist der Preis des Kampfes höher als der "
            "Gewinn. Wer das vorher sieht, wählt klüger.",
        schritte: [
          "Rechne aus, was ein Konflikt dich an Zeit und Kraft kostet.",
          "Leg vorher fest, wann du aufhörst.",
          "Such Wege, die Sache kurz und klar zu lösen.",
          "Nutze vorhandene Mittel, statt neue Fronten zu öffnen.",
        ],
        beispiel:
            "Ein Nachbarstreit um eine Hecke zieht sich seit Monaten. Beide "
            "zahlen Anwälte und schlafen schlecht. Ein Gespräch mit "
            "Schlichter hätte nach einer Stunde gereicht.",
        uebung:
            "Überleg heute bei einem laufenden Streit, was er dich schon "
            "gekostet hat.",
        schutz:
            "Manche ziehen Konflikte bewusst in die Länge, um dich zu "
            "zermürben. Erkenne das und setz eine Grenze oder hol dir "
            "Hilfe. Du musst nicht jede Runde mitspielen.",
      ),
      Lektion(
        title: "Strategie des Angriffs",
        kern: "Die höchste Kunst ist, den Widerstand ohne Kampf zu brechen.",
        erklaerung:
            "Für Sunzi ist es am besten, die Pläne des Gegners zu "
            "durchkreuzen, dann seine Bündnisse, erst danach sein Heer. Am "
            "schlechtesten ist der Angriff auf befestigte Städte. Berühmt "
            "ist auch sein Gedanke: Wer sich selbst und den Gegner kennt, "
            "braucht keine Niederlage zu fürchten. Für uns heißt das: "
            "Lösungen suchen, bevor man in die offene Auseinandersetzung "
            "geht.",
        schritte: [
          "Versteh, was die andere Seite eigentlich will.",
          "Biete eine Lösung an, die ihr Ziel teilweise erfüllt.",
          "Gewinne Verbündete, statt allein zu kämpfen.",
          "Greif nie den stärksten Punkt direkt an.",
        ],
        beispiel:
            "Ein Kunde droht mit Kündigung. Statt zu streiten, fragst du "
            "nach dem eigentlichen Ärger und löst ihn. Der Kunde bleibt und "
            "empfiehlt dich weiter.",
        uebung:
            "Schreib heute auf, was du über dich selbst und über dein "
            "Gegenüber in einem Konflikt wirklich weißt.",
        schutz:
            "Auch andere versuchen, deine Bündnisse zu lösen, etwa durch "
            "Gerüchte oder Spaltung im Team. Sprich offen mit deinen "
            "Verbündeten. Wer gut verbunden ist, lässt sich schwer "
            "isolieren.",
      ),
      Lektion(
        title: "Formation",
        kern:
            "Mach dich zuerst unangreifbar und warte dann auf die Gelegenheit.",
        erklaerung:
            "Sunzi sagt sinngemäß: Unbesiegbar zu sein liegt bei uns selbst, "
            "die Gelegenheit zum Sieg liefert der Gegner. Gute Strategen "
            "sichern erst die eigene Lage. Der Sieg kommt dann oft fast "
            "unbemerkt. Im Alltag heißt das: Rücklagen, Können und Ordnung "
            "aufbauen, bevor man etwas wagt.",
        schritte: [
          "Sichere deine Grundlagen: Wissen, Geld, Gesundheit, Beziehungen.",
          "Schließ deine größten Schwachstellen zuerst.",
          "Warte geduldig auf eine gute Gelegenheit.",
          "Handle dann entschlossen.",
        ],
        beispiel:
            "Bevor du dich selbstständig machst, baust du Rücklagen für "
            "sechs Monate auf und gewinnst zwei feste Kunden. Der Start wird "
            "ruhig statt riskant.",
        uebung:
            "Benenne heute deine größte Schwachstelle in einem Projekt und "
            "einen ersten Schritt, sie zu schließen.",
        schutz:
            "Wer dich drängt, ohne Absicherung zu handeln, will vielleicht "
            "deine Schwäche nutzen. Lass dich nicht aus einer sicheren Lage "
            "locken. Geduld ist auch eine Stärke.",
      ),
      Lektion(
        title: "Energie",
        kern:
            "Gute Führung nutzt den Schwung der Lage, statt nur Kraft "
            "aufzuwenden.",
        erklaerung:
            "Sunzi vergleicht Energie mit einem Wildbach, der Steine "
            "mitreißt, oder mit einer gespannten Armbrust. Er verbindet das "
            "Gewohnte mit dem Überraschenden, so wie wenige Grundtöne "
            "unzählige Melodien ergeben. Für uns heißt das: Zeitpunkt und "
            "Schwung zählen mehr als bloße Anstrengung. Wer die Kraft "
            "bündelt und im richtigen Moment loslässt, erreicht mehr.",
        schritte: [
          "Sammle deine Kraft, statt sie ständig zu verteilen.",
          "Kombiniere Bewährtes mit einer neuen Idee.",
          "Nutze Momente, in denen die Lage für dich spricht.",
          "Setz dein Team dort ein, wo es von selbst Schwung bekommt.",
        ],
        beispiel:
            "Ein Team hat gerade einen Erfolg gefeiert. Die Leiterin nutzt "
            "diese gute Stimmung, um eine schwierige Umstellung zu starten. "
            "Alle ziehen mit.",
        uebung:
            "Überleg heute, wann deine Energie am höchsten ist, und leg die "
            "wichtigste Aufgabe in diese Zeit.",
        schutz:
            "Auch Stimmungen werden genutzt, etwa in Gruppen oder im Netz, um "
            "dich mitzureißen. Wenn alles plötzlich sehr schnell geht, tritt "
            "einen Schritt zur Seite. Schwung ist kein Beweis.",
      ),
      Lektion(
        title: "Schwache und starke Punkte",
        kern: "Weich der Stärke aus und triff die Schwäche.",
        erklaerung:
            "Sunzi vergleicht gute Strategie mit Wasser, das von der Höhe "
            "wegfließt und die Tiefe sucht. Wer zuerst am Ort ist, kann "
            "ausgeruht warten. Wer den anderen dorthin lenkt, wo er schwach "
            "ist, braucht wenig Kraft. Für uns heißt das: dort ansetzen, wo "
            "Wirkung leicht möglich ist. Und die eigenen Schwächen kennen, "
            "bevor andere sie finden.",
        schritte: [
          "Erkenne, wo eine Sache leicht und wo sie schwer zu bewegen ist.",
          "Setz deine Mühe dort an, wo sie am meisten bewirkt.",
          "Sei früh vorbereitet, statt hinterherzulaufen.",
          "Bleib flexibel wie Wasser, wenn sich die Lage ändert.",
        ],
        beispiel:
            "Ein kleines Geschäft kann nicht mit dem Preis der großen Ketten "
            "mithalten. Es setzt auf persönliche Beratung und schnelle "
            "Reparatur. Dort sind die Großen schwach.",
        uebung:
            "Such heute in einer festgefahrenen Aufgabe den Punkt, der am "
            "leichtesten nachgibt.",
        schutz:
            "Andere suchen auch deine schwachen Punkte, etwa Müdigkeit, "
            "Eitelkeit oder Angst. Kenne sie und plane dafür. Wer seine "
            "Schwäche kennt, ist schwerer zu treffen.",
      ),
      Lektion(
        title: "Manöver",
        kern: "Der Umweg kann der kürzeste Weg sein.",
        erklaerung:
            "Sunzi beschreibt, wie schwer es ist, sich gut zu bewegen und den "
            "Vorteil zu erreichen. Wer direkt losstürmt, verliert oft "
            "Nachschub und Ordnung. Ein überlegter Umweg kann schneller ans "
            "Ziel führen. Er betont auch, dass man die Stimmung und Kraft "
            "der eigenen Leute pflegen muss. Im Alltag heißt das: nicht "
            "hetzen, sondern klug wählen.",
        schritte: [
          "Prüf, ob der direkte Weg wirklich der schnellste ist.",
          "Achte darauf, dass dein Team nicht ausbrennt.",
          "Bleib verbunden, damit niemand allein zurückfällt.",
          "Nutze einfache Zeichen, damit alle wissen, was gilt.",
        ],
        beispiel:
            "Statt eine Entscheidung im großen Meeting zu erzwingen, holst "
            "du erst die Meinung der Betroffenen ein. Es dauert zwei Tage "
            "länger, aber danach gibt es keinen Widerstand.",
        uebung:
            "Such heute für ein Ziel einen klugen Umweg, der weniger "
            "Widerstand erzeugt.",
        schutz:
            "Ein Gegenüber kann dich mit einem scheinbar leichten Vorteil "
            "locken, damit du dich verausgabst. Frag dich: Warum liegt das "
            "so offen da? Nicht jeder Köder ist ein Geschenk.",
      ),
      Lektion(
        title: "Neun Varianten",
        kern:
            "Nicht jeder Weg muss gegangen und nicht jeder Befehl befolgt "
            "werden.",
        erklaerung:
            "In diesem Kapitel betont Sunzi die Anpassung. Es gibt Wege, die "
            "man meiden sollte, und Kämpfe, die man nicht führen sollte. Ein "
            "guter Führer bedenkt immer Vorteil und Nachteil zugleich. Sunzi "
            "warnt auch vor Charakterfehlern wie Leichtsinn, Feigheit, "
            "Jähzorn, übertriebenem Ehrgefühl und zu viel Sorge. Sie machen "
            "einen Führer berechenbar und angreifbar.",
        schritte: [
          "Bedenke bei jeder Wahl Nutzen und Risiko zugleich.",
          "Verzichte bewusst auf Kämpfe, die nichts bringen.",
          "Erkenne, welche Schwäche deines Charakters ausgenutzt werden "
              "könnte.",
          "Bereite dich auf Widerstand vor, statt auf Glück zu hoffen.",
        ],
        beispiel:
            "Ein Kollege provoziert dich gern in Besprechungen. Du merkst, "
            "dass dein Jähzorn sein Werkzeug ist. Ab jetzt antwortest du "
            "ruhig und sachlich, und sein Spiel läuft ins Leere.",
        uebung:
            "Überleg heute, welche deiner Eigenschaften andere am leichtesten "
            "gegen dich nutzen könnten.",
        schutz:
            "Wer dich reizt, will oft, dass du Fehler machst. Bemerke die "
            "Provokation, atme durch und antworte später. Du musst nicht "
            "jede Einladung zum Streit annehmen.",
      ),
      Lektion(
        title: "Marsch",
        kern: "Lies die Zeichen deiner Umgebung genau.",
        erklaerung:
            "Sunzi beschreibt, wie man auf dem Marsch Lagerplätze wählt und "
            "Zeichen deutet. Aufsteigende Vögel, Staub oder Unruhe verraten "
            "viel über die Lage. Auch Worte deutet er: Demut kann Vorbereitung "
            "verbergen, laute Drohungen Rückzug. Für uns heißt das, auf "
            "kleine Signale zu achten. Menschen verraten oft mehr durch ihr "
            "Verhalten als durch ihre Worte.",
        schritte: [
          "Achte auf Widersprüche zwischen Worten und Taten.",
          "Notiere auffällige Veränderungen im Verhalten anderer.",
          "Wähl für schwierige Gespräche einen guten Ort.",
          "Behandle dein Team gerecht, aber mit klaren Regeln.",
        ],
        beispiel:
            "Ein Geschäftspartner ist plötzlich auffallend freundlich und "
            "lobt dich überschwänglich. Kurz darauf bittet er um bessere "
            "Konditionen. Die Zeichen waren schon vorher da.",
        uebung:
            "Achte heute in einem Gespräch auf ein Zeichen, das nicht zu den "
            "Worten passt.",
        schutz:
            "Plötzliche Freundlichkeit, plötzliche Eile oder plötzliches "
            "Schweigen sind Signale. Deute sie nicht vorschnell, aber nimm "
            "sie ernst. Frag nach, statt zu raten.",
      ),
      Lektion(
        title: "Gelände",
        kern: "Wer den Boden kennt, auf dem er steht, entscheidet besser.",
        erklaerung:
            "Sunzi unterscheidet verschiedene Arten von Gelände, offenes, "
            "verwinkeltes, enges oder weit entferntes. Jedes verlangt ein "
            "anderes Vorgehen. Er betont, dass Niederlagen oft an der Führung "
            "liegen, nicht am Gelände. Ein guter Führer kümmert sich um seine "
            "Leute wie um eigene Kinder, ohne sie zu verwöhnen. Für uns ist "
            "das Gelände der Markt, die Firma oder die Familie, in der wir "
            "handeln.",
        schritte: [
          "Beschreib die Lage, in der du handelst, so genau wie möglich.",
          "Frag, welche Regeln und Kräfte dort gelten.",
          "Pass dein Vorgehen an die Lage an, nicht umgekehrt.",
          "Sorge gut für die Menschen, die mit dir arbeiten.",
        ],
        beispiel:
            "Ein neuer Abteilungsleiter ändert sofort alles. Er kennt die "
            "Geschichte und die heimlichen Regeln der Abteilung nicht. Nach "
            "drei Monaten arbeitet niemand mehr gern mit ihm.",
        uebung:
            "Zeichne heute eine kleine Skizze deines Arbeitsumfelds: Wer hat "
            "Einfluss, wer hängt von wem ab?",
        schutz:
            "Wer neu ist, wird manchmal bewusst falsch über das Gelände "
            "informiert. Hör mehreren Menschen zu, bevor du dir ein Bild "
            "machst. Prüf, wer von deiner Unkenntnis profitiert.",
      ),
      Lektion(
        title: "Neun Situationen",
        kern: "Jede Lage verlangt ihr eigenes Verhalten.",
        erklaerung:
            "Sunzi beschreibt neun Lagen, von sicherem Heimatboden bis zu "
            "aussichtslosen Orten. In manchen soll man ruhig bleiben, in "
            "anderen schnell handeln. Bekannt ist sein Bild der Schlange, "
            "die an jedem Ende zurückschlägt, wenn man sie angreift. Er "
            "meint damit ein Team, in dem jeder für jeden einsteht. Für uns "
            "heißt das: die eigene Lage erkennen und das Team zusammenhalten.",
        schritte: [
          "Frag dich, in welcher Lage du gerade bist: sicher, offen oder "
              "bedrängt.",
          "Handle in sicherer Lage ruhig und baue auf.",
          "Handle in bedrängter Lage entschlossen und gemeinsam.",
          "Sorg dafür, dass dein Team sich gegenseitig stützt.",
        ],
        beispiel:
            "Ein kleines Team steht kurz vor einer wichtigen Frist. Statt "
            "Schuld zu verteilen, hilft jeder dem anderen. Die Frist wird "
            "gehalten, und das Team ist danach enger verbunden.",
        uebung:
            "Benenne heute für eine Herausforderung deine Lage in einem Wort "
            "und das passende Verhalten.",
        schutz:
            "Manche erzeugen künstlich das Gefühl einer ausweglosen Lage, "
            "damit du alles mitmachst. Prüf nüchtern, ob es wirklich keinen "
            "Ausweg gibt. Echte Not sieht man an Fakten, nicht an Parolen.",
      ),
      Lektion(
        title: "Feuer",
        kern: "Handle nie aus Zorn, denn Zorn vergeht, Schaden bleibt.",
        erklaerung:
            "In diesem Kapitel geht es um Angriffe mit Feuer, also um "
            "zerstörerische Mittel. Sunzi warnt, dass ein Herrscher nicht aus "
            "Wut handeln soll. Zorn kann sich in Freude verwandeln, aber "
            "Zerstörtes lässt sich nicht wiederherstellen. Für uns heißt das: "
            "harte Mittel nur mit kühlem Kopf und nur, wenn es wirklich "
            "nötig ist. Verbrannte Erde schadet auch dem, der sie hinterlässt.",
        schritte: [
          "Triff keine großen Entscheidungen im Zorn.",
          "Schlaf eine Nacht über scharfe Worte oder Nachrichten.",
          "Frag, ob ein hartes Mittel wirklich das Ziel erreicht.",
          "Denk an die Beziehung nach dem Konflikt.",
        ],
        beispiel:
            "Du schreibst wütend eine Mail an deinen Chef. Du speicherst sie "
            "als Entwurf und liest sie am nächsten Morgen. Dann schickst du "
            "eine ruhige Fassung, die wirklich etwas bewirkt.",
        uebung:
            "Wenn dich heute etwas ärgert, warte mindestens eine Stunde, "
            "bevor du antwortest.",
        schutz:
            "Wer dich wütend machen will, will, dass du unüberlegt handelst. "
            "Erkenne die Absicht hinter der Provokation. Deine Ruhe ist dein "
            "bester Schutz.",
      ),
      Lektion(
        title: "Spione",
        kern:
            "Gute Entscheidungen beruhen auf echtem Wissen, nicht auf "
            "Vermutungen.",
        erklaerung:
            "Sunzi schließt mit dem Thema Information. Er sagt sinngemäß, "
            "dass Vorwissen nicht von Geistern oder Vorzeichen kommt, sondern "
            "von Menschen, die die Lage kennen. Er beschreibt verschiedene "
            "Arten von Kundschaftern. Gute Informationen sind wertvoller als "
            "jeder Kampf. Für uns heißt das: zuhören, fragen, Quellen prüfen, "
            "und zwar ehrlich und legal.",
        schritte: [
          "Sprich mit Menschen, die die Lage wirklich kennen.",
          "Prüf jede Information an einer zweiten Quelle.",
          "Unterscheide zwischen Fakten, Meinungen und Gerüchten.",
          "Gib Informationen sparsam und bewusst weiter.",
        ],
        beispiel:
            "Bevor du dich bei einer Firma bewirbst, sprichst du mit zwei "
            "früheren Mitarbeitern. Du erfährst mehr als aus jeder "
            "Stellenanzeige und gehst gut vorbereitet ins Gespräch.",
        uebung:
            "Prüf heute eine Nachricht, die du glauben möchtest, an einer "
            "zweiten unabhängigen Quelle.",
        schutz:
            "Auch du bist eine Quelle für andere. Achte darauf, was du in "
            "sozialen Netzen und Gesprächen preisgibst. Und rechne damit, "
            "dass man dir gezielt falsche Informationen zuspielt.",
      ),
    ],
  ),
];
