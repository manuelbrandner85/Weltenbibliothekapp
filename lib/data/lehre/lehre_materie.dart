import 'lehre.dart';

/// Teachings of the world Materie: strategy, science, leadership, money,
/// memory, clear thinking and decisions.
const List<Lehre> lehrenMaterie = [
  Lehre(
    id: "clausewitz_vom_kriege",
    world: "vorhang",
    title: "Vom Kriege",
    author: "Carl von Clausewitz",
    year: "1832",
    textAsset: "assets/bibliothek/clausewitz_vom_kriege.json",
    source:
        "Deutsches Original, Auswahl \"Grundgedanken über Krieg und Kriegführung\" (1915), gemeinfrei",
    intro:
        "Carl von Clausewitz war preußischer Offizier und hat sein Leben lang darüber nachgedacht, wie Kriege wirklich ablaufen. Sein Buch erschien nach seinem Tod und gilt bis heute als Grundwerk des strategischen Denkens. Es ist kein Rezeptbuch, sondern eine Schule des Urteilens. Hier nehmen wir seine Gedanken aus dem Krieg heraus und wenden sie auf Arbeit, Projekte und das eigene Leben an. Es geht um Ziele, Kräfte, Zufälle und den Mut, trotz Unsicherheit zu handeln.",
    lessons: [
      Lektion(
        title: "Krieg als Fortsetzung der Politik",
        kern:
            "Der Krieg ist eine bloße Fortsetzung der Politik mit andern Mitteln.",
        erklaerung:
            "Clausewitz meint damit: Kampf ist nie Selbstzweck. Er dient immer einem Zweck, der außerhalb von ihm liegt. Wer das vergisst, gewinnt Gefechte und verliert die Sache. Im Alltag heißt das: Jede Anstrengung braucht einen klaren Grund, der über sie hinausweist. Ein Streit, ein Projekt oder eine Verhandlung ist nur ein Werkzeug für etwas Größeres. Wenn du das Größere aus den Augen verlierst, wird das Werkzeug zum Ziel.",
        schritte: [
          "Schreib auf, wofür du gerade kämpfst, in einem Satz.",
          "Frag dich, welchem größeren Ziel dieser Kampf dient.",
          "Prüfe, ob dein Vorgehen dieses größere Ziel noch unterstützt.",
          "Hör auf, wenn der Kampf dem eigentlichen Ziel schadet.",
        ],
        beispiel:
            "Zwei Abteilungen streiten seit Wochen darüber, wer ein Budget verwaltet. Eine Leiterin fragt: Wozu brauchen wir das Budget überhaupt? Es stellt sich heraus, dass beide dasselbe Produkt fertig bekommen wollen. Der Streit endet, als das gemeinsame Ziel wieder im Mittelpunkt steht.",
        uebung:
            "Nimm einen Konflikt, in dem du gerade steckst, und schreib auf, was du am Ende eigentlich erreichen willst.",
        schutz:
            "Wenn dich jemand in einen Kampf um Nebensachen zieht, frag ruhig nach dem eigentlichen Zweck. Wer nur gewinnen will, ohne Ziel, verliert oft das Wichtige aus dem Blick.",
      ),
      Lektion(
        title: "Friktion",
        kern:
            "Es ist alles im Kriege sehr einfach, aber das Einfachste ist schwierig.",
        erklaerung:
            "Clausewitz nennt Friktion alles, was den Plan auf dem Papier von der Wirklichkeit trennt. Kleine Störungen häufen sich: Wetter, Missverständnisse, Müdigkeit, ein fehlendes Teil. Jede für sich ist harmlos, zusammen bremsen sie alles. Wer keine Erfahrung hat, unterschätzt diese Reibung. Wer sie kennt, plant Puffer ein und bleibt ruhig, wenn es hakt. Friktion ist kein Versagen, sondern der Normalzustand.",
        schritte: [
          "Plane für jede Aufgabe einen Zeitpuffer ein.",
          "Liste vorab die drei wahrscheinlichsten Störungen auf.",
          "Halte Abläufe so einfach wie möglich.",
          "Rechne damit, dass etwas schiefgeht, und bleib gelassen, wenn es passiert.",
        ],
        beispiel:
            "Ein Umzug soll an einem Samstag erledigt sein. Der Transporter kommt eine Stunde zu spät, ein Schrank passt nicht durch die Tür, ein Helfer sagt ab. Wer zwei Tage eingeplant hat, bleibt entspannt.",
        uebung:
            "Schau auf deinen Plan für morgen und füge zu jeder wichtigen Aufgabe einen kleinen Puffer hinzu.",
        schutz:
            "Verspricht dir jemand einen Plan ganz ohne Reibung, frag nach den Störungen, mit denen er rechnet. Wer keine nennt, hat sie übersehen oder verschweigt sie dir.",
      ),
      Lektion(
        title: "Nebel der Ungewissheit",
        kern:
            "Ein großer Teil dessen, was man im Krieg erfährt, ist unsicher, widersprüchlich oder falsch.",
        erklaerung:
            "Clausewitz beschreibt, dass Nachrichten im Krieg oft unvollständig sind und sich widersprechen. Man handelt fast immer ohne volle Klarheit. Das gilt auch im Beruf und im Leben. Wer auf vollständige Gewissheit wartet, handelt nie. Wichtig ist, Meldungen zu prüfen, nicht jede Angst für bare Münze zu nehmen und trotzdem entscheiden zu können. Schlechte Nachrichten wirken oft größer, als sie sind.",
        schritte: [
          "Trenne, was du sicher weißt, von dem, was du nur vermutest.",
          "Prüfe wichtige Meldungen über eine zweite Quelle.",
          "Setz dir eine Frist, bis wann du entscheidest.",
          "Entscheide mit dem besten Stand und passe später an.",
        ],
        beispiel:
            "Im Team kursiert das Gerücht, ein großer Kunde springe ab. Statt in Panik zu geraten, ruft die Projektleiterin direkt beim Kunden an. Es stellt sich heraus, dass nur ein Termin verschoben wurde.",
        uebung:
            "Nimm eine Sorge, die dich gerade beschäftigt, und schreib auf, was davon belegt ist und was nur vermutet.",
        schutz:
            "Wer dich mit unklaren Schreckensmeldungen zu schnellen Entscheidungen drängen will, nutzt den Nebel aus. Verlange Belege und nimm dir die Zeit, eine zweite Quelle zu fragen.",
      ),
      Lektion(
        title: "Der Schwerpunkt",
        kern:
            "Alle Kraft gehört auf den einen Punkt, von dem das Ganze abhängt.",
        erklaerung:
            "Clausewitz spricht vom Schwerpunkt als dem Zentrum, auf dem alles ruht. Trifft man ihn, gerät das Ganze ins Wanken. Verteilt man die Kräfte gleichmäßig auf alles, erreicht man nirgends genug. Im Alltag bedeutet das: Finde die eine Sache, die den größten Unterschied macht. Konzentriere dich dort, statt dich in vielen kleinen Aufgaben zu verlieren.",
        schritte: [
          "Schreib alle Aufgaben eines Projekts auf.",
          "Frag bei jeder: Wenn nur das gelingt, was ändert sich dann?",
          "Wähle die Aufgabe mit der größten Wirkung als Schwerpunkt.",
          "Gib ihr deine beste Zeit des Tages.",
          "Schiebe Nebensachen bewusst nach hinten.",
        ],
        beispiel:
            "Ein kleiner Laden will mehr verkaufen und plant zehn Maßnahmen. Die Inhaberin merkt, dass die meisten Kunden über Empfehlungen kommen. Sie steckt ihre Kraft in guten Service und Empfehlungen, nicht in zehn Dinge gleichzeitig.",
        uebung:
            "Bestimme für morgen die eine Aufgabe, die am meisten bewirkt, und erledige sie zuerst.",
        schutz:
            "Achte darauf, ob jemand dich mit vielen kleinen Aufgaben beschäftigt, damit du deinen wichtigsten Punkt aus dem Blick verlierst. Kenne ihn und halte dort Zeit und Kraft zurück.",
      ),
      Lektion(
        title: "Der Kulminationspunkt",
        kern:
            "Jeder Angriff verliert mit der Zeit an Kraft, und es gibt einen Punkt, an dem man aufhören muss.",
        erklaerung:
            "Clausewitz beschreibt, dass ein Angreifer mit jedem Schritt schwächer wird. Wege werden länger, Kräfte verbrauchen sich. Wer über den Höhepunkt hinaus weitermacht, riskiert, alles Gewonnene zu verlieren. Diesen Punkt nennt er Kulminationspunkt. Im Leben heißt das: Erkenne, wann ein Erfolg ausgereizt ist. Sichere ihn, bevor du dich überdehnst.",
        schritte: [
          "Beobachte, ob der Aufwand pro Fortschritt steigt.",
          "Lege vorher fest, was als Erfolg reicht.",
          "Sichere Erreichtes, bevor du weitermachst.",
          "Gönn dir und deinem Team Erholung, bevor die Kräfte ausgehen.",
        ],
        beispiel:
            "Ein junges Unternehmen wächst schnell und eröffnet einen Standort nach dem anderen. Irgendwann reicht das Personal nicht mehr, die Qualität sinkt. Hätte es nach dem dritten Standort innegehalten, wäre der Ruf intakt geblieben.",
        uebung:
            "Überlege bei einem laufenden Vorhaben, woran du merken würdest, dass du den Höhepunkt überschritten hast.",
        schutz:
            "Wer dich nach einem Erfolg zu immer mehr antreibt, ohne auf deine Kräfte zu achten, führt dich über den Kulminationspunkt. Sag rechtzeitig: Bis hierhin, jetzt sichern wir.",
      ),
      Lektion(
        title: "Verteidigung als stärkere Form",
        kern:
            "Die verteidigende Form ist an sich stärker als die angreifende, aber sie hat den schwächeren Zweck.",
        erklaerung:
            "Clausewitz zeigt, dass der Verteidiger Vorteile hat: Er kennt das Gelände, kann sich vorbereiten und muss nur standhalten. Der Angreifer muss mehr Kraft aufbringen. Doch Verteidigung allein bewahrt nur, sie gewinnt nichts Neues. Klug ist, aus einer starken Lage heraus zum richtigen Zeitpunkt zu handeln. Im Alltag heißt das: Erst sichere Grundlagen schaffen, dann vorangehen.",
        schritte: [
          "Sichere zuerst deine Grundlagen: Gesundheit, Rücklagen, Kernaufgaben.",
          "Nutze Zeiten der Ruhe zur Vorbereitung.",
          "Warte auf eine gute Gelegenheit, statt blind loszulegen.",
          "Geh aus der gesicherten Lage gezielt nach vorn.",
        ],
        beispiel:
            "Ein Handwerker will sich selbstständig machen. Er baut zuerst Rücklagen und einen Kundenstamm auf, während er noch angestellt ist. Als er kündigt, steht er auf sicherem Boden.",
        uebung:
            "Schreib eine Grundlage auf, die du stärken solltest, bevor du deinen nächsten großen Schritt machst.",
        schutz:
            "Wer dich zu einem hastigen Angriff reizt, will dich aus deiner sicheren Lage locken. Antworte erst, wenn du vorbereitet bist, und nicht dann, wenn es dem anderen passt.",
      ),
      Lektion(
        title: "Das Genie",
        kern:
            "Gute Führung braucht einen klaren Blick und die Entschlossenheit, danach zu handeln.",
        erklaerung:
            "Mit Genie meint Clausewitz keine Wunderbegabung. Er meint eine Mischung aus Verstand und Charakter. Dazu gehört der schnelle, treffende Blick für die Lage, den er Coup d’oeil nennt. Dazu gehört Entschlossenheit, die Zweifel aushält. Und dazu gehört Standhaftigkeit, wenn Eindrücke einen umwerfen wollen. Diese Eigenschaften lassen sich durch Erfahrung und Übung stärken.",
        schritte: [
          "Übe, eine Lage in wenigen Sätzen zusammenzufassen.",
          "Triff kleine Entscheidungen bewusst schnell.",
          "Halte an einer guten Entscheidung fest, auch wenn Gegenwind kommt.",
          "Ändere sie nur bei neuen Tatsachen, nicht wegen Stimmungen.",
        ],
        beispiel:
            "Bei einem Notfall in der Werkstatt reden alle durcheinander. Die Meisterin schaut kurz, erkennt das Hauptproblem und verteilt klare Aufgaben. Sie bleibt dabei, bis die Lage sicher ist.",
        uebung:
            "Triff heute drei kleine Entscheidungen, die du sonst aufschieben würdest, innerhalb einer Minute.",
        schutz:
            "Entschlossenes Auftreten ist noch kein Beweis für einen klaren Blick. Prüfe bei Menschen, die führen wollen, ob sie Fehler zugeben und ihre Entscheidungen begründen.",
      ),
      Lektion(
        title: "Zweck, Ziel und Mittel",
        kern:
            "Der Zweck sagt, wofür, das Ziel sagt, was erreicht werden muss, die Mittel sagen, womit.",
        erklaerung:
            "Clausewitz unterscheidet sauber zwischen dem politischen Zweck, dem militärischen Ziel und den Mitteln. Wer diese Ebenen vermischt, plant falsch. Der Zweck ist der eigentliche Grund. Das Ziel ist ein messbarer Zustand, der dem Zweck dient. Die Mittel sind die Kräfte und Werkzeuge. Diese Ordnung hilft bei jedem Vorhaben.",
        schritte: [
          "Schreib den Zweck auf: Wofür mache ich das?",
          "Leite ein klares Ziel ab: Woran sehe ich, dass ich es erreicht habe?",
          "Liste die Mittel auf: Zeit, Geld, Menschen, Wissen.",
          "Prüfe, ob die Mittel zum Ziel passen und das Ziel zum Zweck.",
        ],
        beispiel:
            "Zweck: gesünder leben. Ziel: dreimal pro Woche dreißig Minuten bewegen. Mittel: Laufschuhe, ein fester Termin im Kalender, eine Freundin als Begleitung.",
        uebung:
            "Ordne ein eigenes Vorhaben nach Zweck, Ziel und Mittel und schreib es in drei Zeilen auf.",
        schutz:
            "Wenn jemand nur über Mittel spricht, frag nach dem Zweck. Bleibt die Antwort vage, sollst du vielleicht für etwas arbeiten, dem du nie zugestimmt hättest.",
      ),
      Lektion(
        title: "Moral und Kräfte",
        kern:
            "Die seelischen Kräfte entscheiden oft mehr als Zahlen und Material.",
        erklaerung:
            "Clausewitz betont die moralischen Größen: Mut, Vertrauen, Geist der Truppe, Charakter der Führung. Diese Kräfte lassen sich nicht zählen, wirken aber stark. Eine gut ausgerüstete, aber entmutigte Gruppe verliert gegen eine kleinere, die an ihre Sache glaubt. Im Alltag gilt das für Teams, Familien und dich selbst. Wer die Stimmung vernachlässigt, verschenkt Kraft.",
        schritte: [
          "Achte darauf, wie es dir und anderen innerlich geht.",
          "Erkenne Fortschritte an, auch kleine.",
          "Erkläre, warum eine Aufgabe wichtig ist.",
          "Stell dich vor dein Team, wenn es schwierig wird.",
        ],
        beispiel:
            "Ein Projekt läuft zäh, das Team ist erschöpft. Der Leiter nimmt sich Zeit, zeigt, was schon geschafft ist, und nimmt eine lästige Aufgabe selbst. Die Stimmung dreht sich spürbar.",
        uebung: "Sag heute einem Menschen konkret, was er gut gemacht hat.",
        schutz:
            "Wer dich systematisch entmutigt, schwächt deine stärkste Kraft. Achte darauf, wer dir regelmäßig den Mut nimmt, und halte Abstand.",
      ),
      Lektion(
        title: "Wechselwirkung",
        kern:
            "Man handelt nie gegen eine tote Masse, sondern gegen einen Gegner, der ebenfalls handelt.",
        erklaerung:
            "Clausewitz beschreibt den Krieg als Zusammenspiel zweier Willen. Jeder reagiert auf den anderen, und so kann sich der Konflikt immer weiter steigern. Das gilt für Verhandlungen, Wettbewerb und Streit. Dein Plan trifft auf Menschen, die eigene Pläne haben. Wer das mitdenkt, plant besser und vermeidet unnötige Eskalation.",
        schritte: [
          "Überlege, wie die andere Seite auf deinen Schritt reagiert.",
          "Denke zwei Züge weiter: Was tust du dann?",
          "Frag dich, ob dein Schritt zu einer Steigerung führt, die keiner will.",
          "Lass der anderen Seite einen Weg, ohne Gesichtsverlust einzulenken.",
        ],
        beispiel:
            "Ein Mieter will gegen eine Mieterhöhung vorgehen und schreibt einen scharfen Brief. Bevor er ihn abschickt, überlegt er die Reaktion des Vermieters. Er wählt einen sachlichen Ton und bekommt ein Gesprächsangebot.",
        uebung:
            "Denk bei einer anstehenden Nachricht oder einem Gespräch zwei Reaktionen der anderen Seite voraus.",
        schutz:
            "Wenn jemand dich provoziert, will er oft eine Reaktion, die ihm nützt. Antworte nicht im gleichen Ton, sondern nach deinem eigenen Ziel.",
      ),
    ],
  ),
  Lehre(
    id: "einstein_planck",
    world: "materie",
    title: "Die Originalarbeiten",
    author: "Albert Einstein und Max Planck",
    year: "1901 und 1905",
    textAsset: "assets/bibliothek/einstein_planck.json",
    source: "Deutsche Originale, gemeinfrei",
    intro:
        "Max Planck und Albert Einstein haben ihre wichtigsten Arbeiten auf Deutsch geschrieben, in den Annalen der Physik. Planck führte das Wirkungsquantum ein, Einstein folgte 1905 mit Lichtquanten, Relativität und der Gleichung E gleich m mal c Quadrat. Diese Lehre erklärt in einfachen Worten, was in den Arbeiten steht. Noch wichtiger ist, wie die beiden gedacht haben. Ihre Denkweise lässt sich auf jedes Problem anwenden.",
    lessons: [
      Lektion(
        title: "Das Wirkungsquantum",
        kern:
            "Energie wird nicht beliebig fein abgegeben, sondern in kleinen Paketen, deren Größe von der Frequenz abhängt.",
        erklaerung:
            "Planck wollte erklären, wie viel Licht welcher Farbe ein heißer Körper abstrahlt. Die bekannte Physik lieferte dafür falsche Ergebnisse. Er fand eine Formel, die zu den Messungen passte, musste dafür aber annehmen, dass Energie in Portionen kommt. Die Größe einer Portion ist die Frequenz mal einer neuen Naturkonstante, dem Wirkungsquantum h. Planck selbst sah das zunächst eher als Rechenkniff. Erst später wurde klar, dass hier eine ganz neue Physik begann.",
        schritte: [
          "Nimm ernst, wenn Messungen nicht zur Theorie passen.",
          "Suche zuerst eine Formel, die die Daten richtig beschreibt.",
          "Frag dann, welche Annahme dahinter stecken müsste.",
          "Sei bereit, eine ungewohnte Annahme zu prüfen.",
        ],
        beispiel:
            "Ein Bäcker merkt, dass sein Teig im Winter anders geht als im Sommer. Statt das Rezept zu verteidigen, misst er die Raumtemperatur und passt die Gehzeit an. Die Daten führen ihn zur Ursache.",
        uebung:
            "Such dir etwas in deinem Alltag, das nicht so funktioniert, wie du erwartest, und schreib auf, welche Annahme falsch sein könnte.",
      ),
      Lektion(
        title: "Lichtquanten",
        kern:
            "Licht verhält sich in manchen Versuchen so, als bestünde es aus einzelnen Energiepaketen.",
        erklaerung:
            "Einstein ging 1905 einen Schritt weiter als Planck. Er schlug vor, dass Licht selbst aus Energiepaketen besteht, heute Photonen genannt. Damit erklärte er den Photoeffekt: Licht schlägt Elektronen aus Metall, aber nur, wenn seine Frequenz hoch genug ist. Die Helligkeit allein reicht nicht. Einstein nannte seinen Gedanken vorsichtig einen heuristischen Gesichtspunkt, also eine hilfreiche Sichtweise. Für diese Arbeit bekam er 1921 den Nobelpreis.",
        schritte: [
          "Nimm eine Idee, die woanders funktioniert hat, und frag, ob sie auch hier passt.",
          "Leite aus der Idee eine prüfbare Vorhersage ab.",
          "Formuliere vorsichtig, solange der Beweis fehlt.",
          "Lass Versuche entscheiden, nicht Gewohnheit.",
        ],
        beispiel:
            "Eine Lehrerin merkt, dass eine Methode aus dem Sportverein auch im Unterricht helfen könnte: kurze Übungsrunden mit Pause. Sie probiert es zwei Wochen aus und vergleicht die Ergebnisse.",
        uebung:
            "Übertrage heute eine bewährte Lösung aus einem Bereich deines Lebens auf einen anderen und beobachte, was passiert.",
      ),
      Lektion(
        title: "Relativität der Gleichzeitigkeit",
        kern:
            "Ob zwei Ereignisse gleichzeitig sind, hängt davon ab, wie sich der Beobachter bewegt.",
        erklaerung:
            "Einstein fragte in seiner Arbeit zur Elektrodynamik bewegter Körper, was gleichzeitig eigentlich heißt. Man muss Uhren an verschiedenen Orten abgleichen, und das geht nur mit Signalen, etwa mit Licht. Er setzte voraus, dass Licht für alle Beobachter gleich schnell ist. Daraus folgt: Zwei Ereignisse, die für den einen gleichzeitig sind, sind es für einen bewegten anderen nicht. Es gibt keine allgemeingültige Jetzt-Zeit für das ganze Weltall. Das klang unglaublich, ergab sich aber zwingend aus zwei einfachen Annahmen.",
        schritte: [
          "Nimm einen Begriff, den alle für selbstverständlich halten.",
          "Frag: Wie würde man das genau messen?",
          "Folge der Antwort, auch wenn sie überrascht.",
        ],
        beispiel:
            "In einer Firma sagen alle, ein Projekt sei „pünktlich“. Jemand fragt, woran genau man Pünktlichkeit misst. Es zeigt sich, dass jede Abteilung einen anderen Stichtag meint.",
        uebung:
            "Wähle ein Wort, das in deinem Umfeld oft benutzt wird, und schreib auf, wie man es genau messen oder prüfen könnte.",
      ),
      Lektion(
        title: "Zeitdehnung",
        kern:
            "Eine bewegte Uhr geht, von außen betrachtet, langsamer als eine ruhende.",
        erklaerung:
            "Aus denselben Annahmen leitete Einstein ab, dass Zeit für bewegte Körper langsamer vergeht. Bei Alltagsgeschwindigkeiten ist der Unterschied winzig. Er wurde aber später gemessen, etwa an Teilchen aus der Höhenstrahlung, die länger leben, als sie dürften, und mit Atomuhren in Flugzeugen. Auch Satellitennavigation muss solche Effekte berücksichtigen. Eine Folgerung, die absurd klang, hat sich als Tatsache erwiesen. Das zeigt, wie weit sauberes Denken tragen kann.",
        schritte: [
          "Zieh aus deinen Annahmen alle Folgerungen, auch die seltsamen.",
          "Frag, wie man eine seltsame Folgerung prüfen könnte.",
          "Warte auf die Prüfung, bevor du sie verwirfst oder glaubst.",
        ],
        beispiel:
            "Ein Gärtner schließt aus seinen Notizen, dass eine bestimmte Pflanze im Schatten besser wächst, was allen Ratgebern widerspricht. Er setzt zwei Pflanzen an verschiedene Stellen und vergleicht. Die Folgerung stimmt.",
        uebung:
            "Nimm eine Überzeugung von dir und schreib eine Folgerung auf, die daraus zwingend folgen müsste. Prüfe, ob sie stimmt.",
      ),
      Lektion(
        title: "Energie und Masse",
        kern: "Gibt ein Körper Energie ab, wird er ein wenig leichter.",
        erklaerung:
            "Im Herbst 1905 schrieb Einstein eine kurze Nachfolgearbeit mit der Frage, ob die Trägheit eines Körpers von seinem Energieinhalt abhängt. Er zeigte: Wenn ein Körper Energie als Strahlung abgibt, nimmt seine Masse ab. Masse und Energie sind zwei Seiten derselben Sache. Heute schreibt man das als E gleich m mal c Quadrat. Weil c, die Lichtgeschwindigkeit, so groß ist, steckt in wenig Masse sehr viel Energie. Einstein selbst schlug vor, die Idee an radioaktiven Stoffen zu prüfen.",
        schritte: [
          "Frag dich, ob zwei Dinge, die du getrennt denkst, zusammenhängen.",
          "Folge einem Ergebnis bis zum Ende, auch in einer kurzen Notiz.",
          "Schlage selbst vor, wie man deine Idee prüfen könnte.",
        ],
        beispiel:
            "Eine Selbstständige trennt in Gedanken Zeit und Geld. Als sie ihre Stunden aufschreibt, sieht sie, dass jede verlorene Stunde direkt Einnahmen kostet. Beides ist eine Sache.",
        uebung:
            "Finde zwei Bereiche in deinem Leben, die du getrennt betrachtest, und schreib auf, wie sie zusammenhängen.",
      ),
      Lektion(
        title: "Das Gedankenexperiment",
        kern:
            "Man kann eine Frage oft schon im Kopf durchspielen, bevor man ein Gerät baut.",
        erklaerung:
            "Einstein erzählte später, dass er sich schon als Jugendlicher fragte, wie ein Lichtstrahl aussähe, wenn man neben ihm herliefe. Solche Gedankenexperimente nutzte er immer wieder. Man stellt sich eine einfache Lage vor und fragt, was nach den bekannten Regeln passieren müsste. Wenn das Ergebnis unsinnig ist, stimmt etwas an den Regeln nicht. Das kostet nichts und schärft das Denken. Gedankenexperimente ersetzen keine Messung, zeigen aber, wo man suchen muss.",
        schritte: [
          "Stell dir die Lage so einfach wie möglich vor.",
          "Wende die Regeln an, die du für gültig hältst.",
          "Schau, ob das Ergebnis Sinn ergibt.",
          "Wenn nicht, suche die Regel, die nicht passt.",
        ],
        beispiel:
            "Vor einer neuen Regel im Verein spielt der Vorstand im Kopf durch, was ein neues Mitglied am ersten Tag erlebt. Dabei fällt auf, dass es drei Formulare doppelt ausfüllen müsste. Die Regel wird vorher verbessert.",
        uebung:
            "Spiel einen Ablauf, den du planst, im Kopf Schritt für Schritt aus Sicht eines Beteiligten durch.",
      ),
      Lektion(
        title: "Annahmen prüfen",
        kern:
            "Die größten Fortschritte kamen, als selbstverständliche Annahmen in Frage gestellt wurden.",
        erklaerung:
            "Vor Einstein galt es als klar, dass Zeit überall gleich abläuft. Niemand hatte das je bewiesen, man hatte es nur nie bezweifelt. Einstein stellte diese Annahme in Frage und ersetzte sie durch zwei klar benannte Grundsätze. Auch Planck gab eine Annahme auf, die als sicher galt, nämlich dass Energie stetig fließt. Beide zeigen: Oft steckt das Problem nicht in der Rechnung, sondern in dem, was man stillschweigend voraussetzt.",
        schritte: [
          "Schreib bei einem Problem alle Annahmen auf, auch die selbstverständlichen.",
          "Markiere die, die nie geprüft wurden.",
          "Frag bei jeder: Was wäre, wenn das nicht stimmt?",
          "Prüfe die wichtigste davon gezielt.",
        ],
        beispiel:
            "Ein Team glaubt, Kunden wollten den niedrigsten Preis. Eine Befragung zeigt, dass ihnen schnelle Lieferung wichtiger ist. Die stille Annahme war falsch.",
        uebung:
            "Schreib bei einem aktuellen Problem drei Annahmen auf, die du bisher nie geprüft hast.",
        schutz:
            "Manipulation arbeitet oft mit versteckten Annahmen, die nebenbei als selbstverständlich verkauft werden. Frag nach: Woher wissen wir das eigentlich?",
      ),
      Lektion(
        title: "Von wenigen Grundsätzen ausgehen",
        kern:
            "Aus wenigen klaren Grundsätzen lassen sich durch sauberes Folgern viele Ergebnisse ableiten.",
        erklaerung:
            "Einsteins Relativitätsarbeit beruht auf nur zwei Grundsätzen. Erstens gelten die Naturgesetze für alle gleichförmig bewegten Beobachter gleich. Zweitens ist die Lichtgeschwindigkeit für alle gleich. Alles andere folgt daraus. Diese Arbeitsweise schafft Klarheit, weil jeder die Grundlagen kennt und die Folgerungen nachprüfen kann. Sie lässt sich auf Regeln, Werte und Pläne übertragen.",
        schritte: [
          "Schreib für ein Vorhaben höchstens drei Grundsätze auf.",
          "Leite daraus konkrete Regeln ab.",
          "Prüfe jede neue Entscheidung gegen die Grundsätze.",
          "Ändere einen Grundsatz nur bewusst und dann überall.",
        ],
        beispiel:
            "Eine Familie legt zwei Grundsätze fürs Wochenende fest: gemeinsames Essen und kein Handy am Tisch. Viele kleine Streitfragen lösen sich von selbst, weil man nur noch an den Grundsätzen prüft.",
        uebung:
            "Formuliere für einen Lebensbereich zwei Grundsätze und leite eine konkrete Regel daraus ab.",
      ),
    ],
  ),
  Lehre(
    id: "mark_aurel",
    world: "materie",
    title: "Selbstbetrachtungen",
    author: "Mark Aurel",
    year: "um 175",
    textAsset: "assets/bibliothek/mark_aurel.json",
    source: "Alte deutsche Übersetzung, gemeinfrei",
    intro:
        "Mark Aurel war römischer Kaiser und zugleich Philosoph der Stoa. Seine Selbstbetrachtungen schrieb er für sich selbst, oft auf Feldzügen, nicht für die Öffentlichkeit. Darin ermahnt er sich, gerecht, ruhig und pflichtbewusst zu bleiben. Gerade weil er Macht hatte, sind seine Gedanken über Selbstbeherrschung so wertvoll. Diese Lehre macht daraus Übungen für Führung und Alltag.",
    lessons: [
      Lektion(
        title: "Was in deiner Macht steht",
        kern:
            "Kümmere dich um dein eigenes Urteil und Handeln, nicht um das, was du nicht lenken kannst.",
        erklaerung:
            "Die Stoiker trennen klar: Manches liegt bei uns, vieles nicht. Bei uns liegen unsere Urteile, Absichten und Handlungen. Nicht bei uns liegen das Wetter, die Meinung anderer, der Ausgang vieler Dinge. Mark Aurel erinnert sich immer wieder daran, seine Kraft nur auf das Erste zu richten. Das bringt Ruhe und macht wirksamer. Wer sich über Unveränderliches ärgert, verliert Kraft für das, was er ändern kann.",
        schritte: [
          "Schreib eine Sorge auf.",
          "Teile sie in zwei Spalten: was du beeinflussen kannst und was nicht.",
          "Plane einen Schritt für die erste Spalte.",
          "Lass die zweite Spalte bewusst los.",
        ],
        beispiel:
            "Ein Bewerber wartet auf eine Zusage. Ob er genommen wird, liegt nicht bei ihm. Die Vorbereitung auf das zweite Gespräch schon, also konzentriert er sich darauf.",
        uebung:
            "Mach heute die Zwei-Spalten-Übung mit einer Sache, die dich gerade beunruhigt.",
      ),
      Lektion(
        title: "Die Morgenbesinnung",
        kern:
            "Sag dir am Morgen, dass dir heute schwierige Menschen begegnen werden, und dass sie es aus Unwissen tun.",
        erklaerung:
            "Zu Beginn des zweiten Buchs bereitet sich Mark Aurel auf den Tag vor. Er erwartet Undankbare, Aufdringliche und Unfreundliche. Er erinnert sich, dass sie nicht wissen, was gut und schlecht ist, und dass sie Menschen wie er sind. So kann ihn ihr Verhalten nicht überraschen und nicht beschädigen. Wer sich innerlich vorbereitet, reagiert ruhiger. Das ist keine Schwarzmalerei, sondern eine Schutzimpfung für den Tag.",
        schritte: [
          "Nimm dir morgens zwei Minuten Ruhe.",
          "Stell dir vor, welche schwierigen Lagen heute kommen könnten.",
          "Leg fest, wie du ruhig reagieren willst.",
          "Erinnere dich, dass die anderen auch nur Menschen mit Fehlern sind.",
        ],
        beispiel:
            "Eine Teamleiterin weiß, dass in der Besprechung ein Kollege wieder unterbrechen wird. Sie nimmt sich vor, ruhig zu bleiben und freundlich auf ihre Redezeit zu bestehen. Als es passiert, gelingt es ihr.",
        uebung:
            "Mach morgen früh die zweiminütige Morgenbesinnung, bevor du aufs Handy schaust.",
      ),
      Lektion(
        title: "Die Dinge und unser Urteil",
        kern:
            "Nicht die Dinge selbst beunruhigen uns, sondern unsere Meinung über sie.",
        erklaerung:
            "Mark Aurel schreibt mehrfach, dass Ereignisse uns erst durch unser Urteil verletzen. Eine Kritik ist zunächst nur Worte. Erst wenn wir sie als Kränkung deuten, schmerzt sie. Lässt man das Urteil weg, bleibt die nackte Tatsache. Das heißt nicht, alles hinzunehmen. Es heißt, zwischen Ereignis und Reaktion einen Moment zu prüfen.",
        schritte: [
          "Bemerke, wenn dich etwas aufregt.",
          "Beschreibe das Ereignis nüchtern, ohne Wertung.",
          "Schau dir dein Urteil darüber an.",
          "Frag dich, ob es ein anderes, ruhigeres Urteil gibt.",
        ],
        beispiel:
            "Eine Nachricht bleibt lange unbeantwortet. Das Urteil lautet: Er ignoriert mich. Die nüchterne Tatsache: Er hat noch nicht geantwortet. Später stellt sich heraus, dass er krank war.",
        uebung:
            "Schreib heute ein Ärgernis einmal als nackte Tatsache und einmal mit deinem Urteil auf. Vergleiche.",
      ),
      Lektion(
        title: "Die Gegenwart",
        kern:
            "Jeder lebt nur den gegenwärtigen Augenblick, alles andere ist vergangen oder ungewiss.",
        erklaerung:
            "Mark Aurel erinnert sich daran, dass man nur das Jetzt verlieren kann. Die Vergangenheit ist vorbei, die Zukunft noch nicht da. Wer sich mit beidem quält, verpasst das Einzige, was er wirklich hat. Er rät, jede Handlung so zu tun, als wäre sie die letzte des Lebens: aufmerksam, ernst und ohne Hast. Das macht die Arbeit besser und den Kopf ruhiger.",
        schritte: [
          "Wähle eine Tätigkeit und mach nur diese.",
          "Leg alles andere weg, auch das Handy.",
          "Bemerke, wenn deine Gedanken wandern, und hol sie zurück.",
          "Schließ die Tätigkeit ab, bevor du die nächste beginnst.",
        ],
        beispiel:
            "Ein Vater spielt mit seiner Tochter und denkt dabei an die Arbeit. Er nimmt sich vor, eine halbe Stunde nur zu spielen. Das Kind merkt den Unterschied sofort.",
        uebung:
            "Erledige heute eine Aufgabe von zwanzig Minuten ohne jede Ablenkung.",
      ),
      Lektion(
        title: "Aufstehen zur Arbeit",
        kern:
            "Wenn du morgens nicht aufstehen willst, erinnere dich, dass du zum Wirken als Mensch geboren bist.",
        erklaerung:
            "Am Anfang des fünften Buchs ringt Mark Aurel mit der Bettdecke. Er fragt sich, ob er nur für das Behagen gemacht ist. Er schaut auf Pflanzen, Vögel und Bienen, die alle ihre Aufgabe erfüllen. Auch der Kaiser kämpfte also mit der Trägheit. Sein Rezept: sich an den Sinn der eigenen Arbeit erinnern. Pflicht ist bei ihm kein Zwang, sondern das, was einem Menschen entspricht.",
        schritte: [
          "Schreib auf, wofür deine Arbeit anderen nützt.",
          "Leg diesen Satz dorthin, wo du ihn morgens siehst.",
          "Beginne mit einer kleinen, klaren Aufgabe.",
          "Lobe dich nicht fürs Aufstehen, sondern fürs Tun.",
        ],
        beispiel:
            "Eine Pflegerin hat einen schweren Dienst vor sich. Sie erinnert sich an die alte Dame, die sich jedes Mal über ihren Besuch freut. Das gibt ihr den Ruck, aufzustehen.",
        uebung:
            "Schreib heute in einem Satz auf, wem deine Arbeit nützt, und lies ihn morgen früh.",
      ),
      Lektion(
        title: "Die innere Zuflucht",
        kern:
            "Nirgends findet der Mensch eine ruhigere Zuflucht als in seiner eigenen Seele.",
        erklaerung:
            "Viele suchen Erholung auf dem Land, am Meer oder in den Bergen. Mark Aurel schreibt im vierten Buch, dass man sich jederzeit in sich selbst zurückziehen kann. Dazu braucht es ein paar klare Gedanken, die man schnell parat hat. Sie stellen die Ruhe wieder her und schicken einen gestärkt zurück. Das ist kein Rückzug aus der Welt, sondern eine kurze Pause mitten in ihr.",
        schritte: [
          "Such dir zwei oder drei Sätze, die dich beruhigen.",
          "Schreib sie auf eine Karte oder ins Handy.",
          "Atme in angespannten Momenten dreimal ruhig und lies sie.",
          "Kehr dann bewusst zu deiner Aufgabe zurück.",
        ],
        beispiel:
            "Ein Verkäufer hat einen wütenden Kunden vor sich. Er nimmt drei ruhige Atemzüge und erinnert sich an seinen Satz: Das ist nicht gegen mich. Er bleibt freundlich und klärt das Problem.",
        uebung:
            "Schreib heute drei Sätze auf, die dir in Stress helfen sollen.",
      ),
      Lektion(
        title: "Dank an die Lehrer",
        kern: "Halte fest, was du von wem gelernt hast, und sei dankbar dafür.",
        erklaerung:
            "Das erste Buch der Selbstbetrachtungen ist eine lange Liste des Dankes. Mark Aurel nennt Großvater, Mutter, Lehrer und Freunde und schreibt, was er von jedem gelernt hat. Von dem einen Bescheidenheit, von der anderen Großzügigkeit, von einem Lehrer Fleiß. Diese Liste zeigt Demut: Er sieht sich als Ergebnis vieler Einflüsse. Dankbarkeit macht klarer, welche Eigenschaften man pflegen will.",
        schritte: [
          "Schreib die Namen von fünf Menschen auf, die dich geprägt haben.",
          "Notiere zu jedem eine Eigenschaft, die du von ihm gelernt hast.",
          "Überlege, welche davon du heute stärker leben willst.",
          "Sag einem davon, wenn möglich, Danke.",
        ],
        beispiel:
            "Ein Abteilungsleiter schreibt seine Liste und merkt, dass seine erste Chefin ihm Geduld beigebracht hat. Er nimmt sich vor, mit neuen Leuten genauso geduldig zu sein.",
        uebung:
            "Schreib heute deine eigene kurze Dankesliste mit mindestens drei Namen.",
      ),
      Lektion(
        title: "Das Wohl des Ganzen",
        kern:
            "Was dem Bienenstock nicht nützt, nützt auch der einzelnen Biene nicht.",
        erklaerung:
            "Mark Aurel sieht den Menschen als Teil einer Gemeinschaft. Was der Gemeinschaft schadet, kann dem Einzelnen auf Dauer nicht guttun. Als Kaiser prüfte er seine Entscheidungen daran. Für Führungskräfte heißt das: Ein Vorteil, der dem Team schadet, ist kein echter Vorteil. Im Alltag heißt es, das eigene Handeln auch am Nutzen für andere zu messen.",
        schritte: [
          "Frag bei einer Entscheidung: Wem nützt sie, wem schadet sie?",
          "Prüfe, ob dein Vorteil auf Kosten der Gemeinschaft geht.",
          "Such nach einer Lösung, die beiden dient.",
          "Wenn das nicht geht, wäge ehrlich ab.",
        ],
        beispiel:
            "Ein Mitarbeiter könnte einen Fehler einem Kollegen zuschieben. Das würde ihm kurz helfen, aber das Vertrauen im Team zerstören. Er nennt den Fehler offen, und das Team löst ihn gemeinsam.",
        uebung:
            "Prüfe heute eine Entscheidung mit der Frage: Nützt das auch dem Ganzen?",
      ),
      Lektion(
        title: "Die beste Antwort",
        kern:
            "Die beste Art, sich zu wehren, ist, nicht so zu werden wie der, der dir Unrecht tut.",
        erklaerung:
            "Mark Aurel war von Neidern, Verrätern und Schmeichlern umgeben. Er schreibt sich auf, dass Rache ihn nur dem Täter ähnlich machen würde. Besser sei es, gerecht zu bleiben und den anderen, wenn möglich, eines Besseren zu belehren. Das ist keine Schwäche. Wer sich nicht provozieren lässt, behält die Kontrolle über sich selbst. Er kann dennoch Grenzen setzen und Unrecht klar benennen.",
        schritte: [
          "Bemerke den Wunsch, es dem anderen heimzuzahlen.",
          "Frag dich: Will ich so handeln wie er?",
          "Setz eine klare Grenze, ohne zu demütigen.",
          "Handle nach deinen eigenen Maßstäben weiter.",
        ],
        beispiel:
            "Eine Kollegin wird in einer Mail vor allen kritisiert. Sie antwortet nicht scharf, sondern sachlich und bittet um ein Gespräch. Wer die Mails liest, sieht, wer sich angemessen verhält.",
        uebung:
            "Wenn dich heute jemand ärgert, antworte bewusst einen Ton ruhiger, als dir zumute ist.",
        schutz:
            "Manche provozieren gezielt, damit du dich ins Unrecht setzt. Bleib ruhig und sachlich, dann läuft die Provokation ins Leere.",
      ),
      Lektion(
        title: "Vergänglichkeit",
        kern:
            "Alles ist im Wandel, auch Ruhm, Ärger und Besitz, und bald ist es vergessen.",
        erklaerung:
            "Mark Aurel erinnert sich oft daran, wie kurz alles ist. Berühmte Herrscher vor ihm sind vergessen, ebenso ihre Sorgen und Streitigkeiten. Das soll nicht traurig machen, sondern entlasten. Vieles, worüber man sich aufregt, ist in ein paar Jahren unwichtig. Wer das sieht, kann großzügiger und gelassener sein. Gleichzeitig wird klar, dass die Zeit kostbar ist und für Wichtiges genutzt werden sollte.",
        schritte: [
          "Frag bei einem Ärger: Wird das in fünf Jahren noch wichtig sein?",
          "Wenn nein, gönn ihm weniger Raum.",
          "Frag umgekehrt: Was wird in fünf Jahren wichtig sein?",
          "Gib diesem Wichtigen heute etwas Zeit.",
        ],
        beispiel:
            "Ein Mann ärgert sich tagelang über einen Kratzer am Auto. Als er die Fünf-Jahre-Frage stellt, muss er lachen. Er ruft stattdessen seinen alten Freund an, den er lange nicht gesprochen hat.",
        uebung:
            "Stell heute bei einem Ärger die Fünf-Jahre-Frage und handle danach.",
      ),
    ],
  ),
  Lehre(
    id: "humboldt_kosmos",
    world: "materie",
    title: "Kosmos (Auszug)",
    author: "Alexander von Humboldt",
    year: "1845",
    textAsset: "assets/bibliothek/humboldt_kosmos.json",
    source: "Kosmos, erster Band von 1845, gemeinfrei",
    intro:
        "Alexander von Humboldt war Naturforscher, Reisender und einer der bekanntesten Gelehrten seiner Zeit. Im Kosmos, dessen erster Band 1845 erschien, wollte er die ganze Natur als zusammenhängendes Ganzes beschreiben. Er hatte auf seinen Reisen unermüdlich beobachtet, gemessen und verglichen. Diese Lehre zeigt, wie er gearbeitet hat. Seine Methode hilft, die Welt und die eigenen Aufgaben klarer zu sehen.",
    lessons: [
      Lektion(
        title: "Zusammenhänge sehen",
        kern:
            "In der Natur hängt alles mit allem zusammen, und erst der Zusammenhang erklärt das Einzelne.",
        erklaerung:
            "Humboldt betrachtete Pflanzen, Klima, Gestein und Menschen nicht getrennt. Er fragte, wie sie aufeinander wirken. Warum wächst eine Pflanze hier und nicht dort? Weil Höhe, Temperatur und Boden zusammenspielen. Diese Sicht war damals neu und ist heute Grundlage der Ökologie. Auch im Alltag erklärt sich vieles erst, wenn man die Verbindungen sieht.",
        schritte: [
          "Nimm ein Problem und schreib es in die Mitte eines Blattes.",
          "Zeichne alles drumherum, was darauf einwirkt.",
          "Verbinde die Dinge mit Pfeilen.",
          "Such die Verbindung, die am meisten bewirkt.",
        ],
        beispiel:
            "Jemand schläft schlecht und sucht nur nach einer besseren Matratze. Beim Aufzeichnen merkt er, dass späte Bildschirmzeit, Kaffee am Nachmittag und Stress zusammenwirken. Er ändert den Abend, nicht die Matratze.",
        uebung:
            "Zeichne heute für ein Problem ein kleines Netz der Einflüsse auf ein Blatt.",
      ),
      Lektion(
        title: "Genau beobachten",
        kern: "Erkenntnis beginnt mit genauem, geduldigem Hinschauen.",
        erklaerung:
            "Humboldt notierte auf seiner Amerikareise von 1799 bis 1804 unzählige Beobachtungen. Er beschrieb Pflanzen, Tiere, Gesteine und Himmelserscheinungen sehr genau. Viele seiner Einsichten entstanden, weil er Dinge bemerkte, an denen andere vorbeigingen. Beobachten ist eine Übung, die man lernen kann. Wer genau hinschaut, sieht Muster, bevor andere sie bemerken.",
        schritte: [
          "Wähle etwas Alltägliches zum Beobachten.",
          "Schau fünf Minuten nur hin, ohne zu urteilen.",
          "Schreib auf, was du siehst, so genau wie möglich.",
          "Wiederhole es an einem anderen Tag und vergleiche.",
        ],
        beispiel:
            "Eine Ladenbesitzerin beobachtet eine Woche lang, wann Kunden hereinkommen und wohin sie zuerst gehen. Sie stellt fest, dass die meisten nach rechts abbiegen. Dort platziert sie jetzt die wichtigsten Waren.",
        uebung:
            "Beobachte heute fünf Minuten lang einen Ort oder Ablauf und schreib zehn Einzelheiten auf.",
      ),
      Lektion(
        title: "Messen statt schätzen",
        kern:
            "Wo man messen kann, soll man messen, damit Eindruck und Wirklichkeit sich nicht verwechseln.",
        erklaerung:
            "Humboldt reiste mit zahlreichen Instrumenten: Thermometer, Barometer, Sextant und vielen mehr. Er maß Höhen, Temperaturen und den Luftdruck, wo immer er konnte. Eindrücke täuschen, Zahlen machen Vergleiche möglich. Gleichzeitig wusste er, dass Messungen sorgfältig sein müssen. Auch im Alltag hilft es, Gefühle durch Zahlen zu ergänzen.",
        schritte: [
          "Wähle eine Sache, die du nur gefühlt kennst.",
          "Überlege, wie man sie einfach messen kann.",
          "Miss eine Woche lang, immer gleich.",
          "Vergleiche das Ergebnis mit deinem Gefühl.",
        ],
        beispiel:
            "Ein Mann glaubt, er sei kaum am Handy. Er schaltet die Bildschirmzeit-Anzeige ein. Nach einer Woche ist er überrascht und ändert seine Gewohnheiten.",
        uebung:
            "Such dir eine Gewohnheit aus und miss sie ab heute eine Woche lang.",
        schutz:
            "Wer dir nur Eindrücke und Gefühle verkauft, ohne Zahlen, will oft nicht geprüft werden. Frag nach Messungen und wie sie entstanden sind.",
      ),
      Lektion(
        title: "Vergleichen",
        kern:
            "Erst der Vergleich vieler Orte zeigt das Gesetz hinter den einzelnen Beobachtungen.",
        erklaerung:
            "Humboldt sammelte Messwerte aus vielen Regionen und legte sie nebeneinander. So entwickelte er die Isothermen, Linien gleicher Durchschnittstemperatur auf der Karte. Sie zeigten, dass Klima nicht nur von der Breite abhängt. Auch verglich er die Pflanzenzonen der Anden mit denen der Alpen. Der Vergleich macht sichtbar, was ein einzelner Fall verbirgt.",
        schritte: [
          "Sammle mehrere Fälle derselben Art.",
          "Leg sie in einer Tabelle nebeneinander.",
          "Such nach dem, was gleich ist, und nach dem, was sich unterscheidet.",
          "Frag, was die Unterschiede erklärt.",
        ],
        beispiel:
            "Eine Läuferin vergleicht ihre zehn letzten Läufe in einer Tabelle. Sie sieht, dass sie an Tagen mit Frühstück deutlich besser läuft. Ein einzelner Lauf hätte das nie gezeigt.",
        uebung:
            "Leg heute drei ähnliche Erlebnisse in einer kleinen Tabelle nebeneinander und such den Unterschied.",
      ),
      Lektion(
        title: "Das Ganze",
        kern:
            "Der Kosmos ist eine geordnete Einheit, und Wissen soll diese Ordnung sichtbar machen.",
        erklaerung:
            "Humboldt wählte das griechische Wort Kosmos, weil es Ordnung und Schmuck zugleich bedeutet. Er wollte zeigen, dass die vielen Einzelwissenschaften zusammengehören. Messungen und Gefühl für Schönheit schlossen sich für ihn nicht aus. Wer nur Einzelteile kennt, versteht das Ganze nicht. Wer nur das Ganze schwärmerisch betrachtet, versteht es auch nicht. Beides gehört zusammen.",
        schritte: [
          "Tritt bei einer Aufgabe einen Schritt zurück.",
          "Beschreibe in zwei Sätzen das große Bild.",
          "Prüfe, ob die Einzelteile zu diesem Bild passen.",
          "Gönn dir auch einen Moment Staunen über das Ganze.",
        ],
        beispiel:
            "Ein Student lernt für eine Prüfung nur einzelne Formeln. Als er eine Übersicht zeichnet, wie sie zusammenhängen, versteht er plötzlich den Stoff. Die Formeln merkt er sich jetzt leichter.",
        uebung:
            "Schreib für ein Thema, mit dem du dich beschäftigst, eine Seite Übersicht, wie die Teile zusammenhängen.",
      ),
      Lektion(
        title: "Wissen teilen",
        kern:
            "Wissen wird erst wirksam, wenn es verständlich mit anderen geteilt wird.",
        erklaerung:
            "Humboldt hielt 1827 und 1828 in Berlin öffentliche Vorlesungen, die für alle zugänglich waren, nicht nur für Gelehrte. Aus ihnen ging später der Kosmos hervor. Er schrieb so, dass gebildete Laien ihm folgen konnten. Er stand mit vielen Forschern in Briefwechsel und förderte junge Talente. Wissen, das verständlich geteilt wird, wächst. Wer erklärt, versteht außerdem selbst besser.",
        schritte: [
          "Wähle etwas, das du gut kannst oder weißt.",
          "Erkläre es so, dass ein Laie es versteht.",
          "Frag nach, ob es angekommen ist.",
          "Verbessere deine Erklärung danach.",
        ],
        beispiel:
            "Ein erfahrener Monteur schreibt seine Handgriffe für neue Kollegen auf. Dabei merkt er, dass er manches nie bewusst durchdacht hatte. Die Anleitung hilft den Neuen und ihm selbst.",
        uebung:
            "Erkläre heute jemandem in fünf Minuten etwas, das du gut kannst.",
      ),
    ],
  ),
  Lehre(
    id: "geldwissen",
    world: "materie",
    title: "Geldwissen der Reichen",
    author: "Weltenbibliothek",
    intro:
        "Wohlhabende Familien geben oft ein Grundwissen über Geld weiter, das in der Schule kaum vorkommt. Es geht nicht um Tricks, sondern um einfache Regeln: wie Geld wächst, wohin es fließt und wie man sich schützt. Diese Lehre erklärt zehn solche Grundsätze in Alltagssprache. Sie ist allgemeines Wissen und keine Anlage-, Steuer- oder Rechtsberatung. Für persönliche Entscheidungen frag eine unabhängige Fachperson.",
    lessons: [
      Lektion(
        title: "Der Zinseszins",
        kern:
            "Wenn Erträge selbst wieder Erträge bringen, wächst Geld über lange Zeit immer schneller.",
        erklaerung:
            "Beim Zinseszins werden Zinsen nicht ausgegeben, sondern dem Betrag zugeschlagen. Im nächsten Jahr gibt es Zinsen auf den größeren Betrag. Bei 1000 Euro und 5 Prozent im Jahr sind es nach zehn Jahren rund 1629 Euro. Der wichtigste Faktor ist die Zeit. Wer früh beginnt, auch mit kleinen Beträgen, hat einen großen Vorteil. Leider wirkt der Zinseszins genauso bei Schulden, nur gegen dich.",
        schritte: [
          "Verstehe die Faustregel: 72 geteilt durch den Zinssatz ergibt ungefähr die Jahre, bis sich ein Betrag verdoppelt.",
          "Rechne einmal mit einem Online-Zinsrechner verschiedene Laufzeiten durch.",
          "Beginne früh, auch mit kleinen Beträgen.",
          "Achte darauf, dass Kosten und Gebühren den Effekt nicht auffressen.",
        ],
        beispiel:
            "Zwei Freundinnen legen regelmäßig Geld zurück. Die eine beginnt mit 25, die andere mit 35. Bei gleichem Betrag und gleicher Verzinsung hat die frühe Sparerin am Ende deutlich mehr, weil ihr Geld zehn Jahre länger wachsen konnte.",
        uebung:
            "Rechne mit der 72er-Regel aus, wie lange es dauert, bis sich ein Betrag bei 2, 4 und 6 Prozent verdoppelt.",
        schutz:
            "Wer dir sehr hohe, sichere Zinsen verspricht, lügt fast immer. Hohe Erträge und hohe Sicherheit gibt es nicht zusammen. Bei Ratenkrediten und Dispo wirkt der Zinseszins gegen dich.",
      ),
      Lektion(
        title: "Vermögen statt Einkommen",
        kern:
            "Reich macht nicht, was man verdient, sondern was man davon behält und für sich arbeiten lässt.",
        erklaerung:
            "Viele Menschen mit hohem Einkommen sind nicht wohlhabend, weil sie alles ausgeben. Andere mit mittlerem Einkommen bauen über Jahre Vermögen auf. Einkommen ist ein Fluss, Vermögen ist ein Bestand. Vermögen gibt Freiheit und Sicherheit, Einkommen allein nicht. Der Schlüssel ist der Abstand zwischen Einnahmen und Ausgaben. Je größer und je länger dieser Abstand, desto mehr Vermögen entsteht.",
        schritte: [
          "Unterscheide in Gedanken Einkommen und Vermögen.",
          "Rechne aus, was am Monatsende wirklich übrig bleibt.",
          "Lege einen festen Teil gleich zu Monatsbeginn zur Seite.",
          "Erhöhe diesen Teil, wenn dein Einkommen steigt.",
        ],
        beispiel:
            "Ein Paar bekommt eine Gehaltserhöhung. Statt sofort ein größeres Auto zu kaufen, legt es die Hälfte der Erhöhung zur Seite. Nach einigen Jahren hat es ein Polster, das ihm echte Wahlfreiheit gibt.",
        uebung:
            "Schreib auf, wie viel Vermögen du hast, also was dir gehört minus was du schuldest.",
        schutz:
            "Werbung zeigt Reichtum als Konsum: Autos, Uhren, Reisen. Wer viel zeigt, hat oft wenig behalten. Lass dich nicht von Schein unter Druck setzen.",
      ),
      Lektion(
        title: "Ausgaben verstehen",
        kern:
            "Nur wer weiß, wohin sein Geld fließt, kann entscheiden, wohin es fließen soll.",
        erklaerung:
            "Viele schätzen ihre Ausgaben grob und liegen daneben. Kleine regelmäßige Beträge wie Abos summieren sich unbemerkt. Wer einen Monat lang alles aufschreibt, sieht klarer. Es geht nicht ums Verzichten auf alles. Es geht darum, bewusst auszugeben für das, was einem wirklich wichtig ist. Feste Kosten wiegen schwerer als einmalige, weil sie jeden Monat wiederkommen.",
        schritte: [
          "Schreib einen Monat lang alle Ausgaben auf oder nutze die Kontoauszüge.",
          "Teile sie in feste Kosten, Bedarf und Wünsche.",
          "Kündige Abos, die du nicht wirklich nutzt.",
          "Überprüfe einmal im Jahr Verträge wie Strom, Handy und Versicherungen.",
        ],
        beispiel:
            "Eine junge Frau geht ihre Kontoauszüge durch und findet vier Abos, die sie kaum nutzt. Sie kündigt drei davon. Das Geld fließt jetzt jeden Monat in ihren Notgroschen.",
        uebung:
            "Geh heute die Abbuchungen des letzten Monats durch und markiere alles, was regelmäßig wiederkommt.",
        schutz:
            "Kostenlose Probemonate verlängern sich oft automatisch in bezahlte Abos. Trag dir die Kündigungsfrist sofort in den Kalender ein.",
      ),
      Lektion(
        title: "Der Notgroschen",
        kern:
            "Eine Rücklage für Unvorhergesehenes schützt davor, in Notlagen teure Schulden machen zu müssen.",
        erklaerung:
            "Waschmaschine kaputt, Auto in der Werkstatt, Job verloren: solche Dinge passieren. Wer dann kein Geld hat, greift zum Dispo oder Ratenkredit, und das ist teuer. Ein Notgroschen ist Geld, das schnell verfügbar und sicher ist, zum Beispiel auf einem Tagesgeldkonto. Oft genannt werden drei bis sechs Monatsausgaben als Ziel. Der Notgroschen bringt kaum Rendite, aber viel Ruhe. Er ist das Fundament, bevor man an anderes denkt.",
        schritte: [
          "Rechne aus, was du in einem Monat zum Leben brauchst.",
          "Setz dir ein Ziel von mehreren Monatsausgaben.",
          "Spare automatisch per Dauerauftrag auf ein eigenes Konto.",
          "Nutze das Geld nur für echte Notfälle und fülle es danach wieder auf.",
        ],
        beispiel:
            "Ein Handwerker fällt nach einem Unfall zwei Monate aus. Dank seines Notgroschens kann er Miete und Rechnungen zahlen, ohne Schulden zu machen. Er kann sich in Ruhe erholen.",
        uebung:
            "Rechne heute aus, wie hoch deine Monatsausgaben sind und wie viele Monate dein Erspartes reichen würde.",
      ),
      Lektion(
        title: "Gute und schlechte Schulden",
        kern:
            "Schulden für etwas, das bleibenden Wert schafft, sind anders zu beurteilen als Schulden für Konsum.",
        erklaerung:
            "Nicht alle Schulden sind gleich. Ein Kredit für eine Ausbildung oder ein Werkzeug, mit dem man Geld verdient, kann sinnvoll sein. Ein Kredit für Urlaub, Kleidung oder ein neues Handy kostet nur Zinsen, ohne dass etwas zurückkommt. Besonders teuer sind Dispo, Kreditkarten-Teilzahlung und Kauf auf Raten. Auch sinnvolle Schulden bleiben ein Risiko, wenn das Einkommen wegfällt. Die Regel lautet: Leihe nur für Dinge, die länger halten als der Kredit und dir nützen.",
        schritte: [
          "Liste alle deine Schulden mit Zinssatz auf.",
          "Zahl zuerst die teuerste Schuld ab.",
          "Kaufe Konsumgüter möglichst nur mit gespartem Geld.",
          "Lies vor jedem Kredit den effektiven Jahreszins und die Gesamtkosten.",
        ],
        beispiel:
            "Ein Mann kauft einen Fernseher auf Raten und zahlt am Ende deutlich mehr als den Ladenpreis. Beim nächsten Mal spart er drei Monate und kauft bar. Er spart die Zinsen und den Ärger.",
        uebung:
            "Schreib heute alle deine Schulden mit Zinssatz in eine Liste, sortiert vom teuersten zum günstigsten.",
        schutz:
            "Angebote wie „heute kaufen, später zahlen“ oder „null Prozent“ haben oft versteckte Bedingungen. Lies das Kleingedruckte und rechne die Gesamtkosten aus.",
      ),
      Lektion(
        title: "Inflation",
        kern:
            "Wenn die Preise steigen, verliert Geld, das einfach liegt, mit der Zeit an Kaufkraft.",
        erklaerung:
            "Inflation heißt, dass man für denselben Betrag später weniger kaufen kann. Die Europäische Zentralbank strebt mittelfristig eine Inflation von zwei Prozent an. Selbst dann verliert Bargeld über Jahrzehnte spürbar an Wert. In manchen Jahren war die Inflation deutlich höher. Wer Geld langfristig zurücklegt, sollte daher wissen, dass reines Liegenlassen nicht neutral ist. Gleichzeitig ist Sicherheit für den Notgroschen wichtiger als Rendite.",
        schritte: [
          "Verstehe den Unterschied zwischen dem Betrag auf dem Konto und seiner Kaufkraft.",
          "Vergleiche den Zins deines Kontos mit der aktuellen Inflationsrate.",
          "Trenne kurzfristiges Geld, das sicher sein muss, von langfristigem.",
          "Informiere dich für langfristiges Geld bei einer unabhängigen Stelle, etwa der Verbraucherzentrale.",
        ],
        beispiel:
            "Eine Großmutter hat ihr Leben lang Bargeld im Schrank gespart. Als sie es zählt, merkt sie, dass sie dafür viel weniger kaufen kann als früher. Der Betrag ist gleich, die Kaufkraft nicht.",
        uebung:
            "Such heute die aktuelle Inflationsrate heraus und vergleiche sie mit dem Zins auf deinem Sparkonto.",
      ),
      Lektion(
        title: "Risiko streuen",
        kern:
            "Wer nicht alles auf eine Karte setzt, wird von einem einzelnen Verlust nicht umgeworfen.",
        erklaerung:
            "Jede Geldanlage kann an Wert verlieren. Hängt alles an einer Sache, ist das Risiko groß. Verteilt man Geld auf viele verschiedene Dinge, gleichen sich Verluste und Gewinne eher aus. Das nennt man Streuung. Sie macht Verluste nicht unmöglich, aber weniger zerstörerisch. Dieses Prinzip gilt auch für Einkommen, Kunden und Fähigkeiten. Welche Anlagen zu dir passen, hängt von deiner Lage ab und gehört in eine unabhängige Beratung.",
        schritte: [
          "Prüfe, ob ein großer Teil deines Geldes an einer einzigen Sache hängt.",
          "Frag dich, was passiert, wenn genau diese Sache ausfällt.",
          "Lege nur Geld langfristig an, das du in den nächsten Jahren nicht brauchst.",
          "Lass dich vor Entscheidungen unabhängig beraten, nicht von jemandem, der am Verkauf verdient.",
        ],
        beispiel:
            "Ein Mitarbeiter hat fast sein ganzes Erspartes in Aktien seines eigenen Arbeitgebers. Als die Firma in Not gerät, drohen ihm gleichzeitig Jobverlust und Vermögensverlust. Mit Streuung wäre nur ein Teil betroffen gewesen.",
        uebung:
            "Schreib heute auf, wovon dein Einkommen und dein Erspartes abhängen, und markiere jede Stelle, an der alles an einer Sache hängt.",
        schutz:
            "Wer drängt, schnell und alles in eine einzige „sichere Chance“ zu stecken, ist ein Warnsignal. Besonders bei Versprechen über soziale Netzwerke, Kryptowährungen oder Bekannte: erst prüfen, dann nichts überstürzen.",
      ),
      Lektion(
        title: "Steuern grundsätzlich verstehen",
        kern:
            "Wer die Grundregeln der Steuern kennt, verschenkt kein Geld, das ihm zusteht.",
        erklaerung:
            "Steuern sind für die meisten der größte Ausgabenposten, oft ohne dass sie es merken. In Deutschland können viele Arbeitnehmer über eine Steuererklärung Geld zurückbekommen, etwa für Fahrten zur Arbeit oder Arbeitsmittel. Wohlhabende achten seit jeher darauf, legale Möglichkeiten zu nutzen. Dazu muss man kein Fachmann sein, aber Belege sammeln und Fristen kennen. Bei komplizierten Fällen helfen Steuerberater oder Lohnsteuerhilfevereine.",
        schritte: [
          "Sammle das ganze Jahr Belege in einem Ordner.",
          "Mach eine Steuererklärung, auch wenn du nicht musst, und schau, ob es sich lohnt.",
          "Informiere dich über typische absetzbare Posten für deine Lage.",
          "Hol dir bei Unsicherheit Hilfe von einer Fachstelle.",
        ],
        beispiel:
            "Ein Pendler hat nie eine Steuererklärung gemacht. Ein Kollege überredet ihn, es einmal mit einem Lohnsteuerhilfeverein zu versuchen. Er bekommt eine Erstattung, mit der er nicht gerechnet hatte.",
        uebung:
            "Lege heute einen Ordner oder eine Mappe für Steuerbelege dieses Jahres an.",
        schutz:
            "Angebote, Steuern mit geheimen Tricks fast ganz zu vermeiden, sind oft illegal oder Betrug. Halte dich an anerkannte Fachleute.",
      ),
      Lektion(
        title: "Fähigkeiten als Kapital",
        kern:
            "Das wertvollste Kapital der meisten Menschen ist ihre Fähigkeit, Geld zu verdienen.",
        erklaerung:
            "Gerade am Anfang des Berufslebens ist das eigene Können mehr wert als jedes Sparkonto. Wer in seine Fähigkeiten investiert, kann sein Einkommen über Jahrzehnte steigern. Das gilt für Ausbildung, Weiterbildung, Sprachen, Fachwissen und Verlässlichkeit. Wohlhabende Familien legen deshalb großen Wert auf Bildung. Auch Gesundheit gehört zu diesem Kapital, denn ohne sie kann man nicht arbeiten.",
        schritte: [
          "Schreib auf, welche Fähigkeiten in deinem Bereich gesucht und gut bezahlt sind.",
          "Wähle eine davon, die du ausbauen willst.",
          "Plane jede Woche eine feste Lernzeit ein.",
          "Pflege deine Gesundheit als Grundlage deiner Arbeitskraft.",
        ],
        beispiel:
            "Eine Bürokauffrau lernt abends ein Jahr lang Tabellenkalkulation richtig gut. Bald übernimmt sie Auswertungen für die ganze Abteilung. Das führt zu einer neuen Stelle mit besserem Gehalt.",
        uebung:
            "Schreib heute eine Fähigkeit auf, die dein Einkommen erhöhen könnte, und einen ersten kleinen Lernschritt.",
        schutz:
            "Teure Kurse, die schnellen Reichtum oder ein Einkommen ohne Arbeit versprechen, sind meist nur für den Verkäufer lukrativ. Prüfe Bewertungen und Anbieter, bevor du zahlst.",
      ),
      Lektion(
        title: "Verträge lesen",
        kern:
            "Was du unterschreibst, gilt, auch wenn du es nicht gelesen hast.",
        erklaerung:
            "Viele Geldprobleme beginnen mit einer Unterschrift unter einen Vertrag, den man nicht verstanden hat. Laufzeiten, Kündigungsfristen, Gebühren und Bürgschaften stehen oft im Kleingedruckten. Wohlhabende lassen sich Zeit und lesen genau, oder sie lassen prüfen. Wer unter Zeitdruck unterschreiben soll, hat allen Grund, misstrauisch zu sein. Ein guter Vertrag hält es aus, wenn man eine Nacht darüber schläft.",
        schritte: [
          "Lies jeden Vertrag vollständig, bevor du unterschreibst.",
          "Markiere Laufzeit, Kündigungsfrist, Kosten und Pflichten.",
          "Frag nach, wenn etwas unklar ist, und lass dir Antworten schriftlich geben.",
          "Unterschreibe nie unter Druck und nie eine Bürgschaft ohne gründliche Prüfung.",
        ],
        beispiel:
            "An der Haustür soll eine Frau einen günstigen Stromvertrag unterschreiben. Sie bittet um die Unterlagen und liest sie in Ruhe. Darin steht eine lange Laufzeit mit steigendem Preis, und sie lehnt ab.",
        uebung:
            "Nimm heute einen bestehenden Vertrag, etwa Handy oder Versicherung, und schreib Laufzeit und Kündigungsfrist heraus.",
        schutz:
            "Druck ist ein Warnzeichen: „nur heute“, „sofort unterschreiben“, „der Platz ist gleich weg“. Seriöse Angebote lassen dir Zeit. Bei Verträgen an der Haustür oder am Telefon gibt es oft ein Widerrufsrecht, informiere dich darüber.",
      ),
    ],
  ),
  Lehre(
    id: "gedaechtnis",
    world: "materie",
    title: "Gedächtnis der Gelehrten",
    author: "Weltenbibliothek",
    intro:
        "Bevor es Bücher in jedem Haus gab, mussten Redner, Gelehrte und Mönche viel im Kopf behalten. Sie entwickelten Techniken, die bis heute funktionieren und von Gedächtnissportlern genutzt werden. Dazu kommen Erkenntnisse der modernen Lernforschung über Wiederholung und Schlaf. Diese Lehre zeigt acht Werkzeuge, mit denen du dir mehr und länger merkst. Sie brauchen etwas Übung, dann werden sie leicht.",
    lessons: [
      Lektion(
        title: "Die Loci-Methode",
        kern:
            "Was du an Orten eines vertrauten Weges ablegst, findest du im Kopf wieder.",
        erklaerung:
            "Die Methode der Orte geht auf die Antike zurück. Der Legende nach erinnerte sich der Dichter Simonides an die Gäste eines eingestürzten Festsaals, weil er wusste, wo jeder gesessen hatte. Man stellt sich einen bekannten Weg vor, etwa durch die eigene Wohnung. An festen Punkten legt man in Gedanken Bilder der Dinge ab, die man sich merken will. Später geht man den Weg im Kopf ab und sammelt sie ein. Das räumliche Gedächtnis ist sehr stark, und diese Methode nutzt es.",
        schritte: [
          "Wähle einen Weg, den du gut kennst, zum Beispiel durch deine Wohnung.",
          "Lege zehn feste Punkte in einer Reihenfolge fest.",
          "Verwandle jeden Begriff in ein Bild und leg es an einen Punkt.",
          "Geh den Weg im Kopf ab und ruf die Bilder ab.",
        ],
        beispiel:
            "Für den Einkauf legt jemand Milch an die Haustür, Eier auf die Garderobe und Brot in die Badewanne, jeweils als übertriebenes Bild. Im Laden geht er den Weg durch und hat alles.",
        uebung:
            "Leg heute zehn Punkte in deiner Wohnung fest und merke dir damit eine Liste von zehn Dingen.",
      ),
      Lektion(
        title: "Bildhaftigkeit",
        kern:
            "Das Gedächtnis behält Bilder, die lebendig, seltsam und bewegt sind, viel besser als nüchterne Worte.",
        erklaerung:
            "Abstrakte Begriffe rutschen schnell durch. Bilder mit Farbe, Bewegung, Größe oder Humor bleiben hängen. Je ungewöhnlicher das Bild, desto besser. Schon die antiken Lehrbücher der Redekunst rieten zu auffälligen Bildern. Man kann auch Gefühle, Gerüche und Geräusche dazudenken. Wichtig ist, dass du das Bild wirklich vor dir siehst.",
        schritte: [
          "Verwandle einen Begriff in ein konkretes Bild.",
          "Mach es größer, bunter oder lustiger als in echt.",
          "Lass es sich bewegen oder etwas tun.",
          "Schau es dir einen Moment bewusst an.",
        ],
        beispiel:
            "Um sich den Namen der Stadt Bonn zu merken, stellt sich jemand eine riesige Bohne vor, die auf einem Fluss treibt. Das Bild ist albern, aber es bleibt.",
        uebung:
            "Verwandle heute fünf Begriffe, die du dir merken musst, in übertriebene Bilder.",
      ),
      Lektion(
        title: "Verknüpfen",
        kern:
            "Neues bleibt am besten haften, wenn es an etwas angehängt wird, das du schon kennst.",
        erklaerung:
            "Das Gedächtnis ist ein Netz. Ein neuer Inhalt ohne Verbindung hängt lose und fällt leicht heraus. Verknüpfst du ihn mit Bekanntem, hat er Halt. Das geht über Ähnlichkeiten, Gegensätze oder eine kleine Geschichte. Bei Listen kann man jeden Begriff mit dem nächsten in einer Szene verbinden. So entsteht eine Kette, die man von vorne nach hinten abrufen kann.",
        schritte: [
          "Frag bei etwas Neuem: Woran erinnert mich das?",
          "Verbinde es mit einem Bild oder Erlebnis, das du kennst.",
          "Verknüpfe mehrere Dinge in einer kleinen Geschichte.",
          "Erzähl dir die Geschichte einmal durch.",
        ],
        beispiel:
            "Eine Schülerin lernt, dass Kupfer das chemische Zeichen Cu hat. Sie denkt an eine Kuh, die aus einem Kupferkessel trinkt. Seitdem verwechselt sie es nicht mehr.",
        uebung:
            "Verknüpfe heute drei neue Informationen mit etwas, das du schon gut kennst.",
      ),
      Lektion(
        title: "Das Major-System",
        kern:
            "Zahlen werden merkbar, wenn man sie in Laute und dann in Wörter verwandelt.",
        erklaerung:
            "Zahlen sind abstrakt und schwer zu merken. Das Major-System ordnet jeder Ziffer Mitlaute zu. Eine verbreitete deutsche Zuordnung lautet: 0 ist s oder z, 1 ist t oder d, 2 ist n, 3 ist m, 4 ist r, 5 ist l, 6 ist sch, ch oder j, 7 ist k oder g, 8 ist f, v oder w, 9 ist p oder b. Selbstlaute sind frei und werden ergänzt. So wird aus 32 zum Beispiel „Mona“ oder „Mohn“. Aus Wörtern macht man Bilder und legt sie mit der Loci-Methode ab.",
        schritte: [
          "Lerne die zehn Zuordnungen auswendig.",
          "Übe mit kurzen Zahlen und bilde passende Wörter.",
          "Verwandle die Wörter in Bilder.",
          "Merke dir längere Zahlen als Folge von Bildern.",
        ],
        beispiel:
            "Eine PIN 1945 wird zu t-b für 19 und r-l für 45, also „Taube“ und „Rolle“. Eine Taube, die auf einer Klopapierrolle sitzt, merkt man sich leicht.",
        uebung:
            "Lerne heute die zehn Zuordnungen und verwandle dein Geburtsjahr in ein oder zwei Wörter.",
      ),
      Lektion(
        title: "Namen merken",
        kern:
            "Namen vergisst man, weil man sie nicht bewusst aufnimmt, nicht weil das Gedächtnis schlecht ist.",
        erklaerung:
            "Oft hört man einen Namen nur nebenbei, während man an den eigenen Auftritt denkt. Dann wird er gar nicht gespeichert. Wer Namen behalten will, muss bewusst hinhören. Hilfreich ist, den Namen gleich zu wiederholen und ihn mit einem Bild zu verbinden. Ein auffälliges Merkmal der Person kann man mit dem Bild verknüpfen. Am Ende des Gesprächs sagt man den Namen noch einmal.",
        schritte: [
          "Hör beim Vorstellen bewusst auf den Namen.",
          "Wiederhole ihn gleich: Freut mich, Frau Berger.",
          "Mach aus dem Namen ein Bild und verbinde es mit einem Merkmal der Person.",
          "Sag den Namen beim Abschied noch einmal.",
        ],
        beispiel:
            "Ein Mann stellt sich als Herr Fischer vor und hat auffällig lockiges Haar. Man stellt sich kleine Fische vor, die in seinen Locken schwimmen. Beim Abschied fällt der Name sofort ein.",
        uebung:
            "Wende die vier Schritte heute bei mindestens einem neuen Namen an, auch bei einer Person im Fernsehen.",
      ),
      Lektion(
        title: "Wiederholen mit Abständen",
        kern:
            "Wer in wachsenden Abständen wiederholt, behält mit weniger Aufwand viel länger.",
        erklaerung:
            "Hermann Ebbinghaus zeigte im 19. Jahrhundert, dass wir Gelerntes nach einer Kurve vergessen, am Anfang schnell, dann langsamer. Jede Wiederholung flacht diese Kurve ab. Am wirksamsten ist es, kurz bevor man etwas vergessen würde, zu wiederholen. Deshalb werden die Abstände immer größer, zum Beispiel nach einem Tag, drei Tagen, einer Woche und einem Monat. Karteikarten oder Lernprogramme helfen dabei. Pauken in einer Nacht hält dagegen nur kurz.",
        schritte: [
          "Lerne etwas Neues heute.",
          "Wiederhole es morgen kurz.",
          "Wiederhole es nach einigen Tagen und dann nach einer Woche.",
          "Vergrößere die Abstände, solange du es noch sicher weißt.",
        ],
        beispiel:
            "Ein Mann lernt Vokabeln für eine Reise. Statt am Vorabend zu pauken, wiederholt er jeden Tag ein paar Karten nach diesem Plan. Im Urlaub sind die Wörter noch da.",
        uebung:
            "Schreib dir heute fünf Dinge auf Karten, die du lernen willst, und trag dir die Wiederholungstermine in den Kalender ein.",
      ),
      Lektion(
        title: "Lernen durch Erklären",
        kern:
            "Was du einem anderen einfach erklären kannst, hast du wirklich verstanden.",
        erklaerung:
            "Beim Lesen glaubt man oft, etwas verstanden zu haben. Erst beim Erklären zeigt sich, wo Lücken sind. Der Physiker Richard Feynman ist für diesen Ansatz bekannt geworden. Man erklärt ein Thema so, als spräche man mit einem Kind oder Laien. Wo man stockt oder Fachwörter braucht, liegt eine Lücke. Dann geht man zurück zur Quelle und erklärt erneut.",
        schritte: [
          "Wähle ein Thema, das du lernen willst.",
          "Erkläre es laut oder schriftlich in einfachen Worten.",
          "Markiere, wo du stockst oder ausweichst.",
          "Lies nach und erkläre es noch einmal, einfacher.",
        ],
        beispiel:
            "Eine Auszubildende soll einen Arbeitsablauf können. Sie erklärt ihn abends ihrem kleinen Bruder. Bei einem Schritt merkt sie, dass sie den Grund nicht kennt, und fragt am nächsten Tag nach.",
        uebung:
            "Erkläre heute jemandem oder deinem Handy-Rekorder ein Thema in drei Minuten, ohne Fachwörter.",
      ),
      Lektion(
        title: "Schlaf",
        kern: "Im Schlaf festigt das Gehirn, was du am Tag gelernt hast.",
        erklaerung:
            "Die Schlafforschung zeigt, dass das Gehirn während des Schlafs Erlebtes und Gelerntes ordnet und festigt. Wer nach dem Lernen gut schläft, behält mehr. Wer sich die Nacht um die Ohren schlägt, lernt schlechter, auch wenn er länger gebüffelt hat. Regelmäßige Schlafzeiten helfen. Auch ein kurzes Wiederholen vor dem Schlafengehen kann nützlich sein. Schlaf ist keine verlorene Zeit, sondern Teil des Lernens.",
        schritte: [
          "Geh zu möglichst festen Zeiten schlafen.",
          "Wiederhole vor dem Schlafen kurz das Wichtigste des Tages.",
          "Leg Bildschirme eine Weile vor dem Schlafen weg.",
          "Verzichte vor Prüfungen auf Nachtschichten zum Lernen.",
        ],
        beispiel:
            "Ein Student lernt vor der Prüfung nicht bis drei Uhr nachts, sondern hört um zehn auf und schläft. Am Morgen fällt ihm der Stoff leichter ein als bei früheren Prüfungen.",
        uebung:
            "Wiederhole heute vor dem Einschlafen in Gedanken drei Dinge, die du dir merken willst.",
      ),
    ],
  ),
  Lehre(
    id: "denkfehler",
    world: "materie",
    title: "Denkfehler erkennen",
    author: "Weltenbibliothek",
    intro:
        "Unser Denken nimmt Abkürzungen, die meist nützlich sind, aber manchmal in die Irre führen. Die Psychologie hat viele dieser typischen Denkfehler untersucht. Werbung, Verkäufer und Manipulatoren nutzen sie gezielt aus. Diese Lehre stellt zehn der wichtigsten vor. Wer sie kennt, entscheidet klarer und lässt sich schwerer täuschen.",
    lessons: [
      Lektion(
        title: "Bestätigungsfehler",
        kern: "Wir suchen und glauben bevorzugt, was unsere Meinung bestätigt.",
        erklaerung:
            "Hat man eine Meinung, fallen einem passende Belege auf, widersprechende übersieht man. Man liest eher Quellen, die einem recht geben. So fühlt man sich immer sicherer, ohne dass die Meinung besser geprüft ist. Das passiert jedem, auch klugen Menschen. Der beste Gegenschritt ist, gezielt nach Gegenbeweisen zu suchen. Soziale Netzwerke verstärken den Effekt, weil sie zeigen, was uns gefällt.",
        schritte: [
          "Schreib deine Meinung zu einer Frage auf.",
          "Such bewusst drei Gründe, die dagegen sprechen.",
          "Lies eine gute Quelle der Gegenseite.",
          "Frag dich: Was müsste passieren, damit ich meine Meinung ändere?",
        ],
        beispiel:
            "Ein Mann hält einen Kollegen für faul. Er bemerkt jede Pause des Kollegen, aber nicht die Überstunden. Erst als er bewusst alles notiert, sieht er ein anderes Bild.",
        uebung:
            "Such heute zu einer festen Meinung von dir das stärkste Gegenargument und schreib es auf.",
        schutz:
            "Wer dir nur sagt, was du hören willst, nutzt den Bestätigungsfehler. Sei besonders kritisch bei Nachrichten, die dich sofort zufrieden nicken lassen.",
      ),
      Lektion(
        title: "Ankereffekt",
        kern:
            "Die erste Zahl, die wir hören, beeinflusst unser Urteil, selbst wenn sie willkürlich ist.",
        erklaerung:
            "Die Forscher Amos Tversky und Daniel Kahneman zeigten in den 1970er Jahren, dass sogar eine zufällige Zahl Schätzungen verschiebt. Der erste Preis in einer Verhandlung wirkt wie ein Anker. Alles Weitere wird daran gemessen. Deshalb nennen Händler gern zuerst einen hohen Preis oder zeigen einen durchgestrichenen Preis. Der Anker wirkt auch, wenn man ihn bemerkt. Man kann ihn aber schwächen, indem man sich vorher eine eigene Zahl überlegt.",
        schritte: [
          "Überlege dir vor einer Verhandlung deinen eigenen Wert.",
          "Schreib ihn auf, bevor du das Angebot hörst.",
          "Vergleiche Angebote mit unabhängigen Preisen, nicht mit dem ersten.",
          "Nenne, wenn sinnvoll, selbst zuerst eine Zahl.",
        ],
        beispiel:
            "Ein Gebrauchtwagen ist mit 12.000 Euro ausgeschrieben, der Händler geht auf 10.500 herunter. Das wirkt wie ein Schnäppchen. Ein Blick in Vergleichsportale zeigt, dass ähnliche Wagen um 9.500 Euro kosten.",
        uebung:
            "Schätze heute vor einem Kauf den Preis selbst, bevor du ihn siehst, und vergleiche.",
        schutz:
            "Durchgestrichene Preise, Mondpreise und „statt“-Angaben sind oft Anker. Vergleiche immer mit unabhängigen Preisen.",
      ),
      Lektion(
        title: "Verlustangst",
        kern:
            "Ein Verlust schmerzt uns stärker, als ein gleich großer Gewinn uns freut.",
        erklaerung:
            "Kahneman und Tversky beschrieben, dass Verluste psychologisch schwerer wiegen als Gewinne. Deshalb meiden Menschen Risiken, um Verluste zu vermeiden, oder halten zu lange an Verlierern fest. Werbung nutzt das mit Sätzen wie „Verpass nicht“ oder „Nur noch heute“. Die Angst, etwas zu verlieren, treibt zu schnellen Entscheidungen. Wer das weiß, kann den Rahmen bewusst umdrehen und neu prüfen.",
        schritte: [
          "Bemerke, wenn du aus Angst vor Verlust entscheidest.",
          "Formuliere die Entscheidung einmal als Gewinn und einmal als Verlust.",
          "Frag dich, ob dein Urteil gleich bleibt.",
          "Schlaf bei wichtigen Entscheidungen eine Nacht darüber.",
        ],
        beispiel:
            "Ein Angebot lautet: „Sie verlieren 200 Euro, wenn Sie nicht wechseln.“ Gleich gemeint wäre: „Sie sparen 200 Euro, wenn Sie wechseln.“ Die erste Fassung drängt stärker, obwohl die Sache dieselbe ist.",
        uebung:
            "Formuliere heute eine anstehende Entscheidung einmal als Gewinn und einmal als Verlust und vergleiche dein Gefühl.",
        schutz:
            "Countdown-Uhren, „Nur noch 2 auf Lager“ und „Angebot endet heute“ nutzen die Verlustangst. Echte gute Angebote kommen wieder.",
      ),
      Lektion(
        title: "Versunkene Kosten",
        kern:
            "Was schon ausgegeben ist, kommt nicht zurück und sollte die nächste Entscheidung nicht bestimmen.",
        erklaerung:
            "Hat man viel Geld, Zeit oder Mühe in etwas gesteckt, fällt es schwer aufzuhören. Man denkt: Sonst war alles umsonst. Doch das Ausgegebene ist weg, egal wie man weitermacht. Entscheidend ist nur, ob sich der nächste Schritt lohnt. Unternehmen und Menschen verlieren viel, weil sie schlechtes Geld gutem hinterherwerfen. Aufhören ist manchmal die klügste Entscheidung.",
        schritte: [
          "Bemerke den Gedanken: Ich habe schon so viel investiert.",
          "Stell dir vor, du würdest heute ganz neu entscheiden.",
          "Frag: Würde ich jetzt mit diesem Wissen anfangen?",
          "Wenn nein, prüfe ernsthaft, aufzuhören.",
        ],
        beispiel:
            "Jemand sitzt im Kino und der Film ist schlecht. Er bleibt, weil er die Karte bezahlt hat. Das Geld ist aber so oder so weg, nur die Zeit könnte er noch retten.",
        uebung:
            "Prüfe heute ein laufendes Vorhaben mit der Frage: Würde ich es heute neu beginnen?",
        schutz:
            "Betrüger fordern oft erst kleine, dann immer größere Zahlungen, damit du nicht aufgibst, um Verlorenes zurückzubekommen. Wenn du nachzahlen sollst, um früheres Geld zu retten, ist das ein starkes Warnzeichen.",
      ),
      Lektion(
        title: "Verfügbarkeitsfehler",
        kern: "Was uns leicht einfällt, halten wir für häufiger, als es ist.",
        erklaerung:
            "Wir schätzen Häufigkeiten danach, wie schnell uns Beispiele einfallen. Dramatische Ereignisse, die oft in den Nachrichten sind, wirken deshalb häufiger als sie sind. Alltägliche Gefahren werden unterschätzt, weil sie wenig berichtet werden. So fürchten viele Menschen seltene Gefahren mehr als häufige. Zahlen und Statistiken helfen, das Bild zurechtzurücken.",
        schritte: [
          "Bemerke, wenn dir ein Beispiel sehr lebhaft vor Augen steht.",
          "Frag: Wie oft passiert das wirklich?",
          "Such eine verlässliche Statistik.",
          "Vergleiche mit alltäglicheren Risiken.",
        ],
        beispiel:
            "Nach Berichten über einen Flugzeugabsturz fährt eine Familie lieber mit dem Auto in den Urlaub. Statistisch ist die Autofahrt aber deutlich riskanter als der Flug.",
        uebung:
            "Nimm eine Angst oder Sorge und such heute eine verlässliche Zahl dazu, wie oft das tatsächlich passiert.",
        schutz:
            "Wer Angst mit Einzelfällen schürt, statt Zahlen zu nennen, will oft etwas verkaufen oder dich lenken. Frag nach der Häufigkeit.",
      ),
      Lektion(
        title: "Rückschaufehler",
        kern: "Hinterher glauben wir, wir hätten es von Anfang an gewusst.",
        erklaerung:
            "Wenn wir das Ergebnis kennen, erscheint der Weg dorthin logisch und vorhersehbar. Wir vergessen, wie unsicher es vorher aussah. Das führt dazu, dass wir uns oder andere zu hart beurteilen. Es verhindert auch echtes Lernen, weil wir glauben, alles verstanden zu haben. Ein Entscheidungstagebuch hilft, sich ehrlich an die damalige Lage zu erinnern.",
        schritte: [
          "Schreib vor wichtigen Entscheidungen auf, was du erwartest.",
          "Vergleiche später mit dem Ergebnis.",
          "Beurteile Entscheidungen nach dem damaligen Wissen, nicht nach dem Ergebnis.",
          "Sei bei Fehlern anderer fair mit dem Satz: Hätte man das damals wirklich wissen können?",
        ],
        beispiel:
            "Nach einem verlorenen Fußballspiel sagen alle, die Aufstellung sei offensichtlich falsch gewesen. Vor dem Spiel hatte niemand etwas dagegen. Das Wissen kam erst mit dem Ergebnis.",
        uebung:
            "Schreib heute eine Vorhersage zu einer Sache auf, deren Ausgang du in einigen Wochen erfährst.",
      ),
      Lektion(
        title: "Gruppendenken",
        kern:
            "In eng verbundenen Gruppen wird Einigkeit oft wichtiger als die richtige Entscheidung.",
        erklaerung:
            "Der Psychologe Irving Janis beschrieb das Gruppendenken anhand politischer Fehlentscheidungen wie der Invasion in der Schweinebucht 1961. In Gruppen mit starkem Zusammenhalt äußert man Zweifel ungern. Man will nicht stören und vertraut darauf, dass die anderen es schon richtig sehen. So entstehen Entscheidungen, die kein Einzelner allein getroffen hätte. Gegenmittel sind offene Kritik, ein bewusster Gegenredner und Meinungen, die vor der Diskussion eingesammelt werden.",
        schritte: [
          "Bitte bei Besprechungen ausdrücklich um Einwände.",
          "Bestimme einen, der bewusst die Gegenposition vertritt.",
          "Sammle Meinungen schriftlich, bevor diskutiert wird.",
          "Lass die ranghöchste Person zuletzt sprechen.",
        ],
        beispiel:
            "In einem Vorstand sind alle für ein neues Projekt. Eine neue Kollegin traut sich, eine Kostenfrage zu stellen. Die Gruppe prüft nach und entdeckt eine große Lücke im Plan.",
        uebung:
            "Frag in deinem nächsten Gespräch zu einer Entscheidung ausdrücklich: Was spricht dagegen?",
        schutz:
            "Wenn in einer Gruppe Zweifel als Verrat gelten, ist Vorsicht geboten. Gesunde Gemeinschaften halten Kritik aus.",
      ),
      Lektion(
        title: "Überlebensfehler",
        kern:
            "Wer nur die Erfolgreichen betrachtet, übersieht die vielen, die mit derselben Methode gescheitert sind.",
        erklaerung:
            "Im Zweiten Weltkrieg untersuchte man zurückgekehrte Bomber auf Einschusslöcher. Der Statistiker Abraham Wald wies darauf hin, dass man die Flugzeuge, die nicht zurückkamen, nicht sehen konnte. Gerade die Stellen ohne Löcher waren die gefährlichen. Dieser Fehler begegnet uns überall. Erfolgsgeschichten werden erzählt, Misserfolge nicht. Wer nur Gewinner befragt, zieht falsche Schlüsse.",
        schritte: [
          "Frag bei jeder Erfolgsgeschichte: Wie viele haben dasselbe versucht?",
          "Such nach den Fällen, die gescheitert sind.",
          "Prüfe, ob der Erfolg an der Methode oder am Glück lag.",
        ],
        beispiel:
            "Ein Bekannter erzählt von jemandem, der das Studium abbrach und reich wurde. Daraus folgt nicht, dass Abbrechen reich macht. Die vielen, bei denen es nicht klappte, erzählen keine Geschichten.",
        uebung:
            "Nimm eine Erfolgsgeschichte, die du kürzlich gehört hast, und überlege, wer in dieser Geschichte unsichtbar ist.",
        schutz:
            "Werbung für Kurse, Wetten oder Anlagen zeigt fast nur Gewinner. Frag nach der Zahl derer, die verloren haben.",
      ),
      Lektion(
        title: "Halo-Effekt",
        kern:
            "Eine auffällige gute Eigenschaft färbt unser Urteil über alle anderen Eigenschaften.",
        erklaerung:
            "Der Psychologe Edward Thorndike beschrieb 1920, dass Vorgesetzte Soldaten, die sie in einer Eigenschaft gut fanden, auch in anderen besser bewerteten. Wer gut aussieht, sympathisch oder berühmt ist, wirkt auch kompetenter. Das stimmt aber nicht zwangsläufig. Werbung mit Prominenten nutzt diesen Effekt. Er wirkt auch umgekehrt: Eine schlechte Eigenschaft lässt alles schlechter erscheinen.",
        schritte: [
          "Bemerke, wenn eine Eigenschaft dein ganzes Urteil prägt.",
          "Bewerte die Eigenschaften einzeln und nacheinander.",
          "Frag: Hat diese Person in diesem Bereich wirklich Fachwissen?",
          "Achte auf Belege statt auf Eindruck.",
        ],
        beispiel:
            "Ein bekannter Sportler wirbt für eine Geldanlage. Er ist ein großartiger Sportler, aber das sagt nichts über die Anlage aus. Viele vertrauen ihm trotzdem.",
        uebung:
            "Such heute eine Werbung mit einer bekannten Person und frag dich, welche Fachkenntnis sie für dieses Produkt hat.",
        schutz:
            "Betrüger missbrauchen oft Bilder bekannter Personen in gefälschter Werbung. Ein berühmtes Gesicht ist kein Beleg.",
      ),
      Lektion(
        title: "Scheinzusammenhang",
        kern:
            "Wenn zwei Dinge gemeinsam auftreten, heißt das noch nicht, dass das eine das andere verursacht.",
        erklaerung:
            "Wir sehen schnell Ursachen, wo nur ein gemeinsames Auftreten ist. Oft steckt eine dritte Ursache hinter beidem. Im Sommer steigen Eisverkauf und Badeunfälle, aber Eis verursacht keine Unfälle. Beides hängt an der Hitze. Manchmal ist es auch reiner Zufall. Um eine Ursache zu belegen, braucht es sorgfältige Vergleiche oder Versuche.",
        schritte: [
          "Bemerke, wenn zwei Dinge zusammen auftreten.",
          "Frag: Könnte eine dritte Sache beides verursachen?",
          "Frag: Könnte die Richtung umgekehrt sein?",
          "Frag: Könnte es Zufall sein?",
        ],
        beispiel:
            "Ein Artikel meldet, dass Menschen, die viel Kaffee trinken, mehr arbeiten. Vielleicht trinken aber Menschen mit langen Arbeitstagen mehr Kaffee. Die Ursache läuft dann umgekehrt.",
        uebung:
            "Such heute in einer Nachricht einen behaupteten Zusammenhang und prüf ihn mit den drei Fragen.",
        schutz:
            "Heilsversprechen arbeiten oft mit Scheinzusammenhängen: „Seit ich das nehme, geht es mir besser.“ Vieles bessert sich auch von selbst. Frag nach sauberen Vergleichsstudien.",
      ),
    ],
  ),
  Lehre(
    id: "entscheiden",
    world: "materie",
    title: "Entscheiden unter Druck",
    author: "Weltenbibliothek",
    intro:
        "Piloten, Feuerwehrleute, Ärzte und Führungskräfte müssen oft schnell entscheiden, mit wenig Zeit und unvollständigem Wissen. Dafür haben sie Werkzeuge entwickelt, die auch im Alltag helfen. Diese Lehre stellt acht davon vor. Sie machen Entscheidungen nicht immer richtig, aber klarer und besser begründet. Und sie helfen, aus Entscheidungen zu lernen.",
    lessons: [
      Lektion(
        title: "Die OODA-Schleife",
        kern:
            "Beobachten, Orientieren, Entscheiden, Handeln, und dann von vorn.",
        erklaerung:
            "Der amerikanische Kampfpilot und Militärstratege John Boyd entwickelte dieses Modell. OODA steht für die englischen Wörter für Beobachten, Orientieren, Entscheiden und Handeln. Wer diese Schleife schneller und klarer durchläuft, ist dem Geschehen voraus. Der wichtigste Schritt ist das Orientieren, also das Einordnen dessen, was man sieht. Nach dem Handeln beginnt man sofort wieder mit dem Beobachten. So bleibt man beweglich, statt an einem alten Plan festzuhalten.",
        schritte: [
          "Beobachte: Was passiert gerade wirklich?",
          "Orientiere dich: Was bedeutet das für mich und mein Ziel?",
          "Entscheide: Welcher Schritt ist jetzt der beste?",
          "Handle und beobachte sofort die Wirkung.",
        ],
        beispiel:
            "Ein Kellner merkt, dass die Küche heute langsam ist. Er ordnet ein: Die Gäste werden ungeduldig. Er entscheidet, Brot vorab zu bringen und die Wartezeit offen zu sagen. Dann beobachtet er die Stimmung und passt weiter an.",
        uebung:
            "Geh heute bei einer kleinen Entscheidung bewusst einmal die vier Schritte durch.",
      ),
      Lektion(
        title: "Das Pre-Mortem",
        kern: "Stell dir vor, dein Plan ist gescheitert, und frag, warum.",
        erklaerung:
            "Der Psychologe Gary Klein hat diese Methode bekannt gemacht. Vor dem Start eines Vorhabens stellt man sich vor, es sei bereits gründlich misslungen. Dann schreibt jeder auf, was die Gründe gewesen sein könnten. Dieser Blickwinkel macht es leichter, Zweifel auszusprechen. Er deckt Risiken auf, die bei normaler Planung übersehen werden. Danach kann man den Plan gezielt verbessern.",
        schritte: [
          "Stell dir vor: Es ist ein Jahr später, und der Plan ist gescheitert.",
          "Schreib in fünf Minuten alle möglichen Gründe auf.",
          "Wähle die wahrscheinlichsten und gefährlichsten aus.",
          "Ändere den Plan, um diese Gründe zu verhindern.",
        ],
        beispiel:
            "Ein Verein plant ein Sommerfest. Beim Pre-Mortem nennt jemand Regen, ein anderer zu wenige Helfer. Der Verein mietet ein Zelt und stellt frühzeitig einen Helferplan auf.",
        uebung:
            "Mach heute für ein Vorhaben ein fünfminütiges Pre-Mortem auf einem Zettel.",
      ),
      Lektion(
        title: "Umkehrbar oder nicht",
        kern:
            "Umkehrbare Entscheidungen darf man schnell treffen, unumkehrbare verdienen Sorgfalt.",
        erklaerung:
            "Nicht jede Entscheidung ist gleich wichtig. Manche lassen sich leicht rückgängig machen, wie ein neues Rezept oder ein anderer Weg zur Arbeit. Andere sind kaum umkehrbar, wie eine Kündigung, ein Hauskauf oder eine Unterschrift unter einen langen Vertrag. Viele verschwenden Zeit mit kleinen Entscheidungen und treffen große zu schnell. Wer zuerst fragt, ob eine Entscheidung umkehrbar ist, setzt seine Sorgfalt richtig ein.",
        schritte: [
          "Frag zuerst: Kann ich das später leicht rückgängig machen?",
          "Wenn ja, entscheide zügig und lerne aus dem Ergebnis.",
          "Wenn nein, nimm dir Zeit, hol Rat ein und schlaf darüber.",
          "Mach unumkehrbare Entscheidungen, wenn möglich, in kleinen Schritten.",
        ],
        beispiel:
            "Eine Frau überlegt wochenlang, welche Farbe ihre neue Handyhülle haben soll, unterschreibt aber einen Mobilfunkvertrag mit zwei Jahren Laufzeit in fünf Minuten. Beim nächsten Mal macht sie es umgekehrt.",
        uebung:
            "Sortiere heute drei anstehende Entscheidungen in umkehrbar und nicht umkehrbar.",
        schutz:
            "Wer dich zu einer unumkehrbaren Entscheidung drängt, will dir die Bedenkzeit nehmen. Gerade dann ist Zeit dein bester Schutz.",
      ),
      Lektion(
        title: "Die 10-10-10-Regel",
        kern:
            "Frag, wie du über eine Entscheidung in zehn Minuten, zehn Monaten und zehn Jahren denken wirst.",
        erklaerung:
            "Die Journalistin Suzy Welch hat diese Regel bekannt gemacht. Viele Entscheidungen werden vom Gefühl des Augenblicks bestimmt. Die drei Zeitpunkte zwingen dazu, auch die mittlere und lange Sicht zu bedenken. Oft verliert ein starkes Gefühl im Moment auf lange Sicht an Gewicht. Manchmal zeigt sich auch, dass etwas Unangenehmes heute langfristig richtig ist. Die Regel hilft vor allem bei emotionalen Entscheidungen.",
        schritte: [
          "Schreib die Entscheidung in einem Satz auf.",
          "Frag: Wie fühle ich mich damit in zehn Minuten?",
          "Frag: Und in zehn Monaten?",
          "Frag: Und in zehn Jahren? Entscheide dann.",
        ],
        beispiel:
            "Ein Mann überlegt, ob er ein schwieriges Gespräch mit seinem Bruder führen soll. In zehn Minuten wäre es unangenehm. In zehn Jahren wäre er froh, es getan zu haben. Er ruft an.",
        uebung:
            "Wende heute die 10-10-10-Regel auf eine Entscheidung an, die dich emotional beschäftigt.",
      ),
      Lektion(
        title: "Checklisten wie Piloten",
        kern:
            "Eine kurze Checkliste verhindert, dass unter Druck einfache, aber wichtige Schritte vergessen werden.",
        erklaerung:
            "1935 stürzte ein neues, sehr komplexes Bomberflugzeug von Boeing bei einem Vorführflug ab, weil eine Sperre der Steuerung nicht gelöst worden war. Daraufhin entwickelten Piloten Checklisten. Sie gehören bis heute zum Fliegen, und auch Krankenhäuser nutzen sie, etwa vor Operationen. Checklisten ersetzen kein Können. Sie fangen die Fehler ab, die auch Könnern unter Stress passieren. Gut sind sie, wenn sie kurz sind und nur die kritischen Punkte enthalten.",
        schritte: [
          "Wähle einen wiederkehrenden Ablauf, bei dem Fehler teuer sind.",
          "Schreib nur die Schritte auf, die leicht vergessen werden und wichtig sind.",
          "Halte die Liste kurz, möglichst unter zehn Punkten.",
          "Nutze sie jedes Mal, auch wenn du dich sicher fühlst.",
        ],
        beispiel:
            "Eine Familie hat vor jedem Urlaub etwas vergessen. Sie schreibt eine Liste: Ausweise, Medikamente, Ladegeräte, Fenster zu, Herd aus. Seitdem fährt sie entspannter los.",
        uebung:
            "Schreib heute eine Checkliste mit höchstens sieben Punkten für einen Ablauf, bei dem dir schon mal etwas schiefgegangen ist.",
      ),
      Lektion(
        title: "Bauchgefühl richtig nutzen",
        kern:
            "Das Bauchgefühl ist verlässlich, wo man viel Erfahrung mit schneller Rückmeldung hat, sonst nicht.",
        erklaerung:
            "Erfahrene Feuerwehrleute oder Krankenpfleger spüren oft, dass etwas nicht stimmt, bevor sie es erklären können. Das ist gespeicherte Erfahrung. Gary Klein hat solche Entscheidungen untersucht. Daniel Kahneman und Gary Klein kamen gemeinsam zu dem Schluss, dass Intuition dort gut ist, wo die Umgebung regelmäßig ist und man oft Rückmeldung bekommt. In neuen, unübersichtlichen Lagen täuscht das Bauchgefühl leicht. Dann braucht es Nachdenken und Zahlen.",
        schritte: [
          "Frag: Habe ich in diesem Bereich viel Erfahrung?",
          "Frag: Habe ich früher schnell erfahren, ob ich richtig lag?",
          "Wenn beides ja ist, nimm dein Bauchgefühl ernst.",
          "Wenn nicht, prüfe dein Gefühl mit Fakten nach.",
        ],
        beispiel:
            "Eine erfahrene Hebamme spürt, dass bei einer Geburt etwas nicht stimmt, und ruft früh einen Arzt. Ihr Gefühl beruht auf hunderten Geburten. Bei einer Geldanlage hätte dieselbe Frau keinen solchen Erfahrungsschatz.",
        uebung:
            "Nenne heute einen Bereich, in dem du deinem Bauchgefühl trauen kannst, und einen, in dem du es besser prüfst.",
        schutz:
            "Verkäufer sagen gern „Hören Sie auf Ihr Bauchgefühl“, wo dir die Erfahrung fehlt. In fremden Bereichen ist Prüfen besser als Spüren.",
      ),
      Lektion(
        title: "Optionen erweitern",
        kern:
            "Viele schlechte Entscheidungen entstehen, weil man nur zwischen ja und nein wählt.",
        erklaerung:
            "Oft stellen wir uns eine Frage als Entweder-oder: Soll ich kündigen oder nicht? Damit übersehen wir weitere Möglichkeiten. Vielleicht gibt es eine Versetzung, Teilzeit oder ein Gespräch mit dem Chef. Wer mehr Optionen sieht, findet häufiger eine gute Lösung. Ein einfacher Trick: Stell dir vor, die beiden Optionen, die du hast, wären plötzlich verboten. Was würdest du dann tun?",
        schritte: [
          "Schreib die Entscheidung auf, die du gerade als Ja oder Nein siehst.",
          "Stell dir vor, beide Wege wären unmöglich.",
          "Sammle mindestens drei weitere Möglichkeiten.",
          "Prüfe, ob sich Möglichkeiten kombinieren lassen.",
        ],
        beispiel:
            "Ein Paar streitet, ob es umzieht oder bleibt. Beim Sammeln weiterer Möglichkeiten kommt die Idee, die Wohnung umzubauen. Das löst das Platzproblem ohne Umzug.",
        uebung:
            "Nimm heute eine Ja-Nein-Entscheidung und finde mindestens drei weitere Möglichkeiten.",
        schutz:
            "Wer dir nur zwei Möglichkeiten anbietet, von denen eine schlecht ist, will dich zur anderen lenken. Frag immer: Was gibt es noch?",
      ),
      Lektion(
        title: "Entscheidung festhalten und prüfen",
        kern:
            "Wer seine Entscheidungen mit Gründen aufschreibt, kann später ehrlich daraus lernen.",
        erklaerung:
            "Unser Gedächtnis schreibt Entscheidungen im Nachhinein um. Wir erinnern uns, wir hätten es besser gewusst, oder vergessen unsere Gründe. Ein Entscheidungstagebuch hält fest, was man wusste, was man erwartete und warum man sich so entschied. Später vergleicht man mit dem Ergebnis. So erkennt man, ob man gut entschieden hat oder nur Glück oder Pech hatte. Das ist der zuverlässigste Weg, über die Jahre besser zu entscheiden.",
        schritte: [
          "Schreib bei wichtigen Entscheidungen Datum und Lage auf.",
          "Notiere deine Gründe und was du erwartest.",
          "Leg einen Termin fest, an dem du prüfst.",
          "Vergleiche dann Erwartung und Ergebnis und schreib auf, was du lernst.",
        ],
        beispiel:
            "Eine Selbstständige notiert, warum sie einen neuen Kunden annimmt und was sie erwartet. Nach einem halben Jahr liest sie nach. Sie merkt, dass sie den Aufwand unterschätzt hat, und kalkuliert künftig anders.",
        uebung:
            "Leg heute ein kleines Entscheidungstagebuch an und trag die nächste wichtige Entscheidung ein.",
      ),
    ],
  ),
];
