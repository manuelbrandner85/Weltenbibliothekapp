import 'lehre.dart';

/// Teachings of the world Energie: hermetic texts, mystics and daily
/// practice for the inner life.
const List<Lehre> lehrenEnergie = [
  Lehre(
    id: "tabula_smaragdina",
    world: "energie",
    title: "Tabula Smaragdina",
    author: "Hermes Trismegistos zugeschrieben",
    year: "überliefert seit dem 9. Jahrhundert",
    textAsset: "assets/bibliothek/tabula_smaragdina.json",
    source: "Deutsche Übersetzung, gemeinfrei",
    intro:
        "Die Tabula Smaragdina ist ein sehr kurzer Text von nur gut einem Dutzend Sätzen. Der Legende nach stand er auf einer Tafel aus Smaragd, die man im Grab des Hermes Trismegistos gefunden haben soll. Das ist eine Legende: Die ältesten erhaltenen Fassungen sind arabisch und stammen etwa aus dem 8. oder 9. Jahrhundert, lateinische Übersetzungen folgten im 12. Jahrhundert. Die Alchemisten lasen den Text als Anleitung für ihre Arbeit im Labor. Hier lesen wir ihn als Bild für die innere Arbeit an dir selbst.",
    lessons: [
      Lektion(
        title: "Wahr, ohne Lüge",
        kern:
            "Der Text beginnt mit der Versicherung, dass er wahr ist, ohne Lüge, gewiss und zuverlässig.",
        erklaerung:
            "Der erste Satz ist eine Art Eid. Er sagt: Was jetzt kommt, ist ernst gemeint. Für die innere Arbeit heißt das: Am Anfang steht Ehrlichkeit mit dir selbst. Wer sich selbst etwas vormacht, kommt nicht weiter, egal welche Übung er macht. Ehrlichkeit bedeutet nicht Härte. Es bedeutet, hinzuschauen, ohne schönzufärben und ohne schlechtzureden.",
        schritte: [
          "Setz dich für einige Minuten ruhig hin.",
          "Frage dich: Wo sage ich mir gerade selbst nicht die ganze Wahrheit?",
          "Schreibe einen Satz dazu auf, ohne ihn zu bewerten.",
          "Lies ihn langsam und atme dabei ruhig weiter.",
        ],
        beispiel:
            "Jemand sagt sich seit Monaten, die Arbeit sei nur vorübergehend stressig. Beim ehrlichen Hinschauen merkt er, dass es seit zwei Jahren so ist. Erst jetzt kann er etwas ändern.",
        uebung:
            "Schreibe heute Abend einen ehrlichen Satz über dein Leben auf, den du bisher vermieden hast.",
      ),
      Lektion(
        title: "Wie oben, so unten",
        kern:
            "Was unten ist, gleicht dem, was oben ist, und was oben ist, gleicht dem, was unten ist.",
        erklaerung:
            "Das ist der bekannteste Satz der Tafel. Er sagt, dass das Große und das Kleine nach ähnlichen Mustern gebaut sind. Was im Großen geschieht, spiegelt sich im Kleinen, und umgekehrt. Für dich bedeutet das: Dein Inneres und dein äußeres Leben hängen zusammen. Unruhe im Kopf zeigt sich oft als Unordnung im Alltag, und ein aufgeräumter Tisch kann den Kopf beruhigen. Das ist kein Naturgesetz im Sinn der Physik, sondern ein Blickwinkel, der hilft, Zusammenhänge zu sehen.",
        schritte: [
          "Wähle einen Bereich deines Alltags, etwa Wohnung, Kalender oder Gespräche.",
          "Frage dich: Wie sieht es dort gerade aus?",
          "Frage dann: Wie sieht es in mir gerade aus?",
          "Suche eine Ähnlichkeit zwischen beidem.",
          "Ändere eine kleine Sache außen und achte darauf, ob sich innen etwas mitbewegt.",
        ],
        beispiel:
            "Eine Frau bemerkt, dass ihr Kalender randvoll ist und ihre Gedanken genauso hetzen. Sie streicht einen Termin pro Woche. Nach einiger Zeit merkt sie, dass auch ihr Kopf etwas ruhiger wird.",
        uebung:
            "Räume heute eine einzige Schublade auf und achte danach drei Atemzüge lang darauf, wie du dich fühlst.",
      ),
      Lektion(
        title: "Alles aus dem Einen",
        kern:
            "Wie alle Dinge aus dem Einen hervorgegangen sind, so sind sie aus dem Einen durch Anpassung entstanden.",
        erklaerung:
            "Die Tafel sagt, dass alle Dinge einen gemeinsamen Ursprung haben. Die Vielfalt der Welt ist wie viele Zweige an einem Baum. Für die innere Arbeit heißt das: Deine vielen Rollen, Stimmungen und Wünsche gehören zu einem Menschen. Du bist nicht in Stücke zerfallen, auch wenn es sich manchmal so anfühlt. Wer sich als Ganzes sieht, muss nicht jeden Teil von sich bekämpfen.",
        schritte: [
          "Schreibe drei Rollen auf, die du im Leben hast, etwa Kind, Kollegin, Freund.",
          "Schreibe zu jeder Rolle eine Eigenschaft, die du dort zeigst.",
          "Suche, was alle drei verbindet.",
          "Sage dir leise: Das alles bin ich.",
        ],
        beispiel:
            "Ein Mann ist im Beruf streng und zu Hause weich. Er hielt das für einen Widerspruch. Beim Nachdenken merkt er, dass beides aus derselben Sorge um andere kommt.",
        uebung:
            "Finde heute einen Satz, der zwei scheinbar gegensätzliche Seiten von dir verbindet.",
      ),
      Lektion(
        title: "Sonne, Mond, Wind und Erde",
        kern:
            "Die Sonne ist sein Vater, der Mond seine Mutter, der Wind hat es in seinem Bauch getragen, die Erde ist seine Amme.",
        erklaerung:
            "Die Tafel beschreibt, wie etwas Neues entsteht. Sonne steht in der alten Bildsprache für Kraft, Klarheit und Tun. Mond steht für Empfangen, Gefühl und Wandel. Wind ist das Bewegliche, das trägt, und Erde ist das Feste, das nährt. Alles Wachstum braucht diese vier: einen klaren Willen, ein offenes Gefühl, Bewegung und einen festen Boden. Fehlt eines, kommt ein Vorhaben oft nicht zur Welt.",
        schritte: [
          "Nimm ein Vorhaben, das dir wichtig ist.",
          "Sonne: Was genau will ich?",
          "Mond: Wie fühlt es sich an, und was brauche ich dafür?",
          "Wind: Was bringt es in Bewegung, wer hilft mit?",
          "Erde: Welche feste Zeit und welchen Ort gebe ich ihm?",
        ],
        beispiel:
            "Jemand will seit Jahren ein Instrument lernen. Wille und Freude sind da, aber kein fester Termin. Erst als er jeden Dienstag eine halbe Stunde einträgt, beginnt es wirklich.",
        uebung:
            "Gib heute einem Vorhaben seine Erde: einen festen Termin im Kalender.",
      ),
      Lektion(
        title: "Das Feine vom Groben trennen",
        kern:
            "Trenne die Erde vom Feuer, das Feine vom Groben, sanft und mit großer Sorgfalt.",
        erklaerung:
            "Im Labor hieß das, Stoffe zu reinigen und zu scheiden. Innerlich bedeutet es, zu unterscheiden: Was in mir ist wesentlich, was ist nur Lärm, Gewohnheit oder Angst? Wichtig ist das Wort sanft. Es geht nicht darum, Teile von dir hart wegzuschneiden. Es geht um geduldiges Sortieren, wie man Sand aus Gold wäscht. Das braucht Zeit und Wiederholung.",
        schritte: [
          "Schreibe auf, was dich heute beschäftigt hat, ungeordnet.",
          "Markiere, was davon in einem Jahr noch wichtig sein wird.",
          "Markiere, was nur Ärger oder Sorge des Augenblicks war.",
          "Gib dem Wichtigen fünf Minuten Aufmerksamkeit.",
          "Lass das andere bewusst für heute liegen.",
        ],
        beispiel:
            "Eine Frau ärgert sich den ganzen Tag über eine knappe Mail. Beim Sortieren merkt sie, dass eigentlich die Sorge um ihre Mutter sie beschäftigt. Sie ruft ihre Mutter an, und der Ärger über die Mail wird klein.",
        uebung:
            "Mache heute Abend die Sortierliste mit wichtig und Lärm, so ehrlich wie möglich.",
      ),
      Lektion(
        title: "Aufsteigen und herabsteigen",
        kern:
            "Es steigt von der Erde zum Himmel auf und kommt wieder zur Erde herab und nimmt die Kraft des Oberen und des Unteren in sich auf.",
        erklaerung:
            "Die Tafel beschreibt eine Bewegung nach oben und wieder zurück. Innerlich heißt das: Einsicht allein reicht nicht, sie muss in den Alltag zurückkommen. Wer nur nach oben strebt, verliert den Boden. Wer nur unten bleibt, sieht keinen Sinn. Gesunde innere Arbeit pendelt: Stille und Nachdenken, dann Handeln und Erleben, dann wieder Stille.",
        schritte: [
          "Nimm dir morgens zwei Minuten Stille für eine Absicht.",
          "Lebe den Tag und handle nach dieser Absicht, so gut es geht.",
          "Nimm dir abends zwei Minuten, um zu prüfen, was geschehen ist.",
          "Nimm das Gelernte als Absicht in den nächsten Morgen mit.",
        ],
        beispiel:
            "Ein Mann liest viel über Geduld, bleibt aber im Stau so gereizt wie vorher. Erst als er sich morgens vornimmt, im Stau ruhig zu atmen, und abends nachprüft, wird aus dem Wissen eine Fähigkeit.",
        uebung:
            "Setze dir morgen früh eine einzige Absicht und prüfe sie am Abend.",
      ),
      Lektion(
        title: "Alle Dunkelheit weicht",
        kern:
            "Die Tafel verspricht, dass auf diesem Weg die Herrlichkeit der Welt erreicht wird und alle Dunkelheit von einem weicht.",
        erklaerung:
            "Das ist ein großes Bild, und man sollte es nicht wörtlich als Garantie lesen. Gemeint ist, dass Klarheit wächst, wenn man geduldig an sich arbeitet. Dunkelheit verschwindet dabei nicht auf einen Schlag. Sie wird eher Schritt für Schritt durchsichtiger. Wer schnelles Licht verspricht, verspricht meistens zu viel.",
        schritte: [
          "Denke an etwas, das dir früher Angst gemacht hat und heute weniger.",
          "Frage dich, was dazu geführt hat.",
          "Erkenne darin, dass Wandel möglich ist, auch wenn er langsam war.",
          "Wende diese Geduld auf eine heutige Sorge an.",
        ],
        beispiel:
            "Eine junge Frau hatte große Angst, vor Gruppen zu sprechen. Nach vielen kleinen Versuchen ist die Angst nicht weg, aber sie hält sie nicht mehr auf.",
        uebung:
            "Schreibe heute eine Sache auf, in der du in den letzten Jahren klarer geworden bist.",
        schutz:
            "Manche Anbieter verkaufen angeblich geheimes hermetisches Wissen in teuren Kursen und versprechen schnelle Erleuchtung, Reichtum oder Heilung. Der Text der Tafel ist frei zugänglich und kostet nichts. Werde vorsichtig, wenn jemand Geld für Geheimnisse verlangt, Druck macht oder sagt, nur er verstehe den wahren Sinn.",
      ),
      Lektion(
        title: "Hermes, der Dreifache",
        kern:
            "Am Ende nennt sich der Sprecher Hermes Trismegistos, den dreimal Großen, weil er die drei Teile der Weisheit der ganzen Welt besitze.",
        erklaerung:
            "Hermes Trismegistos ist eine Gestalt aus der Spätantike, in der der griechische Gott Hermes und der ägyptische Gott Thot verschmolzen sind. Ob es je einen Menschen dieses Namens gab, ist nicht belegt. Viele Texte wurden ihm später zugeschrieben, um ihnen Gewicht zu geben. Die drei Teile der Weisheit wurden verschieden gedeutet, etwa als Körper, Seele und Geist. Für dich kann das bedeuten: Achte auf alle drei, nicht nur auf einen.",
        schritte: [
          "Körper: Was hat dein Körper heute gebraucht?",
          "Seele: Was hat dich heute berührt?",
          "Geist: Was hast du heute verstanden?",
          "Gib dem Bereich, der zu kurz kam, morgen etwas Zeit.",
        ],
        beispiel:
            "Ein Student lernt den ganzen Tag und fühlt sich trotzdem leer. Er merkt, dass er Körper und Gefühl vergessen hat. Ein Spaziergang mit einem Freund bringt ihn wieder ins Gleichgewicht.",
        uebung:
            "Beantworte heute Abend die drei Fragen nach Körper, Seele und Geist in je einem Satz.",
      ),
    ],
  ),
  Lehre(
    id: "rosenkreuzer",
    world: "energie",
    title: "Die Rosenkreuzer-Schriften",
    author: "Johann Valentin Andreae und Unbekannte",
    year: "1614 und 1616",
    textAsset: "assets/bibliothek/rosenkreuzer.json",
    source: "Die chymische Hochzeit, Straßburg 1616, gemeinfrei",
    intro:
        "Im Jahr 1614 erschien in Kassel die Fama Fraternitatis, eine Schrift über einen geheimen Bruderbund des Christian Rosenkreuz. 1615 folgte die Confessio, 1616 in Straßburg die Chymische Hochzeit. Ganz Europa rätselte damals, ob es diesen Orden gibt. Die Chymische Hochzeit stammt nachweislich von dem württembergischen Theologen Johann Valentin Andreae, bei der Fama ist die Verfasserschaft unsicher, vermutlich ein Tübinger Freundeskreis um ihn. Ein Orden mit diesem Ursprung ist bis heute nicht belegt, aber die Bilder der Schriften sind reich an Gedanken über innere Wandlung.",
    lessons: [
      Lektion(
        title: "Die Geschichte des Christian Rosenkreuz",
        kern:
            "Die Fama erzählt von einem deutschen Adligen, der in den Orient reist, dort Wissen sammelt und nach seiner Rückkehr einen kleinen Bruderbund gründet.",
        erklaerung:
            "Laut Fama wurde Christian Rosenkreuz 1378 geboren, reiste als junger Mann in den Orient, zu einem Ort namens Damcar in Arabien und später nach Fes in Marokko. Dort lernte er Heilkunde, Mathematik und Naturkunde. Zurück in Deutschland gründete er mit wenigen Freunden die Bruderschaft. Die Brüder sollten Kranke umsonst heilen, unauffällig leben und sich einmal im Jahr treffen. Historiker halten Rosenkreuz für eine erfundene Figur. Die Geschichte ist eher ein Gleichnis: Wer lernen will, muss aufbrechen, und Wissen soll anderen dienen.",
        schritte: [
          "Überlege, wo du zuletzt etwas Neues gelernt hast, weil du deine gewohnte Umgebung verlassen hast.",
          "Frage dich, wem dieses Wissen heute nützt.",
          "Suche eine Gelegenheit, etwas davon weiterzugeben.",
        ],
        beispiel:
            "Eine Krankenpflegerin hat im Ausland eine ruhige Art gelernt, mit Sterbenden zu sprechen. Sie zeigt sie neuen Kolleginnen, ohne viel darüber zu reden.",
        uebung:
            "Gib heute eine Sache, die du gut kannst, an einen anderen Menschen weiter, ohne etwas dafür zu verlangen.",
      ),
      Lektion(
        title: "Das wiedergefundene Grab",
        kern:
            "Nach der Fama wurde das Grab des Rosenkreuz 120 Jahre nach seinem Tod hinter einer verborgenen Tür entdeckt, hell erleuchtet und unversehrt.",
        erklaerung:
            "Die Fama beschreibt ein Gewölbe mit sieben Seiten, von einer Lampe erhellt, voller Bücher und Zeichen. Der Leichnam des Gründers sei unverwest gewesen. Das ist eine Erzählung, kein Bericht über einen echten Fund. Als Bild ist sie stark: Etwas Wertvolles war lange verborgen und kommt zur rechten Zeit wieder ans Licht. Auch in dir gibt es Fähigkeiten und Wünsche, die lange zugemauert waren.",
        schritte: [
          "Erinnere dich an etwas, das du als Kind gern getan hast und heute nicht mehr tust.",
          "Frage dich, warum es verschwunden ist.",
          "Überlege, in welcher kleinen Form es heute wieder Platz hätte.",
          "Probiere diese kleine Form einmal aus.",
        ],
        beispiel:
            "Ein Buchhalter hat als Kind stundenlang gezeichnet. Nach dreißig Jahren kauft er sich einen Skizzenblock und zeichnet in der Mittagspause.",
        uebung:
            "Tu heute zehn Minuten lang etwas, das du als Kind geliebt hast.",
      ),
      Lektion(
        title: "Die Einladung zur Hochzeit",
        kern:
            "Die Chymische Hochzeit beginnt am Abend vor Ostern, als eine Gestalt im blauen Gewand dem alten Christian Rosenkreuz einen Brief mit einer Einladung bringt.",
        erklaerung:
            "Die Chymische Hochzeit ist ein Roman in sieben Tagen. Der Held ist hier ein alter, frommer Mann, der in der Nacht vor Ostern betet. Eine geflügelte Gestalt bringt ihm die Einladung zu einer königlichen Hochzeit. Er erschrickt und fühlt sich unwürdig. Viele innere Wege beginnen so: mit einem Ruf, der uns überfordert. Der erste Schritt ist, ihn trotzdem ernst zu nehmen.",
        schritte: [
          "Frage dich, ob es gerade etwas gibt, das dich ruft, aber auch Angst macht.",
          "Schreibe auf, was dich daran anzieht.",
          "Schreibe auf, warum du dich unwürdig oder unfähig fühlst.",
          "Überlege einen ersten, sehr kleinen Schritt.",
        ],
        beispiel:
            "Eine Frau spürt seit Jahren den Wunsch, Lehrerin zu werden, hält sich aber für zu alt. Sie fragt zunächst nur, ob sie einen Tag in einer Schule zuschauen darf.",
        uebung:
            "Schreibe heute einen Ruf auf, den du spürst, und einen ersten kleinen Schritt dazu.",
      ),
      Lektion(
        title: "Die sieben Tage",
        kern:
            "Die Hochzeit dauert sieben Tage, und jeder Tag ist eine eigene Stufe der Prüfung und Wandlung.",
        erklaerung:
            "Am ersten Tag kommt die Einladung, am zweiten wählt der Held zwischen vier Wegen und erreicht das Schloss. Am dritten werden die Gäste auf einer Waage gewogen, und wer zu leicht ist, muss gehen. Am vierten sieht er das Königspaar und ein Schauspiel, danach werden die königlichen Personen enthauptet. Am fünften und sechsten werden sie in einem Turm durch alchemistische Arbeit neu belebt. Am siebten kehren alle zurück, und der Held wird Ritter vom Goldenen Stein. Die Reihenfolge zeigt einen alten Gedanken: Neues entsteht erst, nachdem Altes zu Ende gegangen ist.",
        schritte: [
          "Denke an eine große Veränderung in deinem Leben.",
          "Ordne sie in Stufen: Ruf, Entscheidung, Prüfung, Ende des Alten, Neubeginn.",
          "Erkenne, an welcher Stufe du heute bei einer aktuellen Sache stehst.",
          "Frage dich, was diese Stufe von dir braucht.",
        ],
        beispiel:
            "Nach einer Trennung erlebt ein Mann erst Schmerz und Leere. Erst später merkt er, dass diese Zeit der Turm war, in dem er sich neu geordnet hat.",
        uebung:
            "Schreibe zu einer aktuellen Veränderung auf, an welchem der sieben Tage du gerade stehst.",
      ),
      Lektion(
        title: "Die Waage",
        kern:
            "Am dritten Tag werden alle Gäste gewogen, und viele, die sich für würdig hielten, sind zu leicht.",
        erklaerung:
            "Die Waage ist eines der eindrücklichsten Bilder des Buches. Viele Gäste prahlen mit ihrem Wissen, doch auf der Waage zählt nur, was wirklich in ihnen ist. Der Held selbst ist bescheiden und besteht. Das Bild sagt: Nicht der Eindruck, den wir machen, zählt, sondern das, was wir wirklich gelebt haben. Wer ehrlich klein beginnt, kommt oft weiter als der, der groß auftritt.",
        schritte: [
          "Nimm eine Sache, über die du gern redest oder die du anderen erklärst.",
          "Frage dich: Wie viel davon lebe ich wirklich?",
          "Wähle einen Bereich, in dem Reden und Tun auseinanderliegen.",
          "Rede dort eine Woche weniger und tu ein wenig mehr.",
        ],
        beispiel:
            "Ein Mann erklärt Freunden gern gesunde Ernährung, isst aber selbst meist unterwegs. Er beschließt, eine Woche lang nichts mehr darüber zu sagen und stattdessen jeden Tag selbst zu kochen.",
        uebung: "Tu heute eine Sache, über die du sonst nur redest.",
        schutz:
            "Mehrere heutige Vereinigungen nennen sich Rosenkreuzer und bieten bezahlte Lehrbriefe oder Grade an. Keine von ihnen kann eine Verbindung zu einem Orden des 17. Jahrhunderts belegen, denn ein solcher Orden ist nicht nachgewiesen. Prüfe nüchtern, was du für dein Geld bekommst, und lass dich nicht mit Stufen und Geheimnissen an eine Gruppe binden.",
      ),
      Lektion(
        title: "Rose und Kreuz",
        kern: "Das Zeichen der Bruderschaft verbindet die Rose mit dem Kreuz.",
        erklaerung:
            "Die Bedeutung des Zeichens wurde nie eindeutig festgelegt. Viele lesen das Kreuz als Bild für Leid, Pflicht und das Feste, die Rose als Bild für Liebe, Schönheit und Aufblühen. Zusammen sagen sie: Das Schöne wächst nicht neben dem Schweren, sondern mitten darin. Auch das Wappen Andreaes zeigte ein Andreaskreuz mit vier Rosen, was viele für den Ursprung des Namens halten. Für dich kann das Zeichen eine Frage sein: Was blüht in dem, was gerade schwer ist?",
        schritte: [
          "Benenne eine Last, die du gerade trägst.",
          "Suche darin etwas, das trotzdem gewachsen ist, etwa Geduld, Mitgefühl oder Klarheit.",
          "Schreibe beides nebeneinander auf.",
        ],
        beispiel:
            "Eine Tochter pflegt ihren kranken Vater und ist oft erschöpft. Gleichzeitig sind sich die beiden so nah wie nie zuvor. Sie hält beides fest, ohne das eine gegen das andere aufzurechnen.",
        uebung: "Schreibe heute eine Last und eine Rose darin auf.",
      ),
      Lektion(
        title: "Die verbotene Neugier",
        kern:
            "Am fünften Tag sieht Christian Rosenkreuz heimlich die schlafende Venus, und am Ende muss er dafür als Torwächter zurückbleiben.",
        erklaerung:
            "Der Held geht mit einem Pagen in verborgene Räume und sieht die schlafende Venus, was verboten ist. Am siebten Tag gesteht er es offen. Die Strafe: Er soll Torwächter des Schlosses werden, bis ein anderer denselben Fehler begeht. Mit diesem Teil bricht die Geschichte ab, das Buch endet mitten in einem Satz. Das Bild ist ehrlich: Auch der Würdige macht Fehler. Entscheidend ist, dass er sie zugibt und die Folgen trägt.",
        schritte: [
          "Denke an einen Fehler, den du bisher niemandem gestanden hast.",
          "Überlege, wem gegenüber ein Eingeständnis angemessen wäre.",
          "Formuliere es in einfachen Worten, ohne Ausreden.",
          "Entscheide, ob und wann du es aussprichst.",
        ],
        beispiel:
            "Eine Kollegin hat vergessen, eine wichtige Nachricht weiterzuleiten. Sie sagt es offen in der Teamrunde. Der Ärger ist kurz, das Vertrauen danach größer.",
        uebung:
            "Gib heute einen kleinen Fehler offen zu, statt ihn zu verstecken.",
      ),
      Lektion(
        title: "Ein ernstes Spiel",
        kern:
            "Andreae selbst nannte die Rosenkreuzer-Sache später ein Spiel, auf Lateinisch ludibrium.",
        erklaerung:
            "In späteren Schriften distanzierte sich Andreae vom Rummel um die Rosenkreuzer und sprach von einem ludibrium, einem Spiel oder Scherz. In seiner Lebensbeschreibung zählte er die Chymische Hochzeit zu seinen Jugendwerken. Forscher streiten, ob das ein ehrliches Urteil war oder ein Schutz in einer Zeit, in der solche Gedanken gefährlich waren. Für dich ist der Gedanke wertvoll: Eine Geschichte muss nicht historisch wahr sein, um Wahres über das Leben zu sagen. Ein Gleichnis bleibt ein Gleichnis, und es ist besser, das offen zu sagen.",
        schritte: [
          "Wähle eine Geschichte, die dir viel bedeutet, ein Märchen, eine Legende oder einen Film.",
          "Trenne: Was daran ist erfunden?",
          "Frage dann: Was daran ist trotzdem wahr für mein Leben?",
        ],
        beispiel:
            "Eine Leserin weiß, dass es Christian Rosenkreuz wohl nie gab. Trotzdem erinnert sie das Bild der Waage daran, weniger zu reden und mehr zu tun.",
        uebung:
            "Erzähle heute jemandem eine Geschichte, die dir wichtig ist, und sage dazu offen, was daran Legende ist.",
      ),
    ],
  ),
  Lehre(
    id: "angelus_silesius",
    world: "energie",
    title: "Angelus Silesius: Der Cherubinische Wandersmann",
    author: "Angelus Silesius (Johann Scheffler)",
    year: "1675",
    textAsset: "assets/bibliothek/angelus_silesius.json",
    source: "Deutsches Original, Auswahl des Insel-Verlags, gemeinfrei",
    intro:
        "Angelus Silesius, der schlesische Bote, war der Dichtername des Arztes Johann Scheffler aus Breslau, der von 1624 bis 1677 lebte. Seine kurzen Zweizeiler erschienen zuerst 1657, die erweiterte Ausgabe mit dem Titel Cherubinischer Wandersmann 1675. Jeder Vers ist ein kleiner Gedanke über Gott, Zeit und das innere Leben, oft verblüffend kurz und widersprüchlich. Die Verse stehen in der christlichen Mystik, besonders in der Nachfolge von Meister Eckhart. Man kann sie gut als Meditation lesen: einen Vers wählen, langsam wiederholen und wirken lassen.",
    lessons: [
      Lektion(
        title: "Die Rose ohne Warum",
        kern: "„Die Ros ist ohn warum; sie blühet, weil sie blühet.“",
        erklaerung:
            "Das ist der bekannteste Vers des Buches. Die Rose blüht nicht, um gesehen zu werden, und sie fragt nicht nach Nutzen. Sie ist einfach, was sie ist. Wir dagegen tun fast alles mit einem Zweck: für Lob, Erfolg oder Sicherheit. Der Vers lädt ein, manchmal etwas nur um seiner selbst willen zu tun. Darin liegt eine große Ruhe.",
        schritte: [
          "Setz dich bequem hin und atme einige Male ruhig.",
          "Sprich den Vers leise oder in Gedanken, mehrmals hintereinander.",
          "Stell dir eine Rose vor, die einfach blüht.",
          "Bleibe einige Minuten bei diesem Bild, ohne etwas zu wollen.",
        ],
        beispiel:
            "Ein Mann singt beim Abwaschen, obwohl ihn niemand hört. Er merkt, dass er dabei glücklicher ist als bei vielen Dingen, die er für Anerkennung tut.",
        uebung:
            "Tu heute zehn Minuten lang etwas ohne Zweck, nur weil du es gern tust.",
      ),
      Lektion(
        title: "Der Himmel ist in dir",
        kern: "„Halt an, wo laufst du hin? Der Himmel ist in dir.“",
        erklaerung:
            "Der Vers spricht jemanden an, der ständig unterwegs ist und sucht. Er sagt: Bleib stehen, das Gesuchte ist näher, als du denkst. Gemeint ist nicht, dass man die Welt nicht braucht. Gemeint ist, dass Frieden und Sinn nicht erst am nächsten Ort oder im nächsten Erfolg zu finden sind. Wer immer weiterläuft, kommt nie an.",
        schritte: [
          "Halte im Lauf des Tages einmal bewusst an, wo du gerade bist.",
          "Stell beide Füße auf den Boden und spüre sie.",
          "Sprich innerlich den Vers.",
          "Atme drei Mal langsam ein und aus, bevor du weitergehst.",
        ],
        beispiel:
            "Eine Frau plant ständig den nächsten Urlaub, um endlich zur Ruhe zu kommen. An einem gewöhnlichen Dienstag bleibt sie auf dem Weg zur Arbeit an einem Baum stehen und merkt, dass Ruhe auch hier möglich ist.",
        uebung: "Halte heute drei Mal kurz an und sprich den Vers innerlich.",
      ),
      Lektion(
        title: "Geburt in dir",
        kern:
            "Ein bekannter Vers sagt sinngemäß: Würde Christus tausendmal in Bethlehem geboren und nicht in dir, so bliebst du doch verloren.",
        erklaerung:
            "Der Vers sagt etwas sehr Radikales für seine Zeit: Äußere Ereignisse und Lehren nützen nichts, wenn sie nicht innerlich lebendig werden. Für einen Christen heißt das: Glauben ist nicht nur ein Bekenntnis, sondern eine Wandlung im Herzen. Auch ohne christlichen Glauben ist der Gedanke verständlich. Eine Weisheit, die nur im Buch steht, verändert nichts. Sie muss in dir geboren werden.",
        schritte: [
          "Wähle einen Satz aus einer Lehre, die dir wichtig ist.",
          "Frage dich: Steht er nur in meinem Kopf, oder lebt er in mir?",
          "Überlege, wie er heute in einer kleinen Handlung sichtbar werden könnte.",
          "Tu diese Handlung.",
        ],
        beispiel:
            "Ein Mann kennt den Satz, man solle seinen Nächsten lieben, seit der Kindheit. Heute hilft er zum ersten Mal der Nachbarin beim Tragen, statt vorbeizugehen.",
        uebung:
            "Lass heute eine Weisheit, die du kennst, in einer Handlung lebendig werden.",
      ),
      Lektion(
        title: "Werde wesentlich",
        kern: "„Mensch, werde wesentlich!“",
        erklaerung:
            "Der Vers geht weiter: Wenn die Welt vergeht, fällt das Zufällige weg, und das Wesen bleibt. Scheffler verwendet hier alte philosophische Begriffe. Das Zufällige ist alles, was sich ändern kann, wie Besitz, Ruf oder Aussehen. Das Wesen ist das, was du im Kern bist. Wesentlich werden heißt, mehr Kraft in das zu legen, was bleibt, und weniger in das, was vergeht.",
        schritte: [
          "Schreibe auf, womit du in der letzten Woche die meiste Zeit verbracht hast.",
          "Markiere, was davon zufällig ist und was wesentlich.",
          "Wähle eine Sache, die du kürzer machen kannst.",
          "Schenke die gewonnene Zeit etwas Wesentlichem.",
        ],
        beispiel:
            "Eine Frau verbringt jeden Abend eine Stunde mit Nachrichten auf dem Handy. Sie halbiert die Zeit und ruft stattdessen jeden zweiten Abend einen Menschen an, der ihr wichtig ist.",
        uebung:
            "Tausche heute eine halbe Stunde Zufälliges gegen etwas Wesentliches.",
      ),
      Lektion(
        title: "Gott und Mensch brauchen einander",
        kern:
            "In einem berühmten Vers sagt Scheffler sinngemäß, Gott könne ohne ihn keinen Augenblick leben, und wenn er zunichte werde, müsse auch Gott vergehen.",
        erklaerung:
            "Dieser Vers erschreckte viele Leser. Er meint nicht, dass der Mensch Gott gleich mächtig ist. Er beschreibt eine Liebe, in der beide Seiten aufeinander bezogen sind. Viele Mystiker sagen: Das Göttliche will im Menschen erfahren werden. Für dich kann das heißen: Dein Leben ist nicht gleichgültig. Du bist ein Ort, an dem etwas Größeres sichtbar werden kann.",
        schritte: [
          "Setz dich ruhig hin und atme gleichmäßig.",
          "Denke an den Gedanken: Ich bin nicht gleichgültig.",
          "Spüre nach, was sich in dir dabei regt, Freude, Zweifel oder Widerstand.",
          "Lass alles da sein, ohne es zu bewerten.",
        ],
        beispiel:
            "Ein älterer Mann fühlt sich seit der Rente nutzlos. Der Gedanke, dass sein Leben selbst ein Ort für etwas Größeres ist, gibt ihm einen neuen, ruhigen Blick auf seine Tage.",
        uebung:
            "Sage dir heute drei Mal bewusst: Mein Leben ist nicht gleichgültig.",
      ),
      Lektion(
        title: "Zeit und Ewigkeit",
        kern:
            "Ein Vers sagt sinngemäß, Zeit und Ewigkeit seien gar nicht verschieden, solange man selbst keinen Unterschied macht.",
        erklaerung:
            "Wir denken uns die Ewigkeit oft als etwas, das nach dem Leben kommt. Scheffler sagt: Sie ist schon jetzt da, in jedem Augenblick, wenn man ganz gegenwärtig ist. Der Unterschied entsteht in unserem Kopf, der ständig plant und zurückblickt. Wer ganz im Jetzt ist, berührt etwas Zeitloses. Das lässt sich nicht erzwingen, aber üben.",
        schritte: [
          "Wähle eine einfache Tätigkeit, etwa Tee trinken oder Hände waschen.",
          "Tu sie langsamer als sonst.",
          "Achte auf Wärme, Geräusch und Bewegung.",
          "Wenn Gedanken kommen, kehre freundlich zur Tätigkeit zurück.",
        ],
        beispiel:
            "Eine Mutter trinkt morgens ihren Kaffee sonst im Stehen und mit dem Handy. Einmal trinkt sie ihn im Sitzen und am Fenster. Diese zwei Minuten fühlen sich länger und reicher an als manche Stunde.",
        uebung:
            "Tu heute eine alltägliche Sache ganz langsam und ganz gegenwärtig.",
      ),
      Lektion(
        title: "Gelassenheit",
        kern:
            "Scheffler schreibt sinngemäß, Gelassenheit fange Gott, doch auch Gott noch loszulassen sei eine Gelassenheit, die nur wenige verstehen.",
        erklaerung:
            "Gelassenheit hieß bei den Mystikern nicht nur, ruhig zu bleiben. Es hieß, sich selbst und den eigenen Willen loszulassen. Der Vers geht noch weiter: Man soll selbst die eigenen Vorstellungen von Gott loslassen. Jede feste Vorstellung kann zum Hindernis werden. Im Alltag heißt das: Halte deine Pläne und Bilder locker, auch die schönsten.",
        schritte: [
          "Denke an etwas, das du unbedingt so haben willst, wie du es dir vorstellst.",
          "Spüre, wo im Körper dieses Festhalten sitzt.",
          "Atme dorthin und öffne beim Ausatmen innerlich die Hand.",
          "Sage dir: Es darf auch anders kommen.",
        ],
        beispiel:
            "Ein Mann hat sich einen perfekten Geburtstag für seine Frau ausgedacht. Es regnet, alles fällt ins Wasser. Weil er loslässt, wird der Abend zu Hause trotzdem schön.",
        uebung:
            "Halte heute einen Plan bewusst locker und schau, was stattdessen geschieht.",
      ),
      Lektion(
        title: "Das stille Nichts",
        kern:
            "Scheffler nennt Gott an einer Stelle ein lauteres Nichts, das weder Zeit noch Ort berührt.",
        erklaerung:
            "Lauter bedeutet hier rein. Gemeint ist nicht, dass Gott nicht existiert. Gemeint ist, dass er nichts von dem ist, was wir greifen, sehen oder benennen können. Darum führen die Mystiker in die Stille, wo Worte und Bilder aufhören. Diese Stille kann zunächst leer oder ungewohnt wirken. Mit der Zeit wird sie für viele zu einem Ort der Ruhe.",
        schritte: [
          "Setz dich aufrecht und bequem hin.",
          "Schließe die Augen oder senke den Blick.",
          "Lass Gedanken kommen und gehen, ohne ihnen zu folgen.",
          "Bleibe fünf Minuten in der Stille.",
          "Beende die Übung mit einem tiefen Atemzug.",
        ],
        beispiel:
            "Eine Frau findet Stille anfangs unangenehm, ihr Kopf ist voll. Nach einigen Wochen mit täglich fünf Minuten merkt sie, dass die Stille sie trägt statt bedrängt.",
        uebung: "Sitze heute fünf Minuten in Stille, ohne Musik, ohne Handy.",
        schutz:
            "Wenn dich Stille sehr aufwühlt, alte Erinnerungen hochkommen oder du dich danach schlechter fühlst, höre auf. Öffne die Augen, bewege dich und sprich mit einem vertrauten Menschen. Stille ersetzt keine Hilfe bei seelischen Krisen.",
      ),
    ],
  ),
  Lehre(
    id: "hermetische_gesetze",
    world: "energie",
    title: "Die sieben hermetischen Gesetze",
    author: "Weltenbibliothek",
    intro:
        "Die sieben hermetischen Gesetze stammen aus dem Buch Kybalion, das 1908 in den USA erschien. Die Verfasser nannten sich Drei Eingeweihte, wahrscheinlich steckt vor allem der Autor William Walker Atkinson dahinter. Das Buch beruft sich auf Hermes Trismegistos, ist aber nicht antik, sondern ein Werk der Neugeist-Bewegung um 1900. Die Gesetze sind keine Naturgesetze im Sinn der Wissenschaft. Man kann sie aber gut als Denkhilfen für den Alltag nutzen.",
    lessons: [
      Lektion(
        title: "Geistigkeit",
        kern:
            "Das Kybalion sagt, das All sei Geist, und die Welt sei im Kern geistiger Natur.",
        erklaerung:
            "Das erste Gesetz behauptet, dass alles aus Bewusstsein hervorgeht. Ob das stimmt, lässt sich nicht beweisen. Im Alltag steckt darin eine nützliche Wahrheit: Wie du eine Lage deutest, prägt, wie du sie erlebst und wie du handelst. Gedanken formen Gefühle, Gefühle formen Entscheidungen. Wer seine Gedanken bemerkt, gewinnt Spielraum.",
        schritte: [
          "Bemerke einen Gedanken, der dich heute belastet.",
          "Schreibe ihn wörtlich auf.",
          "Frage dich: Ist das eine Tatsache oder eine Deutung?",
          "Suche eine zweite, ebenso mögliche Deutung.",
        ],
        beispiel:
            "Eine Freundin antwortet nicht auf eine Nachricht. Der erste Gedanke ist: Sie ist sauer auf mich. Die zweite Deutung: Sie hat viel zu tun. Am nächsten Tag stellt sich heraus, dass ihr Handy kaputt war.",
        uebung:
            "Finde heute zu einem belastenden Gedanken eine zweite Deutung.",
        schutz:
            "Manche Ratgeber leiten daraus ab, man könne mit Gedanken alles erschaffen, und wer krank oder arm sei, habe falsch gedacht. Das ist falsch und verletzend. Gedanken beeinflussen dein Erleben, aber nicht alles, was dir geschieht. Sei vorsichtig bei teuren Kursen, die mit diesem Versprechen werben.",
      ),
      Lektion(
        title: "Entsprechung",
        kern:
            "Wie oben, so unten, wie unten, so oben: Die Ebenen des Lebens spiegeln einander.",
        erklaerung:
            "Dieses Gesetz übernimmt den Satz der Tabula Smaragdina. Es sagt, dass Muster auf verschiedenen Ebenen ähnlich wiederkehren. Im Alltag bedeutet es: Wie du mit kleinen Dingen umgehst, verrät oft, wie du mit großen umgehst. Und wer im Kleinen etwas ändert, übt für das Große. Das ist eine Faustregel, kein Gesetz ohne Ausnahme.",
        schritte: [
          "Beobachte, wie du mit einer kleinen Aufgabe umgehst, etwa Post öffnen.",
          "Frage dich, ob du große Aufgaben ähnlich behandelst.",
          "Ändere den Umgang mit der kleinen Aufgabe.",
          "Achte in den folgenden Tagen auf Wirkungen im Großen.",
        ],
        beispiel:
            "Ein Mann schiebt Briefe tagelang vor sich her und merkt, dass er wichtige Lebensentscheidungen genauso aufschiebt. Er öffnet ab jetzt jeden Brief sofort und übt so, Dinge anzugehen.",
        uebung:
            "Erledige heute eine kleine Sache sofort, die du sonst aufschieben würdest.",
      ),
      Lektion(
        title: "Schwingung",
        kern:
            "Nach dem Kybalion ruht nichts, alles bewegt sich, alles schwingt.",
        erklaerung:
            "Dass sich Teilchen bewegen, ist physikalisch richtig, doch das Kybalion meint es eher als Bild. Auch Stimmungen, Beziehungen und Räume haben einen Klang. Manche Orte machen dich ruhig, andere unruhig. Manche Menschen ziehen dich hoch, andere runter. Wer das bemerkt, kann seine Umgebung bewusster wählen.",
        schritte: [
          "Achte heute auf Orte, an denen du dich wohlfühlst.",
          "Achte auf Orte oder Lagen, die dich unruhig machen.",
          "Frage dich, was den Unterschied ausmacht, Licht, Lärm, Menschen, Ordnung.",
          "Ändere an einem Ort eine Kleinigkeit, etwa Licht oder Geräusch.",
        ],
        beispiel:
            "Eine Frau merkt, dass sie in der Küche immer gereizt ist. Die grelle Deckenlampe und das laufende Radio sind schuld. Mit einer warmen Lampe und Stille wird das Kochen zur Erholung.",
        uebung:
            "Verändere heute an einem Ort, an dem du viel bist, Licht oder Geräusche.",
      ),
      Lektion(
        title: "Polarität",
        kern:
            "Alles hat zwei Pole, und Gegensätze sind nur verschiedene Grade derselben Sache.",
        erklaerung:
            "Heiß und kalt sind beide Temperatur, nur in verschiedenem Grad. Das Kybalion überträgt das auf Gefühle: Angst und Mut, Hass und Liebe liegen auf derselben Linie. Daraus folgt eine hilfreiche Idee: Man muss ein Gefühl nicht wegmachen, man kann es Schritt für Schritt in Richtung des anderen Pols bewegen. Von großer Angst zu kleiner Angst ist schon ein Weg zum Mut.",
        schritte: [
          "Benenne ein unangenehmes Gefühl, das du gerade hast.",
          "Benenne seinen Gegenpol.",
          "Stell dir eine Skala von 1 bis 10 zwischen beiden vor.",
          "Frage: Was würde mich nur einen Punkt weiter bringen?",
          "Tu diesen einen Schritt.",
        ],
        beispiel:
            "Ein Student hat Angst vor der Prüfung, eine Acht auf der Skala. Er geht die Unterlagen eine halbe Stunde durch und ist danach bei einer Sechs. Das reicht, um weiterzumachen.",
        uebung:
            "Bewege heute ein Gefühl um einen einzigen Punkt auf seiner Skala.",
      ),
      Lektion(
        title: "Rhythmus",
        kern:
            "Alles fließt hin und her, alles hat Ebbe und Flut, alles steigt und fällt.",
        erklaerung:
            "Tag und Nacht, Jahreszeiten, Atem und Herzschlag folgen einem Rhythmus. Auch Stimmung, Kraft und Lust schwanken. Das Kybalion rät, diese Pendelbewegung zu kennen, statt sich von ihr überraschen zu lassen. Ein Tief nach einem Hoch ist normal und kein Versagen. Wer seinen eigenen Rhythmus kennt, plant klüger.",
        schritte: [
          "Notiere eine Woche lang jeden Abend deine Energie von 1 bis 10.",
          "Schau, ob es Muster gibt, etwa Tageszeiten oder Wochentage.",
          "Lege schwere Aufgaben in deine starken Zeiten.",
          "Gönn dir in schwachen Zeiten bewusst Ruhe.",
        ],
        beispiel:
            "Eine Grafikerin merkt, dass sie montags vormittags am klarsten denkt und donnerstags nachmittags müde ist. Sie legt Entwürfe auf Montag und Ablage auf Donnerstag.",
        uebung:
            "Beginne heute Abend das Energie-Tagebuch mit einer Zahl von 1 bis 10.",
      ),
      Lektion(
        title: "Ursache und Wirkung",
        kern:
            "Jede Ursache hat ihre Wirkung, jede Wirkung ihre Ursache, und Zufall ist nur ein Name für ein Gesetz, das man nicht erkennt.",
        erklaerung:
            "Das Gesetz sagt, dass nichts ohne Grund geschieht. Ob es wirklich keinen Zufall gibt, ist eine offene Frage. Im Alltag ist der Gedanke trotzdem nützlich: Viele Ergebnisse folgen aus vielen kleinen Entscheidungen. Wer seine Gewohnheiten ändert, ändert langfristig die Wirkungen. Wichtig ist, dabei nicht in Schuld zu denken, denn auch andere Ursachen wirken mit.",
        schritte: [
          "Nimm ein Ergebnis in deinem Leben, mit dem du unzufrieden bist.",
          "Schreibe auf, welche Ursachen dazu beitragen.",
          "Markiere die, auf die du selbst Einfluss hast.",
          "Ändere eine davon in kleinem Umfang.",
        ],
        beispiel:
            "Ein Mann schläft schlecht. Er schreibt auf: spät Kaffee, Handy im Bett, Sorgen um die Arbeit. Er beginnt mit dem Kaffee und trinkt nach 14 Uhr keinen mehr.",
        uebung: "Ändere heute eine kleine Ursache für etwas, das dich stört.",
      ),
      Lektion(
        title: "Geschlecht",
        kern: "Alles hat ein männliches und ein weibliches Prinzip in sich.",
        erklaerung:
            "Das Wort Geschlecht ist hier missverständlich. Das Kybalion meint nicht Männer und Frauen, sondern zwei Kräfte in jedem Menschen. Die eine ist aktiv, gerichtet und setzt Dinge in Gang. Die andere ist aufnehmend, nährend und lässt Dinge reifen. Jeder Mensch braucht beide, egal welchen Geschlechts. Wer nur eine lebt, gerät aus dem Gleichgewicht.",
        schritte: [
          "Frage dich: Wo handle ich gerade viel und lasse wenig reifen?",
          "Frage dich: Wo warte ich gerade viel und handle wenig?",
          "Wähle einen Bereich, in dem die andere Kraft fehlt.",
          "Gib ihr heute einen kleinen Raum.",
        ],
        beispiel:
            "Eine Unternehmerin treibt ständig neue Ideen voran, keine wird fertig. Sie gönnt sich eine Woche ohne neue Projekte und lässt die bestehenden reifen. Zwei davon werden endlich fertig.",
        uebung:
            "Tu heute in einem Bereich bewusst das Gegenteil deiner Gewohnheit: handeln statt warten oder warten statt handeln.",
      ),
    ],
  ),
  Lehre(
    id: "stoische_uebungen",
    world: "energie",
    title: "Stoische Tagesübungen",
    author: "Weltenbibliothek nach Seneca, Epiktet und Mark Aurel",
    textAsset: "assets/bibliothek/epiktet_handbuechlein.json",
    source:
        "Epiktet, Handbüchlein der stoischen Moral, Übersetzung von Carl Conz (1864), gemeinfrei",
    intro:
        "Die Stoa war eine Philosophenschule, die um 300 vor Christus in Athen entstand. Ihre bekanntesten späteren Lehrer sind der Römer Seneca, der freigelassene Sklave Epiktet und der Kaiser Mark Aurel. Für sie war Philosophie keine Theorie, sondern tägliche Übung für ein ruhiges, gerechtes Leben. Die folgenden Übungen stammen aus ihren Schriften und lassen sich ohne Vorwissen umsetzen. Sie ersetzen keine Hilfe in schweren Krisen, können aber den Alltag spürbar leichter machen.",
    lessons: [
      Lektion(
        title: "Morgenvorbereitung",
        kern:
            "Mark Aurel rät, sich am Morgen klarzumachen, dass man heute schwierigen Menschen begegnen wird, und sich darauf innerlich vorzubereiten.",
        erklaerung:
            "Zu Beginn des zweiten Buches seiner Selbstbetrachtungen zählt Mark Aurel auf, wem er heute begegnen könnte: aufdringlichen, undankbaren, unehrlichen Menschen. Er schreibt das nicht aus Bitterkeit. Er will sich daran erinnern, dass diese Menschen aus Unwissen handeln und ihm sein inneres Gleichgewicht nicht nehmen können. Wer morgens mit Schwierigkeiten rechnet, wird tagsüber weniger überrascht. Der Tag fängt bewusst an statt hektisch.",
        schritte: [
          "Nimm dir nach dem Aufwachen zwei Minuten.",
          "Überlege, was heute schwierig werden könnte.",
          "Lege fest, wie du darauf antworten willst.",
          "Erinnere dich: Andere handeln oft aus Not oder Unwissen.",
        ],
        beispiel:
            "Eine Verkäuferin weiß, dass samstags ungeduldige Kunden kommen. Sie nimmt sich morgens vor, freundlich und klar zu bleiben. Als ein Kunde laut wird, ist sie nicht überrascht und bleibt ruhig.",
        uebung: "Bereite morgen früh in zwei Minuten den Tag so vor.",
      ),
      Lektion(
        title: "Was in meiner Macht steht",
        kern:
            "Epiktet beginnt sein Handbüchlein mit der Unterscheidung zwischen dem, was in unserer Macht steht, und dem, was nicht in unserer Macht steht.",
        erklaerung:
            "In unserer Macht sind nach Epiktet unser Urteil, unser Wollen und unser Handeln. Nicht in unserer Macht sind Körper, Besitz, Ruf und das Verhalten anderer. Viel Leid entsteht, wenn wir uns über Dinge aufregen, die wir nicht ändern können. Und viel Kraft geht verloren, wenn wir das nicht tun, was wir ändern könnten. Diese Unterscheidung ist die Grundübung der ganzen Stoa.",
        schritte: [
          "Nimm eine Sorge, die dich gerade beschäftigt.",
          "Zeichne zwei Spalten: in meiner Macht, nicht in meiner Macht.",
          "Sortiere alle Teile der Sorge in die Spalten.",
          "Handle in der ersten Spalte, lass die zweite bewusst los.",
        ],
        beispiel:
            "Ein Mann wartet auf das Ergebnis einer Bewerbung. Die Entscheidung der Firma liegt nicht bei ihm. Bei ihm liegt, sich gut vorzubereiten und weitere Bewerbungen zu schreiben. Das tut er, und das Warten wird leichter.",
        uebung: "Mache heute zu einer Sorge die Zwei-Spalten-Liste.",
      ),
      Lektion(
        title: "Das Schlimmste vorausdenken",
        kern:
            "Seneca empfiehlt, mögliche Unglücke vorher in Gedanken durchzugehen, damit sie einen nicht unvorbereitet treffen.",
        erklaerung:
            "Diese Übung heißt auf Lateinisch praemeditatio malorum, das Vorausdenken der Übel. Es geht nicht darum, sich Angst zu machen oder schwarzzusehen. Es geht darum, ruhig durchzuspielen, was passieren könnte und wie man dann handeln würde. Oft merkt man dabei, dass auch der schlimme Fall zu bewältigen wäre. Das nimmt der Angst einen Teil ihrer Kraft.",
        schritte: [
          "Wähle eine Sache, vor der du dich sorgst.",
          "Stell dir ruhig vor, sie geht schief.",
          "Überlege: Was würde ich dann konkret tun?",
          "Schreibe zwei oder drei Schritte auf.",
          "Lege den Zettel weg und wende dich wieder dem Heute zu.",
        ],
        beispiel:
            "Eine Frau hat Angst, ihren Job zu verlieren. Sie denkt durch: Sie würde sich arbeitslos melden, ihr Netzwerk fragen und ein Jahr von Erspartem leben. Die Angst bleibt, aber sie lähmt nicht mehr.",
        uebung:
            "Denke heute eine Sorge ruhig bis zum Ende durch und schreibe deine Schritte auf.",
        schutz:
            "Wenn dich diese Übung in Grübelschleifen oder Panik bringt, lass sie weg. Sie ist für Alltagssorgen gedacht, nicht für Angststörungen oder Trauma. Dort hilft professionelle Unterstützung besser.",
      ),
      Lektion(
        title: "Der Blick von oben",
        kern:
            "Mark Aurel stellt sich in seinen Notizen immer wieder vor, das menschliche Treiben von hoch oben zu betrachten.",
        erklaerung:
            "Aus großer Höhe sieht man Städte, Felder, Menschen, die arbeiten, streiten, feiern und trauern. Die eigenen Sorgen schrumpfen in diesem Bild auf ihre wahre Größe. Mark Aurel erinnert sich so daran, wie klein und kurz ein einzelnes Leben ist. Das ist nicht abwertend gemeint. Es schenkt Abstand und Gelassenheit, besonders bei Ärger und Kränkung.",
        schritte: [
          "Schließe die Augen und sieh dich in Gedanken an deinem Ort.",
          "Steige langsam höher: über das Haus, die Stadt, das Land.",
          "Sieh die Erde als Kugel im Raum.",
          "Betrachte von dort deine heutige Sorge.",
          "Kehre langsam zurück und öffne die Augen.",
        ],
        beispiel:
            "Ein Mann ärgert sich über eine Bemerkung seines Chefs. Im Blick von oben sieht er Millionen Menschen mit ähnlichen kleinen Kränkungen. Der Ärger verliert an Gewicht.",
        uebung:
            "Mache heute einmal die Reise nach oben, wenn dich etwas ärgert.",
      ),
      Lektion(
        title: "Die Abendrückschau",
        kern:
            "Seneca berichtet, dass er jeden Abend seinen Tag durchgeht und sich fragt, was er gut gemacht hat und was er verbessern kann.",
        erklaerung:
            "In seiner Schrift über den Zorn beschreibt Seneca diese Übung, die er vom Philosophen Sextius übernommen hat. Wenn das Licht gelöscht ist, prüft er den ganzen Tag, ohne sich etwas zu verheimlichen. Er fragt: Welche Schwäche habe ich heute geheilt? Wo bin ich besser geworden? Wichtig ist dabei die Haltung: wie ein freundlicher Lehrer, nicht wie ein strenger Richter.",
        schritte: [
          "Lege dich abends hin oder setz dich ruhig.",
          "Gehe den Tag vom Morgen bis zum Abend in Gedanken durch.",
          "Frage: Was ist mir gut gelungen?",
          "Frage: Was würde ich morgen anders machen?",
          "Schließe mit einem freundlichen Satz an dich selbst.",
        ],
        beispiel:
            "Eine Lehrerin merkt bei der Rückschau, dass sie einen Schüler unfair angefahren hat. Sie nimmt sich vor, ihm morgen ein freundliches Wort zu sagen, und schläft danach ruhiger.",
        uebung: "Mache heute Abend die Rückschau mit den beiden Fragen.",
      ),
      Lektion(
        title: "Freiwilliger Verzicht",
        kern:
            "Seneca rät, sich einige Tage mit wenig Essen und einfacher Kleidung zu begnügen und sich dabei zu fragen, ob das wirklich das ist, was man gefürchtet hat.",
        erklaerung:
            "In einem seiner Briefe an Lucilius beschreibt Seneca diese Übung. Wer ab und zu freiwillig auf Bequemes verzichtet, verliert die Angst davor, es zu verlieren. Er merkt, dass er mit wenig auskommt. Das macht frei und dankbar zugleich. Es geht nicht um Strafe oder Askese um jeden Preis, sondern um ein maßvolles Experiment.",
        schritte: [
          "Wähle eine Bequemlichkeit, etwa Kaffee, Auto, Handy am Abend oder warmes Duschen.",
          "Verzichte für einen Tag bewusst darauf.",
          "Beobachte, was in dir geschieht.",
          "Frage dich am Abend: War es so schlimm, wie ich dachte?",
        ],
        beispiel:
            "Ein Student fährt einen Tag lang mit dem Fahrrad statt mit dem Auto. Es ist anstrengend, aber er merkt, dass er die Sorge um teures Benzin weniger fürchtet, weil er eine Alternative kennt.",
        uebung:
            "Verzichte heute oder morgen bewusst auf eine einzige Bequemlichkeit.",
        schutz:
            "Verzicht auf Essen ist bei Krankheit, Schwangerschaft oder Essstörungen nicht geeignet. Wähle dann einen anderen Verzicht, etwa auf Bildschirmzeit.",
      ),
      Lektion(
        title: "Ärger umdeuten",
        kern:
            "Epiktet lehrt, dass uns nicht die Dinge selbst beunruhigen, sondern unsere Meinungen über die Dinge.",
        erklaerung:
            "Wenn uns jemand beleidigt, ist es nach Epiktet unser eigenes Urteil, das uns verletzt. Der Satz klingt hart, aber er gibt Freiheit. Zwischen dem Ereignis und unserer Reaktion liegt ein kleiner Raum. In diesem Raum können wir prüfen, ob unser Urteil stimmt. Oft ist die Lage weniger schlimm, als der erste Ärger behauptet.",
        schritte: [
          "Wenn Ärger aufsteigt, atme einmal tief aus.",
          "Sage dir: Das ist mein Urteil, nicht die Sache selbst.",
          "Frage: Was ist eigentlich geschehen, ganz nüchtern?",
          "Frage: Welches Urteil wäre gerechter oder hilfreicher?",
        ],
        beispiel:
            "Ein Autofahrer schneidet einen Mann. Sein erstes Urteil: Rücksichtsloser Idiot. Nüchtern betrachtet ist nichts passiert, und vielleicht war der Fahrer in Eile zum Krankenhaus. Der Ärger legt sich schnell.",
        uebung:
            "Prüfe heute einen Ärger mit den beiden Fragen nach dem Geschehen und dem Urteil.",
        schutz:
            "Stoische Ruhe heißt nicht, alles hinzunehmen. Wenn jemand dich wiederholt herabsetzt, ausnutzt oder bedroht, ist dein Ärger ein berechtigtes Warnsignal. Dann geht es darum, ruhig und klar Grenzen zu setzen und dir Hilfe zu holen, nicht darum, das Unrecht wegzudeuten.",
      ),
      Lektion(
        title: "Memento mori",
        kern:
            "Mark Aurel erinnert sich immer wieder daran, dass sein Leben endlich ist, und nutzt das als Ansporn, gut zu handeln.",
        erklaerung:
            "Memento mori heißt auf Lateinisch: Bedenke, dass du sterben wirst. Das klingt düster, ist aber bei den Stoikern ruhig und lebensfreundlich gemeint. Wer weiß, dass seine Zeit begrenzt ist, schiebt Wichtiges nicht endlos auf. Er streitet weniger über Kleinigkeiten und sagt eher, was er fühlt. Die Übung soll nicht Angst machen, sondern das Leben wertvoller.",
        schritte: [
          "Setz dich ruhig hin und atme einige Male tief.",
          "Denke ohne Druck: Meine Zeit ist begrenzt.",
          "Frage dich: Was ist mir wirklich wichtig?",
          "Frage: Was würde ich heute tun, wenn ich das ernst nehme?",
          "Tu eine kleine Sache davon.",
        ],
        beispiel:
            "Eine Frau verschiebt seit Jahren einen Besuch bei ihrer alten Tante. Nach dieser Übung ruft sie an und vereinbart einen Termin für das nächste Wochenende.",
        uebung:
            "Tu heute eine Sache, die du nicht länger aufschieben willst, weil deine Zeit begrenzt ist.",
        schutz:
            "Wenn du gerade trauerst, sehr niedergeschlagen bist oder an den Tod denkst, weil du nicht mehr leben möchtest, lass diese Übung weg. Sprich mit einem vertrauten Menschen oder ruf die Telefonseelsorge unter 0800 1110111 oder 0800 1110222 an, kostenlos und rund um die Uhr.",
      ),
    ],
  ),
  Lehre(
    id: "mystische_meditation",
    world: "energie",
    title: "Mystische Meditation",
    author: "Weltenbibliothek nach den alten Mystikern",
    intro:
        "Mystiker in vielen Kulturen haben einfache Wege beschrieben, still zu werden und nach innen zu lauschen. Hier findest du acht dieser Übungen, aus der christlichen Tradition, aus dem Zen und aus dem frühen Buddhismus. Sie sind schlicht, sicher und brauchen nur wenige Minuten am Tag. Sie versprechen weder Heilung noch Erleuchtung, aber viele Menschen erleben mit ihnen mehr Ruhe und Klarheit. Wenn sich eine Übung schlecht anfühlt, hör auf, das ist kein Versagen.",
    lessons: [
      Lektion(
        title: "Das Herzensgebet",
        kern:
            "Im Herzensgebet der Ostkirche wird ein kurzes Gebet ruhig und immer wieder mit dem Atem verbunden.",
        erklaerung:
            "Das Herzensgebet, auch Jesusgebet, stammt aus dem Hesychasmus, einer Gebetsweise der orthodoxen Mönche, besonders auf dem Berg Athos. Hesychia heißt auf Griechisch Ruhe. Die klassische Form lautet: Herr Jesus Christus, Sohn Gottes, erbarme dich meiner. Bekannt wurde es im Westen durch das Buch Aufrichtige Erzählungen eines russischen Pilgers aus dem 19. Jahrhundert. Wer nicht christlich glaubt, kann ein eigenes kurzes Wort wählen, das ihm heilig oder kostbar ist.",
        schritte: [
          "Setz dich aufrecht und ruhig hin.",
          "Atme natürlich und ohne Zwang.",
          "Sprich beim Einatmen innerlich die erste Hälfte des Gebets.",
          "Sprich beim Ausatmen die zweite Hälfte.",
          "Wiederhole das zehn Minuten lang und kehre sanft zurück, wenn du abschweifst.",
        ],
        beispiel:
            "Eine ältere Frau betet das Herzensgebet jeden Morgen beim Kaffee. Mit der Zeit kommt es ihr auch tagsüber von selbst in den Sinn, etwa beim Warten an der Kasse, und beruhigt sie.",
        uebung:
            "Bete oder sprich heute fünf Minuten lang ein kurzes Wort im Rhythmus des Atems.",
      ),
      Lektion(
        title: "Lectio Divina",
        kern:
            "Die Lectio Divina ist ein langsames, betendes Lesen in vier Stufen: lesen, nachsinnen, antworten und ruhen.",
        erklaerung:
            "Diese Art zu lesen pflegten die Mönche seit dem frühen Mittelalter. Der Kartäuser Guigo II. beschrieb im 12. Jahrhundert die vier Stufen lectio, meditatio, oratio und contemplatio. Es geht nicht darum, viel zu lesen, sondern wenig und tief. Ein einziger Satz kann genügen. Du kannst dafür einen Bibeltext nehmen, einen Vers des Angelus Silesius oder einen anderen Text, der dir viel bedeutet.",
        schritte: [
          "Lesen: Lies einen kurzen Text langsam, am besten zwei Mal.",
          "Nachsinnen: Bleib bei einem Wort oder Satz, der dich anspricht, und wiederhole ihn.",
          "Antworten: Sag in eigenen Worten, was dieser Satz in dir auslöst.",
          "Ruhen: Sitz einige Minuten still, ohne weiter zu denken.",
        ],
        beispiel:
            "Ein Mann liest den Vers von der Rose ohne Warum. Beim Wort ohn bleibt er hängen und merkt, wie sehr er alles mit einem Zweck tut. Danach sitzt er einige Minuten ruhig.",
        uebung:
            "Lies heute einen kurzen Text in den vier Stufen der Lectio Divina.",
      ),
      Lektion(
        title: "Gelassenheit bei Meister Eckhart",
        kern:
            "Meister Eckhart lehrt, sich selbst zu lassen, also den eigenen Eigenwillen loszulassen, damit Gott im Menschen Raum findet.",
        erklaerung:
            "Meister Eckhart war ein Dominikaner, der um 1260 bis 1328 lebte und in Erfurt, Paris, Straßburg und Köln wirkte. Er prägte deutsche Wörter wie Gelassenheit und Abgeschiedenheit. Gelassen ist für ihn, wer nicht an sich und seinen Wünschen klebt. Er sagt sinngemäß: Wo der Mensch von sich selbst ausgeht, da geht Gott ein. Gelassenheit ist keine Gleichgültigkeit, sondern eine offene, wache Ruhe.",
        schritte: [
          "Setz dich ruhig hin und bemerke einen Wunsch, der dich gerade bewegt.",
          "Nimm ihn an, ohne ihn zu verurteilen.",
          "Sag innerlich: Ich lasse ihn, so gut ich kann.",
          "Spüre, wie sich dein Atem dabei verändert.",
          "Bleibe einige Minuten in dieser offenen Ruhe.",
        ],
        beispiel:
            "Eine Frau will unbedingt, dass ihr Sohn einen bestimmten Beruf wählt. In der Übung merkt sie, wie fest sie daran hängt. Sie lässt den Wunsch etwas lockerer und kann ihrem Sohn danach besser zuhören.",
        uebung:
            "Lass heute einen Wunsch bewusst ein wenig los und beobachte, was geschieht.",
      ),
      Lektion(
        title: "Die Wolke des Nichtwissens",
        kern:
            "Ein unbekannter englischer Mystiker des 14. Jahrhunderts rät, Gott nicht mit dem Verstand zu suchen, sondern mit einer schlichten Liebe durch eine Wolke des Nichtwissens hindurch.",
        erklaerung:
            "Das Buch Die Wolke des Nichtwissens wurde in England von einem unbekannten Verfasser geschrieben. Es sagt: Mit Gedanken kann man Gott nicht fassen, aber mit Liebe kann man sich ihm zuwenden. Dafür empfiehlt es ein einziges kurzes Wort wie Gott oder Liebe. Dieses Wort hält man still im Herzen. Wenn Gedanken kommen, legt man sie mit dem Wort sanft unter eine Wolke des Vergessens.",
        schritte: [
          "Wähle ein kurzes Wort, das für dich Liebe oder Gott bedeutet.",
          "Setz dich ruhig hin und schließe die Augen.",
          "Halte das Wort still im Inneren, ohne es zu zerdenken.",
          "Wenn Gedanken kommen, kehre ohne Ärger zum Wort zurück.",
          "Bleibe so zehn Minuten.",
        ],
        beispiel:
            "Ein Lehrer ist abends voller Gedanken über die Schule. Er wählt das Wort Friede und hält es zehn Minuten. Die Gedanken kommen weiter, aber sie haben weniger Griff.",
        uebung: "Halte heute zehn Minuten ein einziges Wort im Herzen.",
      ),
      Lektion(
        title: "Kurzes Zen-Sitzen",
        kern:
            "Im Zen sitzt man aufrecht und still, ohne etwas zu erreichen, und kehrt immer wieder zum Atem und zur Haltung zurück.",
        erklaerung:
            "Zazen heißt Sitzen in Versenkung. Der japanische Meister Dogen lehrte im 13. Jahrhundert das bloße Sitzen, ohne Ziel und ohne Technik. Für Anfänger ist das Zählen der Atemzüge eine bewährte Hilfe. Man zählt beim Ausatmen von eins bis zehn und beginnt dann neu. Verzählen ist normal, man fängt einfach wieder bei eins an.",
        schritte: [
          "Setz dich auf ein Kissen oder auf die vordere Hälfte eines Stuhls.",
          "Richte den Rücken auf, die Hände ruhen im Schoß.",
          "Senke den Blick etwa einen Meter vor dir auf den Boden.",
          "Zähle beim Ausatmen von eins bis zehn, dann wieder von vorn.",
          "Sitze so zehn Minuten, mit Wecker.",
        ],
        beispiel:
            "Eine Studentin kommt anfangs kaum bis drei, ohne abzuschweifen. Nach zwei Wochen gelingen ihr öfter die zehn. Wichtiger ist ihr aber, dass sie ruhiger in den Tag startet.",
        uebung: "Sitze heute zehn Minuten und zähle deine Atemzüge.",
      ),
      Lektion(
        title: "Atembeobachtung",
        kern:
            "In der Achtsamkeit auf den Atem, die schon in frühen buddhistischen Lehrreden beschrieben wird, bemerkt man den Atem, ohne ihn zu verändern.",
        erklaerung:
            "Diese Übung heißt im alten Indien Anapanasati, Achtsamkeit beim Ein- und Ausatmen. Du lenkst den Atem nicht, du schaust ihm nur zu. Du merkst, ob er lang oder kurz ist, ob er in Bauch oder Brust geht. So kommt der Geist zur Ruhe, ohne dass du ihn zwingen musst. Die Übung ist schlicht und überall möglich, auch im Bus oder im Wartezimmer.",
        schritte: [
          "Setz dich bequem hin, Augen offen oder geschlossen.",
          "Spüre, wo du den Atem am deutlichsten wahrnimmst, Nase, Brust oder Bauch.",
          "Beobachte dort jeden Atemzug, ohne ihn zu verändern.",
          "Wenn du abschweifst, bemerke es und kehre freundlich zurück.",
        ],
        beispiel:
            "Ein Mann ist vor einem Arztgespräch nervös. Im Wartezimmer beobachtet er fünf Minuten seinen Atem. Sein Herzschlag beruhigt sich, und er kann im Gespräch klarer fragen.",
        uebung: "Beobachte heute an einem Wartepunkt fünf Minuten deinen Atem.",
        schutz:
            "Manche Menschen werden unruhig, wenn sie auf den Atem achten, etwa bei Asthma, Panik oder nach belastenden Erlebnissen. Dann richte die Aufmerksamkeit lieber auf die Füße am Boden oder auf Geräusche, oder brich die Übung ab.",
      ),
      Lektion(
        title: "Dankbarkeit am Abend",
        kern:
            "Ignatius von Loyola lehrte eine kurze Abendbetrachtung, die mit Dank für den vergangenen Tag beginnt.",
        erklaerung:
            "Ignatius, der Gründer der Jesuiten im 16. Jahrhundert, nannte dies das Gebet der liebenden Aufmerksamkeit, auch Examen genannt. Der erste Schritt ist Dank. Wer abends nach Gutem sucht, findet es fast immer, auch an schweren Tagen. Danach schaut man auf den Tag, ohne zu richten, und blickt auf morgen. Die Übung braucht nur wenige Minuten.",
        schritte: [
          "Werde abends still und atme einige Male ruhig.",
          "Nenne drei Dinge, für die du heute dankbar bist, auch kleine.",
          "Schau auf den Tag: Wo war ich lebendig, wo war ich fern von mir?",
          "Bitte um Kraft oder nimm dir etwas für morgen vor.",
        ],
        beispiel:
            "Eine Mutter hatte einen anstrengenden Tag. Abends findet sie trotzdem drei Dinge: das Lachen ihrer Tochter, ein warmes Essen und eine freundliche Nachbarin. Sie schläft danach leichter ein.",
        uebung: "Schreibe heute Abend drei Dinge auf, für die du dankbar bist.",
      ),
      Lektion(
        title: "Mitgefühl",
        kern:
            "In der Metta-Meditation wünscht man still sich selbst und anderen Menschen Gutes, zuerst sich, dann Nahestehenden, dann Fremden und schließlich allen.",
        erklaerung:
            "Metta ist ein Wort aus der alten indischen Sprache Pali und bedeutet liebende Güte. Die Übung stammt aus dem frühen Buddhismus. Man wiederholt einfache Wünsche wie: Mögest du sicher sein, mögest du gesund sein, mögest du in Frieden leben. Man beginnt bei sich selbst, weil Güte für andere leichter fällt, wenn man sie auch sich gönnt. Später kann man auch schwierige Menschen einschließen, aber erst, wenn es sich stimmig anfühlt.",
        schritte: [
          "Setz dich ruhig hin und lege eine Hand aufs Herz, wenn du magst.",
          "Wünsche dir selbst still: Möge ich sicher sein, gesund sein, in Frieden leben.",
          "Denke an einen lieben Menschen und wünsche ihm dasselbe.",
          "Denke an einen Fremden, etwa die Verkäuferin von heute, und wünsche ihr dasselbe.",
          "Weite den Wunsch zum Schluss auf alle Wesen aus.",
        ],
        beispiel:
            "Ein Mann ist oft hart zu sich selbst. Der erste Wunsch an sich fühlt sich fremd an. Nach einigen Wochen merkt er, dass er auch mit Kollegen geduldiger geworden ist.",
        uebung:
            "Schenke heute drei Menschen still einen guten Wunsch, darunter einem Fremden.",
        schutz:
            "Seriöse Meditation ist frei zugänglich und braucht keinen Meister, der Gehorsam oder viel Geld verlangt. Sei vorsichtig, wenn ein Lehrer dich von Familie und Freunden trennen will, Erleuchtung gegen Bezahlung verspricht oder Kritik verbietet. Und wenn dich eine Übung belastet, brich sie ab. Meditation ersetzt keine ärztliche oder psychotherapeutische Behandlung.",
      ),
    ],
  ),
];
