import 'lehre.dart';

/// Teachings of the world Ursprung: old texts and the wisdom of early peoples.
const List<Lehre> lehrenUrsprung = [
  Lehre(
    id: "tao_te_king",
    world: "ursprung",
    title: "Tao Te King",
    author: "Laotse",
    year: "um 400 v. Chr.",
    textAsset: "assets/bibliothek/tao_te_king.json",
    source: "Übersetzung von Richard Wilhelm (1911), gemeinfrei",
    intro:
        "Das Tao Te King ist ein kurzes Buch aus dem alten China mit 81 Abschnitten. Es wird Laotse zugeschrieben, doch ob er als einzelne Person gelebt hat, ist nicht sicher. Der Text spricht vom Tao, dem Weg, der allem zugrunde liegt und sich nicht in Worte fassen lässt. Er lehrt Ruhe, Maß und ein Handeln, das nicht gegen den Lauf der Dinge kämpft. Viele Gedanken daraus lassen sich direkt im Alltag ausprobieren.",
    lessons: [
      Lektion(
        title: "Wu Wei – Handeln ohne Zwang",
        kern:
            "Wer nicht gegen den Lauf der Dinge drückt, erreicht oft mehr als der, der alles erzwingen will.",
        erklaerung:
            "Wu Wei heißt wörtlich Nicht-Tun. Gemeint ist aber kein Faulenzen. Gemeint ist ein Handeln, das zur Lage passt und keine unnötige Kraft verschwendet. Ein guter Handwerker arbeitet mit der Faser des Holzes, nicht gegen sie. So sollst du auch im Leben spüren, wo etwas von selbst wachsen will. Druck erzeugt oft Gegendruck, Geduld öffnet Wege.",
        schritte: [
          "Bemerke, wo du gerade etwas mit Gewalt erzwingen willst.",
          "Frage dich, was die Lage von selbst nahelegt.",
          "Tu den kleinsten nötigen Schritt und warte dann ab.",
          "Achte darauf, ob sich die Sache danach leichter bewegt.",
        ],
        beispiel:
            "Ein Kollege lehnt deinen Vorschlag ab. Statt ihn zu drängen, lässt du ihm einen Tag Zeit. Am nächsten Morgen kommt er von selbst mit einer Frage dazu.",
        uebung:
            "Such dir heute eine Sache, bei der du drückst, und lass sie für einige Stunden bewusst ruhen.",
      ),
      Lektion(
        title: "Das Weiche besiegt das Harte",
        kern:
            "Wasser ist das Weichste in der Welt, und doch höhlt es den härtesten Stein aus.",
        erklaerung:
            "Das Tao Te King lobt das Weiche und Biegsame. Lebende Pflanzen sind zart und beweglich, tote sind hart und brechen. So ist es auch mit Menschen und Meinungen. Wer starr bleibt, bricht unter Druck. Wer nachgeben kann, ohne sich selbst aufzugeben, bleibt lebendig. Weichheit ist hier keine Schwäche, sondern eine stille Art von Stärke.",
        schritte: [
          "Erkenne, wo du in einem Streit hart geworden bist.",
          "Lockere deine Haltung, ohne dein Anliegen aufzugeben.",
          "Höre zu, bevor du antwortest.",
          "Sprich danach ruhig und klar.",
        ],
        beispiel:
            "Ein Kunde ist laut und wütend. Du bleibst freundlich und fragst nach. Nach wenigen Minuten wird er ruhiger, und ihr findet eine Lösung.",
        uebung:
            "Antworte heute einmal auf Härte mit Ruhe und beobachte, was geschieht.",
        schutz:
            "Weich sein heißt nicht, alles mit sich machen zu lassen. Wenn jemand deine Nachgiebigkeit ausnutzt, darfst du klar Nein sagen.",
      ),
      Lektion(
        title: "Genügsamkeit",
        kern: "Wer weiß, wann er genug hat, der ist reich.",
        erklaerung:
            "Laotse warnt vor der Gier, die nie satt wird. Wer immer mehr will, bleibt innerlich arm, egal wie viel er besitzt. Wer erkennt, was er wirklich braucht, wird frei. Genügsamkeit heißt nicht Verzicht aus Pflicht. Es heißt, das Genug zu spüren und sich daran zu freuen.",
        schritte: [
          "Schreib auf, was du in den letzten Tagen gekauft oder gewollt hast.",
          "Markiere, was du wirklich gebraucht hast.",
          "Überlege, was dich an den übrigen Dingen gereizt hat.",
          "Leg für die nächste Woche eine Sache fest, auf die du verzichtest.",
        ],
        beispiel:
            "Du willst ein neues Handy, obwohl das alte gut läuft. Du wartest einen Monat. Danach ist der Wunsch verschwunden, und das Geld ist noch da.",
        uebung:
            "Nenne heute drei Dinge, von denen du schon genug hast, und sag dir das bewusst.",
        schutz:
            "Werbung arbeitet oft mit dem Gefühl, dass dir etwas fehlt. Wenn du dieses Gefühl bemerkst, frage dich, wer daran verdient.",
      ),
      Lektion(
        title: "Die Leere nutzen",
        kern:
            "Ein Krug ist nützlich wegen seiner Leere, ein Raum wegen des Platzes zwischen den Wänden.",
        erklaerung:
            "Das Tao Te King zeigt mit einfachen Bildern, dass das Leere wertvoll ist. Ein Rad dreht sich um die leere Nabe. Ein Gefäß kann nur füllen, weil es innen hohl ist. So braucht auch dein Tag freie Zeit, und dein Kopf braucht Pausen. Wer alles vollstopft, hat keinen Platz mehr für Neues.",
        schritte: [
          "Sieh dir deinen Kalender für morgen an.",
          "Streiche eine Sache, die nicht wirklich nötig ist.",
          "Lass die frei gewordene Zeit bewusst leer.",
          "Achte darauf, was dir in dieser Zeit einfällt.",
        ],
        beispiel:
            "Eine Frau räumt eine Ecke ihrer Wohnung komplett leer. Der Raum wirkt plötzlich ruhiger. Dort liest sie nun jeden Abend zehn Minuten.",
        uebung:
            "Plane heute 15 Minuten ohne Handy, ohne Musik und ohne Aufgabe ein.",
      ),
      Lektion(
        title: "Führen ohne Zwang",
        kern:
            "Der beste Führer ist der, von dem die Leute am Ende sagen: Das haben wir selbst geschafft.",
        erklaerung:
            "Laotse beschreibt gute Herrscher als still und zurückhaltend. Sie greifen wenig ein und lassen den Menschen Raum. Schlechte Herrscher werden gefürchtet oder verachtet. Diese Lehre gilt auch für Eltern, Lehrer und Teamleiter. Wer gut führt, stärkt die anderen, statt sich selbst in den Mittelpunkt zu stellen.",
        schritte: [
          "Gib eine Aufgabe ab und erkläre nur das Ziel.",
          "Lass den anderen den Weg selbst finden.",
          "Sei erreichbar, aber misch dich nicht ständig ein.",
          "Lobe am Ende die Leistung der anderen, nicht deine.",
        ],
        beispiel:
            "Eine Trainerin lässt ihr Team die Taktik selbst besprechen. Sie stellt nur Fragen. Die Spieler fühlen sich verantwortlich und spielen engagierter.",
        uebung:
            "Überlass heute jemandem eine Entscheidung, die du sonst selbst triffst.",
      ),
      Lektion(
        title: "Gegensätze gehören zusammen",
        kern:
            "Schwer und leicht, lang und kurz, hoch und tief bestehen nur durcheinander.",
        erklaerung:
            "Das Tao Te King sagt, dass Gegensätze einander brauchen. Ohne Dunkel gäbe es kein Licht, ohne Schwer kein Leicht. Wer nur das Schöne will, erzeugt dadurch schon das Hässliche. Diese Sicht macht gelassener. Gute und schwere Zeiten wechseln sich ab, und beide gehören zum Ganzen.",
        schritte: [
          "Denk an etwas, das dich gerade stört.",
          "Frag dich, welches Gegenteil es dir sichtbar macht.",
          "Schreib auf, was du ohne diese Erfahrung nicht wüsstest.",
        ],
        beispiel:
            "Nach einer langen Krankheit merkt ein Mann, wie gut sich ein einfacher Spaziergang anfühlt. Vorher war ihm das gar nicht aufgefallen.",
        uebung:
            "Finde heute zu einem Ärger des Tages das Gute, das er dir zeigt.",
      ),
      Lektion(
        title: "Bescheidenheit",
        kern:
            "Wer sich selbst nicht herausstellt, wird gerade dadurch gesehen.",
        erklaerung:
            "Laotse rät, nicht zu prahlen und sich nicht über andere zu stellen. Wer sich groß macht, fordert Widerstand heraus. Wer zurücktritt, gewinnt Vertrauen. Bescheidenheit heißt nicht, sich klein zu reden. Es heißt, die eigene Arbeit sprechen zu lassen.",
        schritte: [
          "Achte in Gesprächen darauf, wie oft du von dir erzählst.",
          "Stell stattdessen eine Frage an dein Gegenüber.",
          "Nimm Lob an, ohne es aufzublasen.",
        ],
        beispiel:
            "Ein Handwerker redet nicht viel über sein Können. Seine Arbeit ist sauber und pünktlich. Die Kunden empfehlen ihn von selbst weiter.",
        uebung:
            "Erzähl heute in einem Gespräch weniger von dir und frag mehr nach.",
      ),
      Lektion(
        title: "Wie Wasser sein",
        kern:
            "Das höchste Gute ist wie das Wasser: Es nützt allen Dingen und streitet nicht.",
        erklaerung:
            "Wasser ist im Tao Te King ein Vorbild. Es fließt an die tiefsten Stellen, die andere meiden. Es nimmt jede Form an und bleibt doch es selbst. Es gibt Leben, ohne etwas dafür zu verlangen. Wer wie Wasser ist, dient, ohne sich aufzudrängen, und findet immer einen Weg.",
        schritte: [
          "Überlege, wo du heute anderen nützen kannst.",
          "Tu es still, ohne Dank zu erwarten.",
          "Wenn ein Weg versperrt ist, such ruhig einen anderen.",
        ],
        beispiel:
            "Eine Nachbarin bringt älteren Leuten im Haus die Post hoch. Sie redet nicht darüber. Mit der Zeit hält das ganze Haus mehr zusammen.",
        uebung:
            "Tu heute jemandem etwas Gutes, ohne dass er weiß, dass es von dir kommt.",
      ),
      Lektion(
        title: "Schritt für Schritt",
        kern:
            "Auch eine Reise von tausend Meilen beginnt mit dem Boden unter deinen Füßen.",
        erklaerung:
            "Laotse erinnert daran, dass große Dinge aus kleinen entstehen. Ein großer Baum wächst aus einem winzigen Keim. Ein hoher Turm beginnt mit einer Schicht Erde. Wer das Große sofort will, verliert den Mut. Wer beim Kleinen anfängt und dranbleibt, kommt an.",
        schritte: [
          "Wähle ein Ziel, das dir zu groß vorkommt.",
          "Zerlege es in sehr kleine Schritte.",
          "Mach heute nur den ersten davon.",
          "Hake ihn ab und plane den nächsten für morgen.",
        ],
        beispiel:
            "Jemand will eine Sprache lernen. Er beginnt mit fünf Wörtern am Tag. Nach einem Jahr kann er einfache Gespräche führen.",
        uebung:
            "Mach heute den allerersten kleinen Schritt für etwas, das du lange aufgeschoben hast.",
      ),
      Lektion(
        title: "Rückkehr zur Wurzel",
        kern:
            "Alle Dinge wachsen empor und kehren dann zu ihrer Wurzel zurück, und diese Rückkehr ist Ruhe.",
        erklaerung:
            "Das Tao Te King sieht das Leben als Kreislauf. Pflanzen wachsen, blühen und gehen zurück in die Erde. Auch der Mensch braucht Zeiten der Rückkehr zu sich selbst. In der Stille findet er, was wirklich wichtig ist. Wer das ständige Kommen und Gehen versteht, wird gelassener.",
        schritte: [
          "Setz dich an einen ruhigen Ort.",
          "Atme einige Minuten langsam ein und aus.",
          "Lass Gedanken kommen und wieder gehen.",
          "Frag dich am Ende, was dir heute wirklich wichtig ist.",
        ],
        beispiel:
            "Nach einer hektischen Woche geht eine Frau allein in den Wald. Sie sitzt eine Stunde still unter einem Baum. Danach weiß sie wieder, welche Aufgabe zuerst kommt.",
        uebung:
            "Setz dich heute zehn Minuten still hin und tu nichts außer atmen.",
      ),
    ],
  ),
  Lehre(
    id: "gilgamesch",
    world: "ursprung",
    title: "Das Gilgamesch-Epos",
    author: "Unbekannt, Mesopotamien",
    year: "um 1200 v. Chr., ältere Teile früher",
    textAsset: "assets/bibliothek/gilgamesch.json",
    source: "Alte deutsche Übersetzung, gemeinfrei",
    intro:
        "Das Gilgamesch-Epos ist eine der ältesten erhaltenen Dichtungen der Welt. Es erzählt von Gilgamesch, dem König der Stadt Uruk im heutigen Irak. Einzelne sumerische Lieder über ihn sind über 4000 Jahre alt, die bekannteste Fassung auf zwölf Tontafeln stammt aus der Zeit um 1200 v. Chr. Gilgamesch hat vermutlich als König gelebt, doch die Abenteuer sind Sage. Im Kern geht es um Freundschaft, Trauer, die Angst vor dem Tod und die Frage, was vom Leben bleibt.",
    lessons: [
      Lektion(
        title: "Gilgamesch und Enkidu",
        kern:
            "Die Götter schaffen dem übermächtigen König ein Gegenüber, das ihm gewachsen ist.",
        erklaerung:
            "Zu Beginn ist Gilgamesch ein starker, aber rücksichtsloser Herrscher. Er heißt zu zwei Dritteln Gott und zu einem Drittel Mensch. Die Bewohner von Uruk klagen über ihn bei den Göttern. Die Göttin Aruru formt daraufhin aus Lehm den wilden Enkidu, der mit den Tieren lebt. Durch die Begegnung mit der Priesterin Schamchat lernt Enkidu das Leben der Menschen kennen. Dann zieht er nach Uruk, um Gilgamesch herauszufordern.",
        schritte: [
          "Denk an einen Menschen, der dir offen widerspricht.",
          "Überlege, was du durch ihn schon gelernt hast.",
          "Sieh Widerstand als mögliche Chance, nicht nur als Störung.",
        ],
        beispiel:
            "Ein junger Chef hört nur auf sich selbst. Eine neue Kollegin sagt ihm klar ihre Meinung. Zuerst ärgert er sich, später ist sie seine wichtigste Ratgeberin.",
        uebung:
            "Frag heute bewusst jemanden nach seiner ehrlichen Kritik an dir.",
      ),
      Lektion(
        title: "Freundschaft",
        kern:
            "Aus einem Kampf zweier Gleichstarker wird eine Freundschaft, die beide verändert.",
        erklaerung:
            "Gilgamesch und Enkidu ringen miteinander, und keiner kann den anderen wirklich besiegen. Danach umarmen sie sich und werden Freunde. Von nun an ist Gilgamesch nicht mehr allein in seiner Größe. Die Freundschaft macht ihn menschlicher. Das Epos zeigt, dass echte Freunde einander ebenbürtig sind und sich gegenseitig fordern.",
        schritte: [
          "Denk an einen Freund, der dich herausfordert.",
          "Sag ihm, was du an ihm schätzt.",
          "Plane etwas, das ihr gemeinsam angeht.",
        ],
        beispiel:
            "Zwei Läufer sind im Verein Rivalen. Irgendwann trainieren sie zusammen. Beide werden schneller als je zuvor.",
        uebung:
            "Melde dich heute bei einem Freund, mit dem du lange nicht gesprochen hast.",
      ),
      Lektion(
        title: "Humbaba im Zedernwald",
        kern:
            "Die Freunde ziehen aus, um Ruhm zu gewinnen, und töten den Wächter des Waldes.",
        erklaerung:
            "Gilgamesch will sich einen bleibenden Namen machen. Mit Enkidu zieht er in den fernen Zedernwald. Dort wacht das Ungeheuer Humbaba, das der Gott Enlil eingesetzt hat. Die Freunde besiegen Humbaba, obwohl er um sein Leben bittet, und fällen die Zedern. Der Sieg bringt Ruhm, aber er hat auch Folgen. Das Epos lässt offen, ob dieser Ruhm den Preis wert war.",
        schritte: [
          "Denk an ein Ziel, das du vor allem für Anerkennung verfolgst.",
          "Frag dich, wem oder was dieses Ziel schaden könnte.",
          "Entscheide, ob du es so weiterverfolgen willst.",
        ],
        beispiel:
            "Ein Unternehmer will die größte Firma der Stadt bauen. Er übergeht dabei viele Menschen. Am Ende hat er Erfolg, aber kaum noch Vertraute.",
        uebung:
            "Schreib heute auf, wofür du gern bekannt sein möchtest und warum.",
      ),
      Lektion(
        title: "Ischtar und der Himmelsstier",
        kern:
            "Wer eine mächtige Göttin zurückweist, zieht ihren Zorn auf sich.",
        erklaerung:
            "Nach dem Sieg bietet die Göttin Ischtar Gilgamesch an, ihr Gemahl zu werden. Gilgamesch lehnt ab und hält ihr vor, wie schlecht es ihren früheren Geliebten ergangen ist. Gekränkt bittet Ischtar ihren Vater Anu um den Himmelsstier. Der Stier wütet in Uruk, doch Gilgamesch und Enkidu töten ihn. Enkidu beleidigt die Göttin danach noch. Die Götter beschließen nun, dass einer der beiden sterben muss.",
        schritte: [
          "Erinnere dich an einen Moment, in dem du jemanden verletzt hast.",
          "Überlege, ob es nötig war, noch nachzulegen.",
          "Nimm dir vor, Grenzen zu setzen, ohne zu demütigen.",
        ],
        beispiel:
            "Jemand lehnt ein Angebot zu Recht ab. Doch er macht sich danach öffentlich darüber lustig. Aus einer kleinen Absage wird ein langer Streit.",
        uebung:
            "Sag heute ein Nein, das klar ist und trotzdem freundlich bleibt.",
      ),
      Lektion(
        title: "Der Tod Enkidus",
        kern:
            "Enkidu wird krank und stirbt, und Gilgamesch begreift zum ersten Mal, dass auch er sterben wird.",
        erklaerung:
            "Enkidu träumt von der Unterwelt und wird schwer krank. Nach vielen Tagen stirbt er. Gilgamesch trauert maßlos. Er will den Freund nicht begraben, bis er die Wahrheit nicht mehr leugnen kann. Diese Trauer ist einer der ältesten Texte über den Verlust eines geliebten Menschen. Sie zeigt, dass Trauer Zeit braucht und kein Zeichen von Schwäche ist.",
        schritte: [
          "Erlaube dir, an einen Verlust in deinem Leben zu denken.",
          "Nimm wahr, welche Gefühle dabei kommen.",
          "Sprich mit einem vertrauten Menschen darüber oder schreib es auf.",
          "Hol dir Hilfe, wenn die Trauer dich lange lähmt.",
        ],
        beispiel:
            "Ein Mann verliert seinen besten Freund. Monate später spricht er zum ersten Mal mit dessen Schwester darüber. Danach fühlt er sich etwas leichter.",
        uebung:
            "Denk heute an einen Menschen, den du verloren hast, und erinnere dich an etwas Gutes mit ihm.",
        schutz:
            "Wenn Trauer dich über lange Zeit nicht mehr schlafen oder essen lässt, wende dich an eine Ärztin, einen Arzt oder eine Beratungsstelle.",
      ),
      Lektion(
        title: "Die Suche nach Unsterblichkeit",
        kern:
            "Aus Angst vor dem Tod verlässt Gilgamesch seine Stadt und sucht das ewige Leben.",
        erklaerung:
            "Gilgamesch wandert in Tierfellen durch die Wildnis. Er geht durch einen dunklen Berggang, den Skorpionmenschen bewachen. Die Schankwirtin Siduri rät ihm, das Leben zu genießen, zu essen, zu feiern und seine Familie zu lieben. Doch Gilgamesch zieht weiter. Mit dem Fährmann Urschanabi überquert er die Wasser des Todes. Er will Utnapischtim finden, den einzigen Menschen, dem die Götter ewiges Leben schenkten.",
        schritte: [
          "Frag dich, wovor du in deinem Leben davonläufst.",
          "Überlege, was dir Menschen in deiner Nähe raten würden.",
          "Wähle eine Sache, die du heute schon genießen kannst.",
        ],
        beispiel:
            "Eine Frau arbeitet jahrelang nur für die Zukunft. Eine Freundin erinnert sie an die Gegenwart. Sie nimmt sich wieder Zeit für ihre Kinder.",
        uebung:
            "Mach heute etwas, das dich einfach freut, so wie Siduri es Gilgamesch rät.",
      ),
      Lektion(
        title: "Utnapischtim und die Sintflut",
        kern:
            "Utnapischtim erzählt, wie ein Gott ihn vor der großen Flut warnte und er ein Schiff baute.",
        erklaerung:
            "Auf der elften Tafel berichtet Utnapischtim von einer Flut, die die Götter schickten. Der Gott Ea warnt ihn heimlich. Er baut ein großes Schiff und nimmt seine Familie, Handwerker und Tiere mit. Als das Wasser sinkt, strandet das Schiff auf einem Berg, und er lässt eine Taube, eine Schwalbe und einen Raben fliegen. Diese Erzählung ähnelt der Geschichte von Noah in der Bibel stark. Forscher gehen meist davon aus, dass beide aus einer gemeinsamen alten Überlieferung des Vorderen Orients schöpfen. Ein Beleg für eine einzige weltweite Flut ist das nicht, wohl aber für schwere Überschwemmungen in Mesopotamien, die sich ins Gedächtnis gruben.",
        schritte: [
          "Lies die Flutgeschichte auf Tafel elf in Ruhe.",
          "Vergleiche sie mit der Erzählung von Noah im ersten Buch Mose.",
          "Notiere Gemeinsamkeiten und Unterschiede.",
          "Überlege, warum Menschen solche Geschichten weitergeben.",
        ],
        beispiel:
            "Der Engländer George Smith entzifferte 1872 diese Tafel im Britischen Museum. Die Ähnlichkeit zur Bibel sorgte damals für großes Aufsehen. Seitdem wird über die Verbindung beider Texte geforscht.",
        uebung:
            "Schreib heute drei Gemeinsamkeiten zwischen Utnapischtim und Noah auf.",
      ),
      Lektion(
        title: "Rückkehr nach Uruk",
        kern:
            "Gilgamesch findet die Unsterblichkeit nicht, aber er kehrt heim und sieht sein Werk mit neuen Augen.",
        erklaerung:
            "Utnapischtim stellt Gilgamesch auf die Probe: Er soll sechs Tage und sieben Nächte wach bleiben. Gilgamesch schläft sofort ein. Danach erfährt er von einer Pflanze, die jung macht, und holt sie vom Grund des Wassers. Doch auf dem Heimweg frisst eine Schlange die Pflanze, häutet sich und verschwindet. Gilgamesch kehrt mit leeren Händen nach Uruk zurück. Dort zeigt er Urschanabi die großen Mauern der Stadt. Was bleibt, ist nicht ewiges Leben, sondern das, was ein Mensch für andere aufbaut.",
        schritte: [
          "Überlege, was du aufbaust, das auch nach dir bleibt.",
          "Das kann eine Familie, ein Werk oder eine gute Tat sein.",
          "Wähle eine Sache, die du daran heute pflegst.",
        ],
        beispiel:
            "Ein alter Gärtner pflanzt Bäume, deren Schatten er nie genießen wird. Er tut es für die Kinder im Dorf. Jahrzehnte später sitzen dort Familien.",
        uebung:
            "Tu heute eine kleine Sache, die über diesen Tag hinaus Gutes bewirkt.",
      ),
    ],
  ),
  Lehre(
    id: "platon_atlantis",
    world: "ursprung",
    title: "Atlantis (Timaios und Kritias)",
    author: "Platon",
    year: "um 360 v. Chr.",
    textAsset: "assets/bibliothek/platon_atlantis.json",
    source: "Alte deutsche Übersetzung, gemeinfrei",
    intro:
        "Die Erzählung von Atlantis stammt aus zwei Dialogen des griechischen Philosophen Platon, dem Timaios und dem Kritias. Platon ist die einzige Quelle, alle späteren Berichte gehen auf ihn zurück. Er beschreibt eine mächtige Inselmacht, die durch Hochmut zerfällt und im Meer versinkt. Ob Atlantis je existiert hat, ist nicht belegt. Die meisten Forscher sehen darin eine Lehrgeschichte über Maß, Gerechtigkeit und den Zerfall von Kulturen.",
    lessons: [
      Lektion(
        title: "Solon und die ägyptischen Priester",
        kern:
            "Ein alter Priester sagt Solon, die Griechen seien wie Kinder, weil sie ihre eigene Vergangenheit vergessen hätten.",
        erklaerung:
            "Platon lässt die Geschichte über viele Stationen weitergegeben werden. Der Athener Gesetzgeber Solon soll sie in der ägyptischen Stadt Sais von Priestern gehört haben. Diese erklären ihm, dass Fluten und Brände immer wieder Völker auslöschen. Nur in Ägypten seien die alten Aufzeichnungen erhalten. Über Verwandte gelangt die Erzählung zu Kritias, der sie im Dialog vorträgt. Diese lange Kette von Erzählern ist typisch für Platon und macht die Herkunft absichtlich schwer überprüfbar.",
        schritte: [
          "Lies den Anfang des Timaios mit Solons Besuch in Sais.",
          "Zähle, über wie viele Personen die Geschichte weitergegeben wird.",
          "Überlege, was das für ihre Glaubwürdigkeit bedeutet.",
        ],
        beispiel:
            "Auch heute hört man Geschichten, die ein Bekannter von einem Bekannten gehört hat. Je länger die Kette, desto mehr verändert sich der Inhalt. Platon nutzt diese Wirkung bewusst.",
        uebung:
            "Prüfe heute bei einer Nachricht, die du hörst, woher sie ursprünglich stammt.",
        schutz:
            "Wenn jemand sagt, eine Quelle sei uralt und geheim, aber nichts davon überprüfbar ist, bleib vorsichtig.",
      ),
      Lektion(
        title: "Das Ur-Athen",
        kern:
            "Platon beschreibt ein frühes Athen, das maßvoll, gerecht und gut geordnet lebt.",
        erklaerung:
            "Bevor Platon Atlantis schildert, beschreibt er ein Athen vor 9000 Jahren. Dort leben Krieger und Handwerker getrennt, alles ist einfach und gerecht verteilt. Die Krieger besitzen kein Gold und kein Silber. Dieses Bild ähnelt stark dem idealen Staat aus Platons Werk Politeia. Das Ur-Athen ist das Gegenbild zu Atlantis. Es zeigt, wie Platon sich eine gute Gemeinschaft vorstellt.",
        schritte: [
          "Lies die Beschreibung des Ur-Athen im Kritias.",
          "Notiere, welche Werte dort wichtig sind.",
          "Vergleiche sie mit dem Leben in deiner eigenen Umgebung.",
        ],
        beispiel:
            "In vielen Gemeinschaften gilt: Wer Verantwortung trägt, soll sich nicht bereichern. Platon formuliert diesen Gedanken schon vor über 2300 Jahren.",
        uebung:
            "Schreib heute auf, welche drei Werte eine gute Gemeinschaft für dich braucht.",
      ),
      Lektion(
        title: "Der Aufbau von Atlantis",
        kern:
            "Atlantis ist eine reiche Insel jenseits der Säulen des Herakles, mit Ringen aus Land und Wasser.",
        erklaerung:
            "Nach Platon erhielt der Gott Poseidon die Insel Atlantis. Er lebte dort mit Kleito, und ihre zehn Söhne wurden Könige, der erste hieß Atlas. Die Hauptstadt lag in der Mitte von Ringen aus Land und Wasser, verbunden durch Brücken und Kanäle. Es gab Tempel, Häfen und ein Metall namens Oreichalkos. Die Könige lebten nach Gesetzen, die auf einer Säule standen. Die Insel lag westlich der Säulen des Herakles, also jenseits der Straße von Gibraltar.",
        schritte: [
          "Zeichne nach Platons Beschreibung den Plan der Hauptstadt.",
          "Markiere Ringe, Kanäle und den Tempel in der Mitte.",
          "Überlege, welche Teile realistisch wirken und welche nicht.",
        ],
        beispiel:
            "Platon nennt genaue Maße und Zahlen. Das lässt die Erzählung sehr echt wirken. Doch genaue Zahlen allein beweisen nicht, dass etwas existiert hat.",
        uebung:
            "Zeichne heute eine einfache Skizze der Hauptstadt von Atlantis.",
      ),
      Lektion(
        title: "Verfall durch Hochmut",
        kern:
            "Solange der göttliche Anteil in den Königen stark war, lebten sie maßvoll, danach wurden sie gierig.",
        erklaerung:
            "Platon schreibt, die Könige von Atlantis hätten lange Zeit Reichtum gering geschätzt. Sie achteten auf Tugend und Freundschaft. Mit der Zeit mischte sich ihr göttliches Erbe immer mehr mit Menschlichem. Sie wurden gierig nach Macht und Besitz. Von außen wirkten sie prächtig, innerlich waren sie verdorben. Zeus beschließt, sie zu bestrafen, doch genau hier bricht der Kritias ab.",
        schritte: [
          "Denk an eine Gruppe oder Firma, die mit gutem Willen begann.",
          "Überlege, wann und wodurch sich das geändert hat.",
          "Frag dich, wie man so einen Verfall früh bemerken kann.",
        ],
        beispiel:
            "Ein kleiner Verein wächst und wird reich. Plötzlich geht es mehr um Posten als um die Sache. Viele alte Mitglieder ziehen sich still zurück.",
        uebung:
            "Prüfe heute ehrlich, wo du selbst mehr willst, als du brauchst.",
      ),
      Lektion(
        title: "Der Untergang",
        kern:
            "An einem einzigen schlimmen Tag und in einer Nacht versank Atlantis im Meer.",
        erklaerung:
            "Im Timaios erzählt Platon, Atlantis habe große Teile Europas und Afrikas angegriffen. Das Ur-Athen stellte sich dem entgegen und siegte. Danach kamen gewaltige Erdbeben und Fluten. Das Heer der Athener wurde von der Erde verschlungen, und Atlantis versank im Meer. Das Meer dort sei seitdem schwer befahrbar wegen Schlamm. So endet eine Macht, die sich über alle anderen stellen wollte.",
        schritte: [
          "Lies die Stelle über den Untergang im Timaios.",
          "Überlege, warum Platon beide Städte untergehen lässt.",
          "Frag dich, was die Geschichte über Macht aussagt.",
        ],
        beispiel:
            "Viele Reiche der Geschichte sind nach großem Aufstieg schnell zerfallen. Platon verdichtet diese Erfahrung zu einem einzigen Bild.",
        uebung:
            "Nenne heute ein historisches Reich, das an Überdehnung zerbrach.",
      ),
      Lektion(
        title: "Platons Absicht",
        kern:
            "Platon nutzt Atlantis, um zu zeigen, wie ein guter Staat gegen einen hochmütigen besteht.",
        erklaerung:
            "Der Timaios beginnt mit einem Gespräch über den idealen Staat. Sokrates wünscht sich, diesen Staat einmal in Bewegung zu sehen. Kritias antwortet mit der Atlantis-Geschichte. Damit ist sie in ein philosophisches Gespräch eingebettet. Platon verwendet auch an anderen Stellen erfundene Mythen, um Gedanken anschaulich zu machen. Vieles spricht dafür, dass Atlantis ein solches Lehrbild ist.",
        schritte: [
          "Lies den Anfang des Timaios über den idealen Staat.",
          "Achte darauf, wie die Atlantis-Geschichte damit verknüpft wird.",
          "Formuliere in einem Satz, was Platon damit lehren will.",
        ],
        beispiel:
            "Auch Fabeln erzählen von sprechenden Tieren, um etwas über Menschen zu sagen. Niemand glaubt, dass der Fuchs wirklich spricht. Trotzdem ist die Lehre wahr.",
        uebung:
            "Schreib heute in eigenen Worten auf, was Atlantis dir über Maß lehrt.",
      ),
      Lektion(
        title: "Was die Forschung sagt",
        kern:
            "Es gibt keinen archäologischen Beleg für Atlantis, aber viele Theorien.",
        erklaerung:
            "Außer Platon berichtet keine ältere Quelle von Atlantis. Ausgrabungen haben bisher keine passende versunkene Großmacht gefunden. Die meisten Forscher halten Atlantis daher für eine Lehrgeschichte Platons. Eine bekannte Theorie verbindet die Sage mit dem Vulkanausbruch auf Thera, dem heutigen Santorin, um 1600 v. Chr. Dieser Ausbruch schadete der minoischen Kultur auf Kreta schwer. Doch auch das ist eine Theorie und kein Beweis, denn Ort, Zeit und Größe passen nicht zu Platons Angaben.",
        schritte: [
          "Trenne beim Lesen über Atlantis klar zwischen Quelle und Vermutung.",
          "Frag bei jeder Theorie: Welche Funde stützen sie?",
          "Achte darauf, ob jemand mit Atlantis Geld verdienen will.",
        ],
        beispiel:
            "Immer wieder melden Medien, Atlantis sei gefunden worden. Bisher hat sich keine dieser Meldungen bestätigt. Oft waren es natürliche Felsformen oder Verwechslungen.",
        uebung:
            "Such heute eine Atlantis-Behauptung und prüfe, welche Belege genannt werden.",
        schutz:
            "Wer behauptet, Atlantis sei sicher bewiesen, verschweigt meist die Gegenargumente. Frag nach überprüfbaren Funden.",
      ),
    ],
  ),
  Lehre(
    id: "upanishaden",
    world: "ursprung",
    title: "Die Upanishaden",
    author: "Unbekannt, altes Indien",
    year: "um 800 bis 200 v. Chr.",
    textAsset: "assets/bibliothek/upanishaden.json",
    source: "Übersetzung von Paul Deussen, gemeinfrei",
    intro:
        "Die Upanishaden sind alte indische Texte, die den Abschluss der Veden bilden. Sie entstanden über viele Jahrhunderte und haben keine einzelnen bekannten Verfasser. In Gesprächen zwischen Lehrern und Schülern fragen sie nach dem Wesen des Selbst und der Welt. Ihr Kerngedanke ist, dass das innerste Selbst und der Grund aller Dinge eins sind. Paul Deussen hat 1897 sechzig Upanishaden ins Deutsche übertragen.",
    lessons: [
      Lektion(
        title: "Atman und Brahman",
        kern:
            "Das innerste Selbst des Menschen, Atman, ist eins mit dem Grund der Welt, Brahman.",
        erklaerung:
            "Brahman ist in den Upanishaden das, was allem zugrunde liegt. Atman ist das tiefste Selbst in jedem Wesen. Die Upanishaden lehren, dass beide nicht getrennt sind. Wer sich selbst wirklich erkennt, erkennt auch den Grund aller Dinge. Diese Einsicht soll nicht nur gedacht, sondern erfahren werden. Sie ist die Mitte der späteren Lehre des Vedanta.",
        schritte: [
          "Setz dich ruhig hin und schließ die Augen.",
          "Frag dich: Wer bemerkt gerade meine Gedanken?",
          "Bleib einige Minuten bei dieser Frage, ohne eine Antwort zu erzwingen.",
        ],
        beispiel:
            "Eine Welle im Meer hat eine eigene Form. Doch sie besteht ganz aus Meerwasser. So beschreiben viele Lehrer das Verhältnis von Atman und Brahman.",
        uebung:
            "Nimm dir heute fünf Minuten und beobachte deine Gedanken wie ein stiller Zeuge.",
      ),
      Lektion(
        title: "Das bist du",
        kern:
            "„Tat tvam asi“ – das bist du, sagt der Vater zu seinem Sohn in der Chandogya-Upanishad.",
        erklaerung:
            "In der Chandogya-Upanishad belehrt Uddalaka seinen Sohn Shvetaketu. Er lässt ihn Salz in Wasser auflösen. Das Salz ist nicht mehr zu sehen, aber überall zu schmecken. So, sagt der Vater, ist das Feine in allem, und das bist du. Er wiederholt diesen Satz mehrmals mit anderen Bildern, etwa dem winzigen Kern einer Feige. Der Satz gehört zu den bekanntesten Worten der indischen Philosophie.",
        schritte: [
          "Löse etwas Salz in einem Glas Wasser auf.",
          "Probiere das Wasser oben, in der Mitte und unten.",
          "Denk dabei an das Bild aus der Upanishad.",
        ],
        beispiel:
            "Wer andere als Teil desselben Ganzen sieht, behandelt sie anders. Viele Menschen werden dadurch geduldiger und mitfühlender.",
        uebung:
            "Sag dir heute bei einem Menschen, der dich stört, still: Auch er gehört zum selben Ganzen.",
      ),
      Lektion(
        title: "Neti neti – nicht dies, nicht das",
        kern:
            "Das Höchste lässt sich nur beschreiben, indem man sagt, was es nicht ist: „neti neti“.",
        erklaerung:
            "In der Brihadaranyaka-Upanishad lehrt der Weise Yajnavalkya diesen Weg. Jede Beschreibung des Selbst wäre zu klein. Darum sagt er: nicht dies, nicht das. Du bist nicht nur dein Körper, nicht nur deine Gedanken, nicht nur deine Gefühle. Was übrig bleibt, wenn man alles Äußere abzieht, ist das, worauf die Upanishaden hinweisen.",
        schritte: [
          "Setz dich ruhig hin.",
          "Nimm deinen Körper wahr und sag innerlich: Das ist nicht alles, was ich bin.",
          "Mach dasselbe mit Gedanken und Gefühlen.",
          "Bleib danach still bei dem, was bemerkt.",
        ],
        beispiel:
            "Jemand sieht sich nur als seinen Beruf. Als er die Stelle verliert, bricht für ihn alles zusammen. Die Übung hilft, sich nicht nur über eine Rolle zu bestimmen.",
        uebung:
            "Schreib heute fünf Rollen auf, die du hast, und dahinter jeweils: nicht nur das.",
      ),
      Lektion(
        title: "Die drei Zustände und Turiya",
        kern:
            "Neben Wachen, Träumen und Tiefschlaf beschreibt die Mandukya-Upanishad einen vierten Zustand, Turiya.",
        erklaerung:
            "Die kurze Mandukya-Upanishad teilt das Bewusstsein in vier Stufen. Im Wachen erleben wir die äußere Welt. Im Traum erleben wir innere Bilder. Im Tiefschlaf ist weder Welt noch Bild da. Turiya, das Vierte, ist kein weiterer Zustand neben diesen, sondern das, was in allen dreien gegenwärtig ist. Die Upanishad nennt es ruhig, friedlich und ohne Zweites.",
        schritte: [
          "Achte heute Abend beim Einschlafen auf den Übergang.",
          "Bemerke morgens nach dem Aufwachen, was vom Traum noch da ist.",
          "Frag dich, was in allen drei Zuständen gleich geblieben ist.",
        ],
        beispiel:
            "Viele Menschen merken nach einem tiefen Schlaf: Ich habe gut geschlafen. Etwas in ihnen war also da, auch wenn sie nichts erlebt haben.",
        uebung:
            "Schreib morgen früh direkt nach dem Aufwachen auf, was du erinnerst.",
      ),
      Lektion(
        title: "Karma – wie du handelst, so wirst du",
        kern:
            "Wie einer handelt und wandelt, so wird er, lehrt die Brihadaranyaka-Upanishad.",
        erklaerung:
            "Karma bedeutet zuerst einfach Tat oder Handlung. Die Upanishaden lehren, dass jede Tat Folgen hat, die auf den Handelnden zurückwirken. Aus Wünschen werden Absichten, aus Absichten Taten, aus Taten das, was du bist. Damit verbinden die Upanishaden die Lehre von der Wiedergeburt. Unabhängig davon gilt im Alltag: Gewohnheiten formen den Menschen.",
        schritte: [
          "Wähle eine Gewohnheit, die dich prägt.",
          "Verfolge sie zurück: Welche Absicht steht dahinter?",
          "Frag dich, welcher Mensch du durch sie wirst.",
          "Ändere, wenn nötig, eine kleine Handlung.",
        ],
        beispiel:
            "Ein Mann ist jeden Morgen gereizt zu seinen Kindern. Er beginnt, beim Frühstück einmal tief durchzuatmen. Nach Wochen ist der Morgen ruhiger geworden.",
        uebung:
            "Achte heute darauf, welche Absicht hinter deinen ersten drei Handlungen am Morgen steht.",
      ),
      Lektion(
        title: "Das Gleichnis vom Wagen",
        kern:
            "Das Selbst fährt im Wagen des Körpers, die Vernunft lenkt, der Geist sind die Zügel, die Sinne sind die Pferde.",
        erklaerung:
            "In der Katha-Upanishad erklärt der Todesgott Yama dem Jungen Nachiketas dieses Bild. Wer seine Sinne nicht zügelt, wird von ihnen fortgerissen wie von wilden Pferden. Wer eine klare Vernunft hat und den Geist im Griff behält, kommt ans Ziel. Das Bild ist sehr praktisch. Es zeigt, dass nicht die Sinne das Problem sind, sondern fehlende Führung.",
        schritte: [
          "Bemerke, wann dich ein Reiz plötzlich mitreißt.",
          "Halte kurz inne und atme einmal tief.",
          "Frag deine Vernunft: Wohin will ich eigentlich?",
          "Entscheide dann bewusst.",
        ],
        beispiel:
            "Du willst arbeiten, doch das Handy blinkt. Ohne Zügel greifst du sofort danach. Mit Zügel legst du es weg und schaust erst in der Pause.",
        uebung:
            "Bemerke heute dreimal, wenn ein Sinnesreiz dich ablenken will, und entscheide bewusst.",
      ),
      Lektion(
        title: "Wahrheit und Wirklichkeit",
        kern:
            "Vom Nichtseienden führe mich zum Seienden, aus der Finsternis führe mich zum Licht, heißt es in einem alten Gebet.",
        erklaerung:
            "Dieses Gebet steht in der Brihadaranyaka-Upanishad. Es bittet darum, vom Schein zur Wirklichkeit zu finden. Die Upanishaden unterscheiden zwischen dem, was nur vergänglich erscheint, und dem, was wirklich ist. Die Mundaka-Upanishad sagt zudem, dass allein die Wahrheit siegt. Dieser Satz ist heute der Wahlspruch Indiens. Wahrheit ist hier sowohl Ehrlichkeit im Alltag als auch Klarheit über das Wesen der Dinge.",
        schritte: [
          "Frag dich bei einer Sorge: Ist das wirklich so, oder fürchte ich es nur?",
          "Trenne Tatsachen von Vermutungen.",
          "Sprich heute bewusst nur, was du für wahr hältst.",
        ],
        beispiel:
            "Eine Frau glaubt, ihre Kollegen mögen sie nicht. Sie fragt offen nach. Es stellt sich heraus, dass es ein Missverständnis war.",
        uebung:
            "Schreib heute eine Sorge auf und darunter, was davon belegt ist und was nicht.",
      ),
      Lektion(
        title: "Om",
        kern:
            "Die Silbe Om gilt in der Mandukya-Upanishad als Klang des Ganzen: Vergangenheit, Gegenwart und Zukunft.",
        erklaerung:
            "Die Mandukya-Upanishad teilt Om in die Laute A, U und M. Sie entsprechen Wachen, Träumen und Tiefschlaf. Die Stille nach dem Klang entspricht Turiya, dem Vierten. Om wird in Indien bis heute am Anfang und Ende von Gebeten und Lesungen gesprochen. Das langsame Tönen beruhigt den Atem und sammelt die Aufmerksamkeit.",
        schritte: [
          "Setz dich aufrecht und bequem hin.",
          "Atme tief ein und töne beim Ausatmen langsam A, U und M.",
          "Lausche danach einige Atemzüge lang der Stille.",
          "Wiederhole das drei bis sieben Mal.",
        ],
        beispiel:
            "Viele Menschen nutzen dieses Tönen vor dem Schlafen. Der lange Ausatem macht sie ruhiger. Auch ohne religiösen Glauben kann die Übung helfen.",
        uebung:
            "Töne heute Abend siebenmal langsam Om und lausche danach eine Minute der Stille.",
      ),
    ],
  ),
  Lehre(
    id: "weisheit_urvoelker",
    world: "ursprung",
    title: "Weisheit der Urvölker",
    author: "Weltenbibliothek",
    intro:
        "Viele Völker in aller Welt haben über Jahrtausende Wissen gesammelt, oft ohne Schrift. Manche Lehren tauchen bei ganz verschiedenen Kulturen in ähnlicher Form auf. Diese Sammlung stellt einige davon vor und nennt, woher sie stammen. Die Völker sind sehr unterschiedlich und kein einheitliches Bild. Wir geben ihre Gedanken mit Respekt wieder und erfinden keine Sprüche dazu.",
    lessons: [
      Lektion(
        title: "Verbundenheit mit der Natur",
        kern:
            "Die Lakota sprechen in Gebeten „Mitákuye Oyásʼiŋ“, was meist mit „alle meine Verwandten“ übersetzt wird.",
        erklaerung:
            "Mit diesen Worten schließen die Lakota in Nordamerika viele Gebete und Zeremonien. Gemeint sind nicht nur Menschen, sondern auch Tiere, Pflanzen, Wasser und Erde. Viele Völker sehen die Natur nicht als Vorrat, sondern als Verwandtschaft. Daraus folgt Verantwortung: Man behandelt Verwandte mit Achtung. Das bedeutet nicht, dass diese Völker die Natur nie verändert hätten. Es zeigt aber eine Haltung, die heute wieder viele Menschen anspricht.",
        schritte: [
          "Geh heute nach draußen und such dir einen Baum oder eine Pflanze.",
          "Betrachte sie einige Minuten genau.",
          "Überlege, wovon sie lebt und wer von ihr lebt.",
        ],
        beispiel:
            "Ein Kind fragt, warum man keine Ameisen zertreten soll. Die Mutter erklärt, dass Ameisen den Boden lockern. Das Kind sieht sie danach mit anderen Augen.",
        uebung:
            "Nimm dir heute fünf Minuten, um ein Lebewesen in deiner Nähe still zu beobachten.",
        schutz:
            "Manche Anbieter verkaufen erfundene Zeremonien unter dem Namen echter Völker. Frag, ob die Gemeinschaft selbst dahintersteht.",
      ),
      Lektion(
        title: "An sieben Generationen denken",
        kern:
            "Bei den Haudenosaunee, auch Irokesen genannt, gilt der Grundsatz, Entscheidungen mit Blick auf künftige Generationen zu treffen.",
        erklaerung:
            "Die Haudenosaunee sind ein Bund mehrerer Völker im Nordosten Nordamerikas. Ihre Ordnung, das Große Gesetz des Friedens, wurde mündlich überliefert. Heutige Vertreter des Bundes betonen, dass Entscheidungen auch die siebte Generation nach uns bedenken sollen. Die genaue Formulierung schwankt in verschiedenen Überlieferungen. Der Kern ist klar: Wer heute handelt, trägt Verantwortung für Menschen, die noch nicht geboren sind.",
        schritte: [
          "Wähle eine Entscheidung, die du gerade treffen musst.",
          "Frag dich, wie sie in 20 Jahren wirkt.",
          "Frag dich, wie sie für deine Enkel aussehen würde.",
          "Passe deine Entscheidung an, wenn nötig.",
        ],
        beispiel:
            "Eine Gemeinde will einen alten Wald für ein Gewerbegebiet roden. Ein Rat fragt, was in 150 Jahren davon übrig bleibt. Man sucht einen anderen Standort.",
        uebung:
            "Prüfe heute eine Kaufentscheidung darauf, was davon in zehn Jahren noch bleibt.",
      ),
      Lektion(
        title: "Ubuntu – ich bin, weil wir sind",
        kern:
            "Ein Sprichwort auf isiZulu lautet „Umuntu ngumuntu ngabantu“: Ein Mensch ist Mensch durch andere Menschen.",
        erklaerung:
            "Ubuntu ist ein Begriff aus den Nguni-Sprachen im südlichen Afrika. Er beschreibt Menschlichkeit, die sich in der Gemeinschaft zeigt. Niemand wird allein zum Menschen. Wir werden, wer wir sind, durch Eltern, Freunde, Nachbarn und Fremde. Nach dem Ende der Apartheid wurde Ubuntu in Südafrika ein wichtiger Gedanke für Versöhnung. Es heißt nicht, den Einzelnen aufzugeben, sondern ihn in Beziehungen zu sehen.",
        schritte: [
          "Denk an drei Menschen, die dich geprägt haben.",
          "Überlege, was du von jedem gelernt hast.",
          "Gib heute einem von ihnen ein Zeichen des Dankes.",
        ],
        beispiel:
            "In einem Dorf wird ein Haus gebaut. Alle helfen ein paar Tage mit. Später hilft die Familie beim nächsten Haus.",
        uebung:
            "Bedanke dich heute bei jemandem, der dir einmal weitergeholfen hat.",
      ),
      Lektion(
        title: "Die Ahnen ehren",
        kern:
            "In vielen Kulturen gelten die Verstorbenen als Teil der Familie, an den man sich regelmäßig erinnert.",
        erklaerung:
            "Ahnenverehrung gibt es in sehr verschiedenen Formen, etwa in Westafrika, in China, in Korea oder bei Völkern Amerikas. Man spricht die Namen der Verstorbenen aus, bringt Gaben oder erzählt von ihnen. Damit bleibt die Verbindung zwischen den Generationen lebendig. Wer seine Herkunft kennt, weiß besser, wer er ist. Erinnern heißt dabei nicht, alles gutzuheißen, was die Vorfahren taten.",
        schritte: [
          "Schreib die Namen deiner Großeltern auf.",
          "Notiere, was du über ihr Leben weißt.",
          "Frag ältere Verwandte nach einer Geschichte, die du noch nicht kennst.",
        ],
        beispiel:
            "Eine junge Frau fragt ihre Tante nach der Großmutter. Sie erfährt, dass diese nach dem Krieg allein drei Kinder großzog. Seitdem sieht sie die eigene Familie anders.",
        uebung:
            "Erzähl heute jemandem eine Geschichte über einen deiner Vorfahren.",
      ),
      Lektion(
        title: "Rituale für Übergänge",
        kern:
            "Viele Völker begleiten große Lebenswechsel mit festen Ritualen von Abschied, Schwelle und Ankunft.",
        erklaerung:
            "Geburt, Erwachsenwerden, Heirat und Tod sind große Einschnitte. Fast alle Kulturen gestalten sie mit Ritualen. Der Ethnologe Arnold van Gennep beschrieb 1909 drei Phasen: Ablösung vom alten Zustand, eine Schwellenzeit und die Aufnahme in den neuen Zustand. Rituale geben dem Wechsel eine Form. Sie machen ihn für den Einzelnen und die Gemeinschaft sichtbar und leichter tragbar.",
        schritte: [
          "Denk an einen Übergang, der in deinem Leben gerade ansteht.",
          "Überlege, wie du den Abschied vom Alten bewusst machen kannst.",
          "Plane eine kleine Handlung für den Neubeginn.",
          "Lade, wenn du willst, einen vertrauten Menschen dazu ein.",
        ],
        beispiel:
            "Ein Mann geht in Rente. Er räumt seinen Schreibtisch nicht nur aus, sondern lädt die Kollegen zum Abschied ein. Am ersten freien Tag pflanzt er einen Baum im Garten.",
        uebung:
            "Gestalte heute für einen kleinen Abschied in deinem Leben eine bewusste Geste.",
      ),
      Lektion(
        title: "Erzählen als Wissensspeicher",
        kern:
            "Wo es keine Schrift gab, bewahrten Lieder und Geschichten Wissen über viele Generationen.",
        erklaerung:
            "Die Aborigines in Australien überliefern Songlines, in denen Wege, Wasserstellen und Gesetze in Liedern festgehalten sind. In Westafrika bewahren Griots die Geschichte von Familien und Reichen. Forscher haben festgestellt, dass manche mündlichen Überlieferungen erstaunlich lange erhalten blieben. Erzählen ist dabei mehr als Unterhaltung. Es verbindet Wissen mit Bildern und Gefühlen, sodass man es sich besser merkt.",
        schritte: [
          "Wähle etwas, das du dir merken willst.",
          "Mach daraus eine kleine Geschichte mit Bildern.",
          "Erzähl sie jemandem laut.",
        ],
        beispiel:
            "Eine Lehrerin erklärt den Wasserkreislauf als Reise eines Wassertropfens. Die Kinder erzählen die Geschichte noch Wochen später nach.",
        uebung:
            "Erzähl heute einem Kind oder Freund eine Geschichte aus deiner Familie.",
      ),
      Lektion(
        title: "Maß beim Nehmen",
        kern:
            "Viele Jäger- und Sammlervölker kennen Regeln, nur so viel zu nehmen, wie man braucht, und genug für die Zukunft zu lassen.",
        erklaerung:
            "Solche Regeln findet man bei vielen Völkern in unterschiedlicher Form. Manche nehmen nur einen Teil der Pflanzen an einem Ort. Andere jagen nicht während der Brutzeit oder danken dem Tier. Dahinter steht die Erfahrung, dass Raubbau die eigene Grundlage zerstört. Auch frühe Völker haben Fehler gemacht und Landschaften stark verändert. Das Maß beim Nehmen ist eine Lehre, die aus solchen Erfahrungen wuchs.",
        schritte: [
          "Schau heute in deinen Kühlschrank.",
          "Prüfe, was bald verdirbt, und plane es zuerst ein.",
          "Kauf beim nächsten Einkauf nur, was du sicher brauchst.",
        ],
        beispiel:
            "Eine Familie wirft jede Woche Brot weg. Sie kauft nun kleinere Mengen und friert Reste ein. Nach einem Monat bleibt fast nichts mehr übrig.",
        uebung:
            "Wirf heute nichts Essbares weg und verwerte alle Reste.",
      ),
      Lektion(
        title: "Stille und Zuhören",
        kern:
            "Die Aborigines im Norden Australiens kennen das Wort Dadirri für ein tiefes, stilles Zuhören.",
        erklaerung:
            "Dadirri stammt aus den Sprachen der Ngan'gikurunggurr und Ngen'giwumirri. Die Aborigine-Künstlerin und Lehrerin Miriam-Rose Ungunmerr-Baumann hat es bekannt gemacht. Gemeint ist ein ruhiges Lauschen auf das Land, auf andere Menschen und auf sich selbst. Man wartet geduldig, ohne zu drängen. Auch viele andere Völker schätzen Schweigen als Zeichen von Achtung. Zuhören ist hier keine Pause zwischen eigenen Worten, sondern eine eigene Kunst.",
        schritte: [
          "Such dir einen ruhigen Ort draußen.",
          "Sitz einige Minuten still und lausche nur.",
          "Zähle innerlich, wie viele verschiedene Geräusche du hörst.",
          "Übertrag diese Ruhe auf dein nächstes Gespräch.",
        ],
        beispiel:
            "Ein Vater hört seiner Tochter zu, ohne sie zu unterbrechen. Nach einer Weile erzählt sie von einem Problem, das sie lange verschwiegen hat.",
        uebung:
            "Hör heute in einem Gespräch zu, ohne zu unterbrechen und ohne gleich einen Rat zu geben.",
      ),
    ],
  ),
];
