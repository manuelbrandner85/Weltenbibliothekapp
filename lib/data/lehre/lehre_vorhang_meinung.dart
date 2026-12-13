// Teachings on masses and public opinion: Freud 1921 and Tönnies 1922.
// Quotes in "kern" are taken word for word from the editions named as source.

import 'lehre.dart';

const List<Lehre> lehrenVorhangMeinung = [
  Lehre(
    id: "freud_massen_ich",
    world: "vorhang",
    title: "Massenpsychologie und Ich-Analyse",
    author: "Sigmund Freud",
    year: "1921",
    intro:
        "Warum tun Menschen in einer Gruppe Dinge, die sie allein nie tun würden? Le Bon hatte das beschrieben. Freud wollte wissen, was die Menschen dabei zusammenhält. Seine Antwort: Gefühle füreinander und für den Führer. Vieles an seiner Lehre lässt sich nicht messen. Seine Beobachtungen helfen trotzdem, Gruppen von innen zu verstehen. Das ganze Buch steht in deinem Regal.",
    source: "Ausgabe von 1921, gemeinfrei, Project Gutenberg Nr. 30843",
    sourceUrl: "https://www.gutenberg.org/ebooks/30843",
    lessons: [
      Lektion(
        title: "Niemand ist ganz allein",
        kern:
            "„Im Seelenleben des Einzelnen kommt ganz regelmäßig der Andere als Vorbild, als Objekt, als Helfer und als Gegner in Betracht.“",
        erklaerung:
            "Freud beginnt mit einem einfachen Gedanken. Auch wenn du allein entscheidest, denkst du an andere: an deine Eltern, an Freunde, an jemanden, dem du etwas beweisen willst. Eine Gruppe verändert dich also nicht aus dem Nichts. Sie verstärkt etwas, das schon da ist.",
        schritte: [
          "Denk an eine Entscheidung der letzten Woche.",
          "Schreib auf, wen du dabei im Kopf hattest.",
          "Frag dich, ob du ohne diese Person anders entschieden hättest.",
        ],
        beispiel:
            "Jana sagt ihre Reise ab. Sie nennt das Geld als Grund. Beim Nachdenken merkt sie, dass sie vor allem den Satz ihrer Mutter im Ohr hatte.",
        uebung:
            "Nenne heute bei einer Entscheidung still die Person, für die du sie gerade triffst.",
        schutz:
            "Wer dich lenken will, beruft sich gern auf Menschen, die dir wichtig sind. Trenne dann beides: Was will die Person wirklich, und was sagt hier nur jemand in ihrem Namen?",
      ),
      Lektion(
        title: "Was eine Gruppe zusammenhält",
        kern:
            "„Eine Panik entsteht, wenn eine solche Masse sich zersetzt.“",
        erklaerung:
            "Als Beispiele nimmt Freud die Kirche und das Heer. In beiden glauben alle, dass einer an der Spitze sie gleich liebt. Daran hängt auch das Band untereinander. Fällt dieser Glaube weg, hört niemand mehr auf Befehle, und jeder sorgt nur noch für sich. Freud achtet also auf die Bindung und nicht nur auf die Parolen.",
        schritte: [
          "Überleg bei einer Gruppe, an wem oder woran alle hängen.",
          "Frag dich, was passieren würde, wenn diese Person morgen geht.",
          "Schau, ob die Mitglieder auch untereinander befreundet sind.",
          "Achte darauf, wie über Menschen gesprochen wird, die ausgetreten sind.",
        ],
        beispiel:
            "Ein Verein lebt nur von seinem Gründer. Als er wegzieht, streiten sich alle. Ein anderer Verein hat fünf Leute, die sich mögen. Er übersteht jeden Wechsel.",
        uebung:
            "Schreib zu einer deiner Gruppen einen Satz: „Uns hält zusammen, dass …“",
        schutz:
            "Freud schreibt, dass Austritte aus solchen Massen oft verfolgt oder bestraft werden. Frag vor dem Beitritt: Wie komme ich wieder heraus, und was kostet mich das?",
      ),
      Lektion(
        title: "Das Vorbild im Kopf",
        kern:
            "„Die Identifizierung ist der Psychoanalyse als früheste Äußerung einer Gefühlsbindung an eine andere Person bekannt.“",
        erklaerung:
            "Kinder wollen so sein wie jemand, den sie bewundern. Freud nennt das Identifizierung. Erwachsene tun es auch: Sie übernehmen Worte, Kleidung und Meinungen. Das passiert leise. Und es wirkt oft stärker als jedes Argument.",
        schritte: [
          "Achte auf Wörter, die du neu benutzt.",
          "Überleg, von wem du sie hast.",
          "Entscheide, was davon wirklich zu dir passt.",
        ],
        beispiel:
            "Nach drei Monaten in der neuen Firma sagt Tom „performen“, trägt Weste und lacht über dieselben Leute wie sein Chef. Seiner Schwester fällt es zuerst auf.",
        uebung:
            "Frag jemanden, der dich lange kennt, ob du dich in letzter Zeit verändert hast.",
        schutz:
            "Gruppen mit eigener Sprache machen es dir schwer, mit Außenstehenden zu reden. Sag das Gleiche einmal in deinen alten Worten. Klingt es dann noch richtig?",
      ),
      Lektion(
        title: "Wenn der Führer das Gewissen ersetzt",
        kern:
            "Eine Masse besteht nach Freud aus Menschen, die „ein und dasselbe Objekt an die Stelle ihres Ichideals gesetzt“ haben.",
        erklaerung:
            "In jedem von uns sitzt eine Stimme, die sagt, was richtig ist und wie wir sein möchten. Freud nennt sie Ichideal. In einer festen Masse übernimmt der Führer diesen Platz. Dann fragt man nicht mehr: Ist das richtig? Man fragt: Was würde er dazu sagen? Freud vergleicht das mit Verliebtheit und mit Hypnose.",
        schritte: [
          "Nimm eine Forderung der Gruppe und denk dir, ein Fremder stellt sie.",
          "Frag dich, ob du dann auch zustimmen würdest.",
          "Nenne eine Sache, die du nie tun würdest, egal wer es verlangt.",
        ],
        beispiel:
            "Ein Trainer verlangt, dass seine Schüler ihm ihre Kontoauszüge zeigen. Allen kommt es seltsam vor. Keiner sagt etwas, weil er es ja „nur gut meint“.",
        uebung:
            "Schreib drei Sätze auf, die mit „Das mache ich nie“ beginnen. Leg den Zettel weg und lies ihn in einem Jahr wieder.",
        schutz:
            "Gefährlich wird es, wenn Zweifel an einer Person als Fehler in dir gelten. Sprich dann mit jemandem außerhalb. Zur Hilfe gibt es auch die Lektion über enge Gruppen und Gurus.",
      ),
      Lektion(
        title: "Nah, aber nicht zu nah",
        kern:
            "Freud erinnert an Schopenhauers Stachelschweine: Sie rücken in der Kälte zusammen, stechen sich und suchen den Abstand, bei dem beides geht.",
        erklaerung:
            "Wer sich nahe ist, reibt sich auch aneinander. In einer begeisterten Gruppe verschwindet dieser Ärger für eine Weile. Darum fühlt sie sich so warm an. Er ist aber nur aufgeschoben, oder er trifft die, die nicht dazugehören. Ein gesunder Abstand hält länger als eine Umarmung von allen.",
        schritte: [
          "Überleg, in welcher Gruppe du kaum noch Zeit für dich hast.",
          "Plane einen Abend ohne sie.",
          "Beobachte, wie die anderen darauf reagieren.",
        ],
        beispiel:
            "Drei Freundinnen fahren zwei Wochen zusammen weg. Am vierten Tag streiten sie. Am fünften macht jede einen Nachmittag, was sie will. Danach ist es wieder schön.",
        uebung:
            "Sag heute einmal freundlich ab, ohne eine Ausrede zu erfinden.",
        schutz:
            "Eine gute Gruppe freut sich, wenn du wiederkommst. Eine schlechte macht dir Vorwürfe, weil du weg warst.",
      ),
    ],
  ),
  Lehre(
    id: "toennies_meinung",
    world: "vorhang",
    title: "Kritik der öffentlichen Meinung",
    author: "Ferdinand Tönnies",
    year: "1922",
    intro:
        "Der Soziologe Ferdinand Tönnies fragte vor über hundert Jahren, was das eigentlich ist: die öffentliche Meinung. Wer macht sie, wie schnell ändert sie sich und warum traut sich kaum jemand, ihr zu widersprechen? Fernsehen und Internet kannte er nicht. Seine Antworten passen trotzdem erstaunlich gut auf heute.",
    source: "Ausgabe von 1922, gemeinfrei, als Scan im Internet Archive",
    sourceUrl: "https://archive.org/details/kritikderffentli00tnni",
    lessons: [
      Lektion(
        title: "Fest, flüssig und luftig",
        kern:
            "„Der Grad ihrer Festigkeit ist der Grad ihrer Einheitlichkeit.“",
        erklaerung:
            "Tönnies vergleicht Meinungen mit Eis, Wasser und Dampf. Feste Meinungen teilen fast alle, und man denkt kaum darüber nach. Flüssige sind in Bewegung, um sie wird gestritten. Luftige kommen mit den Nachrichten des Tages und sind nächste Woche vergessen. Wer das unterscheidet, regt sich seltener umsonst auf.",
        schritte: [
          "Nimm ein Thema, über das gerade alle reden.",
          "Frag dich, ob man vor einem Jahr schon darüber sprach.",
          "Ordne es ein: fest, flüssig oder luftig.",
          "Schenk den luftigen Themen weniger Zeit.",
        ],
        beispiel:
            "Dass man Kinder nicht schlägt, ist heute bei uns eine feste Meinung. Vor hundert Jahren war sie es nicht. Der Aufreger vom Montag ist dagegen am Freitag verdampft.",
        uebung:
            "Schreib drei Überschriften von heute auf. Schau in zwei Wochen nach, welche noch jemanden interessiert.",
        schutz:
            "Wer etwas durchsetzen will, braucht oft nur einen aufgeregten Moment. Warte ein paar Tage und sieh, was von der Aufregung bleibt.",
      ),
      Lektion(
        title: "Schnell fertig mit dem Wort",
        kern:
            "Die Meinung des Tages ist „hastig, schnell fertig mit dem Wort, wie die Jugend“.",
        erklaerung:
            "Tönnies nennt fünf Schwächen der Tagesmeinung. Sie wechselt schnell, sie urteilt hastig, sie bleibt an der Oberfläche, sie glaubt leicht und sie steckt voller Vorurteile. Sie richtet sich nach dem ersten Eindruck. Der kann stimmen. Aber nur, wenn die Nachricht dahinter wahr ist.",
        schritte: [
          "Lies die ganze Meldung und nicht nur die Überschrift.",
          "Warte eine Stunde, bevor du etwas weiterschickst.",
          "Such eine zweite Quelle, die nicht von der ersten abschreibt.",
        ],
        beispiel:
            "Ein Video zeigt einen Busfahrer, der einen Jungen hinauswirft. Tausende schimpfen. Am Abend gibt es die längere Fassung: Der Junge hatte eine alte Frau geschlagen.",
        uebung:
            "Lass heute eine Nachricht, die dich ärgert, eine Stunde liegen. Lies sie dann noch einmal.",
        schutz:
            "Schreibt jemand „sofort teilen“, will er, dass du vor dem Nachdenken handelst. Dann erst recht warten.",
      ),
      Lektion(
        title: "Meinung kann so streng sein wie Religion",
        kern:
            "Sie ist auf ihren wichtigsten Gebieten „ebenso unduldsam wie irgendeine Religion“.",
        erklaerung:
            "Wer gegen einen Glauben verstieß, galt früher als Ketzer. Die öffentliche Meinung macht es ähnlich, schreibt Tönnies. Sie lobt, verurteilt und bringt Schande über Menschen. Besonders hart wird sie in Not und Krieg. Dann gilt schon der Zweifel als Sünde. Er hatte das im Ersten Weltkrieg selbst erlebt.",
        schritte: [
          "Achte darauf, ob jemand widerlegt oder nur beschimpft wird.",
          "Frag nach dem Grund, bevor du mit verurteilst.",
          "Trenne die Person von ihrer Aussage.",
          "Überleg, wie du behandelt werden möchtest, wenn du falsch liegst.",
        ],
        beispiel:
            "In der Elterngruppe fragt ein Vater vorsichtig nach. Sofort heißt es: „Dir sind Kinder wohl egal.“ Auf seine Frage antwortet niemand.",
        uebung:
            "Verteidige heute in Gedanken eine Person, über die alle herziehen. Nur zwei Sätze lang.",
        schutz:
            "Du musst nicht überall mitreden und auch nicht überall zustimmen. Ein ruhiges „Das sehe ich anders, und ich erkläre dir gern warum“ reicht.",
      ),
      Lektion(
        title: "Ein Teil spricht für alle",
        kern:
            "Oft entsteht sie dadurch, „daß eine Teilmeinung sich ergänzt und verallgemeinert“.",
        erklaerung:
            "Eine kleine Gruppe ist laut, und bald klingt es, als dächten alle so. Tönnies beschreibt, wie Regierung, Parteien und Zeitungen darum kämpfen, als Stimme der Allgemeinheit zu gelten. Wer schweigt, wird dabei mitgezählt. Darum sagt die Lautstärke wenig über die Zahl.",
        schritte: [
          "Frag bei „alle sagen“ nach: Wer genau?",
          "Such nach Zahlen und danach, wer gefragt wurde.",
          "Sprich mit zwei Menschen, die selten etwas posten.",
        ],
        beispiel:
            "Unter einem Artikel stehen 300 wütende Kommentare. Sie stammen von 40 Leuten. Gelesen haben ihn 90.000.",
        uebung:
            "Schau unter einem Beitrag nach, wie viele verschiedene Namen wirklich schreiben.",
        schutz:
            "Das Gefühl, als Einziger anders zu denken, ist oft falsch. Frag jemanden unter vier Augen.",
      ),
      Lektion(
        title: "Die Zeitung ist auch ein Geschäft",
        kern:
            "„Wie kann aus dem Verkauf von bedrucktem Papier der größtmögliche Gewinn herausgeschlagen werden?“",
        erklaerung:
            "Diesen Satz von Theodor Barth gibt Tönnies wieder. Er zitiert auch den Journalisten John Swinton, der seine Kollegen 1895 Werkzeuge reicher Leute genannt haben soll. Tönnies verdammt die Presse nicht. Er fragt, wer sie bezahlt. Heute kannst du dieselbe Frage bei Videos, Kanälen und Apps stellen, auch bei denen, die sich unabhängig nennen.",
        schritte: [
          "Lies das Impressum und sieh nach, wem die Seite gehört.",
          "Frag dich, womit sie Geld verdient: Werbung, Abos, Spenden, Verkauf.",
          "Achte darauf, worüber sie nie berichtet.",
          "Vergleiche mit einer Seite, die anders bezahlt wird.",
        ],
        beispiel:
            "Ein Kanal warnt jeden Tag vor leeren Regalen. Unter jedem Video steht ein Link zu seinem eigenen Laden für Notvorräte.",
        uebung:
            "Finde heute heraus, wem dein liebster Nachrichtenkanal gehört.",
        schutz:
            "Geldverdienen macht eine Nachricht noch nicht falsch. Es sagt dir nur, wo du genauer hinsehen solltest.",
      ),
    ],
  ),
];
